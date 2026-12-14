extends SceneTree
const RaceDirector = preload("res://scripts/race_director.gd")
const RaceInput = preload("res://scripts/race_input.gd")
const MainScene = preload("res://scenes/main.tscn")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func cross(director: RaceDirector, id: int, gate: int) -> void:
	var center := director.entries[id].centers[gate]
	var tangent := director.entries[id].tangents[gate]
	director.record_motion(id, center - tangent, center + tangent)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var director := RaceDirector.new()
	var gates: Array[Vector3] = [Vector3(10, 0, 0), Vector3(0, 0, 10), Vector3(-10, 0, 0), Vector3(0, 0, -10)]
	director.configure(gates, 3.0, 1, 4)
	check(director.tick(2.5) == 0.0 and director.elapsed == 0.0, "countdown excludes race time")
	cross(director, 0, 1)
	check(director.entries[0].next_gate == 1, "countdown blocks gate credit")
	check(is_equal_approx(director.tick(0.75), 0.25), "partial tick at start")
	check(director.phase == RaceDirector.Phase.RUNNING and is_equal_approx(director.elapsed, 0.25), "running clock")
	var positions: Array[Vector3] = [gates[0], gates[0] - Vector3(0, 0, 2), gates[0] - Vector3(0, 0, 4), gates[0] - Vector3(0, 0, 6)]
	check(director.rank_for(0, positions) == 1 and director.rank_for(3, positions) == 4, "starting grid rank")
	cross(director, 1, 2)
	check(director.entries[1].next_gate == 1, "rival cannot skip gate")
	cross(director, 1, 1)
	check(director.rank_for(1, positions) == 1 and director.entries[0].next_gate == 1, "independent gate progress")
	for gate in [2, 3, 0]:
		cross(director, 1, gate)
	check(director.finish_order == [1], "rival finishes first")
	for gate in [1, 2, 3, 0]:
		cross(director, 0, gate)
	director.end_tick()
	check(director.phase == RaceDirector.Phase.PLAYER_FINISHED, "player finish freezes race")
	check(director.rank_for(0, positions) == 2 and director.rank_for(1, positions) == 1, "finish order immutable")
	check(director.tick(5.0) == 0.0 and is_equal_approx(director.elapsed, 0.25), "finished clock stops")
	director.reset()
	check(director.finish_order.is_empty() and director.entries[1].laps == 0 and director.remaining == 3.0, "reset all racers")
	var scene := MainScene.instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	var initial: Vector3 = scene.player.position
	var rival_initial: Vector3 = scene.rivals[0].position
	var command := RaceInput.Command.new()
	command.throttle = 1.0
	scene.step_race(1.0, command)
	check(scene.player.position == initial and scene.rivals[0].position == rival_initial, "scene locks all racers during countdown")
	check(scene.director.elapsed == 0.0, "scene timer not started")
	scene.step_race(2.0, command)
	await physics_frame
	await physics_frame
	scene.step_race(1.0 / 60.0, command)
	check(scene.player.position.distance_to(initial) > 0.0 and scene.director.elapsed > 0.0, "scene releases driving after countdown")
	scene.reset_player()
	check(scene.player.position.is_equal_approx(initial) and scene.rivals[0].position.is_equal_approx(rival_initial), "scene resets grid")
	check(scene.director.phase == RaceDirector.Phase.COUNTDOWN and scene.director.elapsed == 0.0, "scene restarts countdown")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: race director tests")
	quit(0 if failures == 0 else 1)
