extends Node3D
## Original greybox prototype; no original game assets or code.
const RaceDirector = preload("res://scripts/race_director.gd")
const ArcadeDrive = preload("res://scripts/arcade_drive.gd")
const RaceInput = preload("res://scripts/race_input.gd")
const RivalBrain = preload("res://scripts/rival_brain.gd")
const ArcPulse = preload("res://scripts/arc_pulse.gd")
const RaceLedger = preload("res://scripts/race_ledger.gd")
const TrackPickups = preload("res://scripts/track_pickups.gd")
const PickupStrategy = preload("res://scripts/rival_pickup_strategy.gd")
const UpgradeProfiles = preload("res://scripts/upgrade_profiles.gd")
const CareerSave = preload("res://scripts/career_save.gd")
const CareerRules = preload("res://scripts/career_rules.gd")
const CareerProgress = preload("res://scripts/career_progress.gd")
const CareerPoints = preload("res://scripts/career_points.gd")
# Provisional credit amount, not a final economy value.
const DESTRUCTION_CREDITS: int = 20
const WorldHazards = preload("res://scripts/world_hazards.gd")
const WorldWind = preload("res://scripts/world_wind.gd")
const WorldGravity = preload("res://scripts/world_gravity.gd")
const WorldWater = preload("res://scripts/world_water.gd")
const HoverDrive = preload("res://scripts/hover_drive.gd")
const WorldTerrain = preload("res://scripts/world_terrain.gd")
const RivalCombat = preload("res://scripts/rival_combat.gd")
const Catalog = preload("res://scripts/content_catalog.gd")
const DriveProfiles = preload("res://scripts/drive_profiles.gd")
const Drivers = preload("res://scripts/driver_catalog.gd")
const DriverProfiles = preload("res://scripts/driver_profiles.gd")
signal return_to_selection
var selected_driver_id: String = ""
var rival_driver_ids: Array[String] = []
var selected_vehicle_id: String = ""
var selected_world_id: String = ""
var experimental_handling: bool = false
var rival_vehicle_ids: Array[String] = []
# Direct neutral scene remains a driving-only regression fixture.
var ai_combat_enabled: bool = false
const N: int = 80
const RX: float = 35.0
const RZ: float = 23.0
const WIDTH: float = 9.0
const BARRIER_OFFSET: float = 6.0
const CAR_LAYER: int = 2
const WALL_LAYER: int = 1
var track: Array[Vector3] = []
var player: CharacterBody3D
var rivals: Array[CharacterBody3D] = []
var shutdown_markers: Array[MeshInstance3D] = []
const GRID_OFFSETS: Array[float] = [-4.0, -8.0, -12.0]
var rival_drives: Array[ArcadeDrive] = []
var rival_brains: Array[RivalBrain] = []
var camera: Camera3D
var hud: Label
var drive := ArcadeDrive.new()
var controls := RaceInput.new()
var director := RaceDirector.new()
var combat := ArcPulse.new()
var ledger := RaceLedger.new()
var career_progress: CareerProgress
var career_attempt_prefix: String = ""
var career_save_path: String = ""
var career_save_pending: bool = false
var career_save_error: Error = OK
var pickups := TrackPickups.new()
var pickup_rng := RandomNumberGenerator.new()
var pickup_markers: Array[Node3D] = []
var attempt_number: int = 0
var respawn_positions: Dictionary = {}
var hazards := WorldHazards.new()
var wind := WorldWind.new()
var gravity := WorldGravity.new()
var water := WorldWater.new()
var hover := HoverDrive.new()
var terrain := WorldTerrain.new()
var terrain_markers: Array[MeshInstance3D] = []
var water_markers: Array[MeshInstance3D] = []
var jump_markers: Array[MeshInstance3D] = []
var wind_markers: Array[MeshInstance3D] = []
var hazard_markers: Array[MeshInstance3D] = []
var reset_was_down: bool = false
var impact_count: int = 0

## Validate selection before scene creation; only explicitly supported pairs activate experimental handling.
func configure_selection(vehicle_id: String, world_id: String, driver_id: String = "") -> bool:
	if is_inside_tree() or Catalog.assess(vehicle_id, world_id).is_empty():
		return false
	if not driver_id.is_empty() and Drivers.driver(driver_id).is_empty():
		return false
	selected_driver_id = driver_id
	ai_combat_enabled = not driver_id.is_empty()
	selected_vehicle_id = vehicle_id
	selected_world_id = world_id
	return true

## Internal career entry point; no unrestricted career menu is exposed.
func configure_career(vehicle_id: String, world_id: String, driver_id: String, progress: CareerProgress, save_path: String = "") -> bool:
	if not CareerRules.can_start(progress, driver_id, vehicle_id, world_id) or (not save_path.is_empty() and not save_path.begins_with("user://")) or driver_id.is_empty() or not configure_selection(vehicle_id, world_id, driver_id):
		return false
	career_progress = progress
	career_save_path = save_path
	career_attempt_prefix = progress.allocate_session_id()
	return true

func settle_finished_race() -> bool:
	if director.phase != RaceDirector.Phase.PLAYER_FINISHED:
		return false
	var rank := director.finish_order.find(0) + 1
	if rank <= 0 or not ledger.finish(rank, true):
		return false
	if career_progress == null or not career_progress.post_result(ledger):
		return false
	if not career_save_path.is_empty():
		career_save_pending = true
		retry_career_save()
	return true

## Retry writes the same already-posted state, never the ledger again.
func retry_career_save() -> bool:
	if not career_save_pending:
		return true
	career_save_error = CareerSave.save_progress(career_progress, career_save_path)
	career_save_pending = career_save_error != OK
	return not career_save_pending

func _ready() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("263343")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d6e5ff")
	env.ambient_light_energy = 0.7
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.shadow_enabled = true
	box(self, Vector3(110, 0.4, 90), Vector3(0, -0.25, 0), Color("71513b"))
	for i in range(N):
		var a := TAU * float(i) / float(N)
		track.append(Vector3(RX * cos(a), 0, RZ * sin(a)))
	for i in range(N):
		var p := track[i]
		var q := track[(i + 1) % N]
		var d := q - p
		var tile := box(self, Vector3(WIDTH, 0.12, d.length() + 0.8), (p + q) * 0.5, Color("343a40"))
		tile.rotation.y = atan2(d.x, d.z)
		var normal := Vector3(d.z, 0, -d.x).normalized()
		for side in [-1, 1]:
			var curb := box(self, Vector3(0.35, 0.14, d.length() + 0.3), (p + q) * 0.5 + normal * (WIDTH * 0.5 * float(side)) + Vector3.UP * 0.04, Color("e3b44e") if i % 2 == 0 else Color("ddd8ce"))
			curb.rotation.y = tile.rotation.y
			barrier((p + q) * 0.5 + normal * BARRIER_OFFSET * float(side), tile.rotation.y, d.length() + 1.3)
	var gates: Array[Vector3] = []
	for i in range(0, N, 10):
		gates.append(track[i])
	director.configure(gates, WIDTH * 0.5, 3, 4)
	var start_line := box(self, Vector3(WIDTH, 0.025, 0.55), track[0] + Vector3.UP * 0.08, Color("f5e6bb"))
	var start_direction := track[1] - track[N - 1]
	start_line.rotation.y = atan2(start_direction.x, start_direction.z)
	player = car(Color("32bfff"))
	for color in [Color("d64b38"), Color("a9dc55"), Color("eb9c30")]:
		rivals.append(car(color))
		rival_drives.append(ArcadeDrive.new())
		rival_brains.append(RivalBrain.new())
	apply_handling_profiles()
	combat.rapid_opponent_respawn = not selected_world_id.is_empty()
	combat.limited_charges = not selected_world_id.is_empty()
	combat.vehicle_destroyed.connect(on_vehicle_destroyed)
	pickup_rng.randomize()
	configure_hazards()
	configure_wind()
	configure_gravity()
	configure_water()
	configure_hover()
	configure_terrain()
	reset_player()
	camera = Camera3D.new()
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 27.0
	camera.current = true
	camera.position = player.position + Vector3(17, 25, 17)
	camera.look_at(player.position)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	layer.add_child(hud)
	hud.position = Vector2(18, 14)
	hud.add_theme_font_size_override("font_size", 22)
	update_hud()

func box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material = material
	node.mesh = mesh
	parent.add_child(node)
	node.position = pos
	return node

func barrier(center: Vector3, yaw: float, length: float) -> void:
	var wall := StaticBody3D.new()
	wall.collision_layer = WALL_LAYER
	wall.collision_mask = 0
	add_child(wall)
	wall.position = center + Vector3.UP * 0.5
	wall.rotation.y = yaw
	var dimensions := Vector3(0.55, 1.0, length)
	var shape := BoxShape3D.new()
	shape.size = dimensions
	var collider := CollisionShape3D.new()
	collider.shape = shape
	wall.add_child(collider)
	box(wall, dimensions, Vector3.ZERO, Color("495663"))
	box(wall, Vector3(0.58, 0.12, length), Vector3.UP * 0.48, Color("e3b44e"))

func car(color: Color) -> CharacterBody3D:
	var root := CharacterBody3D.new()
	root.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	root.collision_layer = CAR_LAYER
	root.collision_mask = WALL_LAYER | CAR_LAYER
	add_child(root)
	# Rotation-invariant planar hull; avoids a rotating rectangular collider wedging in rails.
	var hull := CylinderShape3D.new()
	hull.radius = 1.35
	hull.height = 0.9
	var collider := CollisionShape3D.new()
	collider.shape = hull
	collider.position.y = 0.55
	root.add_child(collider)
	box(root, Vector3(1.7, 0.6, 2.8), Vector3(0, 0.45, 0), color)
	box(root, Vector3(1.2, 0.5, 1.1), Vector3(0, 0.95, -0.2), Color("263745"))
	box(root, Vector3(1.2, 0.18, 0.2), Vector3(0, 0.65, 1.37), Color("eff5d0"))
	for x in [-0.88, 0.88]:
		for z in [-0.88, 0.88]:
			box(root, Vector3(0.4, 0.58, 0.65), Vector3(x, 0.34, z), Color("15181c"))
	var marker := box(root, Vector3(1.0, 0.25, 1.0), Vector3(0, 1.45, 0), Color("ff5834"))
	marker.visible = false
	shutdown_markers.append(marker)
	return root

func apply_handling_profiles() -> void:
	var p := DriveProfiles.resolve(selected_vehicle_id, selected_world_id)
	experimental_handling = not p.is_empty()
	drive.configure(UpgradeProfiles.driving(DriverProfiles.driving(p, selected_driver_id), career_progress, selected_vehicle_id))
	rival_driver_ids = DriverProfiles.rival_ids(selected_driver_id, rival_drives.size())
	var combat_profiles: Array[Dictionary] = [UpgradeProfiles.combat(DriverProfiles.combat(selected_driver_id, selected_vehicle_id), career_progress, selected_vehicle_id)]
	rival_vehicle_ids.clear()
	if experimental_handling:
		rival_vehicle_ids.assign(DriveProfiles.rivals_for(selected_world_id))
	for i in range(rival_drives.size()):
		var rival_profile: Dictionary = DriveProfiles.resolve(rival_vehicle_ids[i], selected_world_id) if experimental_handling else {}
		rival_drives[i].configure(DriverProfiles.driving(rival_profile, rival_driver_ids[i]))
		var vehicle := rival_vehicle_ids[i] if experimental_handling else ""
		combat_profiles.append(DriverProfiles.combat(rival_driver_ids[i], vehicle))
	combat.configure_racers(combat_profiles)

func configure_hazards() -> void:
	var ids: Array[String] = [selected_vehicle_id]
	ids.append_array(rival_vehicle_ids)
	hazards.configure(selected_world_id, track, ids)
	for center in hazards.centers:
		var marker := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = WorldHazards.RADIUS
		mesh.bottom_radius = WorldHazards.RADIUS
		mesh.height = 0.035
		var material := StandardMaterial3D.new()
		material.albedo_color = hazards.tint()
		material.emission_enabled = true
		material.emission = hazards.tint()
		material.emission_energy_multiplier = 0.45
		mesh.material = material
		marker.mesh = mesh
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(marker)
		marker.position = center + Vector3.UP * 0.10
		hazard_markers.append(marker)

func configure_wind() -> void:
	wind.configure(selected_world_id, track)
	for center in wind.centers:
		# Three blue stripes with a wider positive-X tip, no collision body.
		for offset in [-2.0, 0.0, 2.0]:
			var stripe := box(self, Vector3(3.0, 0.035, 0.22), center + Vector3(0, 0.10, offset), Color("58bbdf"))
			wind_markers.append(stripe)
			var tip := box(self, Vector3(0.45, 0.04, 0.75), center + Vector3(1.5, 0.10, offset), Color("b4efff"))
			wind_markers.append(tip)

func apply_wind(motor: ArcadeDrive, position: Vector3, vehicle_id: String, delta: float, displacement: Vector2) -> Vector2:
	if not wind.active():
		return displacement
	motor.velocity = wind.adjust(motor.velocity, position, director.elapsed, vehicle_id, motor.forward(), delta, motor.road_speed)
	return motor.velocity * delta

func configure_gravity() -> void:
	var ids: Array[String] = [selected_vehicle_id]
	ids.append_array(rival_vehicle_ids)
	gravity.configure(selected_world_id, track, ids)
	for center in gravity.centers:
		var marker := box(self, Vector3(3.0, 0.035, 3.0), center + Vector3.UP * 0.10, Color("be9aff"))
		jump_markers.append(marker)

func apply_height(id: int, body: CharacterBody3D, motor: ArcadeDrive, delta: float) -> void:
	if hover.enabled_for(id):
		# Hover mode owns Y; do not stack the ramp impulse on top of it.
		# Sweep vertically and use the actual resulting body position next tick.
		var dy := hover.next_y(id, body.position.y, delta) - body.position.y
		if not is_zero_approx(dy):
			body.move_and_collide(Vector3(0, dy, 0))
		return
	if not gravity.active():
		return
	# Keep the horizontal collision sweep at the current height. Both hulls
	# and barriers still overlap across the entire bounded height range.
	var before_landing: int = gravity.landings[id]
	var height := gravity.step(id, body.position, motor.velocity.length(), delta)
	body.position.y = WorldGravity.GROUND_Y + height
	if gravity.landings[id] > before_landing:
		motor.velocity *= gravity.landing_retention(gravity.vehicle_ids[id])

func configure_water() -> void:
	var ids: Array[String] = [selected_vehicle_id]
	ids.append_array(rival_vehicle_ids)
	water.configure(selected_world_id, track, ids)
	for center in water.centers:
		var marker := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = WorldWater.RADIUS
		mesh.bottom_radius = WorldWater.RADIUS
		mesh.height = 0.035
		var material := StandardMaterial3D.new()
		material.albedo_color = Color("267da2")
		material.roughness = 0.2
		mesh.material = material
		marker.mesh = mesh
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(marker)
		marker.position = center + Vector3.UP * 0.10
		water_markers.append(marker)

func configure_hover() -> void:
	var ids: Array[String] = [selected_vehicle_id]
	ids.append_array(rival_vehicle_ids)
	hover.configure(selected_world_id, ids)

func configure_terrain() -> void:
	var ids: Array[String] = [selected_vehicle_id]
	ids.append_array(rival_vehicle_ids)
	terrain.configure(selected_world_id, track, ids)
	for center in terrain.centers:
		var marker := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = WorldTerrain.RADIUS
		mesh.bottom_radius = WorldTerrain.RADIUS
		mesh.height = 0.035
		var material := StandardMaterial3D.new()
		material.albedo_color = terrain.tint()
		material.roughness = 0.20 if selected_world_id in ["P02", "P12"] else 0.95
		mesh.material = material
		marker.mesh = mesh
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(marker)
		marker.position = center + Vector3.UP * 0.10
		terrain_markers.append(marker)

func update_terrain_markers() -> void:
	if selected_world_id != "P09":
		return
	for i in range(terrain_markers.size()):
		terrain_markers[i].visible = terrain.blocked(i)

func step_motor(id: int, motor: ArcadeDrive, position: Vector3, delta: float, command: RaceInput.Command, on_road: bool) -> Vector2:
	# World-local surface effects are exclusive; water retains its proven path.
	if terrain.active():
		return terrain.step(id, motor, position, delta, command.throttle, command.brake, command.steer, command.handbrake, on_road)
	return water.step(id, motor, position, delta, command.throttle, command.brake, command.steer, command.handbrake, on_road)

func reset_player() -> void:
	if career_save_pending and not retry_career_save():
		return
	player.position = track[0] + Vector3.UP * 0.12
	var tangent := track[1] - track[0]
	drive.reset(atan2(tangent.x, tangent.z))
	player.rotation.y = drive.heading
	director.reset()
	impact_count = 0
	for i in range(rivals.size()):
		place_rival_on_grid(i)
	combat.reset(1 + rivals.size())
	respawn_positions.clear()
	ledger.abandon()
	ledger = RaceLedger.new()
	attempt_number += 1
	if not selected_world_id.is_empty():
		var attempt_id := "%d:%d" % [get_instance_id(), attempt_number]
		var mode := RaceLedger.Mode.DEVELOPMENT
		if career_progress != null:
			attempt_id = "%s:%d" % [career_attempt_prefix, attempt_number]
			mode = RaceLedger.Mode.CAREER
		ledger.begin(attempt_id, selected_world_id, mode, 1 + rivals.size())
	reset_pickups(pickup_rng.randi())
	hazards.reset()
	gravity.reset()
	water.reset()
	terrain.reset()
	update_terrain_markers()
	sync_combat_status()

func reset_pickups(seed_value: int) -> void:
	for marker in pickup_markers:
		remove_child(marker)
		marker.queue_free()
	pickup_markers.clear()
	pickups.configure(track, seed_value, 1 + rivals.size(), not selected_world_id.is_empty())
	for item in pickups.items:
		var marker := Node3D.new()
		add_child(marker)
		marker.position = item.position + Vector3.UP * 0.65
		if item.kind == TrackPickups.Kind.VALUE:
			var diamond := box(marker, Vector3(0.65, 0.65, 0.65), Vector3.ZERO, Color("f5c34b"))
			diamond.rotation_degrees = Vector3(35, 45, 0)
		elif item.kind == TrackPickups.Kind.REPAIR:
			box(marker, Vector3(0.9, 0.55, 0.9), Vector3.ZERO, Color("259c65"))
			box(marker, Vector3(0.7, 0.055, 0.20), Vector3.UP * 0.3, Color.WHITE)
			box(marker, Vector3(0.20, 0.055, 0.7), Vector3.UP * 0.3, Color.WHITE)
		else:
			box(marker, Vector3(0.55, 0.85, 0.55), Vector3.ZERO, Color("316ed0"))
			box(marker, Vector3(0.30, 0.16, 0.30), Vector3.UP * 0.5, Color("a6e7ff"))
			box(marker, Vector3(0.12, 0.48, 0.58), Vector3.ZERO, Color("a6e7ff"))
		pickup_markers.append(marker)

func collect_pickups(id: int, previous: Vector3, current: Vector3) -> void:
	if director.phase != RaceDirector.Phase.RUNNING or director.entries[id].finished:
		return
	pickups.collect(id, previous, current, combat, ledger)
	for i in range(pickup_markers.size()):
		pickup_markers[i].visible = not pickups.items[i].consumed

func place_rival_on_grid(i: int) -> void:
	var t := fposmod(GRID_OFFSETS[i], float(N))
	var idx := int(t)
	var p := track[idx]
	var q := track[(idx + 1) % N]
	var d := (q - p).normalized()
	var lane := Vector3(d.z, 0, -d.x) * (float(i) - 1.0) * 2.0
	var target := p.lerp(q, t - float(idx)) + lane + Vector3.UP * 0.12
	var rival := rivals[i]
	rival.position = target
	rival_drives[i].reset(atan2(d.x, d.z))
	rival.rotation.y = rival_drives[i].heading
	rival_brains[i].reset(i, target)

## All voluntary race exits share the same pending-save guard.
func can_leave_race() -> bool:
	if not career_save_pending:
		return true
	var saved := retry_career_save()
	if is_instance_valid(hud):
		update_hud()
	return saved

func request_return_to_selection() -> void:
	if can_leave_race():
		return_to_selection.emit()

func _input(event: InputEvent) -> void:
	controls.note_event(event)
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F2:
			controls.show_details = not controls.show_details
		elif event.keycode == KEY_ESCAPE and not selected_vehicle_id.is_empty():
			request_return_to_selection()
	elif event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_BACK and not selected_vehicle_id.is_empty():
		request_return_to_selection()

func _physics_process(delta: float) -> void:
	var command := controls.sample()
	var reset_down := command.reset
	if reset_down and not reset_was_down:
		reset_player()
	reset_was_down = reset_down
	step_race(delta, command)

func step_race(delta: float, command: RaceInput.Command) -> void:
	var racing_delta := director.tick(delta)
	if racing_delta <= 0.0:
		update_camera(delta)
		update_hud()
		return
	delta = racing_delta
	terrain.advance(delta)
	if combat.is_disabled(0):
		drive.velocity = Vector2.ZERO
	else:
		var previous := player.position
		var nearest: float = INF
		for p in track:
			nearest = minf(nearest, Vector2(p.x - player.position.x, p.z - player.position.z).length())
		var displacement := step_motor(0, drive, previous, delta, command, nearest < WIDTH * 0.5)
		displacement = apply_wind(drive, previous, selected_vehicle_id, delta, displacement)
		player.rotation.y = drive.heading
		var hit := player.move_and_collide(Vector3(displacement.x, 0, displacement.y))
		if hit != null:
			resolve_contact(player, drive, hit)
		apply_height(0, player, drive, delta)
		if player.position.length() > 70.0:
			reset_player()
			update_hud()
			return
		collect_pickups(0, previous, player.position)
		director.record_motion(0, previous, player.position)
	for i in range(rivals.size()):
		step_rival(i, delta)
	update_terrain_markers()
	director.end_tick()
	if director.phase == RaceDirector.Phase.RUNNING:
		step_combat(delta, command.fire)
	else:
		combat.clear_shots()
		settle_finished_race()
	update_camera(delta)
	update_hud()

func step_combat(delta: float, fire: bool) -> void:
	if director.phase != RaceDirector.Phase.RUNNING or delta <= 0.0:
		return
	var bodies: Array[CharacterBody3D] = [player]
	bodies.append_array(rivals)
	var space := get_world_3d().direct_space_state
	combat.advance(delta, space, bodies)
	if hazards.active():
		var positions: Array[Vector3] = []
		for body in bodies:
			positions.append(body.position)
		hazards.step(delta, positions, combat)
	sync_combat_status()
	if fire and not combat.is_disabled(0):
		var forward := drive.forward()
		combat.try_fire(self, player, Vector3(forward.x, 0, forward.y))
	if ai_combat_enabled:
		for i in range(rivals.size()):
			if director.entries[i + 1].finished:
				continue
			var heading := rival_drives[i].forward()
			var aim := Vector3(heading.x, 0, heading.y)
			var recovering := rival_brains[i].reverse_remaining > 0.0 or rival_drives[i].velocity.dot(heading) < -0.1
			var target := RivalCombat.target_for(space, bodies, combat, i + 1, aim, recovering)
			if target >= 0 and not director.entries[target].finished:
				combat.try_fire(self, rivals[i], aim, i + 1)

func on_vehicle_destroyed(attacker: int, target: int, life_id: int, cause: String) -> void:
	if target > 0 and combat.rapid_opponent_respawn:
		respawn_positions[target] = rivals[target - 1].position
	if director.phase != RaceDirector.Phase.RUNNING or director.entries[target].finished:
		return
	ledger.record_destruction("kill:%d:%d" % [target, life_id], attacker, target, life_id, DESTRUCTION_CREDITS, true, cause)

func sync_combat_status() -> void:
	for id in range(shutdown_markers.size()):
		var disabled := combat.is_disabled(id)
		shutdown_markers[id].visible = disabled
		if id > 0 and combat.rapid_opponent_respawn:
			var body := rivals[id - 1]
			if not disabled and respawn_positions.has(id):
				body.position = respawn_positions[id]
				respawn_positions.erase(id)
			# Keep the collision hull as an occupied wreck/respawn reservation.
			# The orange marker is the placeholder wreck, not an explosion model.
			for child in body.get_children():
				if child is MeshInstance3D and child != shutdown_markers[id]:
					child.visible = not disabled
		if disabled:
			var motor: ArcadeDrive = drive if id == 0 else rival_drives[id - 1]
			motor.velocity = Vector2.ZERO
			if id > 0:
				rival_brains[id - 1].stuck_time = 0.0
				rival_brains[id - 1].reverse_remaining = 0.0
			rival_brains[id - 1].pickup_target = ""

func step_rival(i: int, delta: float) -> void:
	var rival := rivals[i]
	var motor := rival_drives[i]
	if combat.is_disabled(i + 1):
		motor.velocity = Vector2.ZERO
		return
	var brain := rival_brains[i]
	var obstacles: Array[Vector3] = [player.position]
	for other in rivals:
		if other != rival:
			obstacles.append(other.position)
	var previous := rival.position
	var preference: Dictionary = {}
	if director.phase == RaceDirector.Phase.RUNNING and not director.entries[i + 1].finished:
		preference = PickupStrategy.choose(track, previous, motor.forward(), brain, pickups, combat, i + 1)
	var command := brain.decide(track, previous, motor, obstacles, delta, preference)
	var displacement := step_motor(i + 1, motor, previous, delta, command, brain.on_road)
	if wind.active():
		displacement = apply_wind(motor, previous, rival_vehicle_ids[i], delta, displacement)
	rival.rotation.y = motor.heading
	var hit := rival.move_and_collide(Vector3(displacement.x, 0, displacement.y))
	if hit != null:
		resolve_contact(rival, motor, hit)
	apply_height(i + 1, rival, motor, delta)
	# Recovery speed remains planar: vertical motion must not mask a blocked racer.
	var planar_previous := Vector3(previous.x, 0.0, previous.z)
	var planar_current := Vector3(rival.position.x, 0.0, rival.position.z)
	brain.observe_motion(planar_previous, planar_current, delta)
	collect_pickups(i + 1, previous, rival.position)
	director.record_motion(i + 1, previous, rival.position)

## Godot supplies the normal pointing out of the contacted body.
## Mass-weighted arcade contacts use relative velocity; walls keep the existing response.
func motor_for(body: Object) -> ArcadeDrive:
	if body == player:
		return drive
	for i in range(rivals.size()):
		if body == rivals[i]:
			return rival_drives[i]
	return null

func racer_id(body: Object) -> int:
	if body == player:
		return 0
	for i in range(rivals.size()):
		if body == rivals[i]:
			return i + 1
	return -1

func resolve_contact(body: CharacterBody3D, motor: ArcadeDrive, hit: KinematicCollision3D) -> void:
	var normal := hit.get_normal()
	var planar_normal := Vector2(normal.x, normal.z)
	var other_body := hit.get_collider()
	var other_motor := motor_for(other_body)
	if other_motor == null or combat.is_disabled(racer_id(other_body)):
		if motor.resolve_impact(planar_normal) and body == player:
			impact_count += 1
		return
	if other_motor == motor:
		return
	var response := ArcadeDrive.vehicle_contact(motor.velocity, other_motor.velocity, planar_normal, 0.18, motor.mass, other_motor.mass)
	motor.velocity = response.first
	other_motor.velocity = response.second
	if response.closing_speed > 0.5 and (body == player or other_body == player):
		impact_count += 1

func update_camera(delta: float) -> void:
	camera.position = camera.position.lerp(player.position + Vector3(17, 25, 17), 1.0 - exp(-5.0 * delta))
	camera.look_at(camera.position - Vector3(17, 25, 17))

func update_hud() -> void:
	var positions: Array[Vector3] = [player.position]
	for rival in rivals:
		positions.append(rival.position)
	var progress := director.entries[0]
	var rank := director.rank_for(0, positions)
	hud.text = "RAGING RACER | Greybox 0.0.60\nPosition: %d/4 | Laps: %d/3 | Speed: %d km/h\nTime: %.1f s | Impacts: %d\nWASD / arrows | Space: drift | R: reset\nPad: LS/D-pad steer | RT/LT | A: drift | Start: reset | RB/LB: alternate gas/brake\nF2: controller details | F / X: fire" % [rank, progress.laps, roundi(drive.velocity.length() * 3.6), director.elapsed, impact_count]
	hud.text += "\nShield: %d | %s: %s | Hits: %d" % [combat.shields[0], combat.weapon_name(0), "EMPTY" if not combat.has_charge(0) else ("READY" if combat.cooldown <= 0.0 else "%.1fs" % combat.cooldown), combat.hits]
	if not selected_world_id.is_empty():
		var credit_label := "Race credits" if career_progress != null else "Race credits (test)"
		hud.text += "\n%s: %d | Rivals: %d / %d / %d" % [credit_label, ledger.credits_for(0), ledger.credits_for(1), ledger.credits_for(2), ledger.credits_for(3)]
	if combat.limited_charges:
		hud.text += "\nWeapon charges: %d/%d | Recharged: %d" % [combat.charges[0], combat.charge_cap(0), pickups.recharged[0]]
	if not pickups.items.is_empty():
		hud.text += "\nPickups: %d left | Collected: %d | Shield repaired: %d" % [pickups.remaining_count(), pickups.collected[0], pickups.repaired[0]]
	if not pickups.items.is_empty():
		hud.text += "\nAI pickups: %d / %d / %d" % [pickups.collected[1], pickups.collected[2], pickups.collected[3]]
	if ai_combat_enabled:
		hud.text += "\nShots: you %d | rivals %d / %d / %d" % [combat.fired_by[0], combat.fired_by[1], combat.fired_by[2], combat.fired_by[3]]
	if terrain.active():
		var f := terrain.factors(selected_vehicle_id, drive.velocity.length())
		var state := "EXPOSED" if terrain.inside[0] else "CLEAR"
		if selected_world_id == "P09":
			var zone := terrain.zone_for(player.position)
			if zone >= 0 and not terrain.blocked(zone):
				state = "CLEARED PATH"
				f = [1.0, 1.0, 1.0, 1.0, 1.0]
		hud.text += "\n%s: %s | Grip: %.0f%% | Brake: %.0f%% | Entries: %d" % [terrain.label(), state, float(f[3]) * 100.0, float(f[2]) * 100.0, terrain.entries[0]]
		if selected_world_id == "P09":
			hud.text += "\nVine cuts: %d | Cleared patches: %d/%d" % [terrain.cuts[0], terrain.cleared_count(), terrain.centers.size()]
	if hover.enabled_for(0):
		hud.text += "\nANTIGRAV | Height: %.2fm / %.2fm" % [maxf(0.0, player.position.y - HoverDrive.GROUND_Y), hover.target_height(0)]
	if water.active():
		hud.text += "\nPelagia: %s | Water entries: %d | Wet speed factor: %.0f%%" % [water.mode(0), water.entries[0], water.factors(selected_vehicle_id)[0] * 100.0]
	if gravity.active():
		hud.text += "\nGravity: %.1fg | Height: %.2fm | Jumps: %d / Landings: %d" % [gravity.factor(), gravity.heights[0], gravity.jumps[0], gravity.landings[0]]
	if wind.active():
		var exposure := wind.exposure(player.position)
		hud.text += "\nWIND +X: %s | Gust: %.1f | Response: %.0f%%" % ["EXPOSED" if exposure > 0.0 else "CLEAR", wind.gust_strength(director.elapsed) * exposure, wind.susceptibility(selected_vehicle_id) * 100.0]
	if hazards.active():
		hud.text += "\n%s zones: %s | Environment damage: %d | Rate: %.1f/s" % [hazards.label(), "EXPOSED" if hazards.inside[0] else "CLEAR", hazards.damage_taken[0], hazards.rate_for(selected_vehicle_id)]
	hud.text += "\nRival shields: %d / %d / %d" % [combat.shields[1], combat.shields[2], combat.shields[3]]
	if combat.is_disabled(0):
		hud.text += "\nSYSTEM OFFLINE — restart in %.1fs" % combat.disabled_time[0]
	elif combat.is_protected(0):
		hud.text += "\nRestart protection: %.1fs" % combat.protection_time[0]
	hud.text += "\nShutdowns: %d / %d / %d / %d" % [combat.shutdowns[0], combat.shutdowns[1], combat.shutdowns[2], combat.shutdowns[3]]
	if not selected_driver_id.is_empty():
		hud.text += "\nDriver: %s (bonuses active)" % Drivers.driver(selected_driver_id)["name"]
		hud.text += "\nAI drivers: %s / %s / %s" % [Drivers.driver(rival_driver_ids[0])["name"], Drivers.driver(rival_driver_ids[1])["name"], Drivers.driver(rival_driver_ids[2])["name"]]
		hud.text += "\nShield cap: %d | Shot damage: %d | Interval: %.3fs" % [combat.shield_cap(0), combat.shot_damage(0), combat.fire_interval(0)]
	if not selected_vehicle_id.is_empty():
		hud.text += "\nSelection: %s / %s (%s) | Esc / View: menu" % [Catalog.vehicle(selected_vehicle_id)["name"], Catalog.world(selected_world_id)["name"], DriveProfiles.mode_label(selected_vehicle_id, selected_world_id)]
		if experimental_handling:
			hud.text += "\nAI chassis: %s / %s / %s" % [Catalog.vehicle(rival_vehicle_ids[0])["name"], Catalog.vehicle(rival_vehicle_ids[1])["name"], Catalog.vehicle(rival_vehicle_ids[2])["name"]]
			hud.text += "\nAI weapons: %s / %s / %s" % [combat.weapon_name(1), combat.weapon_name(2), combat.weapon_name(3)]
		if experimental_handling or not selected_driver_id.is_empty():
			hud.text += "\nPrototype mass: %.0f kg | Speed cap: %.1f km/h" % [drive.mass, drive.road_speed * 3.6]
	hud.text += "\n" + controls.diagnostic
	if director.phase == RaceDirector.Phase.COUNTDOWN:
		hud.text += "\nSTART IN %d" % ceili(director.remaining)
	elif director.phase == RaceDirector.Phase.PLAYER_FINISHED:
		hud.text += "\nFINISH — Position %d/4 — R / Start to race again" % rank
		if not selected_world_id.is_empty():
			if career_progress != null:
				hud.text += "\nCareer: %d points earned | World total: %d | Wallet: %d" % [CareerPoints.for_rank(rank), career_progress.points_for(selected_world_id), career_progress.total_credits()]
				if career_save_pending:
					hud.text += "\nSAVE FAILED (%d) - R / Start to retry" % career_save_error
				elif not career_save_path.is_empty():
					hud.text += "\nCareer saved"
			else:
				hud.text += "\nCareer points preview: %d (development only)" % CareerPoints.for_rank(rank)
	elif director.elapsed < 1.0:
		hud.text += "\nGO!"
