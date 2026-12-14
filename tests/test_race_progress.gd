extends SceneTree
const RaceProgress = preload("res://scripts/race_progress.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	var race := RaceProgress.new()
	var points: Array[Vector3] = [Vector3(10, 0, 0), Vector3(0, 0, 10), Vector3(-10, 0, 0), Vector3(0, 0, -10)]
	race.configure(points, 3.0, 3)
	check(not race.advance(points[2] - race.tangents[2], points[2] + race.tangents[2]), "skip gate")
	check(not race.advance(points[1] + race.tangents[1], points[1] - race.tangents[1]), "reverse crossing")
	var offset := Vector3(race.tangents[1].z, 0, -race.tangents[1].x) * 5.0
	check(not race.advance(points[1] + offset - race.tangents[1], points[1] + offset + race.tangents[1]), "outside gate")
	check(race.laps == 0 and race.next_gate == 1, "invalid crosses must not advance")
	for lap in range(3):
		for gate in [1, 2, 3, 0]:
			check(race.advance(points[gate] - race.tangents[gate], points[gate] + race.tangents[gate]), "valid gate %d" % gate)
		check(race.laps == lap + 1, "lap counter")
		check(race.finished == (lap == 2), "finish only on target lap")
	check(not race.advance(points[1] - race.tangents[1], points[1] + race.tangents[1]), "no advance after finish")
	race.reset()
	check(race.laps == 0 and race.next_gate == 1 and not race.finished, "reset state")
	if failures == 0:
		print("PASS: race progress tests")
	quit(0 if failures == 0 else 1)
