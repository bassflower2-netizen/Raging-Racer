extends Node3D
## Original greybox prototype; no original game assets or code.
const RaceProgress = preload("res://scripts/race_progress.gd")
const N: int = 80
const RX: float = 35.0
const RZ: float = 23.0
const WIDTH: float = 9.0
var track: Array[Vector3] = []
var player: Node3D
var rivals: Array[Node3D] = []
var rival_distance: Array[float] = [3.0, 6.0, 9.0]
var camera: Camera3D
var hud: Label
var speed: float = 0.0
var heading: float = 0.0
var race := RaceProgress.new()
var elapsed: float = 0.0
var reset_was_down: bool = false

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
	var gates: Array[Vector3] = []
	for i in range(0, N, 10):
		gates.append(track[i])
	race.configure(gates, WIDTH * 0.5, 3)
	player = car(Color("32bfff"))
	for color in [Color("d64b38"), Color("a9dc55"), Color("eb9c30")]:
		rivals.append(car(color))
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

func car(color: Color) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	box(root, Vector3(1.7, 0.6, 2.8), Vector3(0, 0.45, 0), color)
	box(root, Vector3(1.2, 0.5, 1.1), Vector3(0, 0.95, -0.2), Color("263745"))
	box(root, Vector3(1.2, 0.18, 0.2), Vector3(0, 0.65, 1.37), Color("eff5d0"))
	for x in [-0.88, 0.88]:
		for z in [-0.88, 0.88]:
			box(root, Vector3(0.4, 0.58, 0.65), Vector3(x, 0.34, z), Color("15181c"))
	return root

func reset_player() -> void:
	player.position = track[0] + Vector3.UP * 0.12
	var tangent := track[1] - track[0]
	heading = atan2(tangent.x, tangent.z)
	player.rotation.y = heading
	speed = 0.0
	race.reset()
	elapsed = 0.0
	rival_distance = [3.0, 6.0, 9.0]

func pressed(key: Key) -> bool:
	return Input.is_physical_key_pressed(key)

func _physics_process(delta: float) -> void:
	var reset_down := pressed(KEY_R)
	if reset_down and not reset_was_down:
		reset_player()
	reset_was_down = reset_down
	if race.finished:
		return
	elapsed += delta
	var previous := player.position
	var throttle := pressed(KEY_W) or pressed(KEY_UP)
	var brake := pressed(KEY_S) or pressed(KEY_DOWN)
	var steer := float(pressed(KEY_D) or pressed(KEY_RIGHT)) - float(pressed(KEY_A) or pressed(KEY_LEFT))
	var nearest: float = INF
	for p in track:
		nearest = minf(nearest, Vector2(p.x - player.position.x, p.z - player.position.z).length())
	var max_speed: float = 22.0 if nearest < WIDTH * 0.5 else 8.0
	var target: float = 0.0
	if throttle:
		target = max_speed
	elif brake:
		target = -6.0
	speed = move_toward(speed, target, (18.0 if throttle or brake else 9.0) * delta)
	heading -= steer * 2.1 * clampf(absf(speed) / 5.0, 0, 1) * (1.0 if speed >= 0 else -1.0) * delta
	player.rotation.y = heading
	player.position += Vector3(sin(heading), 0, cos(heading)) * speed * delta
	if player.position.length() > 70.0:
		reset_player()
	else:
		race.advance(previous, player.position)
	for i in range(rivals.size()):
		rival_distance[i] += (4.4 + float(i) * 0.35) * delta
		var t := fposmod(rival_distance[i], float(N))
		var idx := int(t)
		var p := track[idx]
		var q := track[(idx + 1) % N]
		var d := (q - p).normalized()
		var lane := Vector3(d.z, 0, -d.x) * (float(i) - 1.0) * 2.0
		rivals[i].position = p.lerp(q, t - float(idx)) + lane + Vector3.UP * 0.12
		rivals[i].rotation.y = atan2(d.x, d.z)
	camera.position = camera.position.lerp(player.position + Vector3(17, 25, 17), 1.0 - exp(-5.0 * delta))
	camera.look_at(camera.position - Vector3(17, 25, 17))
	update_hud()

func update_hud() -> void:
	hud.text = "RAGING RACER | Greybox 0.0.2\nSpeed: %d km/h | Laps: %d/3 | Time: %.1f s\nWASD / arrows: drive | R: reset" % [roundi(absf(speed) * 3.6), race.laps, elapsed]
	if race.finished:
		hud.text += "\nFINISH — Press R to race again"
