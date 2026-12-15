extends SceneTree
const Wind = preload("res://scripts/world_wind.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const Drive = preload("res://scripts/arcade_drive.gd")
const RaceInput = preload("res://scripts/race_input.gd")
const Director = preload("res://scripts/race_director.gd")
const DT: float = 1.0 / 60.0
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var model := Wind.new()
	var path: Array[Vector3] = []
	for i in range(80):
		var angle := TAU * float(i) / 80.0
		path.append(Vector3(35.0 * cos(angle), 0.0, 23.0 * sin(angle)))
	model.configure("P06", path)
	check(model.centers.size() == 2, "two wind zones")
	var center := model.centers[0]
	check(is_equal_approx(model.gust_strength(1.0), 4.2) and is_equal_approx(model.gust_strength(3.0), 1.4), "deterministic gust cycle")
	check(model.exposure(center) == 1.0 and model.exposure(Vector3.ZERO) == 0.0, "localized exposure")
	check(is_equal_approx(model.exposure(center + Vector3(3.75, 0, 0)), 0.5), "smooth edge")
	var forward := Vector2(0, 1)
	var ordinary := model.lateral_acceleration(center, 1.0, "V12", forward)
	var specialist := model.lateral_acceleration(center, 1.0, "V06", forward)
	check(is_equal_approx(ordinary.x, 4.2) and is_zero_approx(ordinary.y), "side force")
	check(specialist.is_equal_approx(ordinary * 0.2), "specialist reduces gust")
	check(model.lateral_acceleration(center, 1.0, "V12", Vector2.RIGHT).is_equal_approx(Vector2.ZERO), "no longitudinal boost")
	check(model.adjust(Vector2(0, 10), center, 1.0, "V12", forward, 1.0, 10.0).length() <= 10.00001, "speed cap")
	check(model.adjust(Vector2(0, 2), Vector3.ZERO, 1.0, "V12", forward, DT, 10.0) == Vector2(0, 2), "outside unchanged")
	model.configure("P01", path)
	check(not model.active(), "no wind on other world")
	var scene: Race = RaceScene.instantiate() as Race
	check(scene.configure_selection("V12", "P06", "D06"), "Aeolus selected")
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.ai_combat_enabled = false
	check(scene.wind_markers.size() == 12, "visible wind stripes")
	scene.player.position = scene.wind.centers[0] + Vector3.UP * 0.12
	scene.drive.reset(0.0)
	var pos: Vector3 = scene.player.position
	scene.step_race(1.0, RaceInput.Command.new())
	check(scene.player.position == pos and scene.drive.velocity == Vector2.ZERO, "countdown no gust motion")
	scene.director.phase = Director.Phase.RUNNING
	await physics_frame
	await physics_frame
	scene.step_race(DT, RaceInput.Command.new())
	check(scene.player.position.x > pos.x and scene.drive.velocity.x > 0.0, "wind moves real player through sweep")
	check(scene.hud.text.contains("WIND +X") and scene.hud.text.contains("EXPOSED"), "HUD reports exposure")
	var ai_motor: Drive = scene.rival_drives[1]
	ai_motor.reset(0.0)
	var motion := scene.apply_wind(ai_motor, scene.wind.centers[1], "V06", DT, Vector2.ZERO)
	check(motion.x > 0.0 and is_equal_approx(ai_motor.velocity.x, scene.wind.gust_strength(scene.director.elapsed) * 0.2 * DT), "same AI wind rule")
	scene.combat.disabled_time[0] = 2.0
	scene.sync_combat_status()
	pos = scene.player.position
	scene.step_race(DT, RaceInput.Command.new())
	check(scene.player.position == pos and scene.drive.velocity == Vector2.ZERO, "disabled racer stationary")
	scene.director.phase = Director.Phase.PLAYER_FINISHED
	scene.step_race(1.0, RaceInput.Command.new())
	check(scene.player.position == pos, "finish freezes wind")
	scene.reset_player()
	check(scene.drive.velocity == Vector2.ZERO and scene.director.elapsed == 0.0 and scene.wind.exposure(scene.player.position) == 0.0, "reset deterministic")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: world wind tests")
	quit(0 if failures == 0 else 1)
