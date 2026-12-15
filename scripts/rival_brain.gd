extends RefCounted
## Deterministic path-following opponent. Commands use the same motor as the player.
const ArcadeDrive = preload("res://scripts/arcade_drive.gd")
const RaceInput = preload("res://scripts/race_input.gd")
const PROFILE_SPEEDS: Array[float] = [17.0, 20.0, 23.0]
const PROFILE_LANES: Array[float] = [-2.0, 0.0, 2.0]
const RECOVERY_DELAY: float = 1.6
const PASS_LANE: float = 3.4
const CLEARANCE: float = 3.0
const REVERSE_DURATION: float = 1.05
var profile: int = 0
var lane: float = 0.0
var desired_lane: float = 0.0
var lane_hold: float = 0.0
var stuck_time: float = 0.0
var reverse_remaining: float = 0.0
var recovery_steer: float = 0.0
var recoveries: int = 0
var on_road: bool = true
var pickup_target: String = ""

class PathSample:
	var index: int = 0
	var fraction: float = 0.0
	var point: Vector3 = Vector3.ZERO
	var tangent: Vector3 = Vector3.FORWARD
	var distance: float = INF

func reset(id: int, _position: Vector3) -> void:
	profile = posmod(id, PROFILE_SPEEDS.size())
	lane = PROFILE_LANES[profile]
	desired_lane = lane
	lane_hold = 0.0
	stuck_time = 0.0
	reverse_remaining = 0.0
	recovery_steer = 0.0
	recoveries = 0
	on_road = true
	pickup_target = ""

static func nearest_path(path: Array[Vector3], position: Vector3) -> PathSample:
	var result := PathSample.new()
	var flat := Vector3(position.x, 0.0, position.z)
	for i in range(path.size()):
		var start := path[i]
		var edge := path[(i + 1) % path.size()] - start
		if edge.length_squared() < 0.000001:
			continue
		var t := clampf((flat - start).dot(edge) / edge.length_squared(), 0.0, 1.0)
		var point := start + edge * t
		var distance := flat.distance_to(point)
		if distance < result.distance:
			result.index = i
			result.fraction = t
			result.point = point
			result.tangent = edge.normalized()
			result.distance = distance
	return result

static func ahead(path: Array[Vector3], sample: PathSample, distance: float) -> PathSample:
	var result := PathSample.new()
	var idx := sample.index
	var fraction := sample.fraction
	var remaining := maxf(distance, 0.0)
	for step in range(path.size() + 1):
		var start := path[idx]
		var edge := path[(idx + 1) % path.size()] - start
		var length := edge.length()
		if length > 0.000001:
			var available := length * (1.0 - fraction)
			if remaining <= available:
				result.index = idx
				result.fraction = fraction + remaining / length
				result.point = start + edge * result.fraction
				result.tangent = edge / length
				return result
			remaining -= available
		idx = (idx + 1) % path.size()
		fraction = 0.0
	return sample

static func turn_error(heading: float, target: Vector3) -> float:
	return wrapf(atan2(target.x, target.z) - heading, -PI, PI)

func decide(path: Array[Vector3], position: Vector3, motor: ArcadeDrive, obstacles: Array[Vector3], delta: float, pickup: Dictionary = {}) -> RaceInput.Command:
	pickup_target = ""
	var command := RaceInput.Command.new()
	if path.size() < 3 or delta <= 0.0:
		return command
	var sample := nearest_path(path, position)
	on_road = sample.distance < 4.5
	if reverse_remaining > 0.0:
		reverse_remaining = maxf(0.0, reverse_remaining - delta)
		command.brake = 0.8
		command.steer = recovery_steer
		return command
	if stuck_time >= RECOVERY_DELAY:
		stuck_time = 0.0
		reverse_remaining = REVERSE_DURATION
		recoveries += 1
		var inward := sample.point - position
		var error := turn_error(motor.heading, inward) if inward.length_squared() > 0.2 else 0.0
		recovery_steer = clampf(error * 1.5, -1.0, 1.0) if absf(error) > 0.1 else (-0.65 if recoveries % 2 == 0 else 0.65)
		command.brake = 0.8
		command.steer = recovery_steer
		return command
	var speed := motor.velocity.length()
	var normal := Vector3(sample.tangent.z, 0, -sample.tangent.x)
	var my_lateral := (position - sample.point).dot(normal)
	var nearest_blocker := INF
	var blocker_lane := 0.0
	var traffic_lanes: Array[float] = []
	for other in obstacles:
		var offset := other - position
		var forward_distance := offset.dot(sample.tangent)
		var lateral := (other - sample.point).dot(normal)
		if forward_distance > -2.0 and forward_distance < 14.0:
			traffic_lanes.append(lateral)
		if forward_distance > 0.2 and forward_distance < 14.0 and absf(lateral - my_lateral) < CLEARANCE and forward_distance < nearest_blocker:
			nearest_blocker = forward_distance
			blocker_lane = lateral
	lane_hold = maxf(0.0, lane_hold - delta)
	if nearest_blocker < INF and lane_hold <= 0.0:
		desired_lane = choose_pass_lane(my_lateral, blocker_lane, traffic_lanes)
		lane_hold = 2.0
	elif nearest_blocker == INF and lane_hold <= 0.0:
		desired_lane = PROFILE_LANES[profile]
		if not pickup.is_empty() and on_road:
			var candidate := clampf(float(pickup.get("lane", desired_lane)), -2.0, 2.0)
			var clear := true
			for traffic in traffic_lanes:
				if absf(candidate - traffic) < CLEARANCE:
					clear = false
					break
			if clear:
				desired_lane = candidate
				pickup_target = String(pickup.get("id", ""))
	lane = move_toward(lane, desired_lane, 4.0 * delta)
	var look_distance := clampf(4.0 + speed * 0.23, 4.0, 9.0)
	if lane_hold > 0.0:
		look_distance = minf(look_distance, 5.0)
	elif not pickup_target.is_empty():
		look_distance = minf(look_distance, maxf(2.0, float(pickup.get("distance", look_distance))))
	var look := ahead(path, sample, look_distance)
	var look_normal := Vector3(look.tangent.z, 0, -look.tangent.x)
	var target := look.point + look_normal * lane - position
	var error := turn_error(motor.heading, target)
	# The motor decreases heading for positive steer; invert the heading error.
	command.steer = clampf(-error * 2.7, -1.0, 1.0)
	var future := ahead(path, sample, 13.0)
	var bend := acos(clampf(sample.tangent.dot(future.tangent), -1.0, 1.0))
	var desired_speed := PROFILE_SPEEDS[profile] * lerpf(1.0, 0.62, clampf(bend / 0.85, 0.0, 1.0))
	desired_speed *= lerpf(1.0, 0.5, clampf(absf(error) / 1.5, 0.0, 1.0))
	if nearest_blocker < 9.0:
		# Allow enough time to establish lateral clearance rather than accelerating into a stopped car.
		desired_speed = minf(desired_speed, clampf((nearest_blocker - 2.7) * 1.8, 1.4, 10.0))
		if nearest_blocker < 4.0 and absf(my_lateral - desired_lane) > 0.7:
			desired_speed = minf(desired_speed, 2.5)
	if motor.velocity.dot(motor.forward()) > desired_speed + 1.5:
		command.brake = 0.55
	else:
		command.throttle = clampf(desired_speed / (motor.road_speed if on_road else motor.dirt_speed), 0.12, 1.0)
	return command

static func choose_pass_lane(my_lateral: float, blocker_lane: float, traffic_lanes: Array[float]) -> float:
	var best := -PASS_LANE
	var best_score := -INF
	for candidate in [-PASS_LANE, 0.0, PASS_LANE]:
		var clearance := absf(candidate - blocker_lane)
		for traffic in traffic_lanes:
			clearance = minf(clearance, absf(candidate - traffic))
		# Clearance dominates convenience; when equally clear prefer the nearest lane.
		var score := minf(clearance, CLEARANCE + 0.25) * 4.0 - absf(candidate - my_lateral) * 0.35
		if score > best_score:
			best_score = score
			best = candidate
	return best

func observe_motion(previous: Vector3, current: Vector3, delta: float) -> void:
	if delta <= 0.0 or reverse_remaining > 0.0:
		return
	if previous.distance_to(current) / delta < 1.0:
		stuck_time += delta
	else:
		stuck_time = 0.0
