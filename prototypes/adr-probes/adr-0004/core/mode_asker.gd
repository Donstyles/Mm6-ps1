# PROTOTYPE - NOT FOR PRODUCTION
class_name ModeAsker extends RefCounted
var _label: StringName
func _init(label: StringName) -> void: _label = label
func label() -> StringName: return _label
