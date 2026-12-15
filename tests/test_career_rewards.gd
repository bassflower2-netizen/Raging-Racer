extends SceneTree
const Race = preload("res://scripts/main.gd")
const RaceScene = preload("res://scenes/main.tscn")
const Director = preload("res://scripts/race_director.gd")
const Points = preload("res://scripts/career_points.gd")
const Ledger = preload("res://scripts/race_ledger.gd")
const CareerMenu = preload("res://scripts/career_menu.gd")
const Rules = preload("res://scripts/career_rules.gd")
const Access = preload("res://scripts/career_access.gd")
const Save = preload("res://scripts/career_save.gd")
const Progress = preload("res://scripts/career_progress.gd")
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func completed(id: String, world: String, rank: int, mode: Ledger.Mode = Ledger.Mode.CAREER) -> Ledger:
	var race := Ledger.new()
	check(race.begin(id, world, mode, 4), "valid attempt")
	check(race.finish(rank, true), "valid finish")
	return race

func run_tests() -> void:
	check(Points.for_rank(1) == 10 and Points.for_rank(2) == 9 and Points.for_rank(3) == 8, "approved 10/9/8")
	for rank in [-1, 0, 4, 5, 12]:
		check(Points.for_rank(rank) == 0, "no other placement points")
	check(not Points.qualified(49) and Points.qualified(50) and Points.qualified(51), "threshold boundaries")
	check(not Points.qualified(0, 0), "invalid threshold")
	for rank in [1, 2, 3]:
		var p := Progress.new()
		var count: int = [5, 6, 7][rank - 1]
		for i in range(count):
			check(not p.is_qualified("P01"), "not qualified early")
			check(p.post_result(completed("rank-%d-%d" % [rank, i], "P01", rank)), "post result")
		check(p.is_qualified("P01") and not p.is_qualified("P02"), "separate worlds")
		check(p.total_credits() == 0, "no placement prize money")
	var p := Progress.new()
	var race := Ledger.new()
	check(not race.begin("bad", "INVALID", Ledger.Mode.CAREER, 4), "invalid world rejected")
	check(race.begin("event-race", "P03", Ledger.Mode.CAREER, 4), "start")
	check(not race.begin("again", "P03", Ledger.Mode.CAREER, 4), "cannot replace attempt")
	check(not race.record_destruction("hit", 0, 1, 0, 20, false, "weapon"), "hit not kill")
	check(not race.record_destruction("environment", 0, 1, 0, 20, true, "environment"), "environment not credited")
	check(not race.record_destruction("self", 0, 0, 0, 20, true, "weapon"), "self not credited")
	check(not race.record_destruction("invalid", 0, 9, 0, 20, true, "weapon"), "invalid target")
	check(race.record_destruction("kill", 0, 1, 0, 20, true, "weapon"), "confirmed kill")
	check(not race.record_destruction("kill-duplicate", 2, 1, 0, 20, true, "weapon"), "same life cannot pay twice")
	check(race.record_destruction("kill-next-life", 0, 1, 1, 20, true, "weapon"), "new life can pay")
	check(race.record_value_pickup("pickup", "item-a", 0, 15), "value pickup")
	check(not race.record_value_pickup("pickup", "item-b", 0, 15), "duplicate event")
	check(not race.record_value_pickup("pickup-other", "item-a", 2, 15), "pickup consumed globally")
	check(race.record_value_pickup("ai-pickup", "item-c", 2, 15), "AI separate credits")
	check(not race.record_value_pickup("negative", "item-d", 0, -5), "negative rejected")
	check(race.credits_for(0) == 55 and race.credits_for(2) == 15, "credit ledger separate")
	check(not p.post_result(race), "unfinished result rejected")
	check(not race.finish(2, false), "unconfirmed finish")
	check(race.finish(4, true), "fourth can earn credits")
	check(not race.finish(1, true) and not race.record_value_pickup("late", "item-d", 0, 20), "finished attempt frozen")
	check(p.post_result(race), "valid credit settlement")
	check(p.points_for("P03") == 0 and p.total_credits() == 55, "no points from fighting")
	check(not p.post_result(race) and not p.post_result(completed("event-race", "P03", 1)), "race ID settles once")
	check(p.spend(10) and p.total_credits() == 45 and not p.spend(46) and not p.spend(-1), "safe spending")
	var aborted := Ledger.new()
	check(aborted.begin("aborted", "P03", Ledger.Mode.CAREER, 4), "abort attempt")
	check(aborted.record_value_pickup("a", "item", 0, 100), "pending credits")
	check(aborted.abandon() and not aborted.finish(1, true) and not p.post_result(aborted), "abort cannot settle")
	for mode in [Ledger.Mode.DEVELOPMENT, Ledger.Mode.NETWORK_MATCH]:
		check(not p.post_result(completed("other-%d" % mode, "P03", 1, mode)), "other mode isolated")
	for i in range(6):
		var rank: int = [1, 1, 2, 2, 3, 3][i]
		check(p.post_result(completed("mixed-%d" % i, "P02", rank)), "mixed results")
	check(p.points_for("P02") == 54 and p.is_qualified("P02") and p.points_for("P03") == 0 and p.total_credits() == 45, "mixed qualification independent of wallet")
	var live_progress := Progress.new()
	var scene: Race = RaceScene.instantiate() as Race
	check(scene.configure_career("V01", "P01", "D01", live_progress), "career context")
	root.add_child(scene)
	check(not scene.settle_finished_race(), "countdown cannot settle")
	check(scene.ledger.record_value_pickup("old", "old-item", 0, 100), "pending attempt")
	scene.reset_player()
	check(live_progress.total_credits() == 0, "reset discards pending rewards")
	check(scene.ledger.record_value_pickup("new", "new-item", 0, 15), "new attempt")
	# Inject confirmed director finish state, not a full driven race.
	scene.director.finish_order.assign([1, 0])
	scene.director.phase = Director.Phase.PLAYER_FINISHED
	check(scene.settle_finished_race(), "scene result settles")
	check(not scene.settle_finished_race(), "scene result cannot settle twice")
	check(live_progress.points_for("P01") == 9 and live_progress.total_credits() == 15, "scene credits and points separate")
	scene.reset_player()
	check(live_progress.points_for("P01") == 9, "reset preserves posted result")
	root.remove_child(scene)
	scene.free()
	var second: Race = RaceScene.instantiate() as Race
	check(second.configure_career("V01", "P01", "D01", live_progress), "second career session")
	root.add_child(second)
	second.director.finish_order.assign([0])
	second.director.phase = Director.Phase.PLAYER_FINISHED
	check(second.settle_finished_race(), "second scene has unique result ID")
	check(live_progress.points_for("P01") == 19, "cross-scene result preserved")
	root.remove_child(second)
	second.free()
	var saved := live_progress.snapshot()
	var loaded := Progress.new()
	check(loaded.restore_snapshot(saved), "valid snapshot restores")
	check(loaded.points_for("P01") == 19 and loaded.total_credits() == 15, "snapshot restores wallet and points")
	check(not loaded.post_result(completed("career-2:1", "P01", 1)), "snapshot preserves deduplication")
	check(loaded.allocate_session_id() == "career-3", "session counter survives restore")
	var bad := saved.duplicate(true)
	bad["credits"] = -1
	check(not loaded.restore_snapshot(bad), "negative wallet rejected")
	bad = saved.duplicate(true)
	bad["session_serial"] = 0
	check(not loaded.restore_snapshot(bad), "stale counter rejected")
	bad = saved.duplicate(true)
	bad["world_points"]["INVALID"] = 10
	check(not loaded.restore_snapshot(bad), "unknown world rejected")
	bad = saved.duplicate(true)
	bad["schema_version"] = 2
	check(not loaded.restore_snapshot(bad), "unknown schema rejected")
	check(loaded.points_for("P01") == 19 and loaded.total_credits() == 15, "failed restore leaves state unchanged")
	saved["world_points"]["P01"] = 0
	check(loaded.points_for("P01") == 19, "snapshot has no mutable alias")
	var save_path := "user://career-regression-%d.save" % Time.get_ticks_usec()
	var disk := Progress.new()
	check(Save.load_progress(disk, save_path) == ERR_FILE_NOT_FOUND, "missing save reported")
	check(Save.save_progress(live_progress, save_path) == OK, "first save")
	check(Save.load_progress(disk, save_path) == OK and disk.points_for("P01") == 19, "disk roundtrip")
	check(disk.spend(5), "wallet changed")
	check(Save.save_progress(disk, save_path) == OK, "second save")
	var previous := Progress.new()
	check(Save.load_backup(previous, save_path) == OK and previous.total_credits() == 15, "backup retains previous wallet")
	check(Save.load_progress(previous, save_path) == OK and previous.total_credits() == 10, "primary updated")
	var broken := FileAccess.open(save_path, FileAccess.WRITE)
	broken.store_8(42)
	broken.close()
	check(Save.load_progress(previous, save_path) == ERR_FILE_CORRUPT and previous.total_credits() == 10, "corruption leaves state intact")
	check(Save.save_progress(disk, save_path) == ERR_FILE_CORRUPT, "corrupt primary not silently overwritten")
	check(Save.load_backup(previous, save_path) == OK and previous.total_credits() == 15, "explicit backup recovery")
	check(Save.recover_backup(previous, save_path) == OK, "explicit recovery restores primary")
	check(FileAccess.file_exists(save_path + ".damaged"), "damaged primary archived")
	check(Save.load_progress(previous, save_path) == OK and previous.total_credits() == 15, "recovered primary readable")
	check(Save.recover_backup(previous, save_path) == ERR_ALREADY_IN_USE, "valid primary cannot be overwritten by recovery")
	check(Save.save_progress(previous, save_path) == OK, "normal saving resumes after recovery")
	for suffix in ["", ".bak", ".tmp", ".damaged", ".recovery.tmp"]:
		if FileAccess.file_exists(save_path + suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path + suffix))
	var auto_path := save_path + ".auto"
	var auto_progress := Progress.new()
	var auto_scene: Race = RaceScene.instantiate() as Race
	check(auto_scene.configure_career("V01", "P01", "D01", auto_progress, auto_path), "persistent career context")
	root.add_child(auto_scene)
	check(not FileAccess.file_exists(auto_path), "no save before finish")
	auto_scene.director.finish_order.assign([0])
	auto_scene.director.phase = Director.Phase.PLAYER_FINISHED
	check(auto_scene.settle_finished_race() and not auto_scene.career_save_pending, "finish auto-saves")
	var auto_disk := Progress.new()
	check(Save.load_progress(auto_disk, auto_path) == OK and auto_disk.points_for("P01") == 10, "automatic save on disk")
	auto_scene.reset_player()
	var corrupt := FileAccess.open(auto_path, FileAccess.WRITE)
	corrupt.store_8(42)
	corrupt.close()
	auto_scene.director.finish_order.assign([0])
	auto_scene.director.phase = Director.Phase.PLAYER_FINISHED
	check(auto_scene.settle_finished_race() and auto_scene.career_save_pending, "failed save retains posted result")
	auto_scene.reset_player()
	check(auto_scene.director.phase == Director.Phase.PLAYER_FINISHED and auto_progress.points_for("P01") == 20, "failed save blocks reset")
	var exits: Array[int] = [0]
	auto_scene.return_to_selection.connect(func(): exits[0] += 1)
	auto_scene.request_return_to_selection()
	check(exits[0] == 0 and not auto_scene.can_leave_race(), "failed save blocks race exit")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(auto_path))
	check(auto_scene.retry_career_save() and not auto_scene.career_save_pending, "retry saves without reposting")
	check(Save.load_progress(auto_disk, auto_path) == OK and auto_disk.points_for("P01") == 20, "retry persists exactly once")
	auto_scene.request_return_to_selection()
	check(exits[0] == 1, "successful retry permits exit")
	root.remove_child(auto_scene)
	auto_scene.free()
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(auto_path + suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(auto_path + suffix))
	var access := Access.new()
	access.path = save_path + ".entry"
	check(access.inspect() == Access.Status.MISSING, "new career available only without files")
	check(not access.continue_career() and access.create_career(), "create new career explicitly")
	check(not access.create_career(), "existing career not replaced")
	check(access.continue_career() and access.progress.total_credits() == 0, "continue valid career")
	check(Save.save_progress(access.progress, access.path) == OK, "create recovery backup")
	var entry_broken := FileAccess.open(access.path, FileAccess.WRITE)
	entry_broken.store_8(42)
	entry_broken.close()
	check(access.inspect() == Access.Status.RECOVERABLE, "recoverable entry classified")
	check(not access.create_career() and not access.continue_career(), "broken primary blocks normal entry")
	check(access.recover_career() and access.inspect() == Access.Status.READY, "explicit recovery enables continue")
	for suffix in ["", ".bak", ".tmp", ".damaged", ".recovery.tmp"]:
		if FileAccess.file_exists(access.path + suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(access.path + suffix))
	var orphan := FileAccess.open(access.path + ".tmp", FileAccess.WRITE)
	orphan.store_8(42)
	orphan.close()
	check(access.inspect() == Access.Status.BLOCKED and not access.create_career(), "orphan save blocks destructive new career")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(access.path + ".tmp"))
	var qualification := Progress.new()
	check(Rules.can_start(qualification, "D01", "V01", "P01"), "starter race allowed")
	check(not Rules.can_start(qualification, "D02", "V02", "P01"), "unowned vehicle denied")
	check(not Rules.can_start(qualification, "D01", "V01", "P02"), "locked world denied")
	check(not Rules.can_start(qualification, "INVALID", "V01", "P01"), "unknown driver denied")
	for i in range(5):
		check(qualification.post_result(completed("qualification-%d" % i, "P01", 1)), "qualification result")
	check(Rules.can_start(qualification, "D02", "V01", "P02"), "next world unlocked after five wins")
	check(not Rules.can_start(qualification, "D02", "V02", "P02"), "unlock does not grant vehicle")
	check(not Rules.can_start(qualification, "D01", "V01", "P03"), "unconfigured world stays locked")
	var entry_menu := CareerMenu.new()
	entry_menu.access.path = save_path + ".menu"
	root.add_child(entry_menu)
	check(not entry_menu.new_button.disabled and entry_menu.continue_button.disabled, "empty menu state")
	entry_menu.begin_new()
	check(entry_menu.active and entry_menu.world_picker.item_count == 1, "restricted career menu")
	var launches: Array[String] = []
	entry_menu.race_requested.connect(func(world: String, _driver: String): launches.append(world))
	entry_menu.driver_picker.grab_focus()
	var original_driver := entry_menu.driver_picker.selected
	entry_menu.change_value(1)
	check(entry_menu.driver_picker.selected == posmod(original_driver + 1, entry_menu.driver_picker.item_count), "controller cycles driver")
	entry_menu.move_field(1)
	check(root.gui_get_focus_owner() == entry_menu.world_picker, "controller moves to world")
	entry_menu.move_field(1)
	check(root.gui_get_focus_owner() == entry_menu.launch_button, "controller reaches launch")
	entry_menu.confirm_field()
	check(launches == ["P01"], "career menu emits allowed race")
	root.remove_child(entry_menu)
	entry_menu.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path + ".menu"))
	if failures == 0:
		print("PASS: career reward tests")
	quit(0 if failures == 0 else 1)
