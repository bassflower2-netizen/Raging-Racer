extends SceneTree
const Shell = preload("res://scripts/game_shell.gd")
const ShellScene = preload("res://scenes/game_shell.tscn")
const Menu = preload("res://scripts/selection_menu.gd")
const RaceDirector = preload("res://scripts/race_director.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var shell: Shell = ShellScene.instantiate() as Shell
	root.add_child(shell)
	check(shell.menu.vehicle_picker.item_count == 12 and shell.menu.world_picker.item_count == 12, "all catalog entries selectable")
	check(shell.menu.select_pair("V05", "P05"), "select valid pair")
	check(shell.menu.fit_label.text.contains("Heimatwelt") and shell.menu.details.text.contains("Hydro-Dart"), "selected catalog details")
	check(shell.menu.select_pair("V12", "P03"), "select disadvantage")
	check(shell.menu.fit_label.text.contains("Nachteil"), "disadvantage displayed")
	check(shell.menu.select_pair("V02", "P09"), "select unknown fit")
	check(shell.menu.fit_label.text.contains("nicht bewertet"), "unassessed displayed")
	check(not shell.menu.select_pair("bad", "P01") and shell.menu.vehicle_id == "V02", "invalid pair does not mutate selection")
	shell.menu.vehicle_picker.select(5)
	shell.menu.vehicle_picker.item_selected.emit(5)
	shell.menu.world_picker.select(5)
	shell.menu.world_picker.item_selected.emit(5)
	check(shell.menu.vehicle_id == "V06" and shell.menu.world_id == "P06", "picker signals update selection")
	shell.menu.launch_button.pressed.emit()
	shell.menu.request_launch()
	await process_frame
	await process_frame
	check(is_instance_valid(shell.race) and not is_instance_valid(shell.menu), "one race replaces menu")
	if not is_instance_valid(shell.race):
		shell.queue_free()
		quit(1)
		return
	shell.race.set_physics_process(false)
	check(shell.race.selected_vehicle_id == "V06" and shell.race.selected_world_id == "P06", "selection reaches race")
	check(shell.race.track.size() == 80 and shell.race.rivals.size() == 3, "neutral fixture remains intact")
	check(shell.race.hud.text.contains("Gale-Phantom") and shell.race.hud.text.contains("neutral test physics"), "HUD identifies selection as prototype")
	check(not shell.race.configure_selection("V01", "P01"), "no live race selection mutation")
	shell.race.reset_player()
	check(shell.race.selected_vehicle_id == "V06" and shell.race.director.phase == RaceDirector.Phase.COUNTDOWN, "reset retains selection")
	var back := InputEventKey.new()
	back.keycode = KEY_ESCAPE
	back.pressed = true
	shell.race._input(back)
	await process_frame
	await process_frame
	check(is_instance_valid(shell.menu) and not is_instance_valid(shell.race), "escape returns to menu")
	if is_instance_valid(shell.menu):
		check(shell.menu.vehicle_id == "V06" and shell.menu.world_id == "P06", "return retains selection")
		shell.menu.select_pair("V01", "P10")
		shell.menu.request_launch()
		await process_frame
		await process_frame
		check(is_instance_valid(shell.race) and shell.race.selected_world_id == "P10", "second race can launch")
		if is_instance_valid(shell.race):
			check(shell.race.experimental_handling and shell.race.hud.text.contains("gravel test profile"), "supported menu choice activates profile")
	shell.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: selection menu tests")
	quit(0 if failures == 0 else 1)
