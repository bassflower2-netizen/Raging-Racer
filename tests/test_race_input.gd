extends SceneTree
const RaceInput = preload("res://scripts/race_input.gd")
const ArcadeDrive = preload("res://scripts/arcade_drive.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	check(is_zero_approx(RaceInput.normalize_axis(0.17, 0.18)), "positive stick noise")
	check(is_zero_approx(RaceInput.normalize_axis(-0.18, 0.18)), "negative deadzone edge")
	check(is_equal_approx(RaceInput.normalize_axis(0.59, 0.18), 0.5), "positive proportional axis")
	check(is_equal_approx(RaceInput.normalize_axis(-0.59, 0.18), -0.5), "negative proportional axis")
	check(is_equal_approx(RaceInput.normalize_axis(2.0, 0.18), 1.0), "axis clamping")
	check(is_zero_approx(RaceInput.normalize_trigger(-1.0)), "negative trigger ignored")
	check(is_zero_approx(RaceInput.normalize_trigger(0.07)), "trigger noise")
	check(is_equal_approx(RaceInput.normalize_trigger(0.54), 0.5), "partial trigger")
	check(is_equal_approx(RaceInput.normalize_trigger(1.0), 1.0), "full trigger")
	var devices: Array[int] = [8, 2, 5]
	check(RaceInput.choose_pad(-1, devices) == 2, "deterministic first pad")
	check(RaceInput.choose_pad(5, devices) == 5, "retain connected pad")
	devices.erase(5)
	check(RaceInput.choose_pad(5, devices) == 2, "reselect after disconnect")
	devices.clear()
	check(RaceInput.choose_pad(2, devices) == -1, "no pad")
	var pad := RaceInput.Command.new()
	pad.throttle = 0.5
	pad.brake = 0.25
	pad.steer = -0.4
	pad.handbrake = true
	var command := RaceInput.merge(false, false, 0.0, false, false, pad)
	check(is_equal_approx(command.throttle, 0.5) and is_equal_approx(command.brake, 0.25), "analog triggers preserved")
	check(is_equal_approx(command.steer, -0.4) and command.handbrake, "analog steer and drift")
	command = RaceInput.merge(true, false, 1.0, false, true, pad)
	check(command.throttle == 1.0 and command.steer == 1.0 and command.reset, "keyboard override")
	pad.reset = true
	command = RaceInput.merge(false, true, 0.0, false, false, pad)
	check(command.brake == 1.0 and command.reset, "mixed device brake and reset")
	command = RaceInput.merge(false, false, 0.0, false, false, RaceInput.Command.new())
	check(command.throttle == 0.0 and command.brake == 0.0 and command.steer == 0.0 and not command.handbrake and not command.reset, "neutral disconnected pad")
	var partial := ArcadeDrive.new()
	var full := ArcadeDrive.new()
	for i in range(240):
		partial.step(1.0 / 60.0, RaceInput.normalize_trigger(0.54), 0.0, 0.0, false, true)
		full.step(1.0 / 60.0, 1.0, 0.0, 0.0, false, true)
	check(is_equal_approx(partial.velocity.length(), ArcadeDrive.ROAD_SPEED * 0.5), "partial trigger changes speed target")
	check(full.velocity.length() > partial.velocity.length(), "full trigger drives faster")
	check(RaceInput.eligible(false, "Xbox Wireless Controller"), "unknown Xbox is eligible")
	check(RaceInput.eligible(false, "XInput Gamepad"), "unknown XInput is eligible")
	check(not RaceInput.eligible(false, "Generic joystick"), "unknown generic diagnostic only")
	check(RaceInput.eligible(true, "Generic joystick"), "mapped generic is eligible")
	var candidates: Array[int] = [1, 4]
	var active: Array[int] = [4]
	check(RaceInput.select_active(1, candidates, active) == 4, "activity overrides idle device")
	active.append(1)
	check(RaceInput.select_active(1, candidates, active) == 1, "retain active current device")
	active.clear()
	check(RaceInput.select_active(4, candidates, active) == 4, "retain idle current device")
	candidates.clear()
	check(RaceInput.select_active(4, candidates, active) == -1, "no candidate")
	var decoded := RaceInput.decode_pad(0.59, 0.54, 0.0, false, false, false, false, false, false)
	check(is_equal_approx(decoded.steer, 0.5) and is_equal_approx(decoded.throttle, 0.5), "analog decode")
	check(RaceInput.has_activity(decoded), "analog activity")
	decoded = RaceInput.decode_pad(0.0, 0.0, 0.0, true, false, true, true, true, true)
	check(decoded.steer == -1.0 and decoded.throttle == 1.0 and decoded.brake == 1.0 and decoded.handbrake and decoded.reset, "button fallback decode")
	check(not RaceInput.has_activity(RaceInput.Command.new()), "neutral no activity")
	var adapter := RaceInput.new()
	var event := InputEventJoypadMotion.new()
	event.device = 4
	event.axis = JOY_AXIS_LEFT_X
	event.axis_value = 0.5
	adapter.note_event(event)
	check(adapter.last_event.contains("device 4") and adapter.last_event.contains("0.50"), "raw event diagnostic")
	var firing_pad := RaceInput.Command.new()
	firing_pad.fire = true
	check(RaceInput.has_activity(firing_pad), "firing pad is active")
	check(RaceInput.merge(false, false, 0.0, false, false, firing_pad).fire, "pad fire merged")
	check(RaceInput.merge(false, false, 0.0, false, false, RaceInput.Command.new(), true).fire, "keyboard fire merged")
	check(not RaceInput.merge(false, false, 0.0, false, false, RaceInput.Command.new()).fire, "neutral command does not fire")
	if failures == 0:
		print("PASS: race input tests")
	quit(0 if failures == 0 else 1)
