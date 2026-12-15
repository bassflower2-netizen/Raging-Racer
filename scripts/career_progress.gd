extends RefCounted
## In-memory qualification/wallet prototype. No save or UI yet.
const Catalog = preload("res://scripts/content_catalog.gd")
const Points = preload("res://scripts/career_points.gd")
const Ledger = preload("res://scripts/race_ledger.gd")
var _world_points: Dictionary = {}
var _posted_races: Dictionary = {}
var _credits: int = 0
var _session_serial: int = 0

## Allocate unique session prefixes within this career state; callers cannot reuse them.
func allocate_session_id() -> String:
	_session_serial += 1
	return "career-%d" % _session_serial

func points_for(world_id: String) -> int:
	return int(_world_points.get(world_id, 0))

func total_credits() -> int:
	return _credits

func is_qualified(world_id: String) -> bool:
	return not Catalog.world(world_id).is_empty() and Points.qualified(points_for(world_id))

func post_result(ledger: Ledger) -> bool:
	if ledger == null:
		return false
	var result := ledger.career_result()
	if result.is_empty() or _posted_races.has(result["race_id"]):
		return false
	var world: String = result["world_id"]
	_world_points[world] = points_for(world) + int(result["points"])
	_credits += int(result["credits"])
	_posted_races[result["race_id"]] = true
	return true

func spend(amount: int) -> bool:
	if amount <= 0 or amount > _credits:
		return false
	_credits -= amount
	return true
