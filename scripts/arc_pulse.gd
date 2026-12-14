extends RefCounted
## Fictional energy-packet mechanic for the arcade game; no real-world weapon model.
const SPEED: float = 36.0
const RANGE: float = 26.0
const COOLDOWN: float = 0.6
const MAX_SHIELD: int = 100
const DAMAGE: int = 18
const HIT_MASK: int = 3
var shields: Array[int] = []
var cooldown: float = 0.0
var hits: int = 0
var fired: int = 0

class Shot:
	var position: Vector3
	var direction: Vector3
	var owner: RID
	var remaining: float = RANGE
	var visual: MeshInstance3D

var shots: Array[Shot] = []

func reset(count: int) -> void:
	clear_shots()
	shields.clear()
	for i in range(count):
		shields.append(MAX_SHIELD)
	cooldown = 0.0
	hits = 0
	fired = 0

func clear_shots() -> void:
	for shot in shots:
		remove_visual(shot)
	shots.clear()

func remove_visual(shot: Shot) -> void:
	if is_instance_valid(shot.visual):
		# Detach immediately so reset cannot leave visible or counted orphan nodes.
		var parent := shot.visual.get_parent()
		if parent != null:
			parent.remove_child(shot.visual)
		shot.visual.queue_free()

func apply_hit(index: int) -> void:
	if index < 0 or index >= shields.size():
		return
	shields[index] = maxi(0, shields[index] - DAMAGE)
	hits += 1

func try_fire(parent: Node3D, source: CharacterBody3D, forward: Vector3) -> bool:
	if cooldown > 0.0 or not is_instance_valid(source):
		return false
	var flat := Vector3(forward.x, 0.0, forward.z)
	if flat.length_squared() < 0.000001:
		return false
	var shot := Shot.new()
	shot.position = source.global_position + Vector3.UP * 0.55
	shot.direction = flat.normalized()
	shot.owner = source.get_rid()
	var visual := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radius = 0.22
	shape.height = 0.44
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("55f8ff")
	material.emission_enabled = true
	material.emission = Color("55f8ff")
	material.emission_energy_multiplier = 2.0
	shape.material = material
	visual.mesh = shape
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(visual)
	visual.global_position = shot.position
	shot.visual = visual
	shots.append(shot)
	cooldown = COOLDOWN
	fired += 1
	return true

func advance(delta: float, space: PhysicsDirectSpaceState3D, bodies: Array[CharacterBody3D]) -> void:
	if delta <= 0.0:
		return
	cooldown = maxf(0.0, cooldown - delta)
	for i in range(shots.size() - 1, -1, -1):
		var shot := shots[i]
		var distance := minf(shot.remaining, SPEED * delta)
		var endpoint := shot.position + shot.direction * distance
		var query := PhysicsRayQueryParameters3D.create(shot.position, endpoint, HIT_MASK)
		var excluded: Array[RID] = [shot.owner]
		query.exclude = excluded
		query.hit_from_inside = true
		var contact: Dictionary = space.intersect_ray(query)
		if not contact.is_empty():
			var collider: Object = contact.get("collider")
			for id in range(bodies.size()):
				if bodies[id] == collider and bodies[id].get_rid() != shot.owner:
					apply_hit(id)
					break
			remove_visual(shot)
			shots.remove_at(i)
			continue
		shot.remaining -= distance
		if shot.remaining <= 0.00001:
			remove_visual(shot)
			shots.remove_at(i)
		else:
			shot.position = endpoint
			shot.visual.global_position = endpoint
