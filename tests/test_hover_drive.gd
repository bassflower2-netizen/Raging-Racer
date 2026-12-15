extends SceneTree
const Hover = preload("res://scripts/hover_drive.gd")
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
	var model := Hover.new()
	var ids: Array[String] = ["V06", "V05", "V11"]
	for i in range(1, 13):
		model.configure("P%02d" % i, ids)
		check(model.enabled_for(0) and not model.enabled_for(1) and not model.enabled_for(2), "only V06 on all worlds")
		var y := Hover.GROUND_Y
		for j in range(120):
			y = model.next_y(0, y, DT)
			check(y <= Hover.GROUND_Y + Hover.STANDARD_HEIGHT + 0.00001, "bounded height")
		check(is_equal_approx(y, Hover.GROUND_Y + model.target_height(0)), "stable hover target")
		check(model.next_y(1, Hover.GROUND_Y, DT) == Hover.GROUND_Y, "ordinary chassis stays unchanged")
	check(not model.enabled_for(-1) and not model.enabled_for(3), "invalid index")
	model.configure("P08", ids)
	check(model.target_height(0) == 0.16, "heavy gravity reduced target")
	check(is_equal_approx(model.next_y(0, Hover.GROUND_Y, DT), Hover.GROUND_Y + 0.5 * DT), "heavy gravity reduced lift rate")
	for pair in [["P06", "D04"], ["P08", "D05"], ["P11", "D11"], ["P05", "D01"]]:
		var scene: Race = RaceScene.instantiate() as Race
		check(scene.configure_selection("V06", pair[0], pair[1]), "V06 with independent driver")
		root.add_child(scene)
		scene.set_physics_process(false)
		scene.ai_combat_enabled = false
		check(scene.hover.enabled_for(0), "selected chassis activates hover")
		check(is_equal_approx(scene.player.position.y, Hover.GROUND_Y), "start grounded")
		var base_speed: float = scene.drive.road_speed
		var base_grip: float = scene.drive.road_grip
		scene.step_race(1.0, RaceInput.Command.new())
		check(is_equal_approx(scene.player.position.y, Hover.GROUND_Y), "countdown grounded")
		scene.director.phase = Director.Phase.RUNNING
		await physics_frame
		await physics_frame
		var gate: int = scene.director.entries[0].next_gate
		for i in range(60):
			scene.step_race(DT, RaceInput.Command.new())
		check(is_equal_approx(scene.player.position.y, Hover.GROUND_Y + scene.hover.target_height(0)), "actual body reaches target")
		check(scene.director.entries[0].next_gate == gate and scene.drive.velocity == Vector2.ZERO, "no horizontal movement or gate from hover")
		check(scene.hud.text.contains("ANTIGRAV"), "hover HUD")
		check(scene.drive.road_speed == base_speed and scene.drive.road_grip == base_grip, "composed motor preserved")
		if scene.gravity.active():
			check(scene.gravity.jumps[0] == 0 and scene.gravity.heights[0] == 0.0, "no double vertical mode")
		if pair[0] == "P06":
			# The V06 rival also lifts; ordinary rivals remain on their wheels.
			check(scene.hover.enabled_for(2) and scene.rivals[1].position.y > Hover.GROUND_Y, "autonomous rival hover")
			check(is_equal_approx(scene.rivals[0].position.y, Hover.GROUND_Y), "ordinary rival grounded")
			scene.player.position = Vector3(0, Hover.GROUND_Y + Hover.STANDARD_HEIGHT, 0)
			scene.barrier(Vector3(0, 0, 3.0), PI / 2.0, 5.0)
			await physics_frame
			await physics_frame
			var hit := scene.player.move_and_collide(Vector3(0, 0, 5.0))
			check(hit != null and scene.player.position.z < 3.0, "hover does not bypass barrier")
		if pair[0] == "P05":
			scene.player.position = scene.water.centers[0] + Vector3.UP * scene.player.position.y
			await physics_frame
			await physics_frame
			scene.step_race(DT, RaceInput.Command.new())
			check(scene.water.mode(0) == "HOVER WATER", "water hover mode")
			check(is_equal_approx(scene.player.position.y, Hover.GROUND_Y + Hover.STANDARD_HEIGHT), "water preserves hover")
		var previous: Vector3 = scene.player.position
		scene.combat.disabled_time[0] = 2.0
		scene.sync_combat_status()
		scene.step_race(DT, RaceInput.Command.new())
		check(scene.player.position == previous, "offline freezes body")
		scene.director.phase = Director.Phase.PLAYER_FINISHED
		scene.step_race(1.0, RaceInput.Command.new())
		check(scene.player.position == previous, "finish freezes body")
		scene.reset_player()
		check(is_equal_approx(scene.player.position.y, Hover.GROUND_Y) and scene.drive.velocity == Vector2.ZERO, "reset grounded")
		scene.queue_free()
		await process_frame
	var neutral: Race = RaceScene.instantiate() as Race
	root.add_child(neutral)
	neutral.set_physics_process(false)
	check(not neutral.hover.enabled_for(0), "neutral fixture no hover")
	neutral.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: hover drive tests")
	quit(0 if failures == 0 else 1)
