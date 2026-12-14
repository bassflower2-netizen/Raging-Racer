extends SceneTree
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const RaceInput = preload("res://scripts/race_input.gd")
const RaceDirector = preload("res://scripts/race_director.gd")
const RivalCombat = preload("res://scripts/rival_combat.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var scene: Race = RaceScene.instantiate() as Race
	check(scene.configure_selection("V12", "P10", "D04"), "selected race")
	root.add_child(scene)
	scene.set_physics_process(false)
	check(scene.ai_combat_enabled, "menu race enables AI combat")
	var idle := RaceInput.Command.new()
	scene.step_race(1.0, idle)
	check(scene.combat.fired == 0, "countdown forbids AI fire")
	scene.step_race(2.0, idle)
	scene.player.position = Vector3(0, 0.12, 8)
	scene.rivals[0].position = Vector3(0, 0.12, 0)
	scene.rivals[1].position = Vector3(-8, 0.12, 0)
	scene.rivals[2].position = Vector3(8, 0.12, 0)
	scene.rival_drives[0].reset(0.0)
	scene.rival_drives[1].reset(-PI / 2.0)
	scene.rival_drives[2].reset(PI / 2.0)
	var bodies: Array[CharacterBody3D] = [scene.player]
	bodies.append_array(scene.rivals)
	await physics_frame
	await physics_frame
	var space := scene.get_world_3d().direct_space_state
	var aim := Vector3(0, 0, 1)
	check(RivalCombat.target_for(space, bodies, scene.combat, 1, aim, false) == 0, "forward target")
	check(RivalCombat.target_for(space, bodies, scene.combat, 1, -aim, false) == -1, "no target behind")
	check(RivalCombat.target_for(space, bodies, scene.combat, 1, aim, true) == -1, "recovery blocks firing")
	scene.combat.protection_time[0] = 1.0
	check(RivalCombat.target_for(space, bodies, scene.combat, 1, aim, false) == -1, "protected target ignored")
	scene.combat.protection_time[0] = 0.0
	scene.combat.disabled_time[1] = 1.0
	check(RivalCombat.target_for(space, bodies, scene.combat, 1, aim, false) == -1, "offline shooter cannot fire")
	scene.combat.disabled_time[1] = 0.0
	scene.step_combat(0.01, false)
	check(scene.combat.fired_by == [0, 1, 0, 0], "AI fires autonomously only with target")
	check(is_equal_approx(scene.combat.cooldown_for(1), scene.combat.fire_interval(1)), "AI respects individual cooldown")
	scene.step_combat(0.3, false)
	check(scene.combat.shields[0] == 100 and scene.combat.fired == 1, "AI hit applies Dennis damage, no early repeat")
	scene.combat.reset(4)
	# Put another rival first in the line, with the player farther away.
	scene.rivals[1].position = Vector3(0, 0.12, 5)
	scene.player.position = Vector3(0, 0.12, 12)
	await physics_frame
	await physics_frame
	check(RivalCombat.target_for(space, bodies, scene.combat, 1, aim, false) == 2, "nearest rival instead of player")
	scene.combat.protection_time[2] = 1.0
	check(RivalCombat.target_for(space, bodies, scene.combat, 1, aim, false) == -1, "protected rival blocks farther target")
	scene.combat.protection_time[2] = 0.0
	scene.step_combat(0.01, false)
	scene.step_combat(0.2, false)
	check(scene.combat.shields[2] == 85 and scene.combat.shields[0] == 120, "rival attacks rival, not through it")
	scene.combat.reset(4)
	scene.barrier(Vector3(0, 0, 2.5), PI / 2.0, 4.0)
	await physics_frame
	await physics_frame
	check(RivalCombat.target_for(space, bodies, scene.combat, 1, aim, false) == -1, "barrier blocks AI decision")
	scene.step_combat(0.01, false)
	check(scene.combat.fired_by[1] == 0, "no shot at barrier")
	scene.director.phase = RaceDirector.Phase.PLAYER_FINISHED
	var count: int = scene.combat.fired
	scene.step_combat(1.0, false)
	check(scene.combat.fired == count, "finish forbids AI fire")
	scene.reset_player()
	check(scene.combat.fired_by == [0, 0, 0, 0] and scene.combat.shots.is_empty(), "reset clears AI shots and counters")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: rival combat tests")
	quit(0 if failures == 0 else 1)
