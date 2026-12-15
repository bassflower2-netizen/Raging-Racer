extends Control
const Catalog = preload("res://scripts/content_catalog.gd")
const DriveProfiles = preload("res://scripts/drive_profiles.gd")
const Drivers = preload("res://scripts/driver_catalog.gd")
const DriverProfiles = preload("res://scripts/driver_profiles.gd")
signal launch_requested(vehicle_id: String, world_id: String, driver_id: String)
var driver_picker: OptionButton
var driver_summary: Label
var vehicle_picker: OptionButton
var world_picker: OptionButton
var details: RichTextLabel
var fit_label: Label
var launch_button: Button
var driver_id: String = "D01"
var vehicle_id: String = "V01"
var world_id: String = "P01"
var launch_pending: bool = false
var menu_controls: Array[Control] = []
var stick_latches: Dictionary = {}
var status_label: Label
var music_status: Label
var diagnostic_label: Label
var last_pad_event: String = "keines"
var last_field: int = 0
var previous_buttons: Array[Button] = []
var next_buttons: Array[Button] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("101a27")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var margins := MarginContainer.new()
	add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]:
		margins.add_theme_constant_override("margin_" + edge, 20)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margins.add_child(column)
	var heading := Label.new()
	heading.text = "RAGING RACER  /  GARAGE & WORLDS"
	heading.add_theme_font_size_override("font_size", 32)
	column.add_child(heading)
	var subtitle := Label.new()
	subtitle.text = "12 Fahrer • 12 Fahrzeuge • 12 Welten | Entwicklungsmenü 0.0.60 | F8 / View: Karriere"
	column.add_child(subtitle)
	var fields := HBoxContainer.new()
	fields.add_theme_constant_override("separation", 20)
	column.add_child(fields)
	driver_picker = add_picker(fields, "FAHRER", Drivers.drivers())
	driver_picker.item_selected.connect(_on_driver)
	vehicle_picker = add_picker(fields, "FAHRZEUG", Catalog.vehicles())
	world_picker = add_picker(fields, "PLANET", Catalog.worlds())
	vehicle_picker.item_selected.connect(_on_vehicle)
	world_picker.item_selected.connect(_on_world)
	# Primary action stays above scrolling details and explanatory copy.
	launch_button = Button.new()
	launch_button.text = "RENNEN STARTEN"
	launch_button.custom_minimum_size.y = 48
	launch_button.pressed.connect(request_launch)
	column.add_child(launch_button)
	var help := Label.new()
	help.text = "Pad: links/rechts Feld • hoch/runter Auswahl • A weiter/bestätigen • Start Rennen | Maus / Tab / Enter • F5 Rennen • F2 Diagnose"
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(help)
	status_label = Label.new()
	status_label.text = "Wähle Fahrer, Fahrzeug und Planet."
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status_label)
	music_status = Label.new()
	music_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	music_status.text = "Musik: Music-Ordner neben der EXE (MP3)"
	column.add_child(music_status)
	diagnostic_label = Label.new()
	diagnostic_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	diagnostic_label.hide()
	column.add_child(diagnostic_label)
	menu_controls.assign([driver_picker, vehicle_picker, world_picker, launch_button])
	for i in range(menu_controls.size()):
		var control := menu_controls[i]
		var previous := menu_controls[posmod(i - 1, menu_controls.size())]
		var next := menu_controls[posmod(i + 1, menu_controls.size())]
		control.focus_previous = control.get_path_to(previous)
		control.focus_next = control.get_path_to(next)
		control.focus_entered.connect(_on_field_focus.bind(i))
	fit_label = Label.new()
	fit_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fit_label.add_theme_font_size_override("font_size", 19)
	column.add_child(fit_label)
	driver_summary = Label.new()
	driver_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(driver_summary)
	details = RichTextLabel.new()
	details.bbcode_enabled = false
	details.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details.focus_mode = Control.FOCUS_NONE
	details.custom_minimum_size = Vector2(0, 48)
	details.add_theme_font_size_override("normal_font_size", 19)
	column.add_child(details)
	var warning := Label.new()
	warning.text = "Prototyp: 12 Weltmechaniken, 5 individuelle Waffen, 7 Waffenplatzhalter. Gemeinsame Teststrecke und Platzhaltermodelle. Esc / View im Rennen: zurück."
	warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning.modulate = Color("ffce79")
	column.add_child(warning)
	if not select_driver(driver_id):
		driver_summary.text = "Fahrerkatalog fehlt oder ist ungültig."
		launch_button.disabled = true
		return
	select_pair(vehicle_id, world_id)
	driver_picker.grab_focus()

func add_picker(parent: HBoxContainer, title: String, entries: Array) -> OptionButton:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(col)
	var label := Label.new()
	label.text = title
	col.add_child(label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	col.add_child(row)
	var previous := Button.new()
	previous.text = "‹"
	previous.tooltip_text = title + ": vorherige Auswahl"
	previous.custom_minimum_size = Vector2(32, 44)
	previous.focus_mode = Control.FOCUS_NONE
	row.add_child(previous)
	var picker := OptionButton.new()
	picker.custom_minimum_size.y = 44
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(picker)
	var next := Button.new()
	next.text = "›"
	next.tooltip_text = title + ": nächste Auswahl"
	next.custom_minimum_size = Vector2(32, 44)
	next.focus_mode = Control.FOCUS_NONE
	row.add_child(next)
	previous_buttons.append(previous)
	next_buttons.append(next)
	previous.pressed.connect(cycle_picker.bind(picker, -1))
	next.pressed.connect(cycle_picker.bind(picker, 1))
	for entry: Dictionary in entries:
		picker.add_item(entry["name"])
		picker.set_item_metadata(picker.item_count - 1, entry["id"])
	return picker

func select_driver(id: String) -> bool:
	if Drivers.driver(id).is_empty():
		return false
	driver_id = id
	if is_instance_valid(driver_picker):
		for i in range(driver_picker.item_count):
			if driver_picker.get_item_metadata(i) == id:
				driver_picker.select(i)
				break
		refresh()
	return true

func _on_driver(index: int) -> void:
	select_driver(String(driver_picker.get_item_metadata(index)))

func select_pair(v: String, w: String) -> bool:
	if Catalog.assess(v, w).is_empty():
		return false
	vehicle_id = v
	world_id = w
	if is_instance_valid(vehicle_picker):
		for i in range(vehicle_picker.item_count):
			if vehicle_picker.get_item_metadata(i) == v:
				vehicle_picker.select(i)
				break
		for i in range(world_picker.item_count):
			if world_picker.get_item_metadata(i) == w:
				world_picker.select(i)
				break
		refresh()
	return true

func _on_vehicle(index: int) -> void:
	vehicle_id = String(vehicle_picker.get_item_metadata(index))
	refresh()

func _on_world(index: int) -> void:
	world_id = String(world_picker.get_item_metadata(index))
	refresh()

func refresh() -> void:
	var d := Drivers.driver(driver_id)
	if d.is_empty():
		driver_summary.text = "Fahrerkatalog fehlt oder ist ungültig."
		launch_button.disabled = true
		return
	launch_button.disabled = launch_pending
	driver_summary.text = Drivers.format_bonuses(d) + " (aktiv)"
	var v := Catalog.vehicle(vehicle_id)
	var w := Catalog.world(world_id)
	var home := Catalog.world(v["home"])
	var fit := Catalog.assess(vehicle_id, world_id)
	var message := "Noch nicht bewertet"
	match fit["fit"]:
		"advantage":
			message = "Vorgeschlagener Vorteil"
		"disadvantage":
			message = "Vorgeschlagener Nachteil"
	fit_label.text = "%s • %s%s" % [message, w["environment"], " • Heimatwelt" if fit["home"] else ""]
	details.text = "%s | Heimatwelt: %s\n\nANTRIEB UND BAUWEISE\n%s\n\nOPTIK\n%s\n\nOFFENSIVE\n%s\n\nDEFENSIVE UND HECK\n%s\n\nHEIMATWELT-EIGNUNG\n%s" % [v["name"], home["name"], v["construction"], v["appearance"], v["offense"]["description"], v["defense_and_rear"], v["home_fit"]]
	var p := DriveProfiles.resolve(vehicle_id, world_id)
	if p.is_empty():
		details.text += "\n\nTESTMODUS: Neutrale Fahrphysik als Basis, mit Fahrerboni. Kein spezialisiertes Fahrzeug-/Planetenprofil."
		launch_button.text = "RENNEN STARTEN (NEUTRAL)"
	else:
		details.text += "\n\nAKTIVES PROTOTYP-FAHRPROFIL\nMasse: %.0f kg | Tempo-Obergrenze: %.1f km/h | Beschleunigung: %.1f m/s² | Grip: %.2f" % [p["mass"], p["speed"] * 3.6, p["accel"], p["grip"]]
		launch_button.text = "RENNEN STARTEN"
	var effective := DriverProfiles.driving(p, driver_id)
	var fight := DriverProfiles.combat(driver_id, vehicle_id)
	details.text += "\n\nEFFEKTIVE WERTE MIT FAHRER\nTempo: %.1f km/h | Beschleunigung: %.1f m/s² | Grip: %.2f\nSchild: %d | Waffe: %s | Schaden: %d | Abklingzeit: %.3f s" % [effective["speed"] * 3.6, effective["accel"], effective["grip"], fight["shield"], String(fight.get("weapon_name", "Arc Pulse (Platzhalter)")), fight["damage"], fight["cooldown"]]
	var signature := Catalog.vehicle(d["signature_vehicle"])
	var origin := Catalog.world(d["home_world"])
	details.text = "%s | Signatur: %s | Herkunft: %s\n%s\n\nSTÄRKEN\n%s\n\nSCHWÄCHEN\n%s\n\nFAHRZEUG\n" % [d["name"], signature["name"], origin["name"], d["biography"], d["strengths"], d["weaknesses"]] + details.text
	details.scroll_to_line(0)
	update_diagnostic()

func _on_field_focus(index: int) -> void:
	last_field = index
	update_diagnostic()

func update_diagnostic() -> void:
	if not is_instance_valid(diagnostic_label) or not diagnostic_label.visible:
		return
	var pads: PackedStringArray = []
	for device in Input.get_connected_joypads():
		pads.append("#%d %s" % [device, Input.get_joy_name(device).left(32)])
	diagnostic_label.text = "Pad: %s | Letztes Ereignis: %s\nFeld: %s | Auswahl: %s / %s / %s | Start: %s" % [
		", ".join(pads) if not pads.is_empty() else "kein Gerät erkannt",
		last_pad_event, ["Fahrer", "Fahrzeug", "Planet", "Rennstart"][last_field],
		driver_id, vehicle_id, world_id, "lädt" if launch_pending else "bereit"]

# Raw gamepad events are handled before Godot's default OptionButton navigation.
# No controller popup is needed; mouse/keyboard retain their native dropdowns.
func focused_index() -> int:
	var focus := get_viewport().gui_get_focus_owner()
	var index := menu_controls.find(focus)
	return index if index >= 0 else last_field

func move_field(direction: int) -> void:
	var index := posmod(focused_index() + direction, menu_controls.size())
	menu_controls[index].grab_focus()

func change_value(direction: int) -> void:
	var index := focused_index()
	if index >= 3:
		move_field(direction)
		return
	cycle_picker(menu_controls[index] as OptionButton, direction)

func cycle_picker(picker: OptionButton, direction: int) -> void:
	if launch_pending or picker.item_count == 0:
		return
	var item := posmod(picker.selected + direction, picker.item_count)
	picker.select(item)
	# Programmatic select does not emit item_selected.
	picker.item_selected.emit(item)
	picker.grab_focus()

func confirm_field() -> void:
	if focused_index() == 3:
		request_launch()
	else:
		move_field(1)

func _input(event: InputEvent) -> void:
	if menu_controls.size() != 4:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		get_viewport().set_input_as_handled()
		diagnostic_label.visible = not diagnostic_label.visible
		update_diagnostic()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F5:
		get_viewport().set_input_as_handled()
		request_launch()
		return
	if event is InputEventJoypadButton:
		if event.pressed:
			last_pad_event = "#%d Taste %d" % [event.device, event.button_index]
			update_diagnostic()
		if event.button_index not in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_A, JOY_BUTTON_START]:
			return
		get_viewport().set_input_as_handled()
		if not event.pressed or launch_pending:
			return
		match event.button_index:
			JOY_BUTTON_DPAD_LEFT: move_field(-1)
			JOY_BUTTON_DPAD_RIGHT: move_field(1)
			JOY_BUTTON_DPAD_UP: change_value(-1)
			JOY_BUTTON_DPAD_DOWN: change_value(1)
			JOY_BUTTON_A: confirm_field()
			JOY_BUTTON_START: request_launch()
	elif event is InputEventJoypadMotion and event.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		if absf(event.axis_value) >= 0.65:
			last_pad_event = "#%d Achse %d: %.2f" % [event.device, event.axis, event.axis_value]
			update_diagnostic()
		get_viewport().set_input_as_handled()
		if launch_pending:
			return
		# Hysteresis, one step per deliberate stick deflection.
		var key := "%d:%d" % [event.device, event.axis]
		var previous := int(stick_latches.get(key, 0))
		if absf(event.axis_value) <= 0.35:
			stick_latches.erase(key)
			return
		if absf(event.axis_value) < 0.65:
			return
		var direction := 1 if event.axis_value > 0.0 else -1
		if direction == previous:
			return
		stick_latches[key] = direction
		if event.axis == JOY_AXIS_LEFT_X:
			move_field(direction)
		else:
			change_value(direction)

func launch_failed(message: String) -> void:
	launch_pending = false
	launch_button.disabled = false
	status_label.text = message
	launch_button.grab_focus()
	update_diagnostic()

func request_launch() -> void:
	if launch_pending:
		return
	if Catalog.assess(vehicle_id, world_id).is_empty() or Drivers.driver(driver_id).is_empty():
		status_label.text = "Ungültige Auswahl. Bitte Fahrer, Fahrzeug und Planet prüfen."
		return
	launch_pending = true
	launch_button.disabled = true
	status_label.text = "Rennen wird geladen ..."
	update_diagnostic()
	print("Race launch requested: %s / %s / %s" % [driver_id, vehicle_id, world_id])
	launch_requested.emit(vehicle_id, world_id, driver_id)
