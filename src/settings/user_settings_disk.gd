## `SettingsDisk` over the engine's `user://` folder (ADR-0015 Guideline 1): the only code that
## touches the option files. Reads are built; writes, renames and removes wait for ADR-0003
## (Proposed) and are a logged fault with `ERR_UNAVAILABLE` until then. Log lines name a file
## only as `user://<name>`, never an absolute path.
class_name UserSettingsDisk
extends SettingsDisk

const _TAG: StringName = &"settings"

var _root: String
var _logger: Log


## `root` is the folder with a closing slash, such as `user://`. `logger` may be null in a test
## that needs no log.
func _init(root: String, logger: Log = null) -> void:
	_root = root
	_logger = logger


func exists(file_name: String) -> bool:
	return FileAccess.file_exists(_root + file_name)


func read_text(file_name: String, out: PackedStringArray) -> Error:
	var path: String = _root + file_name
	if not FileAccess.file_exists(path):
		return ERR_FILE_NOT_FOUND
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		var open_error: Error = FileAccess.get_open_error()
		if _logger != null:
			_logger.warn(_TAG, "user://%s could not be opened (error %d)" % [file_name, open_error])
		return ERR_FILE_NOT_FOUND if open_error == ERR_FILE_NOT_FOUND else ERR_FILE_CANT_OPEN
	out.resize(1)
	out[0] = file.get_as_text()
	file.close()
	return OK


func write_text(file_name: String, _text: String) -> Error:
	return _unavailable("write", file_name)


func rename(from_name: String, _to_name: String) -> Error:
	return _unavailable("rename", from_name)


func remove(file_name: String) -> Error:
	return _unavailable("remove", file_name)


# Writing the options files waits on ADR-0003.
func _unavailable(what: String, file_name: String) -> Error:
	if _logger != null:
		_logger.fault(_TAG, "%s of user://%s: writing waits for ADR-0003" % [what, file_name])
	return ERR_UNAVAILABLE
