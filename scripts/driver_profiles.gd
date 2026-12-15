extends RefCounted
## Composition from immutable base values. All six canonical percentages are applied once.
const Drivers = preload("res://scripts/driver_catalog.gd")
const Drive = preload("res://scripts/arcade_drive.gd")
const Pulse = preload("res://scripts/arc_pulse.gd")
const Weapons = preload("res://scripts/weapon_profiles.gd")
const Surfaces = preload("res://scripts/drive_profiles.gd")

static func factor(driver: Dictionary, key: String) -> float:
	if driver.is_empty():
		return 1.0
	return 1.0 + float(driver["bonuses_percent"][key]) / 100.0

static func driving(base: Dictionary, driver_id: String) -> Dictionary:
	var p := base.duplicate(true)
	if driver_id.is_empty():
		return p
	var d := Drivers.driver(driver_id)
	if d.is_empty():
		return p
	# Unsupported chassis/world pairs use the explicitly neutral prototype baseline.
	# Bonuses do not grant any special propulsion or environmental resistance.
	var speed := factor(d, "top_speed")
	var accel := factor(d, "acceleration")
	var grip := factor(d, "handling")
	p["speed"] = float(base.get("speed", Drive.ROAD_SPEED)) * speed
	p["dirt"] = float(base.get("dirt", Drive.DIRT_SPEED)) * speed
	p["accel"] = float(base.get("accel", Drive.ACCELERATION)) * accel
	p["grip"] = float(base.get("grip", Drive.ROAD_GRIP)) * grip
	p["dirt_grip"] = float(base.get("dirt_grip", Drive.DIRT_GRIP)) * grip
	return p

static func combat(driver_id: String, vehicle_id: String = "") -> Dictionary:
	var d := Drivers.driver(driver_id) if not driver_id.is_empty() else {}
	var p := Weapons.profile(vehicle_id)
	p["cooldown"] = float(p.get("cooldown", Pulse.COOLDOWN)) / factor(d, "offense")
	p["damage"] = roundi(float(p.get("damage", Pulse.DAMAGE)) * factor(d, "weapon_strength"))
	p["shield"] = roundi(float(Pulse.MAX_SHIELD) * factor(d, "defense"))
	return p

static func rival_ids(player_id: String, count: int) -> Array[String]:
	var result: Array[String] = []
	if player_id.is_empty():
		for i in range(count):
			result.append("")
		return result
	var roster := Drivers.drivers()
	var start := -1
	for i in range(roster.size()):
		if roster[i]["id"] == player_id:
			start = i
			break
	if start < 0:
		return result
	# Deterministic independent assignment for the prototype, no signature restriction.
	for i in range(mini(count, roster.size() - 1)):
		result.append(String(roster[(start + i + 1) % roster.size()]["id"]))
	return result
