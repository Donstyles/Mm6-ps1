# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# D: the Key Interfaces parse in 4.7.2, and no public name shadows a member of the engine bases.
func _initialize() -> void:
	var bases := ["Object", "RefCounted", "Node", "Resource"]
	var clash := 0
	for c in ProjectSettings.get_global_class_list():
		if not String(c["path"]).begins_with("res://ki/"): continue
		var s: Script = load(c["path"])
		var names: Array[String] = []
		for m in s.get_script_method_list(): names.append(m["name"])
		for p in s.get_script_property_list(): names.append(p["name"])
		for g in s.get_script_signal_list(): names.append(g["name"])
		for b in bases:
			for n in names:
				if n.begins_with("_") or n.ends_with(".gd"): continue
				if ClassDB.class_has_method(b, n, true) or ClassDB.class_has_signal(b, n) or n in ClassDB.class_get_property_list(b, true).map(func(x): return x["name"]):
					print("CLASH %s.%s with %s" % [c["class"], n, b]); clash += 1
	print("classes loaded: %d; clashes: %d" % [ProjectSettings.get_global_class_list().filter(func(c): return String(c["path"]).begins_with("res://ki/")).size(), clash])
	quit()
