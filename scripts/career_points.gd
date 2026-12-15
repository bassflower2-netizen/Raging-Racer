extends RefCounted
## Independent career qualification rules, not a race wallet.
const POINTS_BY_RANK: Dictionary = {1: 10, 2: 9, 3: 8}
# Provisional qualification threshold, separate from approved rank points.
const DEFAULT_THRESHOLD: int = 50

static func for_rank(rank: int) -> int:
	return int(POINTS_BY_RANK.get(rank, 0))

static func qualified(points: int, threshold: int = DEFAULT_THRESHOLD) -> bool:
	return points >= 0 and threshold > 0 and points >= threshold
