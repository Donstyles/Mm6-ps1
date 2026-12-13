# PROTOTYPE - NOT FOR PRODUCTION
extends Node
const T = preload("res://lib_tones.gd")
var p: AudioStreamPlayer
var vb := -1

func wait_s(s: float) -> void:
	var end := Time.get_ticks_usec() + int(s * 1e6)
	while Time.get_ticks_usec() < end:
		await get_tree().process_frame

func pos() -> float:
	return p.get_playback_position()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	AudioServer.add_bus()
	vb = AudioServer.bus_count - 1
	AudioServer.set_bus_name(vb, "V")
	var holder := Node.new()
	holder.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(holder)
	p = AudioStreamPlayer.new()
	p.bus = &"V"
	p.stream = T.sine(440.0, 44100, 0.5, 6.0, false)
	holder.add_child(p)
	# 1. hold and resume
	p.play()
	await wait_s(0.6)
	var a := pos()
	var pk_play := AudioServer.get_bus_peak_volume_left_db(vb, 0)
	p.stream_paused = true
	await wait_s(0.3)
	var b := pos()
	await wait_s(1.0)
	var c := pos()
	var pk_paused := AudioServer.get_bus_peak_volume_left_db(vb, 0)
	print("HOLD playing_while_paused=", p.playing, " pos_at_pause~", a, " +0.3s=", b, " +1.3s=", c, " peak_play=", pk_play, " peak_paused=", pk_paused)
	p.stream_paused = false
	await wait_s(0.5)
	var d := pos()
	print("RESUME pos after 0.5 s=", d, " advance=", d - c)
	# 2. time_scale
	Engine.time_scale = 0.25
	var t0 := pos()
	await wait_s(1.0)
	print("TIME_SCALE 0.25: advance over 1.0 s wall=", pos() - t0)
	Engine.time_scale = 1.0
	# 3. tree pause, INHERIT
	get_tree().paused = true
	var t1 := pos()
	await wait_s(1.0)
	var t2 := pos()
	print("TREE_PAUSED inherit: advance=", t2 - t1, " stream_paused=", p.stream_paused, " playing=", p.playing)
	get_tree().paused = false
	await wait_s(0.3)
	var t3 := pos()
	await wait_s(0.5)
	print("TREE_UNPAUSED advance over 0.5=", pos() - t3)
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	t1 = pos()
	await wait_s(1.0)
	print("TREE_PAUSED always: advance=", pos() - t1)
	get_tree().paused = false
	# 4. pitch
	p.stop()
	p.stream = T.sine(440.0, 44100, 0.5, 20.0, false)
	p.play()
	for ps in [0.5, 2.0, 0.2]:
		p.pitch_scale = ps
		await wait_s(0.3)
		var q0 := pos()
		await wait_s(1.0)
		print("PITCH ", ps, " advance over 1.0 s=", pos() - q0)
	p.pitch_scale = 0.0
	print("PITCH set 0 reads ", p.pitch_scale)
	p.pitch_scale = 0.001
	print("PITCH set 0.001 reads ", p.pitch_scale)
	p.pitch_scale = 0.01
	print("PITCH set 0.01 reads ", p.pitch_scale)
	p.pitch_scale = 1.0
	# cost: 38 players pitch + volume per frame
	var ps2: Array[AudioStreamPlayer] = []
	for i in 38:
		var x := AudioStreamPlayer.new()
		x.stream = T.sine(220.0 + i, 22050, 0.01, 1.0, true)
		add_child(x)
		x.play()
		ps2.append(x)
	await wait_s(0.2)
	var t_us := Time.get_ticks_usec()
	for k in 100:
		for x in ps2:
			x.pitch_scale = 0.5 + 0.001 * k
	var per := float(Time.get_ticks_usec() - t_us) / 100.0
	t_us = Time.get_ticks_usec()
	for k in 100:
		for x in ps2:
			x.stream_paused = (k % 2 == 0)
	var per2 := float(Time.get_ticks_usec() - t_us) / 100.0
	print("COST pitch_scale x38 per frame us=", per, " stream_paused x38 toggle us=", per2)
	get_tree().quit()
