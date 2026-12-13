# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
class Probe extends Node:
	func _ready(): print("PROBE _ready ran")
func _initialize():
	var p := Probe.new()
	root.add_child(p)
	print("after add_child in _initialize")
	var ap := AnimationPlayer.new()
	print("manual mode enum: ", AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL, " has advance: ", ap.has_method("advance"))
	var tw := create_tween()
	print("tween custom_step: ", tw.has_method("custom_step"))
	quit(0)
