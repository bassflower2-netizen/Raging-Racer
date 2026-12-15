extends RefCounted
## Bounded arcade jump state, not free flight or a full 3D suspension simulation.
const BASE_GRAVITY: float = 9.81
const FACTORS: Dictionary = {"P08": 3.0, "P10": 1.0, "P11": 0.4}
const GROUND_Y: float = 0.12
const MAX_HEIGHT: float = 0.65
const LAUNCH_SPEED: float = 2.2
const MIN_DRIVE_SPEED: float = 5.0
const RADIUS: float = 2.5
var world_id: String = ""
var centers: Array[Vector3] = []
var vehicle_ids: Array[String] = []
var heights: Array[float] = []
var vertical_speeds: Array[float] = []
var was_inside: Array[bool] = []
var jumps: Array[int] = []
var landings: Array[int] = []

func configure(world: String, track: Array[Vector3], vehicles: Array[String]) -> void:
	world_id = world
	vehicle_ids.assign(vehicles)
	centers.clear()
	if FACTORS.has(world_id) and track.size() >= 80:
		centers.append(track[15])
		centers.append(track[45])
	reset()

func active() -> bool:
	return not centers.is_empty()

func factor() -> float:
	return float(FACTORS.get(world_id, 1.0))

func acceleration_for(vehicle_id: String) -> float:
	# RCS-inspired extra downward acceleration, not a change to planetary gravity.
	return BASE_GRAVITY * factor() + (2.0 if world_id == "P11" and vehicle_id == "V11" else 0.0)

func launch_for(vehicle_id: String) -> float:
	# Baryon suspension and Rubicon bumps are separate world rules.
	if world_id == "P10":
		return 2.8 if vehicle_id == "V10" else 3.2
	return LAUNCH_SPEED * (0.75 if world_id == "P08" and vehicle_id == "V08" else 1.0)

func landing_retention(vehicle_id: String) -> float:
	if world_id != "P10":
		return 1.0
	return 0.96 if vehicle_id == "V10" else 0.78

func reset() -> void:
	heights.clear()
	vertical_speeds.clear()
	was_inside.clear()
	jumps.clear()
	landings.clear()
	for i in range(vehicle_ids.size()):
		heights.append(0.0)
		vertical_speeds.append(0.0)
		was_inside.append(false)
		jumps.append(0)
		landings.append(0)

func contains(position: Vector3) -> bool:
	for center in centers:
		if Vector2(position.x - center.x, position.z - center.z).length_squared() <= RADIUS * RADIUS:
			return true
	return false

## Entry-triggered jump. Ground plane is explicit; the height cap is below the
## overlap height of the existing planar car hulls and track barriers.
func step(id: int, position: Vector3, speed: float, delta: float) -> float:
	if not active() or id < 0 or id >= heights.size() or delta <= 0.0:
		return 0.0
	var inside := contains(position)
	if inside and not was_inside[id] and heights[id] <= 0.0 and speed >= MIN_DRIVE_SPEED:
		vertical_speeds[id] = launch_for(vehicle_ids[id])
		jumps[id] += 1
	was_inside[id] = inside
	if heights[id] <= 0.0 and vertical_speeds[id] <= 0.0:
		return 0.0
	var g := acceleration_for(vehicle_ids[id])
	var next_height := heights[id] + vertical_speeds[id] * delta - 0.5 * g * delta * delta
	vertical_speeds[id] -= g * delta
	if next_height <= 0.0:
		heights[id] = 0.0
		vertical_speeds[id] = 0.0
		landings[id] += 1
	elif next_height >= MAX_HEIGHT:
		heights[id] = MAX_HEIGHT
		vertical_speeds[id] = minf(0.0, vertical_speeds[id])
	else:
		heights[id] = next_height
	return heights[id]
