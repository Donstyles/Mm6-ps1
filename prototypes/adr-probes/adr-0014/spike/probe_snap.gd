# PROTOTYPE - NOT FOR PRODUCTION
# Probe P6 of ADR-0014: an act's first frame under seek, with and without a blend; a blend out of
# an act into a loop driven by advance; whether the imported model brings its own AnimationPlayer.
# Run: timeout 120 godot --headless --path . -s res://probe_snap.gd
extends SceneTree

func _mk(v: float, loop: bool) -> Animation:
	var a := Animation.new()
	a.length = 1.0
	a.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	var t := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(t, NodePath("N:position:x"))
	a.track_insert_key(t, 0.0, v)
	a.track_insert_key(t, 1.0, v + 1.0)
	return a

func _initialize() -> void:
	var root := Node3D.new()
	var n := Node3D.new()
	n.name = "N"
	root.add_child(n)
	var ap := AnimationPlayer.new()
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	root.add_child(ap)
	get_root().add_child(root)
	var lib := AnimationLibrary.new()
	lib.add_animation(&"loop", _mk(0.0, true))
	lib.add_animation(&"act", _mk(10.0, false))
	ap.add_animation_library(&"", lib)
	ap.play(&"loop")
	ap.advance(0.3)
	print("P6.0 loop at 0.3: x=%.3f" % n.position.x)
	ap.play(&"act", 0.2)
	ap.seek(0.25, true)
	print("P6.1 play(act, 0.2) then seek(0.25): x=%.3f (act alone would be 10.250)" % n.position.x)
	ap.play(&"loop")
	ap.advance(0.3)
	ap.play(&"act", 0.0)
	ap.seek(0.25, true)
	print("P6.2 play(act, 0.0) then seek(0.25): x=%.3f (expect 10.250)" % n.position.x)
	ap.seek(0.40, true)
	print("P6.2b next frame seek(0.40): x=%.3f (expect 10.400)" % n.position.x)
	ap.play(&"loop", 0.2)
	ap.advance(1.0 / 60.0)
	var x1 := n.position.x
	for i in 11:
		ap.advance(1.0 / 60.0)
	print("P6.3 out of the act into the loop, blend 0.2 by advance: after 1 frame x=%.3f, after 12 frames x=%.3f (loop alone near 0.2)" % [x1, n.position.x])
	ap.play(&"act", 0.0)
	ap.seek(5.0, true)
	print("P6.4 act sought past its end: position %.3f, x=%.3f" % [ap.current_animation_position, n.position.x])
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path("res://model/crea_needlejaw_a.glb"), st)
	var scn: Node = doc.generate_scene(st)
	var players := scn.find_children("*", "AnimationPlayer", true, false)
	var meshes := scn.find_children("*", "MeshInstance3D", true, false)
	print("P6.5 imported model: %d AnimationPlayer(s), %d MeshInstance3D(s)" % [players.size(), meshes.size()])
	for p: AnimationPlayer in players:
		print("   player autoplay '%s', process mode %d, clips %s" % [p.autoplay, p.callback_mode_process, str(p.get_animation_list())])
	scn.free()
	print("done")
	quit()
