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
	var ids: Array[String] = ["V03", "V12", "V09", "V06"]
	var model := Terrain.new()
	model.configure("P03", path, ids)
	check(model.centers.size() == 2 and model.label() == "DEEP MUD", "mud patches")
	var center := model.centers[0]
	var specialist := Drive.new()
	var ordinary := Drive.new()
	for i in range(600):
		model.step(0, specialist, center, DT, 1.0, 0.0, 0.0, false, true)
		model.step(1, ordinary, center, DT, 1.0, 0.0, 0.0, false, true)
	check(is_equal_approx(specialist.velocity.length(), Drive.ROAD_SPEED * 0.96), "Mire-Crusher retains speed")
	check(is_equal_approx(ordinary.velocity.length(), Drive.ROAD_SPEED * 0.42), "ordinary bog resistance")
	check(specialist.road_grip == Drive.ROAD_GRIP and ordinary.acceleration == Drive.ACCELERATION, "base intact")
	model.configure("P09", path, ids)
	check(model.blocked(0) and model.blocked(1) and model.cleared_count() == 0, "living patches")
	var cutter := Drive.new()
	model.step(2, cutter, center, DT, 0.0, 0.0, 0.0, false, true)
	check(model.blocked(0) and model.cuts[2] == 0, "stationary specialist cannot cut")
	ordinary.reset()
	model.step(1, ordinary, center, DT, 1.0, 0.0, 0.0, false, true)
	check(is_equal_approx(ordinary.velocity.length(), Drive.ACCELERATION * 0.65 * DT), "vines slow ordinary car")
	cutter.velocity = Vector2(0, 8)
	model.step(2, cutter, center, DT, 1.0, 0.0, 0.0, false, true)
	check(not model.blocked(0) and model.blocked(1) and model.cuts[2] == 1, "cut only local patch")
	check(model.regrow[0] == Terrain.REGROW_SECONDS and model.cleared_count() == 1, "shared clearance timer")
	ordinary.reset()
	model.step(1, ordinary, center, DT, 1.0, 0.0, 0.0, false, true)
	check(is_equal_approx(ordinary.velocity.length(), Drive.ACCELERATION * DT), "following rival benefits")
	model.step(2, cutter, center, DT, 1.0, 0.0, 0.0, false, true)
	check(model.cuts[2] == 1, "no repeated cut while clear")
	model.advance(4.0)
	check(not model.blocked(0), "remains cleared before timeout")
	model.advance(1.0)
	check(model.blocked(0) and model.cleared_count() == 0, "regrows in race time")
	ordinary.reset()
	model.step(1, ordinary, center, DT, 1.0, 0.0, 0.0, false, true)
	check(is_equal_approx(ordinary.velocity.length(), Drive.ACCELERATION * 0.65 * DT), "regrowth restores drag")
	model.step(2, cutter, center, DT, 1.0, 0.0, 0.0, false, true)
	check(model.cuts[2] == 2, "moving cutter can clear regrowth")
	model.reset()
	check(model.blocked(0) and model.blocked(1) and model.cuts == [0, 0, 0, 0], "reset restores plants")
	for pair in [["V03", "P03", "D05"], ["V09", "P09", "D04"]]:
		var scene: Race = RaceScene.instantiate() as Race
		check(scene.configure_selection(pair[0], pair[1], pair[2]), "new world independent driver")
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.ai_combat_enabled = false
		check(scene.terrain_markers.size() == 2, "visible markers")
		scene.player.position = scene.terrain.centers[0] + Vector3.UP * 0.12
		var forward: Vector3 = (scene.track[21] - scene.track[20]).normalized()
		scene.drive.reset(atan2(forward.x, forward.z))
		var accel: float = scene.drive.acceleration
		var cmd := RaceInput.Command.new()
		cmd.throttle = 1.0
		if pair[1] == "P09":
			scene.drive.velocity = scene.drive.forward() * 8.0
		var before: Vector3 = scene.player.position
		scene.step_race(1.0, cmd)
		check(scene.player.position == before and scene.terrain.entries[0] == 0, "countdown frozen")
		scene.director.phase = Director.Phase.RUNNING
		await physics_frame
		await physics_frame
		scene.step_race(DT, cmd)
		check(scene.player.position.distance_to(before) > 0.0 and scene.terrain.inside[0], "scene enters patch")
		if pair[1] == "P03":
			check(is_equal_approx(scene.drive.velocity.length(), accel * 0.95 * DT), "composed mud acceleration")
		else:
			check(scene.terrain.cuts[0] == 1 and not scene.terrain_markers[0].visible, "actual cut removes marker")
			check(scene.hud.text.contains("CLEARED PATH"), "HUD clear path")
			var ai_motor: Drive = scene.rival_drives[0]
			ai_motor.reset()
			var ai_accel: float = ai_motor.acceleration
			scene.step_motor(1, ai_motor, scene.terrain.centers[0], DT, cmd, true)
			check(is_equal_approx(ai_motor.velocity.length(), ai_accel * DT), "AI benefits from shared opening")
			scene.terrain.advance(Terrain.REGROW_SECONDS)
			scene.update_terrain_markers()
			check(scene.terrain_markers[0].visible, "regrowth visible")
		check(scene.drive.acceleration == accel, "scene baseline unchanged")
		scene.combat.disabled_time[0] = 2.0
		scene.sync_combat_status()
		before = scene.player.position
		scene.step_race(DT, cmd)
		check(scene.player.position == before, "offline frozen")
		scene.director.phase = Director.Phase.PLAYER_FINISHED
		var remaining: float = scene.terrain.regrow[0]
		scene.step_race(1.0, cmd)
		check(scene.player.position == before and scene.terrain.regrow[0] == remaining, "finish freezes terrain")
		scene.reset_player()
		check(scene.terrain.entries == [0, 0, 0, 0] and scene.terrain.cuts == [0, 0, 0, 0], "reset clears counters")
		check(scene.terrain_markers[0].visible and scene.terrain_markers[1].visible, "reset restores markers")
		scene.queue_free()
		await process_frame
	if failures == 0:
		print("PASS: mud and vines tests")
	quit(0 if failures == 0 else 1)
