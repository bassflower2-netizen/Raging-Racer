extends RefCounted
const RaceProgress = preload("res://scripts/race_progress.gd")
const COUNTDOWN_SECONDS: float = 3.0
enum Phase { COUNTDOWN, RUNNING, PLAYER_FINISHED }
var phase: Phase = Phase.COUNTDOWN
var remaining: float = COUNTDOWN_SECONDS
var elapsed: float = 0.0
var entries: Array[RaceProgress] = []
var finish_order: Array[int] = []

func configure(gates: Array[Vector3], width: float, laps: int, racers: int) -> void:
	entries.clear()
	for i in range(racers):
		var progress := RaceProgress.new()
		progress.configure(gates, width, laps)
		entries.append(progress)
	reset()

func reset() -> void:
	phase = Phase.COUNTDOWN
	remaining = COUNTDOWN_SECONDS
	elapsed = 0.0
	finish_order.clear()
	for progress in entries:
		progress.reset()

## Returns only the part of the step during which the race is running.
func tick(delta: float) -> float:
	var active := maxf(delta, 0.0)
	if phase == Phase.PLAYER_FINISHED:
		return 0.0
	if phase == Phase.COUNTDOWN:
		var used := minf(remaining, active)
		remaining -= used
		active -= used
		if remaining <= 0.000001:
			remaining = 0.0
			phase = Phase.RUNNING
		else:
			return 0.0
	elapsed += active
	return active

func record_motion(id: int, previous: Vector3, current: Vector3) -> void:
	if phase != Phase.RUNNING or id < 0 or id >= entries.size():
		return
	var progress := entries[id]
	if progress.finished:
		return
	progress.advance(previous, current)
	if progress.finished:
		finish_order.append(id)

## All racers are processed before freezing the player's result.
## Crossings within the same physics tick use the deterministic processing order.
func end_tick() -> void:
	if phase == Phase.RUNNING and not entries.is_empty() and entries[0].finished:
		phase = Phase.PLAYER_FINISHED

func rank_for(id: int, positions: Array[Vector3]) -> int:
	if id < 0 or id >= entries.size() or positions.size() != entries.size():
		return 0
	var finish_index := finish_order.find(id)
	if finish_index >= 0:
		return finish_index + 1
	var rank := finish_order.size() + 1
	var score := entries[id].ranking_score(positions[id])
	for other in range(entries.size()):
		if other == id or finish_order.has(other):
			continue
		var other_score := entries[other].ranking_score(positions[other])
		if other_score > score + 0.000001 or (absf(other_score - score) <= 0.000001 and other < id):
			rank += 1
	return rank
