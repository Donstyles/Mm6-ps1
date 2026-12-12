# PROTOTYPE - NOT FOR PRODUCTION
# Figure route spike, second pass: the Needlejaw in a copy of the joined-look spike's set-up with
# the record's shaders (ADR-0002: char_mover for the figure, env_baked for the ground, the sun's
# look C shadow, the shade patch, the party's light, one effect light). Takes the second pass's
# pictures (rendered at the 960 x 540 internal picture, smoothed up to 1280 x 720 on saving) and
# prints the measures. Run (see README.md):
#   godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility res://pass2.tscn -- --shots <dir>
extends Node3D

const SETTLE := 4
const SUN_UP_DEG := 50.0
const HAZE_DAY := Vector3(0.62, 0.66, 0.70)
const TORCH_RGB := Color(1.0, 0.86, 0.68)
const KINDLE_RGB := Color(1.0, 0.55, 0.22)
const EYE_H := 1.7
const SUN_BAKE := 0.42      # the figure's baked light in sun (joined spike, M1)
const SHADE_BAKE := 0.14    # and in the covered part
const SUN_X := -30.0        # where the figure stands in sun
const SHADE_X := 5.0        # and under cover

var args := {}
var shot_dir := ""
var cam: Camera3D
var sun: DirectionalLight3D
var light_dir := Vector3.DOWN
var tex := {}
var feet_image: Image
var feet_tex: ImageTexture
var poses := {}
var clips := {}
var service := {}
var figures: Array = []
var black: StandardMaterial3D
var post: MeshInstance3D
var post_mat: Material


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
	feet_image = Image.create(16, 2, false, Image.FORMAT_RGBAF)
	feet_tex = ImageTexture.create_from_image(feet_image)
	RenderingServer.global_shader_parameter_add("haze_colour", RenderingServer.GLOBAL_VAR_TYPE_VEC3, HAZE_DAY)
	RenderingServer.global_shader_parameter_add("haze_far", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 60.0)
	RenderingServer.global_shader_parameter_add("mover_feet", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, feet_tex)
	RenderingServer.global_shader_parameter_add("mover_count", RenderingServer.GLOBAL_VAR_TYPE_INT, 0)
	RenderingServer.global_shader_parameter_add("patch_on", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 1.0)
	RenderingServer.global_shader_parameter_add("patch_reach_h", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.5)
	RenderingServer.set_default_clear_color(Color(HAZE_DAY.x, HAZE_DAY.y, HAZE_DAY.z))
	for n in ["paving", "dressed"]:
		tex[n] = _tex("res://textures/%s.png" % n)
	tex["p2"] = _tex("res://model/pass2/crea_needlejaw_a_128.png")
	tex["p1"] = _tex("res://model/pass1/crea_needlejaw_a_128.png")
	var pj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/poses.json"))
	poses["p2"] = pj["poses"]
	clips["p2"] = pj["clips"]
	var p1: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/poses_pass1.json"))
	poses["p1"] = p1["poses"]
	clips["p1"] = p1["clips"]
	service = JSON.parse_string(FileAccess.get_file_as_string("res://data/service_clips.json"))["clips"]
	black = StandardMaterial3D.new()
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color.BLACK
	_sun_look_c()
	_world()
	cam = Camera3D.new()
	cam.fov = 70.0
	add_child(cam)
	cam.make_current()
	print("renderer ", RenderingServer.get_current_rendering_method())
	var which: String = args.get("scene", "all")
	for s in ["reads", "light", "strike", "compare", "walk", "measure", "shadow"]:
		if which == "all" or which == s:
			await call("_shot_" + s)
	print("done")
	get_tree().quit()


# ---------------------------------------------------------------- the set (joined spike, M1)
func _tex(path: String) -> ImageTexture:
	var im := Image.load_from_file(ProjectSettings.globalize_path(path))
	im.convert(Image.FORMAT_RGB8)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _mat(n: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % n)
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m


# Look C (ADR-0002 Decision 11): 2048 map, soft high, reach 40, one split, no normal bias.
func _sun_look_c() -> void:
	RenderingServer.directional_shadow_atlas_set_size(2048, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	sun.shadow_normal_bias = 0.0
	sun.light_angular_distance = 0.0
	sun.shadow_blur = 1.0
	add_child(sun)
	var el := deg_to_rad(SUN_UP_DEG)
	var az := deg_to_rad(90.0)
	var to_sun := Vector3(cos(el) * cos(az), sin(el), -cos(el) * sin(az))
	sun.look_at_from_position(to_sun * 50.0, Vector3.ZERO)
	light_dir = -to_sun


# The ground is sunlit (s 1) for x < 0 and covered (s 0, a ceiling at 3 m) for x > 0.5.
func _s(p: Vector3) -> float:
	return clampf(0.5 - 2.0 * p.x, 0.0, 1.0) if p.x < 0.5 else 0.0


func _bake(p: Vector3) -> Color:
	var sunny := _s(Vector3(p.x, 0, p.z))
	var v := lerpf(0.14, 0.42, sunny) + 0.03 * sin(p.z * 0.7 + p.x * 0.5)
	if p.y > 2.9:
		v = 0.12 + 0.02 * sin(p.z * 0.5)
	return Color(v * 1.04, v, v * 0.92, 0.0)


func _sheet(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, step := 0.5, use_s := true) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	var order: Array = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
	if along.cross(up).dot(normal) < 0.0:
		order = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]
	var na := maxi(1, int(round(along.length() / step)))
	var nu := maxi(1, int(round(up.length() / step)))
	for iu in nu:
		for ia in na:
			for c: Vector2i in order:
				var fa := float(ia + c.x) / na
				var fu := float(iu + c.y) / nu
				var p := corner + along * fa + up * fu
				st.set_color(_bake(p))
				st.set_uv(Vector2(fa * along.length(), fu * up.length()))
				st.set_custom(0, Color(_s(p) if use_s else 0.0, 0, 0, 0))
				st.set_normal(normal)
				st.add_vertex(p)
	return st.commit()


func _mi(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


func _world() -> void:
	var floor_m := _mat("env_baked", {"tile_tex": tex["paving"], "tile_metres": 2.0})
	var wall_m := _mat("env_baked", {"tile_tex": tex["dressed"], "tile_metres": 1.5})
	_mi(_sheet(Vector3(-100, 0, 40), Vector3(112, 0, 0), Vector3(0, 0, -110), Vector3.UP, 1.0), floor_m)
	_mi(_sheet(Vector3(0.25, 3, 30), Vector3(11.75, 0, 0), Vector3(0, 0, -90), Vector3.DOWN, 0.5, false), wall_m)
	_mi(_sheet(Vector3(12, 0, 30), Vector3(0, 0, -90), Vector3(0, 3, 0), Vector3.LEFT, 0.5, false), wall_m)
	# the 1.8 m post (a scale-giver), a mover-like world prop in the dressed stone
	post = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.16, 1.8, 0.16)
	post.mesh = bm
	post_mat = _mat("char_mover", {"skin_tex": tex["dressed"], "baked_light": Vector3(SUN_BAKE, SUN_BAKE, SUN_BAKE)})
	post.material_override = post_mat
	post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	post.visible = false
	add_child(post)


func _omni(at: Vector3, energy: float, rng: float, col: Color) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = 1.0
	l.light_color = col
	l.light_specular = 0.0
	l.shadow_enabled = false
	add_child(l)
	l.position = at
	return l


# The shade patch's list (Decision 7): one entry for each figure standing under cover.
func _feet() -> void:
	var list: Array = []
	for f in figures:
		var r: Node3D = f["root"]
		if r.visible and r.position.x > 0.25:
			var fw := r.global_transform.basis.z
			list.append({"feet": r.position, "fd": Vector2(fw.x, fw.z).normalized()})
	for i in 16:
		if i < list.size():
			var m: Dictionary = list[i]
			var fd: Vector2 = m.fd
			feet_image.set_pixel(i, 0, Color(m.feet.x, m.feet.y, m.feet.z, 0.9))   # along: half its body length
			feet_image.set_pixel(i, 1, Color(fd.x, fd.y, 0.4, 0.85))                  # across, strength
		else:
			feet_image.set_pixel(i, 0, Color(0, -1000, 0, 1))
			feet_image.set_pixel(i, 1, Color(1, 0, 1, 0))
	feet_tex.update(feet_image)
	RenderingServer.global_shader_parameter_set("mover_count", list.size())


# ---------------------------------------------------------------- the figure
func _figure(at: Vector3, yaw_deg: float, which := "p2") -> Dictionary:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var path := "res://model/pass2/crea_needlejaw_a.glb" if which == "p2" else "res://model/pass1/crea_needlejaw_a.glb"
	doc.append_from_file(ProjectSettings.globalize_path(path), st)
	var root: Node3D = doc.generate_scene(st)
	add_child(root)
	root.position = at
	root.rotation_degrees.y = yaw_deg
	var skel: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D = root.find_children("*", "MeshInstance3D", true, false)[0]
	var bake := SUN_BAKE if at.x < 0.0 else SHADE_BAKE
	var m := _mat("char_mover", {"skin_tex": tex[which], "baked_light": Vector3(bake, bake, bake)})
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var ap := AnimationPlayer.new()
	root.add_child(ap)
	ap.root_node = NodePath("..")
	var lib := AnimationLibrary.new()
	var sp := str(root.get_path_to(skel))
	for c in clips[which]:
		lib.add_animation(c, _pose_clip(skel, sp, poses[which], clips[which][c]))
	for c in service:
		lib.add_animation("svc_" + c, _service_clip(skel, sp, service[c]))
	ap.add_animation_library("", lib)
	var f := {"root": root, "skel": skel, "ap": ap, "mat": m, "mesh": mi}
	figures.append(f)
	_feet()
	return f


func _pose_rot(skel: Skeleton3D, bone: int, pose: Dictionary) -> Quaternion:
	var rest := skel.get_bone_rest(bone).basis.get_rotation_quaternion()
	var n := skel.get_bone_name(bone)
	if not pose.has(n):
		return rest
	var e: Array = pose[n]
	return rest * Basis.from_euler(Vector3(deg_to_rad(e[0]), deg_to_rad(e[1]), deg_to_rad(e[2])), EULER_ORDER_XYZ).get_rotation_quaternion()


func _pose_clip(skel: Skeleton3D, sp: String, ps: Dictionary, c: Dictionary) -> Animation:
	var an := Animation.new()
	var keys: Array = c["keys"]
	an.length = float(keys[-1][0])
	an.loop_mode = Animation.LOOP_LINEAR if c.get("loop", false) else Animation.LOOP_NONE
	for b in skel.get_bone_count():
		var tr := an.add_track(Animation.TYPE_ROTATION_3D)
		an.track_set_path(tr, NodePath(sp + ":" + skel.get_bone_name(b)))
		for k in keys:
			an.rotation_track_insert_key(tr, float(k[0]), _pose_rot(skel, b, ps[k[1]]))
	var rb := skel.find_bone("root")
	var tp := an.add_track(Animation.TYPE_POSITION_3D)
	an.track_set_path(tp, NodePath(sp + ":root"))
	for k in keys:
		var mv: Array = ps[k[1]].get("root_move", [0, 0, 0])
		an.position_track_insert_key(tp, float(k[0]), skel.get_bone_rest(rb).origin + Vector3(mv[0], mv[1], mv[2]))
	return an


func _service_clip(skel: Skeleton3D, sp: String, c: Dictionary) -> Animation:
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
			an.track_set_path(tr, NodePath(sp + ":" + bone))
			for i in t["rotation"]["t"].size():
				var q: Array = t["rotation"]["v"][i]
				an.rotation_track_insert_key(tr, float(t["rotation"]["t"][i]), Quaternion(q[0], q[1], q[2], q[3]).normalized())
		if t.has("translation"):
			var tp := an.add_track(Animation.TYPE_POSITION_3D)
			an.track_set_path(tp, NodePath(sp + ":" + bone))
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
	_feet()


func _grab() -> Image:
	for i in SETTLE:
		await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	return im


func _save(im: Image, n: String) -> void:
	if shot_dir == "":
		return
	var o: Image = im.duplicate()
	if o.get_width() != 1280:
		o.resize(1280, 720, Image.INTERPOLATE_BILINEAR)
	o.save_jpg(shot_dir.path_join(n + ".jpg"), 0.92)


func _outline(on: bool) -> void:
	for f in figures:
		f["mesh"].material_override = black if on else f["mat"]
	for c in get_children():
		if c is MeshInstance3D and c != post:
			c.visible = not on
	post.material_override = black if on else post_mat
	RenderingServer.set_default_clear_color(Color.WHITE if on else Color(HAZE_DAY.x, HAZE_DAY.y, HAZE_DAY.z))


func _bbox(im: Image) -> Rect2i:
	var mn := Vector2i(1 << 20, 1 << 20)
	var mx := Vector2i(-1, -1)
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x, y).v < 0.5:
				mn = Vector2i(mini(mn.x, x), mini(mn.y, y))
				mx = Vector2i(maxi(mx.x, x), maxi(mx.y, y))
	return Rect2i(mn, mx - mn + Vector2i.ONE) if mx.x >= 0 else Rect2i()


# A copy of the region round c, enlarged k times with no smoothing, framed in white at the top
# right of the picture, so the figure at the middle and far reads can be seen in a small view.
func _inset(im: Image, c: Vector2, k: int) -> Image:
	var w := 312 / k
	var h := 176 / k
	var r := Rect2i(clampi(int(c.x) - w / 2, 0, 960 - w), clampi(int(c.y) - h / 2, 0, 540 - h), w, h)
	var part := im.get_region(r)
	part.resize(w * k, h * k, Image.INTERPOLATE_NEAREST)
	var o: Image = im.duplicate()
	var at := Vector2i(960 - w * k - 12, 12)
	o.fill_rect(Rect2i(at - Vector2i(2, 2), Vector2i(w * k + 4, h * k + 4)), Color.WHITE)
	o.blit_rect(part, Rect2i(0, 0, w * k, h * k), at)
	return o


# Places the eye at horizontal distance d from the figure's middle, along the given view
# (0 = in front of it, 45 = three-quarters, 90 = its side), at the party's eye height.
func _view(f: Dictionary, view_deg: float, d: float, look_h := 0.3) -> void:
	var r: Node3D = f["root"]
	var fwd := r.global_transform.basis.z.normalized()
	var mid := r.position + fwd * 0.15
	var dir := fwd.rotated(Vector3.UP, deg_to_rad(view_deg))
	cam.fov = 70.0
	cam.look_at_from_position(mid + dir * d + Vector3(0, EYE_H, 0), mid + Vector3(0, look_h, 0))


# ---------------------------------------------------------------- the pictures
# Nine: front, three-quarter and side, at the near, middle and far reads, in sun.
func _shot_reads() -> void:
	var d_mid := 0.6 * 540.0 / (32.0 * 2.0 * tan(deg_to_rad(35.0)))
	var reads := {"near": {"front": 2.0, "threeq": 1.8, "side": 2.1}, "mid": {"front": d_mid, "threeq": d_mid, "side": d_mid}, "far": {"front": 24.0, "threeq": 24.0, "side": 24.0}}
	var views := {"front": 0.0, "threeq": -45.0, "side": -90.0}
	var n := 10
	for rd in ["near", "mid", "far"]:
		for v in ["front", "threeq", "side"]:
			var f := _figure(Vector3(SUN_X, 0, -6.0), 135.0)
			_pose(f, "idle", 0.6)
			var d: float = reads[rd][v]
			var r: Node3D = f["root"]
			if rd == "far":
				# the post stands 1.2 m to the figure's side as the scale-giver
				post.visible = true
				post.position = r.position + r.global_transform.basis.x * 1.2 + Vector3(0, 0.9, 0)
			_view(f, views[v], d, 0.3 if rd == "near" else 0.5)
			_outline(true)
			var bb := _bbox(await _grab())
			_outline(false)
			var im := await _grab()
			if rd != "near":
				# centred on the figure's outline box (the far box also holds the post)
				var c := Vector2(bb.get_center()) if rd == "mid" else cam.unproject_position(r.position + Vector3(0, 0.35, 0))
				im = _inset(im, c, 4 if rd == "far" else 3)
			_save(im, "%02d_%s_%s" % [n, rd, v])
			print("reads %s %s: distance %.1f m, outline %d x %d px in the 960 x 540 picture" % [rd, v, d, bb.size.x, bb.size.y])
			post.visible = false
			n += 1
			_clear()


# Four lighting cases.
func _shot_light() -> void:
	# (a) in sun, standing on its cast shadow: three-quarters from a little above, near
	var f := _figure(Vector3(SUN_X, 0, -6.0), 135.0)
	_pose(f, "idle", 0.6)
	_view(f, -60.0, 3.4, 0.2)
	_save(await _grab(), "20_light_sun_and_shadow")
	# the feet against the shadow: low and close
	_view(f, -100.0, 1.5, 0.05)
	cam.look_at_from_position(cam.position - Vector3(0, 1.3, 0), f["root"].position + Vector3(0, 0.08, 0))
	_save(await _grab(), "20b_feet_on_shadow_low")
	_clear()
	# (b) under cover, lit by the party's light only (the eye's light)
	f = _figure(Vector3(SHADE_X, 0, -6.0), 200.0)
	_pose(f, "idle", 0.6)
	_view(f, 30.0, 3.0, 0.3)
	var torch := _omni(cam.position + Vector3(0, -0.1, 0), 1.0, 10.0, TORCH_RGB)
	_save(await _grab(), "21_light_covered_party_light_only")
	# (c) a spell passing: one effect light 0.9 m to its side, at 1 m, with the party's light
	var spell := _omni(f["root"].position + f["root"].global_transform.basis.x * 0.9 + Vector3(0, 1.0, 0.3), 1.0, 6.0, KINDLE_RGB)
	_save(await _grab(), "22_light_spell_passing")
	spell.queue_free()
	torch.queue_free()
	_clear()
	# (d) the wind-up (locked) in sun, from three-quarters, with its shadow
	f = _figure(Vector3(SUN_X, 0, -6.0), 135.0)
	_pose(f, "bite", 0.45)
	_view(f, -60.0, 3.6, 0.5)
	_save(await _grab(), "23_light_windup_in_sun")
	_clear()


# The wind-up from the party's eye at striking range (the bite begins at a gap of 2 to 3 m).
func _shot_strike() -> void:
	var f := _figure(Vector3(SUN_X, 0, -6.0), 135.0)
	_pose(f, "bite", 0.45)
	_view(f, 0.0, 2.5 + 0.9, 0.55)
	cam.fov = 70.0
	_save(await _grab(), "24_windup_eye_height_striking_range")
	_clear()


# First pass against second: facing the party, near (2 m) and mid (32 px), in sun.
func _shot_compare() -> void:
	var d_mid := 0.6 * 540.0 / (32.0 * 2.0 * tan(deg_to_rad(35.0)))
	var tiles: Array = []
	for d in [2.0, d_mid]:
		for which in ["p1", "p2"]:
			var f := _figure(Vector3(SUN_X, 0, -6.0), 135.0, which)
			_pose(f, "idle", 0.6)
			_view(f, 0.0, d, 0.3 if d < 3.0 else 0.5)
			var im := await _grab()
			if d > 3.0:
				# the middle read: crop round the figure and enlarge x4 with no smoothing
				var c := cam.unproject_position(f["root"].position + Vector3(0, 0.3, 0))
				im = im.get_region(Rect2i(int(c.x) - 60, int(c.y) - 34, 120, 68))
				im.resize(480, 270, Image.INTERPOLATE_NEAREST)
				_outline(true)
				var b := await _grab()
				_outline(false)
				var bb := _bbox(b)
				print("compare %s mid head-on: outline %d x %d px" % [which, bb.size.x, bb.size.y])
			else:
				im.resize(480, 270, Image.INTERPOLATE_BILINEAR)
			tiles.append(im)
			_clear()
	var sheet := Image.create(1280, 720, false, Image.FORMAT_RGB8)
	sheet.fill(Color(0.1, 0.1, 0.1))
	for i in 4:
		sheet.blit_rect(tiles[i], Rect2i(0, 0, 480, 270), Vector2i(120 + (i % 2) * 560, 60 + (i / 2) * 330))
	_save(sheet, "25_compare_first_and_second_pass_front")


# The walk: the service's clip with the figure carried forward at the speed its planted feet
# travel, so a planted foot stays put. Measures the slip; saves a strip with the shadow.
func _shot_walk() -> void:
	var f := _figure(Vector3(SUN_X, 0, -6.0), 90.0)
	var skel: Skeleton3D = f["skel"]
	var toe := skel.find_bone("frontToe.L")
	var ln: float = float(service["Walking"]["length"])
	var n := 40
	var zs: Array = []
	var ys: Array = []
	for k in n:
		_pose(f, "svc_Walking", ln * k / n)
		var p := skel.get_bone_global_pose(toe).origin
		zs.append(p.z)
		ys.append(p.y)
	var ymin: float = ys.min()
	var speeds: Array = []
	for k in n:
		var k2 := (k + 1) % n
		if ys[k] < ymin + 0.01 and ys[k2] < ymin + 0.01:
			speeds.append(-(zs[k2] - zs[k]) / (ln / n))
	var v := 0.0
	for s in speeds:
		v += s
	v /= maxf(speeds.size(), 1)
	print("walk: planted foot moves back at %.2f m/s in the clip (%d of %d samples planted); the figure is carried at that speed" % [v, speeds.size(), n])
	# carry the figure and measure the planted toe in the world
	var r: Node3D = f["root"]
	var start := r.position
	var slip := 0.0
	var prev := Vector3.INF
	var frames: Array = []
	cam.fov = 40.0
	for k in 2 * n:
		var t := ln * k / n
		r.position = start + Vector3(v * t, 0, 0)
		_pose(f, "svc_Walking", fmod(t, ln))
		var w := skel.global_transform * skel.get_bone_global_pose(toe).origin
		var kk := k % n
		if ys[kk] < ymin + 0.01 and prev != Vector3.INF:
			slip = maxf(slip, Vector2(w.x - prev.x, w.z - prev.z).length())
		prev = w if ys[kk] < ymin + 0.01 else Vector3.INF
		if k >= n and (k - n) % (n / 6) == 0 and frames.size() < 6:
			cam.look_at_from_position(r.position + Vector3(0.4, 1.0, 3.4), r.position + Vector3(0.4, 0.25, 0))
			var im := await _grab()
			im = im.get_region(Rect2i(160, 40, 640, 540))
			frames.append(im)
	print("walk: largest step of a planted toe between samples %.1f mm (a foot that swims moves; one that is planted does not)" % (slip * 1000.0))
	var sheet := Image.create(1280, 720, false, Image.FORMAT_RGB8)
	for i in frames.size():
		frames[i].resize(426, 360, Image.INTERPOLATE_BILINEAR)
		sheet.blit_rect(frames[i], Rect2i(0, 0, 426, 360), Vector2i((i % 3) * 427, (i / 3) * 360))
	_save(sheet, "26_walk_carried_with_shadow")
	_clear()


# Measures: outline growth of the wind-up from the party's eye (orthographic, as the first pass).
func _shot_measure() -> void:
	var f := _figure(Vector3(SUN_X, 0, -6.0), 0.0)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 3.0
	_outline(true)
	var r: Node3D = f["root"]
	cam.look_at_from_position(r.position + Vector3(0, 0.5, 6), r.position + Vector3(0, 0.5, 0))
	var res := {}
	for p in [["rest", "idle", 0.6], ["fight", "fight", 0.0], ["windup", "bite", 0.2], ["lock", "bite", 0.45], ["release", "bite", 0.55], ["open", "bite", 0.9]]:
		_pose(f, p[1], p[2])
		res[p[0]] = _bbox(await _grab())
	var px := 540.0 / cam.size
	var line := "measure, facing the party (metres): "
	for k in res:
		var bb: Rect2i = res[k]
		line += "%s %.2f wide x %.2f high | " % [k, bb.size.x / px, bb.size.y / px]
	print(line)
	_outline(false)
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	_clear()


# The cast shadow from above: the figure casting and not casting (the figure itself is the same
# in both, so only its shadow differs).
# Reports how far the shadow reaches on the ground and how much light it keeps at its darkest.
func _shot_shadow() -> void:
	var f := _figure(Vector3(SUN_X, 0, -6.0), 135.0)
	_pose(f, "idle", 0.6)
	var r: Node3D = f["root"]
	# a perspective eye straight above (an orthographic one drew no sun shadow here)
	cam.fov = 30.0
	cam.look_at_from_position(r.position + Vector3(0, 8, 0.001), r.position, Vector3(0, 0, -1))
	var on := await _grab()
	f["mesh"].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var off := await _grab()
	f["mesh"].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var px := 540.0 / (2.0 * 8.0 * tan(deg_to_rad(15.0)))
	var mn := Vector2i(1 << 20, 1 << 20)
	var mx := Vector2i(-1, -1)
	var least := 1.0
	var deep := 0
	for y in 540:
		for x in 960:
			var a := off.get_pixel(x, y).get_luminance()
			var b := on.get_pixel(x, y).get_luminance()
			var k := b / maxf(a, 0.01)
			if k < 0.9:
				mn = Vector2i(mini(mn.x, x), mini(mn.y, y))
				mx = Vector2i(maxi(mx.x, x), maxi(mx.y, y))
			if k < 0.6:
				deep += 1
			least = minf(least, k)
	print("shadow: darkened ground (kept under 0.9) spans %.2f x %.2f m; darkest keeps %.2f of the display value; ground keeping under 0.6: %.3f m2" % [(mx.x - mn.x + 1) / px, (mx.y - mn.y + 1) / px, least, deep / (px * px)])
	var shot: Image = on.duplicate()
	_save(shot, "27_shadow_from_above")
	cam.fov = 70.0
	_clear()

