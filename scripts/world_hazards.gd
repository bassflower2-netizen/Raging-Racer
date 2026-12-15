extends RefCounted
## Fictional environmental shield drain, independent of weapons and driving coefficients.
const Pulse = preload("res://scripts/arc_pulse.gd")
const RADIUS: float = 3.2
const PROFILES: Dictionary = {
	"P04": {"label": "HEAT", "rate": 12.0, "color": "ff6933", "resistance": {"V04": 0.25, "V01": 0.5}},
	"P07": {"label": "CORROSION", "rate": 16.0, "color": "8edb32", "resistance": {"V07": 0.25, "V03": 0.65}}
}
var world_id: String = ""
var centers: Array[Vector3] = []
var vehicle_ids: Array[String] = []
var fraction: Array[float] = []
var damage_taken: Array[int] = []
var inside: Array[bool] = []

func configure(world: String, track: Array[Vector3], vehicles: Array[String]) -> void:
	world_id = world
	vehicle_ids.assign(vehicles)
	centers.clear()
	if PROFILES.has(world_id) and track.size() >= 80:
		# Offset to one side, leaving a possible bypass on the existing track.
		for index in [20, 52]:
			var tangent: Vector3 = (track[(index + 1) % track.size()] - track[index]).normalized()
			var normal := Vector3(tangent.z, 0.0, -tangent.x)
			centers.append(track[index] + normal * 2.0)
	reset()

func reset() -> void:
	fraction.clear()
	damage_taken.clear()
	inside.clear()
	for i in range(vehicle_ids.size()):
		fraction.append(0.0)
		damage_taken.append(0)
		inside.append(false)

func active() -> bool:
	return not centers.is_empty()

func label() -> String:
	return String(PROFILES[world_id]["label"]) if active() else ""

func tint() -> Color:
	return Color(String(PROFILES[world_id]["color"])) if active() else Color.WHITE

func rate_for(vehicle_id: String) -> float:
	if not active():
		return 0.0
	var p: Dictionary = PROFILES[world_id]
	var resistance: Dictionary = p["resistance"]
	return float(p["rate"]) * float(resistance.get(vehicle_id, 1.0))

func contains(position: Vector3) -> bool:
	for center in centers:
		if Vector2(position.x - center.x, position.z - center.z).length_squared() <= RADIUS * RADIUS:
			return true
	return false

## Fixed-step endpoint occupancy; no swept exposure estimate or stacking overlapping zones.
## Fractions carry while exposed, but not across exits, shutdowns or protection.
func step(delta: float, positions: Array[Vector3], combat: Pulse) -> void:
	if not active() or delta <= 0.0:
		return
	for i in range(mini(positions.size(), vehicle_ids.size())):
		inside[i] = contains(positions[i])
		if not inside[i] or combat.is_disabled(i) or combat.is_protected(i):
			fraction[i] = 0.0
			continue
		fraction[i] += rate_for(vehicle_ids[i]) * delta
		var amount := floori(fraction[i] + 0.000001)
		if amount <= 0:
			continue
		fraction[i] = maxf(0.0, fraction[i] - float(amount))
		damage_taken[i] += combat.apply_environment_damage(i, amount)
		if combat.is_disabled(i):
			fraction[i] = 0.0
