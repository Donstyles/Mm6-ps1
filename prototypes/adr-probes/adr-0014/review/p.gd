# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _mk(v: float) -> Animation:
	var a := Animation.new(); a.length = 1.0
	var t := a.add_track(Animation.TYPE_VALUE); a.track_set_path(t, NodePath("N:position:x"))
	a.track_insert_key(t, 0.0, v); a.track_insert_key(t, 1.0, v)
	return a
func _initialize() -> void:
	var root := Node3D.new(); var n := Node3D.new(); n.name = "N"; root.add_child(n)
	var ap := AnimationPlayer.new(); root.add_child(ap)
	get_root().add_child(root)
	var lib := AnimationLibrary.new(); lib.add_animation(&"a", _mk(0.0)); lib.add_animation(&"b", _mk(10.0))
	ap.add_animation_library(&"", lib)
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	ap.play(&"a"); ap.advance(0.1)
	print("a: ", n.position.x)
	ap.play(&"b", 0.0)
	for i in 5:
		ap.seek(0.1 + 0.05 * i, true)
		print("seek-only ", i, " x=", n.position.x)
	ap.advance(0.0)
	print("after advance(0) x=", n.position.x)
	ap.advance(0.1); print("after advance(0.1) x=", n.position.x, " pos=", ap.current_animation_position)
	ap.advance(0.1); print("after advance(0.1) x=", n.position.x, " pos=", ap.current_animation_position)
	# death pose held: non-loop clip sought past end
	ap.play(&"b"); ap.seek(5.0, true); print("seek past end pos=", ap.current_animation_position, " playing=", ap.is_playing())
	quit()
