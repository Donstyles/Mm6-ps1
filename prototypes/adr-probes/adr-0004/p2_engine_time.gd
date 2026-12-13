# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P2: what Engine.time_scale, SceneTree.paused and process_mode do; which engine objects move on
# their own time while nothing in our loop steps them.
var frame := 0
var out: PackedStringArray = []
class Stepped extends Node:
	var engine_calls := 0
	var hand_calls := 0
	var last_delta := -1.0
	func _process(d: float) -> void:
		engine_calls += 1; last_delta = d
	func step_by_hand() -> void:
		hand_calls += 1
var loop_always: Stepped
var inherit_node: Stepped
var ap_default: AnimationPlayer
var ap_manual: AnimationPlayer
var tw_free: Tween
var tw_paused: Tween
var holder: Node3D
var holder2: Node3D
var timer: Timer
var timer_fired := 0
var stt_fired := 0
var anim_sprite: AnimatedSprite3D
var cpu_particles: CPUParticles3D

func make_anim_player(target: Node3D, manual: bool) -> AnimationPlayer:
	var ap := AnimationPlayer.new()
	target.add_child(ap)
	var a := Animation.new(); a.length = 10.0
	var t := a.add_track(Animation.TYPE_VALUE); a.track_set_path(t, NodePath(".:position:x"))
	a.track_insert_key(t, 0.0, 0.0); a.track_insert_key(t, 10.0, 10.0)
	var lib := AnimationLibrary.new(); lib.add_animation(&"move", a)
	ap.add_animation_library(&"", lib)
	if manual:
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	ap.play(&"move")
	return ap

func _initialize() -> void:
	loop_always = Stepped.new(); loop_always.process_mode = Node.PROCESS_MODE_ALWAYS; root.add_child(loop_always)
	inherit_node = Stepped.new(); root.add_child(inherit_node)
	holder = Node3D.new(); root.add_child(holder); ap_default = make_anim_player(holder, false)
	holder2 = Node3D.new(); root.add_child(holder2); ap_manual = make_anim_player(holder2, true)
	timer = Timer.new(); timer.wait_time = 0.05; timer.autostart = true; root.add_child(timer)
	timer.timeout.connect(func() -> void: timer_fired += 1)
	create_timer(0.05).timeout.connect(func() -> void: stt_fired += 1)
	var tgt := Node3D.new(); root.add_child(tgt)
	tw_free = tgt.create_tween(); tw_free.tween_property(tgt, "position:x", 10.0, 10.0)
	var tgt2 := Node3D.new(); root.add_child(tgt2)
	tw_paused = tgt2.create_tween(); tw_paused.tween_property(tgt2, "position:x", 10.0, 10.0); tw_paused.pause()
	anim_sprite = AnimatedSprite3D.new()
	var sf := SpriteFrames.new(); sf.add_frame(&"default", PlaceholderTexture2D.new()); sf.add_frame(&"default", PlaceholderTexture2D.new()); sf.add_frame(&"default", PlaceholderTexture2D.new()); sf.set_animation_speed(&"default", 10.0)
	anim_sprite.sprite_frames = sf; root.add_child(anim_sprite); anim_sprite.play(&"default")
	cpu_particles = CPUParticles3D.new(); root.add_child(cpu_particles); cpu_particles.emitting = true
	out.append("physics_interpolation setting default: %s" % ProjectSettings.get_setting("physics/common/physics_interpolation"))
	out.append("Engine.time_scale default: %s" % Engine.time_scale)

func _process(_d: float) -> bool:
	frame += 1
	if frame == 31:
		out.append("after 30 frames at 1/60 (0.5 s), tree running, nothing stepped by hand:")
		out.append("  AnimationPlayer default mode position %.4f, node x %.4f (moved on its own time)" % [ap_default.current_animation_position, holder.position.x])
		out.append("  AnimationPlayer manual mode position %.4f" % ap_manual.current_animation_position)
		ap_manual.advance(0.25)
		out.append("  manual after advance(0.25): position %.4f, node x %.4f" % [ap_manual.current_animation_position, holder2.position.x])
		var t2 := tw_paused.get_total_elapsed_time()
		tw_paused.custom_step(0.25)
		out.append("  Tween unpaused elapsed %.4f; paused elapsed %.4f, after custom_step(0.25) %.4f" % [tw_free.get_total_elapsed_time(), t2, tw_paused.get_total_elapsed_time()])
		out.append("  Timer(0.05) fired %d; SceneTreeTimer(0.05) fired %d" % [timer_fired, stt_fired])
		out.append("  AnimatedSprite3D frame %d (10 fps, 3 frames)" % anim_sprite.frame)
		out.append("  CPUParticles3D emitting %s (time not readable from script)" % cpu_particles.emitting)
		out.append("  inherit node engine _process calls %d, last delta %.6f" % [inherit_node.engine_calls, inherit_node.last_delta])
		Engine.time_scale = 0.5
	if frame == 33:
		out.append("Engine.time_scale = 0.5 set at frame 31: node delta now %.6f; SceneTree script delta %.6f" % [inherit_node.last_delta, _d])
		Engine.time_scale = 1.0
		paused = true
		inherit_node.engine_calls = 0; loop_always.engine_calls = 0
		var pos := ap_default.current_animation_position
		out.append("SceneTree.paused = true at frame 33 (AnimationPlayer default at %.4f)" % pos)
		set_meta("ap_pos", pos)
	if frame == 43:
		out.append("after 10 paused frames: PROCESS_MODE_INHERIT _process calls %d; PROCESS_MODE_ALWAYS calls %d" % [inherit_node.engine_calls, loop_always.engine_calls])
		inherit_node.step_by_hand()
		out.append("  a method called by hand on the paused INHERIT node ran: hand_calls %d" % inherit_node.hand_calls)
		out.append("  AnimationPlayer default moved while paused: %.4f -> %.4f" % [get_meta("ap_pos"), ap_default.current_animation_position])
		paused = false
	if frame >= 44:
		print("\n".join(out)); return true
	return false
