extends Node
## Owns one menu OR one race instance. Deferred transitions avoid deleting an input handler during its event.
const CareerMenu = preload("res://scripts/career_menu.gd")
const Rules = preload("res://scripts/career_rules.gd")
const Save = preload("res://scripts/career_save.gd")
const Menu = preload("res://scripts/selection_menu.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const Soundtrack = preload("res://scripts/soundtrack.gd")
var career_menu: CareerMenu
var start_in_development: bool = false
var career_path: String = Save.DEFAULT_PATH
var career_race: bool = false
var career_driver_id: String = "D01"
var career_vehicle_id: String = "V01"
var career_world_id: String = "P01"
var menu: Menu
var race: Race
var driver_id: String = "D01"
var vehicle_id: String = "V01"
var world_id: String = "P01"
var transition_pending: bool = false
var music_folder_override: String = ""
var music: Soundtrack

func _ready() -> void:
	get_tree().auto_accept_quit = false
	music = Soundtrack.new()
	music.folder = music_folder_override
	add_child(music)
	music.track_changed.connect(update_music_status)
	if start_in_development:
		show_menu()
	else:
		show_career_menu()

func update_music_status() -> void:
	if is_instance_valid(menu) and is_instance_valid(music):
		menu.music_status.text = music.status_text()

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_BACK and is_instance_valid(menu) and not transition_pending:
		get_viewport().set_input_as_handled()
		transition_pending = true
		call_deferred("show_career_menu")
		return
	if not is_instance_valid(music) or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F6:
		get_viewport().set_input_as_handled()
		music.play_next()
	elif event.keycode == KEY_F8 and is_instance_valid(menu) and not transition_pending:
		get_viewport().set_input_as_handled()
		transition_pending = true
		call_deferred("show_career_menu")
	elif event.keycode == KEY_F7:
		get_viewport().set_input_as_handled()
		music.set_muted(not music.muted)

func show_career_menu() -> void:
	var returning := career_race
	if is_instance_valid(race):
		if not race.can_leave_race():
			transition_pending = false
			return
		remove_child(race)
		race.queue_free()
		race = null
	if is_instance_valid(menu):
		remove_child(menu)
		menu.queue_free()
		menu = null
	career_race = false
	career_menu = CareerMenu.new()
	career_menu.access.path = career_path
	career_menu.race_requested.connect(request_career_race)
	career_menu.development_requested.connect(request_development_menu)
	add_child(career_menu)
	if returning:
		career_menu.resume()
		if career_menu.active:
			career_menu.restore_selection(career_driver_id, career_vehicle_id, career_world_id)
	transition_pending = false

func request_development_menu() -> void:
	if transition_pending or not is_instance_valid(career_menu):
		return
	transition_pending = true
	call_deferred("show_menu")

func request_career_race(world: String, driver: String, vehicle: String) -> void:
	if transition_pending or not is_instance_valid(career_menu):
		return
	transition_pending = true
	call_deferred("start_career_race", world, driver, vehicle)

func start_career_race(world: String, driver: String, vehicle: String) -> void:
	if not is_instance_valid(career_menu):
		transition_pending = false
		return
	if not career_menu.access.remember_selection(driver, vehicle, world):
		transition_pending = false
		career_menu.status_label.text = "Karrierestart abgelehnt: Auswahl konnte nicht gespeichert werden."
		return
	var next_race: Race = RaceScene.instantiate() as Race
	if not next_race.configure_career(vehicle, world, driver, career_menu.access.progress, career_path):
		next_race.free()
		transition_pending = false
		career_menu.status_label.text = "Karrierestart abgelehnt."
		return
	career_driver_id = driver
	career_vehicle_id = vehicle
	career_world_id = world
	remove_child(career_menu)
	career_menu.queue_free()
	career_menu = null
	career_race = true
	race = next_race
	race.return_to_selection.connect(request_menu)
	add_child(race)
	transition_pending = false

func show_menu() -> void:
	if is_instance_valid(career_menu):
		remove_child(career_menu)
		career_menu.queue_free()
		career_menu = null
	career_race = false
	if is_instance_valid(race):
		if not race.can_leave_race():
			transition_pending = false
			return
		remove_child(race)
		race.queue_free()
		race = null
	menu = Menu.new()
	menu.select_pair(vehicle_id, world_id)
	menu.select_driver(driver_id)
	menu.launch_requested.connect(request_race)
	add_child(menu)
	update_music_status()
	transition_pending = false

func request_race(v: String, w: String, d: String) -> void:
	if transition_pending or not is_instance_valid(menu):
		return
	transition_pending = true
	call_deferred("start_race", v, w, d)

func start_race(v: String, w: String, d: String) -> void:
	var next_race: Race = RaceScene.instantiate() as Race
	if not next_race.configure_selection(v, w, d):
		next_race.free()
		transition_pending = false
		if is_instance_valid(menu):
			menu.launch_failed("Rennstart fehlgeschlagen. Bitte Auswahl erneut bestätigen.")
		return
	vehicle_id = v
	world_id = w
	driver_id = d
	remove_child(menu)
	menu.queue_free()
	menu = null
	race = next_race
	race.return_to_selection.connect(request_menu)
	add_child(race)
	transition_pending = false

func request_menu() -> void:
	if transition_pending or not is_instance_valid(race) or not race.can_leave_race():
		return
	transition_pending = true
	call_deferred("show_career_menu" if career_race else "show_menu")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		request_quit()

func request_quit() -> bool:
	if is_instance_valid(race) and not race.can_leave_race():
		return false
	get_tree().quit()
	return true
