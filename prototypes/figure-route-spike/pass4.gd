# PROTOTYPE - NOT FOR PRODUCTION
# Figure route spike, FOURTH pass (a copy of pass3.gd, changed where marked "fourth pass"): the
# creature's sun shadow seats it (the place's shadow_keep matched to its bake, and a shadow-only
# caster grown outward), the foot patch under cover also darkens the party's light, the legs on
# the body's green ramp, and a three-panel form choice with the sun crossing the view.
# What follows is the third pass's header.
# Figure route spike, third pass: the Needlejaw as the creature look test. A small walled court
# with a covered arcade, built here from the look test's textures and the joined spike's record
# shaders (ADR-0002), with: a soft form term on the mover (shaders/char_mover_form.gdshader, ways
# A, B and A+B, against the record's flat mover), the haze colour by room (per vertex on the
# world, an instance uniform on the figure: dark under the arcade), the sun's shadow under looks
# C, D and E, the party's light, a passing spell light, and one hit (R79's added fire card in its
# dim form during a tell, plus `scale` chips). Prints the measures; saves the owner's pictures.
# Run (see README.md):
#   godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility res://pass4.tscn -- --shots <dir> [--scene probe|pictures]
extends Node3D

const SETTLE := 4
const SUN_UP_DEG := 50.0
const SUN_AZ_DEG := -45.0          # to_sun points to +X +Z: shadows fall toward -X -Z
const HAZE_DAY := Vector3(0.62, 0.66, 0.70)
const HAZE_DARK := Vector3(0.03, 0.03, 0.035)   # ADR-0002 Decision 7's measured dark room colour
const HAZE_BLEND := 4.0
const TORCH_RGB := Color(1.0, 0.86, 0.68)
const KINDLE_RGB := Color(1.0, 0.55, 0.22)
const EYE_H := 1.7
const SUN_BAKE := 0.42
const SHADE_BAKE := 0.14
const ARCADE_X := 0.25             # the arcade's mouth; covered for x > ARCADE_X
const ARCADE_BACK := 8.0
const WALL_H := 3.0

var args := {}
var shot_dir := ""
var cam: Camera3D
var sun: DirectionalLight3D
var to_sun := Vector3.UP
var tex := {}
var feet_image: Image
var feet_tex: ImageTexture
var poses := {}
var clips := {}
var figures: Array = []
var boxes: Array = []              # occluders for the bake: [AABB]
var world_nodes: Array = []
var black: StandardMaterial3D
var chip_tex: ImageTexture
var world_mats: Array = []          # fourth pass: the ground's materials, for the place's shadow_keep
var place_keep := Vector3(0.094, 0.10, 0.1125)   # fourth pass: matched to the bake by the probe (0.10 green)
var grow := 0.0                      # fourth pass: the shadow caster's outward growth (m)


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
	for n in ["paving", "dressed", "earth", "moss", "rubble"]:
		tex[n] = _tex("res://textures/%s.png" % n)
	tex["sky"] = _tex("res://textures/sky.jpg", false)
	tex["skin"] = _tex("res://model/crea_needlejaw_a_128.png")
	_card_textures()
	var pj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/poses.json"))
	poses = pj["poses"]
	clips = pj["clips"]
	black = StandardMaterial3D.new()
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color.BLACK
	_sun("c")
	_world()
	cam = Camera3D.new()
	cam.fov = 70.0
	cam.far = 900.0
	add_child(cam)
	cam.make_current()
	print("renderer ", RenderingServer.get_current_rendering_method())
	var which: String = args.get("scene", "all")
	for s in ["probe", "pictures"]:
		if which == "all" or which == s:
			await call("_scene_" + s)
	print("done")
	get_tree().quit()


func _tex(path: String, mips := true) -> ImageTexture:
	var im := Image.load_from_file(ProjectSettings.globalize_path(path))
	im.convert(Image.FORMAT_RGB8)
	if mips:
		im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _mat(n: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % n)
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m


# R79's soft fire card picture (as the joined spike draws it) and a chip's flat dark colour.
func _card_textures() -> void:
	var fire := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var p := Vector2((x + 0.5) / 16.0 - 1.0, (y + 0.5) / 16.0 - 1.0)
			fire.set_pixel(x, y, Color(1, 1, 1, 1.0 - smoothstep(0.15, 0.95, p.length())))
	fire.generate_mipmaps()
	tex["fire"] = ImageTexture.create_from_image(fire)
	var chip := Image.create(4, 4, false, Image.FORMAT_RGB8)
	chip.fill(Color(0.16, 0.17, 0.10))   # the jaw's dark tone family: "thin dark chips" of `scale`
	chip_tex = ImageTexture.create_from_image(chip)


# ADR-0002 Decision 11's looks: c 2048 soft high; d 1024 soft low; e 1024 soft high.
func _sun(look: String) -> void:
	var size := 2048 if look == "c" else 1024
	var q := RenderingServer.SHADOW_QUALITY_SOFT_LOW if look == "d" else RenderingServer.SHADOW_QUALITY_SOFT_HIGH
	RenderingServer.directional_shadow_atlas_set_size(size, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(q)
	if sun == null:
		sun = DirectionalLight3D.new()
		sun.shadow_enabled = true
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance = 40.0
		sun.shadow_normal_bias = 0.0
		sun.light_angular_distance = 0.0
		sun.shadow_blur = 1.0
		add_child(sun)
		var el := deg_to_rad(SUN_UP_DEG)
		var az := deg_to_rad(SUN_AZ_DEG)
		to_sun = Vector3(cos(el) * cos(az), sin(el), -cos(el) * sin(az))
		sun.look_at_from_position(to_sun * 50.0, Vector3.ZERO)


# ---------------------------------------------------------------- the court (the stand-in bake)
func _ray_hits(p: Vector3) -> bool:
	for b: AABB in boxes:
		var t0 := 0.0
		var t1 := 200.0
		var ok := true
		for ax in 3:
			var o := p[ax]
			var d := to_sun[ax]
			var lo := b.position[ax]
			var hi := b.end[ax]
			if absf(d) < 1e-6:
				if o < lo or o > hi:
					ok = false
					break
			else:
				var ta := (lo - o) / d
				var tb := (hi - o) / d
				t0 = maxf(t0, minf(ta, tb))
				t1 = minf(t1, maxf(ta, tb))
				if t0 > t1:
					ok = false
					break
		if ok:
			return true
	return false


func _covered(p: Vector3) -> bool:
	return p.x > ARCADE_X and p.x < ARCADE_BACK and p.y < WALL_H - 0.01


# The bake's share of sun s, the baked light and the room's haze colour at a world point.
func _s(p: Vector3, n: Vector3) -> float:
	if n.dot(to_sun) <= 0.0 or _covered(p):
		return 0.0
	return 0.0 if _ray_hits(p + n * 0.03) else 1.0


func _bake(p: Vector3, n: Vector3, s: float) -> Color:
	var v: float
	if _covered(p):
		# deeper under the arcade the bounce falls off; the ceiling is darker still
		v = lerpf(0.18, 0.11, clampf((p.x - ARCADE_X) / 6.0, 0.0, 1.0))
		if n.y < -0.5:
			v *= 0.8
	else:
		var nl := clampf(n.dot(to_sun) / sin(deg_to_rad(SUN_UP_DEG)), 0.0, 1.15)
		v = SHADE_BAKE + (SUN_BAKE - SHADE_BAKE) * s * nl + 0.02 * sin(p.z * 0.9 + p.x * 0.6)
		if n.y > 0.5 and s < 0.5:
			v = SHADE_BAKE + 0.02 * sin(p.z * 0.9 + p.x * 0.6)
	return Color(v * 1.04, v, v * 0.92, 0.0)


# Decision 7's fade straight behind the opening: linear in depth over HAZE_BLEND, on the dark side.
func _haze_at(p: Vector3) -> Vector3:
	if p.x <= ARCADE_X:
		return HAZE_DAY
	return HAZE_DAY.lerp(HAZE_DARK, clampf((p.x - ARCADE_X) / HAZE_BLEND, 0.0, 1.0))


func _sheet(corner: Vector3, along: Vector3, up: Vector3, step := 0.5) -> ArrayMesh:
	var normal := along.cross(up).normalized()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	# fourth pass: wound so the front face looks along `normal` (Godot's front faces are clockwise).
	# Pass 3 wound them the other way; with cull_disabled they still drew, but NORMAL came out
	# flipped, so a dynamic light never lit the floor and the shade patch (faces looking up) never
	# drew. The sun's call does not use NORMAL, so the sunlit pictures were not affected.
	var order: Array = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
	var na := maxi(1, int(ceil(along.length() / step)))
	var nu := maxi(1, int(ceil(up.length() / step)))
	for iu in nu:
		for ia in na:
			for c: Vector2i in order:
				var fa := float(ia + c.x) / na
				var fu := float(iu + c.y) / nu
				var p := corner + along * fa + up * fu
				var s := _s(p, normal)
				var hz := _haze_at(p)
				st.set_color(_bake(p, normal, s))
				# UV in metres along the world, so tiles line up across faces
				var uv := Vector2(p.x + p.z, p.y) if absf(normal.y) < 0.5 else Vector2(p.x, p.z)
				st.set_uv(uv)
				st.set_custom(0, Color(s, hz.x, hz.y, hz.z))
				st.set_normal(normal)
				st.add_vertex(p)
	return st.commit()


func _mi(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	world_nodes.append(m)
	return m


# A box of world stone: five faces (no bottom), baked; an occluder for the bake.
func _box(lo: Vector3, hi: Vector3, mat: Material, occlude := true) -> void:
	var sz := hi - lo
	_mi(_sheet(Vector3(lo.x, hi.y, lo.z), Vector3(0, 0, sz.z), Vector3(sz.x, 0, 0)), mat)      # top, +Y
	_mi(_sheet(Vector3(lo.x, lo.y, hi.z), Vector3(sz.x, 0, 0), Vector3(0, sz.y, 0)), mat)      # +Z
	_mi(_sheet(Vector3(hi.x, lo.y, lo.z), Vector3(-sz.x, 0, 0), Vector3(0, sz.y, 0)), mat)     # -Z
	_mi(_sheet(Vector3(hi.x, lo.y, hi.z), Vector3(0, 0, -sz.z), Vector3(0, sz.y, 0)), mat)     # +X
	_mi(_sheet(Vector3(lo.x, lo.y, lo.z), Vector3(0, 0, sz.z), Vector3(0, sz.y, 0)), mat)      # -X
	if occlude:
		boxes.append(AABB(lo, sz))


func _wmat(params: Dictionary) -> ShaderMaterial:
	params["shadow_keep"] = place_keep
	var m := _mat(args.get("ground", "env_baked_vhaze_form"), params)
	world_mats.append(m)
	return m


# Fourth pass: the place's shadow_keep (a manifest figure in the record), on every ground material.
func _set_keep(k: Vector3) -> void:
	place_keep = k
	for m in world_mats:
		(m as ShaderMaterial).set_shader_parameter("shadow_keep", k)


func _world() -> void:
	var paving := _wmat({"tile_tex": tex["paving"], "tile_metres": 2.0})
	var earth := _wmat({"tile_tex": tex["earth"], "tile_metres": 3.0})
	var stone := _wmat({"tile_tex": tex["dressed"], "tile_metres": 1.5})
	var rubble := _wmat({"tile_tex": tex["rubble"], "tile_metres": 1.5})
	var moss := _wmat({"tile_tex": tex["moss"], "tile_metres": 1.5})
	# occluders first, so the floor's bake sees them
	var walls := [
		[Vector3(-14.6, 0, -8.6), Vector3(-14.0, 3.4, -2.0)], [Vector3(-14.6, 0, -2.0), Vector3(-14.0, 2.3, 1.5)],
		[Vector3(-14.6, 0, 1.5), Vector3(-14.0, 3.1, 8.6)],
		[Vector3(-14.0, 0, -8.6), Vector3(-6.0, 3.2, -8.0)], [Vector3(-6.0, 0, -8.6), Vector3(-2.5, 2.4, -8.0)],
		[Vector3(-2.5, 0, -8.6), Vector3(ARCADE_BACK + 0.6, WALL_H, -8.0)],
		[Vector3(-14.0, 0, 8.0), Vector3(-8.0, 2.9, 8.6)], [Vector3(-8.0, 0, 8.0), Vector3(ARCADE_BACK + 0.6, WALL_H, 8.6)],
		[Vector3(ARCADE_BACK, 0, -8.0), Vector3(ARCADE_BACK + 0.6, WALL_H, 8.0)],
	]
	var roof := [Vector3(ARCADE_X, WALL_H, -8.0), Vector3(ARCADE_BACK, WALL_H + 0.4, 8.0)]
	var pillars: Array = []
	for z in [-5.5, -2.0, 1.5, 5.0]:
		pillars.append([Vector3(ARCADE_X, 0, z - 0.3), Vector3(ARCADE_X + 0.6, WALL_H, z + 0.3)])
	var blocks := [[Vector3(-12.2, 0, -7.4), Vector3(-11.4, 0.5, -6.6)], [Vector3(-11.5, 0, -7.6), Vector3(-11.0, 0.3, -7.0)],
		[Vector3(-13.6, 0, 3.0), Vector3(-12.4, 0.8, 4.4)], [Vector3(-9.0, 0, 6.9), Vector3(-6.0, 0.55, 7.7)]]
	for w in walls:
		boxes.append(AABB(w[0], w[1] - w[0]))
	boxes.append(AABB(roof[0], roof[1] - roof[0]))
	for p in pillars:
		boxes.append(AABB(p[0], p[1] - p[0]))
	for b in blocks:
		boxes.append(AABB(b[0], b[1] - b[0]))
	# floor: earth round the edges of the court, paving in it and under the arcade
	_mi(_sheet(Vector3(-14.0, 0, -8.0), Vector3(0, 0, 16.0), Vector3(1.4, 0, 0)), earth)
	_mi(_sheet(Vector3(-12.6, 0, -8.0), Vector3(0, 0, 1.2), Vector3(12.85, 0, 0)), earth)
	_mi(_sheet(Vector3(-12.6, 0, 6.8), Vector3(0, 0, 1.2), Vector3(12.85, 0, 0)), earth)
	_mi(_sheet(Vector3(-12.6, 0, -6.8), Vector3(0, 0, 13.6), Vector3(12.85, 0, 0)), paving)
	_mi(_sheet(Vector3(ARCADE_X, 0, -8.0), Vector3(0, 0, 16.0), Vector3(ARCADE_BACK - ARCADE_X, 0, 0)), paving)
	for w in walls:
		_box(w[0], w[1], stone, false)
	_mi(_sheet(Vector3(ARCADE_BACK, WALL_H, -8.0), Vector3(0, 0, 16.0), Vector3(ARCADE_X - ARCADE_BACK, 0, 0)), stone)   # ceiling, faces down
	_box(Vector3(ARCADE_X, WALL_H, -8.0), Vector3(ARCADE_BACK, WALL_H + 0.4, 8.0), stone, false)
	for p in pillars:
		_box(p[0], p[1], stone, false)
	for i in blocks.size():
		_box(blocks[i][0], blocks[i][1], rubble if i < 2 else moss, false)
	# the sky
	var sky := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 400.0
	sph.height = 800.0
	sky.mesh = sph
	sky.material_override = _mat("sky_plain", {"sky_tex": tex["sky"], "horizon": HAZE_DAY})
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sky)
	world_nodes.append(sky)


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


func _feet() -> void:
	var list: Array = []
	for f in figures:
		var r: Node3D = f["root"]
		if r.visible:
			var fw := r.global_transform.basis.z
			list.append({"feet": r.position, "fd": Vector2(fw.x, fw.z).normalized()})
	for i in 16:
		if i < list.size():
			var m: Dictionary = list[i]
			var fd: Vector2 = m.fd
			# fourth pass: the patch about the size of where it stands (0.6 by 0.35 m half-sizes,
			# full inside 30% of that, gone at its edge), centred on the trunk
			var c: Vector3 = m.feet + Vector3(fd.x, 0, fd.y) * 0.05
			feet_image.set_pixel(i, 0, Color(c.x, c.y, c.z, 0.6))
			feet_image.set_pixel(i, 1, Color(fd.x, fd.y, 0.35, 0.85))
		else:
			feet_image.set_pixel(i, 0, Color(0, -1000, 0, 1))
			feet_image.set_pixel(i, 1, Color(1, 0, 1, 0))
	feet_tex.update(feet_image)
	RenderingServer.global_shader_parameter_set("mover_count", list.size())


# ---------------------------------------------------------------- the figure
func _figure(at: Vector3, yaw_deg: float, form := 3) -> Dictionary:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path("res://model/crea_needlejaw_a.glb"), st)
	var root: Node3D = doc.generate_scene(st)
	add_child(root)
	root.position = at
	root.rotation_degrees.y = yaw_deg
	var skel: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D = root.find_children("*", "MeshInstance3D", true, false)[0]
	var s := 0.0 if _covered(at + Vector3(0, 0.1, 0)) else (0.0 if _ray_hits(at + Vector3(0, 0.03, 0)) else 1.0)
	var bake := _bake(at, Vector3.UP, s).g
	var m := _mat("char_mover_form", {"skin_tex": tex["skin"], "baked_light": Vector3(bake * 1.04, bake, bake * 0.92), "form_mode": form})
	mi.material_override = m
	# fourth pass: the visible mesh casts nothing; a second instance of it, grown outward by
	# `grow` along its skinned normals and drawn only into the shadow map, casts the shadow
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var caster: MeshInstance3D = mi.duplicate()
	mi.get_parent().add_child(caster)
	caster.material_override = _mat("char_shadow_grow", {"grow": grow})
	caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	# the game's values for this mover: its room's haze colour and the bake's s under its feet
	mi.set_instance_shader_parameter("haze_colour", _haze_at(at))
	mi.set_instance_shader_parameter("sun_share", s)
	var ap := AnimationPlayer.new()
	root.add_child(ap)
	ap.root_node = NodePath("..")
	var lib := AnimationLibrary.new()
	var sp := str(root.get_path_to(skel))
	for c in clips:
		lib.add_animation(c, _pose_clip(skel, sp, clips[c]))
	ap.add_animation_library("", lib)
	var f := {"root": root, "skel": skel, "ap": ap, "mat": m, "mesh": mi, "caster": caster, "s": s, "bake": bake}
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
	var rb := skel.find_bone("root")
	var tp := an.add_track(Animation.TYPE_POSITION_3D)
	an.track_set_path(tp, NodePath(sp + ":root"))
	for k in keys:
		var mv: Array = poses[k[1]].get("root_move", [0, 0, 0])
		an.position_track_insert_key(tp, float(k[0]), skel.get_bone_rest(rb).origin + Vector3(mv[0], mv[1], mv[2]))
	return an


func _pose(f: Dictionary, clip: String, t: float) -> void:
	var ap: AnimationPlayer = f["ap"]
	ap.play(clip)
	ap.seek(t, true)
	ap.pause()


func _cast(f: Dictionary, on: bool) -> void:
	f["caster"].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _set_form(f: Dictionary, mode: int, dyn_wrap := 0) -> void:
	var m: ShaderMaterial = f["mat"]
	m.set_shader_parameter("form_mode", mode)
	m.set_shader_parameter("dyn_wrap", dyn_wrap)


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
	if o.get_width() != 1280 or o.get_height() != 720:
		o.resize(1280, 720, Image.INTERPOLATE_BILINEAR)
	o.save_jpg(shot_dir.path_join(n + ".jpg"), 0.92)


# The figure's pixels: draw it solid black on white with the world hidden.
func _mask() -> Image:
	for f in figures:
		f["mesh"].material_override = black
	for n in world_nodes:
		n.visible = false
	RenderingServer.set_default_clear_color(Color.WHITE)
	var im := await _grab()
	for f in figures:
		f["mesh"].material_override = f["mat"]
	for n in world_nodes:
		n.visible = true
	RenderingServer.set_default_clear_color(Color(HAZE_DAY.x, HAZE_DAY.y, HAZE_DAY.z))
	return im


# Luminance (0..255) of the figure's pixels: mean, 5th and 95th percentile.
func _fig_stats(im: Image, mask: Image) -> Dictionary:
	var v: Array = []
	var r := 0.0
	var g := 0.0
	var b := 0.0
	for y in im.get_height():
		for x in im.get_width():
			if mask.get_pixel(x, y).v < 0.5:
				# keep only pixels whose 3x3 neighbours are all figure: no edge blend with the ground
				var inner := true
				for dy in [-1, 1]:
					for dx in [-1, 1]:
						var xx := clampi(x + dx, 0, im.get_width() - 1)
						var yy := clampi(y + dy, 0, im.get_height() - 1)
						if mask.get_pixel(xx, yy).v >= 0.5:
							inner = false
				if inner:
					var c := im.get_pixel(x, y)
					v.append(c.get_luminance() * 255.0)
					r += c.r
					g += c.g
					b += c.b
	v.sort()
	if v.is_empty():
		return {"n": 0, "mean": 0.0, "p5": 0.0, "p95": 0.0, "rgb": Vector3.ZERO}
	var s := 0.0
	for x in v:
		s += x
	var n := float(v.size())
	return {"n": v.size(), "mean": s / n, "p5": v[int(n * 0.05)], "p95": v[int(n * 0.95)], "rgb": Vector3(r, g, b) * 255.0 / n}


# Per pixel, the figure's luminance under a form way over its luminance flat: the form's shade.
func _ratio_stats(im: Image, flat: Image, mask: Image) -> Dictionary:
	var v: Array = []
	for y in im.get_height():
		for x in im.get_width():
			if mask.get_pixel(x, y).v < 0.5:
				var a := flat.get_pixel(x, y).get_luminance()
				if a > 0.06:
					v.append(im.get_pixel(x, y).get_luminance() / a)
	v.sort()
	if v.is_empty():
		return {"p5": 0.0, "p50": 0.0, "p95": 0.0}
	var n := v.size()
	return {"p5": v[int(n * 0.05)], "p50": v[int(n * 0.5)], "p95": v[int(n * 0.95)]}


func _ground_lum(im: Image, at: Vector3) -> float:
	var p := cam.unproject_position(at)
	var s := 0.0
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			s += im.get_pixel(clampi(int(p.x) + dx, 0, 959), clampi(int(p.y) + dy, 0, 539)).get_luminance()
	return s / 25.0 * 255.0


func _eye(from: Vector3, at: Vector3, fov := 60.0) -> void:
	cam.fov = fov
	cam.look_at_from_position(from, at)


# ---------------------------------------------------------------- measures (fourth pass)
const FIG_SUN := Vector3(-6.5, 0, -1.5)
const FIG_COVER := Vector3(4.2, 0, -1.0)
const GROWS := [0.0, 0.04, 0.07, 0.10, 0.13]
const KEEPS := [0.32, 0.20, 0.15, 0.12, 0.10, 0.08, 0.06]
var wall_keep := 0.0               # what the wall's baked shadow keeps on the cobbles (display)
var pick_grow := 0.07
var depth_present := 0.8          # the probe's picks, kept so --scene pictures runs alone
var depth_strong := 1.0


func _top(at: Vector3, h := 8.0) -> void:
	cam.fov = 30.0
	cam.look_at_from_position(at + Vector3(0, h, 0.001), at, Vector3(0, 0, -1))


func _px_per_m(h := 8.0) -> float:
	return 540.0 / (2.0 * h * tan(deg_to_rad(15.0)))


func _win(im: Image, at: Vector3, r := 20) -> float:
	var p := cam.unproject_position(at)
	var s := 0.0
	var n := 0
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			s += im.get_pixel(clampi(int(p.x) + dx, 0, 959), clampi(int(p.y) + dy, 0, 539)).get_luminance()
			n += 1
	return s / n


# Ground kept under a caster: per pixel on/off, outside the figure's own pixels. `full` is the
# full shadow's value; the core is where at least 64% of full depth is reached (pass 3's "under
# 0.7" when full was 0.534), the deep core where 90% is.
func _sh_stats(on: Image, off: Image, mask: Image, full: float, ppm: float) -> Dictionary:
	var kmin := 1.0
	var core := 0
	var deep := 0
	var any := 0
	var mn := Vector2i(9999, 9999)
	var mx := Vector2i(-1, -1)
	for y in 540:
		for x in 960:
			if mask != null and mask.get_pixel(x, y).v < 0.5:
				continue
			var k := on.get_pixel(x, y).get_luminance() / maxf(off.get_pixel(x, y).get_luminance(), 0.004)
			if x % 3 == 0 and y % 3 == 0 and x > 2 and y > 2 and x < 957 and y < 537:
				# the darkest is taken over 5 x 5 means, so a dark crevice in the cobbles (where
				# Compatibility's dark end bends the ratio) does not set it
				var so := 0.0
				var sf := 0.0
				for dy in range(-2, 3):
					for dx in range(-2, 3):
						so += on.get_pixel(x + dx, y + dy).get_luminance()
						sf += off.get_pixel(x + dx, y + dy).get_luminance()
				kmin = minf(kmin, so / maxf(sf, 0.1))
			if k <= 1.0 - 0.64 * (1.0 - full):
				core += 1
			if k <= 1.0 - 0.9 * (1.0 - full):
				deep += 1
			if k < 0.9:
				any += 1
				mn = Vector2i(mini(mn.x, x), mini(mn.y, y))
				mx = Vector2i(maxi(mx.x, x), maxi(mx.y, y))
	return {"kmin": kmin, "core": core / (ppm * ppm), "deep": deep / (ppm * ppm), "any": any / (ppm * ppm), "w": (mx.x - mn.x + 1) / ppm, "h": (mx.y - mn.y + 1) / ppm}


func _scene_probe() -> void:
	RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
	_sun("c")
	# --- 1. the wall's (the arcade roof's) baked shadow on the cobbles, from above, no haze
	var a := Vector3(-0.7, 0, -1.5)
	var b := Vector3(-3.0, 0, -1.5)
	_top((a + b) * 0.5)
	var im := await _grab()
	var ka := _win(im, a)
	var kb := _win(im, b)
	wall_keep = ka / kb
	print("wall shadow: s %.0f at %s, s %.0f at %s; the ground keeps %.3f of its sunlit value in the baked shadow (bake %.3f / %.3f = %.3f)" % [_s(a, Vector3.UP), a, _s(b, Vector3.UP), b, wall_keep, _bake(a, Vector3.UP, 0.0).g, _bake(b, Vector3.UP, 1.0).g, _bake(a, Vector3.UP, 0.0).g / _bake(b, Vector3.UP, 1.0).g])
	# --- 2. the place's shadow_keep that gives a broad caster's full shadow that same value
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.6, 1.0, 1.6)
	box.mesh = bm
	box.material_override = _mat("char_shadow_grow", {"grow": 0.0})
	box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(box)
	box.position = Vector3(-9.0, 0.5, 2.0)
	var sh_c := Vector3(-9.0, 0, 2.0) - Vector3(to_sun.x, 0, to_sun.z) / to_sun.y * 0.5
	_top(sh_c)
	var best := 0.32
	var best_d := 9.0
	for kk in KEEPS:
		_set_keep(Vector3(kk, kk, kk) * Vector3(0.9375, 1.0, 1.125))
		box.visible = true
		var on := await _grab()
		box.visible = false
		var off := await _grab()
		var v := _win(on, sh_c, 6) / _win(off, sh_c, 6)
		print("  shadow_keep %.2f (green): a broad caster's full shadow keeps %.3f" % [kk, v])
		if absf(v - wall_keep) < best_d:
			best_d = absf(v - wall_keep)
			best = kk
	box.queue_free()
	_set_keep(Vector3(best, best, best) * Vector3(0.9375, 1.0, 1.125))
	print("  picked shadow_keep %.2f (green; red x0.94, blue x1.13 as the record's 0.30, 0.32, 0.36)" % best)
	# --- 3. the creature's shadow from above, no haze: growth of the shadow caster
	var ppm := _px_per_m()
	for g in GROWS:
		grow = g
		var f := _figure(FIG_SUN, 160.0, 3)
		var r: Node3D = f["root"]
		var line := "creature shadow, look c, caster grown %.2f m:" % g
		for pose in [["fight", 0.0], ["bite", 0.45]]:
			_pose(f, pose[0], pose[1])
			_top(r.position + Vector3(-0.4, 0, -0.4))
			var mask := await _mask()
			var on := await _grab()
			_cast(f, false)
			var off := await _grab()
			_cast(f, true)
			var st := _sh_stats(on, off, mask, wall_keep, ppm)
			line += " %s darkest %.3f, core %.2f m2 (deep %.2f), shadow %.2f by %.2f m |" % [pose[0], st.kmin, st.core, st.deep, st.w, st.h]
			if pose[0] == "fight" and is_equal_approx(g, pick_grow) and shot_dir != "":
				_save(on, "45_shadow_from_above_caster_grown")
		print(line)
		_clear()
	grow = pick_grow
	# under looks d and e at the picked growth, for the README
	for look in ["d", "e"]:
		_sun(look)
		var f := _figure(FIG_SUN, 160.0, 3)
		_pose(f, "fight", 0.0)
		_top(f["root"].position + Vector3(-0.4, 0, -0.4))
		var mask := await _mask()
		var on := await _grab()
		_cast(f, false)
		var off := await _grab()
		var st := _sh_stats(on, off, mask, wall_keep, ppm)
		print("  look %s, grown %.2f: darkest %.3f, core %.2f m2" % [look, grow, st.kmin, st.core])
		_clear()
	_sun("c")
	# --- 4. from the party's eye with haze: fight distance (3.4 m) and the middle distance (7.2 m)
	RenderingServer.global_shader_parameter_set("haze_far", 60.0)
	for d in [3.4, 7.2]:
		var f := _figure(FIG_SUN, 160.0, 3)
		_pose(f, "fight", 0.0)
		_eye(FIG_SUN + PARTY_OFF.normalized() * d + Vector3(0, EYE_H, 0), FIG_SUN + Vector3(-0.3, 0.35, 0.2), 60.0)
		var mask := await _mask()
		var on := await _grab()
		var wa := _win(on, a, 2)
		_cast(f, false)
		var off := await _grab()
		var st := _sh_stats(on, off, mask, wall_keep, 1.0)
		print("from the party's eye at %.1f m, haze on: the creature's shadow keeps %.3f at its darkest" % [d, st.kmin])
		_clear()
	# --- 5. the foot patch under cover with the party's light (PATCH_DYN), from above
	var fc := _figure(FIG_COVER, 235.0, 3)
	_pose(fc, "fight", 0.0)
	var eye := FIG_COVER + Vector3(-2.9, EYE_H, 1.6)
	var torch := _omni(eye + Vector3(0, -0.1, 0), 1.0, 10.0, TORCH_RGB)
	for hz in [1.0e6, 60.0]:
		RenderingServer.global_shader_parameter_set("haze_far", hz)
		_top(FIG_COVER, 2.6)
		var mask := await _mask()
		RenderingServer.global_shader_parameter_set("patch_on", 1.0)
		var pon := await _grab()
		RenderingServer.global_shader_parameter_set("patch_on", 0.0)
		var poff := await _grab()
		RenderingServer.global_shader_parameter_set("patch_on", 1.0)
		var st := _sh_stats(pon, poff, mask, wall_keep, _px_per_m(2.6))
		print("foot patch under cover, party light on, haze %s: darkest %.3f; darkened (under 0.9) %.2f by %.2f m, %.2f m2; core %.2f m2" % ["off" if hz > 1000 else "on (dark room)", st.kmin, st.w, st.h, st.any, st.core])
	torch.queue_free()
	_clear()
	# --- 6. the form, with the sun crossing the view: flat, present and stronger
	RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
	var f := _fig_cross()
	var mask := await _mask()
	_set_form(f, 0)
	var flat := await _grab()
	_set_form(f, 3)
	var want := [0.59, 0.45]
	var got := [9.0, 9.0]
	for dp in [0.6, 0.8, 1.0, 1.15, 1.3, 1.45, 1.6, 1.8]:
		(f["mat"] as ShaderMaterial).set_shader_parameter("form_depth", dp)
		var rs := _ratio_stats(await _grab(), flat, mask)
		print("  sun crossing the view, form_depth %.2f: shade side (5th pct) keeps %.3f of flat, median %.3f" % [dp, rs.p5, rs.p50])
		if absf(rs.p5 - want[0]) < got[0]:
			got[0] = absf(rs.p5 - want[0])
			depth_present = dp
		if absf(rs.p5 - want[1]) < got[1]:
			got[1] = absf(rs.p5 - want[1])
			depth_strong = dp
	print("  picked form_depth %.2f for 0.59 and %.2f for 0.45; the wall's shadow keeps %.3f" % [depth_present, depth_strong, wall_keep])
	_clear()
	RenderingServer.global_shader_parameter_set("haze_far", 60.0)
	cam.fov = 60.0


# ---------------------------------------------------------------- the owner's pictures
const FORM_WRAP := 0.0     # the pick (see README): plain Lambert, floored at the place's shadow tone
const PARTY_OFF := Vector3(3.0, 0, -1.6)   # the party's place from the creature in sun: 3.4 m


func _fig_sun(pose: String, t: float, form: int) -> Dictionary:
	var f := _figure(FIG_SUN, 160.0, form)
	(f["mat"] as ShaderMaterial).set_shader_parameter("form_wrap", FORM_WRAP)
	_pose(f, pose, t)
	_eye(FIG_SUN + PARTY_OFF + Vector3(0, EYE_H, 0), FIG_SUN + Vector3(-0.3, 0.35, 0.2), 60.0)
	return f


# R79's added fire card: faces the view, soft, blend_add, no depth.
func _fire_card(at: Vector3, size: float, colour: Vector3) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	var m := MeshInstance3D.new()
	m.mesh = q
	m.scale = Vector3(size, size, 1)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = size
	m.material_override = _mat("fx_card_add", {"card_tex": tex["fire"], "colour": colour})
	add_child(m)
	m.position = at
	return m


# `scale` chips: thin dark pieces with thickness, thrown away from the blow (rule 23, solid: 6).
func _chips(at: Vector3, away: Vector3, n: int, haze: Vector3, bake: float) -> Array:
	var out: Array = []
	var bm := BoxMesh.new()
	bm.size = Vector3(0.07, 0.014, 0.045)
	var mat := _mat("char_mover_form", {"skin_tex": chip_tex, "baked_light": Vector3(bake, bake, bake), "form_mode": 3, "form_wrap": FORM_WRAP})
	var side := away.cross(Vector3.UP).normalized()
	for i in n:
		var c := MeshInstance3D.new()
		c.mesh = bm
		c.material_override = mat
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # under shadow_min (R80)
		add_child(c)
		var k := float(i) / n
		c.position = at + away * (0.12 + 0.22 * fmod(k * 2.7, 1.0)) + side * (k - 0.5) * 0.5 + Vector3(0, 0.12 * sin(k * 9.0) + 0.05, 0)
		c.rotation = Vector3(k * 5.1, k * 3.3 + 0.4, k * 7.7)
		c.set_instance_shader_parameter("haze_colour", haze)
		c.set_instance_shader_parameter("sun_share", 1.0)
		out.append(c)
	return out


# The halves of two frames side by side: the middle 480 x 540 of each, left then right.
func _side_by_side(a: Image, b: Image) -> Image:
	var o := Image.create(960, 540, false, Image.FORMAT_RGB8)
	o.blit_rect(a, Rect2i(240, 0, 480, 540), Vector2i(0, 0))
	o.blit_rect(b, Rect2i(240, 0, 480, 540), Vector2i(480, 0))
	o.fill_rect(Rect2i(479, 0, 2, 540), Color(0.95, 0.95, 0.95))
	return o


# Fourth pass: the sun crossing the view (the camera neither on the sun's side nor the shade
# side): the eye stands at right angles to the sun's ground direction, the creature turned
# three-quarters toward the sun's side.
const CROSS_OFF := Vector3(2.4, 0, -2.4)


func _fig_cross() -> Dictionary:
	var f := _figure(FIG_SUN, 76.0, 3)
	(f["mat"] as ShaderMaterial).set_shader_parameter("form_wrap", FORM_WRAP)
	_pose(f, "fight", 0.0)
	var fwd: Vector3 = f["root"].global_transform.basis.z
	_eye(FIG_SUN + CROSS_OFF + Vector3(0, EYE_H, 0), FIG_SUN + fwd * 0.3 + Vector3(0, 0.3, 0), 58.0)
	return f


func _scene_pictures() -> void:
	RenderingServer.global_shader_parameter_set("haze_far", 60.0)
	_sun("c")
	grow = pick_grow
	# 40: the fight distance in sun, soft form (the present one), with the new shadow and legs
	var f := _fig_sun("fight", 0.0, 3)
	# the third pass's soft form exactly (form_depth 1, wrap 0)
	(f["mat"] as ShaderMaterial).set_shader_parameter("form_depth", 1.0)
	_save(await _grab(), "40_fight_distance_sun")
	_clear()
	# 41: three panels, the sun crossing the view: flat, present soft form, stronger
	f = _fig_cross()
	var cx := int(cam.unproject_position(FIG_SUN + (f["root"].global_transform.basis.z as Vector3) * 0.3 + Vector3(0, 0.3, 0)).x)
	var panels: Array = []
	for p in [[0, 1.0], [3, depth_present], [3, depth_strong]]:
		_set_form(f, p[0])
		(f["mat"] as ShaderMaterial).set_shader_parameter("form_depth", p[1])
		panels.append(await _grab())
	var sheet := Image.create(960, 540, false, Image.FORMAT_RGB8)
	var x0 := clampi(cx - 160, 0, 960 - 320)
	for i in 3:
		sheet.blit_rect(panels[i], Rect2i(x0, 0, 320, 540), Vector2i(i * 320, 0))
	for i in [1, 2]:
		sheet.fill_rect(Rect2i(i * 320 - 1, 0, 2, 540), Color(0.95, 0.95, 0.95))
	_save(sheet, "41_three_ways_flat_present_stronger")
	_clear()
	# 42: the middle distance in sun (7.2 m)
	f = _figure(FIG_SUN, 160.0, 3)
	(f["mat"] as ShaderMaterial).set_shader_parameter("form_wrap", FORM_WRAP)
	_pose(f, "fight", 0.0)
	_eye(FIG_SUN + PARTY_OFF.normalized() * 7.2 + Vector3(0, EYE_H, 0), FIG_SUN + Vector3(0, 0.4, 0), 70.0)
	_save(await _grab(), "42_mid_distance_sun")
	_clear()
	# 43: covered, the party's light only, with the foot patch
	f = _figure(FIG_COVER, 235.0, 3)
	(f["mat"] as ShaderMaterial).set_shader_parameter("form_wrap", FORM_WRAP)
	_pose(f, "fight", 0.0)
	var eye := FIG_COVER + Vector3(-2.9, EYE_H, 1.6)
	_eye(eye, FIG_COVER + Vector3(0.2, 0.35, -0.2), 60.0)
	var torch := _omni(eye + Vector3(0, -0.1, 0), 1.0, 10.0, TORCH_RGB)
	_save(await _grab(), "43_covered_party_light_foot_patch")
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	_save(await _grab(), "43b_covered_party_light_no_patch")
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	torch.queue_free()
	_clear()
	# 44: the wind-up held, struck by the kindle burst in its dim form, six `scale` chips
	f = _fig_sun("bite", 0.45, 3)
	var r: Node3D = f["root"]
	var blow := r.position + r.global_transform.basis.x * 0.22 + r.global_transform.basis.z * 0.05 + Vector3(0, 0.38, 0)
	var toward_eye := (cam.global_position - blow)
	toward_eye.y = 0
	var burst := _omni(blow + toward_eye.normalized() * 0.3, 0.3, 6.0, KINDLE_RGB)
	var cards: Array = []
	for i in 3:
		var o := Vector3(0.09 * (i - 1), 0.05 * (i % 2), 0.04 * i) + toward_eye.normalized() * (0.08 + 0.05 * i)
		cards.append(_fire_card(blow + o, 0.34 - 0.06 * i, Vector3(1.0, 0.55, 0.2) * 0.3))
	var away := (r.global_transform.basis.x + toward_eye.normalized() * 0.6).normalized()
	var chips := _chips(blow, away, 6, HAZE_DAY, f["bake"])
	_save(await _grab(), "44_windup_struck_by_kindle")
	burst.queue_free()
	for c in cards:
		c.queue_free()
	for c in chips:
		c.queue_free()
	_clear()
