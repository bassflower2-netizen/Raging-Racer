extends SceneTree
const Profiles = preload("res://scripts/drive_profiles.gd")
const Drive = preload("res://scripts/arcade_drive.gd")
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
	var sand := Profiles.resolve("V01", "P01")
	var gravel := Profiles.resolve("V01", "P10")
	var truck := Profiles.resolve("V10", "P10")
	var street := Profiles.resolve("V12", "P01")
	check(sand["speed"] > gravel["speed"], "desert buggy favors sand")
	check(truck["speed"] > Profiles.resolve("V10", "P01")["speed"], "truck favors gravel")
	check(sand["grip"] > street["grip"], "street car loses sand grip")
	check(Profiles.mode_label("V06", "P06") == "wind terrain planar profile", "special drive not falsely enabled")
	check(Profiles.resolve("V01", "missing").is_empty(), "unsupported planet neutral")
	var supported := 0
	for v: String in ["V01", "V10", "V12"]:
		for w: String in ["P01", "P10"]:
			var p := Profiles.resolve(v, w)
			check(not p.is_empty() and p["speed"] > 0.0 and p["grip"] > 0.0, "six valid profiles")
			supported += 1
	check(supported == 6, "six experimental combinations")
	var a := Drive.new()
	var b := Drive.new()
	a.configure(sand)
	b.configure(street)
	for i in range(60):
		a.step(DT, 1.0, 0.0, 0.0, false, true)
		b.step(DT, 1.0, 0.0, 0.0, false, true)
	check(a.velocity.length() > b.velocity.length(), "different acceleration")
	for i in range(300):
		a.step(DT, 1.0, 0.0, 0.0, false, true)
		b.step(DT, 1.0, 0.0, 0.0, false, true)
	check(is_equal_approx(a.velocity.length(), float(sand["speed"])), "sand speed cap")
	check(is_equal_approx(b.velocity.length(), float(street["speed"])), "street speed cap")
	a.reset()
	check(a.mass == 950.0 and a.velocity == Vector2.ZERO, "reset retains profile")
	a.configure({})
	check(a.mass == 1500.0 and a.road_speed == Drive.ROAD_SPEED and a.road_grip == Drive.ROAD_GRIP, "neutral restored")
	var impact := Drive.vehicle_contact(Vector2(0, 10), Vector2.ZERO, Vector2(0, -1), 0.18, 950.0, 2100.0)
	var momentum := impact.first * 950.0 + impact.second * 2100.0
	check(momentum.is_equal_approx(Vector2(0, 9500)), "unequal mass momentum")
	check(absf(10.0 - impact.first.y) > absf(impact.second.y), "lighter car changes speed more")
	var scene: Race = RaceScene.instantiate() as Race
	check(scene.configure_selection("V01", "P01"), "valid race selection")
	root.add_child(scene)
	scene.set_physics_process(false)
	check(scene.experimental_handling and scene.drive.mass == 950.0, "selected profile applied to real motor")
	check(scene.rival_drives[2].mass == 2100.0, "AI uses profiles too")
	check(scene.hud.text.contains("sand test profile"), "actual mode visible")
	scene.step_race(3.0, RaceInput.Command.new())
	await physics_frame
	await physics_frame
	var cmd := RaceInput.Command.new()
	cmd.throttle = 1.0
	scene.step_race(DT, cmd)
	check(is_equal_approx(scene.drive.velocity.length(), float(sand["accel"]) * DT), "scene uses profile acceleration")
	scene.reset_player()
	check(scene.drive.mass == 950.0 and scene.drive.velocity == Vector2.ZERO, "scene reset preserves tuning")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: drive profile tests")
	quit(0 if failures == 0 else 1)
