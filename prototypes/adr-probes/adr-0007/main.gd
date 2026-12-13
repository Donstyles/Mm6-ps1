# PROTOTYPE - NOT FOR PRODUCTION
extends Node
func _ready() -> void:
	var out: Array[String] = []
	for p in ["res://data/sample_table.json", "res://data/notes.txt"]:
		out.append("%s exists=%s text=%s" % [p, FileAccess.file_exists(p), FileAccess.get_file_as_string(p).strip_edges()])
		out.append("  open_error=%s" % FileAccess.get_open_error())
	var d := DirAccess.open("res://data")
	out.append("dir listing: %s" % [d.get_files() if d else "no dir"])
	out.append("ResourceLoader.exists json: %s" % ResourceLoader.exists("res://data/sample_table.json"))
	var r = load("res://data/sample_table.json")
	out.append("load() gives: %s" % [r])
	out.append("is_debug_build=%s release=%s debug=%s template=%s" % [OS.is_debug_build(), OS.has_feature("release"), OS.has_feature("debug"), OS.has_feature("template")])
	print("\n".join(out))
	get_tree().quit()
