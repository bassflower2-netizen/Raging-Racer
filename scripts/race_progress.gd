extends RefCounted
## Directed, ordered crossing gates. Gate 0 is the start/finish line.
var centers: Array[Vector3] = []
var tangents: Array[Vector3] = []
var half_width: float = 0.0
var target_laps: int = 3
var next_gate: int = 1
var laps: int = 0
var finished: bool = false

func configure(points: Array[Vector3], gate_half_width: float, lap_count: int) -> void:
	centers = points.duplicate()
	tangents.clear()
	for i in range(centers.size()):
		var tangent := centers[(i + 1) % centers.size()] - centers[posmod(i - 1, centers.size())]
		tangent.y = 0.0
		tangents.append(tangent.normalized())
	half_width = gate_half_width
	target_laps = maxi(1, lap_count)
	reset()

func reset() -> void:
	next_gate = 1
	laps = 0
	finished = false

func advance(previous: Vector3, current: Vector3) -> bool:
	if finished or centers.size() < 3:
		return false
	var center := centers[next_gate]
	var tangent := tangents[next_gate]
	var before := (previous - center).dot(tangent)
	var after := (current - center).dot(tangent)
	if before >= 0.0 or after < 0.0 or after <= before:
		return false
	var crossing := previous.lerp(current, -before / (after - before))
	var lateral := Vector3(tangent.z, 0.0, -tangent.x)
	if absf((crossing - center).dot(lateral)) > half_width:
		return false
	if next_gate == 0:
		laps += 1
		finished = laps >= target_laps
	next_gate = (next_gate + 1) % centers.size()
	return true

## Ranking estimate restricted to the sector after the last validated gate.
## No credit for a future sector before its directed gate has been passed.
func ranking_score(position: Vector3) -> float:
	var count := centers.size()
	if count < 3:
		return 0.0
	if finished:
		return float(target_laps * count)
	var last := posmod(next_gate - 1, count)
	var chord := centers[next_gate] - centers[last]
	chord.y = 0.0
	if chord.length_squared() < 0.000001:
		return float(laps * count + last)
	var offset := position - centers[last]
	offset.y = 0.0
	var fraction := clampf(offset.dot(chord) / chord.length_squared(), 0.0, 0.999)
	# Starting grid extends behind gate zero; do not treat it as a full lap.
	if laps == 0 and next_gate == 1:
		var signed_start := offset.dot(tangents[0])
		if signed_start < 0.0:
			fraction = clampf(signed_start / chord.length(), -1.0, 0.0)
	return float(laps * count + last) + fraction
