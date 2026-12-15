extends RefCounted
## Original fictional arcade energy effects. Not a real-world weapon simulation.
## Only these two chassis have individual offensive prototypes so far.
const PROFILES: Dictionary = {
	"V02": {"weapon_name": "Cryo Twin Pulse", "cooldown": 0.32, "damage": 10, "speed": 90.0, "range": 30.0, "color": "a5eaff", "bolt_length": 0.85},
	"V05": {"weapon_name": "Hydro Bow Pulse", "cooldown": 0.45, "damage": 14, "speed": 72.0, "range": 24.0, "color": "54efc7", "bolt_length": 0.65}
}

static func profile(vehicle_id: String) -> Dictionary:
	return PROFILES.get(vehicle_id, {}).duplicate(true)

static func name_for(vehicle_id: String) -> String:
	return String(profile(vehicle_id).get("weapon_name", "Arc Pulse (placeholder)"))
