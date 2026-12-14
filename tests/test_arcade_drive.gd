extends SceneTree
const ArcadeDrive = preload("res://scripts/arcade_drive.gd")
const DT: float = 1.0 / 60.0
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	var drive := ArcadeDrive.new()
	var displacement := drive.step(DT, 0.0, 0.0, 1.0, false, true)
	check(displacement == Vector2.ZERO and is_zero_approx(drive.heading), "no stationary steering")
	for i in range(240):
		drive.step(DT, 1.0, 0.0, 0.0, false, true)
	check(is_equal_approx(drive.velocity.length(), ArcadeDrive.ROAD_SPEED), "road speed cap")
	check(drive.velocity.dot(drive.forward()) > 0.0, "forward acceleration")
	drive.step(DT, 1.0, 1.0, 0.0, false, true)
	check(drive.velocity.length() < ArcadeDrive.ROAD_SPEED, "brake priority")
	drive.reset()
	drive.velocity = Vector2(0, 0.1)
	drive.step(DT, 0.0, 1.0, 0.0, false, true)
	check(is_zero_approx(drive.velocity.length()), "brake to zero before reverse")
	for i in range(120):
		drive.step(DT, 0.0, 1.0, 0.0, false, true)
	check(is_equal_approx(drive.velocity.dot(drive.forward()), -ArcadeDrive.REVERSE_SPEED), "reverse cap")
	drive.step(DT, 0.0, 1.0, 1.0, false, true)
	check(drive.heading > 0.0, "reverse steering sign")
	drive.reset()
	drive.velocity = Vector2(0, ArcadeDrive.ROAD_SPEED)
	for i in range(240):
		drive.step(DT, 1.0, 0.0, 0.0, false, false)
	check(is_equal_approx(drive.velocity.length(), ArcadeDrive.DIRT_SPEED), "dirt speed cap")
	drive.step(DT, 0.0, 0.0, 0.0, false, false)
	check(drive.velocity.length() < ArcadeDrive.DIRT_SPEED, "coasting")
	var grip_drive := ArcadeDrive.new()
	var drift_drive := ArcadeDrive.new()
	grip_drive.velocity = Vector2(5, 15)
	drift_drive.velocity = grip_drive.velocity
	grip_drive.step(DT, 0.0, 0.0, 0.0, false, true)
	drift_drive.step(DT, 0.0, 0.0, 0.0, true, true)
	check(absf(drift_drive.velocity.x) > absf(grip_drive.velocity.x), "handbrake retains lateral slide")
	check(drift_drive.velocity.y < grip_drive.velocity.y, "handbrake slows forward motion")
	drive.reset(0.6)
	check(drive.velocity == Vector2.ZERO and is_equal_approx(drive.heading, 0.6), "reset clears motion")
	check(drive.step(0.0, 1.0, 0.0, 1.0, false, true) == Vector2.ZERO, "zero delta")
	if failures == 0:
		print("PASS: arcade drive tests")
	quit(0 if failures == 0 else 1)
