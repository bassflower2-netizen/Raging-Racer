extends SceneTree
const Gravity = preload("res://scripts/world_gravity.gd")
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

func measure(model: Gravity, id: int) -> Vector2:
	var peak := 0.0
	var duration := 0.0
	for i in range(120):
		var height := model.step(id, model.centers[0], 8.0, DT)
		peak = maxf(peak, height)
		duration += DT
		if model.landings[id] > 0:
			break
	check(model.jumps[id] == 1 and model.landings[id] == 1, "one launch and landing")
	return Vector2(peak, duration)

func run_tests() -> void:
	var path: Array[Vector3] = []
	for i in range(80):
		var a := TAU * float(i) / 80.0
		path.append(Vector3(35.0 * cos(a), 0.0, 23.0 * sin(a)))
	var ids: Array[String] = ["V12", "V08", "V11"]
	var model := Gravity.new()
	model.configure("P08", path, ids)
	check(model.centers.size() == 2 and model.factor() == 3.0, "Baryon canonical gravity")
	var high := measure(model, 0)
	var heavy := measure(model, 1)
	check(heavy.x < high.x and heavy.y < high.y, "Gravity-Titan suspension reduces jump")
	model.configure("P11", path, ids)
	check(model.factor() == 0.4, "provisional Selene-V gravity")
	var low := measure(model, 0)
	var specialist := measure(model, 2)
	check(low.x > high.x and low.y > high.y, "low gravity higher and longer jump")
	check(specialist.x < low.x and specialist.y < low.y, "Zero-G RCS returns sooner")
	check(low.x <= Gravity.MAX_HEIGHT and model.heights[0] == 0.0 and model.vertical_speeds[0] == 0.0, "bounded height and grounded landing")
	for i in range(90):
		model.step(0, model.centers[0], 8.0, DT)
	check(model.jumps[0] == 1, "no repeated launch while inside")
	model.step(0, Vector3.ZERO, 8.0, DT)
	model.step(0, model.centers[0], 8.0, DT)
	check(model.jumps[0] == 2, "exit rearms jump")
	model.reset()
	model.step(0, model.centers[0], 0.0, DT)
	check(model.jumps[0] == 0, "stationary racer cannot jump")
	model.configure("P01", path, ids)
	check(not model.active() and model.step(0, path[15], 8.0, DT) == 0.0, "other world unchanged")
	for pair in [["V08", "P08", "D08"], ["V11", "P11", "D11"]]:
		var scene: Race = RaceScene.instantiate() as Race
		check(scene.configure_selection(pair[0], pair[1], pair[2]), "gravity selection")
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.ai_combat_enabled = false
		check(scene.jump_markers.size() == 2 and scene.gravity.active(), "visible jump zones")
		scene.player.position = scene.gravity.centers[0] + Vector3.UP * Gravity.GROUND_Y
		var forward: Vector3 = (scene.track[16] - scene.track[15]).normalized()
		scene.drive.reset(atan2(forward.x, forward.z))
		scene.drive.velocity = scene.drive.forward() * 8.0
		var previous: Vector3 = scene.player.position
		scene.step_race(1.0, RaceInput.Command.new())
		check(scene.player.position == previous and scene.gravity.jumps[0] == 0, "countdown freezes jump")
		scene.director.phase = Director.Phase.RUNNING
		await physics_frame
		await physics_frame
		var gate: int = scene.director.entries[0].next_gate
		scene.step_race(DT, RaceInput.Command.new())
		check(scene.player.position.y > Gravity.GROUND_Y and scene.gravity.jumps[0] == 1, "real body rises")
		check(scene.player.position.y <= Gravity.GROUND_Y + Gravity.MAX_HEIGHT, "height bounded")
		check(scene.director.entries[0].next_gate == gate, "jump does not grant gate")
		check(scene.hud.text.contains("Gravity:") and scene.hud.text.contains("Height:"), "height HUD")
		# Same API for a rival, then verify its actual body height.
		scene.rivals[0].position = scene.gravity.centers[1] + Vector3.UP * Gravity.GROUND_Y
		scene.rival_drives[0].velocity = Vector2(8.0, 0.0)
		scene.apply_height(1, scene.rivals[0], scene.rival_drives[0], DT)
		check(scene.gravity.jumps[1] == 1 and scene.rivals[0].position.y > Gravity.GROUND_Y, "AI uses same jump state")
		# Planar wall sweep must still stop an elevated hull.
		scene.player.position = Vector3(0, Gravity.GROUND_Y + Gravity.MAX_HEIGHT, 0)
		scene.barrier(Vector3(0, 0, 3.0), PI / 2.0, 5.0)
		await physics_frame
		await physics_frame
		var hit := scene.player.move_and_collide(Vector3(0, 0, 5.0))
		check(hit != null and scene.player.position.z < 3.0, "raised hull cannot cross barrier")
		scene.combat.disabled_time[0] = 2.0
		scene.sync_combat_status()
		previous = scene.player.position
		var height: float = scene.gravity.heights[0]
		scene.step_race(DT, RaceInput.Command.new())
		check(scene.player.position == previous and scene.gravity.heights[0] == height, "offline freezes position and jump")
		scene.director.phase = Director.Phase.PLAYER_FINISHED
		scene.step_race(1.0, RaceInput.Command.new())
		check(scene.player.position == previous, "finish freezes jump")
		scene.reset_player()
		check(scene.gravity.jumps == [0, 0, 0, 0] and scene.gravity.landings == [0, 0, 0, 0], "reset clears jump state")
		check(is_equal_approx(scene.player.position.y, Gravity.GROUND_Y), "reset grounds player")
		scene.queue_free()
		await process_frame
	if failures == 0:
		print("PASS: world gravity tests")
	quit(0 if failures == 0 else 1)
