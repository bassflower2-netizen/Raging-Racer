extends SceneTree
const Weapons = preload("res://scripts/weapon_profiles.gd")
const Profiles = preload("res://scripts/driver_profiles.gd")
const Drivers = preload("res://scripts/driver_catalog.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const Director = preload("res://scripts/race_director.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	for id in ["V03", "V06", "V11"]:
		var base := Weapons.profile(id)
		for j in range(1, 13):
			var driver := "D%02d" % j
			var d := Drivers.driver(driver)
			var p := Profiles.combat(driver, id)
			check(p["damage"] == roundi(float(base["damage"]) * Profiles.factor(d, "weapon_strength")), "damage composed exactly once")
			check(is_equal_approx(float(p["cooldown"]), float(base["cooldown"]) / Profiles.factor(d, "offense")), "cooldown composed exactly once")
			check(p["shield"] == Profiles.combat(driver)["shield"], "defense unchanged")
	var heavy := Weapons.profile("V03")
	var rotary := Weapons.profile("V06")
	var vacuum := Weapons.profile("V11")
	check(heavy["damage"] > vacuum["damage"] and vacuum["damage"] > rotary["damage"], "distinct damage")
	check(rotary["cooldown"] < vacuum["cooldown"] and vacuum["cooldown"] < heavy["cooldown"], "distinct cadence")
	check(vacuum["range"] > rotary["range"] and vacuum["range"] > heavy["range"], "vacuum range")
	for pair in [["V03", "P03", 0.21], ["V06", "P06", 0.13], ["V11", "P11", 0.15]]:
		var scene: Race = RaceScene.instantiate() as Race
		check(scene.configure_selection(pair[0], pair[1], "D04"), "independent driver selection")
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.ai_combat_enabled = false
		var p := Profiles.combat("D04", pair[0])
		check(scene.combat.weapon_name(0) == p["weapon_name"] and scene.hud.text.contains(p["weapon_name"]), "active weapon and HUD")
		var slot: int = scene.rival_vehicle_ids.find(pair[0])
		check(slot >= 0, "matching AI chassis")
		if slot < 0:
			scene.queue_free()
			await process_frame
			continue
		var y := 0.44 if pair[0] == "V06" else 0.12
		scene.player.position = Vector3(0, y, 0)
		var other := 0
		for i in range(scene.rivals.size()):
			if i == slot:
				scene.rivals[i].position = Vector3(0, y, 6)
				scene.rival_drives[i].reset(PI)
			else:
				var side := -1.0 if other == 0 else 1.0
				scene.rivals[i].position = Vector3(side * 9.0, 0.12, 0)
				scene.rival_drives[i].reset(side * PI / 2.0)
				other += 1
		scene.drive.reset(0.0)
		scene.step_combat(1.0, true)
		check(scene.combat.fired == 0, "countdown blocked")
		scene.director.phase = Director.Phase.RUNNING
		await physics_frame
		await physics_frame
		var target := slot + 1
		var before: int = scene.combat.shields[target]
		scene.step_combat(0.01, true)
		check(scene.combat.shots.size() == 1 and scene.combat.fired == 1, "one plasma impulse")
		if not scene.combat.shots.is_empty():
			var shot := scene.combat.shots[0]
			var sphere := shot.visual.mesh as SphereMesh
			check(sphere != null and is_equal_approx(sphere.radius, float(p["orb_radius"])), "individual orb visual")
			check(shot.speed == p["speed"] and shot.remaining == p["range"] and shot.damage == p["damage"], "launch snapshot")
		scene.step_combat(0.01, true)
		scene.step_combat(float(pair[2]), false)
		check(scene.combat.fired == 1 and scene.combat.hits == 1 and scene.combat.shields[target] == before - int(p["damage"]), "real swept damage and cooldown")
		check(scene.combat.shields[0] == 120, "owner excluded")
		scene.combat.reset(4)
		scene.ai_combat_enabled = true
		scene.step_combat(0.01, false)
		check(scene.combat.fired_by[target] == 1 and scene.combat.fired == 1, "autonomous matching plasma weapon")
		scene.step_combat(float(pair[2]), false)
		check(scene.combat.shields[0] == 120 - scene.combat.shot_damage(target), "AI damage uses own profile")
		scene.ai_combat_enabled = false
		scene.combat.reset(4)
		scene.combat.protection_time[target] = 1.0
		scene.step_combat(0.01, true)
		scene.step_combat(float(pair[2]), false)
		check(scene.combat.shields[target] == before and scene.combat.hits == 0 and scene.combat.shots.is_empty(), "protected target absorbs without damage")
		scene.combat.reset(4)
		scene.barrier(Vector3(0, 0, 3), PI / 2.0, 4.0)
		await physics_frame
		await physics_frame
		scene.step_combat(0.01, true)
		scene.step_combat(0.4, false)
		check(scene.combat.hits == 0 and scene.combat.shields[target] == before and scene.combat.shots.is_empty(), "wall blocks plasma")
		scene.combat.reset(4)
		scene.drive.reset(PI)
		scene.step_combat(0.01, true)
		scene.step_combat(1.2, false)
		check(scene.combat.shots.is_empty() and scene.combat.hits == 0, "miss expires")
		scene.director.phase = Director.Phase.PLAYER_FINISHED
		var count: int = scene.combat.fired
		scene.step_combat(1.0, true)
		check(scene.combat.fired == count, "finish blocks firing")
		scene.reset_player()
		check(scene.combat.fired == 0 and scene.combat.weapon_name(0) == p["weapon_name"] and scene.combat.shields[0] == 120, "reset retains loadout")
		scene.queue_free()
		await process_frame
	if failures == 0:
		print("PASS: plasma weapon tests")
	quit(0 if failures == 0 else 1)
