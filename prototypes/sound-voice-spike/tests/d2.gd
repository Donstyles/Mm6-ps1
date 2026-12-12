# PROTOTYPE - NOT FOR PRODUCTION
# Follow-ups: polyphonic per-stream bus with an explicit playback type; a GDScript AudioEffect on its own.
extends Rig


func _ready() -> void:
	var arg := OS.get_cmdline_user_args()
	if arg.size() > 1 and arg[1] == "gdeffect":
		capture_on(0)
		var eff = load("res://tests/gd_effect.gd").new()
		var b := make_bus("FxTest")
		AudioServer.add_bus_effect(b, eff)
		var tp := AudioStreamPlayer.new()
		tp.stream = Tones.sine(440.0, 44100, 0.5)
		tp.bus = &"FxTest"
		add_child(tp)
		print("[D2] playing through a GDScript AudioEffect...")
		tp.play()
		var st := await measure(10, 10)
		print("[D2] output through the GDScript effect: ", st)
		print("[D2] survived 20 frames with the GDScript effect, _instantiate calls=%d, _process calls=%d" % [eff.calls, eff.process_calls])
		get_tree().quit()
		return
	capture_on(0)
	var b := make_bus("R")
	var pn := AudioEffectPanner.new()
	pn.pan = 1.0
	AudioServer.add_bus_effect(b, pn)
	var player := AudioStreamPlayer.new()
	var poly := AudioStreamPolyphonic.new()
	player.stream = poly
	add_child(player)
	player.play()
	await step(1)
	var pb := player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	var tone := Tones.sine(440.0, 44100, 0.5)
	for t in [AudioServer.PLAYBACK_TYPE_DEFAULT, AudioServer.PLAYBACK_TYPE_STREAM, AudioServer.PLAYBACK_TYPE_SAMPLE]:
		var id := pb.play_stream(tone, 0.0, 0.0, 1.0, t, &"R")
		var s := await measure(6, 4)
		print("[D2] play_stream type=%d bus=R(pan +1): id=%d peakL=%.4f peakR=%.4f" % [t, id, s.peak_l, s.peak_r])
		pb.stop_stream(id)
		await step(3)
	player.bus = &"R"
	var id2 := pb.play_stream(tone)
	var s2 := await measure(6, 4)
	print("[D2] whole polyphonic player moved to bus R: peakL=%.4f peakR=%.4f" % [s2.peak_l, s2.peak_r])
	get_tree().quit()
