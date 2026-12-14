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
	# All canonical pairs are now supported; direct neutral and invalid IDs still tested.
	var neutral: Race = RaceScene.instantiate() as Race
	check(not neutral.configure_selection("missing", "P06", "D06"), "invalid selection rejected atomically")
	check(neutral.selected_driver_id.is_empty() and neutral.selected_vehicle_id.is_empty(), "invalid selection leaves neutral fixture")
	root.add_child(neutral)
	neutral.set_physics_process(false)
	check(not neutral.experimental_handling and neutral.rival_vehicle_ids.is_empty(), "neutral has empty typed rival vehicle list")
	check(neutral.combat.shields.size() == 4, "neutral initialization reaches combat configuration")
	check(neutral.rival_drives[0].mass == 1500.0, "neutral rival retains baseline mass")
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
	check(supported == 144, "all 144 canonical pairs supported")
	for pair in [["V02", "P02", "V12"], ["V03", "P03", "V12"], ["V04", "P04", "V02"], ["V07", "P07", "V12"], ["V08", "P08", "V01"], ["V09", "P09", "V12"], ["V05", "P05", "V12"], ["V06", "P06", "V01"], ["V11", "P11", "V10"], ["V12", "P12", "V03"]]:
		var home := Profiles.resolve(pair[0], pair[1])
		var visitor := Profiles.resolve(pair[2], pair[1])
		check(home["speed"] > visitor["speed"] and home["grip"] > visitor["grip"], "home advantage over visitor " + pair[0])
	check(Profiles.resolve("V02", "P02")["grip"] > Profiles.resolve("V02", "P04")["grip"], "cryo prefers ice to ash")
	check(Profiles.resolve("V03", "P03")["accel"] > Profiles.resolve("V03", "P02")["accel"], "mire prefers mud to ice")
	check(Profiles.resolve("V04", "P04")["grip"] > Profiles.resolve("V04", "P02")["grip"], "magma prefers ash to ice")
	check(Profiles.resolve("V01", "P01")["mass"] == 950.0 and is_equal_approx(float(Profiles.resolve("V01", "P01")["speed"]), 28.2), "old sand profile unchanged")
	check(Profiles.mode_label("V05", "P05") == "wet terrain planar profile", "water traversal is not claimed")
	check(Profiles.resolve("V07", "P07")["grip"] > Profiles.resolve("V07", "P02")["grip"], "acid runner favors corrosive terrain")
	check(Profiles.resolve("V08", "P08")["accel"] > Profiles.resolve("V01", "P08")["accel"], "heavy gravity specialist retains acceleration")
	check(Profiles.resolve("V09", "P09")["grip"] > Profiles.resolve("V09", "P04")["grip"], "spore stalker favors jungle")
	check(Profiles.mode_label("V11", "P11") == "low gravity planar profile", "vertical gravity is not claimed")
	check(Profiles.resolve("missing", "P01").is_empty() and Profiles.resolve("V01", "missing").is_empty(), "unknown IDs have no profile")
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
	for pair in [["V05", "P05", "D05"], ["V06", "P06", "D06"], ["V11", "P11", "D11"], ["V12", "P12", "D12"]]:
		var scene: Race = RaceScene.instantiate() as Race
		check(scene.configure_selection(pair[0], pair[1], pair[2]), "final profile scene selection")
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.ai_combat_enabled = false
		var p := DriverProfiles.driving(Profiles.resolve(pair[0], pair[1]), pair[2])
		check(scene.experimental_handling and scene.drive.mass == float(p["mass"]), "final player mass")
		check(is_equal_approx(scene.drive.road_speed, float(p["speed"])), "final driver speed")
		check(is_equal_approx(scene.drive.road_grip, float(p["grip"])), "final driver grip")
		var expected: Array[String] = ["V05", "V06", "V11"]
		if pair[1] == "P12":
			expected.assign(["V05", "V09", "V12"])
		check(scene.rival_vehicle_ids == expected, "final AI chassis")
		for i in range(expected.size()):
			var rival := DriverProfiles.driving(Profiles.resolve(expected[i], pair[1]), scene.rival_driver_ids[i])
			check(scene.rival_drives[i].mass == float(rival["mass"]), "AI mass applied")
			check(is_equal_approx(scene.rival_drives[i].road_speed, float(rival["speed"])), "AI driver speed applied")
		check(scene.hud.text.contains(Profiles.mode_label(pair[0], pair[1])), "final mode label")
		scene.step_race(3.0, RaceInput.Command.new())
		await physics_frame
		await physics_frame
		var cmd := RaceInput.Command.new()
		cmd.throttle = 1.0
		scene.step_race(DT, cmd)
		check(is_equal_approx(scene.drive.velocity.length(), float(p["accel"]) * DT), "final actual acceleration")
		scene.reset_player()
		check(scene.drive.velocity == Vector2.ZERO and scene.drive.mass == float(p["mass"]), "final reset")
		scene.queue_free()
		await process_frame
	if failures == 0:
		print("PASS: expanded surface tests")
	quit(0 if failures == 0 else 1)
