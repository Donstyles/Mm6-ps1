# PROTOTYPE - NOT FOR PRODUCTION
# Probe P4 of ADR-0014: animation on our clocks. Headless.
# AnimationPlayer in manual process mode, advanced only by the step it is handed.
# Run: timeout 120 godot --headless --path . -s res://probe_anim.gd
extends SceneTree

var poses := {}
var clips := {}
var fired: Array = []


func _initialize() -> void:
	var pj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/poses.json"))
	poses = pj["poses"]
	clips = pj["clips"]
	await process_frame
	var figs: Array = []
	for i in 24:
		figs.append(_figure(Vector3(i * 2.0, 0, 0)))
	await process_frame
	var f0: Dictionary = figs[0]
	var ap: AnimationPlayer = f0.ap
	var skel: Skeleton3D = f0.skel
	print("bones ", skel.get_bone_count(), " callback_mode_process ", ap.callback_mode_process)
	var jaw := skel.find_bone("head")
	if jaw < 0:
		jaw = skel.get_bone_count() - 1
	# 1. A manual player does not move on engine frames.
	ap.play("idle")
	ap.advance(0.0)
	var p0 := ap.current_animation_position
	var q0 := skel.get_bone_pose_rotation(jaw)
	for i in 30:
		await process_frame
	print("P4.1 thirty engine frames, no advance: position %.4f -> %.4f, bone moved %s" % [p0, ap.current_animation_position, str(not skel.get_bone_pose_rotation(jaw).is_equal_approx(q0))])
	# 2. Stopped world: advance(0) thirty times holds the pose.
	ap.seek(0.6, true)
	var q1 := skel.get_bone_pose_rotation(jaw)
	for i in 30:
		ap.advance(0.0)
	print("P4.2 advance(0) x30: position %.4f, pose held %s" % [ap.current_animation_position, str(skel.get_bone_pose_rotation(jaw).is_equal_approx(q1))])
	# 3. Slowed world: speed 0.25 for 60 frames of 1/60 s gives 0.25 s of clip.
	ap.seek(0.0, true)
	for i in 60:
		ap.advance(0.25 / 60.0)
	print("P4.3 slowed 0.25 for 1 s of frames: position %.4f (expect 0.2500)" % ap.current_animation_position)
	# 4. A long frame: the world step is capped at max_world_step 0.10 s; and advance(1.0) on a
	#    clip with a method track at 0.5 s: does the call fire, once, when jumped over?
	var an: Animation = ap.get_animation("bite")
	var mt := an.add_track(Animation.TYPE_METHOD)
	an.track_set_path(mt, NodePath("."))
	an.track_insert_key(mt, 0.5, {"method": "set_meta", "args": ["hit", 1]})
	var rootn: Node3D = f0.root
	ap.play("bite")
	ap.seek(0.0, true)
	ap.advance(1.0)
	print("P4.4 method key at 0.5 s jumped by advance(1.0): fired at once %s" % str(rootn.has_meta("hit")))
	await process_frame
	print("P4.4 ... after one engine frame (deferred call mode %d): fired %s" % [ap.callback_mode_method, str(rootn.has_meta("hit"))])
	rootn.remove_meta("hit")
	ap.callback_mode_method = AnimationMixer.ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE
	ap.seek(0.0, true)
	ap.advance(1.0)
	print("P4.4 immediate mode, advance(1.0): fired at once %s" % str(rootn.has_meta("hit")))
	print("P4.4 advance(1.0) over 'bite' (1.7 s): position %.4f" % ap.current_animation_position)
	ap.seek(0.0, true)
	ap.advance(0.1)
	print("P4.4b advance(0.1) (max_world_step): position %.4f" % ap.current_animation_position)
	# 5. A looped clip given more than its length wraps.
	ap.play("fight")
	ap.seek(0.0, true)
	ap.advance(2.35)
	print("P4.5 loop 'fight' (1.0 s) advance(2.35): position %.4f (expect 0.35)" % ap.current_animation_position)
	# 6. Cost: 24 players advanced by 1/60 s, 600 frames, each playing a different clip phase.
	var names := ["idle", "fight", "bite", "flinch"]
	for i in figs.size():
		var a: AnimationPlayer = figs[i].ap
		a.play(names[i % 4])
		a.seek(float(i) * 0.07, true)
	var t0 := Time.get_ticks_usec()
	var worst := 0
	for k in 600:
		var t1 := Time.get_ticks_usec()
		for f in figs:
			(f.ap as AnimationPlayer).advance(1.0 / 60.0)
		worst = maxi(worst, Time.get_ticks_usec() - t1)
	var total := Time.get_ticks_usec() - t0
	print("P4.6 24 figures x 33 bones advanced: mean %.3f ms a frame, worst %.3f ms (600 frames)" % [total / 600.0 / 1000.0, worst / 1000.0])
	# 6b. The same with the bite track removed of its method track and 'deterministic' false
	for f in figs:
		(f.ap as AnimationPlayer).deterministic = false
	t0 = Time.get_ticks_usec()
	for k in 600:
		for f in figs:
			(f.ap as AnimationPlayer).advance(1.0 / 60.0)
	print("P4.6b deterministic false: mean %.3f ms a frame" % ((Time.get_ticks_usec() - t0) / 600.0 / 1000.0))
	# 6c. Act-tied clips: seek to the act's own elapsed time each frame instead of advancing
	var tt := 0.0
	t0 = Time.get_ticks_usec()
	for k in 600:
		tt += 1.0 / 60.0
		for f in figs:
			(f.ap as AnimationPlayer).seek(fmod(tt, 1.0), true)
	print("P4.6c seek(t, true) x24: mean %.3f ms a frame" % ((Time.get_ticks_usec() - t0) / 600.0 / 1000.0))
	# 6d. seek gives the same pose as advance to the same time
	var a6: AnimationPlayer = figs[1].ap
	var sk6: Skeleton3D = figs[1].skel
	a6.play("bite")
	a6.seek(0.0, true)
	for k in 25:
		a6.advance(0.017)
	var qa := sk6.get_bone_pose_rotation(jaw)
	a6.seek(0.425, true)
	print("P4.6d pose by advance x25 of 0.017 equals seek(0.425): %s" % str(sk6.get_bone_pose_rotation(jaw).is_equal_approx(qa)))
	# 7. A blend: crossfade 0.1 s between clips under manual advance.
	var a7: AnimationPlayer = f0.ap
	a7.play("fight")
	a7.advance(0.0)
	a7.play("bite", 0.1)
	a7.advance(0.05)
	print("P4.7 crossfade: after 0.05 s current %s, blending %s" % [a7.current_animation, str(a7.get_playing_speed())])
	# 8. The skeleton's own modifier mode can be manual.
	skel.modifier_callback_mode_process = Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_MANUAL
	print("P4.8 Skeleton3D modifier_callback_mode_process set to ", skel.modifier_callback_mode_process)
	print("done")
	quit()


func _figure(at: Vector3) -> Dictionary:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path("res://model/crea_needlejaw_a.glb"), st)
	var root: Node3D = doc.generate_scene(st)
	root.position = at
	var skel: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0]
	var ap := AnimationPlayer.new()
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	root.add_child(ap)
	ap.root_node = NodePath("..")
	var lib := AnimationLibrary.new()
	var sp := str(root.get_path_to(skel))
	for c in clips:
		lib.add_animation(c, _pose_clip(skel, sp, clips[c]))
	ap.add_animation_library("", lib)
	get_root().add_child(root)
	return {"root": root, "skel": skel, "ap": ap}


func _pose_rot(skel: Skeleton3D, bone: int, pose: Dictionary) -> Quaternion:
	var rest := skel.get_bone_rest(bone).basis.get_rotation_quaternion()
	var n := skel.get_bone_name(bone)
	if not pose.has(n):
		return rest
	var e: Array = pose[n]
	return rest * Basis.from_euler(Vector3(deg_to_rad(e[0]), deg_to_rad(e[1]), deg_to_rad(e[2])), EULER_ORDER_XYZ).get_rotation_quaternion()


func _pose_clip(skel: Skeleton3D, sp: String, c: Dictionary) -> Animation:
	var an := Animation.new()
	var keys: Array = c["keys"]
	an.length = float(keys[-1][0])
	an.loop_mode = Animation.LOOP_LINEAR if c.get("loop", false) else Animation.LOOP_NONE
	for b in skel.get_bone_count():
		var tr := an.add_track(Animation.TYPE_ROTATION_3D)
		an.track_set_path(tr, NodePath(sp + ":" + skel.get_bone_name(b)))
		for k in keys:
			an.rotation_track_insert_key(tr, float(k[0]), _pose_rot(skel, b, poses[k[1]]))
	return an
