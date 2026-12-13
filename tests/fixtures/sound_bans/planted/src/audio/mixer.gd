extends Node


func bad() -> void:
	var t: Tween = null  # S15
	var u: Tween = create_tween()  # S16
