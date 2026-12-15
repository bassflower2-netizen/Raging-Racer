extends Node
## Local user music, loaded at runtime. The shell owns one player across scene changes.
signal track_changed
const DEFAULT_VOLUME_DB: float = -12.0
const MUTED_DB: float = -80.0
var folder: String = ""
var tracks: PackedStringArray = []
var index: int = -1
var current_track: String = ""
var muted: bool = false
var player: AudioStreamPlayer

static func default_folder() -> String:
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://Music")
	return OS.get_executable_path().get_base_dir().path_join("Music")

func _ready() -> void:
	player = AudioStreamPlayer.new()
	player.volume_db = DEFAULT_VOLUME_DB
	add_child(player)
	player.finished.connect(play_next)
	if folder.is_empty():
		folder = default_folder()
	scan()
	play_next()

func scan() -> void:
	tracks.clear()
	var directory := DirAccess.open(folder)
	if directory == null:
		return
	for filename in directory.get_files():
		if filename.get_extension().to_lower() != "mp3":
			continue
		var path := folder.path_join(filename)
		var file := FileAccess.open(path, FileAccess.READ)
		if file != null and file.get_length() > 0:
			tracks.append(path)
	tracks.sort()

func play_next() -> void:
	player.stop()
	player.stream = null
	current_track = ""
	# At most one cycle of the list: never loop forever on missing/invalid files.
	for attempt in range(tracks.size()):
		index = posmod(index + 1, tracks.size())
		var path := tracks[index]
		if not FileAccess.file_exists(path):
			continue
		var stream := AudioStreamMP3.load_from_file(path)
		if stream == null or stream.get_length() <= 0.0:
			continue
		stream.loop = false
		player.stream = stream
		current_track = path.get_file().get_basename()
		player.play()
		break
	track_changed.emit()

func set_muted(value: bool) -> void:
	muted = value
	player.volume_db = MUTED_DB if muted else DEFAULT_VOLUME_DB
	track_changed.emit()

func status_text() -> String:
	if current_track.is_empty():
		return "Musik: Music-Ordner neben der EXE (MP3)"
	return "Musik: %s (%d Titel)%s | F6 weiter · F7 stumm/an" % [current_track, tracks.size(), " [stumm]" if muted else ""]
