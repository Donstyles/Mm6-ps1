# PROTOTYPE - NOT FOR PRODUCTION
# Candidate A: one bus per voice with an AudioEffectPanner, sending to a shared Dry bus.
extends Rig

const LEANS := [-1.0, -0.5, 0.0, 0.5, 1.0]


func _ready() -> void:
	print("[A] movie=%s mix_rate=%d" % [movie(), AudioServer.get_mix_rate()])
	var dry := make_bus("Dry")
	var vb := make_bus("V0", &"Dry")
	var panner := AudioEffectPanner.new()
	AudioServer.add_bus_effect(vb, panner)
	capture_on(dry)
	var p := AudioStreamPlayer.new()
	p.bus = &"V0"
	p.stream = Tones.sine(440.0, 44100, 0.5)
	add_child(p)
	p.play()

	# 1. Lean table, 440 Hz, peak 0.5 mono.
	print("[A] lean table (440 Hz sine, mono, peak 0.5 in):")
	print("| pan | peak L | peak R | RMS L | RMS R | L dB | R dB | L^2+R^2 (RMS, power vs centre) |")
	var centre_pow := 0.0
	var rows := []
	for lean in LEANS:
		panner.pan = lean
		var s := await measure(8, 4)
		rows.append([lean, s])
		if lean == 0.0:
			centre_pow = s.rms_l * s.rms_l + s.rms_r * s.rms_r
	for r in rows:
		var s: Dictionary = r[1]
		var pw: float = s.rms_l * s.rms_l + s.rms_r * s.rms_r
		print("| %+.1f | %.4f | %.4f | %.4f | %.4f | %.2f | %.2f | %.2f dB |" % [r[0], s.peak_l, s.peak_r, s.rms_l, s.rms_r, Tones.db(s.rms_l), Tones.db(s.rms_r), Tones.db(pw / centre_pow) / 2.0])

	# 2. Smoothing, with a DC stream so each output sample is the gain itself.
	p.stream = dc(0.5)
	p.play()
	panner.pan = 0.0
	await step(4)
	reset()
	await step(2)
	AudioServer.set_bus_volume_db(vb, -20.0)
	await step(4)
	_report("bus volume_db 0 -> -20 dB in one call (L)", chan(rec, false), 0.5, 0.05)
	AudioServer.set_bus_volume_db(vb, 0.0)
	await step(4)
	reset()
	await step(2)
	panner.pan = 1.0
	await step(4)
	_report("panner pan 0 -> +1 in one call (L)", chan(rec, false), 0.5, 0.0)
	_report("panner pan 0 -> +1 in one call (R)", chan(rec, true), 0.5, 1.0)
	panner.pan = 0.0
	await step(4)
	reset()
	await step(2)
	p.volume_db = -20.0
	await step(4)
	_report("player volume_db 0 -> -20 dB in one call (L)", chan(rec, false), 0.5, 0.05)
	p.volume_db = 0.0
	await step(4)
	# Per-frame staircases: 1 dB a frame for 20 frames, and pan 0.05 a frame for 20 frames.
	reset()
	await step(1)
	for i in 20:
		AudioServer.set_bus_volume_db(vb, -float(i + 1))
		await step(1)
	await step(2)
	_report("bus volume -1 dB every frame for 20 frames (L)", chan(rec, false), 0.5, 0.5 * pow(10.0, -1.0))
	AudioServer.set_bus_volume_db(vb, 0.0)
	await step(4)
	reset()
	await step(1)
	for i in 20:
		panner.pan = 0.05 * (i + 1)
		await step(1)
	await step(2)
	_report("pan +0.05 every frame for 20 frames (L)", chan(rec, false), 0.5, 0.0)
	panner.pan = 0.0
	await step(4)
	reset()
	await step(1)
	for i in 20:
		p.volume_db = -float(i + 1)
		await step(1)
	await step(2)
	_report("player volume -1 dB every frame for 20 frames (L)", chan(rec, false), 0.5, 0.05)
	p.volume_db = 0.0

	# 3. Room send by a twin player on a second bus: are two play() calls in one frame sample-aligned?
	p.stop()
	var vb2 := make_bus("V0wet", &"Dry")
	var pan2 := AudioEffectPanner.new()
	AudioServer.add_bus_effect(vb2, pan2)
	panner.pan = -1.0
	pan2.pan = 1.0
	var noise := _noise(44100)
	var p2 := AudioStreamPlayer.new()
	p2.bus = &"V0wet"
	add_child(p2)
	p.stream = noise
	p2.stream = noise
	var lags := []
	for trial in 5:
		await step(3)
		reset()
		p.play()
		p2.play()
		await step(10)
		lags.append(_best_lag(chan(rec, false), chan(rec, true), 2048))
		p.stop()
		p2.stop()
	print("[A] twin players started in one frame, lag R vs L in samples over 5 trials: ", lags)
	# Same, but the twin starts one frame later with seek to the first one's position.
	var lags2 := []
	for trial in 3:
		await step(3)
		reset()
		p.play()
		await step(1)
		p2.play(p.get_playback_position() + AudioServer.get_time_since_last_mix())
		await step(10)
		lags2.append(_best_lag(chan(rec, false), chan(rec, true), 4096))
		p.stop()
		p2.stop()
	print("[A] twin started a frame later at get_playback_position()+time_since_last_mix, lag samples: ", lags2)
	get_tree().quit()


func _report(label: String, vals: PackedFloat32Array, from: float, to: float) -> void:
	var t := transition(vals, from, to, 0.003)
	var mstep := 0.0
	print("[A] %s: first change at sample %d, settled at %d, ramp %d samples (%.2f ms), largest sample-to-sample step %.5f (whole jump %.4f)" % [label, t.first_change, t.settled_at, t.ramp_samples, t.ramp_samples * 1000.0 / AudioServer.get_mix_rate(), t.max_step, absf(to - from)])


func _noise(n: int) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		data.encode_s16(i * 2, rng.randi_range(-12000, 12000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = AudioServer.get_mix_rate()
	w.data = data
	return w


## Lag (in samples) of b against a with the least squared difference, searched +-maxlag.
func _best_lag(a: PackedFloat32Array, b: PackedFloat32Array, maxlag: int) -> int:
	# Use a window from the middle of the recording where both are sounding.
	var start := a.size() / 3
	var length := mini(2000, a.size() / 4)
	var best := 0
	var best_e := INF
	for lag in range(-maxlag, maxlag + 1, 1):
		var e := 0.0
		for i in range(0, length, 4):
			var j := start + i + lag
			if j < 0 or j >= b.size():
				e += 1.0
				continue
			var d := a[start + i] - b[j]
			e += d * d
		if e < best_e:
			best_e = e
			best = lag
	return best
