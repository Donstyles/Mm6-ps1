# PROTOTYPE - NOT FOR PRODUCTION
extends Node
const T = preload("res://lib_tones.gd")
const R = preload("res://lib_rig.gd")
var rig
func _ready() -> void:
	var o := R.make_bus("p_out", &"Master")
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	AudioServer.add_bus_effect(o, lim)
	R.make_bus("p_dry", &"p_out")
	rig = R.new()
	add_child(rig)
	rig.capture_on(0)
	for k in 4:
		var p := AudioStreamPlayer.new()
		p.bus = &"p_dry"
		p.stream = T.sine(440.0, 48000, 0.5, 1.0, true)
		add_child(p)
		p.play()
	await rig.step(10)
	rig.reset()
	await rig.step(20)
	var s = T.stats(rig.rec)
	print("LIMIT on own out bus: peak=", snapped(s.peak_l, 0.0001), " dB=", snapped(T.db(s.peak_l), 0.01), " master peak meter dB=", snapped(AudioServer.get_bus_peak_volume_left_db(0, 0), 0.01))
	get_tree().quit()
