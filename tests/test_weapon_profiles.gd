extends SceneTree
const Weapons = preload("res://scripts/weapon_profiles.gd")
const Drivers = preload("res://scripts/driver_profiles.gd")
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
	var supported := 0
	for i in range(1, 13):
		var id := "V%02d" % i
		var base := Weapons.profile(id)
		if not base.is_empty():
			supported += 1
		for j in range(1, 13):
			var driver := "D%02d" % j
			var neutral := Drivers.combat(driver)
			var p := Drivers.combat(driver, id)
			check(p["shield"] == neutral["shield"], "driver shield unchanged")
			if base.is_empty():
				check(p == neutral, "placeholder exact baseline")
			else:
				check(is_equal_approx(float(p["cooldown"]), float(base["cooldown"]) * float(neutral["cooldown"]) / Pulse.COOLDOWN), "offense applied once")
				check(p["speed"] == base["speed"] and p["range"] == base["range"], "weapon fixed travel")
	check(supported == 5, "five individual weapon prototypes")
	var cryo := Drivers.combat("D04", "V02")
	var hydro := Drivers.combat("D04", "V05")
	check(cryo["damage"] == 12 and hydro["damage"] == 17, "GameBlamer strength composition")
	check(float(cryo["cooldown"]) < float(hydro["cooldown"]), "distinct rate")
	check(float(cryo["speed"]) > float(hydro["speed"]), "distinct bolt velocity")
	var copy := Weapons.profile("V02")
	copy["damage"] = 999
	check(Weapons.profile("V02")["damage"] == 10, "immutable base")
	for pair in [["V02", "P02"], ["V05", "P05"]]:
		var scene: Race = RaceScene.instantiate() as Race
		check(scene.configure_selection(pair[0], pair[1], "D04"), "cross-signature selection")
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.ai_combat_enabled = false
		var p := Drivers.combat("D04", pair[0])
		check(scene.combat.weapon_name(0) == p["weapon_name"], "player weapon configured")
		check(scene.combat.weapon_name(1) == Weapons.name_for(scene.rival_vehicle_ids[0]), "AI chassis weapon configured")
		check(scene.hud.text.contains(p["weapon_name"]), "HUD displays weapon")
		scene.step_combat(1.0, true)
		check(scene.combat.fired == 0, "countdown blocked")
		scene.director.phase = Director.Phase.RUNNING
		scene.player.position = Vector3(0, 0.12, 0)
		scene.rivals[0].position = Vector3(0, 0.12, 8)
		scene.rivals[1].position = Vector3(-8, 0.12, 0)
		scene.rivals[2].position = Vector3(8, 0.12, 0)
		scene.drive.reset(0.0)
		await physics_frame
		await physics_frame
		var before: int = scene.combat.shields[1]
		scene.step_combat(0.01, true)
		check(scene.combat.fired == 1 and scene.combat.shots.size() == 1, "projectile created")
		if not scene.combat.shots.is_empty():
			var shot := scene.combat.shots[0]
			check(shot.speed == p["speed"] and shot.remaining == p["range"] and shot.damage == p["damage"], "launch snapshot")
			check(shot.visual.mesh is BoxMesh, "distinct pulse visual")
		scene.step_combat(0.1, true)
		scene.step_combat(0.05, false)
		check(scene.combat.fired == 1 and scene.combat.hits == 1 and scene.combat.shields[1] == before - int(p["damage"]), "swept hit and cooldown")
		check(scene.combat.shields[0] == 120, "owner excluded")
		scene.combat.reset(4)
		# An autonomous opponent on both selected worlds uses its own laser.
		scene.rival_drives[0].reset(PI)
		scene.rival_drives[1].reset(-PI / 2.0)
		scene.rival_drives[2].reset(PI / 2.0)
		scene.ai_combat_enabled = true
		scene.step_combat(0.01, false)
		check(scene.combat.fired_by[1] == 1 and scene.combat.fired_by[0] == 0, "AI fires own weapon")
		scene.step_combat(0.15, false)
		check(scene.combat.shields[0] == 120 - scene.combat.shot_damage(1), "AI damage uses own driver")
		scene.ai_combat_enabled = false
		scene.combat.reset(4)
		scene.barrier(Vector3(0, 0, 4), PI / 2.0, 4.0)
		await physics_frame
		await physics_frame
		scene.step_combat(0.01, true)
		scene.step_combat(0.4, false)
		check(scene.combat.hits == 0 and scene.combat.shields[1] == before and scene.combat.shots.is_empty(), "wall blocks pulse")
		scene.combat.reset(4)
		scene.drive.reset(PI)
		scene.step_combat(0.01, true)
		scene.step_combat(1.0, false)
		check(scene.combat.shots.is_empty() and scene.combat.hits == 0, "miss expires")
		scene.reset_player()
		check(scene.combat.fired == 0 and scene.combat.weapon_name(0) == p["weapon_name"] and scene.combat.shields[0] == 120, "reset retains loadout")
		scene.queue_free()
		await process_frame
	if failures == 0:
		print("PASS: weapon profile tests")
	quit(0 if failures == 0 else 1)
