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
	if failures == 0:
		print("PASS: race input tests")
	quit(0 if failures == 0 else 1)
