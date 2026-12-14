extends SceneTree
const ArcPulse = preload("res://scripts/arc_pulse.gd")
const RaceInput = preload("res://scripts/race_input.gd")
const RaceDirector = preload("res://scripts/race_director.gd")
const RaceScene = preload("res://scripts/main.gd")
const MainScene = preload("res://scenes/main.tscn")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var model := ArcPulse.new()
	model.reset(4)
	for i in range(6):
		model.apply_hit(1)
	check(model.shields[1] == 0 and model.is_disabled(1), "six hits shut down car")
	check(model.shutdowns[1] == 1 and model.hits == 6, "shutdown counted once")
	model.apply_hit(1)
	check(model.hits == 6 and model.disabled_time[1] == ArcPulse.DISABLE_SECONDS, "offline hit cannot extend timer")
	model.advance_recovery(2.0)
	check(model.is_disabled(1) and is_equal_approx(model.disabled_time[1], 0.5), "race timer advances shutdown")
	model.advance_recovery(0.75)
	check(not model.is_disabled(1) and model.shields[1] == 100, "automatic restart")
	check(is_equal_approx(model.protection_time[1], 0.75), "restart overflow reduces protection")
	model.apply_hit(1)
	check(model.shields[1] == 100 and model.hits == 6, "protection absorbs hit")
	model.advance_recovery(0.75)
	model.apply_hit(1)
	check(model.shields[1] == 82 and not model.is_protected(1), "damage resumes after protection")
	model.reset(4)
	check(model.shutdowns == [0, 0, 0, 0] and not model.is_protected(1), "reset clears lifecycle")
	var scene: RaceScene = MainScene.instantiate() as RaceScene
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.step_race(3.0, RaceInput.Command.new())
	await physics_frame
	await physics_frame
	for i in range(6):
		scene.combat.apply_hit(0)
		scene.combat.apply_hit(1)
	scene.sync_combat_status()
	var player_pos: Vector3 = scene.player.position
	var rival_pos: Vector3 = scene.rivals[0].position
	var player_gate: int = scene.director.entries[0].next_gate
	var rival_gate: int = scene.director.entries[1].next_gate
	var cmd := RaceInput.Command.new()
	cmd.throttle = 1.0
	cmd.fire = true
	check(scene.shutdown_markers[0].visible and scene.shutdown_markers[1].visible, "offline markers visible")
	scene.step_race(0.1, cmd)
	check(scene.player.position == player_pos and scene.rivals[0].position == rival_pos, "disabled cars cannot move")
	check(scene.director.entries[0].next_gate == player_gate and scene.director.entries[1].next_gate == rival_gate, "disabled cars get no gate credit")
	check(scene.combat.fired == 0, "offline player cannot fire")
	check(scene.player.collision_layer == scene.CAR_LAYER and scene.rivals[0].collision_layer == scene.CAR_LAYER, "offline cars remain solid")
	var frozen: float = scene.combat.disabled_time[0]
	scene.director.phase = RaceDirector.Phase.PLAYER_FINISHED
	scene.step_race(1.0, cmd)
	check(scene.combat.disabled_time[0] == frozen, "finish freezes recovery")
	scene.director.phase = RaceDirector.Phase.RUNNING
	scene.step_combat(2.5, false)
	check(not scene.combat.is_disabled(0) and not scene.combat.is_disabled(1), "scene restarts both vehicles")
	check(scene.player.position == player_pos and scene.rivals[0].position == rival_pos, "restart does not teleport")
	check(not scene.shutdown_markers[0].visible and not scene.shutdown_markers[1].visible, "restart removes marker")
	check(scene.director.entries[0].next_gate == player_gate and scene.director.entries[1].next_gate == rival_gate, "restart cannot grant gate")
	scene.reset_player()
	check(scene.combat.shields == [100, 100, 100, 100] and scene.combat.shutdowns == [0, 0, 0, 0], "race reset clears shutdowns")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: vehicle lifecycle tests")
	quit(0 if failures == 0 else 1)
