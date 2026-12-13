# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var r := SealProbe.new()
	r.tell = 1.0
	r._sealed = true
	r._sealed = false
	r.tell = 5.0
	print("after reopen attempt: sealed=%s tell=%s" % [r._sealed, r.tell])
	var names := []
	for p in r.get_script().get_script_property_list():
		names.append(p["name"])
	print("script properties: %s" % [names])
	quit()
