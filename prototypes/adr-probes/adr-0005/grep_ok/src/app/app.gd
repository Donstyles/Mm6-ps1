# PROTOTYPE - NOT FOR PRODUCTION
extends Node
func f() -> void:
	get_tree().root.content_scale_factor = 1.0
	var w := ClockWriter.new(view)
	var hud: PackedScene = preload("res://src/ui/hud/hud.tscn")
