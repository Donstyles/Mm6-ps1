## Minimal data files for schema tests (ADR-0007 Decision 12): `minimal_files(slug)` gives the
## smallest set of files that makes the module's required files load clean, as `path -> text`.
class_name DataFixtures
extends RefCounted

## The data root the tests use.
const ROOT: String = "res://assets/data"

# slug -> {file_id -> JSON text}
const _MINIMAL: Dictionary = {
	&"core": {
		&"core_knobs": '{"schema": 1, "knobs": {"deferred_calls_max": 1000}}',
	},
}


## Returns `path -> text` for the module's minimal files; empty for an unknown slug.
static func minimal_files(slug: StringName) -> Dictionary:
	var files: Dictionary = {}
	var group: Dictionary = _MINIMAL.get(slug, {})
	for file_id: StringName in group:
		files["%s/%s/%s.json" % [ROOT, slug, file_id]] = group[file_id]
	return files


## Returns the path of `file_id` under `ROOT` for the schema `slug`.
static func path_of(slug: StringName, file_id: StringName) -> String:
	return "%s/%s/%s.json" % [ROOT, slug, file_id]
