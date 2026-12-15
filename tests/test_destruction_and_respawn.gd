extends SceneTree
const Pulse = preload("res://scripts/arc_pulse.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const Director = preload("res://scripts/race_director.gd")
const RaceInput = preload("res://scripts/race_input.gd")
const Progress = preload("res://scripts/career_progress.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var model := Pulse.new()
	model.rapid_opponent_respawn = true
	model.reset(4)
	model.apply_hit(1, 100, 0)
	model.advance_recovery(0.99)
	check(model.is_disabled(1), "opponent not yet respawned at 0.99")
	model.advance_recovery(0.01)
	check(not model.is_disabled(1) and model.shields[1] == 100, "opponent respawns at 1.00")
	check(is_equal_approx(model.protection_time[1], 1.0), "existing protection retained")
	model.apply_hit(0, 100, 1)
	model.advance_recovery(1.0)
	check(model.is_disabled(0) and is_equal_approx(model.disabled_time[0], 1.5), "player timing unchanged pending decision")
	model.reset(4)
	model.apply_hit(1, 100, 0)
	for i in range(60):
		model.advance_recovery(1.0 / 60.0)
	check(not model.is_disabled(1), "exact 60 physics steps")
	var scene: Race = RaceScene.instantiate() as Race
	check(scene.configure_selection("V02", "P02", "D04"), "selected race")
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.ai_combat_enabled = false
	check(scene.combat.rapid_opponent_respawn, "selected race uses new rule")
	scene.player.position = Vector3(0, 0.12, 0)
	scene.rivals[0].position = Vector3(0, 0.12, 6)
	scene.rivals[1].position = Vector3(8, 0.12, 0)
	scene.rivals[2].position = Vector3(-8, 0.12, 0)
	scene.drive.reset(0.0)
	scene.combat.shields[1] = 1
	scene.step_combat(1.0, true)
	check(scene.combat.fired == 0 and scene.ledger.credits_for(0) == 0, "countdown blocked")
	scene.director.phase = Director.Phase.RUNNING
	await physics_frame
	await physics_frame
	var destroyed_at: Vector3 = scene.rivals[0].position
	var gate: int = scene.director.entries[1].next_gate
	scene.step_combat(0.01, true)
	scene.step_combat(0.1, false)
	check(scene.combat.is_disabled(1) and is_equal_approx(scene.combat.disabled_time[1], 1.0), "real projectile destroys opponent")
	check(scene.ledger.credits_for(0) == scene.DESTRUCTION_CREDITS, "real destruction pays owner once")
	check(scene.shutdown_markers[1].visible and scene.respawn_positions.get(1) == destroyed_at, "destruction location recorded")
	check(scene.rivals[0].collision_layer == scene.CAR_LAYER, "wreck reserves spawn location")
	for child in scene.rivals[0].get_children():
		if child is MeshInstance3D and child != scene.shutdown_markers[1]:
			check(not child.visible, "destroyed vehicle hidden")
	scene.combat.apply_hit(1, 100, 0)
	check(scene.ledger.credits_for(0) == scene.DESTRUCTION_CREDITS, "offline hit cannot pay twice")
	scene.step_rival(0, 0.1)
	check(scene.rivals[0].position == destroyed_at and scene.director.entries[1].next_gate == gate, "offline stationary and no gate")
	scene.step_combat(0.99, false)
	check(scene.combat.is_disabled(1), "scene before one second")
	scene.step_combat(0.01, false)
	check(not scene.combat.is_disabled(1) and scene.combat.shields[1] == scene.combat.shield_cap(1), "scene returns at one second")
	check(scene.rivals[0].position == destroyed_at and scene.director.entries[1].next_gate == gate and not scene.shutdown_markers[1].visible, "exact position and no progress")
	for child in scene.rivals[0].get_children():
		if child is MeshInstance3D and child != scene.shutdown_markers[1]:
			check(child.visible, "respawn restores vehicle")
	scene.combat.apply_hit(1, 1000, 0)
	check(scene.ledger.credits_for(0) == scene.DESTRUCTION_CREDITS, "protection prevents immediate reward")
	scene.step_combat(1.0, false)
	scene.combat.shields[1] = 1
	scene.step_combat(0.01, true)
	scene.step_combat(0.1, false)
	check(scene.ledger.credits_for(0) == 2 * scene.DESTRUCTION_CREDITS, "new life earns new reward")
	# Environmental shutdown shares lifecycle but has no attacker credit.
	scene.combat.apply_environment_damage(3, 1000)
	scene.sync_combat_status()
	check(scene.combat.is_disabled(3) and scene.ledger.credits_for(0) == 2 * scene.DESTRUCTION_CREDITS and scene.ledger.credits_for(2) == 0, "environment not credited")
	# Genuine AI-owned projectile, with the same damage and credit path.
	scene.combat.shields[0] = 1
	check(scene.combat.try_fire(scene, scene.rivals[1], Vector3.LEFT, 2), "AI shot spawned")
	scene.step_combat(0.4, false)
	check(scene.combat.is_disabled(0) and scene.ledger.credits_for(2) == scene.DESTRUCTION_CREDITS, "AI owner receives own credits")
	scene.update_hud()
	check(scene.hud.text.contains("Race credits (test): 40"), "test-only credits shown")
	var pending: float = scene.combat.disabled_time[0]
	scene.director.phase = Director.Phase.PLAYER_FINISHED
	scene.step_combat(2.0, true)
	check(scene.combat.disabled_time[0] == pending, "finish freezes lifecycle")
	check(not Progress.new().post_result(scene.ledger), "development cannot pay career")
	var previous_ledger := scene.ledger
	scene.reset_player()
	check(scene.ledger != previous_ledger and scene.ledger.credits_for(0) == 0 and scene.ledger.credits_for(2) == 0, "new attempt clears credits")
	check(scene.respawn_positions.is_empty() and scene.combat.shutdowns == [0, 0, 0, 0], "reset clears pending destruction")
	check(not previous_ledger.record_value_pickup("late", "item", 0, 20), "abandoned attempt sealed")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: destruction and respawn tests")
	quit(0 if failures == 0 else 1)
