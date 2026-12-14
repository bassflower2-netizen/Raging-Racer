extends SceneTree
const Catalog = preload("res://scripts/content_catalog.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	var vehicles := Catalog.vehicles()
	var worlds := Catalog.worlds()
	check(vehicles.size() == 12 and worlds.size() == 12, "exact canonical roster size")
	var ids: Dictionary = {}
	var homes: Dictionary = {}
	var challenges: Dictionary = {}
	for w: Dictionary in worlds:
		check(not ids.has(w["id"]), "unique world id")
		ids[w["id"]] = true
		check(not challenges.has(w["challenge"]), "unique world challenge")
		challenges[w["challenge"]] = true
		check(not String(w["environment"]).is_empty(), "world environment")
	for v: Dictionary in vehicles:
		check(not ids.has(v["id"]), "unique vehicle id")
		ids[v["id"]] = true
		check(not homes.has(v["home"]), "unique home")
		homes[v["home"]] = true
		check(not Catalog.world(v["home"]).is_empty(), "home exists")
		for field in ["name", "construction", "appearance", "drive_mode", "home_fit", "defense_and_rear"]:
			check(not String(v[field]).is_empty(), "required vehicle field " + field)
		for field in ["offense", "defense", "rear"]:
			check(not String(v[field]["kind"]).is_empty(), "required equipment " + field)
		for tag in v["strengths"]:
			check(challenges.has(tag) and not tag in v["weaknesses"], "valid nonconflicting strength")
		for tag in v["weaknesses"]:
			check(challenges.has(tag), "valid weakness")
		check(Catalog.assess(v["id"], v["home"])["fit"] == "advantage", "home specialization")
	check(Catalog.world("P08")["gravity_factor"] == 3, "Baryon triple gravity canon")
	check(Catalog.vehicle("V05")["drive_mode"] == "amphibious_hydrofoil", "Hydro-Dart identity")
	check(Catalog.vehicle("V06")["drive_mode"] == "antigravity", "Gale-Phantom identity")
	check(Catalog.vehicle("V02")["drive_mode"] == "spikes_and_skids", "Cryo-Fang text precedence")
	check(Catalog.world("P12")["name"] == "Aethelgard", "text world name")
	check(Catalog.assess("V12", "P03")["fit"] == "disadvantage", "provisional wet street car in mud")
	check(Catalog.assess("V02", "P09")["fit"] == "unassessed", "unknown is not neutral")
	check(Catalog.assess("missing", "P01").is_empty(), "invalid vehicle")
	check(Catalog.assess("V01", "missing").is_empty(), "invalid world")
	var copy := Catalog.vehicle("V01")
	copy["offense"]["kind"] = "changed"
	check(Catalog.vehicle("V01")["offense"]["kind"] != "changed", "deep copy prevents mutation")
	var pairs := Catalog.all_pairs()
	var seen: Dictionary = {}
	var count: Dictionary = {"advantage": 0, "disadvantage": 0, "unassessed": 0}
	for pair: Dictionary in pairs:
		var key: String = pair["vehicle"] + "/" + pair["world"]
		check(not seen.has(key), "unique combination")
		seen[key] = true
		check(pair["provisional"] == true, "not final balance")
		count[pair["fit"]] += 1
	check(pairs.size() == 144 and seen.size() == 144, "all 144 combinations")
	check(count["advantage"] > 12 and count["disadvantage"] > 0 and count["unassessed"] > 0, "meaningful provisional coverage")
	print("Catalog fit: ", count)
	if failures == 0:
		print("PASS: content catalog tests")
	quit(0 if failures == 0 else 1)
