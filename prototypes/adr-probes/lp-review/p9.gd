# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize():
	var f := FakeParty2.new(); var h := Hud2.new(); h.setup(f); f.fire()
	print("abstract-base signal reaches listener: ", h.seen)
	print("phases ", FL2.PHASES)
	var sub := SubViewport.new(); root.add_child(sub)
	print("sub.world_3d null? ", sub.world_3d == null, " find_world_3d null? ", sub.find_world_3d() == null)
	# tween paused + custom_step
	var n := Node3D.new(); root.add_child(n)
	var tw := n.create_tween(); tw.tween_property(n, "position:x", 10.0, 1.0); tw.pause()
	tw.custom_step(0.5)
	print("tween x after custom_step 0.5 while paused: ", n.position.x)
	# audio capture under headless fixed-fps
	AudioServer.add_bus(); var b := AudioServer.bus_count - 1; AudioServer.set_bus_name(b, "Cap")
	var cap := AudioEffectCapture.new(); AudioServer.add_bus_effect(b, cap)
	AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count-1, "Cap")
	print("duplicate bus name became: ", AudioServer.get_bus_name(AudioServer.bus_count-1))
	var gen := AudioStreamGenerator.new(); gen.mix_rate = 44100.0
	var pl := AudioStreamPlayer.new(); pl.stream = gen; pl.bus = "Cap"; root.add_child(pl); pl.play()
	var pb := pl.get_stream_playback() as AudioStreamGeneratorPlayback
	for i in 4410: pb.push_frame(Vector2(0.5,0.5))
	_run(cap)
func _run(cap):
	for i in 30: await process_frame
	print("after 30 frames (fixed-fps): capture frames available = ", cap.get_frames_available())
	await create_timer(0.4).timeout
	print("after 0.4 s wall: ", cap.get_frames_available())
	quit(0)
