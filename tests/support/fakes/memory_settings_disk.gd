## Test double for `SettingsDisk`: files held in memory as `name -> text`, every call recorded.
class_name MemorySettingsDisk
extends SettingsDisk

## Every file, `name -> text`.
var files: Dictionary[String, String] = {}
## Names that exist but cannot be opened.
var unreadable: Array[String] = []
## Every call as "kind name", in order.
var calls: Array[String] = []


## Builds a disk holding `initial` (`name -> text`).
func _init(initial: Dictionary = {}) -> void:
	for file_name: Variant in initial:
		files[str(file_name)] = str(initial[file_name])


## Returns how many write, rename or remove calls were made.
func change_count() -> int:
	var count: int = 0
	for call_text: String in calls:
		if not call_text.begins_with("exists") and not call_text.begins_with("read"):
			count += 1
	return count


func exists(file_name: String) -> bool:
	calls.append("exists " + file_name)
	return files.has(file_name)


func read_text(file_name: String, out: PackedStringArray) -> Error:
	calls.append("read " + file_name)
	if unreadable.has(file_name):
		return ERR_FILE_CANT_OPEN
	if not files.has(file_name):
		return ERR_FILE_NOT_FOUND
	out.resize(1)
	out[0] = files[file_name]
	return OK


func write_text(file_name: String, text: String) -> Error:
	calls.append("write " + file_name)
	files[file_name] = text
	return OK


func rename(from_name: String, to_name: String) -> Error:
	calls.append("rename %s %s" % [from_name, to_name])
	if not files.has(from_name):
		return ERR_FILE_NOT_FOUND
	files[to_name] = files[from_name]
	files.erase(from_name)
	return OK


func remove(file_name: String) -> Error:
	calls.append("remove " + file_name)
	if not files.has(file_name):
		return ERR_FILE_NOT_FOUND
	files.erase(file_name)
	return OK
