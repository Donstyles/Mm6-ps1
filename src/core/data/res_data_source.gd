## A `DataSource` over the engine's file system (`res://`). The only place the data module touches
## `FileAccess` and `DirAccess`.
class_name ResDataSource
extends DataSource


## Returns every `.json` path under `root`, recursively, sorted.
func list_json(root: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	_collect(root, found)
	found.sort()
	return found


## Returns true when a file exists at `path`.
func has_file(path: String) -> bool:
	return FileAccess.file_exists(path)


## Returns the text of the file (a byte order mark is stripped), empty when unreadable.
func read_text(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	return FileAccess.get_file_as_string(path)


func _collect(folder: String, into: PackedStringArray) -> void:
	var dir: DirAccess = DirAccess.open(folder)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_collect(folder.path_join(sub), into)
	for file: String in dir.get_files():
		if file.ends_with(".json"):
			into.append(folder.path_join(file))
