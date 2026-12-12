# PROTOTYPE - NOT FOR PRODUCTION
# The room send as the GDD words it (rule 14: every room-taking voice feeds one shared echo at its heard level):
# voice bus (panner) -> Room bus (one AudioEffectReverb, dry 1) -> Master with an AudioEffectHardLimiter.
extends Rig


func _ready() -> void:
	print("[R] movie=%s" % movie())
	var room := make_bus("Room")
	var rv := AudioEffectReverb.new()
	rv.dry = 1.0
	rv.wet = 0.0
	AudioServer.add_bus_effect(room, rv)
	var dry := make_bus("Dry")
	var v := make_bus("V0", &"Room")
	var pn := AudioEffectPanner.new()
	pn.pan = 1.0
	AudioServer.add_bus_effect(v, pn)
	capture_on(0)
	var p := AudioStreamPlayer.new()
	p.stream = Tones.sine(440.0, 44100, 0.25)
	p.bus = &"V0"
	add_child(p)
	p.play()
	print("[R] voice pan +1 through Room reverb dry=1 wet=0: ", _row(await measure(10, 10)))
	rv.wet = pow(10.0, -12.0 / 20.0)
	print("[R] same, wet=-12 dB (Stone hall): ", _row(await measure(20, 20)))
	AudioServer.set_bus_send(v, &"Dry")
	print("[R] set_bus_send(V0 -> Dry) at run time: ", _row(await measure(20, 30)))
	AudioServer.set_bus_send(v, &"Room")
	# wet change smoothing: stop the voice, play a DC... reverb of DC is unclear, so step the wet with the tone and look at the envelope.
	rv.wet = 0.0
	await step(30)
	reset()
	await step(2)
	rv.wet = 1.0
	await step(6)
	var l := chan(rec, true)
	var env := []
	for k in range(0, mini(l.size(), 8 * 800), 400):
		var m := 0.0
		for i in range(k, mini(k + 400, l.size())):
			m = maxf(m, absf(l[i]))
		env.append("%.3f" % m)
	print("[R] R-channel envelope (peak per 400 samples) as reverb wet steps 0 -> 1 at sample ~1600: ", env)

	# Limiter on Master: four voices of 0.5 in phase at the centre sum to 2.0.
	p.stop()
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	AudioServer.add_bus_effect(0, lim, 0)
	var ps := []
	for i in 4:
		var q := AudioStreamPlayer.new()
		q.stream = Tones.sine(440.0, 44100, 0.5)
		add_child(q)
		ps.append(q)
	for q in ps:
		q.play()
	var s := await measure(20, 20)
	print("[R] 4 x 0.5 in phase with AudioEffectHardLimiter ceiling -1 dB (0.891): ", _row(s))
	AudioServer.set_bus_effect_enabled(0, 0, false)
	print("[R] same with the limiter disabled: ", _row(await measure(10, 5)))
	get_tree().quit()


func _row(s: Dictionary) -> String:
	return "peakL=%.4f peakR=%.4f rmsL=%.4f rmsR=%.4f" % [s.peak_l, s.peak_r, s.rms_l, s.rms_r]
