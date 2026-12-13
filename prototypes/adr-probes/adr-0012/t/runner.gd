# PROTOTYPE - NOT FOR PRODUCTION
extends Node
const T = preload("res://lib_tones.gd")
func _ready() -> void:
	var t0 := Time.get_ticks_usec()
	var before := AudioServer.bus_count
	var names: Array[StringName] = []
	for nm in ["t0_dry", "t0_room"]:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, nm)
		names.append(StringName(nm))
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"t0_room"), AudioEffectReverb.new())
	for v in 38:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		var nm := "t0_v%02d" % v
		AudioServer.set_bus_name(i, nm)
		AudioServer.set_bus_send(i, &"t0_dry")
		AudioServer.add_bus_effect(i, AudioEffectPanner.new())
		names.append(StringName(nm))
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	AudioServer.add_bus_effect(0, lim)
	var build_us := Time.get_ticks_usec() - t0
	var p := AudioStreamPlayer.new()
	p.bus = &"t0_v00"
	p.stream = T.sine(440.0, 22050, 0.5, 0.25, false)
	add_child(p)
	p.play()
	var vb := AudioServer.get_bus_index(&"t0_v00")
	var first_peak_frame := -1
	var end_frame := -1
	for f in 300:
		await get_tree().process_frame
		var pk := AudioServer.get_bus_peak_volume_left_db(vb, 0)
		if first_peak_frame < 0 and pk > -100.0:
			first_peak_frame = f + 1
			print("peak first moved at frame ", f + 1, " value ", pk, " master ", AudioServer.get_bus_peak_volume_left_db(0, 0))
		if end_frame < 0 and not p.playing:
			end_frame = f + 1
	print("0.25 s single: playing went false at frame ", end_frame, " (15 expected at 60 fps of game time)")
	t0 = Time.get_ticks_usec()
	for nm in names:
		var i := AudioServer.get_bus_index(nm)
		if i >= 0:
			AudioServer.remove_bus(i)
	AudioServer.remove_bus_effect(0, 0)
	print("build us=", build_us, " teardown us=", Time.get_ticks_usec() - t0, " bus_count before=", before, " after=", AudioServer.bus_count)
	get_tree().quit()
