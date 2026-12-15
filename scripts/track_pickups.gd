extends RefCounted
## Original greybox pickup layout. Slots are specific to the current 80-sample oval.
const Pulse = preload("res://scripts/arc_pulse.gd")
const Ledger = preload("res://scripts/race_ledger.gd")
const VALUE_COUNT: int = 4
const REPAIR_COUNT: int = 4
const CHARGE_COUNT: int = 4
const VALUE_CREDITS: int = 15
const REPAIR_POINTS: int = 35
const RADIUS: float = 1.6
enum Kind { VALUE, REPAIR, CHARGE }
class Item:
	var id: String
	var slot: int
	var kind: int
	var position: Vector3
	var consumed: bool = false

var items: Array[Item] = []
var layout_seed: int = 0
var collected: Array[int] = []
var repaired: Array[int] = []
var recharged: Array[int] = []

func configure(track: Array[Vector3], seed_value: int, racers: int, enabled: bool) -> void:
	items.clear()
	collected.resize(racers)
	collected.fill(0)
	repaired.resize(racers)
	repaired.fill(0)
	recharged.resize(racers)
	recharged.fill(0)
	layout_seed = seed_value
	if not enabled or track.size() != 80:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var slots: Array[int] = []
	# Excludes starting grid (68..79, 0) and leaves clearance at its ends.
	for i in range(5, 66, 5):
		slots.append(i)
	for i in range(VALUE_COUNT + REPAIR_COUNT + CHARGE_COUNT):
		var choice := rng.randi_range(0, slots.size() - 1)
		var slot: int = slots.pop_at(choice)
		var tangent := (track[slot + 1] - track[slot - 1]).normalized()
		var lateral := Vector3(tangent.z, 0, -tangent.x)
		var item := Item.new()
		item.id = "pickup-%d" % i
		item.slot = slot
		if i < VALUE_COUNT:
			item.kind = Kind.VALUE
		elif i < VALUE_COUNT + REPAIR_COUNT:
			item.kind = Kind.REPAIR
		else:
			item.kind = Kind.CHARGE
		item.position = track[slot] + lateral * float(rng.randi_range(-1, 1)) * 2.0
		items.append(item)

func remaining_count() -> int:
	var count := 0
	for item in items:
		if not item.consumed:
			count += 1
	return count

static func touches(center: Vector3, previous: Vector3, current: Vector3) -> bool:
	var a := Vector2(previous.x, previous.z)
	var b := Vector2(current.x, current.z)
	var p := Vector2(center.x, center.z)
	var segment := b - a
	var t := 0.0
	if segment.length_squared() > 0.000001:
		t = clampf((p - a).dot(segment) / segment.length_squared(), 0.0, 1.0)
	return p.distance_squared_to(a + segment * t) <= RADIUS * RADIUS

func collect(id: int, previous: Vector3, current: Vector3, combat: Pulse, ledger: Ledger) -> void:
	if not ledger.valid_racer(id) or id >= collected.size() or combat.is_disabled(id):
		return
	for item in items:
		if item.consumed or not touches(item.position, previous, current):
			continue
		if item.kind == Kind.VALUE:
			if not ledger.record_value_pickup("value:" + item.id, item.id, id, VALUE_CREDITS):
				continue
		elif item.kind == Kind.REPAIR:
			var restored := combat.repair(id, REPAIR_POINTS)
			if restored <= 0:
				continue
			repaired[id] += restored
		elif item.kind == Kind.CHARGE:
			var restored_charge := combat.recharge(id)
			if restored_charge <= 0:
				continue
			recharged[id] += restored_charge
		else:
			continue
		item.consumed = true
		collected[id] += 1
