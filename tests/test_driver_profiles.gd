extends SceneTree
const Profiles = preload("res://scripts/driver_profiles.gd")
const Drivers = preload("res://scripts/driver_catalog.gd")
const Surface = preload("res://scripts/drive_profiles.gd")
const Drive = preload("res://scripts/arcade_drive.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const RaceInput = preload("res://scripts/race_input.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var supported := 0
	var fallback := 0
	for triplet: Dictionary in Drivers.all_triples():
		var base := Surface.resolve(triplet["vehicle"], triplet["world"])
		var driver := Drivers.driver(triplet["driver"])
		var b: Dictionary = driver["bonuses_percent"]
		var p := Profiles.driving(base, triplet["driver"])
		var fight := Profiles.combat(triplet["driver"])
		check(is_equal_approx(float(p["speed"]), float(base.get("speed", Drive.ROAD_SPEED)) * (1.0 + float(b["top_speed"]) / 100.0)), "triplet speed factor")
		check(is_equal_approx(float(p["accel"]), float(base.get("accel", Drive.ACCELERATION)) * (1.0 + float(b["acceleration"]) / 100.0)), "triplet acceleration factor")
		check(is_equal_approx(float(p["grip"]), float(base.get("grip", Drive.ROAD_GRIP)) * (1.0 + float(b["handling"]) / 100.0)), "triplet grip factor")
		check(fight["shield"] == roundi(100.0 * (1.0 + float(b["defense"]) / 100.0)), "triplet shield")
		check(fight["damage"] == roundi(18.0 * (1.0 + float(b["weapon_strength"]) / 100.0)), "triplet damage")
		check(is_equal_approx(float(fight["cooldown"]), 0.6 / (1.0 + float(b["offense"]) / 100.0)), "triplet interval")
		if base.is_empty():
			fallback += 1
			check(not p.has("mass"), "fallback does not invent chassis mass")
		else:
			supported += 1
			check(p["mass"] == base["mass"] and p["brake"] == base["brake"] and p["steer"] == base["steer"], "no duplicated handling bonus or mass changes")
	check(supported == 360 and fallback == 1368, "all combinations composed, special profiles distinguished")
	check(Profiles.driving({}, "").is_empty(), "neutral unchanged")
	check(Profiles.combat("") == {"shield": 100, "damage": 18, "cooldown": 0.6}, "neutral combat unchanged")
	var base := Surface.resolve("V01", "P01")
	var original := base.duplicate(true)
	var fast := Profiles.driving(base, "D06")
	var slow := Profiles.driving(base, "D08")
	check(float(fast["speed"]) > float(base["speed"]) and float(slow["speed"]) < float(base["speed"]), "positive and negative speed bonuses")
	check(base == original and Profiles.driving(base, "D06") == fast, "idempotent composition, immutable base")
	check(Profiles.combat("D01")["shield"] == 95, "negative defense")
	check(Profiles.combat("D08")["shield"] == 130, "positive defense")
	var scene: Race = RaceScene.instantiate() as Race
	check(scene.configure_selection("V12", "P10", "D04"), "cross-signature selection")
	root.add_child(scene)
	scene.set_physics_process(false)
	# Keep the existing isolated manual shot fixture; autonomous AI is tested separately.
	scene.ai_combat_enabled = false
	var effective := Profiles.driving(Surface.resolve("V12", "P10"), "D04")
	check(is_equal_approx(scene.drive.road_speed, float(effective["speed"])) and scene.drive.mass == 2100.0, "effective player motor")
	check(scene.rival_driver_ids == ["D05", "D06", "D07"], "distinct deterministic AI drivers")
	var ai := Profiles.driving(Surface.resolve("V01", "P10"), "D05")
	check(is_equal_approx(scene.rival_drives[0].acceleration, float(ai["accel"])), "same AI composition")
	check(scene.combat.shields == [120, 100, 105, 110], "individual shield capacities")
	check(scene.combat.shot_damage(0) == 22 and scene.combat.shot_damage(1) == 20, "individual rounded damage")
	check(is_equal_approx(scene.combat.fire_interval(0), 0.5), "GameBlamer fire rate")
	scene.step_race(3.0, RaceInput.Command.new())
	scene.player.position = Vector3(0, 0.12, 0)
	scene.rivals[0].position = Vector3(0, 0.12, 8)
	scene.rivals[1].position = Vector3(-8, 0.12, 0)
	scene.rivals[2].position = Vector3(8, 0.12, 0)
	scene.drive.reset(0.0)
	await physics_frame
	await physics_frame
	scene.step_combat(0.01, true)
	check(scene.combat.fired == 1 and is_equal_approx(scene.combat.cooldown, 0.5), "player uses own cooldown")
	scene.step_combat(0.3, false)
	check(scene.combat.shields[1] == 78 and scene.combat.shields[0] == 120, "player shot carries own damage to real rival")
	# Explicit rival fire exercises the same combat API in this isolated fixture.
	check(scene.combat.try_fire(scene, scene.rivals[0], Vector3(0, 0, -1), 1), "rival can use independent cooldown")
	check(not scene.combat.try_fire(scene, scene.rivals[0], Vector3(0, 0, -1), 1), "rival repeat blocked")
	scene.step_combat(0.3, false)
	check(scene.combat.shields[0] == 100, "rival shot carries own damage")
	for i in range(10):
		scene.combat.apply_hit(0)
	check(scene.combat.is_disabled(0), "scaled shield can be depleted")
	scene.combat.advance_recovery(2.5)
	check(scene.combat.shields[0] == 120, "restart restores individual shield")
	scene.reset_player()
	scene.reset_player()
	check(scene.combat.shields == [120, 100, 105, 110] and is_equal_approx(scene.drive.road_speed, float(effective["speed"])), "reset never stacks bonuses")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: driver profile tests")
	quit(0 if failures == 0 else 1)
