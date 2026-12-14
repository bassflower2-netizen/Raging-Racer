extends SceneTree
const RivalBrain = preload("res://scripts/rival_brain.gd")
const ArcadeDrive = preload("res://scripts/arcade_drive.gd")
const RaceInput = preload("res://scripts/race_input.gd")
const RaceProgress = preload("res://scripts/race_progress.gd")
const MainScene = preload("res://scenes/main.tscn")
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
		var angle := TAU * float(i) / 80.0
		path.append(Vector3(35.0 * cos(angle), 0, 23.0 * sin(angle)))
	var sample := RivalBrain.nearest_path(path, path[0])
	check(sample.distance < 0.001, "nearest path")
	check(RivalBrain.ahead(path, sample, 5.0).point.z > 3.0, "forward lookahead")
	var motor := ArcadeDrive.new()
	var brain := RivalBrain.new()
	var position := path[0]
	var tangent := path[1] - path[0]
	motor.reset(atan2(tangent.x, tangent.z))
	brain.reset(1, position)
	var empty: Array[Vector3] = []
	var command := brain.decide(path, position, motor, empty, DT)
	check(command.throttle > 0.0 and absf(command.steer) <= 1.0, "valid driving command")
	var blocked: Array[Vector3] = [position + tangent.normalized() * 4.0]
	brain.decide(path, position, motor, blocked, DT)
	check(absf(brain.desired_lane) > 2.0 and brain.lane_hold > 0.0, "obstacle triggers lane choice")
	brain.reset(1, position)
	for i in range(120):
		brain.observe_motion(position, position, DT)
	command = brain.decide(path, position, motor, empty, DT)
	check(command.brake > 0.0 and brain.reverse_remaining > 0.0 and brain.recoveries == 1, "stuck triggers reverse")
	brain.reset(1, position)
	check(brain.recoveries == 0 and brain.stuck_time == 0.0 and brain.reverse_remaining == 0.0, "reset clears recovery")
	# Drive the real motor around the generated path without obstacles.
	var gates: Array[Vector3] = []
	for i in range(0, 80, 10):
		gates.append(path[i])
	var progress := RaceProgress.new()
	progress.configure(gates, 4.5, 1)
	for i in range(3600):
		command = brain.decide(path, position, motor, empty, DT)
		var displacement := motor.step(DT, command.throttle, command.brake, command.steer, command.handbrake, brain.on_road)
		var previous := position
		position += Vector3(displacement.x, 0, displacement.y)
		brain.observe_motion(previous, position, DT)
		progress.advance(previous, position)
		if progress.finished:
			break
	check(progress.finished, "unobstructed AI completes a directed lap within 60 seconds")
	# Exercise the actual colliding scene and unchanged input/countdown path.
	var scene := MainScene.instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	var initial: Vector3 = scene.rivals[0].position
	check(scene.rival_drives.size() == 3 and scene.rival_brains.size() == 3, "three independent AI motors")
	check(scene.rival_brains[0].profile != scene.rival_brains[2].profile, "distinct profiles")
	scene.step_race(3.0, RaceInput.Command.new())
	await physics_frame
	await physics_frame
	for i in range(180):
		var previous: Vector3 = scene.rivals[0].position
		scene.step_race(DT, RaceInput.Command.new())
		check(scene.rivals[0].position.distance_to(previous) < 0.65, "no rival teleport during driving")
		await physics_frame
	check(scene.rivals[0].position.distance_to(initial) > 3.0, "rival advances in physical scene")
	scene.reset_player()
	check(scene.rivals[0].position.is_equal_approx(initial) and scene.rival_drives[0].velocity == Vector2.ZERO, "scene reset clears AI movement")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: rival brain tests")
	quit(0 if failures == 0 else 1)
