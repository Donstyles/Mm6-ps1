extends Node


func bad() -> void:
	var rate: float = AudioServer.get_mix_rate()  # S01
	var player: AudioStreamPlayer = AudioStreamPlayer.new()  # S02
	var fx: AudioEffectReverb = null  # S03
	var far: AudioStreamPlayer2D = null  # S04
	var server: Object = null
	server.set_bus_layout(null)  # S05
	server.set_bus_bypass_effects(1, true)  # S06
	server.set_bus_effect_enabled(1, 0, false)  # S07
	player.pitch_scale = 0  # S08
	player.finished.connect(bad)  # S09
	player.connect("finished", bad)  # S10
