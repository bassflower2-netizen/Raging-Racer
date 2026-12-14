extends SceneTree
const ArcadeDrive = preload("res://scripts/arcade_drive.gd")
const MainScene = preload("res://scenes/main.tscn")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var drive := ArcadeDrive.new()
	drive.velocity = Vector2(8, 10)
	check(drive.resolve_impact(Vector2(-1, 0)), "incoming collision reported")
	check(drive.velocity.x < 0.0 and drive.velocity.y > 0.0, "bounce away and preserve slide")
	check(drive.velocity.length() < Vector2(8, 10).length(), "impact dissipates energy")
	var after := drive.velocity
	check(not drive.resolve_impact(Vector2(-1, 0)) and drive.velocity == after, "separating contact unchanged")
	check(not drive.resolve_impact(Vector2.ZERO), "invalid normal ignored")
	var scene := MainScene.instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	await physics_frame
	await physics_frame
	var player: CharacterBody3D = scene.player
	var start: Vector3 = player.position
	var hit := player.move_and_collide(Vector3(12, 0, 0))
	check(hit != null, "outer barrier stops player")
	if hit != null:
		check(hit.get_collider() is StaticBody3D, "barrier is physical static body")
	check(player.position.x < start.x + 7.0, "no crossing outer barrier")
	scene.reset_player()
	await physics_frame
	await physics_frame
	start = player.position
	hit = player.move_and_collide(Vector3(-12, 0, 0))
	check(hit != null, "inner barrier stops player")
	if hit != null:
		check(hit.get_collider() is StaticBody3D, "inner barrier is physical")
	scene.reset_player()
	var rival: CharacterBody3D = scene.rivals[0]
	rival.position = player.position + Vector3(0, 0, 4)
	await physics_frame
	await physics_frame
	hit = player.move_and_collide(Vector3(0, 0, 5))
	check(hit != null, "player hits rival")
	if hit != null:
		check(hit.get_collider() == rival, "rival is actual collider")
	# Reset must restore player and every rival to a non-overlapping start grid.
	scene.reset_player()
	check(player.position.is_equal_approx(start), "reset restores player")
	for other in scene.rivals:
		check(player.position.distance_to(other.position) > 2.7, "clear starting distance")
	check(scene.impact_count == 0, "reset clears impacts")
	scene.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: collision tests")
	quit(0 if failures == 0 else 1)
