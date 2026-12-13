# PROTOTYPE - NOT FOR PRODUCTION
extends Node
func _ready() -> void:
	var s: AudioStreamWAV = load("res://snd/st.wav")
	print("WAV stereo=", s.stereo, " mix_rate=", s.mix_rate, " format=", s.format, " loop_mode=", s.loop_mode, " loop_begin=", s.loop_begin, " loop_end=", s.loop_end, " length=", s.get_length())
	print("exists=", ResourceLoader.exists("res://snd/st.wav"), " missing=", ResourceLoader.exists("res://snd/none.wav"))
	var m = load("res://snd/none.wav")
	print("load missing ->", m)
	get_tree().quit()
