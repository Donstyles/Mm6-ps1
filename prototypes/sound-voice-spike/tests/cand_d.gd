# PROTOTYPE - NOT FOR PRODUCTION
# Candidate D: AudioStreamPolyphonic with a bus chosen per stream, and other 4.7.2 API finds.
extends Rig


func _ready() -> void:
	print("[D] movie=%s" % movie())
	var dry := make_bus("Dry")
	capture_on(dry)
	var buses: Array[AudioEffectPanner] = []
	for i in 2:
		var b := make_bus("V%d" % i, &"Dry")
		var pn := AudioEffectPanner.new()
		AudioServer.add_bus_effect(b, pn)
		buses.append(pn)
	var player := AudioStreamPlayer.new()
	var poly := AudioStreamPolyphonic.new()
	poly.polyphony = 64
	player.stream = poly
	player.bus = &"Dry"
	add_child(player)
	player.play()
	await step(1)
	var pb := player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	print("[D] playback class: ", pb.get_class() if pb else "null")
	buses[0].pan = 1.0
	buses[1].pan = -0.5
	var tone := Tones.sine(440.0, 44100, 0.5)
	var id0 := pb.play_stream(tone, 0.0, 0.0, 1.0, AudioServer.PLAYBACK_TYPE_DEFAULT, &"V0")
	print("[D] stream 0 on bus V0 (pan +1): ", _row(await measure(6, 4)))
	pb.set_stream_volume(id0, -6.0206)
	print("[D] same after set_stream_volume -6.02 dB: ", _row(await measure(6, 4)))
	var id1 := pb.play_stream(tone, 0.0, -6.0206, 1.0, AudioServer.PLAYBACK_TYPE_DEFAULT, &"V1")
	print("[D] plus stream 1 on bus V1 (pan -0.5, -6 dB): ", _row(await measure(6, 4)))
	pb.stop_stream(id0)
	pb.stop_stream(id1)
	var id2 := pb.play_stream(tone, 0.0, 0.0, 1.0, AudioServer.PLAYBACK_TYPE_DEFAULT, &"NoSuchBus")
	print("[D] stream to a bus name that does not exist (id=%d): %s" % [id2, _row(await measure(6, 4))])
	pb.stop_stream(id2)

	# Smoothing of set_stream_volume, DC input.
	var dcs := dc(0.5)
	buses[0].pan = 0.0
	var id3 := pb.play_stream(dcs, 0.0, 0.0, 1.0, AudioServer.PLAYBACK_TYPE_DEFAULT, &"V0")
	await step(4)
	reset()
	await step(2)
	pb.set_stream_volume(id3, -20.0)
	await step(4)
	print("[D] set_stream_volume 0 -> -20 dB, L: ", transition(chan(rec, false), 0.5, 0.05, 0.003))
	reset()
	await step(1)
	for i in 20:
		pb.set_stream_volume(id3, -20.0 + float(i + 1))
		await step(1)
	await step(2)
	print("[D] set_stream_volume +1 dB per frame for 20 frames, L: ", transition(chan(rec, false), 0.05, 0.5, 0.003))
	reset()
	await step(2)
	pb.stop_stream(id3)
	await step(4)
	print("[D] stop_stream on a DC voice at 0.5, L: ", transition(chan(rec, false), 0.5, 0.0, 0.003))

	# Polyphony count: how many streams can sound at once?
	for n in [16, 32, 64, 65]:
		var ids := []
		for i in n:
			ids.append(pb.play_stream(dcs, 0.0, -40.0, 1.0, AudioServer.PLAYBACK_TYPE_DEFAULT, &"V0"))
		await step(3)
		var playing := 0
		var invalid := 0
		for id in ids:
			if id == AudioStreamPlaybackPolyphonic.INVALID_ID:
				invalid += 1
			elif pb.is_stream_playing(id):
				playing += 1
		var s := await measure(3, 0)
		print("[D] asked %d streams (polyphony 64): playing=%d invalid=%d peakL=%.4f (each 0.5 at -40 dB = 0.005)" % [n, playing, invalid, s.peak_l])
		for id in ids:
			if id != AudioStreamPlaybackPolyphonic.INVALID_ID:
				pb.stop_stream(id)
		await step(3)

	# mix_audio: can GDScript pull resampled frames out of a playback?
	var pl := tone.instantiate_playback()
	pl.start(0.0)
	var frames := pl.mix_audio(1.0, 512)
	print("[D] AudioStreamPlayback.mix_audio(1.0, 512) from GDScript gave %d frames, stats %s" % [frames.size(), Tones.stats(frames)])
	var t0 := Time.get_ticks_usec()
	for i in 32:
		pl.mix_audio(0.5, 735)
	print("[D] 32 x mix_audio(735 frames) took %d us" % (Time.get_ticks_usec() - t0))

	# Volume linear on plain player exists?
	var ap := AudioStreamPlayer.new()
	print("[D] AudioStreamPlayer has volume_linear=%s, mix_target values STEREO=%d SURROUND=%d CENTER=%d" % ["volume_linear" in ap, AudioStreamPlayer.MIX_TARGET_STEREO, AudioStreamPlayer.MIX_TARGET_SURROUND, AudioStreamPlayer.MIX_TARGET_CENTER])
	ap.free()

	# HardLimiter exists (architecture section 18 asks)?
	print("[D] AudioEffectHardLimiter class exists=%s, AudioEffectLimiter exists=%s" % [ClassDB.class_exists("AudioEffectHardLimiter"), ClassDB.class_exists("AudioEffectLimiter")])

	# An AudioEffect written in GDScript?
	var scr: GDScript = load("res://tests/gd_effect.gd")
	print("[D] GDScript AudioEffect script loaded=%s can_instantiate=%s" % [scr != null, scr.can_instantiate() if scr else false])
	if scr and scr.can_instantiate():
		var eff = scr.new()
		var b := make_bus("FxTest", &"Master")
		AudioServer.add_bus_effect(b, eff)
		var tp := AudioStreamPlayer.new()
		tp.stream = tone
		tp.bus = &"FxTest"
		add_child(tp)
		tp.play()
		await step(10)
		print("[D] GDScript effect _instantiate calls=%d" % eff.calls)
	get_tree().quit()


func _row(s: Dictionary) -> String:
	return "peakL=%.4f peakR=%.4f rmsL=%.4f rmsR=%.4f" % [s.peak_l, s.peak_r, s.rms_l, s.rms_r]
