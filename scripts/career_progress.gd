extends RefCounted
## Career qualification/wallet with validated snapshot serialization. No file IO yet.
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

# Preserve integer types through Godot Variant serialization (not JSON floats).
func snapshot() -> Dictionary:
	return {"schema_version": 1, "world_points": _world_points.duplicate(true),
		"posted_races": _posted_races.duplicate(true), "credits": _credits,
		"session_serial": _session_serial}

## Validate all fields before changing any live state.
func restore_snapshot(data: Dictionary) -> bool:
	if not data.get("schema_version") is int or data.get("schema_version") != 1:
		return false
	var points: Variant = data.get("world_points")
	var posted: Variant = data.get("posted_races")
	var credits: Variant = data.get("credits")
	var serial: Variant = data.get("session_serial")
	if not points is Dictionary or not posted is Dictionary or not credits is int or not serial is int:
		return false
	if credits < 0 or serial < 0 or serial == 9223372036854775807:
		return false
	for world in points:
		if not world is String or Catalog.world(world).is_empty():
			return false
		if not points[world] is int or points[world] < 0:
			return false
	for id in posted:
		if not id is String or id.strip_edges().is_empty() or not posted[id] is bool or not posted[id]:
			return false
		if id.begins_with("career-"):
			var parts := String(id).trim_prefix("career-").split(":")
			if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
				return false
			if parts[0].to_int() <= 0 or parts[0].to_int() > serial or parts[1].to_int() <= 0:
				return false
	_world_points = points.duplicate(true)
	_posted_races = posted.duplicate(true)
	_credits = credits
	_session_serial = serial
	return true
