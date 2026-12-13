extends RefCounted


func ok(p: AudioStreamPlayer) -> void:
	p.pitch_scale = 0.01
	AudioServer.set_bus_volume_linear(0, 1.0)
