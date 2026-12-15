extends SceneTree
const Water = preload("res://scripts/world_water.gd")
const Drive = preload("res://scripts/arcade_drive.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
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
	var path: Array[Vector3] = []
	for i in range(80):
		var a := TAU * float(i) / 80.0
		path.append(Vector3(35.0 * cos(a), 0.0, 23.0 * sin(a)))
	var ids: Array[String] = ["V05", "V12", "V03", "V06"]
	var model := Water.new()
	model.configure("P05", path, ids)
	check(model.centers.size() == 2 and model.mode(0) == "LAND", "two water zones")
	var center := model.centers[0]
	var jet := Drive.new()
	var ordinary := Drive.new()
	for i in range(600):
		model.step(0, jet, center, DT, 1.0, 0.0, 0.0, false, true)
		model.step(1, ordinary, center, DT, 1.0, 0.0, 0.0, false, true)
	check(is_equal_approx(jet.velocity.length(), Drive.ROAD_SPEED * 0.95), "jet water speed")
	check(is_equal_approx(ordinary.velocity.length(), Drive.ROAD_SPEED * 0.48), "ordinary water speed")
	check(model.mode(0) == "WATER JET" and model.mode(1) == "SHALLOW WATER", "automatic mode")
	check(model.entries == [1, 1, 0, 0], "no repeated entry count")
	check(jet.acceleration == Drive.ACCELERATION and jet.road_grip == Drive.ROAD_GRIP and jet.road_speed == Drive.ROAD_SPEED, "base unchanged after 600 steps")
	check(ordinary.acceleration == Drive.ACCELERATION and ordinary.steering_scale == 1.0, "no multiplier stacking")
	ordinary.velocity = Vector2(0, Drive.ROAD_SPEED)
	model.step(1, ordinary, center, DT, 1.0, 0.0, 0.0, false, true)
	check(ordinary.velocity.length() > Drive.ROAD_SPEED * 0.48 and ordinary.velocity.length() < Drive.ROAD_SPEED, "bounded entry deceleration")
	model.step(0, jet, Vector3.ZERO, DT, 1.0, 0.0, 0.0, false, true)
	check(model.mode(0) == "LAND", "exit restores land mode")
	model.step(0, jet, center, DT, 1.0, 0.0, 0.0, false, true)
	check(model.entries[0] == 2, "reentry")
	model.reset()
	check(model.entries == [0, 0, 0, 0] and model.mode(0) == "LAND", "reset clears mode")
	model.configure("P01", path, ids)
	var a := Drive.new()
	var b := Drive.new()
	check(model.step(0, a, center, DT, 1.0, 0.0, 0.0, false, true) == b.step(DT, 1.0, 0.0, 0.0, false, true), "other worlds exact motor path")
	var scene: Race = RaceScene.instantiate() as Race
	check(scene.configure_selection("V05", "P05", "D05"), "Pelagia selection")
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.ai_combat_enabled = false
	check(scene.water_markers.size() == 2, "visible water zones")
	var direction: Vector3 = (scene.track[21] - scene.track[20]).normalized()
	scene.player.position = scene.water.centers[0] + Vector3.UP * 0.12
	scene.drive.reset(atan2(direction.x, direction.z))
	var previous: Vector3 = scene.player.position
	var base_accel: float = scene.drive.acceleration
	var base_speed: float = scene.drive.road_speed
	var cmd := RaceInput.Command.new()
	cmd.throttle = 1.0
	scene.step_race(1.0, cmd)
	check(scene.player.position == previous and scene.water.entries[0] == 0, "countdown freezes water")
	scene.director.phase = Director.Phase.RUNNING
	await physics_frame
	await physics_frame
	scene.step_race(DT, cmd)
	check(scene.water.mode(0) == "WATER JET" and scene.player.position.distance_to(previous) > 0.0, "real player water transition")
	check(is_equal_approx(scene.drive.velocity.length(), base_accel * 0.95 * DT), "driver acceleration composed once")
	check(scene.drive.acceleration == base_accel and scene.drive.road_speed == base_speed, "scene baseline preserved")
	check(scene.hud.text.contains("WATER JET"), "HUD mode")
	# The AI driver uses the same scene step, not a second water formula.
	scene.rivals[1].position = scene.water.centers[1] + Vector3.UP * 0.12
	scene.rival_drives[1].reset(0.0)
	scene.step_rival(1, DT)
	check(scene.water.in_water[2] and scene.water.entries[2] == 1, "AI enters same water system")
	scene.combat.disabled_time[0] = 2.0
	scene.sync_combat_status()
	previous = scene.player.position
	scene.step_race(DT, cmd)
	check(scene.player.position == previous, "offline remains stationary")
	scene.director.phase = Director.Phase.PLAYER_FINISHED
	scene.step_race(1.0, cmd)
	check(scene.player.position == previous, "finish freezes water")
	scene.reset_player()
	check(scene.water.entries == [0, 0, 0, 0] and scene.water.mode(0) == "LAND", "race reset clears water")
	check(scene.drive.acceleration == base_accel and scene.drive.road_speed == base_speed, "race reset retains driver profile")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: world water tests")
	quit(0 if failures == 0 else 1)
