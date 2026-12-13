# PROTOTYPE - NOT FOR PRODUCTION
extends Node
const T = preload("res://lib_tones.gd")
const R = preload("res://lib_rig.gd")
var rig
var p: AudioStreamPlayer

func seg(label: String, from: float, to: float) -> void:
	var l := R.chan(rig.rec, false)
	var tr := R.transition(l, from, to, 0.002)
	print(label, " samples=", l.size(), " first_change=", tr.first_change, " ramp=", tr.ramp_samples, " max_step=", snapped(tr.max_step, 0.00001), " end=", snapped(l[l.size()-1], 0.0001))

func _ready() -> void:
	rig = R.new()
	add_child(rig)
	rig.capture_on(0)
	p = AudioStreamPlayer.new()
	p.stream = R.dc(0.5, 48000)
	add_child(p)
	p.play()
	await rig.step(6)
	rig.reset()
	p.stream_paused = true
	await rig.step(4)
	seg("PAUSE_DIRECT", 0.5, 0.0)
	rig.reset()
	p.stream_paused = false
	await rig.step(4)
	seg("UNPAUSE_DIRECT", 0.0, 0.5)
	await rig.step(3)
	rig.reset()
	p.volume_db = -80.0
	await rig.step(1)
	p.stream_paused = true
	await rig.step(3)
	seg("RAMP_THEN_PAUSE", 0.5, 0.0)
	rig.reset()
	p.stream_paused = false
	p.volume_db = 0.0
	await rig.step(4)
	seg("UNPAUSE_WITH_RAMP_UP", 0.0, 0.5)
	rig.reset()
	p.stop()
	await rig.step(3)
	seg("STOP", 0.5, 0.0)
	rig.reset()
	p.play()
	await rig.step(3)
	seg("PLAY_START", 0.0, 0.5)
	# pitch change smoothness on a sine: compare max step pitch 1 -> 0.2
	get_tree().quit()
