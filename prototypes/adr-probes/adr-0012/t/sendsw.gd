# PROTOTYPE - NOT FOR PRODUCTION
extends Node
const T = preload("res://lib_tones.gd")
const R = preload("res://lib_rig.gd")
var rig
func _ready() -> void:
	var room := R.make_bus("p_room", &"Master")
	var rv := AudioEffectReverb.new()
	rv.dry = 1.0
	rv.wet = 0.0
	AudioServer.add_bus_effect(room, rv)
	R.make_bus("p_dry", &"Master")
	var v := R.make_bus("p_v0", &"p_room")
	rig = R.new()
	add_child(rig)
	rig.capture_on(0)
	var p := AudioStreamPlayer.new()
	p.bus = &"p_v0"
	p.stream = T.sine(440.0, 48000, 0.5, 1.0, true)
	add_child(p)
	p.play()
	await rig.step(8)
	rig.reset()
	await rig.step(2)
	AudioServer.set_bus_send(v, &"p_dry")
	await rig.step(3)
	AudioServer.set_bus_send(v, &"p_room")
	await rig.step(3)
	# compare against ideal sine: find max deviation from a fitted sine by checking sample-to-sample delta bound
	var l := R.chan(rig.rec, false)
	var maxd := 0.0
	for i in range(1, l.size()):
		maxd = maxf(maxd, absf(l[i] - l[i - 1]))
	var ideal := 0.5 * 2.0 * sin(PI * 440.0 / 48000.0)
	print("SEND SWITCH room<->dry, wet 0: max sample step=", snapped(maxd, 0.0001), " a clean 440 Hz sine at 0.5 has at most ", snapped(ideal, 0.0001), " n=", l.size())
	get_tree().quit()
