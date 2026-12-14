extends RefCounted
## Planar handling experiments; original provisional game parameters.
## No automatic conversion from qualitative compatibility tags.
const CHASSIS: Dictionary = {
	"V01": {"mass": 950.0, "speed": 30.0, "dirt": 14.0, "accel": 15.0, "brake": 27.0, "grip": 9.0, "steer": 1.1},
	"V02": {"mass": 1450.0, "speed": 29.0, "dirt": 13.0, "accel": 13.0, "brake": 25.0, "grip": 9.2, "steer": 0.95},
	"V03": {"mass": 2600.0, "speed": 25.0, "dirt": 17.0, "accel": 11.0, "brake": 23.0, "grip": 8.8, "steer": 0.8},
	"V04": {"mass": 3200.0, "speed": 26.0, "dirt": 15.0, "accel": 11.5, "brake": 24.0, "grip": 9.4, "steer": 0.82},
	"V10": {"mass": 1750.0, "speed": 27.0, "dirt": 16.0, "accel": 12.0, "brake": 25.0, "grip": 8.5, "steer": 0.92},
	"V12": {"mass": 2100.0, "speed": 32.0, "dirt": 9.0, "accel": 14.0, "brake": 28.0, "grip": 10.0, "steer": 1.05}
}
# [speed, acceleration/braking, lateral grip] on the test surface.
const SURFACES: Dictionary = {
	"P01": {"V01": [0.94, 0.95, 0.92], "V02": [0.65, 0.66, 0.55], "V03": [0.88, 0.84, 0.83], "V04": [0.85, 0.81, 0.82], "V10": [0.82, 0.8, 0.78], "V12": [0.62, 0.63, 0.56]},
	"P02": {"V01": [0.63, 0.65, 0.36], "V02": [0.96, 0.97, 0.94], "V03": [0.69, 0.67, 0.49], "V04": [0.76, 0.74, 0.62], "V10": [0.66, 0.68, 0.43], "V12": [0.71, 0.7, 0.4]},
	"P03": {"V01": [0.65, 0.61, 0.52], "V02": [0.61, 0.62, 0.48], "V03": [0.96, 0.96, 0.96], "V04": [0.85, 0.83, 0.79], "V10": [0.78, 0.76, 0.73], "V12": [0.48, 0.45, 0.36]},
	"P04": {"V01": [0.85, 0.86, 0.75], "V02": [0.66, 0.67, 0.53], "V03": [0.76, 0.73, 0.68], "V04": [0.96, 0.95, 0.95], "V10": [0.82, 0.81, 0.75], "V12": [0.64, 0.62, 0.55]},
	"P10": {"V01": [0.85, 0.88, 0.82], "V02": [0.78, 0.77, 0.71], "V03": [0.86, 0.85, 0.82], "V04": [0.81, 0.8, 0.76], "V10": [0.96, 0.97, 0.95], "V12": [0.7, 0.72, 0.67]}
}
const SURFACE_LABELS: Dictionary = {"P01":"sand test profile","P02":"ice test profile","P03":"mud test profile","P04":"ash test profile","P10":"gravel test profile"}
const RIVAL_IDS: Array[String] = ["V01", "V10", "V12"]
const NEW_RIVAL_IDS: Array[String] = ["V02", "V03", "V04"]

static func resolve(vehicle_id: String, world_id: String) -> Dictionary:
	if not CHASSIS.has(vehicle_id) or not SURFACES.has(world_id):
		return {}
	var entries: Dictionary = SURFACES[world_id]
	if not entries.has(vehicle_id):
		return {}
	var p: Dictionary = CHASSIS[vehicle_id].duplicate(true)
	var surface: Array = entries[vehicle_id]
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
	return String(SURFACE_LABELS[world_id])

static func rivals_for(world_id: String) -> Array[String]:
	if world_id in ["P02", "P03", "P04"]:
		return NEW_RIVAL_IDS.duplicate()
	return RIVAL_IDS.duplicate()
