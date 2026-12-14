extends Control
const Catalog = preload("res://scripts/content_catalog.gd")
const DriveProfiles = preload("res://scripts/drive_profiles.gd")
signal launch_requested(vehicle_id: String, world_id: String)
var vehicle_picker: OptionButton
var world_picker: OptionButton
var details: RichTextLabel
var fit_label: Label
var launch_button: Button
var vehicle_id: String = "V01"
var world_id: String = "P01"
var launch_pending: bool = false

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("101a27")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var margins := MarginContainer.new()
	add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]:
		margins.add_theme_constant_override("margin_" + edge, 32)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margins.add_child(column)
	var heading := Label.new()
	heading.text = "RAGING RACER  /  GARAGE & WORLDS"
	heading.add_theme_font_size_override("font_size", 32)
	column.add_child(heading)
	var subtitle := Label.new()
	subtitle.text = "12 Fahrzeuge • 12 Welten | Entwicklungsmenü 0.0.17"
	column.add_child(subtitle)
	var fields := HBoxContainer.new()
	fields.add_theme_constant_override("separation", 20)
	column.add_child(fields)
	vehicle_picker = add_picker(fields, "FAHRZEUG", Catalog.vehicles())
	world_picker = add_picker(fields, "PLANET", Catalog.worlds())
	vehicle_picker.item_selected.connect(_on_vehicle)
	world_picker.item_selected.connect(_on_world)
	fit_label = Label.new()
	fit_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fit_label.add_theme_font_size_override("font_size", 19)
	column.add_child(fit_label)
	details = RichTextLabel.new()
	details.bbcode_enabled = false
	details.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details.focus_mode = Control.FOCUS_ALL
	details.custom_minimum_size = Vector2(0, 170)
	details.add_theme_font_size_override("normal_font_size", 19)
	column.add_child(details)
	var warning := Label.new()
	warning.text = "Erste Sand-/Schotter-Fahrprofile für Dune-Viper, Canyon-Wraith und Neon-Bastion. Andere Kombinationen: neutrale Physik. Immer dieselbe Teststrecke und Platzhaltermodelle."
	warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning.modulate = Color("ffce79")
	column.add_child(warning)
	launch_button = Button.new()
	launch_button.text = "TESTLAUF STARTEN"
	launch_button.custom_minimum_size.y = 48
	launch_button.pressed.connect(request_launch)
	column.add_child(launch_button)
	var help := Label.new()
	help.text = "Maus / Tab / Pfeiltasten / Enter • Controller: Steuerkreuz / A • Im Rennen Esc / View zurück"
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(help)
	select_pair(vehicle_id, world_id)
	vehicle_picker.grab_focus()

func add_picker(parent: HBoxContainer, title: String, entries: Array) -> OptionButton:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(col)
	var label := Label.new()
	label.text = title
	col.add_child(label)
	var picker := OptionButton.new()
	picker.custom_minimum_size.y = 44
	col.add_child(picker)
	for entry: Dictionary in entries:
		picker.add_item(entry["name"])
		picker.set_item_metadata(picker.item_count - 1, entry["id"])
	return picker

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
		details.text += "\n\nTESTMODUS: Neutrale Fahrphysik."
		launch_button.text = "NEUTRALEN TESTLAUF STARTEN"
	else:
		details.text += "\n\nAKTIVES PROTOTYP-FAHRPROFIL\nMasse: %.0f kg | Tempo-Obergrenze: %.1f km/h | Beschleunigung: %.1f m/s² | Grip: %.2f" % [p["mass"], p["speed"] * 3.6, p["accel"], p["grip"]]
		launch_button.text = "FAHRPROFIL-TEST STARTEN"
	details.scroll_to_line(0)

func request_launch() -> void:
	if launch_pending or Catalog.assess(vehicle_id, world_id).is_empty():
		return
	launch_pending = true
	launch_button.disabled = true
	launch_requested.emit(vehicle_id, world_id)
