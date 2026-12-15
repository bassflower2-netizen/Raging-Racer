extends RefCounted
## Original fictional arcade energy effects. Not a real-world weapon simulation.
## Five chassis have individual offensive prototypes so far.
const PROFILES: Dictionary = {
	"V02": {"charge_cap": 24, "weapon_name": "Cryo Twin Pulse", "cooldown": 0.32, "damage": 10, "speed": 90.0, "range": 30.0, "color": "a5eaff", "bolt_length": 0.85},
	"V05": {"charge_cap": 16, "weapon_name": "Hydro Bow Pulse", "cooldown": 0.45, "damage": 14, "speed": 72.0, "range": 24.0, "color": "54efc7", "bolt_length": 0.65},
	"V03": {"charge_cap": 8, "weapon_name": "Mire Heavy Plasma", "cooldown": 0.95, "damage": 26, "speed": 32.0, "range": 23.0, "color": "ffae54", "orb_radius": 0.36},
	"V06": {"charge_cap": 32, "weapon_name": "Gale Rotary Plasma", "cooldown": 0.22, "damage": 7, "speed": 65.0, "range": 22.0, "color": "bd91ff", "orb_radius": 0.15},
	"V11": {"charge_cap": 14, "weapon_name": "Vacuum Twin Plasma", "cooldown": 0.55, "damage": 17, "speed": 56.0, "range": 32.0, "color": "a9bfff", "orb_radius": 0.26}
}

static func profile(vehicle_id: String) -> Dictionary:
	return PROFILES.get(vehicle_id, {}).duplicate(true)

static func name_for(vehicle_id: String) -> String:
	return String(profile(vehicle_id).get("weapon_name", "Arc Pulse (placeholder)"))
