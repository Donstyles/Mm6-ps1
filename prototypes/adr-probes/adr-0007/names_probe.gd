# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var names := ["load", "line", "number", "rows", "records", "record", "knob", "knobs", "report", "check", "refuse", "clamp", "clamped", "field", "table", "file", "count_line", "use_language", "has_key", "add", "warn", "fault", "whole", "flag", "choice", "ref", "list", "optional", "text_key", "id", "kind", "rows_of", "nested", "spec", "lines", "entries", "file_id", "is_empty", "size", "has", "find", "notes", "fields", "unit", "owner", "lo", "hi", "default", "path", "version", "schema", "language", "refusals", "clamps", "warnings", "faults", "stops_boot", "text", "free", "notify", "duplicate", "emit_changed", "get_name", "set_name", "to_string", "format", "describe"]
	var bases := ["Object", "RefCounted", "Node", "Resource"]
	for b in bases:
		var hits := []
		var members := {}
		for m in ClassDB.class_get_method_list(b, false): members[m["name"]] = true
		for p in ClassDB.class_get_property_list(b, false): members[p["name"]] = true
		for s in ClassDB.class_get_signal_list(b, false): members[s["name"]] = true
		for n in names:
			if members.has(n): hits.append(n)
		print("%s clashes: %s" % [b, hits])
	quit()
