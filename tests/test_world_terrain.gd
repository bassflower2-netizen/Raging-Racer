extends SceneTree
const Terrain = preload("res://scripts/world_terrain.gd")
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
	var ids: Array[String] = ["V01", "V12", "V02", "V06"]
	var model := Terrain.new()
	model.configure("P01", path, ids)
	check(model.centers.size() == 2 and model.label() == "DEEP SAND", "sand zones")
	var center := model.centers[0]
	var sand := Drive.new()
	var ordinary := Drive.new()
	for i in range(600):
		model.step(0, sand, center, DT, 1.0, 0.0, 0.0, false, true)
		model.step(1, ordinary, center, DT, 1.0, 0.0, 0.0, false, true)
	check(is_equal_approx(sand.velocity.length(), Drive.ROAD_SPEED * 0.96), "sand specialist speed")
	check(is_equal_approx(ordinary.velocity.length(), Drive.ROAD_SPEED * 0.58), "ordinary sand speed")
	check(model.entries == [1, 1, 0, 0], "one entry per continuous occupancy")
	ordinary.velocity = Vector2(0, Drive.ROAD_SPEED)
	model.step(1, ordinary, center, DT, 1.0, 0.0, 0.0, false, true)
	check(ordinary.velocity.length() > Drive.ROAD_SPEED * 0.58 and ordinary.velocity.length() < Drive.ROAD_SPEED, "no abrupt speed snap")
	check(sand.acceleration == Drive.ACCELERATION and sand.road_grip == Drive.ROAD_GRIP and sand.road_speed == Drive.ROAD_SPEED, "base values unchanged")
	model.step(0, sand, Vector3.ZERO, DT, 1.0, 0.0, 0.0, false, true)
	check(not model.inside[0], "exit restores normal state")
	model.step(0, sand, center, DT, 1.0, 0.0, 0.0, false, true)
	check(model.entries[0] == 2, "reentry counted")
	model.configure("P02", path, ids)
	check(model.label() == "ICE" and model.entries == [0, 0, 0, 0], "world switch resets")
	var ice := Drive.new()
	ordinary.reset()
	ice.velocity = Vector2(0, 15)
	ordinary.velocity = Vector2(0, 15)
	for i in range(30):
		model.step(2, ice, center, DT, 0.0, 1.0, 0.0, false, true)
		model.step(1, ordinary, center, DT, 0.0, 1.0, 0.0, false, true)
	check(ice.velocity.length() < ordinary.velocity.length(), "ice specialist brakes faster")
	ice.reset()
	ordinary.reset()
	ice.velocity = Vector2(5, 12)
	ordinary.velocity = Vector2(5, 12)
	for i in range(15):
		model.step(2, ice, center, DT, 0.0, 0.0, 0.0, false, true)
		model.step(1, ordinary, center, DT, 0.0, 0.0, 0.0, false, true)
	check(absf(ice.velocity.x) < absf(ordinary.velocity.x), "ice specialist retains lateral control")
	ice.reset()
	ordinary.reset()
	ice.velocity = Vector2(5, 12)
	ordinary.velocity = Vector2(5, 12)
	model.step(2, ice, center, DT, 0.0, 0.0, 0.0, true, true)
	model.step(1, ordinary, center, DT, 0.0, 0.0, 0.0, true, true)
	check(absf(ice.velocity.x) < absf(ordinary.velocity.x), "handbrake does not cancel ice effect")
	model.reset()
	check(model.entries == [0, 0, 0, 0] and not model.inside[1], "reset clears occupancy")
	model.configure("P05", path, ids)
	var a := Drive.new()
	var b := Drive.new()
	check(not model.active() and model.step(0, a, center, DT, 1.0, 0.0, 0.0, false, true) == b.step(DT, 1.0, 0.0, 0.0, false, true), "other worlds exact motor path")
	for pair in [["V01", "P01", "D05", "DEEP SAND", 0.95], ["V02", "P02", "D04", "ICE", 0.90]]:
		var scene: Race = RaceScene.instantiate() as Race
		check(scene.configure_selection(pair[0], pair[1], pair[2]), "terrain selection with independent driver")
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.ai_combat_enabled = false
		check(scene.terrain_markers.size() == 2 and scene.terrain.label() == pair[3], "visible terrain patches")
		scene.player.position = scene.terrain.centers[0] + Vector3.UP * 0.12
		var forward: Vector3 = (scene.track[21] - scene.track[20]).normalized()
		scene.drive.reset(atan2(forward.x, forward.z))
		var prev: Vector3 = scene.player.position
		var accel: float = scene.drive.acceleration
		var grip: float = scene.drive.road_grip
		var cmd := RaceInput.Command.new()
		cmd.throttle = 1.0
		scene.step_race(1.0, cmd)
		check(scene.player.position == prev and scene.terrain.entries[0] == 0, "countdown freezes")
		scene.director.phase = Director.Phase.RUNNING
		await physics_frame
		await physics_frame
		scene.step_race(DT, cmd)
		check(scene.player.position.distance_to(prev) > 0.0 and scene.terrain.inside[0], "actual player enters")
		check(is_equal_approx(scene.drive.velocity.length(), accel * float(pair[4]) * DT), "effective acceleration with driver")
		check(scene.drive.acceleration == accel and scene.drive.road_grip == grip, "base preserved")
		check(scene.hud.text.contains(pair[3]) and scene.hud.text.contains("EXPOSED"), "terrain HUD")
		scene.rivals[1].position = scene.terrain.centers[1] + Vector3.UP * 0.12
		scene.step_rival(1, DT)
		check(scene.terrain.inside[2] and scene.terrain.entries[2] == 1, "same AI path")
		scene.combat.disabled_time[0] = 2.0
		scene.sync_combat_status()
		prev = scene.player.position
		scene.step_race(DT, cmd)
		check(scene.player.position == prev, "offline stationary")
		scene.director.phase = Director.Phase.PLAYER_FINISHED
		scene.step_race(1.0, cmd)
		check(scene.player.position == prev, "finish freezes")
		scene.reset_player()
		check(scene.terrain.entries == [0, 0, 0, 0] and scene.drive.acceleration == accel, "race reset")
		scene.queue_free()
		await process_frame
	if failures == 0:
		print("PASS: world terrain tests")
	quit(0 if failures == 0 else 1)
