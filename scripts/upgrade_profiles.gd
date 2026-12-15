extends RefCounted
## Provisional tuning modifiers, applied once to driver-adjusted base profiles.
const Progress = preload("res://scripts/career_progress.gd")

static func driving(base: Dictionary, progress: Progress, vehicle: String) -> Dictionary:
	var result := base.duplicate(true)
	if progress == null:
		return result
	if progress.upgrade_level(vehicle, "engine") == 1:
		for key in ["speed", "dirt", "accel"]:
			if result.has(key):
				result[key] = float(result[key]) * 1.10
	if progress.upgrade_level(vehicle, "traction") == 1:
		for key in ["grip", "dirt_grip"]:
			if result.has(key):
				result[key] = float(result[key]) * 1.10
	return result

static func combat(base: Dictionary, progress: Progress, vehicle: String) -> Dictionary:
	var result := base.duplicate(true)
	if progress == null:
		return result
	if progress.upgrade_level(vehicle, "offense") == 1:
		result["damage"] = roundi(float(result["damage"]) * 1.10)
	if progress.upgrade_level(vehicle, "defense") == 1:
		result["shield"] = roundi(float(result["shield"]) * 1.10)
	return result
