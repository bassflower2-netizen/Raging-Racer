extends RefCounted
## Forward-only, local pickup preferences for the fictional racing AI.
const Brain = preload("res://scripts/rival_brain.gd")
const Pickups = preload("res://scripts/track_pickups.gd")
const Pulse = preload("res://scripts/arc_pulse.gd")
const MIN_AHEAD: float = 1.0
const MAX_AHEAD: float = 18.0
const MAX_DETOUR: float = 2.8

static func forward_distance(path: Array[Vector3], sample: Brain.PathSample, slot: int) -> float:
	var distance := 0.0
	var index := sample.index
	var fraction := sample.fraction
	for i in range(path.size()):
		if index == slot and fraction <= 0.00001:
			return distance
		var length := path[index].distance_to(path[(index + 1) % path.size()])
		distance += length * (1.0 - fraction)
		if distance > MAX_AHEAD:
			return INF
		index = (index + 1) % path.size()
		fraction = 0.0
	return INF

static func choose(path: Array[Vector3], position: Vector3, heading: Vector2, brain: Brain, pickups: Pickups, combat: Pulse, racer: int) -> Dictionary:
	if pickups.items.is_empty() or path.size() < 3 or racer < 0 or racer >= combat.shields.size() or combat.is_disabled(racer):
		return {}
	if brain.reverse_remaining > 0.0 or brain.stuck_time >= Brain.RECOVERY_DELAY:
		return {}
	var sample := Brain.nearest_path(path, position)
	if sample.distance > 3.5 or heading.dot(Vector2(sample.tangent.x, sample.tangent.z)) < 0.5:
		return {}
	var normal := Vector3(sample.tangent.z, 0, -sample.tangent.x)
	var lateral := (position - sample.point).dot(normal)
	var shield_ratio := float(combat.shields[racer]) / float(maxi(1, combat.shield_cap(racer)))
	var charge_ratio := 1.0
	if combat.limited_charges:
		charge_ratio = float(combat.charges[racer]) / float(combat.charge_cap(racer))
	var best: Dictionary = {}
	var best_score := -INF
	for item in pickups.items:
		if item.consumed or item.slot < 0 or item.slot >= path.size():
			continue
		var distance := forward_distance(path, sample, item.slot)
		if distance < MIN_AHEAD or distance > MAX_AHEAD:
			continue
		var tangent := (path[(item.slot + 1) % path.size()] - path[posmod(item.slot - 1, path.size())]).normalized()
		var item_normal := Vector3(tangent.z, 0, -tangent.x)
		var lane := (item.position - path[item.slot]).dot(item_normal)
		var detour := absf(lane - lateral)
		if absf(lane) > 2.1 or detour > MAX_DETOUR or detour > distance * 0.4 + 0.4:
			continue
		var priority := 0.0
		match item.kind:
			Pickups.Kind.REPAIR:
				if shield_ratio > 0.7:
					continue
				priority = 10.0 + (1.0 - shield_ratio) * 12.0
			Pickups.Kind.CHARGE:
				if charge_ratio > 0.5:
					continue
				priority = 9.0 + (1.0 - charge_ratio) * 12.0
			Pickups.Kind.VALUE:
				# Small detours only for money; race pace takes precedence.
				if detour > 1.25:
					continue
				priority = 5.0
			_:
				continue
		var score := priority - distance * 0.22 - detour * 1.5
		if score > best_score:
			best_score = score
			best = {"id": item.id, "lane": lane, "distance": distance, "kind": item.kind}
	return best
