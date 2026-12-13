# PROTOTYPE - NOT FOR PRODUCTION
extends Node
const T = preload("res://lib_tones.gd")
const R = preload("res://lib_rig.gd")
var rig
var room := -1

func make_reverb() -> AudioEffectReverb:
	var r := AudioEffectReverb.new()
	r.dry = 1.0
	r.wet = 0.5
	r.room_size = 0.9
	r.damping = 0.2
	r.predelay_msec = 20.0
	return r

func trial(mode: String) -> void:
	var p := AudioStreamPlayer.new()
	p.bus = &"Room"
	p.stream = T.sine(440.0, 48000, 0.5, 0.2, false)
	add_child(p)
	p.play()
	await rig.step(14)   # sound 0.2 s = 12 frames, then tail
	if mode == "disable":
		AudioServer.set_bus_effect_enabled(room, 0, false)
	elif mode == "replace":
		AudioServer.remove_bus_effect(room, 0)
		AudioServer.add_bus_effect(room, make_reverb(), 0)
		AudioServer.set_bus_effect_enabled(room, 0, false)
	elif mode == "bypass":
		AudioServer.set_bus_bypass_effects(room, true)
	await rig.step(4)
	rig.reset()
	await rig.step(4)
	var s1 = T.stats(rig.rec)
	if mode == "disable" or mode == "replace":
		AudioServer.set_bus_effect_enabled(room, 0, true)
	elif mode == "bypass":
		AudioServer.set_bus_bypass_effects(room, false)
	rig.reset()
	await rig.step(6)
	var s2 = T.stats(rig.rec)
	print(mode, ": while off peak=", snapped(s1.peak_l, 0.0001), " after back on peak=", snapped(s2.peak_l, 0.0001), " rms=", snapped(s2.rms_l, 0.00001))
	p.queue_free()
	await rig.step(120)

func _ready() -> void:
	AudioServer.add_bus()
	room = AudioServer.bus_count - 1
	AudioServer.set_bus_name(room, "Room")
	AudioServer.add_bus_effect(room, make_reverb(), 0)
	rig = R.new()
	add_child(rig)
	rig.capture_on(0)
	await rig.step(3)
	for m in ["none", "disable", "bypass", "replace"]:
		await trial(m)
	get_tree().quit()
