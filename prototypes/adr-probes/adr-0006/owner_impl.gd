# PROTOTYPE - NOT FOR PRODUCTION
class_name ProbeOwner extends ProbeOwnerBase
var announcing: bool = false
func poke(slot: int) -> void:
	announcing = true
	changed.emit(slot, 1, 2, &"test")
	announcing = false
func emit_wrong() -> void:
	changed.emit("not an int", 1, 2, &"x")
func emit_few() -> void:
	changed.emit(1)
