## Finds every real `Schema` under `res://src/`, shared by the tests that load or document them.
class_name RealSchemas
extends RefCounted


## Returns a new instance of every `Schema` subclass declared under `res://src/`, found from the
## engine's class list and sorted by slug, so a schema added later is covered without an edit.
static func all() -> Array[Schema]:
	var found: Array[Schema] = []
	var by_name: Dictionary = {}
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		by_name[entry["class"]] = entry
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		if not String(entry["path"]).begins_with("res://src/"):
			continue
		var cursor: Dictionary = entry
		var is_schema: bool = false
		while true:
			if cursor["base"] == "Schema":
				is_schema = true
				break
			if not by_name.has(cursor["base"]):
				break
			cursor = by_name[cursor["base"]]
		if is_schema:
			var script: GDScript = load(entry["path"])
			found.append(script.new())
	found.sort_custom(func(a: Schema, b: Schema) -> bool: return String(a.slug) < String(b.slug))
	return found
