# PROTOTYPE - NOT FOR PRODUCTION
extends Node
const R = preload("res://lib_rig.gd")
var rig
func _ready() -> void:
	AudioServer.add_bus()
	var b := AudioServer.bus_count - 1
	AudioServer.set_bus_name(b, "B")
	var pan := AudioEffectPanner.new()
	AudioServer.add_bus_effect(b, pan)
	rig = R.new()
	add_child(rig)
	rig.capture_on(0)
	var w: AudioStreamWAV = R.dc(0.5, 48000)
	# make stereo: L 0.5, R 0.25
	var data := PackedByteArray()
	data.resize(48000 * 4)
	for i in 48000:
		data.encode_s16(i * 4, 16384)
		data.encode_s16(i * 4 + 2, 8192)
	w.stereo = true
	w.data = data
	w.loop_end = 48000
	var p := AudioStreamPlayer.new()
	p.bus = &"B"
	p.stream = w
	add_child(p)
	p.play()
	for pv in [0.0, 0.5, -0.5]:
		pan.pan = pv
		await rig.step(4)
		rig.reset()
		await rig.step(2)
		var f: Vector2 = rig.rec[rig.rec.size() - 1]
		print("STEREO in L0.5 R0.25 pan ", pv, ": L=", snapped(f.x, 0.0001), " R=", snapped(f.y, 0.0001))
	get_tree().quit()
