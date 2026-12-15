extends SceneTree
const Pickups = preload("res://scripts/track_pickups.gd")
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

func signature(model: Pickups) -> Array:
	var result: Array = []
	for item in model.items:
		result.append([item.slot, item.position, item.kind])
	return result

func run_tests() -> void:
	var scene: Race = RaceScene.instantiate() as Race
	check(scene.configure_selection("V01", "P01", "D04"), "selected race")
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.ai_combat_enabled = false
	scene.reset_pickups(12345)
	var first := signature(scene.pickups)
	check(first.size() == 12 and scene.pickup_markers.size() == 12, "twelve visible pickup markers")
	var slots: Array[int] = []
	for item in scene.pickups.items:
		check(item.slot >= 5 and item.slot <= 65 and not slots.has(item.slot), "unique safe slot outside grid")
		check(item.position.distance_to(scene.track[item.slot]) <= 2.001, "inside road margin")
		slots.append(item.slot)
	scene.reset_pickups(12345)
	check(signature(scene.pickups) == first, "same seed reproducible")
	scene.reset_pickups(54321)
	check(signature(scene.pickups) != first, "different seed changes layout")
	var value := scene.pickups.items[0]
	var repair := scene.pickups.items[4]
	check(value.kind == Pickups.Kind.VALUE and repair.kind == Pickups.Kind.REPAIR, "both categories")
	scene.collect_pickups(0, value.position, value.position)
	check(not value.consumed, "countdown blocked")
	scene.director.phase = Director.Phase.RUNNING
	scene.player.position = value.position + Vector3.UP * 0.12
	await physics_frame
	await physics_frame
	scene.step_race(1.0 / 60.0, RaceInput.Command.new())
	check(value.consumed and scene.ledger.credits_for(0) == Pickups.VALUE_CREDITS and not scene.pickup_markers[0].visible, "actual player pickup and credit")
	scene.collect_pickups(1, value.position, value.position)
	check(scene.ledger.credits_for(1) == 0, "cannot collect same item twice")
	var other := scene.pickups.items[1]
	scene.rivals[0].position = other.position + Vector3.UP * 0.12
	await physics_frame
	await physics_frame
	scene.step_rival(0, 1.0 / 60.0)
	check(other.consumed and scene.ledger.credits_for(1) == Pickups.VALUE_CREDITS, "actual AI pickup")
	scene.collect_pickups(0, repair.position, repair.position)
	check(not repair.consumed, "full shield leaves repair available")
	scene.combat.shields[0] = 100
	scene.collect_pickups(0, repair.position, repair.position)
	check(repair.consumed and scene.combat.shields[0] == 120 and scene.pickups.repaired[0] == 20, "repair capped at driver shield")
	check(scene.ledger.credits_for(0) == Pickups.VALUE_CREDITS, "repair grants no credits")
	var second_repair := scene.pickups.items[5]
	scene.combat.shields[1] = 20
	scene.collect_pickups(1, second_repair.position, second_repair.position)
	check(second_repair.consumed and scene.combat.shields[1] == 55, "AI same repair amount")
	var third := scene.pickups.items[2]
	scene.combat.apply_environment_damage(2, 1000)
	scene.collect_pickups(2, third.position, third.position)
	check(not third.consumed, "disabled racer cannot collect")
	check(Pickups.touches(third.position, third.position - Vector3.RIGHT * 4.0, third.position + Vector3.RIGHT * 4.0), "swept planar pickup")
	check(not Pickups.touches(third.position, third.position + Vector3.FORWARD * 4.0, third.position + Vector3.FORWARD * 5.0), "distant path misses")
	scene.collect_pickups(0, third.position, third.position)
	check(third.consumed, "active racer can collect")
	scene.update_hud()
	check(scene.hud.text.contains("Shield repaired: 20"), "HUD repair counter")
	var remaining := scene.pickups.remaining_count()
	scene.director.phase = Director.Phase.PLAYER_FINISHED
	var last := scene.pickups.items[3]
	scene.collect_pickups(0, last.position, last.position)
	check(not last.consumed and scene.pickups.remaining_count() == remaining, "finish freezes items")
	check(not Progress.new().post_result(scene.ledger), "test credits not career")
	var previous_ledger := scene.ledger
	scene.reset_player()
	check(scene.pickups.remaining_count() == 12 and scene.pickup_markers.size() == 12 and scene.pickups.collected == [0, 0, 0, 0], "reset restores pickup set and counters")
	check(scene.ledger != previous_ledger and scene.ledger.credits_for(0) == 0, "reset clears credits")
	scene.queue_free()
	await process_frame
	var neutral: Race = RaceScene.instantiate() as Race
	root.add_child(neutral)
	neutral.set_physics_process(false)
	check(neutral.pickups.items.is_empty() and neutral.pickup_markers.is_empty(), "neutral regression unchanged")
	neutral.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: track pickup tests")
	quit(0 if failures == 0 else 1)
