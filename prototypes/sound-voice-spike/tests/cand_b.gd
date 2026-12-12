# PROTOTYPE - NOT FOR PRODUCTION
# Candidate B: AudioStreamPlayer2D placed by the game so the engine's panning gives the wanted lean.
extends Rig


func _ready() -> void:
	var vp_size := get_viewport().get_visible_rect().size
	print("[B] movie=%s viewport=%s 2d_panning_strength=%s" % [movie(), vp_size, ProjectSettings.get_setting("audio/general/2d_panning_strength")])
	capture_on(0)
	var p := AudioStreamPlayer2D.new()
	p.stream = Tones.sine(440.0, 44100, 0.5)
	p.attenuation = 0.0
	p.max_distance = 1.0e9
	p.panning_strength = 1.0
	add_child(p)
	p.position = Vector2.ZERO
	p.play()
	var base := await measure(6, 4)
	print("[B] no listener node, player at origin: ", _row(base))
	p.position = Vector2(vp_size.x * 0.5, 0)
	print("[B] no listener node, player at x=+w/2: ", _row(await measure(6, 4)))

	var listener := AudioListener2D.new()
	add_child(listener)
	listener.make_current()
	print("[B] AudioListener2D current=%s" % listener.is_current())
	print("| x offset (in viewport widths) | panning_strength | peak L | peak R | RMS L | RMS R |")
	for strength in [1.0, 2.0]:
		p.panning_strength = strength
		for k in [-1.0, -0.5, -0.25, 0.0, 0.25, 0.5, 1.0, 2.0]:
			p.position = Vector2(vp_size.x * k, 0)
			var s := await measure(6, 4)
			print("| %+.2f | %.1f | %.4f | %.4f | %.4f | %.4f |" % [k, strength, s.peak_l, s.peak_r, s.rms_l, s.rms_r])
	p.panning_strength = 1.0
	print("[B] loudness untouched? attenuation=0, max_distance=1e9, straight ahead (y offset only):")
	for d in [0.0, 100.0, 10000.0, 1.0e6]:
		p.position = Vector2(0, -d)
		print("  y=-%s: %s" % [d, _row(await measure(6, 4))])
	p.attenuation = 1.0
	p.max_distance = 2000.0
	p.position = Vector2(0, -1000.0)
	print("[B] for contrast attenuation=1 max_distance=2000 at 1000 px: ", _row(await measure(6, 4)))
	p.attenuation = 0.0
	p.max_distance = 1.0e9

	# Smoothing of a position jump, DC input.
	p.stream = dc(0.5)
	p.play()
	p.position = Vector2.ZERO
	await step(4)
	reset()
	await step(2)
	p.position = Vector2(vp_size.x * 10.0, 0)
	await step(4)
	var t := transition(chan(rec, false), 0.25, 0.0, 0.003)
	print("[B] position jump centre -> far right, L channel (0.25 -> 0): ", t)
	var firsts := []
	for m in marks:
		firsts.append("%.3f" % rec[mini(m, rec.size() - 1)].x)
	print("[B] L at the start of each stepped frame: ", firsts, " marks=", marks)
	get_tree().quit()


func _row(s: Dictionary) -> String:
	return "peakL=%.4f peakR=%.4f rmsL=%.4f rmsR=%.4f" % [s.peak_l, s.peak_r, s.rms_l, s.rms_r]
