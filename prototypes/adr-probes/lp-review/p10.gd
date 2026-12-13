# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize(): _go()
func _go():
	await process_frame
	var sub := SubViewport.new(); root.add_child(sub)
	print("sub.world_3d null? ", sub.world_3d == null, " find_world_3d null? ", sub.find_world_3d() == null, " same as root's? ", sub.find_world_3d() == root.find_world_3d())
	var n := Node3D.new(); root.add_child(n)
	var tw := n.create_tween(); tw.tween_property(n, "position:x", 10.0, 1.0); tw.pause()
	var r1 := tw.custom_step(0.5)
	print("paused tween custom_step 0.5 -> x=", n.position.x, " returned ", r1)
	await process_frame; await process_frame
	print("after 2 more frames, still x=", n.position.x)
	AudioServer.add_bus(); var b := AudioServer.bus_count - 1; AudioServer.set_bus_name(b, "Cap")
	var cap := AudioEffectCapture.new(); AudioServer.add_bus_effect(b, cap)
	var gen := AudioStreamGenerator.new(); gen.mix_rate = 44100.0; gen.buffer_length = 0.5
	var pl := AudioStreamPlayer.new(); pl.stream = gen; pl.bus = "Cap"; root.add_child(pl); pl.play()
	var pb := pl.get_stream_playback() as AudioStreamGeneratorPlayback
	for i in 20000: pb.push_frame(Vector2(0.5,0.5))
	for i in 30: await process_frame
	print("after 30 frames, fixed-fps: capture frames = ", cap.get_frames_available())
	var t0 := Time.get_ticks_msec()
	while cap.get_frames_available() == 0 and Time.get_ticks_msec() - t0 < 1500: await process_frame
	print("frames appeared after wall ms: ", Time.get_ticks_msec() - t0, " capture frames = ", cap.get_frames_available())
	quit(0)
