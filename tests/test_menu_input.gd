extends SceneTree
const Shell = preload("res://scripts/game_shell.gd")
const ShellScene = preload("res://scenes/game_shell.tscn")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func pad(button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 0
	event.button_index = button
	event.pressed = true
	root.push_input(event, true)
	var release := event.duplicate() as InputEventJoypadButton
	release.pressed = false
	root.push_input(release, true)

func stick(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = 0
	event.axis = axis
	event.axis_value = value
	root.push_input(event, true)

func click_at(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	root.push_input(motion, true)
	var click := InputEventMouseButton.new()
	click.position = point
	click.global_position = point
	click.button_index = MOUSE_BUTTON_LEFT
	click.button_mask = MOUSE_BUTTON_MASK_LEFT
	click.pressed = true
	root.push_input(click, true)
	var release := click.duplicate() as InputEventMouseButton
	release.button_mask = 0
	release.pressed = false
	root.push_input(release, true)

func run_tests() -> void:
	var shell: Shell = ShellScene.instantiate() as Shell
	root.add_child(shell)
	await process_frame
	await process_frame
	var visible := root.get_visible_rect()
	var start_rect := shell.menu.launch_button.get_global_rect()
	check(visible.encloses(start_rect) and start_rect.size.y >= 48.0, "start button fully inside viewport")
	check(start_rect.end.y < shell.menu.details.get_global_rect().position.y, "start above details")
	check(root.gui_get_focus_owner() == shell.menu.driver_picker, "initial controller focus")
	pad(JOY_BUTTON_DPAD_DOWN)
	check(shell.menu.driver_id == "D02", "controller changes driver")
	pad(JOY_BUTTON_A)
	check(root.gui_get_focus_owner() == shell.menu.vehicle_picker, "A advances to vehicle")
	pad(JOY_BUTTON_DPAD_UP)
	check(shell.menu.vehicle_id == "V12", "controller wraps vehicle")
	pad(JOY_BUTTON_DPAD_RIGHT)
	check(root.gui_get_focus_owner() == shell.menu.world_picker, "controller moves to world")
	stick(JOY_AXIS_LEFT_Y, 0.8)
	stick(JOY_AXIS_LEFT_Y, 0.9)
	check(shell.menu.world_id == "P02", "held stick changes world once")
	stick(JOY_AXIS_LEFT_Y, 0.0)
	stick(JOY_AXIS_LEFT_Y, 0.8)
	stick(JOY_AXIS_LEFT_Y, 0.0)
	check(shell.menu.world_id == "P03", "stick rearmed")
	pad(JOY_BUTTON_A)
	check(root.gui_get_focus_owner() == shell.menu.launch_button, "A advances to start")
	pad(JOY_BUTTON_A)
	await process_frame
	await process_frame
	check(is_instance_valid(shell.race) and not is_instance_valid(shell.menu), "controller A actually starts race")
	if not is_instance_valid(shell.race):
		shell.queue_free()
		quit(1)
		return
	shell.race.set_physics_process(false)
	check(shell.race.selected_driver_id == "D02" and shell.race.selected_vehicle_id == "V12" and shell.race.selected_world_id == "P03", "controller choices reach race")
	pad(JOY_BUTTON_BACK)
	await process_frame
	await process_frame
	check(is_instance_valid(shell.menu), "controller View returns")
	if not is_instance_valid(shell.menu):
		shell.queue_free()
		quit(1)
		return
	check(shell.menu.driver_id == "D02" and shell.menu.vehicle_id == "V12" and shell.menu.world_id == "P03", "choices persist")
	pad(JOY_BUTTON_START)
	await process_frame
	await process_frame
	check(is_instance_valid(shell.race), "Start launches from picker")
	if not is_instance_valid(shell.race):
		shell.queue_free()
		quit(1)
		return
	shell.race.set_physics_process(false)
	pad(JOY_BUTTON_BACK)
	await process_frame
	await process_frame
	await process_frame
	if not is_instance_valid(shell.menu):
		check(false, "second controller return")
		shell.queue_free()
		quit(1)
		return
	click_at(shell.menu.launch_button.get_global_rect().get_center())
	await process_frame
	await process_frame
	check(is_instance_valid(shell.race), "actual mouse click starts race")
	if is_instance_valid(shell.race):
		shell.race.set_physics_process(false)
		pad(JOY_BUTTON_BACK)
		await process_frame
		await process_frame
		if is_instance_valid(shell.menu):
			var key := InputEventKey.new()
			key.keycode = KEY_F5
			key.pressed = true
			root.push_input(key, true)
			await process_frame
			await process_frame
			check(is_instance_valid(shell.race), "F5 starts from menu")
		else:
			check(false, "third return")
	shell.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: real menu input tests")
	quit(0 if failures == 0 else 1)
