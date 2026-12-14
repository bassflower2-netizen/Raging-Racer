extends SceneTree
const Drivers = preload("res://scripts/driver_catalog.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const EXPECTED: Array = [[15,10,20,15,10,-5],[5,5,25,10,15,10],[-5,-10,20,10,15,25],[0,5,10,20,20,20],[20,15,20,10,10,0],[15,25,15,15,10,5],[5,0,10,20,25,10],[-10,-10,15,15,20,30],[15,5,25,15,10,5],[15,15,20,20,15,5],[10,20,20,15,15,10],[15,15,20,15,10,15]]
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	var entries := Drivers.drivers()
	check(entries.size() == 12, "twelve canonical drivers loaded")
	for i in range(12):
		var id := "D%02d" % (i + 1)
		var d := Drivers.driver(id)
		check(not d.is_empty(), "driver exists " + id)
		if d.is_empty():
			continue
		check(d["signature_vehicle"] == "V%02d" % (i + 1), "signature vehicle reference")
		check(d["home_world"] == "P%02d" % (i + 1), "home world reference")
		for j in range(Drivers.BONUS_KEYS.size()):
			check(d["bonuses_percent"][Drivers.BONUS_KEYS[j]] == EXPECTED[i][j], "exact canonical percent " + id + "/" + Drivers.BONUS_KEYS[j])
	check(Drivers.driver("D04").get("name") == "GameBlamer „Schlacke“ Roth", "GameBlamer canonical name")
	check(Drivers.driver("D05").get("name") == "Dennis „Flutwelle“ Voss", "Dennis canonical name")
	check(Drivers.driver("bad").is_empty(), "unknown driver")
	var copy := Drivers.driver("D04")
	if not copy.is_empty():
		copy["bonuses_percent"]["defense"] = 999
		check(Drivers.driver("D04")["bonuses_percent"]["defense"] == 20, "deep copy preserves canonical values")
	var triples := Drivers.all_triples()
	var seen: Dictionary = {}
	for t: Dictionary in triples:
		var key: String = t["driver"] + "/" + t["vehicle"] + "/" + t["world"]
		seen[key] = true
	check(triples.size() == 1728 and seen.size() == 1728, "all independent triples unique")
	check(seen.has("D04/V12/P10") and seen.has("D05/V01/P08"), "cross-signature triples allowed")
	var race: Race = RaceScene.instantiate() as Race
	check(race.configure_selection("V12", "P10", "D04"), "independent race selection")
	check(not race.configure_selection("V01", "P01", "bad"), "invalid driver rejected before scene")
	check(race.selected_driver_id == "D04" and race.selected_vehicle_id == "V12", "invalid selection atomic")
	race.free()
	if failures == 0:
		print("PASS: driver catalog tests")
	quit(0 if failures == 0 else 1)
