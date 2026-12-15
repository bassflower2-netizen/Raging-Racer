extends Control
## Separate career entry and restricted race selection; development menu remains independent.
const Access = preload("res://scripts/career_access.gd")
const Rules = preload("res://scripts/career_rules.gd")
const Catalog = preload("res://scripts/content_catalog.gd")
const Drivers = preload("res://scripts/driver_catalog.gd")
signal race_requested(world: String, driver: String)
signal development_requested
var access := Access.new()
var status_label: Label
var new_button: Button
var continue_button: Button
var recover_button: Button
var development_button: Button
var launch_button: Button
var driver_picker: OptionButton
var world_picker: OptionButton
var active: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("101a27")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 32)
	var column := VBoxContainer.new()
	margin.add_child(column)
	column.add_theme_constant_override("separation", 12)
	var title := Label.new()
	title.text = "RAGING RACER / KARRIERE"
	title.add_theme_font_size_override("font_size", 32)
	column.add_child(title)
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status_label)
	new_button = add_action(column, "Neue Karriere", begin_new)
	continue_button = add_action(column, "Karriere fortsetzen", resume)
	recover_button = add_action(column, "Sicherung wiederherstellen", recover)
	driver_picker = OptionButton.new()
	column.add_child(driver_picker)
	for driver: Dictionary in Drivers.drivers():
		driver_picker.add_item(driver["name"])
		driver_picker.set_item_metadata(driver_picker.item_count - 1, driver["id"])
	world_picker = OptionButton.new()
	column.add_child(world_picker)
	launch_button = add_action(column, "Karriererennen starten", launch)
	development_button = add_action(column, "Freies Entwicklungsmenü", func(): development_requested.emit())
	refresh()

func add_action(parent: VBoxContainer, title: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size.y = 42
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func refresh() -> void:
	var state := access.inspect()
	new_button.disabled = state != Access.Status.MISSING
	continue_button.disabled = state != Access.Status.READY
	recover_button.disabled = state != Access.Status.RECOVERABLE
	driver_picker.visible = active
	world_picker.visible = active
	launch_button.visible = active
	if not active:
		status_label.text = ["Keine Karriere vorhanden.", "Spielstand bereit.", "Sicherung verfügbar. Wiederherstellung kann Fortschritt zurücksetzen.", "Spielstand blockiert. Dateien bleiben erhalten."][state]
		if not new_button.disabled:
			new_button.grab_focus()
		elif not continue_button.disabled:
			continue_button.grab_focus()
		elif not recover_button.disabled:
			recover_button.grab_focus()
		else:
			development_button.grab_focus()
		return
	status_label.text = "Testkarriere | Starterfahrzeug V01 | Credits: %d | P01: %d/50 Punkte" % [access.progress.total_credits(), access.progress.points_for("P01")]
	world_picker.clear()
	for id in Rules.unlocked_worlds(access.progress):
		world_picker.add_item(Catalog.world(id)["name"])
		world_picker.set_item_metadata(world_picker.item_count - 1, id)
	launch_button.disabled = driver_picker.item_count == 0 or world_picker.item_count == 0
	launch_button.grab_focus()

func begin_new() -> void:
	finish_entry(access.create_career())

func resume() -> void:
	finish_entry(access.continue_career())

func recover() -> void:
	finish_entry(access.recover_career())

func finish_entry(success: bool) -> void:
	active = success
	var error := access.last_error
	refresh()
	if not success:
		status_label.text += " Fehler: %d" % error

func launch() -> void:
	if not active or driver_picker.selected < 0 or world_picker.selected < 0:
		return
	var driver: String = driver_picker.get_item_metadata(driver_picker.selected)
	var world: String = world_picker.get_item_metadata(world_picker.selected)
	if Rules.can_start(access.progress, driver, Rules.START_VEHICLE, world):
		race_requested.emit(world, driver)
