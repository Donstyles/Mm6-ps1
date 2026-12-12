# PROTOTYPE - NOT FOR PRODUCTION
# Cost of N voices per mechanism. Args: -- cost <config> <voices> [seconds]
# configs: none, plain, a1 (bus+panner), a2 (bus+panner+reverb), atwin (2 buses+panners per voice, wet to one reverb), b2d, poly
extends Node

var cfg := "none"
var n := 32
var seconds := 6.0
var players: Array = []
var panners: Array[AudioEffectPanner] = []
var bus_idx: Array[int] = []
var poly_pb: AudioStreamPlaybackPolyphonic
var poly_ids: Array[int] = []
var upd_us: Array[int] = []
var frame := 0
var cpu0 := 0.0
var t0 := 0


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 1: cfg = a[1]
	if a.size() > 2: n = int(a[2])
	if a.size() > 3: seconds = float(a[3])
	Engine.max_fps = 60
	var tone := Tones.sine(440.0, 22050, 0.02)
	var dry := Rig.make_bus("Dry")
	var room := Rig.make_bus("Room")
	var rv := AudioEffectReverb.new()
	rv.wet = 0.3
	rv.dry = 0.0
	AudioServer.add_bus_effect(room, rv)
	var b0 := Time.get_ticks_usec()
	match cfg:
		"a1", "a2", "atwin":
			for i in n:
				var b := Rig.make_bus("V%d" % i, &"Dry")
				var pn := AudioEffectPanner.new()
				AudioServer.add_bus_effect(b, pn)
				if cfg == "a2":
					var r := AudioEffectReverb.new()
					r.wet = 0.2
					AudioServer.add_bus_effect(b, r)
				panners.append(pn)
				bus_idx.append(b)
				if cfg == "atwin":
					var bw := Rig.make_bus("W%d" % i, &"Room")
					var pw := AudioEffectPanner.new()
					AudioServer.add_bus_effect(bw, pw)
					panners.append(pw)
					bus_idx.append(bw)
	var bus_us := Time.get_ticks_usec() - b0
	var play_us := 0
	match cfg:
		"plain", "a1", "a2", "atwin":
			var count := n * (2 if cfg == "atwin" else 1)
			for i in count:
				var p := AudioStreamPlayer.new()
				p.stream = tone
				p.bus = &"Master" if cfg == "plain" else AudioServer.get_bus_name(bus_idx[i])
				add_child(p)
				players.append(p)
			var p0 := Time.get_ticks_usec()
			for p in players:
				p.play()
			play_us = Time.get_ticks_usec() - p0
		"b2d":
			var l := AudioListener2D.new()
			add_child(l)
			l.make_current()
			for i in n:
				var p := AudioStreamPlayer2D.new()
				p.stream = tone
				p.attenuation = 0.0
				p.max_distance = 1.0e9
				add_child(p)
				players.append(p)
			var p0 := Time.get_ticks_usec()
			for p in players:
				p.play()
			play_us = Time.get_ticks_usec() - p0
		"poly":
			var p := AudioStreamPlayer.new()
			var ps := AudioStreamPolyphonic.new()
			ps.polyphony = maxi(n, 1)
			p.stream = ps
			add_child(p)
			p.play()
			poly_pb = p.get_stream_playback()
			var p0 := Time.get_ticks_usec()
			for i in n:
				poly_ids.append(poly_pb.play_stream(tone, 0.0, 0.0, 1.0))
			play_us = Time.get_ticks_usec() - p0
	print("[cost] cfg=%s voices=%d buses=%d make_buses_us=%d play_all_us=%d" % [cfg, n, AudioServer.bus_count, bus_us, play_us])
	await get_tree().create_timer(0.5).timeout
	cpu0 = _cpu()
	t0 = Time.get_ticks_usec()


func _process(_d: float) -> void:
	if t0 == 0:
		return
	frame += 1
	var u0 := Time.get_ticks_usec()
	var g := -6.0 + sin(frame * 0.1) * 3.0
	var pan := sin(frame * 0.05) * 0.8
	match cfg:
		"plain":
			for p in players:
				p.volume_db = g
		"a1", "a2", "atwin":
			for i in bus_idx.size():
				AudioServer.set_bus_volume_db(bus_idx[i], g)
				panners[i].pan = pan
		"b2d":
			for p in players:
				p.position = Vector2(pan * 1000.0, 0)
				p.volume_db = g
		"poly":
			for id in poly_ids:
				poly_pb.set_stream_volume(id, g)
	upd_us.append(Time.get_ticks_usec() - u0)
	var el := (Time.get_ticks_usec() - t0) / 1e6
	if el >= seconds:
		var cpu := _cpu() - cpu0
		upd_us.sort()
		var s := 0
		for x in upd_us: s += x
		var alive := 0
		for p in players:
			if p.playing: alive += 1
		if poly_pb:
			for id in poly_ids:
				if poly_pb.is_stream_playing(id): alive += 1
		print("[cost] RESULT cfg=%s voices=%d frames=%d wall=%.2f s cpu=%.2f s (%.1f%% of one core) update_us mean=%.1f median=%d max=%d playing=%d" % [cfg, n, frame, el, cpu, 100.0 * cpu / el, float(s) / upd_us.size(), upd_us[upd_us.size() / 2], upd_us[-1], alive])
		get_tree().quit()


## Process CPU seconds (user + system) from /proc/self/stat.
func _cpu() -> float:
	var f := FileAccess.open("/proc/self/stat", FileAccess.READ)
	var parts := f.get_line().split(")")[1].strip_edges().split(" ")
	# after ")" : state(0) ppid(1) ... utime is field 14 overall -> index 11 here, stime index 12
	return (int(parts[11]) + int(parts[12])) / 100.0
