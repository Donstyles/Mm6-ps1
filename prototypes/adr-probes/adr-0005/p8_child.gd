# PROTOTYPE - NOT FOR PRODUCTION
extends Node
func _exit_tree() -> void:
	print("P8 child ", name, "._exit_tree in_tree=", is_inside_tree())
func teardown(when: String) -> void:
	print("P8 child ", name, ".teardown(", when, ") in_tree=", is_inside_tree(), " get_tree null=", get_tree() == null, " can remove own child=", _try_remove())
func _try_remove() -> bool:
	if get_child_count() == 0: return false
	var c := get_child(0); remove_child(c); c.free(); return true
