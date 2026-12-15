extends SceneTree
const Hazards = preload("res://scripts/world_hazards.gd")
const Pulse = preload("res://scripts/arc_pulse.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const RaceInput = preload("res://scripts/race_input.gd")
const Director = preload("res://scripts/race_director.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var model := Hazards.new()
	var path: Array[Vector3] = []
	for i in range(80):
		var angle := TAU * float(i) / 80.0
		path.append(Vector3(35.0 * cos(angle), 0.0, 23.0 * sin(angle)))
	var ids: Array[String] = ["V04", "V12", "V01", "V02"]
	model.configure("P04", path, ids)
	check(model.centers.size() == 2 and model.label() == "HEAT", "two heat zones")
	check(model.rate_for("V04") == 3.0 and model.rate_for("V12") == 12.0 and model.rate_for("V01") == 6.0, "heat resistance")
	var combat := Pulse.new()
	combat.reset(4)
	var center := model.centers[0]
	var outside := Vector3.ZERO
	var positions: Array[Vector3] = [center, center, center, outside]
	for i in range(60):
		model.step(1.0 / 60.0, positions, combat)
	check(combat.shields == [97, 88, 94, 100], "one second damage, resistance and outside")
	check(model.damage_taken == [3, 12, 6, 0] and combat.hits == 0, "environment damage not weapon hits")
	model.step(0.1, positions, combat)
	positions[0] = outside
	model.step(0.1, positions, combat)
	check(model.fraction[0] == 0.0 and not model.inside[0], "leaving clears fractional exposure")
	combat.protection_time[1] = 1.0
	var before: int = combat.shields[1]
	model.step(0.5, positions, combat)
	check(combat.shields[1] == before and model.fraction[1] == 0.0, "restart protection blocks exposure")
	combat.protection_time[1] = 0.0
	combat.shields[1] = 1
	model.step(0.2, positions, combat)
	check(combat.is_disabled(1) and combat.shutdowns[1] == 1, "environment uses shared shutdown")
	check(combat.hits == 0, "no invented weapon hit")
	var total: int = model.damage_taken[1]
	model.step(1.0, positions, combat)
	check(model.damage_taken[1] == total and combat.shutdowns[1] == 1, "offline damage cannot accumulate")
	model.reset()
	check(model.damage_taken == [0, 0, 0, 0] and model.fraction == [0.0, 0.0, 0.0, 0.0], "reset clears exposure")
	model.configure("P07", path, ids)
	check(model.rate_for("V07") == 4.0 and model.rate_for("V03") == 10.4 and model.rate_for("V12") == 16.0, "corrosion resistance")
	model.configure("P01", path, ids)
	check(not model.active() and model.rate_for("V12") == 0.0, "other world unchanged")
	for pair in [["V04", "P04", "D04", "HEAT", 3], ["V07", "P07", "D07", "CORROSION", 4]]:
		var scene: Race = RaceScene.instantiate() as Race
		check(scene.configure_selection(pair[0], pair[1], pair[2]), "hazard world selection")
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.ai_combat_enabled = false
		check(scene.hazard_markers.size() == 2 and scene.hazards.label() == pair[3], "visible zone markers")
		scene.player.position = scene.hazards.centers[0] + Vector3.UP * 0.12
		scene.rivals[1].position = scene.hazards.centers[1] + Vector3.UP * 0.12
		var start_shield: int = scene.combat.shields[0]
		var rival_shield: int = scene.combat.shields[2]
		scene.step_combat(1.0, false)
		check(scene.combat.shields[0] == start_shield, "countdown freezes hazard damage")
		scene.director.phase = Director.Phase.RUNNING
		await physics_frame
		await physics_frame
		scene.step_combat(1.0, false)
		check(scene.combat.shields[0] == start_shield - int(pair[4]), "player specialist damage in scene")
		check(scene.combat.shields[2] == rival_shield - floori(scene.hazards.rate_for(scene.rival_vehicle_ids[1])), "rival uses same environmental rule")
		scene.update_hud()
		check(scene.hud.text.contains("EXPOSED") and scene.hud.text.contains(pair[3]), "HUD exposure")
		scene.director.phase = Director.Phase.PLAYER_FINISHED
		var frozen: int = scene.combat.shields[0]
		scene.step_combat(1.0, false)
		check(scene.combat.shields[0] == frozen, "finish freezes hazard")
		scene.reset_player()
		check(scene.combat.shields[0] == start_shield and scene.hazards.damage_taken[0] == 0, "scene reset restores driver shield and clears hazard counter")
		scene.queue_free()
		await process_frame
	if failures == 0:
		print("PASS: world hazard tests")
	quit(0 if failures == 0 else 1)
