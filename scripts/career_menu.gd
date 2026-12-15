extends Control
## Separate career entry and restricted race selection; development menu remains independent.
const Points = preload("res://scripts/career_points.gd")
const Access = preload("res://scripts/career_access.gd")
const Rules = preload("res://scripts/career_rules.gd")
const Catalog = preload("res://scripts/content_catalog.gd")
const Drivers = preload("res://scripts/driver_catalog.gd")
signal race_requested(world: String, driver: String, vehicle: String)
signal development_requested
var access := Access.new()
var status_label: Label
var notice_label: Label
var progress_bar: ProgressBar
var new_button: Button
var continue_button: Button
var recover_button: Button
var development_button: Button
var reload_button: Button
var launch_button: Button
var driver_picker: OptionButton
var world_picker: OptionButton
var vehicle_picker: OptionButton
var buy_button: Button
var dealer_picker: OptionButton
var upgrade_picker: OptionButton
var upgrade_button: Button
const UPGRADE_NAMES: Dictionary = {"engine": "Motor", "traction": "Traktion", "offense": "Offensive", "defense": "Defensive"}
var active: bool = false
var stick_latches: Dictionary = {}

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
	progress_bar = ProgressBar.new()
	progress_bar.max_value = Points.DEFAULT_THRESHOLD
	progress_bar.show_percentage = false
	progress_bar.custom_minimum_size.y = 12
	column.add_child(progress_bar)
	notice_label = Label.new()
	notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(notice_label)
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
	world_picker.item_selected.connect(func(_index: int): refresh_world_status())
	vehicle_picker = OptionButton.new()
	column.add_child(vehicle_picker)
	dealer_picker = OptionButton.new()
	column.add_child(dealer_picker)
	dealer_picker.item_selected.connect(func(_index: int): refresh_dealer())
	buy_button = add_action(column, "Fahrzeug kaufen", buy_offer)
	upgrade_picker = OptionButton.new()
	column.add_child(upgrade_picker)
	for category in UPGRADE_NAMES:
		upgrade_picker.add_item(UPGRADE_NAMES[category])
		upgrade_picker.set_item_metadata(upgrade_picker.item_count - 1, category)
	upgrade_button = add_action(column, "Upgrade kaufen", buy_upgrade)
	vehicle_picker.item_selected.connect(func(_index: int): refresh_upgrade())
	upgrade_picker.item_selected.connect(func(_index: int): refresh_upgrade())
	launch_button = add_action(column, "Karriererennen starten", launch)
	reload_button = add_action(column, "Spielstand neu laden", reload_career)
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
	notice_label.text = ""
	progress_bar.visible = active
	new_button.disabled = active or state != Access.Status.MISSING
	continue_button.disabled = active or state != Access.Status.READY
	recover_button.disabled = active or state != Access.Status.RECOVERABLE
	driver_picker.visible = active
	world_picker.visible = active
	launch_button.visible = active
	vehicle_picker.visible = active
	buy_button.visible = active
	dealer_picker.visible = active
	upgrade_picker.visible = active
	upgrade_button.visible = active
	reload_button.visible = false
	new_button.visible = not active
	continue_button.visible = not active
	recover_button.visible = not active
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
	status_label.text = "Testkarriere | Garage"
	world_picker.clear()
	for id in Rules.unlocked_worlds(access.progress):
		world_picker.add_item(Catalog.world(id)["name"])
		world_picker.set_item_metadata(world_picker.item_count - 1, id)
	vehicle_picker.clear()
	for id in access.progress.owned_vehicles():
		vehicle_picker.add_item(Catalog.vehicle(id)["name"])
		vehicle_picker.set_item_metadata(vehicle_picker.item_count - 1, id)
	dealer_picker.clear()
	for id in Rules.dealer_offers(access.progress):
		dealer_picker.add_item(Catalog.vehicle(id)["name"])
		dealer_picker.set_item_metadata(dealer_picker.item_count - 1, id)
	dealer_picker.visible = dealer_picker.item_count > 0
	refresh_dealer()
	launch_button.disabled = driver_picker.item_count == 0 or world_picker.item_count == 0 or vehicle_picker.item_count == 0
	refresh_upgrade()
	refresh_world_status()
	driver_picker.grab_focus()

func refresh_world_status() -> void:
	if not active or world_picker.selected < 0:
		return
	var world: String = world_picker.get_item_metadata(world_picker.selected)
	var points := access.progress.points_for(world)
	var remaining := maxi(0, Points.DEFAULT_THRESHOLD - points)
	progress_bar.value = mini(points, Points.DEFAULT_THRESHOLD)
	var qualification := "Qualifiziert" if remaining == 0 else "Noch %d Punkte" % remaining
	var next_step := ""
	var successor := Rules.next_world(world)
	if not successor.is_empty():
		next_step = " | Nächster Planet: %s (%s)" % [Catalog.world(successor)["name"], "freigeschaltet" if successor in Rules.unlocked_worlds(access.progress) else "gesperrt"]
	else:
		next_step = " | Weitere Welten noch nicht im Karriere-Prototyp"
	status_label.text = "Garage | Credits: %d | %s: %d/%d Punkte | %s%s" % [access.progress.total_credits(), Catalog.world(world)["name"], points, Points.DEFAULT_THRESHOLD, qualification, next_step]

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
	if success:
		var choice := access.progress.last_selection()
		restore_selection(choice["driver"], choice["vehicle"], choice["world"])
	else:
		notice_label.text = "Fehler: %d" % error

## A stale or inaccessible save requires explicit reload/recovery.
func transaction_failed(message: String) -> void:
	var error := access.last_error
	notice_label.text = "%s (%d)" % [message, error]
	if error in [ERR_BUSY, ERR_FILE_NOT_FOUND, ERR_FILE_CORRUPT]:
		reload_button.visible = true
		launch_button.disabled = true
		buy_button.disabled = true
		upgrade_button.disabled = true
		reload_button.grab_focus()

func reload_career() -> void:
	active = false
	if access.inspect() == Access.Status.READY:
		resume()
	else:
		refresh()

func refresh_dealer() -> void:
	buy_button.disabled = true
	if not active or reload_button.visible or dealer_picker.selected < 0:
		buy_button.text = "Kein weiteres Händlerangebot"
		return
	var id: String = dealer_picker.get_item_metadata(dealer_picker.selected)
	var price := Rules.dealer_price(access.progress, id)
	buy_button.text = "%s kaufen — %d Credits (Testpreis)" % [Catalog.vehicle(id)["name"], price]
	buy_button.disabled = price <= 0 or access.progress.total_credits() < price

func buy_offer() -> void:
	if not active or buy_button.disabled:
		return
	var id: String = dealer_picker.get_item_metadata(dealer_picker.selected)
	if access.buy_vehicle(id):
		refresh()
		notice_label.text = "Fahrzeug gekauft und gespeichert."
		vehicle_picker.select(vehicle_picker.item_count - 1)
		refresh_upgrade()
		vehicle_picker.grab_focus()
	else:
		transaction_failed("Kauf fehlgeschlagen")

func refresh_upgrade() -> void:
	upgrade_button.disabled = true
	if not active or reload_button.visible or vehicle_picker.selected < 0 or upgrade_picker.selected < 0:
		return
	var vehicle: String = vehicle_picker.get_item_metadata(vehicle_picker.selected)
	var category: String = upgrade_picker.get_item_metadata(upgrade_picker.selected)
	var price := Rules.upgrade_price(access.progress, vehicle, category)
	if access.progress.upgrade_level(vehicle, category) > 0:
		upgrade_button.text = "%s: Stufe 1 installiert (+10%%)" % UPGRADE_NAMES[category]
	elif price > 0:
		upgrade_button.text = "%s +10%% — %d Credits (Testpreis)" % [UPGRADE_NAMES[category], price]
		upgrade_button.disabled = access.progress.total_credits() < price
	else:
		upgrade_button.text = "Upgrade nicht verfügbar"

func buy_upgrade() -> void:
	if not active or upgrade_button.disabled:
		return
	var vehicle: String = vehicle_picker.get_item_metadata(vehicle_picker.selected)
	var category: String = upgrade_picker.get_item_metadata(upgrade_picker.selected)
	var world_index := world_picker.selected
	var vehicle_index := vehicle_picker.selected
	if access.buy_upgrade(vehicle, category):
		refresh()
		world_picker.select(world_index)
		vehicle_picker.select(vehicle_index)
		refresh_upgrade()
		refresh_world_status()
		notice_label.text = "Upgrade gekauft und gespeichert."
		upgrade_picker.grab_focus()
	else:
		transaction_failed("Upgrade-Kauf fehlgeschlagen")

func launch() -> void:
	if not active or launch_button.disabled or driver_picker.selected < 0 or world_picker.selected < 0 or vehicle_picker.selected < 0:
		return
	var driver: String = driver_picker.get_item_metadata(driver_picker.selected)
	var world: String = world_picker.get_item_metadata(world_picker.selected)
	var vehicle: String = vehicle_picker.get_item_metadata(vehicle_picker.selected)
	if Rules.can_start(access.progress, driver, vehicle, world):
		race_requested.emit(world, driver, vehicle)

func available_controls() -> Array[Control]:
	var result: Array[Control] = []
	for control in [new_button, continue_button, recover_button, driver_picker, world_picker, vehicle_picker, dealer_picker, buy_button, upgrade_picker, upgrade_button, launch_button, reload_button, development_button]:
		if control.visible and not control.disabled:
			result.append(control)
	return result

func move_field(direction: int) -> void:
	var fields := available_controls()
	if fields.is_empty():
		return
	var current := fields.find(get_viewport().gui_get_focus_owner())
	fields[posmod(current + direction, fields.size())].grab_focus()

func change_value(direction: int) -> void:
	var picker := get_viewport().gui_get_focus_owner() as OptionButton
	if picker == null or picker.item_count == 0:
		move_field(direction)
		return
	picker.select(posmod(picker.selected + direction, picker.item_count))
	if picker == vehicle_picker or picker == upgrade_picker:
		refresh_upgrade()
	if picker == world_picker:
		refresh_world_status()
	if picker == dealer_picker:
		refresh_dealer()

func confirm_field() -> void:
	var focus := get_viewport().gui_get_focus_owner()
	if focus is OptionButton:
		move_field(1)
	elif focus is Button and not focus.disabled:
		focus.pressed.emit()

func _input(event: InputEvent) -> void:
	if not is_instance_valid(new_button):
		return
	if event is InputEventJoypadButton:
		if event.button_index not in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_A, JOY_BUTTON_START, JOY_BUTTON_BACK]:
			return
		get_viewport().set_input_as_handled()
		if not event.pressed:
			return
		match event.button_index:
			JOY_BUTTON_DPAD_LEFT: change_value(-1)
			JOY_BUTTON_DPAD_RIGHT: change_value(1)
			JOY_BUTTON_DPAD_UP: move_field(-1)
			JOY_BUTTON_DPAD_DOWN: move_field(1)
			JOY_BUTTON_A: confirm_field()
			JOY_BUTTON_START: launch()
			JOY_BUTTON_BACK: development_requested.emit()
	elif event is InputEventJoypadMotion and event.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		get_viewport().set_input_as_handled()
		var key := "%d:%d" % [event.device, event.axis]
		if absf(event.axis_value) <= 0.35:
			stick_latches.erase(key)
			return
		if absf(event.axis_value) < 0.65:
			return
		var direction := 1 if event.axis_value > 0 else -1
		if int(stick_latches.get(key, 0)) == direction:
			return
		stick_latches[key] = direction
		if event.axis == JOY_AXIS_LEFT_X:
			change_value(direction)
		else:
			move_field(direction)

## Restore only choices still present in the validated owned/unlocked lists.
func restore_selection(driver: String, vehicle: String, world: String) -> void:
	if not active:
		return
	select_id(driver_picker, driver)
	select_id(vehicle_picker, vehicle)
	select_id(world_picker, world)
	refresh_upgrade()
	refresh_world_status()

func select_id(picker: OptionButton, id: String) -> void:
	for i in range(picker.item_count):
		if picker.get_item_metadata(i) == id:
			picker.select(i)
			return
