extends RefCounted
## Device-independent driving command. No hardware dependency in the normalization functions.
const STEER_DEADZONE: float = 0.18
const TRIGGER_DEADZONE: float = 0.08
var active_pad: int = -1

class Command:
	var throttle: float = 0.0
	var brake: float = 0.0
	var steer: float = 0.0
	var handbrake: bool = false
	var reset: bool = false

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

static func merge(key_throttle: bool, key_brake: bool, key_steer: float, key_handbrake: bool, key_reset: bool, pad: Command) -> Command:
	var result := Command.new()
	result.throttle = maxf(float(key_throttle), clampf(pad.throttle, 0.0, 1.0))
	result.brake = maxf(float(key_brake), clampf(pad.brake, 0.0, 1.0))
	# Deliberate nonzero digital steering overrides an analog input.
	result.steer = clampf(key_steer, -1.0, 1.0) if not is_zero_approx(key_steer) else clampf(pad.steer, -1.0, 1.0)
	result.handbrake = key_handbrake or pad.handbrake
	result.reset = key_reset or pad.reset
	return result

func sample() -> Command:
	var mapped: Array[int] = []
	for device in Input.get_connected_joypads():
		if Input.is_joy_known(device):
			mapped.append(device)
	active_pad = choose_pad(active_pad, mapped)
	var pad := Command.new()
	if active_pad >= 0:
		pad.throttle = normalize_trigger(Input.get_joy_axis(active_pad, JOY_AXIS_TRIGGER_RIGHT))
		pad.brake = normalize_trigger(Input.get_joy_axis(active_pad, JOY_AXIS_TRIGGER_LEFT))
		pad.steer = normalize_axis(Input.get_joy_axis(active_pad, JOY_AXIS_LEFT_X), STEER_DEADZONE)
		var dpad := float(Input.is_joy_button_pressed(active_pad, JOY_BUTTON_DPAD_RIGHT)) - float(Input.is_joy_button_pressed(active_pad, JOY_BUTTON_DPAD_LEFT))
		if not is_zero_approx(dpad):
			pad.steer = dpad
		pad.handbrake = Input.is_joy_button_pressed(active_pad, JOY_BUTTON_A)
		pad.reset = Input.is_joy_button_pressed(active_pad, JOY_BUTTON_START)
	var throttle := pressed(KEY_W) or pressed(KEY_UP)
	var brake := pressed(KEY_S) or pressed(KEY_DOWN)
	var steer := float(pressed(KEY_D) or pressed(KEY_RIGHT)) - float(pressed(KEY_A) or pressed(KEY_LEFT))
	return merge(throttle, brake, steer, pressed(KEY_SPACE), pressed(KEY_R), pad)

func pressed(key: Key) -> bool:
	return Input.is_physical_key_pressed(key)
