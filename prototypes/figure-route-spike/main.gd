# PROTOTYPE - NOT FOR PRODUCTION
# Figure route spike: loads the Needlejaw (model/crea_needlejaw_a.glb, a skinned glTF made by
# tools/build_model.py), builds its AnimationLibrary from data (data/poses.json: hand key poses;
# data/service_clips.json: the model service's clips), stages it, takes the kept pictures and
# prints the outline measures. Run headless under xvfb (see README.md):
#   godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility -- --shots <dir>
extends Node3D

const SUN_FROM := Vector3(-0.5, 0.7, 0.3)
const HAZE_DAY := Vector3(0.62, 0.66, 0.70)
const EYE := 1.6           # the party's eye height, metres
const FRAME := 1.0 / 60.0

var shot_dir := ""
var args := {}
var skin_tex: ImageTexture
var shader: Shader
var ground: MeshInstance3D
var cam: Camera3D
var poses := {}
var clips := {}
var service := {}
var figures: Array = []    # each: {root, skel, ap, mats}


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	for i in a.size():
		if a[i].begins_with("--"):
			var v := "1"
			if i + 1 < a.size() and not a[i + 1].begins_with("--"):
				v = a[i + 1]
			args[a[i].substr(2)] = v
	shot_dir = args.get("shots", "")
	if shot_dir != "":
		DirAccess.make_dir_recursive_absolute(shot_dir)
	RenderingServer.global_shader_parameter_add("haze_colour", RenderingServer.GLOBAL_VAR_TYPE_VEC3, HAZE_DAY)
	RenderingServer.global_shader_parameter_add("haze_far", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 60.0)
	RenderingServer.set_default_clear_color(Color(HAZE_DAY.x, HAZE_DAY.y, HAZE_DAY.z))
	shader = load("res://shaders/figure.gdshader")
	skin_tex = _tex("res://model/pass1/crea_needlejaw_a_128.png")
	var pj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/poses_pass1.json"))
	poses = pj["poses"]
	clips = pj["clips"]
	var sj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/service_clips.json"))
	service = sj["clips"]
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = false
	add_child(sun)
	sun.look_at_from_position(SUN_FROM.normalized() * 30.0, Vector3.ZERO)
	_ground()
	cam = Camera3D.new()
	cam.fov = 70.0
	add_child(cam)
	cam.make_current()
	print("renderer ", RenderingServer.get_current_rendering_method())
	var which: String = args.get("scene", "all")
	for s in ["near", "attack", "mid", "walk", "scale", "moves", "measure"]:
		if which == "all" or which == s:
			await call("_shot_" + s)
	print("done")
	get_tree().quit()


# ---------------------------------------------------------------- building
func _tex(path: String) -> ImageTexture:
	var im := Image.load_from_file(ProjectSettings.globalize_path(path))
	im.convert(Image.FORMAT_RGB8)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _mat(t: Texture2D, form: float, uv := Vector2.ONE) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("skin_tex", t)
	m.set_shader_parameter("baked_light", Vector3(0.5, 0.5, 0.5))
	m.set_shader_parameter("form_strength", form)
	m.set_shader_parameter("sun_dir", SUN_FROM)
	m.set_shader_parameter("uv_scale", uv)
	return m


func _ground() -> void:
	ground = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(80, 80)
	ground.mesh = pm
	ground.material_override = _mat(_tex("res://textures/paving_256.png"), 0.0, Vector2(30, 30))
	add_child(ground)


# Loads one figure and gives it an AnimationPlayer with every clip.
func _figure(at: Vector3, yaw_deg := 0.0) -> Dictionary:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_file(ProjectSettings.globalize_path("res://model/pass1/crea_needlejaw_a.glb"), st)
	if err != OK:
		push_error("glb load failed %d" % err)
	var root: Node3D = doc.generate_scene(st)
	add_child(root)
	root.position = at
	root.rotation_degrees.y = yaw_deg
	var skel: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D = root.find_children("*", "MeshInstance3D", true, false)[0]
	var m := _mat(skin_tex, 0.35)
	mi.material_override = m
	var ap := AnimationPlayer.new()
	root.add_child(ap)
	ap.root_node = NodePath("..")
	var lib := AnimationLibrary.new()
	var skel_path := str(root.get_path_to(skel))
	for cname in clips:
		lib.add_animation(cname, _pose_clip(skel, skel_path, clips[cname]))
	for cname in service:
		lib.add_animation("svc_" + cname, _service_clip(skel, skel_path, service[cname]))
	ap.add_animation_library("", lib)
	var f := {"root": root, "skel": skel, "ap": ap, "mat": m, "mesh": mi}
	figures.append(f)
	return f


func _pose_rot(skel: Skeleton3D, bone: int, pose: Dictionary) -> Quaternion:
	var rest := skel.get_bone_rest(bone).basis.get_rotation_quaternion()
	var n := skel.get_bone_name(bone)
	if not pose.has(n):
		return rest
	var e: Array = pose[n]
	var d := Basis.from_euler(Vector3(deg_to_rad(e[0]), deg_to_rad(e[1]), deg_to_rad(e[2])), EULER_ORDER_XYZ)
	return rest * d.get_rotation_quaternion()


# A clip from key poses: one rotation track per bone, one position track for the root bone.
func _pose_clip(skel: Skeleton3D, skel_path: String, c: Dictionary) -> Animation:
	var an := Animation.new()
	var keys: Array = c["keys"]
	an.length = float(keys[-1][0])
	an.loop_mode = Animation.LOOP_LINEAR if c.get("loop", false) else Animation.LOOP_NONE
	for b in skel.get_bone_count():
		var tr := an.add_track(Animation.TYPE_ROTATION_3D)
		an.track_set_path(tr, NodePath(skel_path + ":" + skel.get_bone_name(b)))
		for k in keys:
			an.rotation_track_insert_key(tr, float(k[0]), _pose_rot(skel, b, poses[k[1]]))
	var rb := skel.find_bone("root")
	var tp := an.add_track(Animation.TYPE_POSITION_3D)
	an.track_set_path(tp, NodePath(skel_path + ":root"))
	for k in keys:
		var mv: Array = poses[k[1]].get("root_move", [0, 0, 0])
		an.position_track_insert_key(tp, float(k[0]), skel.get_bone_rest(rb).origin + Vector3(mv[0], mv[1], mv[2]))
	return an


func _service_clip(skel: Skeleton3D, skel_path: String, c: Dictionary) -> Animation:
	var an := Animation.new()
	an.length = float(c["length"])
	an.loop_mode = Animation.LOOP_LINEAR
	var tracks: Dictionary = c["tracks"]
	for bone in tracks:
		if skel.find_bone(bone) < 0:
			continue
		var t: Dictionary = tracks[bone]
		if t.has("rotation"):
			var tr := an.add_track(Animation.TYPE_ROTATION_3D)
			an.track_set_path(tr, NodePath(skel_path + ":" + bone))
			for i in t["rotation"]["t"].size():
				var q: Array = t["rotation"]["v"][i]
				an.rotation_track_insert_key(tr, float(t["rotation"]["t"][i]), Quaternion(q[0], q[1], q[2], q[3]).normalized())
		if t.has("translation"):
			var tp := an.add_track(Animation.TYPE_POSITION_3D)
			an.track_set_path(tp, NodePath(skel_path + ":" + bone))
			for i in t["translation"]["t"].size():
				var p: Array = t["translation"]["v"][i]
				an.position_track_insert_key(tp, float(t["translation"]["t"][i]), Vector3(p[0], p[1], p[2]))
	return an


func _pose(f: Dictionary, clip: String, t: float) -> void:
	var ap: AnimationPlayer = f["ap"]
	ap.play(clip)
	ap.seek(t, true)
	ap.pause()


func _clear() -> void:
	for f in figures:
		f["root"].queue_free()
	figures.clear()


func _look(at: Vector3, target: Vector3, fov := 70.0) -> void:
	cam.fov = fov
	cam.look_at_from_position(at, target)


func _black(on: bool) -> void:
	for f in figures:
		f["mat"].set_shader_parameter("solid_black", on)
	ground.visible = not on
	RenderingServer.set_default_clear_color(Color.WHITE if on else Color(HAZE_DAY.x, HAZE_DAY.y, HAZE_DAY.z))


func _grab(n := "") -> Image:
	for i in 4:
		await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	if shot_dir != "" and n != "":
		im.save_png(shot_dir.path_join(n + ".png"))
	return im


# Bounding box of the dark pixels of an outline picture.
func _bbox(im: Image, r: Rect2i = Rect2i()) -> Rect2i:
	if r.size == Vector2i.ZERO:
		r = Rect2i(0, 0, im.get_width(), im.get_height())
	var mn := Vector2i(1 << 20, 1 << 20)
	var mx := Vector2i(-1, -1)
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if im.get_pixel(x, y).v < 0.5:
				mn = Vector2i(mini(mn.x, x), mini(mn.y, y))
				mx = Vector2i(maxi(mx.x, x), maxi(mx.y, y))
	if mx.x < 0:
		return Rect2i()
	return Rect2i(mn, mx - mn + Vector2i.ONE)


func _sheet(ims: Array, cols: int, scale := 1, bg := Color(1, 1, 1)) -> Image:
	var w: int = ims[0].get_width() * scale
	var h: int = ims[0].get_height() * scale
	var rows := int(ceil(ims.size() / float(cols)))
	var out := Image.create(w * cols, h * rows, false, Image.FORMAT_RGB8)
	out.fill(bg)
	for i in ims.size():
		var im: Image = ims[i].duplicate()
		if scale != 1:
			im.resize(w, h, Image.INTERPOLATE_NEAREST)
		out.blit_rect(im, Rect2i(0, 0, w, h), Vector2i((i % cols) * w, (i / cols) * h))
	return out


func _save(im: Image, n: String) -> void:
	if shot_dir != "":
		im.save_png(shot_dir.path_join(n + ".png"))


# ---------------------------------------------------------------- the pictures
# 1. Near: the figure at rest, a third of the frame, from a little above and in front.
func _shot_near() -> void:
	var f := _figure(Vector3.ZERO, 55.0)
	_pose(f, "idle", 0.6)
	_look(Vector3(-0.15, 1.0, 2.6), Vector3(0.15, 0.32, 0.0), 45.0)
	await _grab("01_near_rest")
	_clear()


# 2. Rest, wind-up (locked) and release side by side: from the side, then from the party's eye.
func _shot_attack() -> void:
	var names := ["fight", "bite", "bite"]
	var times := [0.0, 0.45, 0.55]
	var row: Array = []
	for i in 3:
		var f := _figure(Vector3((i - 1) * 2.6, 0, 0), 90.0)
		_pose(f, names[i], times[i])
	_look(Vector3(0, 0.55, 7.2), Vector3(0, 0.45, 0), 50.0)
	row.append(await _grab())
	_clear()
	for i in 3:
		var f := _figure(Vector3((i - 1) * 1.7, 0, 0), 180.0)
		_pose(f, names[i], times[i])
	_look(Vector3(0, EYE, -4.2), Vector3(0, 0.35, 0), 50.0)
	row.append(await _grab())
	_clear()
	_save(_sheet(row, 1), "02_attack_rest_windup_release")


# 3. The middle read: about 32 px tall in the internal picture, beside its filled black outline.
# Top row: from three-quarters (yaw 45 from facing the party); bottom row: facing the party.
func _shot_mid() -> void:
	var d := 0.6 * 540.0 / (32.0 * 2.0 * tan(deg_to_rad(35.0)))
	var names := ["fight", "bite", "bite"]
	var times := [0.0, 0.45, 0.55]
	var crops: Array = []
	_look(Vector3(0, EYE, -d), Vector3(0, 0.3, 0))
	for yaw in [135.0, 180.0]:
		for i in 3:
			var f := _figure(Vector3.ZERO, yaw)
			_pose(f, names[i], times[i])
			var col := await _grab("03a_mid_frame_yaw%d_%s" % [int(yaw), ["rest", "windup", "release"][i]] if i == 1 else "")
			_black(true)
			var blk := await _grab()
			_black(false)
			var r := Rect2i(480 - 60, 270 - 50, 120, 80)
			var bb := _bbox(blk, r)
			print("mid yaw %d %s: outline %d x %d px" % [int(yaw), ["rest", "windup", "release"][i], bb.size.x, bb.size.y])
			crops.append(col.get_region(r))
			crops.append(blk.get_region(r))
			_clear()
	_save(_sheet(crops, 6, 2), "03_mid_read_with_outline")


# 4. The walk (the service's own clip) as a strip, from the side.
func _shot_walk() -> void:
	var f := _figure(Vector3.ZERO, 90.0)
	var frames: Array = []
	var ln: float = float(service["Walking"]["length"])
	_look(Vector3(0, 0.5, 3.6), Vector3(0, 0.32, 0), 40.0)
	for k in 6:
		_pose(f, "svc_Walking", ln * k / 6.0)
		var im := await _grab()
		frames.append(im.get_region(Rect2i(200, 120, 560, 300)))
	_clear()
	_save(_sheet(frames, 3), "04_walk_strip")


# 5. Beside a 1.8 m post.
func _shot_scale() -> void:
	var f := _figure(Vector3(0, 0, 0), 70.0)
	_pose(f, "fight", 0.0)
	var post := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.14, 1.8, 0.14)
	post.mesh = bm
	post.material_override = _mat(_tex("res://textures/paving_256.png"), 0.35)
	post.position = Vector3(-1.4, 0.9, -0.6)
	add_child(post)
	_look(Vector3(0.6, 1.3, 4.6), Vector3(-0.3, 0.7, 0), 50.0)
	await _grab("05_beside_1m8_post")
	post.queue_free()
	_clear()


# 6. Flinch and death, and the service's death and idle for comparison.
func _shot_moves() -> void:
	var f := _figure(Vector3.ZERO, 90.0)
	var frames: Array = []
	_look(Vector3(0.8, 1.5, 3.6), Vector3(0, 0.3, 0), 45.0)
	for p in [["flinch", 0.0], ["flinch", 0.03], ["death", 0.18], ["death", 1.4], ["svc_wolf_dead", 1.2], ["svc_leopard_skill2", 0.6]]:
		_pose(f, p[0], p[1])
		var im := await _grab()
		frames.append(im.get_region(Rect2i(180, 100, 600, 340)))
	_clear()
	_save(_sheet(frames, 3), "06_flinch_death_and_service_clips")


# 7. Outline measures for the wind-up rule, side view and the party's view, orthographic.
func _shot_measure() -> void:
	var f := _figure(Vector3.ZERO, 0.0)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 3.0
	_black(true)
	for view in ["side", "party"]:
		if view == "side":
			cam.look_at_from_position(Vector3(6, 0.5, 0), Vector3(0, 0.5, 0))
		else:
			cam.look_at_from_position(Vector3(0, 0.5, 6), Vector3(0, 0.5, 0))
		var res := {}
		for p in [["rest", "fight", 0.0], ["windup", "bite", 0.2], ["lock", "bite", 0.45], ["release", "bite", 0.55], ["open", "bite", 0.9]]:
			_pose(f, p[1], p[2])
			var bb := _bbox(await _grab())
			res[p[0]] = bb
		var px := 540.0 / cam.size
		var base: Rect2i = res["rest"]
		var line := "measure %s view (metres): " % view
		for k in res:
			var bb: Rect2i = res[k]
			line += "%s %.2f wide x %.2f high (x%.2f high, x%.2f wide) | " % [k, bb.size.x / px, bb.size.y / px, bb.size.y / float(base.size.y), bb.size.x / float(base.size.x)]
		print(line)
	_black(false)
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	_clear()
