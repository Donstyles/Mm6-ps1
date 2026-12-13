# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init() -> void:
	print("P2|ticks_at_init_us|", Time.get_ticks_usec())
	print("P2|unix_now|", Time.get_unix_time_from_system())
	quit()
