extends RefCounted
## Local progress storage. No automatic overwrite of an unreadable primary.
const Progress = preload("res://scripts/career_progress.gd")
const DEFAULT_PATH: String = "user://career.save"
const MAX_BYTES: int = 8388608

static func read_snapshot(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() < 4 or file.get_length() > MAX_BYTES:
		return {}
	var value: Variant = file.get_var(false)
	if file.get_error() != OK or file.get_position() != file.get_length() or not value is Dictionary:
		return {}
	var validator := Progress.new()
	if not validator.restore_snapshot(value):
		return {}
	return value

static func load_progress(progress: Progress, path: String = DEFAULT_PATH) -> Error:
	if progress == null:
		return ERR_INVALID_PARAMETER
	if not FileAccess.file_exists(path):
		return ERR_FILE_NOT_FOUND
	var data := read_snapshot(path)
	if data.is_empty() or not progress.restore_snapshot(data):
		return ERR_FILE_CORRUPT
	return OK

static func load_backup(progress: Progress, path: String = DEFAULT_PATH) -> Error:
	return load_progress(progress, path + ".bak")

static func save_progress(progress: Progress, path: String = DEFAULT_PATH) -> Error:
	if progress == null or not path.begins_with("user://"):
		return ERR_INVALID_PARAMETER
	var data := progress.snapshot()
	var validator := Progress.new()
	if not validator.restore_snapshot(data):
		return ERR_INVALID_DATA
	var temp := path + ".tmp"
	var backup := path + ".bak"
	var had_primary := FileAccess.file_exists(path)
	if had_primary and read_snapshot(path).is_empty():
		return ERR_FILE_CORRUPT
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_var(data, false)
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK or read_snapshot(temp) != data:
		return ERR_FILE_CANT_WRITE
	var absolute := ProjectSettings.globalize_path(path)
	var absolute_backup := ProjectSettings.globalize_path(backup)
	if had_primary:
		var copied := DirAccess.copy_absolute(absolute, absolute_backup)
		if copied != OK:
			return copied
	var moved := DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), absolute)
	if moved != OK:
		return moved
	return OK

## Explicit recovery preserves the damaged primary separately and keeps the backup.
static func recover_backup(progress: Progress, path: String = DEFAULT_PATH) -> Error:
	if progress == null or not path.begins_with("user://"):
		return ERR_INVALID_PARAMETER
	var recovered := read_snapshot(path + ".bak")
	if recovered.is_empty():
		return ERR_FILE_CORRUPT if FileAccess.file_exists(path + ".bak") else ERR_FILE_NOT_FOUND
	var absolute := ProjectSettings.globalize_path(path)
	var archive := absolute + ".damaged"
	if FileAccess.file_exists(path):
		if not read_snapshot(path).is_empty():
			return ERR_ALREADY_IN_USE
		if FileAccess.file_exists(path + ".damaged"):
			return ERR_ALREADY_EXISTS
		var copied := DirAccess.copy_absolute(absolute, archive)
		if copied != OK:
			return copied
	var temp := path + ".recovery.tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_var(recovered, false)
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK or read_snapshot(temp) != recovered:
		return ERR_FILE_CANT_WRITE
	var moved := DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), absolute)
	if moved != OK:
		return moved
	if not progress.restore_snapshot(recovered):
		return ERR_INVALID_DATA
	return OK
