extends RefCounted
## Pure planar arcade dynamics. Vector2 represents world X/Z; +Z is vehicle forward at heading zero.
const ROAD_SPEED: float = 28.0
const DIRT_SPEED: float = 11.0
const REVERSE_SPEED: float = 7.0
const ACCELERATION: float = 13.0
const BRAKING: float = 26.0
const COAST: float = 4.5
const ROAD_GRIP: float = 9.0
const DIRT_GRIP: float = 4.5
const DRIFT_GRIP: float = 1.8
var heading: float = 0.0
var velocity: Vector2 = Vector2.ZERO
var road_speed: float = ROAD_SPEED
var dirt_speed: float = DIRT_SPEED
var acceleration: float = ACCELERATION
var braking: float = BRAKING
var road_grip: float = ROAD_GRIP
var dirt_grip: float = DIRT_GRIP
var steering_scale: float = 1.0
var mass: float = 1500.0

## Empty profile restores the exact neutral baseline. Reset only resets motion.
func configure(profile: Dictionary) -> void:
	road_speed = float(profile.get("speed", ROAD_SPEED))
	dirt_speed = float(profile.get("dirt", DIRT_SPEED))
	acceleration = float(profile.get("accel", ACCELERATION))
	braking = float(profile.get("brake", BRAKING))
	road_grip = float(profile.get("grip", ROAD_GRIP))
	dirt_grip = float(profile.get("dirt_grip", DIRT_GRIP))
	steering_scale = float(profile.get("steer", 1.0))
	mass = maxf(1.0, float(profile.get("mass", 1500.0)))

func forward() -> Vector2:
	return Vector2(sin(heading), cos(heading))

func reset(new_heading: float = 0.0) -> void:
	heading = new_heading
	velocity = Vector2.ZERO

func step(delta: float, throttle: float, brake: float, steer: float, handbrake: bool, on_road: bool, drift_grip_factor: float = 1.0) -> Vector2:
	if delta <= 0.0:
		return Vector2.ZERO
	throttle = clampf(throttle, 0.0, 1.0)
	brake = clampf(brake, 0.0, 1.0)
	steer = clampf(steer, -1.0, 1.0)
	var old_forward := forward()
	var signed_speed := velocity.dot(old_forward)
	var speed_ratio := clampf(absf(signed_speed) / road_speed, 0.0, 1.0)
	var steer_authority := clampf(absf(signed_speed) / 3.0, 0.0, 1.0)
	var turn_rate := lerpf(2.6, 1.35, speed_ratio) * steering_scale
	if handbrake:
		turn_rate *= 1.3
	if not on_road:
		turn_rate *= 0.82
	heading = wrapf(heading - steer * turn_rate * steer_authority * signf(signed_speed) * delta, -PI, PI)
	var axis := forward()
	var side := Vector2(axis.y, -axis.x)
	var longitudinal := velocity.dot(axis)
	var lateral := velocity.dot(side)
	var cap := road_speed if on_road else dirt_speed
	var traction := 1.0 if on_road else 0.65
	# Braking takes priority and cannot cross through zero in one step.
	if brake > 0.05:
		if longitudinal > 0.05:
			longitudinal = move_toward(longitudinal, 0.0, braking * brake * delta)
		else:
			longitudinal = move_toward(longitudinal, -REVERSE_SPEED * brake, acceleration * traction * delta)
	elif throttle > 0.05:
		if longitudinal < -0.05:
			longitudinal = move_toward(longitudinal, 0.0, braking * throttle * delta)
		else:
			longitudinal = move_toward(longitudinal, cap * throttle, acceleration * traction * delta)
	else:
		longitudinal = move_toward(longitudinal, 0.0, COAST * delta)
	if absf(longitudinal) > cap:
		longitudinal = move_toward(longitudinal, signf(longitudinal) * cap, braking * 0.5 * delta)
	var grip := road_grip if on_road else dirt_grip
	if handbrake:
		grip = DRIFT_GRIP * drift_grip_factor
		longitudinal = move_toward(longitudinal, 0.0, 7.0 * delta)
	lateral *= exp(-grip * delta)
	velocity = axis * longitudinal + side * lateral
	# Bound total speed without forcing an instantaneous road-to-dirt speed drop.
	velocity = velocity.limit_length(road_speed)
	return velocity * delta

## Remove the inward normal component and retain a damped tangential component.
## Returns true only for a meaningful incoming impact; resting contacts don't count.
func resolve_impact(normal: Vector2, restitution: float = 0.12, tangent_retention: float = 0.82) -> bool:
	if normal.length_squared() < 0.000001:
		return false
	var unit := normal.normalized()
	var incoming := velocity.dot(unit)
	if incoming >= 0.0:
		return false
	var tangent := velocity - unit * incoming
	velocity = tangent * clampf(tangent_retention, 0.0, 1.0) - unit * incoming * clampf(restitution, 0.0, 1.0)
	return incoming < -0.5

## Mass-weighted, planar, frictionless normal impulse. Restitution below one
## dissipates normal kinetic energy; tangential motion is preserved.
class ContactResponse:
	var first: Vector2 = Vector2.ZERO
	var second: Vector2 = Vector2.ZERO
	var closing_speed: float = 0.0

static func vehicle_contact(first_velocity: Vector2, second_velocity: Vector2, normal: Vector2, restitution: float = 0.18, first_mass: float = 1500.0, second_mass: float = 1500.0) -> ContactResponse:
	var response := ContactResponse.new()
	response.first = first_velocity
	response.second = second_velocity
	if normal.length_squared() < 0.000001:
		return response
	var unit := normal.normalized()
	var relative_normal := (first_velocity - second_velocity).dot(unit)
	if relative_normal >= 0.0:
		return response
	response.closing_speed = -relative_normal
	var a := maxf(first_mass, 1.0)
	var b := maxf(second_mass, 1.0)
	var magnitude := -(1.0 + clampf(restitution, 0.0, 1.0)) * relative_normal
	if a == b:
		# Preserve exact equal-mass regression path.
		var impulse := unit * (magnitude * 0.5)
		response.first += impulse
		response.second -= impulse
	else:
		response.first += unit * (magnitude * b / (a + b))
		response.second -= unit * (magnitude * a / (a + b))
	return response
