extends RefCounted
## First planar handling experiment; numbers are original, provisional game parameters.
## No automatic conversion from qualitative compatibility tags.
const CHASSIS: Dictionary = {
	"V01": {"mass": 950.0, "speed": 30.0, "dirt": 14.0, "accel": 15.0, "brake": 27.0, "grip": 9.0, "steer": 1.10},
	"V10": {"mass": 1750.0, "speed": 27.0, "dirt": 16.0, "accel": 12.0, "brake": 25.0, "grip": 8.5, "steer": 0.92},
	"V12": {"mass": 2100.0, "speed": 32.0, "dirt": 9.0, "accel": 14.0, "brake": 28.0, "grip": 10.0, "steer": 1.05}
}
# [speed, acceleration/braking, lateral grip] on the test surface.
const SURFACES: Dictionary = {
	"P01": {"V01": [0.94, 0.95, 0.92], "V10": [0.82, 0.80, 0.78], "V12": [0.62, 0.63, 0.56]},
	"P10": {"V01": [0.85, 0.88, 0.82], "V10": [0.96, 0.97, 0.95], "V12": [0.70, 0.72, 0.67]}
}
const RIVAL_IDS: Array[String] = ["V01", "V10", "V12"]

static func resolve(vehicle_id: String, world_id: String) -> Dictionary:
	if not CHASSIS.has(vehicle_id) or not SURFACES.has(world_id):
		return {}
	var p: Dictionary = CHASSIS[vehicle_id].duplicate(true)
	var surface: Array = SURFACES[world_id][vehicle_id]
	p["speed"] *= surface[0]
	p["dirt"] *= surface[0]
	p["accel"] *= surface[1]
	p["brake"] *= surface[1]
	p["grip"] *= surface[2]
	p["dirt_grip"] = p["grip"] * 0.5
	return p

static func mode_label(vehicle_id: String, world_id: String) -> String:
	if resolve(vehicle_id, world_id).is_empty():
		return "neutral test physics"
	return "sand test profile" if world_id == "P01" else "gravel test profile"
