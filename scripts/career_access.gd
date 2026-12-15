extends RefCounted
## Entry-state controller for a future career menu. Never starts a race.
const Rules = preload("res://scripts/career_rules.gd")
const Save = preload("res://scripts/career_save.gd")
const Progress = preload("res://scripts/career_progress.gd")
enum Status { MISSING, READY, RECOVERABLE, BLOCKED }
var path: String = Save.DEFAULT_PATH
var progress: Progress
var status: Status = Status.MISSING
var last_error: Error = OK

func inspect() -> Status:
	var candidate := Progress.new()
	last_error = Save.load_progress(candidate, path)
	if last_error == OK:
		status = Status.READY
	elif not Save.read_snapshot(path + ".bak").is_empty():
		status = Status.RECOVERABLE
	elif last_error == ERR_FILE_NOT_FOUND and not FileAccess.file_exists(path + ".bak") and not FileAccess.file_exists(path + ".damaged") and not FileAccess.file_exists(path + ".tmp") and not FileAccess.file_exists(path + ".recovery.tmp"):
		status = Status.MISSING
	else:
		status = Status.BLOCKED
	return status

func continue_career() -> bool:
	if inspect() != Status.READY:
		return false
	var candidate := Progress.new()
	last_error = Save.load_progress(candidate, path)
	if last_error != OK:
		return false
	progress = candidate
	return true

func create_career() -> bool:
	if inspect() != Status.MISSING:
		return false
	var candidate := Progress.new()
	last_error = Save.save_progress(candidate, path)
	if last_error != OK:
		return false
	progress = candidate
	status = Status.READY
	return true

func recover_career() -> bool:
	if inspect() != Status.RECOVERABLE:
		return false
	var candidate := Progress.new()
	last_error = Save.recover_backup(candidate, path)
	if last_error != OK:
		return false
	progress = candidate
	status = Status.READY
	return true

## Reject a stale or missing primary before any menu transaction.
## Single-process guard; not a cross-process file lock.
func verify_current() -> bool:
	if progress == null:
		last_error = ERR_UNCONFIGURED
		return false
	var disk := Progress.new()
	last_error = Save.load_progress(disk, path)
	if last_error != OK:
		return false
	if disk.snapshot() != progress.snapshot():
		last_error = ERR_BUSY
		return false
	return true

## Stage purchase on a copy; publish only after successful persistence.
func buy_vehicle(vehicle: String) -> bool:
	if not verify_current():
		return false
	var candidate := Progress.new()
	if not candidate.restore_snapshot(progress.snapshot()) or not Rules.buy_vehicle(candidate, vehicle):
		last_error = ERR_INVALID_PARAMETER
		return false
	last_error = Save.save_progress(candidate, path)
	if last_error != OK:
		return false
	progress = candidate
	return true

func buy_upgrade(vehicle: String, category: String) -> bool:
	if not verify_current():
		return false
	var candidate := Progress.new()
	if not candidate.restore_snapshot(progress.snapshot()) or not Rules.buy_upgrade(candidate, vehicle, category):
		last_error = ERR_INVALID_PARAMETER
		return false
	last_error = Save.save_progress(candidate, path)
	if last_error != OK:
		return false
	progress = candidate
	return true

## Persist the last valid race selection before entering a race.
func remember_selection(driver: String, vehicle: String, world: String) -> bool:
	if not verify_current():
		return false
	if not Rules.can_start(progress, driver, vehicle, world):
		last_error = ERR_INVALID_PARAMETER
		return false
	var candidate := Progress.new()
	if not candidate.restore_snapshot(progress.snapshot()) or not candidate.remember_selection(driver, vehicle, world):
		last_error = ERR_INVALID_DATA
		return false
	if candidate.last_selection() == progress.last_selection():
		last_error = OK
		return true
	last_error = Save.save_progress(candidate, path)
	if last_error != OK:
		return false
	progress = candidate
	return true
