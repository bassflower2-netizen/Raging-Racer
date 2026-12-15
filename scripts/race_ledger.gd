extends RefCounted
## Isolated per-attempt ledger. Only verified simulation events may be recorded.
const Catalog = preload("res://scripts/content_catalog.gd")
const Points = preload("res://scripts/career_points.gd")
enum Mode { CAREER, DEVELOPMENT, NETWORK_MATCH }
enum State { NEW, OPEN, FINISHED, ABANDONED }
var _state: State = State.NEW
var _mode: Mode = Mode.DEVELOPMENT
var _race_id: String = ""
var _world_id: String = ""
var _credits: Array[int] = []
var _events: Dictionary = {}
var _destroyed_lives: Dictionary = {}
var _picked_items: Dictionary = {}
var _rank: int = 0

func begin(race_id: String, world_id: String, mode: Mode, racer_count: int) -> bool:
	if _state != State.NEW or race_id.strip_edges().is_empty() or Catalog.world(world_id).is_empty() or racer_count < 2:
		return false
	if mode not in [Mode.CAREER, Mode.DEVELOPMENT, Mode.NETWORK_MATCH]:
		return false
	_race_id = race_id
	_world_id = world_id
	_mode = mode
	_credits.resize(racer_count)
	_credits.fill(0)
	_state = State.OPEN
	return true

func valid_racer(id: int) -> bool:
	return id >= 0 and id < _credits.size()

func credits_for(id: int) -> int:
	return _credits[id] if valid_racer(id) else 0

func can_record(event_id: String, racer: int, amount: int) -> bool:
	return _state == State.OPEN and valid_racer(racer) and not event_id.strip_edges().is_empty() and not _events.has(event_id) and amount > 0

func record_destruction(event_id: String, attacker: int, target: int, life_id: int, amount: int, confirmed: bool, cause: String) -> bool:
	if not confirmed or cause != "weapon" or not valid_racer(target) or attacker == target or life_id < 0:
		return false
	if not can_record(event_id, attacker, amount):
		return false
	var key := "%d:%d" % [target, life_id]
	if _destroyed_lives.has(key):
		return false
	_destroyed_lives[key] = true
	_events[event_id] = true
	_credits[attacker] += amount
	return true

func record_value_pickup(event_id: String, pickup_id: String, racer: int, amount: int) -> bool:
	if pickup_id.strip_edges().is_empty() or _picked_items.has(pickup_id) or not can_record(event_id, racer, amount):
		return false
	_picked_items[pickup_id] = true
	_events[event_id] = true
	_credits[racer] += amount
	return true

func finish(rank: int, confirmed: bool) -> bool:
	if _state != State.OPEN or not confirmed or rank < 1 or rank > _credits.size():
		return false
	_rank = rank
	_state = State.FINISHED
	return true

func abandon() -> bool:
	if _state != State.OPEN:
		return false
	_state = State.ABANDONED
	return true

func career_result() -> Dictionary:
	if _state != State.FINISHED or _mode != Mode.CAREER:
		return {}
	return {"race_id": _race_id, "world_id": _world_id, "rank": _rank,
		"points": Points.for_rank(_rank), "credits": _credits[0]}
