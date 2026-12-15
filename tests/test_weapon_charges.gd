extends SceneTree
const Pulse = preload("res://scripts/arc_pulse.gd")
const Profiles = preload("res://scripts/driver_profiles.gd")
const Pickups = preload("res://scripts/track_pickups.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const Director = preload("res://scripts/race_director.gd")
const AI = preload("res://scripts/rival_combat.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var model := Pulse.new()
	model.limited_charges = true
	var ids: Array[String] = ["V02", "V03", "V05", "V06", "V11", "V01"]
	var expected: Array[int] = [24, 8, 16, 32, 14, 12]
	for driver_index in range(1, 13):
		var profiles: Array[Dictionary] = []
		for id in ids:
			profiles.append(Profiles.combat("D%02d" % driver_index, id))
		model.configure_racers(profiles)
		model.reset(ids.size())
		check(model.charges == expected, "capacities independent of driver bonuses")
		for i in range(ids.size()):
			check(model.recharge(i) == 0, "full cannot recharge")
			model.charges[i] = 0
			check(not model.has_charge(i), "empty cannot fire")
			check(model.recharge(i) == ceili(float(expected[i]) * 0.5), "half capacity recharge")
			check(model.recharge(i) == ceili(float(expected[i]) * 0.5) and model.charges[i] == expected[i], "cap respected")
	model.limited_charges = false
	model.reset(4)
	check(model.charges == [-1, -1, -1, -1] and model.has_charge(0) and model.recharge(0) == 0, "neutral unlimited fixture")
	var scene: Race = RaceScene.instantiate() as Race
	check(scene.configure_selection("V03", "P03", "D04"), "selected race")
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.ai_combat_enabled = false
	scene.reset_pickups(12345)
	check(scene.pickups.items.size() == 12, "all three pickup categories")
	for i in range(8, 12):
		check(scene.pickups.items[i].kind == Pickups.Kind.CHARGE, "four charge pickups")
	check(scene.combat.charges[0] == 8, "player initial capacity")
	var item := scene.pickups.items[8]
	scene.combat.charges[0] = 0
	scene.collect_pickups(0, item.position, item.position)
	check(not item.consumed and scene.combat.charges[0] == 0, "countdown blocked")
	scene.director.phase = Director.Phase.RUNNING
	scene.player.position = Vector3(0, 0.12, 0)
	scene.rivals[0].position = Vector3(0, 0.12, 6)
	scene.rivals[1].position = Vector3(8, 0.12, 0)
	scene.rivals[2].position = Vector3(-8, 0.12, 0)
	scene.drive.reset(0.0)
	await physics_frame
	await physics_frame
	scene.step_combat(0.01, true)
	check(scene.combat.fired == 0, "empty player cannot fire")
	scene.combat.charges[0] = 1
	check(not scene.combat.try_fire(scene, scene.player, Vector3.ZERO), "invalid direction blocked")
	check(scene.combat.charges[0] == 1, "failed shot does not consume")
	scene.step_combat(0.01, true)
	check(scene.combat.fired == 1 and scene.combat.charges[0] == 0, "successful shot consumes one")
	scene.step_combat(0.3, true)
	check(scene.combat.fired == 1, "empty after last shot")
	scene.collect_pickups(0, item.position, item.position)
	check(item.consumed and scene.combat.charges[0] == 4 and scene.pickups.recharged[0] == 4, "pickup replenishes half capacity")
	check(not scene.pickup_markers[8].visible and scene.ledger.credits_for(0) == 0, "pickup visual and no credits")
	scene.collect_pickups(0, item.position, item.position)
	check(scene.combat.charges[0] == 4, "no double pickup")
	scene.step_combat(1.0, true)
	check(scene.combat.fired == 2 and scene.combat.charges[0] == 3, "fire resumes after cooldown")
	var second := scene.pickups.items[9]
	scene.combat.charges[0] = 7
	scene.collect_pickups(0, second.position, second.position)
	check(second.consumed and scene.combat.charges[0] == 8 and scene.pickups.recharged[0] == 5, "partial refill capped")
	var third := scene.pickups.items[10]
	scene.collect_pickups(0, third.position, third.position)
	check(not third.consumed, "full leaves pickup")
	scene.combat.charges[1] = 0
	var bodies: Array[CharacterBody3D] = [scene.player]
	bodies.append_array(scene.rivals)
	check(AI.target_for(scene.get_world_3d().direct_space_state, bodies, scene.combat, 1, Vector3.FORWARD, false) == -1, "AI empty cannot target")
	scene.rivals[0].position = third.position + Vector3.UP * 0.12
	await physics_frame
	await physics_frame
	scene.step_rival(0, 1.0 / 60.0)
	check(third.consumed and scene.combat.charges[1] == ceili(float(scene.combat.charge_cap(1)) * 0.5), "AI movement collects refill")
	var fourth := scene.pickups.items[11]
	scene.combat.charges[2] = 0
	scene.combat.apply_environment_damage(2, 1000)
	scene.collect_pickups(2, fourth.position, fourth.position)
	check(not fourth.consumed and scene.combat.charges[2] == 0, "offline blocked")
	scene.step_combat(1.0, false)
	check(not scene.combat.is_disabled(2) and scene.combat.charges[2] == 0, "respawn does not refill")
	scene.update_hud()
	check(scene.hud.text.contains("Weapon charges: 8/8"), "HUD charge counter")
	scene.director.phase = Director.Phase.PLAYER_FINISHED
	scene.collect_pickups(2, fourth.position, fourth.position)
	check(not fourth.consumed, "finish blocks refill")
	scene.reset_player()
	check(scene.combat.charges[0] == 8 and scene.pickups.remaining_count() == 12 and scene.pickups.recharged == [0, 0, 0, 0], "reset refills and restores items")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: weapon charge tests")
	quit(0 if failures == 0 else 1)
