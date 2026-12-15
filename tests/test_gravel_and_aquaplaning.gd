extends SceneTree
const Terrain = preload("res://scripts/world_terrain.gd")
const Gravity = preload("res://scripts/world_gravity.gd")
const Drive = preload("res://scripts/arcade_drive.gd")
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
	var path: Array[Vector3] = []
	for i in range(80):
		var angle := TAU * float(i) / 80.0
		path.append(Vector3(35.0 * cos(angle), 0.0, 23.0 * sin(angle)))
	var ids: Array[String] = ["V10", "V03", "V12", "V06"]
	var terrain := Terrain.new()
	terrain.configure("P10", path, ids)
	check(terrain.label() == "LOOSE GRAVEL" and terrain.centers.size() == 2, "gravel patches")
	var center := terrain.centers[0]
	var truck := Drive.new()
	var ordinary := Drive.new()
	for i in range(600):
		terrain.step(0, truck, center, DT, 1.0, 0.0, 0.0, false, true)
		terrain.step(1, ordinary, center, DT, 1.0, 0.0, 0.0, false, true)
	check(is_equal_approx(truck.velocity.length(), Drive.ROAD_SPEED * 0.97), "specialist gravel speed")
	check(is_equal_approx(ordinary.velocity.length(), Drive.ROAD_SPEED * 0.72), "ordinary gravel speed")
	check(truck.acceleration == Drive.ACCELERATION and ordinary.road_grip == Drive.ROAD_GRIP, "gravel baseline")
	var jumps := Gravity.new()
	jumps.configure("P10", path, ids)
	check(jumps.active() and jumps.factor() == 1.0, "Rubicon jump zones")
	check(jumps.launch_for("V10") < jumps.launch_for("V03"), "suspension reduces launch")
	check(jumps.landing_retention("V10") == 0.96 and jumps.landing_retention("V03") == 0.78, "individual landing retention")
	for i in range(120):
		jumps.step(0, jumps.centers[0], 8.0, DT)
		jumps.step(1, jumps.centers[0], 8.0, DT)
	check(jumps.jumps[0] == 1 and jumps.landings[0] == 1 and jumps.landings[1] == 1, "one jump and landing per entry")
	jumps.configure("P08", path, ids)
	check(jumps.landing_retention("V10") == 1.0, "old gravity rules unchanged")
	terrain.configure("P12", path, ids)
	check(terrain.label() == "AQUAPLANING", "wet asphalt zones")
	check(terrain.factors("V03", 0.0) == [1.0, 1.0, 1.0, 1.0, 1.0], "no additional loss at low speed")
	check(is_equal_approx(float(terrain.factors("V03", 13.0)[3]), 0.66), "interpolated grip")
	check(is_equal_approx(float(terrain.factors("V03", 30.0)[3]), 0.32), "high speed grip bounded")
	check(float(terrain.factors("V12", 18.0)[3]) > float(terrain.factors("V03", 18.0)[3]), "active tread advantage")
	var neon := Drive.new()
	ordinary.reset()
	neon.velocity = Vector2(5, 20)
	ordinary.velocity = Vector2(5, 20)
	terrain.step(2, neon, center, DT, 1.0, 0.0, 0.0, false, true)
	terrain.step(1, ordinary, center, DT, 1.0, 0.0, 0.0, false, true)
	check(absf(neon.velocity.x) < absf(ordinary.velocity.x), "wet specialist lateral control")
	check(neon.road_grip == Drive.ROAD_GRIP and ordinary.braking == Drive.BRAKING, "wet baseline restored")
	var scene: Race = RaceScene.instantiate() as Race
	check(scene.configure_selection("V10", "P10", "D05"), "Rubicon selection")
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.ai_combat_enabled = false
	check(scene.terrain_markers.size() == 2 and scene.jump_markers.size() == 2, "Rubicon markers")
	scene.player.position = scene.gravity.centers[0] + Vector3.UP * Gravity.GROUND_Y
	var forward: Vector3 = (scene.track[16] - scene.track[15]).normalized()
	scene.drive.reset(atan2(forward.x, forward.z))
	scene.drive.velocity = scene.drive.forward() * 8.0
	var before: Vector3 = scene.player.position
	scene.step_race(1.0, RaceInput.Command.new())
	check(scene.player.position == before and scene.gravity.jumps[0] == 0, "countdown frozen")
	scene.director.phase = Director.Phase.RUNNING
	await physics_frame
	await physics_frame
	scene.step_race(DT, RaceInput.Command.new())
	check(scene.gravity.jumps[0] == 1 and scene.player.position.y > Gravity.GROUND_Y, "actual body jumps")
	# Isolate the landing tick from motor and collision effects.
	scene.drive.velocity = Vector2(0, 8)
	for i in range(90):
		scene.apply_height(0, scene.player, scene.drive, DT)
	check(scene.gravity.landings[0] == 1 and is_equal_approx(scene.drive.velocity.length(), 8.0 * 0.96), "one specialist landing penalty")
	scene.rivals[0].position = scene.gravity.centers[1] + Vector3.UP * Gravity.GROUND_Y
	scene.rival_drives[0].velocity = Vector2(0, 8)
	for i in range(90):
		scene.apply_height(1, scene.rivals[0], scene.rival_drives[0], DT)
	check(scene.gravity.landings[1] == 1 and is_equal_approx(scene.rival_drives[0].velocity.length(), 8.0 * scene.gravity.landing_retention(scene.rival_vehicle_ids[0])), "AI same landing rule")
	check(is_equal_approx(scene.player.position.y, Gravity.GROUND_Y), "grounded")
	scene.reset_player()
	check(scene.gravity.jumps == [0, 0, 0, 0] and scene.gravity.landings == [0, 0, 0, 0], "Rubicon reset")
	scene.queue_free()
	await process_frame
	var city: Race = RaceScene.instantiate() as Race
	check(city.configure_selection("V12", "P12", "D04"), "city selection")
	root.add_child(city)
	city.set_physics_process(false)
	city.ai_combat_enabled = false
	check(city.terrain_markers.size() == 2 and not city.gravity.active(), "city patches only")
	city.player.position = city.terrain.centers[0] + Vector3.UP * 0.12
	forward = (city.track[21] - city.track[20]).normalized()
	city.drive.reset(atan2(forward.x, forward.z))
	var accel: float = city.drive.acceleration
	var grip: float = city.drive.road_grip
	var cmd := RaceInput.Command.new()
	cmd.throttle = 1.0
	before = city.player.position
	city.step_race(1.0, cmd)
	check(city.player.position == before and city.terrain.entries[0] == 0, "city countdown")
	city.director.phase = Director.Phase.RUNNING
	await physics_frame
	await physics_frame
	city.step_race(DT, cmd)
	check(city.terrain.inside[0] and is_equal_approx(city.drive.velocity.length(), accel * DT), "slow city travel unaffected")
	city.drive.velocity = city.drive.forward() * 19.0
	city.step_race(DT, cmd)
	check(city.hud.text.contains("AQUAPLANING") and city.hud.text.contains("EXPOSED"), "wet HUD")
	check(city.drive.acceleration == accel and city.drive.road_grip == grip, "city base unchanged")
	city.rivals[1].position = city.terrain.centers[1] + Vector3.UP * 0.12
	city.step_rival(1, DT)
	check(city.terrain.inside[2], "city AI same motor path")
	city.combat.disabled_time[0] = 2.0
	city.sync_combat_status()
	before = city.player.position
	city.step_race(DT, cmd)
	check(city.player.position == before, "city offline stationary")
	city.director.phase = Director.Phase.PLAYER_FINISHED
	city.step_race(1.0, cmd)
	check(city.player.position == before, "city finish frozen")
	city.reset_player()
	check(city.terrain.entries == [0, 0, 0, 0], "city reset")
	city.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: gravel and aquaplaning tests")
	quit(0 if failures == 0 else 1)
