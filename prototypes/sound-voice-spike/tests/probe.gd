# PROTOTYPE - NOT FOR PRODUCTION
# Does the mixer run under the headless dummy driver? Capture on Master, play a 440 Hz tone.
extends Node


func _ready() -> void:
	var cap := AudioEffectCapture.new()
	cap.buffer_length = 2.0
	AudioServer.add_bus_effect(0, cap)
	var p := AudioStreamPlayer.new()
	p.stream = Tones.sine(440.0, 44100, 0.5)
	add_child(p)
	await get_tree().process_frame
	var t0 := Time.get_ticks_usec()
	p.play()
	var frames_seen := 0
	for i in 60:
		await get_tree().process_frame
		frames_seen += 1
		if i % 10 == 0:
			print("frame %d pos=%.4f since_mix=%.5f to_next=%.5f avail=%d peakL=%.2f peakR=%.2f" % [i, p.get_playback_position(), AudioServer.get_time_since_last_mix(), AudioServer.get_time_to_next_mix(), cap.get_frames_available(), AudioServer.get_bus_peak_volume_left_db(0, 0), AudioServer.get_bus_peak_volume_right_db(0, 0)])
	var el := (Time.get_ticks_usec() - t0) / 1e6
	var n := cap.get_frames_available()
	var buf := cap.get_buffer(n)
	var s := Tones.stats(buf)
	print("elapsed=%.3f s, captured frames=%d (=%.3f s), pushed=%d discarded=%d" % [el, n, n / float(AudioServer.get_mix_rate()), cap.get_pushed_frames(), cap.get_discarded_frames()])
	print("stats ", s)
	get_tree().quit()
