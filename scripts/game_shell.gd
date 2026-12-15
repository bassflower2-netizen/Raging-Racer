extends Node
## Owns one menu OR one race instance. Deferred transitions avoid deleting an input handler during its event.
const Menu = preload("res://scripts/selection_menu.gd")
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
var menu: Menu
var race: Race
var driver_id: String = "D01"
var vehicle_id: String = "V01"
var world_id: String = "P01"
var transition_pending: bool = false

func _ready() -> void:
	show_menu()

func show_menu() -> void:
	if is_instance_valid(race):
		remove_child(race)
		race.queue_free()
		race = null
	menu = Menu.new()
	menu.select_pair(vehicle_id, world_id)
	menu.select_driver(driver_id)
	menu.launch_requested.connect(request_race)
	add_child(menu)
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
	if transition_pending or not is_instance_valid(race):
		return
	transition_pending = true
	call_deferred("show_menu")
