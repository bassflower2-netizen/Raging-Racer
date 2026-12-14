extends RefCounted
## Planar handling experiments; original provisional game parameters.
## No automatic conversion from qualitative compatibility tags.
const CHASSIS: Dictionary = {
	"V01": {"mass": 950, "speed": 30, "dirt": 14, "accel": 15, "brake": 27, "grip": 9, "steer": 1.1},
	"V02": {"mass": 1450, "speed": 29, "dirt": 13, "accel": 13, "brake": 25, "grip": 9.2, "steer": 0.95},
	"V03": {"mass": 2600, "speed": 25, "dirt": 17, "accel": 11, "brake": 23, "grip": 8.8, "steer": 0.8},
	"V04": {"mass": 3200, "speed": 26, "dirt": 15, "accel": 11.5, "brake": 24, "grip": 9.4, "steer": 0.82},
	"V05": {"mass": 1250, "speed": 30, "dirt": 12, "accel": 14, "brake": 25, "grip": 9.4, "steer": 1.04},
	"V06": {"mass": 800, "speed": 34, "dirt": 17, "accel": 16, "brake": 24, "grip": 8.8, "steer": 1.12},
	"V07": {"mass": 2200, "speed": 26, "dirt": 15, "accel": 12, "brake": 25, "grip": 9, "steer": 0.9},
	"V08": {"mass": 4200, "speed": 24, "dirt": 16, "accel": 10.5, "brake": 23, "grip": 10, "steer": 0.72},
	"V09": {"mass": 1100, "speed": 29, "dirt": 16, "accel": 14.5, "brake": 26, "grip": 9.5, "steer": 1.15},
	"V10": {"mass": 1750, "speed": 27, "dirt": 16, "accel": 12, "brake": 25, "grip": 8.5, "steer": 0.92},
	"V11": {"mass": 1050, "speed": 28, "dirt": 14, "accel": 13.5, "brake": 25, "grip": 9.5, "steer": 1},
	"V12": {"mass": 2100, "speed": 32, "dirt": 9, "accel": 14, "brake": 28, "grip": 10, "steer": 1.05}
}
# [speed, acceleration/braking, lateral grip] on the test surface.
const SURFACES: Dictionary = {
	"P01": {"V01": [0.94, 0.95, 0.92], "V02": [0.65, 0.66, 0.55], "V03": [0.88, 0.84, 0.83], "V04": [0.85, 0.81, 0.82], "V10": [0.82, 0.8, 0.78], "V12": [0.62, 0.63, 0.56], "V07": [0.78, 0.76, 0.8], "V08": [0.79, 0.74, 0.83], "V09": [0.86, 0.87, 0.85], "V05": [0.68, 0.7, 0.62], "V06": [0.87, 0.86, 0.81], "V11": [0.76, 0.75, 0.73]},
	"P02": {"V01": [0.63, 0.65, 0.36], "V02": [0.96, 0.97, 0.94], "V03": [0.69, 0.67, 0.49], "V04": [0.76, 0.74, 0.62], "V10": [0.66, 0.68, 0.43], "V12": [0.71, 0.7, 0.4], "V07": [0.65, 0.66, 0.48], "V08": [0.72, 0.71, 0.6], "V09": [0.66, 0.68, 0.44], "V05": [0.68, 0.68, 0.48], "V06": [0.83, 0.81, 0.76], "V11": [0.78, 0.76, 0.72]},
	"P03": {"V01": [0.65, 0.61, 0.52], "V02": [0.61, 0.62, 0.48], "V03": [0.96, 0.96, 0.96], "V04": [0.85, 0.83, 0.79], "V10": [0.78, 0.76, 0.73], "V12": [0.48, 0.45, 0.36], "V07": [0.89, 0.88, 0.86], "V08": [0.78, 0.76, 0.77], "V09": [0.8, 0.81, 0.82], "V05": [0.64, 0.61, 0.59], "V06": [0.85, 0.85, 0.82], "V11": [0.52, 0.54, 0.51]},
	"P04": {"V01": [0.85, 0.86, 0.75], "V02": [0.66, 0.67, 0.53], "V03": [0.76, 0.73, 0.68], "V04": [0.96, 0.95, 0.95], "V10": [0.82, 0.81, 0.75], "V12": [0.64, 0.62, 0.55], "V07": [0.66, 0.65, 0.58], "V08": [0.87, 0.85, 0.86], "V09": [0.7, 0.69, 0.65], "V05": [0.61, 0.62, 0.56], "V06": [0.74, 0.72, 0.69], "V11": [0.68, 0.67, 0.64]},
	"P05": {"V01": [0.63, 0.62, 0.5], "V02": [0.7, 0.69, 0.62], "V03": [0.76, 0.75, 0.72], "V04": [0.58, 0.58, 0.55], "V05": [0.97, 0.97, 0.97], "V06": [0.83, 0.82, 0.79], "V07": [0.78, 0.77, 0.73], "V08": [0.58, 0.57, 0.6], "V09": [0.7, 0.69, 0.66], "V10": [0.65, 0.65, 0.59], "V11": [0.6, 0.59, 0.56], "V12": [0.8, 0.79, 0.78]},
	"P06": {"V01": [0.7, 0.69, 0.65], "V02": [0.74, 0.73, 0.68], "V03": [0.72, 0.7, 0.7], "V04": [0.77, 0.76, 0.74], "V05": [0.75, 0.74, 0.72], "V06": [0.97, 0.96, 0.96], "V07": [0.73, 0.72, 0.69], "V08": [0.8, 0.77, 0.79], "V09": [0.7, 0.71, 0.68], "V10": [0.74, 0.73, 0.71], "V11": [0.82, 0.81, 0.8], "V12": [0.67, 0.65, 0.63]},
	"P07": {"V01": [0.7, 0.68, 0.58], "V02": [0.67, 0.66, 0.56], "V03": [0.79, 0.78, 0.72], "V04": [0.8, 0.79, 0.76], "V07": [0.96, 0.97, 0.96], "V08": [0.82, 0.81, 0.82], "V09": [0.75, 0.74, 0.69], "V10": [0.73, 0.72, 0.68], "V12": [0.57, 0.55, 0.49], "V05": [0.63, 0.65, 0.59], "V06": [0.76, 0.75, 0.68], "V11": [0.65, 0.64, 0.6]},
	"P08": {"V01": [0.61, 0.53, 0.62], "V02": [0.64, 0.55, 0.66], "V03": [0.78, 0.74, 0.8], "V04": [0.86, 0.84, 0.86], "V07": [0.73, 0.68, 0.74], "V08": [0.96, 0.96, 0.96], "V09": [0.6, 0.55, 0.64], "V10": [0.71, 0.66, 0.74], "V12": [0.54, 0.48, 0.6], "V05": [0.55, 0.5, 0.6], "V06": [0.49, 0.46, 0.54], "V11": [0.58, 0.53, 0.61]},
	"P09": {"V01": [0.78, 0.76, 0.77], "V02": [0.65, 0.64, 0.59], "V03": [0.76, 0.75, 0.73], "V04": [0.68, 0.64, 0.68], "V07": [0.84, 0.82, 0.82], "V08": [0.63, 0.6, 0.69], "V09": [0.96, 0.97, 0.97], "V10": [0.8, 0.8, 0.79], "V12": [0.61, 0.6, 0.58], "V05": [0.67, 0.66, 0.64], "V06": [0.58, 0.56, 0.58], "V11": [0.72, 0.71, 0.71]},
	"P10": {"V01": [0.85, 0.88, 0.82], "V02": [0.78, 0.77, 0.71], "V03": [0.86, 0.85, 0.82], "V04": [0.81, 0.8, 0.76], "V10": [0.96, 0.97, 0.95], "V12": [0.7, 0.72, 0.67], "V07": [0.84, 0.85, 0.83], "V08": [0.85, 0.83, 0.88], "V09": [0.9, 0.92, 0.89], "V05": [0.76, 0.75, 0.73], "V06": [0.84, 0.85, 0.83], "V11": [0.85, 0.84, 0.83]},
	"P11": {"V01": [0.73, 0.73, 0.65], "V02": [0.82, 0.81, 0.78], "V03": [0.68, 0.66, 0.65], "V04": [0.72, 0.71, 0.69], "V05": [0.62, 0.61, 0.6], "V06": [0.79, 0.78, 0.74], "V07": [0.68, 0.67, 0.65], "V08": [0.75, 0.74, 0.71], "V09": [0.76, 0.75, 0.71], "V10": [0.78, 0.77, 0.73], "V11": [0.97, 0.97, 0.98], "V12": [0.67, 0.66, 0.61]},
	"P12": {"V01": [0.76, 0.75, 0.73], "V02": [0.8, 0.8, 0.76], "V03": [0.65, 0.64, 0.65], "V04": [0.65, 0.63, 0.64], "V05": [0.86, 0.85, 0.86], "V06": [0.8, 0.79, 0.75], "V07": [0.79, 0.78, 0.76], "V08": [0.6, 0.59, 0.62], "V09": [0.88, 0.89, 0.87], "V10": [0.85, 0.85, 0.83], "V11": [0.78, 0.78, 0.77], "V12": [0.98, 0.97, 0.98]}
}
const SURFACE_LABELS: Dictionary = {"P01":"sand test profile","P02":"ice test profile","P03":"mud test profile","P04":"ash test profile","P10":"gravel test profile","P07":"corrosive terrain test profile","P08":"high gravity test profile","P09":"jungle test profile","P05":"wet terrain planar profile","P06":"wind terrain planar profile","P11":"low gravity planar profile","P12":"wet urban test profile"}
const RIVAL_IDS: Array[String] = ["V01", "V10", "V12"]
const NEW_RIVAL_IDS: Array[String] = ["V02", "V03", "V04"]
const EXTENDED_RIVAL_IDS: Array[String] = ["V07", "V08", "V09"]
const FINAL_RIVAL_IDS: Array[String] = ["V05", "V06", "V11"]
const URBAN_RIVAL_IDS: Array[String] = ["V05", "V09", "V12"]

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
	if world_id == "P12":
		return URBAN_RIVAL_IDS.duplicate()
	if world_id in ["P05", "P06", "P11"]:
		return FINAL_RIVAL_IDS.duplicate()
	if world_id in ["P07", "P08", "P09"]:
		return EXTENDED_RIVAL_IDS.duplicate()
	if world_id in ["P02", "P03", "P04"]:
		return NEW_RIVAL_IDS.duplicate()
	return RIVAL_IDS.duplicate()
