# PROTOTYPE - NOT FOR PRODUCTION
# Joined-look spike for The Folded Kingdom. Runs, together, the parts of ADR-0002 (second form)
# that the technical director's review found never run together or never run at all:
#   m1  the record's light function + shade patch + look C + one sun + the torch (B2, B3)
#   m2  nine lights on one 16 m mesh, then on 8 m pieces (B1)
#   m3  R79's fight cards: order, haze, place light, fade, pictures (B4)
#   m4  three rooms on light layers, a light carried through a doorway; room lookup (B5)
#   compile  every shader on one quad, to see compile errors
# Builds the scene named by --scene in code, takes its pictures, prints lines that start with the
# scene's name, and quits:
#   godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility -- --scene m1 --shots <dir>
extends Node3D

const SETTLE := 3
const SUN_UP_DEG := 50.0
const HAZE_DAY := Vector3(0.62, 0.66, 0.70)
const TORCH_RGB := Color(1.0, 0.86, 0.68)
const KINDLE_RGB := Color(1.0, 0.55, 0.22)
const KEEP := Vector3(0.30, 0.32, 0.36)
const EYE_H := 1.7

var args := {}
var shot_dir := ""
var cam: Camera3D
var sun: DirectionalLight3D
var light_dir := Vector3.DOWN
var tex := {}
var shaders := {}
var feet_image: Image
var feet_tex: ImageTexture
var label: Label


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	for i in a.size():
		if a[i].begins_with("--"):
			var v := "1"
			if i + 1 < a.size() and not a[i + 1].begins_with("--"):
				v = a[i + 1]
			args[a[i].substr(2)] = v
	shot_dir = args.get("shots", "")
	print("renderer: ", RenderingServer.get_current_rendering_method(), " on ", RenderingServer.get_video_adapter_name(), " scene ", args.get("scene", "?"))
	print("max_lights_per_object = ", ProjectSettings.get_setting("rendering/limits/opengl/max_lights_per_object"), ", max_renderable_lights = ", ProjectSettings.get_setting("rendering/limits/opengl/max_renderable_lights"))
	feet_image = Image.create(16, 2, false, Image.FORMAT_RGBAF)
	feet_tex = ImageTexture.create_from_image(feet_image)
	RenderingServer.global_shader_parameter_add("haze_colour", RenderingServer.GLOBAL_VAR_TYPE_VEC3, HAZE_DAY)
	RenderingServer.global_shader_parameter_add("haze_far", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 60.0)
	RenderingServer.global_shader_parameter_add("mover_feet", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, feet_tex)
	RenderingServer.global_shader_parameter_add("mover_count", RenderingServer.GLOBAL_VAR_TYPE_INT, 0)
	RenderingServer.global_shader_parameter_add("patch_on", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	RenderingServer.global_shader_parameter_add("patch_reach_h", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.5)
	_make_textures()
	_make_label()
	await call("_run_" + args.get("scene", "compile"))
	print("done")
	get_tree().quit()


# ---------------------------------------------------------------- helpers
func _arg(k: String, d: float) -> float:
	return float(args[k]) if args.has(k) else d


func _img_tex(im: Image) -> ImageTexture:
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _make_textures() -> void:
	for n in ["paving", "dressed"]:
		var im := Image.load_from_file(ProjectSettings.globalize_path("res://textures/%s.png" % n))
		im.convert(Image.FORMAT_RGB8)
		tex[n] = _img_tex(im)
	var skin := Image.create(4, 4, false, Image.FORMAT_RGB8)
	skin.fill(Color(0.55, 0.40, 0.30))
	tex["skin"] = _img_tex(skin)
	var grey := Image.create(4, 4, false, Image.FORMAT_RGB8)
	grey.fill(Color(0.5, 0.5, 0.5))
	tex["grey"] = _img_tex(grey)
	# Fight card pictures, 32 by 32, drawn here: a soft round fire and a lumpy soft smoke puff.
	var fire := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	var smoke := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var p := Vector2((x + 0.5) / 16.0 - 1.0, (y + 0.5) / 16.0 - 1.0)
			var r := p.length()
			var af := 1.0 - smoothstep(0.15, 0.95, r)
			fire.set_pixel(x, y, Color(1, 1, 1, af))
			var lump := 0.12 * sin(p.x * 7.0 + 1.3) * cos(p.y * 6.0 - 0.4) + 0.08 * sin(p.x * 13.0 + p.y * 11.0)
			var asm := (1.0 - smoothstep(0.25, 0.95, r + lump)) * 0.85
			smoke.set_pixel(x, y, Color(1, 1, 1, clampf(asm, 0.0, 1.0)))
	tex["fire"] = _img_tex(fire)
	tex["smoke"] = _img_tex(smoke)


func _make_label() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	label = Label.new()
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(1, 1, 0.85))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 6)
	layer.add_child(label)


func _say(text: String, x := 10.0, y := 8.0) -> void:
	label.text = text
	label.position = Vector2(x, y)


func _shader(name: String) -> Shader:
	if not shaders.has(name):
		shaders[name] = load("res://shaders/%s.gdshader" % name)
	return shaders[name]


func _mat(name: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shader(name)
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m


# A flat sheet cut into step-metre squares. bake(p) -> Color (vertex colour), s(p) -> float.
func _sheet(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, bake: Callable, s: Callable, step := 0.5, haze: Callable = Callable()) -> ArrayMesh:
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
				st.set_color(bake.call(p))
				st.set_uv(Vector2(fa * along.length(), fu * up.length()))
				if haze.is_valid():
					var hz: Vector3 = haze.call(p)
					st.set_custom(0, Color(s.call(p), hz.x, hz.y, hz.z))
				else:
					st.set_custom(0, Color(s.call(p), 0, 0, 0))
				st.set_normal(normal)
				st.add_vertex(p)
	return st.commit()


func _mi(mesh: Mesh, mat: Material, parent: Node = null, casts := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent else self).add_child(m)
	return m


# The place's sun with look C (ADR-0002 Decision 11): 2048 map, soft high, reach 40, one split,
# normal bias 0, angular distance 0. Elevation 50 degrees; azimuth 0 puts the sun on +x.
func _sun_look_c(azimuth_deg := 0.0) -> void:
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
	var az := deg_to_rad(azimuth_deg)
	var to_sun := Vector3(cos(el) * cos(az), sin(el), -cos(el) * sin(az))
	sun.look_at_from_position(to_sun * 50.0, Vector3.ZERO)
	light_dir = -to_sun


func _camera(at: Vector3, look: Vector3) -> Camera3D:
	if cam == null:
		cam = Camera3D.new()
		cam.fov = 70.0
		add_child(cam)
	cam.look_at_from_position(at, look)
	cam.make_current()
	return cam


func _omni(at: Vector3, energy: float, rng: float, col := Color.WHITE, parent: Node = null) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = 1.0
	l.light_color = col
	l.light_specular = 0.0
	l.shadow_enabled = false
	(parent if parent else self).add_child(l)
	l.position = at
	return l


func _grab(n := "") -> Image:
	for i in SETTLE:
		await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	if shot_dir != "" and n != "":
		im.save_png(shot_dir.path_join(n + ".png"))
	return im


# Mean of a (2r+1)^2 window, in 255.
func _win(im: Image, at: Vector2, r := 3) -> Vector3:
	var s := Vector3.ZERO
	var n := 0
	for y in range(int(at.y) - r, int(at.y) + r + 1):
		for x in range(int(at.x) - r, int(at.x) + r + 1):
			if x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height():
				continue
			var c := im.get_pixel(x, y)
			s += Vector3(c.r, c.g, c.b)
			n += 1
	return s / maxf(n, 1) * 255.0


func _wl(im: Image, at: Vector2, r := 3) -> float:
	var v := _win(im, at, r)
	return (v.x + v.y + v.z) / 3.0


func _px(p: Vector3) -> Vector2:
	return cam.unproject_position(p)


# Where a pixel's ray meets the plane y = gy.
func _ground_at(px: Vector2, gy := 0.0) -> Vector3:
	var o := cam.project_ray_origin(px)
	var d := cam.project_ray_normal(px)
	if absf(d.y) < 1e-6:
		return Vector3(1e9, 0, 1e9)
	return o + d * ((gy - o.y) / d.y)


func _lin(x: float) -> float:
	return x / 12.92 if x < 0.04045 else pow((x + 0.055) / 1.055, 2.4)


func _srgb(x: float) -> float:
	x = maxf(x, 0.0)
	return 12.92 * x if x < 0.0031308 else 1.055 * pow(x, 1.0 / 2.4) - 0.055


func _cubic(c: float) -> float:
	return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878)


# What Compatibility shows for an unshaded ALBEDO value (light spike, probe5): sRGB of the cubic.
func _disp(c: float) -> float:
	return clampf(_srgb(_cubic(c)), 0.0, 1.0)


# Difference of two pictures; mask(x, y) -> bool limits the pixels compared (null: all).
func _diff(a: Image, b: Image, mask: Callable = Callable()) -> Dictionary:
	var tot := 0.0
	var off := 0
	var ch := 0
	var mx := 0.0
	var n := 0
	for y in a.get_height():
		for x in a.get_width():
			if mask.is_valid() and not mask.call(x, y):
				continue
			n += 1
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			var d := maxf(absf(p.r - q.r), maxf(absf(p.g - q.g), absf(p.b - q.b)))
			mx = maxf(mx, d)
			if d > 0.0:
				ch += 1
			tot += (absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b)) / 3.0
			if d > 12.0 / 255.0:
				off += 1
	var nn := float(maxi(n, 1))
	return {"mean": tot / nn * 255.0, "max": int(round(mx * 255.0)), "off": off / nn * 100.0, "changed": ch, "n": n}


func _ds(d: Dictionary) -> String:
	return "mean %.3f, max %d, %.2f%% off by >12, %d of %d pixels changed" % [d.mean, d.max, d.off, d.changed, d.n]


func _info() -> String:
	var vp := get_viewport()
	var vis := Viewport.RENDER_INFO_TYPE_VISIBLE
	var sh := Viewport.RENDER_INFO_TYPE_SHADOW
	return "draw calls %d (shadow %d), objects %d" % [
		vp.get_render_info(vis, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),
		vp.get_render_info(sh, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),
		vp.get_render_info(vis, Viewport.RENDER_INFO_OBJECTS_IN_FRAME)]


func _draws() -> int:
	return get_viewport().get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)


func _compose(ims: Array, n: String, labels: Array = []) -> void:
	var w := 960 / ims.size()
	var out := Image.create(960, 540, false, Image.FORMAT_RGB8)
	for i in ims.size():
		var x0 := (960 - w) / 2
		out.blit_rect(ims[i], Rect2i(x0, 0, w, 540), Vector2i(i * w, 0))
		if i > 0:
			out.fill_rect(Rect2i(i * w - 1, 0, 2, 540), Color(1, 1, 1))
	if shot_dir != "":
		out.save_jpg(shot_dir.path_join(n + ".jpg"), 0.85)


func _save_jpg(im: Image, n: String) -> void:
	if shot_dir != "":
		im.save_jpg(shot_dir.path_join(n + ".jpg"), 0.85)


# Shade patch movers: list of {feet, along, across, facing (deg), strength}.
func _set_feet(list: Array) -> void:
	for i in 16:
		if i < list.size():
			var m: Dictionary = list[i]
			var f := Vector2(cos(deg_to_rad(m.facing)), -sin(deg_to_rad(m.facing)))
			feet_image.set_pixel(i, 0, Color(m.feet.x, m.feet.y, m.feet.z, m.along))
			feet_image.set_pixel(i, 1, Color(f.x, f.y, m.across, m.strength))
		else:
			feet_image.set_pixel(i, 0, Color(0, -1000, 0, 1))
			feet_image.set_pixel(i, 1, Color(1, 0, 1, 0))
	feet_tex.update(feet_image)
	RenderingServer.global_shader_parameter_set("mover_count", list.size())


func _box_part(parent: Node3D, size: Vector3, at: Vector3, mat: Material, shadows_only: bool) -> void:
	var b := BoxMesh.new()
	b.size = size
	var m := MeshInstance3D.new()
	m.mesh = b
	m.material_override = mat
	m.position = at
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if shadows_only else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(m)


func _cap_part(parent: Node3D, r: float, h: float, at: Vector3, rot_z: float, mat: Material, shadows_only: bool) -> void:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	var m := MeshInstance3D.new()
	m.mesh = c
	m.material_override = mat
	m.position = at
	m.rotation_degrees.z = rot_z
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if shadows_only else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(m)


# The shadow spike's 1.8 m figure with a raised arm, built of boxes and capsules.
func _figure(at: Vector3, mat: Material, shadows_only := false) -> Node3D:
	var f := Node3D.new()
	f.position = at
	add_child(f)
	_box_part(f, Vector3(0.14, 0.86, 0.16), Vector3(-0.1, 0.43, 0), mat, shadows_only)
	_box_part(f, Vector3(0.14, 0.86, 0.16), Vector3(0.1, 0.43, 0), mat, shadows_only)
	_box_part(f, Vector3(0.42, 0.62, 0.24), Vector3(0, 1.17, 0), mat, shadows_only)
	_cap_part(f, 0.11, 0.3, Vector3(0, 1.65, 0), 0.0, mat, shadows_only)
	_cap_part(f, 0.055, 0.68, Vector3(-0.28, 1.12, 0), -6.0, mat, shadows_only)
	_cap_part(f, 0.055, 0.68, Vector3(0.38, 1.72, 0), -25.0, mat, shadows_only)
	return f


func _casts(n: Node, on: bool) -> void:
	for c in n.get_children():
		if c is GeometryInstance3D:
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# Share of light kept per channel (sRGB measure, as the shadow spike), darkest pixel near g.
func _keep_at(off: Image, on: Image, g: Vector3, r := 2) -> Vector3:
	var p := _px(g)
	var best := Vector3.ONE
	var bl := 2.0
	for y in range(int(p.y) - r, int(p.y) + r + 1):
		for x in range(int(p.x) - r, int(p.x) + r + 1):
			var a := off.get_pixel(x, y)
			var b := on.get_pixel(x, y)
			var k := Vector3(_lin(b.r) / _lin(a.r), _lin(b.g) / _lin(a.g), _lin(b.b) / _lin(a.b))
			if k.y < bl:
				bl = k.y
				best = k
	return best


func _keep_px(off: Image, on: Image, g: Vector3) -> Vector3:
	var q := _px(g)
	var a := off.get_pixelv(Vector2i(q))
	var b := on.get_pixelv(Vector2i(q))
	return Vector3(_lin(b.r) / _lin(a.r), _lin(b.g) / _lin(a.g), _lin(b.b) / _lin(a.b))


func _on_ground(p: Vector3) -> Vector3:
	return p + light_dir * (-p.y / light_dir.y)


# ---------------------------------------------------------------- compile: every shader on a quad
func _run_compile() -> void:
	_sun_look_c()
	_camera(Vector3(0, 1.7, 3), Vector3(0, 1, 0))
	var names := ["env_baked", "char_mover", "yardstick", "ref_ground", "ref_shadow_spike", "ref_shade_then_haze", "fx_card_add", "fx_card_mix", "fx_card_mix_lit", "fx_probe_instance"]
	var i := 0
	for n in names:
		var q := QuadMesh.new()
		var m := MeshInstance3D.new()
		m.mesh = q
		m.material_override = _mat(n)
		m.position = Vector3(-4.5 + i, 1, 0)
		add_child(m)
		i += 1
	_omni(Vector3(0, 1.5, 1), 1.0, 5.0)
	await _grab("compile")
	print("compile: drawn ", names.size(), " shaders (errors, if any, are above). ", _info())


# ---------------------------------------------------------------- M1: the joined function (B2, B3)
# Ground: sunlit (s 1) for x < -0.25, covered and dark (s 0) for x > 0.25, s fading across one
# 0.5 m square between. A ceiling at 3 m over the covered part. Haze far 60.
func _m1_s(p: Vector3) -> float:
	return clampf(0.5 - 2.0 * p.x, 0.0, 1.0) if p.x < 0.5 else 0.0


func _m1_bake(p: Vector3) -> Color:
	var sunny := _m1_s(Vector3(p.x, 0, p.z))
	var v := lerpf(0.14, 0.42, sunny) + 0.03 * sin(p.z * 0.7 + p.x * 0.5)
	if p.y > 2.9:
		v = 0.12 + 0.02 * sin(p.z * 0.5)
	return Color(v * 1.04, v, v * 0.92, 0.0)


var m1_world: Array = []


func _m1_build(mat_floor: Material, mat_wall: Material) -> Node3D:
	var w := Node3D.new()
	add_child(w)
	var b := Callable(self, "_m1_bake")
	var s := Callable(self, "_m1_s")
	var no := func(_p): return 0.0
	_mi(_sheet(Vector3(-12, 0, 5), Vector3(24, 0, 0), Vector3(0, 0, -50), Vector3.UP, b, s, 0.5), mat_floor, w)
	_mi(_sheet(Vector3(0.25, 3, 5), Vector3(11.75, 0, 0), Vector3(0, 0, -50), Vector3.DOWN, b, no, 0.5), mat_wall, w)
	_mi(_sheet(Vector3(12, 0, 5), Vector3(0, 0, -50), Vector3(0, 3, 0), Vector3.LEFT, b, no, 0.5), mat_wall, w)
	return w


func _m1_mats(shader: String, vlit_engine := false) -> Array:
	var f := _mat(shader, {"tile_tex": tex["paving"], "tile_metres": 2.0})
	var wl := _mat(shader, {"tile_tex": tex["dressed"], "tile_metres": 1.5})
	if shader == "env_baked":
		f.set_shader_parameter("vlit_engine", vlit_engine)
		wl.set_shader_parameter("vlit_engine", vlit_engine)
	if shader == "ref_shadow_spike":
		f.set_shader_parameter("shadow_keep", KEEP)
		wl.set_shader_parameter("tile_tex", tex["dressed"])
	return [f, wl]


func _ground_mask(pred: Callable) -> Callable:
	return func(x, y): return pred.call(_ground_at(Vector2(x + 0.5, y + 0.5)))


func _run_m1() -> void:
	if args.has("nohaze"):
		RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
		print("M1 haze off (haze_far 1e6), as the earlier spikes measured their targets")
	_sun_look_c()
	_camera(Vector3(0, EYE_H, 3), Vector3(0, 0.8, -12))
	var skin := _mat("char_mover", {"skin_tex": tex["skin"], "baked_light": Vector3(0.42, 0.42, 0.42)})
	var skin_dark := _mat("char_mover", {"skin_tex": tex["skin"], "baked_light": Vector3(0.14, 0.14, 0.14)})
	var fig_sun := _figure(Vector3(-2.5, 0, -5), skin)
	var fig_shade := _figure(Vector3(2.5, 0, -5), skin_dark)
	var feet := [
		{"feet": fig_sun.position, "along": 0.6, "across": 0.5, "facing": 0.0, "strength": 0.85},
		{"feet": fig_shade.position, "along": 0.6, "across": 0.5, "facing": 0.0, "strength": 0.85}]
	_set_feet(feet)
	var torch := _omni(Vector3(0, 1.6, 0), 1.0, 10.0, TORCH_RGB)
	torch.visible = false
	# the reference worlds
	var yard := _m1_build(_m1_mats("yardstick")[0], _m1_mats("yardstick")[1])
	var ref_l := _m1_build(_m1_mats("ref_ground")[0], _m1_mats("ref_ground")[1])
	var ref_s := _m1_build(_m1_mats("ref_shadow_spike")[0], _m1_mats("ref_shadow_spike")[1])
	var j_mats := [_m1_mats("env_baked", false), _m1_mats("env_baked", true)]
	var joined := [_m1_build(j_mats[0][0], j_mats[0][1]), _m1_build(j_mats[1][0], j_mats[1][1])]
	var worlds := {"yard": yard, "ref_light": ref_l, "ref_shadow": ref_s, "j_to_light": joined[0], "j_engine_light": joined[1]}
	var show := func(n: String) -> void:
		for k in worlds:
			worlds[k].visible = k == n
	var figs := [fig_sun, fig_shade]
	var figs_visible := func(v: bool) -> void:
		for f in figs:
			f.visible = v
	var figs_cast := func(v: bool) -> void:
		for f in figs:
			_casts(f, v)
	var is_sun := _ground_mask(func(g): return g.x < -0.3 and g.z < 4.0)
	var is_shade := _ground_mask(func(g): return g.x > 0.3 and g.z < 4.0)
	var conv := ["j_to_light", "j_engine_light"]
	var conv_name := {"j_to_light": "v_lit with to_light (the snippet)", "j_engine_light": "v_lit with engine_light (the guideline)"}

	# 1. sun only: no mover, no patch, no torch. Against the yardstick.
	figs_visible.call(false)
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	show.call("yard")
	var y_img := await _grab("m1_yard")
	for c in conv:
		show.call(c)
		var g := await _grab("m1_sun_only_" + c)
		print("M1 (1) sun only, %s, against the yardstick: %s" % [conv_name[c], _ds(_diff(y_img, g))])
	show.call("ref_light")
	print("M1 (1) sun only, light spike's measured shader against the yardstick: %s" % _ds(_diff(y_img, await _grab())))

	# 2. sun and patch, movers in place.
	figs_visible.call(true)
	for c in conv + ["ref_shadow"]:
		show.call(c)
		figs_cast.call(false)
		RenderingServer.global_shader_parameter_set("patch_on", 0.0)
		var a := await _grab()
		RenderingServer.global_shader_parameter_set("patch_on", 1.0)
		var b := await _grab("m1_patch_" + c)
		figs_cast.call(true)
		var cimg := await _grab("m1_patch_cast_" + c)
		var who: String = conv_name.get(c, "first-form shader (shadow spike, reference)")
		print("M1 (2) %s: patch on against off, ground with s 1: %s" % [who, _ds(_diff(a, b, is_sun))])
		var line := ""
		for dz in [0.15, 0.3, 0.45, 0.6]:
			var k := _keep_px(a, b, fig_shade.position + Vector3(0, 0, dz))
			line += "%.2f m: %.3f %.3f %.3f | " % [dz, k.x, k.y, k.z]
		print("M1 (2) %s: VC16(b) patch in shade, light kept in front of the feet (r g b): %s" % [who, line])
		print("M1 (2) %s: s6(b) movers casting against not, patch on, ground with s 0: %s" % [who, _ds(_diff(b, cimg, is_shade))])
		var kb := _keep_at(b, cimg, _on_ground(fig_sun.position + Vector3(0, 1.17, 0)))
		var kh := _keep_at(b, cimg, _on_ground(fig_sun.position + Vector3(0, 1.65, 0)))
		print("M1 (2) %s: s6(c) sunlit figure's shadow keeps under the body %.3f %.3f %.3f (shadow_keep 0.30 0.32 0.36, within 0.02: %s), under the head %.3f" % [who, kb.x, kb.y, kb.z, "yes" if absf(kb.x - KEEP.x) <= 0.02 and absf(kb.y - KEEP.y) <= 0.02 and absf(kb.z - KEEP.z) <= 0.02 else "no", kh.y])
	# s6(a): a mover standing 3.2 m up (an upper floor, not drawn) over the covered floor (s 0).
	var up := _figure(Vector3(5.0, 3.2, -9.0), skin, true)
	up.visible = false
	for c in conv:
		show.call(c)
		RenderingServer.global_shader_parameter_set("patch_on", 1.0)
		_set_feet(feet)
		var a2 := await _grab()
		up.visible = true
		_set_feet(feet + [{"feet": up.position, "along": 0.6, "across": 0.5, "facing": 0.0, "strength": 0.85}])
		var b2 := await _grab()
		up.visible = false
		print("M1 (2) %s: s6(a) mover on an upper floor 3.2 m over s 0 ground, casting and in the patch list: %s" % [conv_name[c], _ds(_diff(a2, b2))])
	_set_feet(feet)
	up.queue_free()

	# 3 and 4. the torch, in the dark part and in the sunlit part. Patch on, movers casting.
	figs_cast.call(true)
	for spot in [["dark part", Vector3(3.0, 1.6, -2.0)], ["sunlit part", Vector3(-3.0, 1.6, -2.0)]]:
		torch.position = spot[1]
		for patch in [0.0, 1.0]:
			RenderingServer.global_shader_parameter_set("patch_on", patch)
			torch.visible = true
			show.call("ref_light")
			var r_on := await _grab()
			torch.visible = false
			var r_off := await _grab()
			for c in conv:
				show.call(c)
				torch.visible = true
				var j_on := await _grab("m1_torch_%s_%s_p%d" % [spot[0].replace(" ", "_"), c, int(patch)])
				torch.visible = false
				var j_off := await _grab()
				print("M1 (3/4) torch in the %s, patch %s, %s: against the light spike's shader, torch on: %s | torch off: %s" % [spot[0], "on" if patch > 0 else "off", conv_name[c], _ds(_diff(r_on, j_on)), _ds(_diff(r_off, j_off))])
				if patch > 0 and c == "j_to_light":
					var floor_pt: Vector3 = spot[1] * Vector3(1, 0, 1) + Vector3(0, 0, -1.5)
					var fl := _wl(j_off, _px(floor_pt))
					var fl2 := _wl(j_on, _px(floor_pt))
					var ff: Vector3 = (fig_shade if spot[0] == "dark part" else fig_sun).position + Vector3(0, 1.1, 0.15)
					print("M1 (3/4) torch in the %s: floor 1.5 m beyond the torch %.1f -> %.1f in 255; nearest figure's chest %.1f -> %.1f; %s" % [spot[0], fl, fl2, _wl(j_off, _px(ff), 2), _wl(j_on, _px(ff), 2), _info()])
	torch.visible = false

	# the two conversions against each other, everything on (patch, casting, torch in the dark)
	show.call("j_to_light")
	torch.visible = true
	var t1 := await _grab()
	show.call("j_engine_light")
	var t2 := await _grab()
	torch.visible = false
	print("M1 (3/4) to_light against engine_light in v_lit, patch on, movers casting, torch on in the dark part: %s" % _ds(_diff(t1, t2)))
	# 5. B3: the shadow under haze. A slab's full shadow on sunlit ground at three distances,
	# against "shade, then haze" (ref_shade_then_haze). Movers hidden, patch off.
	figs_visible.call(false)
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	var ref_h := _m1_build(_m1_mats("ref_shade_then_haze")[0], _m1_mats("ref_shade_then_haze")[1])
	worlds["ref_haze"] = ref_h
	var slab := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(4, 0.1, 4)
	slab.mesh = bm
	slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(slab)
	for zc in [-6.0, -20.0, -30.0]:
		var centre := Vector3(-5.0, 0, zc)
		slab.position = centre - light_dir * (2.0 / -light_dir.y)
		var rect := Vector4(centre.x - 1.3, centre.z - 1.3, centre.x + 1.3, centre.z + 1.3)
		for m in ref_h.get_children():
			m.material_override.set_shader_parameter("shade_rect", rect)
		var inside := _ground_mask(func(g): return g.x > rect.x and g.x < rect.z and g.z > rect.y and g.z < rect.w)
		show.call("ref_haze")
		var ref_img := await _grab("m1_haze_ref_%d" % int(-zc))
		var h := centre.distance_to(cam.position) / 60.0
		var line := "slab shadow centred %.0f m from the eye (h %.2f): " % [centre.distance_to(cam.position), h]
		for c in conv:
			show.call(c)
			slab.visible = false
			var off := await _grab()
			slab.visible = true
			var on := await _grab("m1_haze_%s_%d" % [c, int(-zc)])
			var k := _keep_px(off, on, centre)
			line += "%s: against shade-then-haze %s, signed mean %+.2f (joined minus reference), light kept %.3f | " % [c, _ds(_diff(ref_img, on, inside)), _signed(on, ref_img, inside), k.y]
			if c == "j_to_light":
				var kr := _keep_px(off, ref_img, centre)
				line += "reference keeps %.3f, centre pixel joined %s reference %s | " % [kr.y, str(_win(on, _px(centre), 0)), str(_win(ref_img, _px(centre), 0))]
		print("M1 (5) B3 %s" % line)
	slab.queue_free()

	# pictures: the joined scene with movers, patch, torch off and on
	figs_visible.call(true)
	figs_cast.call(true)
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	show.call("j_to_light")
	RenderingServer.set_default_clear_color(Color(HAZE_DAY.x, HAZE_DAY.y, HAZE_DAY.z))
	torch.position = Vector3(2.0, 1.6, -1.5)
	_say("torch off", 250)
	var p_off := await _grab()
	torch.visible = true
	_say("torch on, in the covered part", 250)
	var p_on := await _grab()
	_say("")
	_compose([p_off, p_on], "01_joined_sun_shade_torch")


func _signed(a: Image, b: Image, mask: Callable) -> float:
	var t := 0.0
	var n := 0
	for y in a.get_height():
		for x in a.get_width():
			if not mask.call(x, y):
				continue
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			t += (p.r - q.r + p.g - q.g + p.b - q.b) / 3.0
			n += 1
	return t / maxf(n, 1) * 255.0


func _grab_world(w: Node3D, worlds: Dictionary, slab: Node3D, slab_on: bool) -> Image:
	for k in worlds:
		worlds[k].visible = worlds[k] == w
	slab.visible = slab_on
	return await _grab()


# ---------------------------------------------------------------- M2: nine lights on one mesh (B1)
# A 16 m floor (one mesh, or four 8 m pieces), dark bake, s 0, under the look-C sun. The party's
# light (range 10) and eight fight lights (reach 4 to 8 m) gathered round a fight. Top-down eye.
var m2_lights: Array = []
var m2_names: Array = []


func _m2_floor(pieces: bool) -> Node3D:
	var w := Node3D.new()
	add_child(w)
	var b := func(_p): return Color(0.06, 0.06, 0.06, 0)
	var no := func(_p): return 0.0
	var m := _mat("env_baked", {"tile_tex": tex["grey"], "tile_metres": 2.0})
	if pieces:
		for ix in 2:
			for iz in 2:
				_mi(_sheet(Vector3(-8 + ix * 8, 0, -8 + iz * 8), Vector3(8, 0, 0), Vector3(0, 0, 8), Vector3.UP, b, no, 1.0), m, w)
	else:
		_mi(_sheet(Vector3(-8, 0, -8), Vector3(16, 0, 0), Vector3(0, 0, 16), Vector3.UP, b, no, 1.0), m, w)
	return w


# Moves light l to `to` in 0.1 m steps; reports every step where the floor under another light
# jumps by more than 4 in 255 (a pop), and the largest such step.
func _m2_walk(l: OmniLight3D, to: Vector3) -> String:
	var prev := await _grab()
	var out := ""
	var big := 0.0
	var from := l.position
	var n := int(ceil(from.distance_to(to) / 0.1))
	for k in range(1, n + 1):
		l.position = from.lerp(to, float(k) / n)
		var im := await _grab()
		for i in m2_lights.size():
			var o: OmniLight3D = m2_lights[i]
			if o == l or not o.visible:
				continue
			var fp := _px(Vector3(o.position.x, 0, o.position.z))
			var d := _wl(im, fp, 3) - _wl(prev, fp, 3)
			big = maxf(big, absf(d))
			if absf(d) > 4.0:
				out += "step %d (moving light at %.1f, %.1f): under %s %+.1f; " % [k, l.position.x, l.position.z, m2_names[i], d]
		prev = im
	return (out if out != "" else "no pop") + " | largest step under another light %.1f in 255" % big


# Which lights are drawn on the floor: a light is drawn if hiding it changes pixels in `area`.
func _m2_drawn(area: Callable) -> Array:
	var all_on := await _grab()
	var drawn := []
	var dropped := []
	for i in m2_lights.size():
		if not m2_lights[i].visible:
			continue
		m2_lights[i].visible = false
		var im := await _grab()
		m2_lights[i].visible = true
		var d := _diff(all_on, im, area)
		if d.changed > 0:
			drawn.append(m2_names[i])
		else:
			dropped.append(m2_names[i])
	return [drawn, dropped]


func _run_m2() -> void:
	_sun_look_c()
	RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
	_camera(Vector3(0, 13, 0.01), Vector3(0, 0, 0))
	# The fight: centred 2.5 m from the floor's centre; the party 4.5 m from the centre on the other side.
	var fight := Vector3(-2.0, 0, -1.5)
	var fx_pos := [Vector3(0.0, 1.0, 0.0), Vector3(1.0, 1.2, 0.5), Vector3(-1.0, 1.0, 0.8), Vector3(0.6, 1.5, -1.0),
		Vector3(-0.8, 0.8, -0.9), Vector3(1.6, 1.0, -0.3), Vector3(-1.5, 1.4, 0.0), Vector3(0.2, 1.1, 1.6)]
	var reach := [6.0, 4.0, 8.0, 5.0, 6.0, 4.0, 7.0, 5.0]
	var party := _omni(Vector3(3.0, 1.6, 3.4), 1.0, 10.0, TORCH_RGB)
	m2_lights.append(party)
	m2_names.append("party")
	for i in 8:
		m2_lights.append(_omni(fight + fx_pos[i], 0.8, reach[i], KINDLE_RGB))
		m2_names.append("fx%d" % i)
	var line := ""
	for i in m2_lights.size():
		line += "%s at %.1f m from the floor's centre (reach %.0f); " % [m2_names[i], (m2_lights[i].position * Vector3(1, 0, 1)).length(), m2_lights[i].omni_range]
	print("M2 lights: ", line)
	var all_px := func(_x, _y): return true
	# (1) one 16 m mesh: all nine on.
	var one := _m2_floor(false)
	var r: Array = await _m2_drawn(all_px)
	print("M2 (1) one 16 m mesh, 9 lights, max_lights_per_object %d: drawn %s, dropped %s | %s" % [ProjectSettings.get_setting("rendering/limits/opengl/max_lights_per_object"), str(r[0]), str(r[1]), _info()])
	for i in m2_lights.size():
		m2_lights[i].visible = true
	_say("one 16 m mesh, 9 lights", 10)
	var pic_one := await _grab("m2_one_mesh_9")
	# (2) the ninth comes into reach: fx7 starts out of reach west of the floor and walks in.
	var mover: OmniLight3D = m2_lights[8]
	var home := mover.position
	mover.position = Vector3(-8.0 - mover.omni_range - 0.5, 1.1, home.z)
	print("M2 (2) one mesh: fx7 walks in from out of reach in 0.1 m steps: ", await _m2_walk(mover, Vector3(home.x, 1.1, home.z)))
	r = await _m2_drawn(all_px)
	print("M2 (2) after fx7 arrives: drawn %s, dropped %s" % [str(r[0]), str(r[1])])
	# (2b) the party walks 2 m toward the fight.
	var p0 := party.position
	print("M2 (2b) one mesh: the party's light walks 2 m in 0.1 m steps: ", await _m2_walk(party, p0 + Vector3(-1.4, 0, -1.4)))
	r = await _m2_drawn(all_px)
	print("M2 (2b) after the party moved: drawn %s, dropped %s" % [str(r[0]), str(r[1])])
	# (2c) the party's light is put out and lit again (hidden one frame).
	party.visible = false
	await _grab()
	party.visible = true
	r = await _m2_drawn(all_px)
	print("M2 (2c) after the party's light was hidden and shown again: drawn %s, dropped %s" % [str(r[0]), str(r[1])])
	party.position = p0
	# (2d) a drawn light ends (hidden when its fade reaches 0): does the dropped one pop in?
	var all_before := await _grab()
	var dropped_now: Array = r[1]
	var ender: OmniLight3D = m2_lights[1]
	ender.visible = false
	var after_end := await _grab()
	var pl := ""
	for i in m2_lights.size():
		if m2_names[i] in dropped_now:
			var fp := _px(Vector3(m2_lights[i].position.x, 0, m2_lights[i].position.z))
			pl += "under %s (dropped) %.1f -> %.1f; " % [m2_names[i], _wl(all_before, fp, 3), _wl(after_end, fp, 3)]
	print("M2 (2d) fx0 is hidden (its fade ended) in one frame: ", pl, " (fx0's own foot %.1f -> %.1f)" % [_wl(all_before, _px(Vector3(ender.position.x, 0, ender.position.z)), 3), _wl(after_end, _px(Vector3(ender.position.x, 0, ender.position.z)), 3)])
	ender.visible = true
	mover.position = home
	one.queue_free()
	await get_tree().process_frame
	# (3) four 8 m pieces, the same lights. Per piece, which lights are drawn.
	var four := _m2_floor(true)
	for ix in 2:
		for iz in 2:
			var x0 := -8.0 + ix * 8
			var z0 := -8.0 + iz * 8
			var area := _ground_mask(func(g): return g.x > x0 + 0.1 and g.x < x0 + 7.9 and g.z > z0 + 0.1 and g.z < z0 + 7.9)
			var touch := 0
			for l in m2_lights:
				var c := Vector3(clampf(l.position.x, x0, x0 + 8), 0, clampf(l.position.z, z0, z0 + 8))
				if c.distance_to(l.position) < l.omni_range:
					touch += 1
			var rr: Array = await _m2_drawn(area)
			print("M2 (3) 8 m piece x %.0f..%.0f z %.0f..%.0f (%d lights reach it): drawn %s, dropped %s" % [x0, x0 + 8, z0, z0 + 8, touch, str(rr[0]), str(rr[1])])
	print("M2 (3) four pieces: ", _info())
	# the seam: fx1 (reach 4, over the piece x -8..0 z -8..0) across the border z = 0, at x = -1.
	var seam_on := await _grab()
	var fx1: OmniLight3D = m2_lights[2]
	fx1.visible = false
	var seam_off := await _grab()
	fx1.visible = true
	var sl := ""
	for zz in [-0.3, -0.1, 0.1, 0.3]:
		var q := _px(Vector3(fx1.position.x, 0, zz))
		sl += "z %+.1f: %.1f (fx1 off %.1f); " % [zz, _wl(seam_on, q, 1), _wl(seam_off, q, 1)]
	print("M2 (3) the seam at the piece border z = 0 under fx1's pool, x %.1f: %s" % [fx1.position.x, sl])
	var sx := ""
	for xx in [-0.3, -0.1, 0.1, 0.3]:
		var q2 := _px(Vector3(xx, 0, -1.0))
		sx += "x %+.1f: %.1f (fx1 off %.1f); " % [xx, _wl(seam_on, q2, 1), _wl(seam_off, q2, 1)]
	print("M2 (3) the seam at the piece border x = 0 under fx1's pool, z -1.0: %s" % sx)
	_say("four 8 m pieces, the same 9 lights", 10)
	var pic_four := await _grab("m2_pieces_9")
	_say("")
	_compose([pic_one, pic_four], "m2_one_against_pieces")
	_save_jpg(pic_four, "m2_pieces_full")
	_save_jpg(pic_one, "m2_one_full")
	four.queue_free()


# ---------------------------------------------------------------- M3: R79's fight cards (B4)
var card_alpha := {}


# The card picture's alpha at its middle, as linear filtering reads it (mean of the 4 middle texels).
func _centre_alpha(n: String) -> float:
	if card_alpha.has(n):
		return card_alpha[n]
	var im: Image = tex[n].get_image()
	im.decompress()
	var a := (im.get_pixel(15, 15).a + im.get_pixel(16, 15).a + im.get_pixel(15, 16).a + im.get_pixel(16, 16).a) / 4.0
	card_alpha[n] = a
	return a


func _card(kind: String, at: Vector3, size: float, params := {}) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	var m := MeshInstance3D.new()
	m.mesh = q
	m.scale = Vector3(size, size, 1)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = size
	var p := {"card_tex": tex["fire" if kind == "fire" else "smoke"]}
	if kind == "fire":
		p["colour"] = Vector3(1.0, 0.55, 0.2)
	for k in params:
		p[k] = params[k]
	var sh := "fx_card_add" if kind == "fire" else ("fx_card_mix_lit" if params.get("lit", false) else "fx_card_mix")
	p.erase("lit")
	m.material_override = _mat(sh, p)
	add_child(m)
	m.position = at
	return m


# Display value the model expects after blending one card over `under` (vec3 in 0..1).
func _blend(under: Vector3, kind: String, c: Vector3, a: float) -> Vector3:
	var src := Vector3(_disp(c.x), _disp(c.y), _disp(c.z))
	if kind == "fire":
		return (under + src * a).clamp(Vector3.ZERO, Vector3.ONE)
	return under * (1.0 - a) + src * a


func _v3(im: Image, p: Vector2) -> Vector3:
	return _win(im, p, 1) / 255.0


func _fmt(v: Vector3) -> String:
	return "(%.0f %.0f %.0f)" % [v.x * 255.0, v.y * 255.0, v.z * 255.0]


func _run_m3() -> void:
	_sun_look_c()
	var mats := _m1_mats("env_baked", false)
	_m1_build(mats[0], mats[1])
	RenderingServer.set_default_clear_color(Color(HAZE_DAY.x, HAZE_DAY.y, HAZE_DAY.z))
	var fire_c := Vector3(1.0, 0.55, 0.2)
	var smoke_c := Vector3(0.5, 0.48, 0.45)
	var sun_place := 0.42
	var smoke_lit := smoke_c * sun_place * 2.0
	var a_fire := _centre_alpha("fire")
	var a_smoke := _centre_alpha("smoke")
	print("M3 card pictures 32 x 32, alpha at the middle: fire %.3f, smoke %.3f" % [a_fire, a_smoke])

	# (a) order. Haze off so the blend model is exact. Cards on the eye's middle ray.
	RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
	var eye := Vector3(-5, EYE_H, 3)
	_camera(eye, Vector3(-5, 1.2, -10))
	var fwd := -cam.global_transform.basis.z
	var mid := Vector2(480, 270)
	var bg := _v3(await _grab(), mid)
	# single cards: the model against the engine
	for kind in ["fire", "smoke"]:
		var c := _card(kind, eye + fwd * 5.0, 1.2, {"place_light": Vector3(sun_place, sun_place, sun_place), "colour": fire_c if kind == "fire" else smoke_c})
		var got := _v3(await _grab(), mid)
		var want := _blend(bg, kind, fire_c if kind == "fire" else smoke_lit, a_fire if kind == "fire" else a_smoke)
		print("M3 (a) one %s card over ground %s: engine %s, model %s" % [kind, _fmt(bg), _fmt(got), _fmt(want)])
		c.queue_free()
	for arr in [["smoke", "fire", "smoke"], ["fire", "smoke", "fire"]]:
		for prio_mode in ["one priority", "fixed class order (smoke 0, fire 1)"]:
			var cards := []
			for i in 3:
				var kind: String = arr[i]
				var d := 4.0 + i   # arr[0] nearest
				var cc := _card(kind, eye + fwd * d, 0.3 * d, {"place_light": Vector3(sun_place, sun_place, sun_place), "colour": fire_c if kind == "fire" else smoke_c})
				if prio_mode != "one priority":
					cc.material_override.render_priority = 1 if kind == "fire" else 0
				cards.append(cc)
			var got := _v3(await _grab("m3a_%s_%s" % ["-".join(arr), "prio" if prio_mode != "one priority" else "one"]), mid)
			# true order: far to near
			var v := bg
			for i in [2, 1, 0]:
				v = _blend(v, arr[i], fire_c if arr[i] == "fire" else smoke_lit, a_fire if arr[i] == "fire" else a_smoke)
			# all smoke first, then fire
			var w := bg
			for i in [2, 1, 0]:
				if arr[i] == "smoke":
					w = _blend(w, "smoke", smoke_lit, a_smoke)
			for i in [2, 1, 0]:
				if arr[i] == "fire":
					w = _blend(w, "fire", fire_c, a_fire)
			print("M3 (a) near to far %s, %s: engine %s | true back-to-front %s | smoke-then-fire %s" % [str(arr), prio_mode, _fmt(got), _fmt(v), _fmt(w)])
			for cc in cards:
				cc.queue_free()
	# near-equal depth: fire and smoke side by side, 0.03 m apart in depth, overlapping in the middle.
	var fa := _card("fire", Vector3(-5.25, 1.5, -2.0), 1.0, {"colour": fire_c})
	var sm := _card("smoke", Vector3(-4.75, 1.5, -2.03), 1.0, {"place_light": Vector3(sun_place, sun_place, sun_place), "colour": smoke_c})
	var line := ""
	var prev_v := -1.0
	var flips := 0
	var pop := 0.0
	for k in 21:
		var ex := -5.6 + k * 0.06
		cam.global_position = Vector3(ex, EYE_H, 3)
		cam.rotation = Vector3(deg_to_rad(-3.0), 0, 0)
		var im := await _grab()
		var v := _wl(im, _px(Vector3(-5.0, 1.5, -2.0)), 1)
		if prev_v >= 0.0 and absf(v - prev_v) > 4.0:
			flips += 1
			pop = maxf(pop, absf(v - prev_v))
			line += "eye x %.2f: %.1f -> %.1f; " % [ex, prev_v, v]
		prev_v = v
	print("M3 (a) fire at 5.00 m and smoke at 5.03 m, overlapping, eye sliding 1.2 m sideways in 6 cm steps: %d jumps in the overlap (%s), largest %.1f in 255" % [flips, line, pop])
	# the same with the eye turning on the spot
	cam.global_position = Vector3(-5.0, EYE_H, 3)
	line = ""
	prev_v = -1.0
	flips = 0
	pop = 0.0
	for k in 21:
		cam.rotation = Vector3(deg_to_rad(-3.0), deg_to_rad(-8.0 + k * 0.8), 0)
		var im2 := await _grab()
		var v2 := _wl(im2, _px(Vector3(-5.0, 1.5, -2.015)), 1)
		if prev_v >= 0.0 and absf(v2 - prev_v) > 4.0:
			flips += 1
			pop = maxf(pop, absf(v2 - prev_v))
			line += "turn %.1f deg: %.1f -> %.1f; " % [-8.0 + k * 0.8, prev_v, v2]
		prev_v = v2
	print("M3 (a) the same, eye turning 16 degrees on the spot in 0.8 degree steps: %d jumps (%s), largest %.1f" % [flips, line, pop])
	# off-axis: fire nearer in depth (5.00) but 1 m to the side; smoke farther in depth (5.06) on the axis.
	fa.position = Vector3(-4.0, 1.5, -2.0)
	sm.position = Vector3(-5.0, 1.5, -2.06)
	fa.scale = Vector3(1.4, 1.4, 1)
	sm.scale = Vector3(1.4, 1.4, 1)
	cam.global_position = eye
	cam.rotation = Vector3.ZERO
	var im3 := await _grab("m3a_offaxis")
	fa.visible = false
	sm.visible = false
	var bg3 := _v3(await _grab(), _px(Vector3(-4.5, 1.5, -2.03)))
	fa.visible = true
	sm.visible = true
	var got3 := _v3(im3, _px(Vector3(-4.5, 1.5, -2.03)))
	# alpha of each card at that point: 0.5 m from each centre on a 1.4 m card -> r = 0.714 of half-size
	var r := 0.5 / 0.7
	var af := 1.0 - smoothstep(0.15, 0.95, r)
	var as_ := (1.0 - smoothstep(0.25, 0.95, r)) * 0.85
	var smoke_first := _blend(_blend(bg3, "smoke", smoke_lit, as_), "fire", fire_c, af)
	var fire_first := _blend(_blend(bg3, "fire", fire_c, af), "smoke", smoke_lit, as_)
	print("M3 (a) off-axis pair (fire depth 5.00 at 1 m aside, distance %.3f; smoke depth 5.06 on axis, distance %.3f): engine %s | smoke drawn first (fire on top, right by depth) %s | fire drawn first (smoke on top, by distance) %s (alphas from the formula, lumps ignored)" % [eye.distance_to(fa.position), eye.distance_to(sm.position), _fmt(got3), _fmt(smoke_first), _fmt(fire_first)])
	fa.queue_free()
	sm.queue_free()

	# (b) haze: cards at 5 m and 30 m, both forms.
	RenderingServer.global_shader_parameter_set("haze_far", 60.0)
	cam.global_position = eye
	cam.rotation = Vector3.ZERO
	cam.look_at(Vector3(-5, 1.8, -20))
	for dist in [5.0, 30.0]:
		var at := eye + Vector3(0, 0.0, -dist)
		var h: float = dist / 60.0
		var sp := _px(at)
		var bk: float = 0.3 * dist
		var back := _mi(_sheet(at + Vector3(-bk, -bk, -0.5), Vector3(2 * bk, 0, 0), Vector3(0, 2 * bk, 0), Vector3.BACK, func(_p): return Color(0.06, 0.06, 0.06, 0), func(_p): return 0.0, bk), _mat("env_baked", {"tile_tex": tex["grey"]}))
		var bgh := _v3(await _grab(), sp)
		for kind in ["fire", "smoke"]:
			for form in [0, 1]:
				var cd := _card(kind, at, 0.25 * dist, {"place_light": Vector3(sun_place, sun_place, sun_place), "haze_form": form, "colour": fire_c if kind == "fire" else smoke_c})
				var got := _v3(await _grab("m3b_%s_%d_f%d" % [kind, int(dist), form]), sp)
				cd.queue_free()
				var truth: Vector3
				if kind == "fire":
					var src := Vector3(_disp(fire_c.x), _disp(fire_c.y), _disp(fire_c.z)) * a_fire
					truth = (bgh + src * (1.0 - h)).clamp(Vector3.ZERO, Vector3.ONE)
				else:
					var s2 := Vector3(_disp(smoke_lit.x), _disp(smoke_lit.y), _disp(smoke_lit.z))
					truth = bgh * (1.0 - a_smoke) + s2.lerp(HAZE_DAY, h) * a_smoke
				var fname: String = ("scaled by (1-h)" if form == 0 else "mixed toward haze") if kind == "fire" else ("colour mixed toward haze, alpha kept" if form == 0 else "colour kept, alpha x (1-h)")
				if kind == "smoke" and form == 1:
					back.queue_free()
				print("M3 (b) %s card at %.0f m (h %.2f), %s: ground %s, engine %s, truth (card in clear air, then haze) %s, error %.1f in 255" % [kind, dist, h, fname, _fmt(bgh), _fmt(got), _fmt(truth), ((got - truth).abs().x + (got - truth).abs().y + (got - truth).abs().z) / 3.0 * 255.0])

	# (c) place light on see-through cards, in the dark part, torch at the eye.
	var eye_d := Vector3(4, EYE_H, 2)
	cam.global_position = eye_d
	cam.look_at(Vector3(4, 1.3, -6))
	var torch := _omni(eye_d + Vector3(0, -0.1, 0), 1.0, 10.0, TORCH_RGB)
	var dark_place := 0.14
	var at_c := Vector3(4, 1.4, -2)
	var cp := _px(at_c)
	torch.visible = false
	var bg_off := _v3(await _grab(), cp)
	torch.visible = true
	var bg_on := _v3(await _grab(), cp)
	print("M3 (c) behind the card (dark part, 4 m): torch off %s, on %s" % [_fmt(bg_off), _fmt(bg_on)])
	var ways := [["unshaded, authored colour (no place light)", {"place_light": Vector3(0.5, 0.5, 0.5)}],
		["way A: unshaded, place light handed in", {"place_light": Vector3(dark_place, dark_place, dark_place)}],
		["way B: lit through the light function", {"place_light": Vector3(dark_place, dark_place, dark_place), "lit": true}]]
	for w in ways:
		var p: Dictionary = w[1].duplicate()
		p["colour"] = smoke_c
		var cdd := _card("smoke", at_c, 1.2, p)
		torch.visible = false
		var off := _v3(await _grab("m3c_%s_off" % w[0].substr(0, 5)), cp)
		torch.visible = true
		var on := _v3(await _grab("m3c_%s_on" % w[0].substr(0, 5)), cp)
		print("M3 (c) smoke card, %s: torch off %s, torch on %s (card's own centre)" % [w[0], _fmt(off), _fmt(on)])
		cdd.queue_free()
	torch.visible = false
	# way B against way A in sun, no torch: should match if the lit card draws once
	cam.global_position = eye
	cam.look_at(Vector3(-5, 1.2, -10))
	var at_s := eye + (-cam.global_transform.basis.z) * 4.0
	var res := []
	for lit in [false, true]:
		var p2 := {"place_light": Vector3(sun_place, sun_place, sun_place), "colour": smoke_c}
		if lit:
			p2["lit"] = true
		var cs := _card("smoke", at_s, 1.2, p2)
		res.append(_v3(await _grab(), Vector2(480, 270)))
		cs.queue_free()
	print("M3 (c) in sun, no torch: way A %s, way B %s (B draws the shadowed sun's own pass as well?)" % [_fmt(res[0]), _fmt(res[1])])
	# cost: 60 smoke cards each way, torch on, sun shadow on
	cam.global_position = eye_d
	cam.look_at(Vector3(4, 1.3, -6))
	torch.visible = true
	var base_draws := 0
	await _grab()
	base_draws = _draws()
	for lit in [false, true]:
		var group := Node3D.new()
		add_child(group)
		var shared := _card("smoke", at_c, 0.3, {"place_light": Vector3(dark_place, dark_place, dark_place), "colour": smoke_c, "lit": lit})
		var mat_sh: Material = shared.material_override
		shared.queue_free()
		for i in 60:
			var c6 := MeshInstance3D.new()
			c6.mesh = QuadMesh.new()
			c6.material_override = mat_sh
			c6.scale = Vector3(0.3, 0.3, 1)
			c6.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			group.add_child(c6)
			c6.position = Vector3(2.6 + (i % 10) * 0.3, 0.6 + (i / 10) * 0.3, -2.0 - i * 0.01)
		await _grab()
		print("M3 (c) cost: 60 smoke cards, %s, torch on, sun's shadow on: %d draw calls above the scene's %d | %s" % ["way B (lit)" if lit else "way A (unshaded)", _draws() - base_draws, base_draws, _info()])
		group.queue_free()
		await get_tree().process_frame

	# (d) the fade: 60 added cards with fade i/59, three ways.
	var cols := 10
	var fade_res := {}
	var grid := func(i: int) -> Vector3: return Vector3(2.4 + (i % cols) * 0.36, 0.5 + (i / cols) * 0.36, -2.5)
	torch.visible = false
	await _grab()
	base_draws = _draws()
	var bgd := await _grab()
	for way in ["instance uniform (one shared material)", "MultiMesh colour alpha", "one material per card"]:
		var holder := Node3D.new()
		add_child(holder)
		if way.begins_with("instance"):
			var shm := _mat("fx_probe_instance", {"card_tex": tex["fire"], "colour": fire_c})
			for i in 60:
				var c7 := MeshInstance3D.new()
				c7.mesh = QuadMesh.new()
				c7.material_override = shm
				c7.scale = Vector3(0.3, 0.3, 1)
				c7.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				holder.add_child(c7)
				c7.position = grid.call(i)
				c7.set_instance_shader_parameter("fade", i / 59.0)
		elif way.begins_with("MultiMesh"):
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = QuadMesh.new()
			mm.instance_count = 60
			for i in 60:
				mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(0.3, 0.3, 1)), grid.call(i)))
				mm.set_instance_color(i, Color(1, 1, 1, i / 59.0))
			var mmi := MultiMeshInstance3D.new()
			mmi.multimesh = mm
			mmi.material_override = _mat("fx_card_add", {"card_tex": tex["fire"], "colour": fire_c, "haze_form": 0})
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(mmi)
		else:
			for i in 60:
				var c8 := MeshInstance3D.new()
				c8.mesh = QuadMesh.new()
				c8.material_override = _mat("fx_card_add", {"card_tex": tex["fire"], "colour": fire_c, "fade": i / 59.0})
				c8.scale = Vector3(0.3, 0.3, 1)
				c8.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				holder.add_child(c8)
				c8.position = grid.call(i)
		var imd := await _grab("m3d_" + way.substr(0, 8).replace(" ", "_"))
		var cent := []
		for i in 60:
			cent.append(_v3(imd, _px(grid.call(i))))
		fade_res[way] = cent
		var dl := ""
		for i in [0, 15, 30, 45, 59]:
			var pp := _px(grid.call(i))
			var add := _v3(imd, pp) - _v3(bgd, pp)
			dl += "fade %.2f adds %.1f (red), model %.1f; " % [i / 59.0, add.x * 255.0, _disp(fire_c.x * a_fire * i / 59.0 * (1.0 - grid.call(i).distance_to(eye_d) / 60.0)) * 255.0]
		print("M3 (d) %s: %d draw calls for 60 cards | %s" % [way, _draws() - base_draws, dl])
		holder.queue_free()
		await get_tree().process_frame
	var worst := 0.0
	var worst_i := -1
	for i in 60:
		var dd: Vector3 = (fade_res["instance uniform (one shared material)"][i] - fade_res["one material per card"][i]).abs() * 255.0
		if dd.x > worst:
			worst = dd.x
			worst_i = i
	var worst2 := 0.0
	for i in 60:
		var dd2: Vector3 = (fade_res["MultiMesh colour alpha"][i] - fade_res["one material per card"][i]).abs() * 255.0
		worst2 = maxf(worst2, dd2.x)
	print("M3 (d) over all 60 card centres, against one material per card: instance uniform differs by up to %.1f in 255 (card %d, fade %.3f); MultiMesh by up to %.1f" % [worst, worst_i, worst_i / 59.0, worst2])
	# order inside one MultiMesh: two smoke instances, the far one listed last
	var mm2 := MultiMesh.new()
	mm2.transform_format = MultiMesh.TRANSFORM_3D
	mm2.use_colors = true
	mm2.mesh = QuadMesh.new()
	mm2.instance_count = 2
	mm2.set_instance_transform(0, Transform3D(Basis().scaled(Vector3(1, 1, 1)), Vector3(4.0, 1.4, -1.0)))
	mm2.set_instance_transform(1, Transform3D(Basis().scaled(Vector3(1.6, 1.6, 1)), Vector3(4.0, 1.4, -3.0)))
	mm2.set_instance_color(0, Color(1, 1, 1, 1))
	mm2.set_instance_color(1, Color(1, 1, 1, 1))
	var mmi2 := MultiMeshInstance3D.new()
	mmi2.multimesh = mm2
	var dark_smoke := _mat("fx_card_mix", {"card_tex": tex["smoke"], "colour": Vector3(0.5, 0.5, 0.5), "place_light": Vector3(0.5, 0.5, 0.5)})
	mmi2.material_override = dark_smoke
	add_child(mmi2)
	mm2.set_instance_color(0, Color(1.6, 1.6, 1.6, 1))
	mm2.set_instance_color(1, Color(0.1, 0.1, 0.1, 1))
	var mm_im := await _grab("m3d_multimesh_order")
	var near_alone := _card("smoke", Vector3(4.0, 1.4, -1.0), 1.0, {"colour": Vector3(0.8, 0.8, 0.8), "place_light": Vector3(0.5, 0.5, 0.5)})
	var far_alone := _card("smoke", Vector3(4.0, 1.4, -3.0), 1.6, {"colour": Vector3(0.05, 0.05, 0.05), "place_light": Vector3(0.5, 0.5, 0.5)})
	mmi2.visible = false
	var sep_im := await _grab()
	near_alone.queue_free()
	far_alone.queue_free()
	mmi2.queue_free()
	var cpx := _px(Vector3(4.0, 1.4, -1.0))
	print("M3 (d) one MultiMesh of 2 smoke cards (near listed first) against 2 separate cards: %s (centre %s against %s). Near card pale, far card dark: if the MultiMesh drew in list order (near first) the dark far card would cover the pale one." % [_ds(_diff(mm_im, sep_im)), _fmt(_v3(mm_im, cpx)), _fmt(_v3(sep_im, cpx))])

	# (e) pictures: the burst with its light and smoke in the dark part (torch on), and in sun.
	for spot in [["dark part, torch on", Vector3(3.6, 0.0, -4.0), eye_d, dark_place], ["in sun", Vector3(-4.0, 0.0, -4.0), eye, sun_place]]:
		var base: Vector3 = spot[1]
		cam.global_position = spot[2]
		cam.look_at(base + Vector3(0, 1.0, 0))
		torch.visible = spot[0].begins_with("dark")
		torch.position = spot[2] + Vector3(0, -0.1, 0)
		var burst := _omni(base + Vector3(0, 1.2, 0), 1.0, 6.0, KINDLE_RGB)
		var parts := []
		parts.append(_card("smoke", base + Vector3(0.35, 1.5, 0.2), 1.3, {"colour": smoke_c, "place_light": Vector3(spot[3], spot[3], spot[3]), "lit": true}))
		parts.append(_card("fire", base + Vector3(0, 1.2, 0.0), 0.9, {"colour": fire_c}))
		parts.append(_card("fire", base + Vector3(-0.25, 1.35, 0.1), 0.6, {"colour": Vector3(1.0, 0.75, 0.35)}))
		parts.append(_card("smoke", base + Vector3(-0.4, 1.1, 0.4), 1.0, {"colour": smoke_c, "place_light": Vector3(spot[3], spot[3], spot[3]), "lit": true}))
		var skin := _mat("char_mover", {"skin_tex": tex["skin"], "baked_light": Vector3(spot[3], spot[3], spot[3])})
		var fig := _figure(base + Vector3(0.9, 0, -0.6), skin)
		burst.visible = false
		for pc in parts:
			pc.visible = false
		var before := await _grab()
		burst.visible = true
		for pc in parts:
			pc.visible = true
		var after := await _grab()
		_compose([before, after], "m3e_burst_" + ("dark" if spot[0].begins_with("dark") else "sun"))
		_save_jpg(after, "m3e_burst_full_" + ("dark" if spot[0].begins_with("dark") else "sun"))
		print("M3 (e) burst %s: floor under the burst %.1f -> %.1f in 255; figure %.1f -> %.1f; %s" % [spot[0], _wl(before, _px(base + Vector3(0.6, 0, 0.6))), _wl(after, _px(base + Vector3(0.6, 0, 0.6))), _wl(before, _px(fig.position + Vector3(0, 1.1, 0.15)), 2), _wl(after, _px(fig.position + Vector3(0, 1.1, 0.15)), 2), _info()])
		burst.queue_free()
		for pc in parts:
			pc.queue_free()
		fig.queue_free()
		await get_tree().process_frame


# ---------------------------------------------------------------- m3i: instance uniforms in detail
func _run_m3i() -> void:
	RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
	RenderingServer.set_default_clear_color(Color(0, 0, 0))
	_camera(Vector3(0, 0, 4), Vector3(0, 0, 0))
	var grid := func(i: int) -> Vector3: return Vector3(-1.8 + (i % 10) * 0.4, -1.0 + (i / 10) * 0.4, 0)
	var fire_c := Vector3(0.6, 0.3, 0.1)
	var shm := _mat("fx_probe_instance", {"card_tex": tex["fire"], "colour": fire_c})
	var inst := []
	for i in 60:
		var c := MeshInstance3D.new()
		c.mesh = QuadMesh.new()
		c.material_override = shm
		c.scale = Vector3(0.3, 0.3, 1)
		add_child(c)
		c.position = grid.call(i)
		c.set_instance_shader_parameter("fade", i / 59.0)
		inst.append(c)
	var line := ""
	for frames in [3, 30]:
		for k in frames:
			await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		var bad := 0
		var worst := 0.0
		for i in 60:
			var got := im.get_pixelv(Vector2i(_px(grid.call(i)))).r
			var want := _disp(fire_c.x * i / 59.0)
			if absf(got - want) * 255.0 > 2.0:
				bad += 1
			worst = maxf(worst, absf(got - want) * 255.0)
		line += "after %d frames: %d of 60 cards off by more than 2 (worst %.1f); " % [frames, bad, worst]
	print("M3i instance uniform fade, 60 cards, one shared material: ", line)
	var detail := ""
	var im2 := get_viewport().get_texture().get_image()
	for i in range(0, 60, 1):
		var got2 := im2.get_pixelv(Vector2i(_px(grid.call(i)))).r * 255.0
		detail += "%d:%.0f/%.0f " % [i, got2, _disp(fire_c.x * i / 59.0) * 255.0]
	print("M3i card: got/expected red: ", detail)
	# change every value each frame (a fade running), then read back
	for i in 60:
		inst[i].set_instance_shader_parameter("fade", 1.0 - i / 59.0)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var im3 := get_viewport().get_texture().get_image()
	var bad3 := 0
	for i in 60:
		if absf(im3.get_pixelv(Vector2i(_px(grid.call(i)))).r - _disp(fire_c.x * (1.0 - i / 59.0))) * 255.0 > 2.0:
			bad3 += 1
	print("M3i after all 60 values changed, 2 frames later: %d of 60 off by more than 2" % bad3)


# ---------------------------------------------------------------- M4: rooms on light layers (B5)
# Three rooms in a row, each 8 by 6 m, walls 3 m high and 0.2 m thick: A (x 0..8), B (8..16),
# C (16..24). A and B share a wall at x 8 with a doorway 1.2 m wide (z 2.4..3.6, 2.2 m high);
# B and C share a wall at x 16 with no opening. Room A is layer 2, B layer 3, C layer 4.
const ROOM_W := 8.0
const ROOM_D := 6.0
const DOOR_Z0 := 2.4
const DOOR_Z1 := 3.6
const DOOR_H := 2.2
var m4_rooms := ["A", "B", "C"]


func _room_layer(r: int) -> int:
	return 1 << (r + 1)


func _m4_wall(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, room: int, mat: Material, w: Node3D) -> void:
	var b := func(_p): return Color(0.07, 0.07, 0.07, 0)
	var no := func(_p): return 0.0
	var m := _mi(_sheet(corner, along, up, normal, b, no, 0.5), mat, w)
	m.layers = _room_layer(room)


func _m4_build() -> Node3D:
	var w := Node3D.new()
	add_child(w)
	var fm := _mat("env_baked", {"tile_tex": tex["paving"], "tile_metres": 2.0})
	var wm := _mat("env_baked", {"tile_tex": tex["dressed"], "tile_metres": 1.5})
	var b := func(_p): return Color(0.06, 0.06, 0.06, 0)
	var no := func(_p): return 0.0
	for r in 3:
		var x0 := r * ROOM_W
		var f := _mi(_sheet(Vector3(x0, 0, 0), Vector3(ROOM_W, 0, 0), Vector3(0, 0, ROOM_D), Vector3.UP, b, no, 0.5), fm, w)
		f.layers = _room_layer(r)
		# north and south walls
		_m4_wall(Vector3(x0, 0, 0.0), Vector3(ROOM_W, 0, 0), Vector3(0, 3, 0), Vector3.BACK, r, wm, w)
		_m4_wall(Vector3(x0, 0, ROOM_D), Vector3(ROOM_W, 0, 0), Vector3(0, 3, 0), Vector3.FORWARD, r, wm, w)
		# west face (x0 + 0.1) facing +x, east face (x0 + 8 - 0.1) facing -x
		var wx := x0 + 0.1
		var ex := x0 + ROOM_W - 0.1
		if r == 1:   # B's west face has the doorway
			_m4_wall(Vector3(wx, 0, 0), Vector3(0, 0, DOOR_Z0), Vector3(0, 3, 0), Vector3.RIGHT, r, wm, w)
			_m4_wall(Vector3(wx, 0, DOOR_Z1), Vector3(0, 0, ROOM_D - DOOR_Z1), Vector3(0, 3, 0), Vector3.RIGHT, r, wm, w)
			_m4_wall(Vector3(wx, DOOR_H, DOOR_Z0), Vector3(0, 0, DOOR_Z1 - DOOR_Z0), Vector3(0, 3 - DOOR_H, 0), Vector3.RIGHT, r, wm, w)
		else:
			_m4_wall(Vector3(wx, 0, 0), Vector3(0, 0, ROOM_D), Vector3(0, 3, 0), Vector3.RIGHT, r, wm, w)
		if r == 0:   # A's east face has the doorway
			_m4_wall(Vector3(ex, 0, 0), Vector3(0, 0, DOOR_Z0), Vector3(0, 3, 0), Vector3.LEFT, r, wm, w)
			_m4_wall(Vector3(ex, 0, DOOR_Z1), Vector3(0, 0, ROOM_D - DOOR_Z1), Vector3(0, 3, 0), Vector3.LEFT, r, wm, w)
			_m4_wall(Vector3(ex, DOOR_H, DOOR_Z0), Vector3(0, 0, DOOR_Z1 - DOOR_Z0), Vector3(0, 3 - DOOR_H, 0), Vector3.LEFT, r, wm, w)
		else:
			_m4_wall(Vector3(ex, 0, 0), Vector3(0, 0, ROOM_D), Vector3(0, 3, 0), Vector3.LEFT, r, wm, w)
	# the doorway's reveals (the wall's thickness), on A's layer and B's
	_m4_wall(Vector3(7.9, 0, DOOR_Z0), Vector3(0.2, 0, 0), Vector3(0, DOOR_H, 0), Vector3.BACK, 0, wm, w)
	_m4_wall(Vector3(7.9, 0, DOOR_Z1), Vector3(0.2, 0, 0), Vector3(0, DOOR_H, 0), Vector3.FORWARD, 1, wm, w)
	return w


func _room_of(p: Vector3) -> int:
	return clampi(int(floor(p.x / ROOM_W)), 0, 2)


# Distance from a point to the doorway's opening (the rectangle in the plane x = 8).
func _door_dist(p: Vector3) -> float:
	var q := Vector3(8.0, clampf(p.y, 0.0, DOOR_H), clampf(p.z, DOOR_Z0, DOOR_Z1))
	return p.distance_to(q)


func _mask_for(p: Vector3, rule: int, reach: float) -> int:
	var r := _room_of(p)
	var m := _room_layer(r)
	if rule == 2:
		if (r == 0 or r == 1) and _door_dist(p) < reach:
			m |= _room_layer(0) | _room_layer(1)
	return m


func _m4_points() -> Dictionary:
	var pts := {}
	for r in 3:
		var arr := []
		# keep 0.7 m clear of each wall: from above, a wall's far face (drawn, cull_disabled) hides the floor there
		var x := r * ROOM_W + 0.95
		while x < (r + 1) * ROOM_W - 0.7:
			var z := 0.45
			while z < ROOM_D - 0.3:
				arr.append(Vector3(x, 0, z))
				z += 0.5
			x += 0.5
		pts[r] = arr
	return pts


func _run_m4() -> void:
	if args.has("lookup"):
		await _m4_lookup()
		return
	_sun_look_c()
	sun.light_cull_mask = 0xFFFFF
	RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
	RenderingServer.global_shader_parameter_set("haze_colour", Vector3(0.05, 0.05, 0.06))
	_m4_build()
	_camera(Vector3(12, 26, 3.01), Vector3(12, 0, 3))
	var pts := _m4_points()
	var leak_pts := [Vector3(8.45, 0, 1.0), Vector3(8.45, 0, 5.0)]   # B floor, hidden from A by the wall
	var through_pt := Vector3(9.0, 0, 3.0)                          # B floor seen through the doorway
	var c_pts := [Vector3(16.8, 0, 3.0), Vector3(16.8, 0, 1.0)]
	var dark := await _grab("m4_dark")
	var speed := 1.4
	var step := speed / 60.0
	for reach in [10.0, 6.0]:
		for rule in [1, 2]:
			var l := _omni(Vector3(1.0, 1.6, 3.0), 1.0, reach, TORCH_RGB)
			var x := 1.0
			l.light_cull_mask = _mask_for(l.position, rule, reach)
			var prev := await _grab()
			var big := [0.0, 0.0, 0.0]
			var big_at := [0.0, 0.0, 0.0]
			var motion := [0.0, 0.0, 0.0]   # largest step in each room away from any mask change
			var c_max := 0.0
			var leak_max := 0.0
			var leak_at := 0.0
			var mask_changes := ""
			var frame := 0
			while x < 12.0:
				x += step
				frame += 1
				l.position.x = x
				var old_mask := l.light_cull_mask
				l.light_cull_mask = _mask_for(l.position, rule, reach)
				var changed := old_mask != l.light_cull_mask
				if changed:
					mask_changes += "frame %d at x %.2f: mask %d -> %d; " % [frame, x, old_mask, l.light_cull_mask]
				var im := await _grab()
				for r in 3:
					var worst := 0.0
					for p in pts[r]:
						worst = maxf(worst, absf(_wl(im, _px(p), 1) - _wl(prev, _px(p), 1)))
					if worst > big[r]:
						big[r] = worst
						big_at[r] = x
					if not changed:
						motion[r] = maxf(motion[r], worst)
				for p in c_pts:
					c_max = maxf(c_max, _wl(im, _px(p), 2) - _wl(dark, _px(p), 2))
				for p in leak_pts:
					var lk := _wl(im, _px(p), 2) - _wl(dark, _px(p), 2)
					if x < 7.9 and lk > leak_max:
						leak_max = lk
						leak_at = x
				if absf(x - 7.0) < step * 0.5:
					_say("reach %.0f, rule (%s), light at x 7 (in A, 1 m from the wall)" % [reach, "i" if rule == 1 else "ii"])
					var pic := await _grab("m4_r%d_rule%d_x7" % [int(reach), rule])
					var tl := _wl(pic, _px(through_pt), 2) - _wl(dark, _px(through_pt), 2)
					var l1 := _wl(pic, _px(leak_pts[0]), 2) - _wl(dark, _px(leak_pts[0]), 2)
					var wall_face := _wl(pic, _px(Vector3(8.1, 1.0, 1.0)), 1) - _wl(dark, _px(Vector3(8.1, 1.0, 1.0)), 1)
					print("M4 (a) reach %.0f, rule (%s), light in A at x 7: B floor seen through the doorway +%.1f; B floor behind the wall (z 1) +%.1f (the leak); B's face of the shared wall +%.1f" % [reach, "i" if rule == 1 else "ii", tl, l1, wall_face])
					_say("")
				prev = im
			print("M4 (a) reach %.0f, rule (%s): mask changes: %s" % [reach, "i: the room its centre is in" if rule == 1 else "ii: its room + rooms joined by an opening within reach", mask_changes])
			print("M4 (a) reach %.0f, rule (%s): largest change between two frames on each floor (walking 1.4 m/s, 60 fps): A %.1f at x %.2f, B %.1f at x %.2f, C %.1f | largest without a mask change: A %.1f, B %.1f | room C brightest +%.1f over dark | leak behind the shared wall in B, light still in A: up to +%.1f (light at x %.2f)" % [reach, "i" if rule == 1 else "ii", big[0], big_at[0], big[1], big_at[1], big[2], motion[0], motion[1], c_max, leak_max, leak_at])
			l.queue_free()
			await get_tree().process_frame
	# Pictures: rule (i) one frame before and after the door plane, reach 10.
	var lp := _omni(Vector3(7.98, 1.6, 3.0), 1.0, 10.0, TORCH_RGB)
	lp.light_cull_mask = _mask_for(lp.position, 1, 10.0)
	var before := await _grab()
	lp.position.x = 8.0 + step
	lp.light_cull_mask = _mask_for(lp.position, 1, 10.0)
	var after := await _grab()
	lp.position.x = 7.98
	lp.light_cull_mask = _mask_for(lp.position, 2, 10.0)
	var rule2 := await _grab()
	_compose_v3([before, after, rule2], "m4_crossing_rule_i_and_ii", ["rule (i), light 2 cm before the door plane", "rule (i), one frame later, 2 cm past it", "rule (ii), light 2 cm before the door plane"])
	lp.queue_free()
	await _m4_lookup()


# Three top-down pictures stacked, each cropped to the rooms' band.
func _compose_v3(ims: Array, n: String, labels: Array) -> void:
	var top := int(_px(Vector3(12, 0, -0.5)).y)
	var bot := int(_px(Vector3(12, 0, 6.5)).y)
	var h := bot - top
	var out := Image.create(960, h * ims.size() + 2 * ims.size(), false, Image.FORMAT_RGB8)
	out.fill(Color(1, 1, 1))
	for i in ims.size():
		out.blit_rect(ims[i], Rect2i(0, top, 960, h), Vector2i(0, i * (h + 2)))
	if shot_dir != "":
		out.save_jpg(shot_dir.path_join(n + ".jpg"), 0.85)
	print("M4 picture %s: top to bottom: %s" % [n, " | ".join(labels)])


# (b) which room is a point in? A table per cell written by the bake: a cell wholly in one room
# holds just that room; a cell shared by rooms holds a short list of boxes, each with its room.
func _m4_lookup() -> void:
	var cell := 64.0
	var table := {}
	# a dungeon cell with 40 rooms as boxes (some rooms of two boxes), and a cell of one room
	var boxes := []
	for i in 40:
		var bx := Vector3((i % 8) * 8.0, (i / 20) * 4.0, (i / 8 % 5) * 12.0)
		boxes.append([AABB(bx, Vector3(8, 4, 6)), i])
		boxes.append([AABB(bx + Vector3(0, 0, 6), Vector3(8, 4, 6)), i])
	table[Vector3i(0, 0, 0)] = boxes
	table[Vector3i(1, 0, 0)] = 7
	# a finer index inside a shared cell: 8 m columns, each listing the boxes that touch it
	var index := {}
	for k in boxes.size():
		var bb: AABB = boxes[k][0]
		for cx in range(int(floor(bb.position.x / 8.0)), int(floor((bb.end.x - 0.001) / 8.0)) + 1):
			for cz in range(int(floor(bb.position.z / 8.0)), int(floor((bb.end.z - 0.001) / 8.0)) + 1):
				var key := Vector2i(cx, cz)
				if not index.has(key):
					index[key] = []
				index[key].append(k)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var qs := []
	for i in 20000:
		qs.append(Vector3(rng.randf_range(0, 63.9), rng.randf_range(0, 7.9), rng.randf_range(0, 59.9)))
	var t0 := Time.get_ticks_usec()
	var found := 0
	for p in qs:
		var c := Vector3i(int(floor(p.x / cell)), int(floor(p.y / cell)), int(floor(p.z / cell)))
		var e = table.get(c)
		if e is int:
			found += 1
			continue
		for bx in e:
			if bx[0].has_point(p):
				found += 1
				break
	var t1 := Time.get_ticks_usec()
	var found2 := 0
	for p in qs:
		var c := Vector3i(int(floor(p.x / cell)), int(floor(p.y / cell)), int(floor(p.z / cell)))
		var e = table.get(c)
		if e is int:
			found2 += 1
			continue
		var ks = index.get(Vector2i(int(floor(p.x / 8.0)), int(floor(p.z / 8.0))), [])
		for k in ks:
			if boxes[k][0].has_point(p):
				found2 += 1
				break
	var t2 := Time.get_ticks_usec()
	var t3 := Time.get_ticks_usec()
	var one := 0
	for p in qs:
		var c := Vector3i(int(floor((p.x + 64.0) / cell)), 0, 0)
		var e = table.get(c)
		if e is int:
			one += 1
	var t4 := Time.get_ticks_usec()
	print("M4 (b) room lookup in GDScript, 20000 points: cell of one room %.2f us each; shared cell of 80 boxes, plain scan %.2f us each (%d found); with an 8 m column index %.2f us each (%d found)" % [(t4 - t3) / 20000.0, (t1 - t0) / 20000.0, found, (t2 - t1) / 20000.0, found2])


# ---------------------------------------------------------------- M5: haze colour by room
# A cave mouth along z: open, sunlit ground for z > 0; a roof at 3 m and side walls for z < 0.
# The room boundary is at z = zb (0: at the mouth; -3: the remedy, 3 m inside where the bake is
# already dark). Every mesh is split at zb; meshes on the cave side carry a dark haze_colour as an
# instance uniform. The scene is packed, saved and loaded back before it is measured.
const DAY := Vector3(0.62, 0.66, 0.70)
const DARK := Vector3(0.03, 0.03, 0.035)


func _m5_s(p: Vector3) -> float:
	return clampf(p.z / 0.5, 0.0, 1.0) if p.y < 0.1 else 0.0


func _m5_bake(p: Vector3) -> Color:
	var v := 0.12 + 0.30 * clampf((p.z + 2.0) / 3.0, 0.0, 1.0)   # 0.42 outside, dark by 2 m inside
	if p.y > 0.1:
		v = 0.12
	v += 0.02 * sin(p.x * 0.9 + p.z * 0.6)
	return Color(v * 1.04, v, v * 0.92, 0.0)


func _m5_piece(root: Node3D, corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, mat: Material, cave: bool) -> void:
	var m := MeshInstance3D.new()
	m.mesh = _sheet(corner, along, up, normal, Callable(self, "_m5_bake"), Callable(self, "_m5_s"), 0.5)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.name = ("cave_" if cave else "out_") + str(root.get_child_count())
	root.add_child(m)
	m.owner = root
	if cave:
		m.set_instance_shader_parameter("haze_colour", DARK)
		m.add_to_group("cave", true)


func _m5_build(zb: float) -> Node3D:
	var root := Node3D.new()
	root.name = "Place"
	var fm := _mat("env_baked_room", {"tile_tex": tex["paving"], "tile_metres": 2.0})
	var wm := _mat("env_baked_room", {"tile_tex": tex["dressed"], "tile_metres": 1.5})
	# floor: outside part (z zb..50, wide), cave part (z -50..zb)
	_m5_piece(root, Vector3(-12, 0, zb), Vector3(24, 0, 0), Vector3(0, 0, 50 - zb), Vector3.UP, fm, false)
	_m5_piece(root, Vector3(-6, 0, -50), Vector3(12, 0, 0), Vector3(0, 0, 50 + zb), Vector3.UP, fm, true)
	# roof and walls exist for z < 0; split at zb if zb < 0
	var spans := [[-50.0, zb, true]]
	if zb < 0.0:
		spans.append([zb, 0.0, false])
	for sp in spans:
		var z0: float = sp[0]
		var z1: float = sp[1]
		_m5_piece(root, Vector3(-6, 3, z0), Vector3(12, 0, 0), Vector3(0, 0, z1 - z0), Vector3.DOWN, wm, sp[2])
		_m5_piece(root, Vector3(-6, 0, z0), Vector3(0, 0, z1 - z0), Vector3(0, 3, 0), Vector3.RIGHT, wm, sp[2])
		_m5_piece(root, Vector3(6, 0, z0), Vector3(0, 0, z1 - z0), Vector3(0, 3, 0), Vector3.LEFT, wm, sp[2])
	# the mouth's face above the opening is left out: the roof's edge shows the opening
	var ps := PackedScene.new()
	ps.pack(root)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://out"))
	var path := "res://out/cave_%d.tscn" % int(-zb)
	ResourceSaver.save(ps, path)
	var text := FileAccess.get_file_as_string(path)
	var n_param := text.count("instance_shader_parameters/haze_colour")
	root.free()
	var back: Node3D = (load(path) as PackedScene).instantiate()
	add_child(back)
	var cave_n := 0
	var ok := 0
	for c in back.get_children():
		if String(c.name).begins_with("cave_"):
			cave_n += 1
			var v = c.get_instance_shader_parameter("haze_colour")
			if v is Vector3 and (v - DARK).length() < 1e-5:
				ok += 1
	var line := text.substr(text.find("instance_shader_parameters/haze_colour"), 70)
	print("M5 (1) boundary at z %.0f: saved %s; the file holds %d lines 'instance_shader_parameters/haze_colour' (e.g. '%s'); reloaded, %d of %d cave meshes carry the dark colour" % [zb, path, n_param, line.strip_edges(), ok, cave_n])
	return back


func _m5_cave_colour(place: Node3D, c: Vector3) -> void:
	for m in place.get_children():
		if String(m.name).begins_with("cave_"):
			m.set_instance_shader_parameter("haze_colour", c)


func _m5_steps(place: Node3D, zb: float, tag: String) -> void:
	var p_out := Vector3(0.5, 0, zb + 1.5)
	var p_in := Vector3(0.5, 0, zb - 1.5)
	for side in ["outside looking in", "inside looking out"]:
		for d in [10.0, 20.0, 30.0]:
			var sgn := 1.0 if side.begins_with("outside") else -1.0
			_camera(Vector3(0, EYE_H, zb + sgn * d), Vector3(0, 0.3, zb - sgn * 10.0))
			_m5_cave_colour(place, DAY)
			var a := await _grab()
			_m5_cave_colour(place, DARK)
			var b := await _grab()
			var h := minf(cam.global_position.distance_to(p_in) / 60.0, 1.0)
			var ina := _win(a, _px(p_in), 1)
			var inb := _win(b, _px(p_in), 1)
			var outb := _win(b, _px(p_out), 1)
			var outa := _win(a, _px(p_out), 1)
			var pred := h * (DAY - DARK) * 255.0
			print("M5 (2) %s, boundary at z %.0f, %s %.0f m from it (h %.2f): cave side with day colour %s, with dark %s -> colour step %s (prediction h x (day - dark) %s); across the line with the dark colour: outside %s, cave %s; with the day colour: outside %s, cave %s" % [tag, zb, side, d, h, _fmt(ina / 255.0), _fmt(inb / 255.0), _fmt((ina - inb) / 255.0), _fmt(pred / 255.0), _fmt(outb / 255.0), _fmt(inb / 255.0), _fmt(outa / 255.0), _fmt(ina / 255.0)])
			if d == 20.0:
				m5_pics[tag + side] = [a, b]
				print("M5 (2) %s, %s 20 m, profile along the floor (x 0.5), dark colour: %s" % [tag, side, _m5_profile(b, zb)])


func _m5_crossing(place: Node3D, zb: float, tag: String) -> void:
	var skin := _mat("char_mover_room", {"skin_tex": tex["skin"], "baked_light": Vector3(0.3, 0.3, 0.3)})
	var fig := _figure(Vector3(1.0, 0, zb + 0.0116), skin)
	for c in fig.get_children():
		c.set_instance_shader_parameter("haze_colour", DAY)
	var card := _card("smoke", Vector3(-1.0, 1.4, zb + 0.0116), 1.0, {"colour": Vector3(0.5, 0.48, 0.45), "place_light": Vector3(0.3, 0.3, 0.3), "lit": true})
	card.material_override = _mat("fx_card_mix_lit_room", {"card_tex": tex["smoke"], "colour": Vector3(0.5, 0.48, 0.45), "place_light": Vector3(0.3, 0.3, 0.3)})
	card.set_instance_shader_parameter("haze_colour", DAY)
	var step := 1.4 / 60.0
	for d in [10.0, 30.0]:
		_camera(Vector3(0, EYE_H, zb + d), Vector3(0, 1.0, zb))
		fig.position.z = zb + step * 0.5
		card.position.z = zb + step * 0.5
		for c in fig.get_children():
			c.set_instance_shader_parameter("haze_colour", DAY)
		card.set_instance_shader_parameter("haze_colour", DAY)
		var a := await _grab()
		# one frame of walking with no switch (motion alone)
		fig.position.z -= step * 0.0
		var chest := fig.position + Vector3(0, 1.17, 0.13)
		var cc := card.position
		# the crossing frame: moved 2.3 cm into the cave, colour switched
		fig.position.z = zb - step * 0.5
		card.position.z = zb - step * 0.5
		for c in fig.get_children():
			c.set_instance_shader_parameter("haze_colour", DARK)
		card.set_instance_shader_parameter("haze_colour", DARK)
		var b := await _grab()
		# the next frame, moved again, no switch
		fig.position.z -= step
		card.position.z -= step
		var c2 := await _grab()
		var h := cam.global_position.distance_to(chest) / 60.0
		print("M5 (4) %s, boundary at z %.0f, eye %.0f m away (h %.2f): mover's chest %s -> %s in the crossing frame (step %s), next frame %s; see-through card %s -> %s (step %s), next frame %s; prediction h x (day - dark) %s for a lit surface" % [tag, zb, d, h, _fmt(_v3(a, _px(chest))), _fmt(_v3(b, _px(chest))), _fmt(_v3(a, _px(chest)) - _v3(b, _px(chest))), _fmt(_v3(c2, _px(chest + Vector3(0, 0, -step)))), _fmt(_v3(a, _px(cc))), _fmt(_v3(b, _px(cc))), _fmt(_v3(a, _px(cc)) - _v3(b, _px(cc))), _fmt(_v3(c2, _px(cc + Vector3(0, 0, -step)))), _fmt(h * (DAY - DARK))])
	fig.queue_free()
	card.queue_free()


var m5_pics := {}


# Floor luminance every 0.25 m from 3 m outside the boundary to 6 m inside; reports the largest
# step between neighbours and where.
func _m5_profile(im: Image, zb: float) -> String:
	var prev := -1.0
	var big := 0.0
	var at := 0.0
	var vals := ""
	var z := zb + 3.0
	while z > zb - 6.01:
		var v := _wl(im, _px(Vector3(0.5, 0, z)), 0)
		if prev >= 0.0 and absf(v - prev) > big:
			big = absf(v - prev)
			at = z + 0.125
		if absf(fmod(z - zb, 1.0)) < 0.01:
			vals += "z%+.0f:%.0f " % [z - zb, v]
		prev = v
		z -= 0.25
	return "largest step between samples 0.25 m apart %.1f at %.2f m from the boundary | %s" % [big, at - zb, vals]


func _m5_haze_grad(p: Vector3) -> Vector3:
	return DAY.lerp(DARK, clampf(-p.z / 4.0, 0.0, 1.0))


# The fallback: the same place, one set of meshes, haze colour per vertex fading over 4 m inside.
func _m5_build_vertex() -> Node3D:
	var root := Node3D.new()
	add_child(root)
	var fm := _mat("env_baked_vhaze", {"tile_tex": tex["paving"], "tile_metres": 2.0})
	var wm := _mat("env_baked_vhaze", {"tile_tex": tex["dressed"], "tile_metres": 1.5})
	var b := Callable(self, "_m5_bake")
	var sfn := Callable(self, "_m5_s")
	var hz := Callable(self, "_m5_haze_grad")
	_mi(_sheet(Vector3(-12, 0, 0), Vector3(24, 0, 0), Vector3(0, 0, 50), Vector3.UP, b, sfn, 0.5, hz), fm, root)
	_mi(_sheet(Vector3(-6, 0, -50), Vector3(12, 0, 0), Vector3(0, 0, 50), Vector3.UP, b, sfn, 0.5, hz), fm, root)
	_mi(_sheet(Vector3(-6, 3, -50), Vector3(12, 0, 0), Vector3(0, 0, 50), Vector3.DOWN, b, sfn, 0.5, hz), wm, root)
	_mi(_sheet(Vector3(-6, 0, -50), Vector3(0, 0, 50), Vector3(0, 3, 0), Vector3.RIGHT, b, sfn, 0.5, hz), wm, root)
	_mi(_sheet(Vector3(6, 0, -50), Vector3(0, 0, 50), Vector3(0, 3, 0), Vector3.LEFT, b, sfn, 0.5, hz), wm, root)
	return root


func _run_m5() -> void:
	if args.has("limits"):
		await _m5_limits()
		return
	_sun_look_c()
	RenderingServer.set_default_clear_color(Color(DAY.x, DAY.y, DAY.z))
	for zb in [0.0, -3.0]:
		var tag := "boundary at the mouth" if zb == 0.0 else "remedy, boundary 3 m inside"
		var place := _m5_build(zb)
		await _m5_steps(place, zb, tag)
		if zb == 0.0:
			# (3) the patch at the feet of a figure in the covered part
			var skin := _mat("char_mover_room", {"skin_tex": tex["skin"], "baked_light": Vector3(0.12, 0.12, 0.12)})
			var fig := _figure(Vector3(1.0, 0, -5.0), skin)
			_set_feet([{"feet": fig.position, "along": 0.6, "across": 0.5, "facing": 0.0, "strength": 0.85}])
			_camera(Vector3(0, EYE_H, 3.0), Vector3(0, 0.8, -12))
			for cond in [["day colour in the cave", DAY, 60.0], ["dark colour in the cave", DARK, 60.0], ["no haze", DARK, 1.0e6]]:
				RenderingServer.global_shader_parameter_set("haze_far", cond[2])
				_m5_cave_colour(place, cond[1])
				for c in fig.get_children():
					c.set_instance_shader_parameter("haze_colour", cond[1])
				RenderingServer.global_shader_parameter_set("patch_on", 0.0)
				var off := await _grab()
				RenderingServer.global_shader_parameter_set("patch_on", 1.0)
				var on := await _grab()
				var line := ""
				for dz in [0.15, 0.3, 0.6]:
					var k := _keep_px(off, on, fig.position + Vector3(0, 0, dz))
					line += "%.2f m: %.3f %.3f %.3f | " % [dz, k.x, k.y, k.z]
				print("M5 (3) patch kept in front of the feet, figure 8 m from the eye in the cave, %s: %s" % [cond[0], line])
			RenderingServer.global_shader_parameter_set("haze_far", 60.0)
			RenderingServer.global_shader_parameter_set("patch_on", 0.0)
			_set_feet([])
			fig.queue_free()
		await _m5_crossing(place, zb, tag)
		place.queue_free()
		await get_tree().process_frame
	# the fallback: per-vertex haze colour, and the same place with the day colour everywhere
	var vplace := _m5_build_vertex()
	for side in ["outside looking in", "inside looking out"]:
		for d in [10.0, 20.0, 30.0]:
			var sgn := 1.0 if side.begins_with("outside") else -1.0
			_camera(Vector3(0, EYE_H, sgn * d), Vector3(0, 0.3, -sgn * 10.0))
			var imv := await _grab()
			print("M5 (2) fallback, haze colour per vertex fading over 4 m, %s %.0f m: %s" % [side, d, _m5_profile(imv, 0.0)])
			if d == 20.0:
				m5_pics["vertex" + side] = imv
	vplace.queue_free()
	var dplace := _m5_build(0.0)
	_m5_cave_colour(dplace, DAY)
	for side in ["outside looking in", "inside looking out"]:
		var sgn2 := 1.0 if side.begins_with("outside") else -1.0
		_camera(Vector3(0, EYE_H, sgn2 * 20.0), Vector3(0, 0.3, -sgn2 * 10.0))
		print("M5 (2) reference, day colour everywhere (no seam from the colour), %s 20 m: %s" % [side, _m5_profile(await _grab(), 0.0)])
	dplace.queue_free()
	# pictures: 2 x 2, each view at 20 m: left day colour in the cave, right dark
	for tag in ["boundary at the mouth", "remedy, boundary 3 m inside"]:
		var out := Image.create(960, 540, false, Image.FORMAT_RGB8)
		var k := 0
		for side in ["outside looking in", "inside looking out"]:
			var pair: Array = m5_pics[tag + side]
			for j in 2:
				var im: Image = pair[j].duplicate()
				im.resize(480, 270, Image.INTERPOLATE_BILINEAR)
				out.blit_rect(im, Rect2i(0, 0, 480, 270), Vector2i(j * 480, k * 270))
			k += 1
		out.fill_rect(Rect2i(479, 0, 2, 540), Color(1, 1, 1))
		out.fill_rect(Rect2i(0, 269, 960, 2), Color(1, 1, 1))
		_save_jpg(out, "m5_" + ("mouth" if tag.begins_with("boundary") else "remedy"))
	var out2 := Image.create(960, 270, false, Image.FORMAT_RGB8)
	var j2 := 0
	for side in ["outside looking in", "inside looking out"]:
		var im2: Image = m5_pics["vertex" + side].duplicate()
		im2.resize(480, 270, Image.INTERPOLATE_BILINEAR)
		out2.blit_rect(im2, Rect2i(0, 0, 480, 270), Vector2i(j2 * 480, 0))
		j2 += 1
	out2.fill_rect(Rect2i(479, 0, 2, 270), Color(1, 1, 1))
	_save_jpg(out2, "m5_vertex")


# (5) the limits
func _m5_limits() -> void:
	print("M5 (5) rendering/limits/global_shader_variables/buffer_size = ", ProjectSettings.get_setting("rendering/limits/global_shader_variables/buffer_size"))
	RenderingServer.set_default_clear_color(Color(0, 0, 0))
	_camera(Vector3(0, 0, 10), Vector3(0, 0, 0))
	# how many instance uniforms a spatial shader may declare
	for n in [8, 15, 16, 17, 24, 32]:
		var code := "shader_type spatial;\nrender_mode unshaded;\n"
		var sum := ""
		for i in n:
			code += "instance uniform float u%d = %f;\n" % [i, 0.5 / n]
			sum += "u%d + " % i
		code += "void fragment() { ALBEDO = vec3(%s0.0); }\n" % sum
		var sh := Shader.new()
		sh.code = code
		var m := MeshInstance3D.new()
		m.mesh = QuadMesh.new()
		m.scale = Vector3(4, 4, 1)
		var mat := ShaderMaterial.new()
		mat.shader = sh
		m.material_override = mat
		add_child(m)
		print("M5 (5) trying %d instance uniforms (errors, if any, follow)" % n)
		var im := await _grab()
		print("M5 (5) %d instance uniforms: centre pixel %.1f in 255 (expected about %.0f if it draws)" % [n, _wl(im, Vector2(480, 270), 1), _disp(0.5) * 255.0])
		m.queue_free()
		await get_tree().process_frame
	# how many instances can hold instance uniforms at once: a shader with ONE instance uniform
	var one_code := "shader_type spatial;\nrender_mode unshaded, cull_disabled;\ninstance uniform vec3 haze_colour = vec3(0.0);\nvoid fragment() { ALBEDO = haze_colour; }\n"
	var one_sh := Shader.new()
	one_sh.code = one_code
	var one_mat := ShaderMaterial.new()
	one_mat.shader = one_sh
	for count in [200, 250, 255, 256, 300]:
		var hold := Node3D.new()
		add_child(hold)
		var qq := QuadMesh.new()
		qq.size = Vector2(0.18, 0.18)
		for i in count:
			var mi := MeshInstance3D.new()
			mi.mesh = qq
			mi.material_override = one_mat
			mi.position = Vector3(-9.5 + (i % 50) * 0.39, -5.3 + (i / 50) * 0.27, 0)
			hold.add_child(mi)
			mi.set_instance_shader_parameter("haze_colour", Vector3(0.8, 0.8, 0.8))
		var imc := await _grab()
		var good := 0
		for i in count:
			if imc.get_pixelv(Vector2i(_px(Vector3(-9.5 + (i % 50) * 0.39, -5.3 + (i / 50) * 0.27, 0)))).r > 0.5:
				good += 1
		print("M5 (5) %d instances of a shader with ONE instance uniform: %d show their own value, %d show the default" % [count, good, count - good])
		hold.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	# 2,000 mesh instances, each with its own haze_colour and fade, against 2,000 with none
	for way in ["instance uniforms", "no instance uniform"]:
		var holder := Node3D.new()
		add_child(holder)
		var mat2 := _mat("fx_probe_many" if way == "instance uniforms" else "fx_probe_plain")
		var q := QuadMesh.new()
		q.size = Vector2(0.18, 0.18)
		for i in 2000:
			var mi := MeshInstance3D.new()
			mi.mesh = q
			mi.material_override = mat2
			mi.position = Vector3(-9.5 + (i % 50) * 0.39, -5.3 + (i / 50) * 0.27, 0)
			holder.add_child(mi)
			if way == "instance uniforms":
				mi.set_instance_shader_parameter("haze_colour", Vector3((i % 50) / 49.0, (i / 50) / 39.0, 0.5))
				mi.set_instance_shader_parameter("fade", 1.0 if i % 2 == 0 else 0.5)
		var im2 := await _grab("m5_2000_" + way.substr(0, 2))
		var bad := 0
		if way == "instance uniforms":
			for i in 2000:
				var want := Vector3((i % 50) / 49.0, (i / 50) / 39.0, 0.5) * (1.0 if i % 2 == 0 else 0.5)
				var got := im2.get_pixelv(Vector2i(_px(Vector3(-9.5 + (i % 50) * 0.39, -5.3 + (i / 50) * 0.27, 0))))
				var wv := Vector3(_disp(want.x), _disp(want.y), _disp(want.z))
				if maxf(absf(got.r - wv.x), maxf(absf(got.g - wv.y), absf(got.b - wv.z))) * 255.0 > 2.5:
					bad += 1
		var t0 := Time.get_ticks_usec()
		for f in 60:
			await RenderingServer.frame_post_draw
		var t1 := Time.get_ticks_usec()
		print("M5 (5) 2000 quads, %s: %.2f ms a frame over 60 frames (llvmpipe, relative only); %s; %s" % [way, (t1 - t0) / 60000.0, ("%d of 2000 off by more than 2.5 in 255" % bad) if way == "instance uniforms" else "-", _info()])
		holder.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	# a MultiMeshInstance3D takes one instance-uniform value for all its instances
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = QuadMesh.new()
	mm.instance_count = 3
	for i in 3:
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(-3 + i * 3, 0, 0)))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = _mat("fx_probe_many")
	add_child(mmi)
	mmi.set_instance_shader_parameter("haze_colour", Vector3(0.2, 0.6, 0.9))
	mmi.set_instance_shader_parameter("fade", 1.0)
	var im3 := await _grab()
	var line := ""
	for i in 3:
		line += _fmt(_v3(im3, _px(Vector3(-3 + i * 3, 0, 0)))) + " "
	print("M5 (5) one MultiMeshInstance3D, 3 instances, instance uniform haze_colour (0.2 0.6 0.9): instances show %s (all the same: one value for the whole MultiMesh)" % line)
