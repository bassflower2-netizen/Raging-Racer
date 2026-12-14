extends SceneTree
const RivalBrain = preload("res://scripts/rival_brain.gd")
const ArcadeDrive = preload("res://scripts/arcade_drive.gd")
const RaceInput = preload("res://scripts/race_input.gd")
const RaceProgress = preload("res://scripts/race_progress.gd")
const MainScene = preload("res://scenes/main.tscn")
const RaceScene = preload("res://scripts/main.gd")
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
	check(absf(brain.desired_lane) >= RivalBrain.CLEARANCE and brain.lane_hold > 0.0, "obstacle triggers lane with hull clearance")
	var center_traffic: Array[float] = [0.0]
	check(RivalBrain.choose_pass_lane(-1.0, 0.0, center_traffic) < -3.0, "prefer nearby clear lane")
	var inner_traffic: Array[float] = [0.0, -3.4]
	check(RivalBrain.choose_pass_lane(-1.0, 0.0, inner_traffic) > 3.0, "occupied lane excluded by clearance")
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
	var scene: RaceScene = MainScene.instantiate() as RaceScene
	root.add_child(scene)
	scene.set_physics_process(false)
	var initial: Vector3 = scene.rivals[0].position
	check(scene.rival_drives.size() == 3 and scene.rival_brains.size() == 3, "three independent AI motors")
	check(scene.rival_brains[0].profile != scene.rival_brains[2].profile, "distinct profiles")
	scene.step_race(3.0, RaceInput.Command.new())
	await physics_frame
	await physics_frame
	var travelled: Array[float] = [0.0, 0.0, 0.0]
	# Player has no driving input; it starts as a real blocker but contacts can move it. Retain the original 3 m / 3 s regression.
	for i in range(900):
		var previous: Array[Vector3] = []
		for rival in scene.rivals:
			previous.append(rival.position)
		scene.step_race(DT, RaceInput.Command.new())
		for j in range(scene.rivals.size()):
			var distance: float = scene.rivals[j].position.distance_to(previous[j])
			travelled[j] += distance
			check(distance < 0.65, "no rival teleport during driving")
		if i in [59, 179, 359, 599, 899]:
			for j in range(scene.rivals.size()):
				var rival: CharacterBody3D = scene.rivals[j]
				var motor_state: ArcadeDrive = scene.rival_drives[j]
				var brain_state: RivalBrain = scene.rival_brains[j]
				print("AI trace tick=", i + 1, " id=", j, " position=", rival.position, " heading=", motor_state.heading, " velocity=", motor_state.velocity, " lane=", brain_state.lane, " target_lane=", brain_state.desired_lane, " stuck=", brain_state.stuck_time, " reverse=", brain_state.reverse_remaining)
		if i == 179:
			print("AI first 3s: displacement=", scene.rivals[0].position.distance_to(initial), " path=", travelled[0], " lane=", scene.rival_brains[0].lane, " recoveries=", scene.rival_brains[0].recoveries)
			check(scene.rivals[0].position.distance_to(initial) > 3.0, "rival advances in physical scene")
		await physics_frame
	for j in range(scene.rivals.size()):
		var entry: RaceProgress = scene.director.entries[j + 1]
		print("AI 15s: id=", j, " travelled=", travelled[j], " gate=", entry.next_gate, " laps=", entry.laps, " recoveries=", scene.rival_brains[j].recoveries)
		check(travelled[j] > 15.0, "rival %d travels meaningful distance" % j)
		check(entry.next_gate != 1 or entry.laps > 0, "rival %d reaches first directed gate" % j)
	# Continue the same race for 45 more simulated seconds.
	for i in range(2700):
		var before: Array[Vector3] = []
		for rival in scene.rivals:
			before.append(rival.position)
		scene.step_race(DT, RaceInput.Command.new())
		for j in range(scene.rivals.size()):
			var distance: float = scene.rivals[j].position.distance_to(before[j])
			travelled[j] += distance
			check(distance < 0.65, "no rival teleport in extended race")
		if i in [899, 1799, 2699]:
			for j in range(scene.rivals.size()):
				var entry: RaceProgress = scene.director.entries[j + 1]
				print("AI extended tick=", i + 901, " id=", j, " travelled=", travelled[j], " gate=", entry.next_gate, " laps=", entry.laps, " recoveries=", scene.rival_brains[j].recoveries)
		await physics_frame
	for j in range(scene.rivals.size()):
		check(scene.director.entries[j + 1].laps >= 1, "rival %d completes a real directed lap within 60 seconds" % j)
	scene.reset_player()
	check(scene.rivals[0].position.is_equal_approx(initial) and scene.rival_drives[0].velocity == Vector2.ZERO, "scene reset clears AI movement")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: rival brain tests")
	quit(0 if failures == 0 else 1)
