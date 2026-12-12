# PROTOTYPE - NOT FOR PRODUCTION
# Candidate C: the game mixes its own voices in GDScript and pushes stereo frames to one AudioStreamGenerator.
# Args: -- cand_c bench          (cost of the mixing loop only)
#       -- cand_c run <rate> <target_ms> <voices> [seconds]   (live generator, counts underruns)
extends Rig

const ROOT2 := 1.4142135623730951


class Voice:
	var data: PackedFloat32Array
	var pos := 0.0
	var step := 1.0
	var gain := 0.0
	var prev_gain := 0.0
	var pan := 0.0
	var prev_pan := 0.0


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 1 and a[1] == "run":
		await _run(int(a[2]), float(a[3]), int(a[4]), float(a[5]) if a.size() > 5 else 5.0)
	else:
		_bench()
	get_tree().quit()


func _make_voices(n: int, rate: int, pitched: bool) -> Array[Voice]:
	var vs: Array[Voice] = []
	for i in n:
		var v := Voice.new()
		var d := PackedFloat32Array()
		d.resize(rate)
		var hz := 220.0 + 20.0 * i
		for k in rate:
			d[k] = sin(TAU * hz * k / rate) * 0.03
		v.data = d
		v.step = 1.0 + 0.013 * (i % 5) if pitched else 1.0
		v.gain = 0.5
		v.prev_gain = 0.5
		v.pan = -0.8 + 1.6 * i / maxf(n - 1, 1)
		v.prev_pan = v.pan
		vs.append(v)
	return vs


## Mix `frames` stereo frames. Gain and pan move in a straight line across the block (no step, no click).
## Pan law here: equal power, l = sqrt2*cos((pan+1)pi/4), r = sqrt2*sin((pan+1)pi/4), so the centre is 1 on each side.
## With its own mixer the law is the game's choice; this one only sets a realistic cost.
func mix(vs: Array[Voice], frames: int, interp: bool) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(frames)
	var inv := 1.0 / frames
	for v in vs:
		var d := v.data
		var size := d.size()
		var g0 := v.prev_gain
		var g1 := v.gain
		# equal-power gains at block start and end
		var a0 := (v.prev_pan + 1.0) * PI * 0.25
		var a1 := (v.pan + 1.0) * PI * 0.25
		var l0 := g0 * cos(a0) * ROOT2
		var r0 := g0 * sin(a0) * ROOT2
		var dl := (g1 * cos(a1) * ROOT2 - l0) * inv
		var dr := (g1 * sin(a1) * ROOT2 - r0) * inv
		var pos := v.pos
		var stp := v.step
		if interp:
			for i in frames:
				var ip := int(pos)
				var fr := pos - ip
				var s0 := d[ip]
				var s := s0 + (d[(ip + 1) % size] - s0) * fr
				out[i] += Vector2(s * l0, s * r0)
				l0 += dl
				r0 += dr
				pos += stp
				if pos >= size:
					pos -= size
		else:
			var ip := int(pos)
			for i in frames:
				var s := d[ip]
				out[i] += Vector2(s * l0, s * r0)
				l0 += dl
				r0 += dr
				ip += 1
				if ip >= size:
					ip = 0
			pos = ip
		v.pos = pos
		v.prev_gain = g1
		v.prev_pan = v.pan
	return out


## Variant: the engine resamples each voice (AudioStreamPlayback.mix_audio), GDScript only applies gain and pan.
func mix_native(pbs: Array[AudioStreamPlayback], frames: int, rate_scale: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(frames)
	var k := 0
	for pb in pbs:
		var src := pb.mix_audio(rate_scale, frames)
		var l := 0.4 + 0.01 * k
		var r := 0.6 - 0.01 * k
		for i in frames:
			var s := src[i]
			out[i] += Vector2(s.x * l, s.y * r)
		k += 1
	return out


func _bench() -> void:
	print("[C] bench: GDScript mixing cost per 60 fps frame (mean of 60 frames, after 10 warm-up)")
	print("| out rate | voices | frames per 1/60 s | resampling | mean us | share of 16.6 ms |")
	for rate: int in [22050, 44100]:
		var fpf := int(ceil(rate / 60.0))
		for n: int in [16, 24, 32]:
			for interp: bool in [false, true]:
				var vs := _make_voices(n, rate, interp)
				for w in 10:
					mix(vs, fpf, interp)
				var t0 := Time.get_ticks_usec()
				for f in 60:
					var buf := mix(vs, fpf, interp)
				var us := (Time.get_ticks_usec() - t0) / 60.0
				print("| %d | %d | %d | %s | %.0f | %.1f%% |" % [rate, n, fpf, "linear interp, pitch" if interp else "none (step 1)", us, us / 166.67])
			# native resample + GDScript gain/pan
			var pbs: Array[AudioStreamPlayback] = []
			var st := Tones.sine(440.0, 22050, 0.03)
			for i in n:
				var pb := st.instantiate_playback()
				pb.start(0.0)
				pbs.append(pb)
			var scale: float = 22050.0 / float(rate)
			for w in 10:
				mix_native(pbs, fpf, scale)
			var t1 := Time.get_ticks_usec()
			for f in 60:
				mix_native(pbs, fpf, scale)
			var us2 := (Time.get_ticks_usec() - t1) / 60.0
			print("| %d | %d | %d | engine mix_audio + GDScript gain/pan | %.0f | %.1f%% |" % [rate, n, fpf, us2, us2 / 166.67])


func _run(rate: int, target_ms: float, n: int, secs: float) -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = rate
	gen.buffer_length = maxf(target_ms / 1000.0 * 2.0, 0.02)
	var p := AudioStreamPlayer.new()
	p.stream = gen
	add_child(p)
	capture_on(0)
	p.play()
	await step(1)
	var gp := p.get_stream_playback() as AudioStreamGeneratorPlayback
	var vs := _make_voices(n, rate, false)
	var target := int(rate * target_ms / 1000.0)
	var frames_seen := 0
	var t0 := Time.get_ticks_usec()
	var mix_us := 0
	var start_skips := gp.get_skips()
	var cap_total := 0
	var ringbuf_frames := gp.get_frames_available()
	while (Time.get_ticks_usec() - t0) / 1e6 < secs if not movie() else frames_seen < int(secs * 60):
		# keep `target` frames queued: queued = capacity - available
		var capacity := ringbuf_frames
		var queued := capacity - gp.get_frames_available()
		var need := target - queued
		if need > 0:
			var m0 := Time.get_ticks_usec()
			gp.push_buffer(mix(vs, need, false))
			mix_us += Time.get_ticks_usec() - m0
		await get_tree().process_frame
		frames_seen += 1
		cap_total += cap.get_frames_available()
		cap.clear_buffer()
	print("[C] RESULT run movie=%s driver_rate=%d gen_rate=%d target=%.0f ms (%d frames) capacity=%d voices=%d frames=%d skips=%d mix_us_per_frame=%.0f" % [movie(), AudioServer.get_mix_rate(), rate, target_ms, target, ringbuf_frames, n, frames_seen, gp.get_skips() - start_skips, float(mix_us) / frames_seen])
