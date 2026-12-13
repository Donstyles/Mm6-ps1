## Test double for `DataSource`: files held in memory as `path -> text`, never on disk.
class_name MemoryDataSource
extends DataSource

## Every file, `path -> text`.
var files: Dictionary[String, String] = {}


## Builds a source holding `initial` (`path -> text`).
func _init(initial: Dictionary = {}) -> void:
	for path: Variant in initial:
		files[str(path)] = str(initial[path])


## Adds or replaces a file.
func put(path: String, text: String) -> void:
	files[path] = text


## Removes a file.
func remove(path: String) -> void:
	files.erase(path)


## Returns every path under `root` that ends in `.json`, sorted.
func list_json(root: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var prefix: String = root.trim_suffix("/") + "/"
	for path: String in files:
		if path.begins_with(prefix) and path.ends_with(".json"):
			found.append(path)
	found.sort()
	return found


## Returns true when the file is held.
func has_file(path: String) -> bool:
	return files.has(path)


## Returns the file's text, empty when it is not held.
func read_text(path: String) -> String:
	return files.get(path, "")
