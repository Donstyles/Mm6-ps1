# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init():
	print("FOCUS_ACCESSIBILITY=", Control.FOCUS_ACCESSIBILITY)
	for m in ClassDB.class_get_method_list("Control"):
		if m.name == "grab_focus": print("grab_focus args=", m.args.map(func(a): return a.name))
	var c := Control.new()
	print("has offset_transform_enabled=", "offset_transform_enabled" in c)
	if "offset_transform_enabled" in c: print("default enabled=", c.offset_transform_enabled)
	print("acc enabled headless=", is_accessibility_enabled())
	print("Control has describe? ", c.has_method("describe"), " lay_out? ", c.has_method("lay_out"), " shown? ", c.has_method("shown"), " present? ", c.has_method("present"), " setup? ", c.has_method("setup"), " teardown? ", c.has_method("teardown"))
	c.free()
	quit()
