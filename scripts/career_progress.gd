extends RefCounted
## Career qualification/wallet with validated snapshot serialization. No file IO yet.
const Drivers = preload("res://scripts/driver_catalog.gd")
const Catalog = preload("res://scripts/content_catalog.gd")
const Points = preload("res://scripts/career_points.gd")
const Ledger = preload("res://scripts/race_ledger.gd")
var _world_points: Dictionary = {}
var _posted_races: Dictionary = {}
var _credits: int = 0
var _session_serial: int = 0
var _owned_vehicles: Array[String] = ["V01"]
var _upgrades: Dictionary = {}
var _last_selection: Dictionary = {"driver": "D01", "vehicle": "V01", "world": "P01"}

func last_selection() -> Dictionary:
	return _last_selection.duplicate()

func remember_selection(driver: String, vehicle: String, world: String) -> bool:
	if Drivers.driver(driver).is_empty() or not owns_vehicle(vehicle) or Catalog.world(world).is_empty():
		return false
	_last_selection = {"driver": driver, "vehicle": vehicle, "world": world}
	return true
const UPGRADE_CATEGORIES: Array[String] = ["engine", "traction", "offense", "defense"]

func upgrade_level(vehicle: String, category: String) -> int:
	return int(_upgrades.get(vehicle, {}).get(category, 0))

# First-tier test upgrade only; actual effects are a separate layer.
func purchase_upgrade(vehicle: String, category: String, price: int) -> bool:
	if not owns_vehicle(vehicle) or category not in UPGRADE_CATEGORIES or upgrade_level(vehicle, category) != 0 or not spend(price):
		return false
	if not _upgrades.has(vehicle):
		_upgrades[vehicle] = {}
	_upgrades[vehicle][category] = 1
	return true

func owned_vehicles() -> Array[String]:
	return _owned_vehicles.duplicate()

func owns_vehicle(id: String) -> bool:
	return id in _owned_vehicles

# Domain transaction; the caller must validate dealer availability and price.
func purchase_vehicle(id: String, price: int) -> bool:
	if Catalog.vehicle(id).is_empty() or owns_vehicle(id) or not spend(price):
		return false
	_owned_vehicles.append(id)
	return true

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
	return {"schema_version": 4, "last_selection": _last_selection.duplicate(), "upgrades": _upgrades.duplicate(true), "owned_vehicles": _owned_vehicles.duplicate(), "world_points": _world_points.duplicate(true),
		"posted_races": _posted_races.duplicate(true), "credits": _credits,
		"session_serial": _session_serial}

## Validate all fields before changing any live state.
func restore_snapshot(data: Dictionary) -> bool:
	if not data.get("schema_version") is int or data.get("schema_version") not in [1, 2, 3, 4]:
		return false
	var owned: Variant = data.get("owned_vehicles") if data["schema_version"] >= 2 else ["V01"]
	if not owned is Array or not "V01" in owned:
		return false
	var validated_owned: Array[String] = []
	for vehicle in owned:
		if not vehicle is String or Catalog.vehicle(vehicle).is_empty() or vehicle in validated_owned:
			return false
		validated_owned.append(vehicle)
	var upgrades: Variant = data.get("upgrades") if data["schema_version"] >= 3 else {}
	if not upgrades is Dictionary:
		return false
	for vehicle in upgrades:
		if not vehicle is String or vehicle not in validated_owned or not upgrades[vehicle] is Dictionary:
			return false
		for category in upgrades[vehicle]:
			if not category is String or category not in UPGRADE_CATEGORIES:
				return false
			if not upgrades[vehicle][category] is int or upgrades[vehicle][category] != 1:
				return false
	var selection: Variant = data.get("last_selection") if data["schema_version"] == 4 else {"driver": "D01", "vehicle": "V01", "world": "P01"}
	if not selection is Dictionary or selection.size() != 3:
		return false
	for key in ["driver", "vehicle", "world"]:
		if not selection.get(key) is String:
			return false
	if Drivers.driver(selection["driver"]).is_empty() or selection["vehicle"] not in validated_owned or Catalog.world(selection["world"]).is_empty():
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
	_last_selection = selection.duplicate()
	_upgrades = upgrades.duplicate(true)
	_owned_vehicles = validated_owned
	_world_points = points.duplicate(true)
	_posted_races = posted.duplicate(true)
	_credits = credits
	_session_serial = serial
	return true
