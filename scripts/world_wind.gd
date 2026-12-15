extends RefCounted
## Local fictional planar gusts. No vertical lift or real wind simulation.
const RADIUS: float = 7.5
const BASE_ACCEL: float = 2.8
const GUST_ACCEL: float = 1.4
const PERIOD: float = 4.0
const RESISTANCE: Dictionary = {"V06": 0.2, "V08": 0.55, "V04": 0.75}
var centers: Array[Vector3] = []

func configure(world: String, track: Array[Vector3]) -> void:
	centers.clear()
	if world == "P06" and track.size() >= 80:
		centers.append(track[20])
		centers.append(track[60])

func active() -> bool:
	return not centers.is_empty()

func exposure(position: Vector3) -> float:
	var weight := 0.0
	for center in centers:
		var distance := Vector2(position.x - center.x, position.z - center.z).length()
		weight = maxf(weight, clampf(1.0 - distance / RADIUS, 0.0, 1.0))
	return weight

func susceptibility(vehicle_id: String) -> float:
	return float(RESISTANCE.get(vehicle_id, 1.0))

func gust_strength(race_time: float) -> float:
	return BASE_ACCEL + GUST_ACCEL * sin(TAU * race_time / PERIOD)

func lateral_acceleration(position: Vector3, race_time: float, vehicle_id: String, heading: Vector2) -> Vector2:
	if heading.length_squared() < 0.000001:
		return Vector2.ZERO
	var axis := heading.normalized()
	var gust := Vector2(gust_strength(race_time), 0.0)
	var lateral := gust - axis * gust.dot(axis)
	return lateral * exposure(position) * susceptibility(vehicle_id)

## Called after motor damping, before collision sweep; same rule for every racer.
func adjust(velocity: Vector2, position: Vector3, race_time: float, vehicle_id: String, heading: Vector2, delta: float, cap: float) -> Vector2:
	var force := lateral_acceleration(position, race_time, vehicle_id, heading)
	if delta <= 0.0 or force == Vector2.ZERO:
		return velocity
	return (velocity + force * delta).limit_length(cap)
