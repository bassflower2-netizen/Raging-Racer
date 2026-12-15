extends RefCounted
## Fictional altitude controller for the Gale-Phantom chassis only.
## No free flight, gaps, terrain following or real antigravity simulation.
const GROUND_Y: float = 0.12
const STANDARD_HEIGHT: float = 0.32
const HEAVY_HEIGHT: float = 0.16
const RISE_RATE: float = 0.8
const HEAVY_RISE_RATE: float = 0.5
var world_id: String = ""
var vehicle_ids: Array[String] = []

func configure(world: String, vehicles: Array[String]) -> void:
	world_id = world
	vehicle_ids.assign(vehicles)

func enabled_for(id: int) -> bool:
	return id >= 0 and id < vehicle_ids.size() and vehicle_ids[id] == "V06"

func target_height(id: int) -> float:
	if not enabled_for(id):
		return 0.0
	return HEAVY_HEIGHT if world_id == "P08" else STANDARD_HEIGHT

func next_y(id: int, current_y: float, delta: float) -> float:
	if not enabled_for(id) or delta <= 0.0:
		return current_y
	var rate := HEAVY_RISE_RATE if world_id == "P08" else RISE_RATE
	return move_toward(current_y, GROUND_Y + target_height(id), rate * delta)
