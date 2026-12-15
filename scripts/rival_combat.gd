extends RefCounted
## Arcade game AI: fire only along the current chassis direction.
## Never alter the driving command to aim, or steer a projectile toward a target.
const Pulse = preload("res://scripts/arc_pulse.gd")
# Shorter than projectile range to reduce speculative shots at moving opponents.
const ENGAGEMENT_RANGE: float = 20.0

static func target_for(space: PhysicsDirectSpaceState3D, bodies: Array[CharacterBody3D], combat: Pulse, shooter: int, forward: Vector3, recovering: bool) -> int:
	if shooter < 0 or shooter >= bodies.size() or recovering:
		return -1
	if combat.is_disabled(shooter) or not combat.has_charge(shooter) or combat.cooldown_for(shooter) > 0.0:
		return -1
	var source := bodies[shooter]
	var flat := Vector3(forward.x, 0.0, forward.z)
	if flat.length_squared() < 0.000001:
		return -1
	var origin := Pulse.shot_origin(source)
	var contact := Pulse.trace(space, origin, origin + flat.normalized() * minf(ENGAGEMENT_RANGE, combat.shot_range(shooter)), source.get_rid())
	if contact.is_empty():
		return -1
	var target: Object = contact.get("collider")
	for id in range(bodies.size()):
		if id != shooter and bodies[id] == target:
			if not combat.is_disabled(id) and not combat.is_protected(id):
				return id
			# An offline or protected racer still blocks the line.
			return -1
	return -1
