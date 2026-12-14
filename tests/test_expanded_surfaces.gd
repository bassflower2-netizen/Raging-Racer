extends SceneTree
const Profiles = preload("res://scripts/drive_profiles.gd")
const Drive = preload("res://scripts/arcade_drive.gd")
const DriverProfiles = preload("res://scripts/driver_profiles.gd")
const Catalog = preload("res://scripts/content_catalog.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const RaceInput = preload("res://scripts/race_input.gd")
const DT: float = 1.0 / 60.0
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	# Explicit neutral and unsupported selections exercise the typed-array fallback.
	for pair in [["", ""], ["V06", "P06"]]:
		var neutral: Race = RaceScene.instantiate() as Race
		if not String(pair[0]).is_empty():
			check(neutral.configure_selection(pair[0], pair[1], "D06"), "unsupported selection remains valid")
		root.add_child(neutral)
		neutral.set_physics_process(false)
		check(not neutral.experimental_handling and neutral.rival_vehicle_ids.is_empty(), "neutral has empty typed rival vehicle list")
		check(neutral.combat.shields.size() == 4, "neutral initialization reaches combat configuration")
		check(neutral.rival_drives[0].mass == 1500.0, "neutral rival retains baseline mass")
		if not String(pair[0]).is_empty():
			check(is_equal_approx(neutral.drive.road_speed, Drive.ROAD_SPEED * 1.25), "unsupported pair retains driver bonus")
			check(neutral.combat.shields[0] == 105, "unsupported pair retains driver shield bonus")
		else:
			check(neutral.combat.shields[0] == 100 and neutral.drive.road_speed == Drive.ROAD_SPEED, "direct fixture unchanged")
		neutral.queue_free()
		await process_frame
	var supported := 0
	for v: Dictionary in Catalog.vehicles():
		for w: Dictionary in Catalog.worlds():
			var p := Profiles.resolve(v["id"], w["id"])
			if p.is_empty():
				continue
			supported += 1
			for key in ["mass", "speed", "dirt", "accel", "brake", "grip", "dirt_grip", "steer"]:
				check(float(p[key]) > 0.0, "positive parameter " + key)
			check(p["dirt"] <= p["speed"], "offroad cap within road cap")
			var motor := Drive.new()
			motor.configure(p)
			for i in range(600):
				motor.step(DT, 1.0, 0.0, 0.0, false, true)
			check(is_equal_approx(motor.velocity.length(), float(p["speed"])), "straight speed cap " + v["id"] + "/" + w["id"])
	check(supported == 72, "exactly 72 supported pairs")
	for pair in [["V02", "P02", "V12"], ["V03", "P03", "V12"], ["V04", "P04", "V02"], ["V07", "P07", "V12"], ["V08", "P08", "V01"], ["V09", "P09", "V12"]]:
		var home := Profiles.resolve(pair[0], pair[1])
		var visitor := Profiles.resolve(pair[2], pair[1])
		check(home["speed"] > visitor["speed"] and home["grip"] > visitor["grip"], "home advantage over visitor " + pair[0])
	check(Profiles.resolve("V02", "P02")["grip"] > Profiles.resolve("V02", "P04")["grip"], "cryo prefers ice to ash")
	check(Profiles.resolve("V03", "P03")["accel"] > Profiles.resolve("V03", "P02")["accel"], "mire prefers mud to ice")
	check(Profiles.resolve("V04", "P04")["grip"] > Profiles.resolve("V04", "P02")["grip"], "magma prefers ash to ice")
	check(Profiles.resolve("V01", "P01")["mass"] == 950.0 and is_equal_approx(float(Profiles.resolve("V01", "P01")["speed"]), 28.2), "old sand profile unchanged")
	check(Profiles.resolve("V05", "P05").is_empty() and Profiles.resolve("V04", "P05").is_empty(), "water remains unsupported")
	check(Profiles.resolve("V07", "P07")["grip"] > Profiles.resolve("V07", "P02")["grip"], "acid runner favors corrosive terrain")
	check(Profiles.resolve("V08", "P08")["accel"] > Profiles.resolve("V01", "P08")["accel"], "heavy gravity specialist retains acceleration")
	check(Profiles.resolve("V09", "P09")["grip"] > Profiles.resolve("V09", "P04")["grip"], "spore stalker favors jungle")
	check(Profiles.resolve("V11", "P11").is_empty(), "low gravity specialist remains unsupported")
	var ice := Drive.new()
	var mud := Drive.new()
	ice.configure(Profiles.resolve("V12", "P02"))
	mud.configure(Profiles.resolve("V03", "P03"))
	ice.velocity = Vector2(8.0, 0.0)
	mud.velocity = Vector2(8.0, 0.0)
	ice.step(0.1, 0.0, 0.0, 0.0, false, true)
	mud.step(0.1, 0.0, 0.0, 0.0, false, true)
	check(ice.velocity.x > mud.velocity.x, "slippery ice retains more sideways motion")
	for pair in [["V02", "P02", "D02"], ["V03", "P03", "D03"], ["V04", "P04", "D04"]]:
		var scene: Race = RaceScene.instantiate() as Race
		check(scene.configure_selection(pair[0], pair[1], pair[2]), "new scene selection")
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.ai_combat_enabled = false
		var p := DriverProfiles.driving(Profiles.resolve(pair[0], pair[1]), pair[2])
		check(scene.experimental_handling and scene.drive.mass == float(p["mass"]), "actual new chassis mass")
		check(is_equal_approx(scene.drive.road_grip, float(p["grip"])), "driver grip composed in scene")
		check(scene.rival_vehicle_ids == ["V02", "V03", "V04"], "new rivals use compatible chassis")
		check(scene.rival_drives[0].mass == 1450.0 and scene.rival_drives[2].mass == 3200.0, "rival masses applied")
		check(scene.hud.text.contains(Profiles.mode_label(pair[0], pair[1])), "surface mode visible")
		scene.step_race(3.0, RaceInput.Command.new())
		await physics_frame
		await physics_frame
		var cmd := RaceInput.Command.new()
		cmd.throttle = 1.0
		scene.step_race(DT, cmd)
		check(is_equal_approx(scene.drive.velocity.length(), float(p["accel"]) * DT), "new profile controls actual acceleration")
		scene.reset_player()
		check(scene.drive.velocity == Vector2.ZERO and scene.drive.mass == float(p["mass"]), "restart retains new profile")
		scene.queue_free()
		await process_frame
	for pair in [["V07", "P07", "D07"], ["V08", "P08", "D08"], ["V09", "P09", "D09"]]:
		var scene: Race = RaceScene.instantiate() as Race
		check(scene.configure_selection(pair[0], pair[1], pair[2]), "extended scene selection")
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.ai_combat_enabled = false
		var p := DriverProfiles.driving(Profiles.resolve(pair[0], pair[1]), pair[2])
		check(scene.experimental_handling and scene.drive.mass == float(p["mass"]), "extended player mass")
		check(is_equal_approx(scene.drive.road_speed, float(p["speed"])), "extended driver speed")
		check(is_equal_approx(scene.drive.road_grip, float(p["grip"])), "extended driver grip")
		check(scene.rival_vehicle_ids == ["V07", "V08", "V09"], "extended AI chassis")
		check(scene.rival_drives[0].mass == 2200.0 and scene.rival_drives[1].mass == 4200.0 and scene.rival_drives[2].mass == 1100.0, "extended AI masses")
		check(scene.hud.text.contains(Profiles.mode_label(pair[0], pair[1])), "extended mode label")
		scene.step_race(3.0, RaceInput.Command.new())
		await physics_frame
		await physics_frame
		var cmd := RaceInput.Command.new()
		cmd.throttle = 1.0
		scene.step_race(DT, cmd)
		check(is_equal_approx(scene.drive.velocity.length(), float(p["accel"]) * DT), "extended actual acceleration")
		scene.reset_player()
		check(scene.drive.velocity == Vector2.ZERO and scene.drive.mass == float(p["mass"]), "extended reset")
		scene.queue_free()
		await process_frame
	if failures == 0:
		print("PASS: expanded surface tests")
	quit(0 if failures == 0 else 1)
