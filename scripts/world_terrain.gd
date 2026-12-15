extends RefCounted
## Local surface patches on the flat greybox. Factors are original provisional game values.
const Drive = preload("res://scripts/arcade_drive.gd")
const RADIUS: float = 6.0
# [forward speed target, acceleration, brake, lateral grip, steering]
const PROFILES: Dictionary = {
	"P01": {"label": "DEEP SAND", "color": "ba9053", "default": [0.58, 0.60, 0.85, 0.65, 0.80],
		"special": {"V01": [0.96, 0.95, 0.95, 0.92, 0.96], "V03": [0.80, 0.80, 0.90, 0.82, 0.90], "V06": [0.90, 0.90, 0.95, 0.90, 0.95]}},
	"P02": {"label": "ICE", "color": "a6deee", "default": [1.0, 0.55, 0.35, 0.18, 0.65],
		"special": {"V02": [1.0, 0.90, 0.85, 0.78, 0.90], "V06": [1.0, 0.85, 0.80, 0.75, 0.90], "V11": [1.0, 0.70, 0.60, 0.50, 0.80]}},
	"P03": {"label": "DEEP MUD", "color": "59462f", "default": [0.42, 0.45, 0.75, 0.48, 0.70],
		"special": {"V03": [0.96, 0.95, 0.95, 0.92, 0.96], "V06": [0.92, 0.90, 0.95, 0.90, 0.95], "V07": [0.72, 0.75, 0.85, 0.75, 0.88], "V04": [0.70, 0.73, 0.85, 0.76, 0.87]}},
	"P09": {"label": "VINES", "color": "597f37", "default": [0.62, 0.65, 0.90, 0.75, 0.78],
		"special": {"V09": [0.93, 0.95, 0.98, 0.95, 0.96], "V03": [0.76, 0.80, 0.93, 0.85, 0.88], "V08": [0.78, 0.82, 0.93, 0.85, 0.85]}},
	"P10": {"label": "LOOSE GRAVEL", "color": "a17b60", "default": [0.72, 0.75, 0.78, 0.55, 0.78],
		"special": {"V10": [0.97, 0.96, 0.95, 0.93, 0.96], "V01": [0.88, 0.87, 0.90, 0.82, 0.90], "V06": [0.92, 0.90, 0.95, 0.90, 0.95], "V09": [0.90, 0.90, 0.90, 0.85, 0.92]}},
	"P12": {"label": "AQUAPLANING", "color": "427691", "default": [1.0, 0.65, 0.45, 0.32, 0.60],
		"special": {"V12": [1.0, 0.95, 0.90, 0.88, 0.95], "V05": [1.0, 0.90, 0.85, 0.80, 0.90], "V06": [1.0, 0.90, 0.90, 0.90, 0.95]}}
}
const WET_START_SPEED: float = 8.0
const WET_FULL_SPEED: float = 18.0
const REGROW_SECONDS: float = 5.0
const CUT_MIN_SPEED: float = 2.0

var world_id: String = ""
var centers: Array[Vector3] = []
var vehicle_ids: Array[String] = []
var inside: Array[bool] = []
var entries: Array[int] = []
var cuts: Array[int] = []
var regrow: Array[float] = []

func configure(world: String, track: Array[Vector3], vehicles: Array[String]) -> void:
	world_id = world
	vehicle_ids.assign(vehicles)
	centers.clear()
	if PROFILES.has(world_id) and track.size() >= 80:
		centers.append(track[20])
		centers.append(track[60])
	reset()

func active() -> bool:
	return not centers.is_empty()

func label() -> String:
	return String(PROFILES[world_id]["label"]) if active() else ""

func tint() -> Color:
	return Color(String(PROFILES[world_id]["color"])) if active() else Color.WHITE

func reset() -> void:
	inside.clear()
	entries.clear()
	cuts.clear()
	regrow.clear()
	for i in range(vehicle_ids.size()):
		inside.append(false)
		entries.append(0)
		cuts.append(0)
	for i in range(centers.size()):
		regrow.append(0.0)

func zone_for(position: Vector3) -> int:
	for i in range(centers.size()):
		var center := centers[i]
		if Vector2(position.x - center.x, position.z - center.z).length_squared() <= RADIUS * RADIUS:
			return i
	return -1

func contains(position: Vector3) -> bool:
	return zone_for(position) >= 0

func blocked(zone: int) -> bool:
	return zone >= 0 and zone < regrow.size() and regrow[zone] <= 0.0

func advance(delta: float) -> void:
	if world_id != "P09" or delta <= 0.0:
		return
	for i in range(regrow.size()):
		regrow[i] = maxf(0.0, regrow[i] - delta)

func cleared_count() -> int:
	var count := 0
	for remaining in regrow:
		if remaining > 0.0:
			count += 1
	return count

func factors(vehicle_id: String, speed: float = WET_FULL_SPEED) -> Array:
	if not active():
		return [1.0, 1.0, 1.0, 1.0, 1.0]
	var p: Dictionary = PROFILES[world_id]
	var special: Dictionary = p["special"]
	var base: Array = special.get(vehicle_id, p["default"])
	var f := base.duplicate()
	if world_id == "P12":
		var severity := clampf((speed - WET_START_SPEED) / (WET_FULL_SPEED - WET_START_SPEED), 0.0, 1.0)
		for i in range(f.size()):
			f[i] = lerpf(1.0, float(f[i]), severity)
	return f

func step(id: int, motor: Drive, position: Vector3, delta: float, throttle: float, brake: float, steer: float, handbrake: bool, on_road: bool) -> Vector2:
	if not active() or id < 0 or id >= vehicle_ids.size() or delta <= 0.0:
		return motor.step(delta, throttle, brake, steer, handbrake, on_road)
	var zone := zone_for(position)
	var exposed := zone >= 0
	if exposed and not inside[id]:
		entries[id] += 1
	inside[id] = exposed
	if not exposed:
		return motor.step(delta, throttle, brake, steer, handbrake, on_road)
	# Shared living vegetation: a moving V09 clears the entire local patch.
	# Everyone benefits until deterministic race-time regrowth.
	if world_id == "P09":
		if blocked(zone) and vehicle_ids[id] == "V09" and motor.velocity.length() >= CUT_MIN_SPEED:
			regrow[zone] = REGROW_SECONDS
			cuts[id] += 1
		if not blocked(zone):
			return motor.step(delta, throttle, brake, steer, handbrake, on_road)
	var f := factors(vehicle_ids[id], motor.velocity.length())
	var accel := motor.acceleration
	var braking := motor.braking
	var road_grip := motor.road_grip
	var dirt_grip := motor.dirt_grip
	var steering := motor.steering_scale
	var target := (motor.road_speed if on_road else motor.dirt_speed) * float(f[0])
	motor.acceleration = accel * float(f[1])
	motor.braking = braking * float(f[2])
	motor.road_grip = road_grip * float(f[3])
	motor.dirt_grip = dirt_grip * float(f[3])
	motor.steering_scale = steering * float(f[4])
	motor.step(delta, throttle * float(f[0]), brake, steer, handbrake, on_road, float(f[3]))
	# Soft ground and vegetation drag approach the local target without snapping velocity.
	# Ice deliberately retains momentum, without artificial drag.
	var speed := motor.velocity.length()
	if float(f[0]) < 1.0 and speed > target:
		motor.velocity = motor.velocity.normalized() * move_toward(speed, target, 8.0 * (1.0 - float(f[0])) * delta)
	motor.acceleration = accel
	motor.braking = braking
	motor.road_grip = road_grip
	motor.dirt_grip = dirt_grip
	motor.steering_scale = steering
	return motor.velocity * delta
