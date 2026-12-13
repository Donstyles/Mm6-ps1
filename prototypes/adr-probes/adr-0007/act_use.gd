# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var a := ActDefProbe.from_row({"id": &"bite", "tell": 0.6})
	print("built: %s %s" % [a.id, a.tell])
	a.id = &"other"
	a.tell = 9.0
	print("after writes: %s %s" % [a.id, a.tell])
	quit()
