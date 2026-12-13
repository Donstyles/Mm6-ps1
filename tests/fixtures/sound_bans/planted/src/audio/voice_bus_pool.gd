extends RefCounted
# The two home files are not exempt from these four.


func bad() -> void:
	var a: AudioStreamPlayer3D = null  # S11
	var b: AudioStreamPolyphonic = null  # S12
	var c: AudioStreamGenerator = null  # S13
	var d: AudioEffectLimiter = null  # S14
