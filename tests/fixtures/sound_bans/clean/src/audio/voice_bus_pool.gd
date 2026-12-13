extends RefCounted
# A home file names the engine's audio classes and a sound's end is never connected:
# the word finished in a comment or a name is not a connect.


func ok() -> void:
	var out: int = AudioServer.bus_count
	var hard: AudioEffectHardLimiter = AudioEffectHardLimiter.new()
	var reverb: AudioEffectReverb = AudioEffectReverb.new()
	AudioServer.set_bus_effect_enabled(out, 0, false)
	var finished_count: int = 0
	var p: AudioStreamPlayer = null
	p.pitch_scale = 0.5
	p.pitch_scale = 1
