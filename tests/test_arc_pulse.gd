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
	var scene: RaceScene = MainScene.instantiate() as RaceScene
	root.add_child(scene)
	scene.set_physics_process(false)
	var cmd := RaceInput.Command.new()
	cmd.fire = true
	scene.step_race(1.0, cmd)
	check(scene.combat.fired == 0, "countdown blocks firing")
	scene.step_race(2.0, RaceInput.Command.new())
	# Put cars in an open flat test area outside the ring; this is a fixture,
	# not a gameplay teleport. Use real colliders and the actual combat controller.
	scene.player.position = Vector3(0, 0.12, 0)
	scene.rivals[0].position = Vector3(0, 0.12, 8)
	scene.rivals[1].position = Vector3(-8, 0.12, 0)
	scene.rivals[2].position = Vector3(8, 0.12, 0)
	scene.drive.reset(0.0)
	var bodies: Array[CharacterBody3D] = [scene.player]
	bodies.append_array(scene.rivals)
	await physics_frame
	await physics_frame
	scene.step_combat(1.0 / 60.0, true)
	check(scene.combat.fired == 1 and scene.combat.shots.size() == 1, "fire creates visible projectile")
	var visual: MeshInstance3D = scene.combat.shots[0].visual if scene.combat.shots.size() > 0 else null
	check(is_instance_valid(visual) and visual.get_parent() == scene, "visual attached")
	scene.step_combat(0.1, true)
	check(scene.combat.fired == 1, "cooldown blocks repeat")
	scene.step_combat(0.3, false)
	check(scene.combat.shields[1] == 82 and scene.combat.hits == 1, "swept query hits real rival exactly once")
	check(scene.combat.shields[0] == 100, "owner excluded")
	check(scene.combat.shots.is_empty(), "hit removes shot")
	scene.step_combat(0.3, false)
	check(scene.combat.fired == 1 and scene.combat.shields[1] == 82, "release does not fire or repeat damage")
	scene.step_combat(0.01, true)
	check(scene.combat.fired == 2, "fire after cooldown")
	scene.combat.reset(4)
	check(scene.combat.shots.is_empty() and scene.combat.shields == [100, 100, 100, 100] and scene.combat.cooldown == 0.0, "reset restores combat state")
	check(not is_instance_valid(visual) or visual.get_parent() == null, "removed visual detached")
	# Static barrier between player and target must absorb the packet.
	scene.barrier(Vector3(0, 0, 4), PI / 2.0, 4.0)
	await physics_frame
	await physics_frame
	scene.step_combat(0.01, true)
	scene.step_combat(0.4, false)
	check(scene.combat.shields[1] == 100 and scene.combat.hits == 0 and scene.combat.shots.is_empty(), "wall blocks target")
	# Fire into an empty corridor; range, not a hit, ends the shot.
	scene.combat.reset(4)
	scene.drive.reset(PI)
	scene.step_combat(0.01, true)
	scene.step_combat(1.0, false)
	check(scene.combat.shots.is_empty() and scene.combat.hits == 0, "miss expires at max range")
	for i in range(10):
		scene.combat.apply_hit(1)
	check(scene.combat.shields[1] == 0, "shield cannot go negative")
	scene.director.phase = RaceDirector.Phase.PLAYER_FINISHED
	var count: int = scene.combat.fired
	scene.step_combat(1.0, true)
	check(scene.combat.fired == count, "finish blocks fire")
	scene.reset_player()
	check(scene.combat.shields == [100, 100, 100, 100] and scene.combat.hits == 0, "race restart clears combat")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: arc pulse tests")
	quit(0 if failures == 0 else 1)
