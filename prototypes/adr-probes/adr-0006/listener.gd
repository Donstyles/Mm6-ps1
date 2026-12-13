# PROTOTYPE - NOT FOR PRODUCTION
class_name ProbeListener extends RefCounted
var tag: String
var log_to: Array
func _init(t: String, l: Array) -> void:
	tag = t
	log_to = l
func on_changed(slot: int, old: int, new: int, reason: StringName) -> void:
	log_to.append(tag)
func on_changed_wrong(slot: String, old: int, new: int, reason: StringName) -> void:
	log_to.append(tag + ":wrong")
func on_pinged() -> void:
	log_to.append(tag)
func noop(slot: int, old: int, new: int, reason: StringName) -> void:
	pass
