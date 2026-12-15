extends SceneTree
const Music = preload("res://scripts/soundtrack.gd")
const Shell = preload("res://scripts/game_shell.gd")
const ShellScene = preload("res://scenes/game_shell.tscn")
# Original generated silence, ffmpeg anullsrc, not user music.
const FIXTURE_HEX = "ffe318c40000000348000000004c414d45332e313030555555555555555555555555555555555555555555555555555555555555554c414d45332e31303055555555555555555555ffe318c43b0000034800000000555555555555555555555555555555555555555555555555555555555555555555555555555555554c414d45332e31303055555555555555555555ffe318c4760000034800000000555555555555555555555555555555555555555555555555555555555555555555555555555555554c414d45332e31303055555555555555555555ffe318c4b100000348000000005555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555ffe318c4c400000348000000005555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555ffe318c4c400000348000000005555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555ffe318c4c400000348000000005555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555"
var failures: int = 0

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func write_fixture(path: String, data: PackedByteArray) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		check(false, "write fixture")
		return
	file.store_buffer(data)
	file.close()

func press_key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)

func run_tests() -> void:
	var folder := ProjectSettings.globalize_path("user://soundtrack-test-%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(folder)
	var silence := FIXTURE_HEX.hex_decode()
	check(silence.size() == 504, "fixture has seven complete MP3 frames")
	write_fixture(folder.path_join("02 Second.MP3"), silence)
	write_fixture(folder.path_join("01 First.mp3"), silence)
	write_fixture(folder.path_join("empty.mp3"), PackedByteArray())
	write_fixture(folder.path_join("credits.json"), PackedByteArray([123, 125]))
	var empty := Music.new()
	empty.folder = folder.path_join("missing")
	root.add_child(empty)
	check(empty.tracks.is_empty() and empty.current_track.is_empty(), "missing music is safe")
	empty.free()
	var shell: Shell = ShellScene.instantiate() as Shell
	shell.music_folder_override = folder
	shell.start_in_development = true
	root.add_child(shell)
	if not is_instance_valid(shell.menu):
		printerr("FAIL: development fixture did not open menu")
		shell.queue_free()
		quit(1)
		return
	var library := shell.music
	check(library.tracks.size() == 2, "scan MP3 case insensitive, skip empty and nonmusic")
	check(library.current_track == "01 First" and library.player.stream is AudioStreamMP3, "runtime load first track")
	check(shell.menu.music_status.text.contains("01 First"), "menu title")
	press_key(KEY_F6)
	check(library.current_track == "02 Second", "next keyboard track")
	library.player.finished.emit()
	check(library.current_track == "01 First", "finished wraps playlist")
	press_key(KEY_F7)
	check(library.muted and library.player.volume_db == Music.MUTED_DB, "mute")
	press_key(KEY_F7)
	check(not library.muted and library.player.volume_db == Music.DEFAULT_VOLUME_DB, "unmute")
	shell.menu.request_launch()
	await process_frame
	await process_frame
	check(is_instance_valid(shell.race) and shell.music == library, "same music player in race")
	if is_instance_valid(shell.race):
		shell.race.set_physics_process(false)
		shell.request_menu()
		await process_frame
		await process_frame
		check(is_instance_valid(shell.menu) and shell.music == library, "same music player on return")
	shell.free()
	write_fixture(folder.path_join("03 Added Later.mp3"), silence)
	var expanded := Music.new()
	expanded.folder = folder
	root.add_child(expanded)
	check(expanded.tracks.size() == 3, "new song discovered on next launch")
	expanded.play_next()
	expanded.play_next()
	check(expanded.current_track == "03 Added Later", "added track plays")
	expanded.free()
	for filename in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(filename))
	DirAccess.remove_absolute(folder)
	if failures == 0:
		print("PASS: soundtrack tests")
	quit(0 if failures == 0 else 1)
