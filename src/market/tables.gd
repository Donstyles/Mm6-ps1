class_name LanternTables
extends RefCounted

static func read(path: String) -> Variant:
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK:
		push_error("%s:%d %s" % [path,parser.get_error_line(),parser.get_error_message()])
		return null
	return parser.data
