extends RefCounted
## Shallow flooded sections on the existing track, not buoyancy or deep-water traversal.
const Drive = preload("res://scripts/arcade_drive.gd")
const RADIUS: float = 6.0
# [speed cap, acceleration, braking, lateral grip, steering]
const WADE: Array[float] = [0.48, 0.55, 0.75, 0.55, 0.80]
const JET: Array[float] = [0.95, 0.95, 0.85, 0.90, 0.95]
const SEALED: Array[float] = [0.68, 0.70, 0.80, 0.72, 0.88]
const HOVER_WATER: Array[float] = [0.80, 0.80, 0.85, 0.80, 0.90]
var centers: Array[Vector3] = []
var vehicle_ids: Array[String] = []
var in_water: Array[bool] = []
var entries: Array[int] = []

func configure(world: String, track: Array[Vector3], vehicles: Array[String]) -> void:
	vehicle_ids.assign(vehicles)
	centers.clear()
	if world == "P05" and track.size() >= 80:
		centers.append(track[20])
		centers.append(track[60])
	reset()

func active() -> bool:
	return not centers.is_empty()

func reset() -> void:
	in_water.clear()
	entries.clear()
	for i in range(vehicle_ids.size()):
		in_water.append(false)
		entries.append(0)

func contains(position: Vector3) -> bool:
	for center in centers:
		if Vector2(position.x - center.x, position.z - center.z).length_squared() <= RADIUS * RADIUS:
			return true
	return false

func factors(vehicle_id: String) -> Array[float]:
	match vehicle_id:
		"V05":
			return JET.duplicate()
		"V03", "V07":
			return SEALED.duplicate()
		"V06":
			return HOVER_WATER.duplicate()
		_:
			return WADE.duplicate()

func mode(id: int) -> String:
	if id < 0 or id >= in_water.size() or not in_water[id]:
		return "LAND"
	if vehicle_ids[id] == "V05":
		return "WATER JET"
	if vehicle_ids[id] == "V06":
		return "HOVER WATER"
	return "SHALLOW WATER"

## Temporarily scale the already composed chassis/world/driver values.
## Restore the baseline before returning, so no cumulative modifier or reset leak.
func step(id: int, motor: Drive, position: Vector3, delta: float, throttle: float, brake: float, steer: float, handbrake: bool, on_road: bool) -> Vector2:
	if not active() or id < 0 or id >= vehicle_ids.size() or delta <= 0.0:
		return motor.step(delta, throttle, brake, steer, handbrake, on_road)
	var wet := contains(position)
	if wet and not in_water[id]:
		entries[id] += 1
	in_water[id] = wet
	if not wet:
		return motor.step(delta, throttle, brake, steer, handbrake, on_road)
	var f := factors(vehicle_ids[id])
	var road := motor.road_speed
	var dirt := motor.dirt_speed
	var accel := motor.acceleration
	var braking := motor.braking
	var road_grip := motor.road_grip
	var dirt_grip := motor.dirt_grip
	var steering := motor.steering_scale
	# Preserve the original road speed as the global hard cap during the
	# transition. Use a reduced target plus bounded drag, not a velocity snap.
	var water_cap := (road if on_road else dirt) * f[0]
	motor.acceleration = accel * f[1]
	motor.braking = braking * f[2]
	motor.road_grip = road_grip * f[3]
	motor.dirt_grip = dirt_grip * f[3]
	motor.steering_scale = steering * f[4]
	var limited_throttle := throttle * f[0]
	motor.step(delta, limited_throttle, brake, steer, handbrake, on_road)
	var speed := motor.velocity.length()
	if speed > water_cap:
		motor.velocity = motor.velocity.normalized() * move_toward(speed, water_cap, 8.0 * (1.0 - f[0]) * delta)
	motor.acceleration = accel
	motor.braking = braking
	motor.road_grip = road_grip
	motor.dirt_grip = dirt_grip
	motor.steering_scale = steering
	return motor.velocity * delta
