extends SceneTree
const Brain = preload("res://scripts/rival_brain.gd")
const Drive = preload("res://scripts/arcade_drive.gd")
const Strategy = preload("res://scripts/rival_pickup_strategy.gd")
const Pickups = preload("res://scripts/track_pickups.gd")
const Pulse = preload("res://scripts/arc_pulse.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const Director = preload("res://scripts/race_director.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func item_at(path: Array[Vector3], slot: int, kind: int, offset: float, id: String) -> Pickups.Item:
	var item := Pickups.Item.new()
	item.slot = slot
	item.kind = kind
	item.id = id
	var tangent := (path[(slot + 1) % path.size()] - path[posmod(slot - 1, path.size())]).normalized()
	item.position = path[slot] + Vector3(tangent.z, 0, -tangent.x) * offset
	return item

func run_tests() -> void:
	var path: Array[Vector3] = []
	for i in range(80):
		var angle := TAU * float(i) / 80.0
		path.append(Vector3(35.0 * cos(angle), 0.0, 23.0 * sin(angle)))
	var position := path[16]
	var tangent := (path[17] - path[16]).normalized()
	var motor := Drive.new()
	motor.reset(atan2(tangent.x, tangent.z))
	var brain := Brain.new()
	brain.reset(1, position)
	var model := Pulse.new()
	model.limited_charges = true
	model.reset(4)
	var pickups := Pickups.new()
	var repair := item_at(path, 19, Pickups.Kind.REPAIR, 2.0, "repair")
	var charge := item_at(path, 20, Pickups.Kind.CHARGE, -2.0, "charge")
	var value := item_at(path, 18, Pickups.Kind.VALUE, 0.0, "value")
	pickups.items.assign([repair, charge, value])
	check(Strategy.choose(path, position, motor.forward(), brain, pickups, model, 1).get("id") == "value", "healthy full AI prefers value")
	model.shields[1] = 20
	var chosen := Strategy.choose(path, position, motor.forward(), brain, pickups, model, 1)
	check(chosen.get("id") == "repair", "damaged AI prefers repair")
	var empty: Array[Vector3] = []
	brain.decide(path, position, motor, empty, 1.0 / 60.0, chosen)
	check(brain.pickup_target == "repair" and is_equal_approx(brain.desired_lane, 2.0), "pickup changes driving lane")
	brain.reset(1, position)
	var blocked: Array[Vector3] = [position + tangent * 4.0]
	brain.decide(path, position, motor, blocked, 1.0 / 60.0, chosen)
	check(brain.pickup_target.is_empty() and brain.lane_hold > 0.0, "collision avoidance priority")
	brain.reset(1, position)
	repair.consumed = true
	model.charges[1] = 0
	check(Strategy.choose(path, position, motor.forward(), brain, pickups, model, 1).get("id") == "charge", "depleted AI chooses charge")
	charge.consumed = true
	value.consumed = true
	pickups.items.append(item_at(path, 15, Pickups.Kind.REPAIR, 0.0, "behind"))
	pickups.items.append(item_at(path, 40, Pickups.Kind.REPAIR, 0.0, "far"))
	check(Strategy.choose(path, position, motor.forward(), brain, pickups, model, 1).is_empty(), "behind and far items ignored")
	repair.consumed = false
	check(Strategy.choose(path, position, -motor.forward(), brain, pickups, model, 1).is_empty(), "wrong direction ignored")
	brain.reverse_remaining = 0.5
	check(Strategy.choose(path, position, motor.forward(), brain, pickups, model, 1).is_empty(), "recovery priority")
	brain.reset(1, position)
	model.apply_environment_damage(1, 1000)
	check(Strategy.choose(path, position, motor.forward(), brain, pickups, model, 1).is_empty(), "disabled AI ignored")
	# Real moving car in scene, repair off its default center lane.
	var scene: Race = RaceScene.instantiate() as Race
	check(scene.configure_selection("V01", "P01", "D04"), "selected scene")
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.ai_combat_enabled = false
	scene.director.phase = Director.Phase.RUNNING
	scene.reset_pickups(12345)
	for item in scene.pickups.items:
		item.consumed = true
	var target := scene.pickups.items[4]
	target.consumed = false
	target.slot = 20
	target.position = item_at(scene.track, 20, Pickups.Kind.REPAIR, 2.0, "scene").position
	scene.pickup_markers[4].position = target.position + Vector3.UP * 0.65
	scene.player.position = Vector3.ZERO
	scene.rivals[0].position = Vector3(8, 0.12, 0)
	scene.rivals[2].position = Vector3(-8, 0.12, 0)
	var start := scene.track[16] + Vector3.UP * 0.12
	var direction := (scene.track[17] - scene.track[16]).normalized()
	scene.rivals[1].position = start
	scene.rival_drives[1].reset(atan2(direction.x, direction.z))
	scene.rival_brains[1].reset(1, start)
	scene.combat.shields[2] = 20
	await physics_frame
	await physics_frame
	var targeted := false
	for i in range(180):
		var before := scene.rivals[1].position
		scene.step_rival(1, 1.0 / 60.0)
		targeted = targeted or scene.rival_brains[1].pickup_target == target.id
		check(scene.rivals[1].position.distance_to(before) < 0.65, "no pickup teleport")
		if target.consumed:
			break
		await physics_frame
	check(targeted and target.consumed and scene.combat.shields[2] == 55, "real AI steers to and collects repair")
	scene.reset_player()
	check(scene.rival_brains[1].pickup_target.is_empty(), "reset clears intention")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: rival pickup strategy tests")
	quit(0 if failures == 0 else 1)
