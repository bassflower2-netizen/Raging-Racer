extends RefCounted
## Single canonical data source, explicitly included in exported PCK.
const Catalog = preload("res://scripts/content_catalog.gd")
const DATA_PATH: String = "res://data/drivers.json"
const BONUS_KEYS: Array[String] = ["acceleration", "top_speed", "handling", "offense", "weapon_strength", "defense"]
static var cached: Array = []

static func load_entries() -> bool:
	if not cached.is_empty():
		return true
	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("Cannot open driver catalog: " + DATA_PATH)
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Invalid driver catalog document")
		return false
	var entries: Variant = parsed.get("drivers")
	if parsed.get("schema_version") != 1 or not entries is Array or entries.size() != 12:
		push_error("Invalid driver catalog schema or count")
		return false
	var ids: Dictionary = {}
	for entry in entries:
		if not entry is Dictionary:
			push_error("Invalid driver entry")
			return false
		for field in ["id", "name", "signature_vehicle", "home_world", "biography", "strengths", "weaknesses", "visual_reference"]:
			if not entry.get(field) is String or String(entry.get(field)).is_empty():
				push_error("Missing driver field: " + field)
				return false
		var id: String = entry["id"]
		if ids.has(id) or Catalog.vehicle(entry["signature_vehicle"]).is_empty() or Catalog.world(entry["home_world"]).is_empty():
			push_error("Invalid driver references: " + id)
			return false
		ids[id] = true
		var bonuses: Variant = entry.get("bonuses_percent")
		if not bonuses is Dictionary or bonuses.size() != BONUS_KEYS.size():
			push_error("Invalid driver bonuses: " + id)
			return false
		for key in BONUS_KEYS:
			var value: Variant = bonuses.get(key)
			if not (value is float or value is int):
				push_error("Nonnumeric driver bonus: " + id + "/" + key)
				return false
			if float(value) != floorf(float(value)):
				push_error("Noninteger driver bonus: " + id + "/" + key)
				return false
		if not entry.get("specialties") is Dictionary:
			push_error("Missing driver specialties: " + id)
			return false
	# Commit only a fully validated catalog.
	cached = entries
	return true

static func drivers() -> Array:
	return cached.duplicate(true) if load_entries() else []

static func driver(id: String) -> Dictionary:
	if not load_entries():
		return {}
	for entry: Dictionary in cached:
		if entry["id"] == id:
			return entry.duplicate(true)
	return {}

static func all_triples() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var vehicles := Catalog.vehicles()
	var worlds := Catalog.worlds()
	for d: Dictionary in drivers():
		for v: Dictionary in vehicles:
			for w: Dictionary in worlds:
				result.append({"driver": d["id"], "vehicle": v["id"], "world": w["id"]})
	return result

static func format_bonuses(entry: Dictionary) -> String:
	if entry.is_empty():
		return ""
	var b: Dictionary = entry["bonuses_percent"]
	return "Beschl. %+d%% | Tempo %+d%% | Handling %+d%% | Offensive %+d%% | Waffenstärke %+d%% | Defensive %+d%%" % [int(b["acceleration"]), int(b["top_speed"]), int(b["handling"]), int(b["offense"]), int(b["weapon_strength"]), int(b["defense"])]
