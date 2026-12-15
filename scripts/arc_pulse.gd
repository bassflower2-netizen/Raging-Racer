extends RefCounted
## Fictional energy-packet mechanic for the arcade game; no real-world weapon model.
const SPEED: float = 36.0
const RANGE: float = 26.0
const COOLDOWN: float = 0.6
const MAX_SHIELD: int = 100
const DAMAGE: int = 18
const DISABLE_SECONDS: float = 2.5
const OPPONENT_RESPAWN_SECONDS: float = 1.0
# Legacy neutral fixtures retain their original timing; selected races opt in.
var rapid_opponent_respawn: bool = false
var limited_charges: bool = false
const DEFAULT_CHARGE_CAP: int = 12
var charges: Array[int] = []
signal vehicle_destroyed(attacker: int, target: int, life_id: int, cause: String)
const PROTECTION_SECONDS: float = 1.0
const HIT_MASK: int = 3
var shields: Array[int] = []
var disabled_time: Array[float] = []
var protection_time: Array[float] = []
var shutdowns: Array[int] = []
var tuning: Array[Dictionary] = []
var cooldowns: Array[float] = []
var cooldown: float:
	get:
		return cooldown_for(0)
var hits: int = 0
var fired: int = 0
var fired_by: Array[int] = []

class Shot:
	var position: Vector3
	var direction: Vector3
	var owner: RID
	var attacker: int = -1
	var damage: int = DAMAGE
	var remaining: float = RANGE
	var speed: float = SPEED
	var visual: MeshInstance3D

var shots: Array[Shot] = []

## Configure before reset; reset/recovery read the same immutable per-racer values.
func configure_racers(profiles: Array[Dictionary]) -> void:
	tuning.clear()
	for p in profiles:
		tuning.append(p.duplicate(true))

func parameters(index: int) -> Dictionary:
	if index >= 0 and index < tuning.size():
		return tuning[index].duplicate(true)
	return {}

func shield_cap(index: int) -> int:
	return int(parameters(index).get("shield", MAX_SHIELD))

func fire_interval(index: int) -> float:
	return float(parameters(index).get("cooldown", COOLDOWN))

func shot_damage(index: int) -> int:
	return int(parameters(index).get("damage", DAMAGE))

func weapon_name(index: int) -> String:
	return String(parameters(index).get("weapon_name", "Arc Pulse (placeholder)"))

func shot_speed(index: int) -> float:
	return float(parameters(index).get("speed", SPEED))

func shot_range(index: int) -> float:
	return float(parameters(index).get("range", RANGE))

func charge_cap(index: int) -> int:
	if not limited_charges:
		return -1
	return maxi(1, int(parameters(index).get("charge_cap", DEFAULT_CHARGE_CAP)))

func has_charge(index: int) -> bool:
	return index >= 0 and index < charges.size() and (not limited_charges or charges[index] > 0)

func recharge(index: int) -> int:
	if not limited_charges or index < 0 or index >= charges.size() or is_disabled(index):
		return 0
	var cap := charge_cap(index)
	var restored := mini(ceili(float(cap) * 0.5), maxi(0, cap - charges[index]))
	charges[index] += restored
	return restored

func cooldown_for(index: int) -> float:
	if index < 0 or index >= cooldowns.size():
		return 0.0
	return cooldowns[index]

func reset(count: int) -> void:
	clear_shots()
	shields.clear()
	disabled_time.clear()
	protection_time.clear()
	shutdowns.clear()
	cooldowns.clear()
	fired_by.clear()
	charges.clear()
	for i in range(count):
		charges.append(charge_cap(i))
		fired_by.append(0)
		shields.append(shield_cap(i))
		cooldowns.append(0.0)
		disabled_time.append(0.0)
		protection_time.append(0.0)
		shutdowns.append(0)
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

func is_disabled(index: int) -> bool:
	return index >= 0 and index < disabled_time.size() and disabled_time[index] > 0.0

func is_protected(index: int) -> bool:
	return index >= 0 and index < protection_time.size() and protection_time[index] > 0.0

func apply_hit(index: int, damage: int = DAMAGE, attacker: int = -1) -> void:
	if apply_damage(index, damage, attacker, "weapon") > 0:
		hits += 1

func repair(index: int, amount: int) -> int:
	if index < 0 or index >= shields.size() or amount <= 0 or is_disabled(index):
		return 0
	var restored := mini(amount, maxi(0, shield_cap(index) - shields[index]))
	shields[index] += restored
	return restored

func apply_environment_damage(index: int, damage: int) -> int:
	# Environmental damage is not a weapon hit.
	return apply_damage(index, damage)

func apply_damage(index: int, damage: int, attacker: int = -1, cause: String = "environment") -> int:
	if index < 0 or index >= shields.size() or damage <= 0 or is_disabled(index) or is_protected(index):
		return 0
	var previous := shields[index]
	shields[index] = maxi(0, previous - damage)
	if shields[index] == 0:
		disabled_time[index] = OPPONENT_RESPAWN_SECONDS if rapid_opponent_respawn and index > 0 else DISABLE_SECONDS
		shutdowns[index] += 1
		vehicle_destroyed.emit(attacker, index, shutdowns[index], cause)
	return previous - shields[index]

## Advance race-time only. Excess time beyond restart consumes protection.
## Vehicles stay in their last physical position; no checkpoint is granted.
func advance_recovery(delta: float) -> void:
	if delta <= 0.0:
		return
	for i in range(shields.size()):
		var remaining := delta
		if is_disabled(i):
			var used := minf(remaining, disabled_time[i])
			disabled_time[i] = maxf(0.0, disabled_time[i] - used)
			remaining -= used
			if disabled_time[i] <= 0.00000001:
				disabled_time[i] = 0.0
				shields[i] = shield_cap(i)
				protection_time[i] = PROTECTION_SECONDS
		protection_time[i] = maxf(0.0, protection_time[i] - remaining)

static func shot_origin(source: CharacterBody3D) -> Vector3:
	return source.global_position + Vector3.UP * 0.55

static func trace(space: PhysicsDirectSpaceState3D, origin: Vector3, endpoint: Vector3, owner: RID) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(origin, endpoint, HIT_MASK)
	var excluded: Array[RID] = [owner]
	query.exclude = excluded
	query.hit_from_inside = true
	return space.intersect_ray(query)

func try_fire(parent: Node3D, source: CharacterBody3D, forward: Vector3, racer_index: int = 0) -> bool:
	if racer_index < 0 or racer_index >= shields.size() or not has_charge(racer_index) or cooldown_for(racer_index) > 0.0 or is_disabled(racer_index) or not is_instance_valid(source):
		return false
	var flat := Vector3(forward.x, 0.0, forward.z)
	if flat.length_squared() < 0.000001:
		return false
	var shot := Shot.new()
	shot.position = shot_origin(source)
	shot.direction = flat.normalized()
	shot.owner = source.get_rid()
	shot.attacker = racer_index
	shot.damage = shot_damage(racer_index)
	shot.speed = shot_speed(racer_index)
	shot.remaining = shot_range(racer_index)
	var p := parameters(racer_index)
	var visual := MeshInstance3D.new()
	var shape: PrimitiveMesh
	var length := float(p.get("bolt_length", 0.0))
	if length > 0.0:
		var bolt := BoxMesh.new()
		bolt.size = Vector3(0.13, 0.13, length)
		shape = bolt
	else:
		var sphere := SphereMesh.new()
		var radius := float(p.get("orb_radius", 0.22))
		sphere.radius = radius
		sphere.height = radius * 2.0
		shape = sphere
	var material := StandardMaterial3D.new()
	var tint := Color(String(p.get("color", "55f8ff")))
	material.albedo_color = tint
	material.emission_enabled = true
	material.emission = tint
	material.emission_energy_multiplier = 2.0
	shape.material = material
	visual.mesh = shape
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(visual)
	visual.global_position = shot.position
	if length > 0.0:
		visual.look_at(shot.position + shot.direction, Vector3.UP)
	shot.visual = visual
	shots.append(shot)
	if limited_charges:
		charges[racer_index] -= 1
	cooldowns[racer_index] = fire_interval(racer_index)
	fired += 1
	fired_by[racer_index] += 1
	return true

func advance(delta: float, space: PhysicsDirectSpaceState3D, bodies: Array[CharacterBody3D]) -> void:
	if delta <= 0.0:
		return
	advance_recovery(delta)
	for id in range(cooldowns.size()):
		cooldowns[id] = maxf(0.0, cooldowns[id] - delta)
	for i in range(shots.size() - 1, -1, -1):
		var shot := shots[i]
		var distance := minf(shot.remaining, shot.speed * delta)
		var endpoint := shot.position + shot.direction * distance
		var contact := trace(space, shot.position, endpoint, shot.owner)
		if not contact.is_empty():
			var collider: Object = contact.get("collider")
			for id in range(bodies.size()):
				if bodies[id] == collider and bodies[id].get_rid() != shot.owner:
					var attacker := -1
					if shot.attacker >= 0 and shot.attacker < bodies.size() and bodies[shot.attacker].get_rid() == shot.owner:
						attacker = shot.attacker
					apply_hit(id, shot.damage, attacker)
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
