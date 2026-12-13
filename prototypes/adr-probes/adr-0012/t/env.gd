# PROTOTYPE - NOT FOR PRODUCTION
extends Node
func _ready() -> void:
	print("time_scale=", Engine.time_scale, " speed_scale=", AudioServer.playback_speed_scale, " speaker_mode=", AudioServer.get_speaker_mode())
	for i in AudioServer.bus_count:
		print("bus ", i, " ", AudioServer.get_bus_name(i), " effects=", AudioServer.get_bus_effect_count(i))
	get_tree().quit()
