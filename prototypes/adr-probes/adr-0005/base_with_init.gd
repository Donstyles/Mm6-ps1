# PROTOTYPE - NOT FOR PRODUCTION
## Abstract base that takes a parameter in _init.
@abstract class_name BaseWithInit extends RefCounted
var label: String
func _init(p_label: String) -> void:
	label = p_label
@abstract func run() -> int
