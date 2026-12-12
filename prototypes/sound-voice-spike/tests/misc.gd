# PROTOTYPE - NOT FOR PRODUCTION
# finished timing, playback position accuracy, and what happens to a voice when buses are removed.
extends Rig

var frame := 0
var fin_frame := -1
var fin_usec := 0


func _process(_d: float) -> void:
	frame += 1


func _ready() -> void:
	print("[M] movie=%s mix_rate=%d" % [movie(), AudioServer.get_mix_rate()])
	capture_on(0)
	# 1. finished
	print("| tone length s | frames from play() to finished | expected at 60 fps | ms from play() (wall) |")
	for length in [0.1, 0.25, 0.5, 1.0]:
		var p := AudioStreamPlayer.new()
		p.stream = Tones.sine(440.0, 44100, 0.3, length, false)
		add_child(p)
		p.finished.connect(_on_fin)
		await step(2)
		fin_frame = -1
		var f0 := frame
		var u0 := Time.get_ticks_usec()
		p.play()
		var guard := 0
		while fin_frame < 0 and guard < 600:
			await step(1)
			guard += 1
		print("| %.2f | %d | %.1f | %.1f |" % [length, fin_frame - f0, length * 60.0, (fin_usec - u0) / 1000.0])
		p.queue_free()

	# 2. playback position + time since last mix against elapsed time
	var lp := AudioStreamPlayer.new()
	lp.stream = Tones.sine(440.0, 44100, 0.3, 10.0, false)
	add_child(lp)
	await step(2)
	var u0 := Time.get_ticks_usec()
	var f0 := frame
	lp.play()
	var errs := PackedFloat32Array()
	var errs_raw := PackedFloat32Array()
	for i in 120:
		await step(1)
		var truth := (Time.get_ticks_usec() - u0) / 1e6 if not movie() else (frame - f0) / 60.0
		var pos := lp.get_playback_position()
		errs.append(pos + AudioServer.get_time_since_last_mix() - truth)
		errs_raw.append(pos - truth)
	print("[M] position error, pos+since_last_mix - true elapsed: ", _spread(errs))
	print("[M] position error, pos alone - true elapsed: ", _spread(errs_raw))
	lp.stop()

	# 3. buses removed while a voice plays
	var x := make_bus("X")
	var v := make_bus("V")
	var pn := AudioEffectPanner.new()
	pn.pan = 1.0
	AudioServer.add_bus_effect(v, pn)
	var p := AudioStreamPlayer.new()
	p.stream = Tones.sine(440.0, 44100, 0.25)
	p.bus = &"V"
	add_child(p)
	p.play()
	print("[M] before: V index=%d, %s" % [AudioServer.get_bus_index(&"V"), _row(await measure(6, 3))])
	AudioServer.remove_bus(x)
	print("[M] after removing bus X below it: V index=%d player.bus=%s playing=%s %s" % [AudioServer.get_bus_index(&"V"), p.bus, p.playing, _row(await measure(6, 3))])
	AudioServer.set_bus_name(AudioServer.get_bus_index(&"V"), "V2")
	print("[M] after renaming V to V2: player.bus=%s playing=%s %s" % [p.bus, p.playing, _row(await measure(6, 3))])
	AudioServer.set_bus_name(AudioServer.get_bus_index(&"V2"), "V")
	AudioServer.remove_bus(AudioServer.get_bus_index(&"V"))
	print("[M] after removing its own bus V: player.bus=%s playing=%s %s" % [p.bus, p.playing, _row(await measure(6, 3))])
	var nv := make_bus("V")
	var pn2 := AudioEffectPanner.new()
	pn2.pan = -1.0
	AudioServer.add_bus_effect(nv, pn2)
	print("[M] after a new bus named V (pan -1) is made: player.bus=%s playing=%s %s" % [p.bus, p.playing, _row(await measure(6, 3))])
	get_tree().quit()


func _on_fin() -> void:
	fin_frame = frame
	fin_usec = Time.get_ticks_usec()


func _spread(a: PackedFloat32Array) -> String:
	var mn := INF
	var mx := -INF
	var s := 0.0
	for e in a:
		mn = minf(mn, e)
		mx = maxf(mx, e)
		s += e
	return "mean %.2f ms, min %.2f ms, max %.2f ms, spread %.2f ms (n=%d)" % [s / a.size() * 1000, mn * 1000, mx * 1000, (mx - mn) * 1000, a.size()]


func _row(s: Dictionary) -> String:
	return "peakL=%.4f peakR=%.4f" % [s.peak_l, s.peak_r]
