# PROTOTYPE - NOT FOR PRODUCTION
extends Node
func _input(_event: InputEvent) -> void:
	get_viewport().set_input_as_handled()
func focused() -> Control:
	return get_viewport().gui_get_focus_owner()
