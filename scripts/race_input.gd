extends RefCounted
## Device-independent driving command. No hardware dependency in the normalization functions.
const STEER_DEADZONE: float = 0.18
const TRIGGER_DEADZONE: float = 0.08
var active_pad: int = -1
var last_event: String = "none"
var diagnostic: String = "No gamepad detected"
var show_details: bool = true

class Command:
	var throttle: float = 0.0
	var brake: float = 0.0
	var steer: float = 0.0
	var handbrake: bool = false
	var reset: bool = false
	var fire: bool = false

static func normalize_axis(raw: float, deadzone: float) -> float:
	var value := clampf(raw, -1.0, 1.0)
	var dz := clampf(deadzone, 0.0, 0.99)
	if absf(value) <= dz:
		return 0.0
	return signf(value) * (absf(value) - dz) / (1.0 - dz)

static func normalize_trigger(raw: float) -> float:
	return normalize_axis(clampf(raw, 0.0, 1.0), TRIGGER_DEADZONE)

static func choose_pad(current: int, mapped: Array[int]) -> int:
	if mapped.has(current):
		return current
	if mapped.is_empty():
		return -1
	var selected: int = mapped[0]
	for device in mapped:
		selected = mini(selected, device)
	return selected

static func merge(key_throttle: bool, key_brake: bool, key_steer: float, key_handbrake: bool, key_reset: bool, pad: Command, key_fire: bool = false) -> Command:
	var result := Command.new()
	result.throttle = maxf(float(key_throttle), clampf(pad.throttle, 0.0, 1.0))
	result.brake = maxf(float(key_brake), clampf(pad.brake, 0.0, 1.0))
	# Deliberate nonzero digital steering overrides an analog input.
	result.steer = clampf(key_steer, -1.0, 1.0) if not is_zero_approx(key_steer) else clampf(pad.steer, -1.0, 1.0)
	result.handbrake = key_handbrake or pad.handbrake
	result.reset = key_reset or pad.reset
	result.fire = key_fire or pad.fire
	return result

## Standard indices are a best-effort fallback only for Xbox-named unknown devices.
static func eligible(known: bool, device_name: String) -> bool:
	var lower := device_name.to_lower()
	return known or lower.contains("xbox") or lower.contains("xinput")

static func has_activity(command: Command) -> bool:
	return command.throttle > 0.1 or command.brake > 0.1 or absf(command.steer) > 0.1 or command.handbrake or command.reset or command.fire

static func select_active(current: int, candidates: Array[int], active: Array[int]) -> int:
	# Keep a deliberately used pad; otherwise let another active pad take over.
	if candidates.has(current) and active.has(current):
		return current
	if not active.is_empty():
		return choose_pad(current, active)
	return choose_pad(current, candidates)

static func decode_pad(lx: float, rt: float, lt: float, left: bool, right: bool, drift: bool, reset: bool, gas_button: bool, brake_button: bool) -> Command:
	var pad := Command.new()
	pad.throttle = maxf(normalize_trigger(rt), float(gas_button))
	pad.brake = maxf(normalize_trigger(lt), float(brake_button))
	pad.steer = normalize_axis(lx, STEER_DEADZONE)
	var digital := float(right) - float(left)
	if not is_zero_approx(digital):
		pad.steer = digital
	pad.handbrake = drift
	pad.reset = reset
	return pad

func note_event(event: InputEvent) -> void:
	if event is InputEventJoypadMotion:
		last_event = "device %d axis %d = %.2f" % [event.device, event.axis, event.axis_value]
	elif event is InputEventJoypadButton:
		last_event = "device %d button %d %s" % [event.device, event.button_index, "down" if event.pressed else "up"]

func sample() -> Command:
	var candidates: Array[int] = []
	var active: Array[int] = []
	var commands: Dictionary = {}
	var details: PackedStringArray = []
	for device in Input.get_connected_joypads():
		var known := Input.is_joy_known(device)
		var device_name := Input.get_joy_name(device)
		var lx := Input.get_joy_axis(device, JOY_AXIS_LEFT_X)
		var rt := Input.get_joy_axis(device, JOY_AXIS_TRIGGER_RIGHT)
		var lt := Input.get_joy_axis(device, JOY_AXIS_TRIGGER_LEFT)
		var allowed := eligible(known, device_name)
		var mode := "mapped" if known else ("Xbox fallback" if allowed else "unmapped / diagnostic only")
		if show_details:
			details.append("#%d %s [%s] LX %.2f RT %.2f LT %.2f" % [device, device_name.left(36), mode, lx, rt, lt])
		if not allowed:
			continue
		var pad := decode_pad(lx, rt, lt,
			Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_LEFT),
			Input.is_joy_button_pressed(device, JOY_BUTTON_DPAD_RIGHT),
			Input.is_joy_button_pressed(device, JOY_BUTTON_A),
			Input.is_joy_button_pressed(device, JOY_BUTTON_START),
			Input.is_joy_button_pressed(device, JOY_BUTTON_RIGHT_SHOULDER),
			Input.is_joy_button_pressed(device, JOY_BUTTON_LEFT_SHOULDER))
		pad.fire = Input.is_joy_button_pressed(device, JOY_BUTTON_X)
		candidates.append(device)
		commands[device] = pad
		if has_activity(pad):
			active.append(device)
	active_pad = select_active(active_pad, candidates, active)
	var selected := Command.new()
	if active_pad >= 0:
		selected = commands[active_pad]
	var summary := "Gamepad: #%d | Gas %.2f Brake %.2f Steer %.2f" % [active_pad, selected.throttle, selected.brake, selected.steer] if active_pad >= 0 else "Gamepad: no usable device"
	diagnostic = summary
	if show_details:
		diagnostic += "\n" + ("\n".join(details) if not details.is_empty() else "Godot detected no gamepad")
		diagnostic += "\nLast joy event: " + last_event
	var throttle := pressed(KEY_W) or pressed(KEY_UP)
	var brake := pressed(KEY_S) or pressed(KEY_DOWN)
	var steer := float(pressed(KEY_D) or pressed(KEY_RIGHT)) - float(pressed(KEY_A) or pressed(KEY_LEFT))
	return merge(throttle, brake, steer, pressed(KEY_SPACE), pressed(KEY_R), selected, pressed(KEY_F))

func pressed(key: Key) -> bool:
	return Input.is_physical_key_pressed(key)
