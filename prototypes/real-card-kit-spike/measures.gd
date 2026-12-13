# PROTOTYPE - NOT FOR PRODUCTION
# The measures of the real-card kit. One instance runs one step (a `step_*` function), inside a
# 960 by 540 SubViewport of its own made by main.gd, and fills `results`: one Dictionary a measure,
#   {name, item, numbers: Array[String], condition, verdict ("PASS"|"FAIL"|"INFORMATION"|"NOT RUN"; INFORMATION where the record gives no pass line), reason}.
# It sets `done` when the step ends and `beat` (msec) at every frame it waits for, so main.gd can
# tell a step that stopped on an error from one that is still working.
# Scene building, figures, worlds and the numbers are copied from prototypes/joined-look-spike/
# main.gd (M1 to M5); the costs, the far door and Criterion 25 are new here.
extends Node3D

const SETTLE := 3
const SUN_UP_DEG := 50.0
# The place's haze: the look test's figures (prototypes/look-test-room/shaders/env_haze.gdshaderinc;
# ADR-0002 Decision 9 quotes reach 125, curve 1.15, most 0.93), set as the record's global values.
const HAZE_REACH := 125.0
const HAZE_CURVE := 1.15
const HAZE_MOST := 0.93
const HAZE_TONE_SPAN := Vector2(20.0, 260.0)
const HAZE_NEAR := Vector3(0.690, 0.715, 0.655)
const HAZE_FAR := Vector3(0.830, 0.845, 0.790)
const TORCH_RGB := Color(1.0, 0.86, 0.68)
const KINDLE_RGB := Color(1.0, 0.55, 0.22)
const KEEP := Vector3(0.30, 0.32, 0.36)
const EYE_H := 1.7
# ADR-0014 Decision 8's picked skirt: half sizes the projection's times these, strength 0.5.
const SKIRT_ALONG := 1.0
const SKIRT_ACROSS := 1.3
const COST_WARM := 60
const COST_FRAMES := 600
const COST_SECONDS := 12.0   # a slow machine stops a case early; the frame count used is written

var cam: Camera3D
var sun: DirectionalLight3D
var light_dir := Vector3.DOWN
var tex := {}
var shaders := {}
var feet_image: Image
var feet_tex: ImageTexture
var results: Array = []
var done := false
var beat := 0


# ---------------------------------------------------------------- results
func _measure(name: String, item: String) -> Dictionary:
	var m := {"name": name, "item": item, "numbers": [], "condition": "", "verdict": "NOT RUN", "reason": "the step stopped before this measure finished"}
	results.append(m)
	return m


func _verdict(m: Dictionary, ok: bool) -> void:
	m.verdict = "PASS" if ok else "FAIL"
	m.reason = ""


# For a measure the record gives no pass line: its figures are written, someone else judges them.
func _information(m: Dictionary) -> void:
	m.verdict = "INFORMATION"
	m.reason = ""


func _note(m: Dictionary, line: String) -> void:
	m.numbers.append(line)


func _finish() -> void:
	done = true


# ---------------------------------------------------------------- the haze (env_haze, mirrored)
static var haze_most_now := HAZE_MOST   # the haze_most last set through haze_place() or haze_off()


static func haze_place() -> void:
	haze_most_now = HAZE_MOST
	RenderingServer.global_shader_parameter_set("haze_reach", HAZE_REACH)
	RenderingServer.global_shader_parameter_set("haze_curve", HAZE_CURVE)
	RenderingServer.global_shader_parameter_set("haze_most", HAZE_MOST)
	RenderingServer.global_shader_parameter_set("haze_tone_span", HAZE_TONE_SPAN)
	RenderingServer.global_shader_parameter_set("haze_near_rgb", HAZE_NEAR)
	RenderingServer.global_shader_parameter_set("haze_far_rgb", HAZE_FAR)


# No haze: haze_most 0 makes h exactly 0 everywhere.
static func haze_off() -> void:
	haze_most_now = 0.0
	RenderingServer.global_shader_parameter_set("haze_most", 0.0)


# The shader's h and tone at distance d, for the place's figures (or the reach and most given).
func _h(d: float, reach := HAZE_REACH, most := HAZE_MOST) -> float:
	return minf(1.0 - exp(-pow(d / reach, HAZE_CURVE)), most)


func _tone(d: float) -> Vector3:
	return HAZE_NEAR.lerp(HAZE_FAR, smoothstep(HAZE_TONE_SPAN.x, HAZE_TONE_SPAN.y, d))


# ---------------------------------------------------------------- helpers (joined spike)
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
func _sheet(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, bake: Callable, s: Callable, step := 0.5) -> ArrayMesh:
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


func _frame() -> void:
	await RenderingServer.frame_post_draw
	beat = Time.get_ticks_msec()


func _grab() -> Image:
	for i in SETTLE:
		await _frame()
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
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


# Difference of two pictures, on raw bytes; mask(x, y) -> bool limits the pixels compared.
func _diff(a: Image, b: Image, mask: Callable = Callable()) -> Dictionary:
	var pa := a.get_data()
	var pb := b.get_data()
	var w := a.get_width()
	var h := a.get_height()
	var tot := 0
	var off := 0
	var ch := 0
	var mx := 0
	var n := 0
	for y in h:
		for x in w:
			if mask.is_valid() and not mask.call(x, y):
				continue
			n += 1
			var i := (y * w + x) * 3
			var dr := absi(pa[i] - pb[i])
			var dg := absi(pa[i + 1] - pb[i + 1])
			var db := absi(pa[i + 2] - pb[i + 2])
			var d := maxi(dr, maxi(dg, db))
			mx = maxi(mx, d)
			if d > 0:
				ch += 1
			if d > 12:
				off += 1
			tot += dr + dg + db
	var nn := float(maxi(n, 1))
	return {"mean": tot / nn / 3.0, "max": mx, "off": off / nn * 100.0, "changed": ch, "n": n}


func _ds(d: Dictionary) -> String:
	return "mean %.3f in 255, max %d, %.2f%% off by more than 12, %d of %d pixels changed" % [d.mean, d.max, d.off, d.changed, d.n]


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


# ---------------------------------------------------------------- mover_feet, 16 by 4
# One entry a figure: the patch (rows 0, 1) and the skirt (rows 2, 3), ADR-0002 Key Interfaces.
# The skirt, as ADR-0014 Decision 8 gives it: centred where the figure's box projects along the
# sun onto the ground at the feet, laid along the projection's longer axis, half sizes the
# projection's times SKIRT_ALONG and SKIRT_ACROSS. The kit's figure has no grown shadow copy, so
# its own box (fig_box, the parts' bounds) is projected. The patch rows keep the joined spike's
# ellipse (0.6 by 0.5 m), as before.
var fig_box := AABB()


func _feet(pos: Vector3, patch_strength := 0.85, skirt_strength := 0.5) -> Dictionary:
	var box := fig_box if fig_box.size != Vector3.ZERO else AABB(Vector3(-0.4, 0, -0.15), Vector3(1.0, 2.05, 0.3))
	var d := Vector2(light_dir.x, light_dir.z)
	if d.length() < 1e-4:
		d = Vector2(1, 0)
	d = d.normalized()
	var n := Vector2(-d.y, d.x)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for i in 8:
		var c := box.get_endpoint(i)
		var q := Vector2(c.x, c.z) + Vector2(light_dir.x, light_dir.z) * (c.y / maxf(-light_dir.y, 0.05))
		var uv := Vector2(q.dot(d), q.dot(n))
		lo = Vector2(minf(lo.x, uv.x), minf(lo.y, uv.y))
		hi = Vector2(maxf(hi.x, uv.x), maxf(hi.y, uv.y))
	var mid := (lo + hi) * 0.5
	var ext := hi - lo
	var centre := pos + Vector3(d.x * mid.x + n.x * mid.y, 0, d.y * mid.x + n.y * mid.y)
	var axis := d
	var half_along := ext.x * 0.5 * SKIRT_ALONG
	var half_across := ext.y * 0.5 * SKIRT_ACROSS
	if ext.y > ext.x:
		axis = n
		half_along = ext.y * 0.5 * SKIRT_ALONG
		half_across = ext.x * 0.5 * SKIRT_ACROSS
	return {"feet": pos, "along": 0.6, "across": 0.5, "facing": 0.0, "strength": patch_strength,
		"skirt_c": centre, "skirt_s": skirt_strength, "skirt_ax": axis, "skirt_ha": half_along, "skirt_hc": half_across}


func _set_feet(list: Array) -> void:
	for i in 16:
		if i < list.size():
			var m: Dictionary = list[i]
			var f := Vector2(cos(deg_to_rad(m.facing)), -sin(deg_to_rad(m.facing)))
			feet_image.set_pixel(i, 0, Color(m.feet.x, m.feet.y, m.feet.z, m.along))
			feet_image.set_pixel(i, 1, Color(f.x, f.y, m.across, m.strength))
			feet_image.set_pixel(i, 2, Color(m.skirt_c.x, m.skirt_c.y, m.skirt_c.z, m.skirt_s))
			feet_image.set_pixel(i, 3, Color(m.skirt_ax.x, m.skirt_ax.y, m.skirt_ha, m.skirt_hc))
		else:
			feet_image.set_pixel(i, 0, Color(0, -1000, 0, 1))
			feet_image.set_pixel(i, 1, Color(1, 0, 1, 0))
			feet_image.set_pixel(i, 2, Color(0, -1000, 0, 0))
			feet_image.set_pixel(i, 3, Color(1, 0, 1, 1))
	feet_tex.update(feet_image)
	RenderingServer.global_shader_parameter_set("mover_count", list.size())


# ---------------------------------------------------------------- figures (shadow spike's 1.8 m figure)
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
	if fig_box.size == Vector3.ZERO:
		var b := AABB()
		var first := true
		for c in f.get_children():
			if c is MeshInstance3D:
				var pb: AABB = c.transform * c.mesh.get_aabb()
				b = pb if first else b.merge(pb)
				first = false
		fig_box = b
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
			var k := Vector3(_lin(b.r) / maxf(_lin(a.r), 1e-6), _lin(b.g) / maxf(_lin(a.g), 1e-6), _lin(b.b) / maxf(_lin(a.b), 1e-6))
			if k.y < bl:
				bl = k.y
				best = k
	return best


func _keep_px(off: Image, on: Image, g: Vector3) -> Vector3:
	var q := _px(g)
	var a := off.get_pixelv(Vector2i(q))
	var b := on.get_pixelv(Vector2i(q))
	return Vector3(_lin(b.r) / maxf(_lin(a.r), 1e-6), _lin(b.g) / maxf(_lin(a.g), 1e-6), _lin(b.b) / maxf(_lin(a.b), 1e-6))


func _on_ground(p: Vector3) -> Vector3:
	return p + light_dir * (-p.y / light_dir.y)


func _ground_mask(pred: Callable) -> Callable:
	return func(x, y): return pred.call(_ground_at(Vector2(x + 0.5, y + 0.5)))


func _v3s(v: Vector3, f := "%.3f") -> String:
	return (f + " " + f + " " + f) % [v.x, v.y, v.z]


# ---------------------------------------------------------------- the M1 place (joined spike)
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


func _m1_mats(shader: String) -> Array:
	return [_mat(shader, {"tile_tex": tex["paving"], "tile_metres": 2.0}), _mat(shader, {"tile_tex": tex["dressed"], "tile_metres": 1.5})]


func _m1_build(mats: Array) -> Node3D:
	var w := Node3D.new()
	add_child(w)
	var b := Callable(self, "_m1_bake")
	var s := Callable(self, "_m1_s")
	var no := func(_p): return 0.0
	_mi(_sheet(Vector3(-12, 0, 5), Vector3(24, 0, 0), Vector3(0, 0, -50), Vector3.UP, b, s, 0.5), mats[0], w)
	_mi(_sheet(Vector3(0.25, 3, 5), Vector3(11.75, 0, 0), Vector3(0, 0, -50), Vector3.DOWN, b, no, 0.5), mats[1], w)
	_mi(_sheet(Vector3(12, 0, 5), Vector3(0, 0, -50), Vector3(0, 3, 0), Vector3.LEFT, b, no, 0.5), mats[1], w)
	return w


func _skin(light: float) -> ShaderMaterial:
	return _mat("char_mover", {"skin_tex": tex["skin"], "baked_light": Vector3(light, light, light)})


# ---------------------------------------------------------------- step: l1 yardstick (item 1)
func step_yardstick() -> void:
	var m := _measure("l1_yardstick", "B1 (light spike l1 yardstick, with the production include)")
	m.condition = "in each of the three hazes, mean under 0.1 in 255 and no pixel off by more than 2 (the record: a grounded surface with no caster and no dynamic light draws the yardstick exactly; both shaders use the same env_haze, so the line does not depend on the haze's form; llvmpipe, joined spike M1 (1), with a linear haze: mean 0.000, max 1, 32 of 518400 pixels)"
	_sun_look_c()
	_camera(Vector3(0, EYE_H, 3), Vector3(0, 0.8, -12))
	var yard := _m1_build(_m1_mats("yardstick"))
	var prod := _m1_build(_m1_mats("env_baked"))
	prod.visible = false
	var a := await _grab()
	yard.visible = false
	prod.visible = true
	var b := await _grab()
	var d := _diff(a, b)
	_note(m, "sun only (look C shadow on), the place's haze (env_haze, reach %.0f, curve %.2f, most %.2f: h %.3f at 10 m, %.3f at 40 m), no mover, no dynamic light, production include against the unshaded yardstick: %s" % [HAZE_REACH, HAZE_CURVE, HAZE_MOST, _h(10.0), _h(40.0), _ds(d)])
	# A thick haze too, so the haze's share and tone are exercised over the whole view.
	RenderingServer.global_shader_parameter_set("haze_reach", 20.0)
	yard.visible = true
	prod.visible = false
	a = await _grab()
	yard.visible = false
	prod.visible = true
	b = await _grab()
	var d3 := _diff(a, b)
	_note(m, "the same with a thick haze (haze_reach 20: h %.3f at 10 m, %.3f at 40 m): %s" % [_h(10.0, 20.0), _h(40.0, 20.0), _ds(d3)])
	haze_place()
	haze_off()
	yard.visible = true
	prod.visible = false
	a = await _grab()
	yard.visible = false
	prod.visible = true
	b = await _grab()
	var d2 := _diff(a, b)
	_note(m, "the same with no haze (haze_most 0): " + _ds(d2))
	_verdict(m, d.mean < 0.1 and d.max <= 2 and d2.mean < 0.1 and d2.max <= 2 and d3.mean < 0.1 and d3.max <= 2)
	_finish()


# ---------------------------------------------------------------- step: s6 (a), (b), (c) (item 1)
func step_s6() -> void:
	var ma := _measure("s6_a", "B1 (shadow spike s6 (a): a mover on an upper floor over s 0 ground)")
	ma.condition = "0 pixels changed (llvmpipe, joined spike M1 (2): 0)"
	var mb := _measure("s6_b", "B1 (shadow spike s6 (b): movers casting against not, on ground in full shade, s 0)")
	mb.condition = "0 pixels changed on ground with s 0 (llvmpipe, joined spike M1 (2): 0)"
	var mc := _measure("s6_c", "B1 (shadow spike s6 (c), ADR-0002 Validation 4: a broad caster's full shadow on open sunlit ground, no haze)")
	mc.condition = "each channel within 0.02 of shadow_keep 0.30 0.32 0.36 (llvmpipe, joined spike M1: green 0.316)"
	var mcb := _measure("s6_c_body", "B1 (shadow spike s6 (c) under the 1.8 m test figure's 0.24 m body; information, the record says it depends on the figure)")
	mcb.condition = "no pass line in the record: it expects a miss under so thin a body (the line within 0.02 of shadow_keep is for the first real creature's body, Validation 4); the figures are for technical-director (joined spike M1 missed it on llvmpipe too)"
	haze_off()
	_sun_look_c()
	_camera(Vector3(0, EYE_H, 3), Vector3(0, 0.8, -12))
	_m1_build(_m1_mats("env_baked"))
	var fig_sun := _figure(Vector3(-2.5, 0, -5), _skin(0.42))
	var fig_shade := _figure(Vector3(2.5, 0, -5), _skin(0.14))
	var feet := [_feet(fig_sun.position), _feet(fig_shade.position)]
	_set_feet(feet)
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	RenderingServer.global_shader_parameter_set("skirt_on", 1.0)
	var is_shade := _ground_mask(func(g): return g.x > 0.3 and g.z < 4.0)
	# (b) movers casting against not, patch and skirt on
	_casts(fig_sun, false)
	_casts(fig_shade, false)
	var b0 := await _grab()
	_casts(fig_sun, true)
	_casts(fig_shade, true)
	var b1 := await _grab()
	var db := _diff(b0, b1, is_shade)
	_note(mb, "two figures (one in sun, one in shade), patch and skirt on, no haze: casting against not, ground with s 0: " + _ds(db))
	_verdict(mb, db.changed == 0)
	# (c) under the sunlit figure's body
	var kb := _keep_at(b0, b1, _on_ground(fig_sun.position + Vector3(0, 1.17, 0)))
	var kh := _keep_at(b0, b1, _on_ground(fig_sun.position + Vector3(0, 1.65, 0)))
	_note(mcb, "light kept on open ground under the sunlit figure's body (r g b): %s; under its head (green) %.3f" % [_v3s(kb), kh.y])
	_information(mcb)
	# (a) a mover standing 3.2 m up (an upper floor, not drawn) over the covered floor (s 0)
	var up := _figure(Vector3(5.0, 3.2, -9.0), _skin(0.3), true)
	up.visible = false
	var a2 := await _grab()
	up.visible = true
	_set_feet(feet + [_feet(up.position)])
	var b2 := await _grab()
	up.visible = false
	_set_feet(feet)
	var da := _diff(a2, b2)
	_note(ma, "a figure 3.2 m up over s 0 ground, casting and in the patch and skirt list, against it absent, whole frame: " + _ds(da))
	_verdict(ma, da.changed == 0)
	up.queue_free()
	# (c) broad caster: a 4 by 4 m slab 2 m over sunlit ground 11 m from the eye; figures and list away
	fig_sun.visible = false
	fig_shade.visible = false
	_set_feet([])
	var slab := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(4, 0.1, 4)
	slab.mesh = bm
	slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(slab)
	var centre := Vector3(-5.0, 0, -6.0)
	slab.position = centre - light_dir * (2.0 / -light_dir.y)
	slab.visible = false
	var s0 := await _grab()
	slab.visible = true
	var s1 := await _grab()
	var k := _keep_px(s0, s1, centre)
	var kw := _keep_at(s0, s1, centre, 3)
	_note(mc, "a 4 by 4 m slab 2 m up, its full shadow on sunlit ground (s 1) %.1f m from the eye, no haze: light kept at the centre (r g b) %s; darkest of 7 by 7 pixels %s" % [centre.distance_to(cam.position), _v3s(k), _v3s(kw)])
	_verdict(mc, absf(k.x - KEEP.x) <= 0.02 and absf(k.y - KEEP.y) <= 0.02 and absf(k.z - KEEP.z) <= 0.02)
	_finish()


# ---------------------------------------------------------------- step: Criterion 16 (b) (item 1)
func step_c16b() -> void:
	var m := _measure("criterion_16b", "B1 (Criterion 16 (b): the shade patch in the production light function, no haze)")
	m.condition = "a 1.8 m figure in shade, patch strength 0.85: red kept 0.15 m before its feet 0.41 within 0.03, and 1.000 within 0.02 at 0.60 m; 0 pixels changed where s is 1; under the torch the patch takes the same share (red, within 0.03) of the torch's light (llvmpipe, joined spike M1: 0.403 and 1.000; 0 of 133072)"
	haze_off()
	_sun_look_c()
	_camera(Vector3(0, EYE_H, 3), Vector3(0, 0.8, -12))
	_m1_build(_m1_mats("env_baked"))
	var fig_sun := _figure(Vector3(-2.5, 0, -5), _skin(0.42))
	var fig_shade := _figure(Vector3(2.5, 0, -5), _skin(0.14))
	_casts(fig_sun, false)
	_casts(fig_shade, false)
	_set_feet([_feet(fig_sun.position), _feet(fig_shade.position)])
	RenderingServer.global_shader_parameter_set("skirt_on", 1.0)
	var is_sun := _ground_mask(func(g): return g.x < -0.3 and g.z < 4.0)
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	var a := await _grab()
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	var b := await _grab()
	var line := ""
	var ks := {}
	for dz in [0.15, 0.3, 0.45, 0.6]:
		var k := _keep_px(a, b, fig_shade.position + Vector3(0, 0, dz))
		ks[dz] = k
		line += "%.2f m: %s | " % [dz, _v3s(k)]
	_note(m, "light kept in front of the shaded figure's feet (r g b): " + line)
	var ds := _diff(a, b, is_sun)
	_note(m, "patch on against off, ground with s 1: " + _ds(ds))
	# under the torch (dark part, as joined spike M1 (3/4)): the torch's added light, patch on / off
	var torch := _omni(Vector3(3.0, 1.6, -2.0), 1.0, 10.0, TORCH_RGB)
	var q: Vector3 = fig_shade.position + Vector3(0, 0, 0.15)
	torch.visible = true
	var b_t := await _grab()
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	var a_t := await _grab()
	var p := Vector2i(_px(q))
	var share := Vector3.ZERO
	var adds := ""
	for c in 3:
		var add_on: float = b_t.get_pixelv(p)[c] - b.get_pixelv(p)[c]
		var add_off: float = a_t.get_pixelv(p)[c] - a.get_pixelv(p)[c]
		share[c] = _lin(maxf(add_on, 0.0)) / maxf(_lin(maxf(add_off, 0.0)), 1e-6)
		adds += "%.0f/%.0f " % [add_on * 255.0, add_off * 255.0]
	_note(m, "torch (energy 1, range 10) 3.4 m from the feet: what it adds 0.15 m before the feet with the patch on / off (r g b, in 255) %s; share kept through to_light() %s" % [adds, _v3s(share)])
	var k15: Vector3 = ks[0.15]
	var k60: Vector3 = ks[0.6]
	_verdict(m, absf(k15.x - 0.41) <= 0.03 and absf(k60.x - 1.0) <= 0.02 and ds.changed == 0 and absf(share.x - k15.x) <= 0.03)
	_finish()


# ---------------------------------------------------------------- the M4 rooms (joined spike)
# Three rooms in a row, each 8 by 6 m, walls 3 m high and 0.2 m thick: A (x 0..8), B (8..16),
# C (16..24). A and B share a wall at x 8 with a doorway 1.2 m wide (z 2.4..3.6, 2.2 m high);
# B and C share a wall at x 16 with no opening, unless far_door. Rooms on layers 2, 3, 4.
const ROOM_W := 8.0
const ROOM_D := 6.0
const DOOR_Z0 := 2.4
const DOOR_Z1 := 3.6
const DOOR_H := 2.2


func _room_layer(r: int) -> int:
	return 1 << (r + 1)


func _m4_wall(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, room: int, mat: Material, w: Node3D) -> void:
	var b := func(_p): return Color(0.07, 0.07, 0.07, 0)
	var no := func(_p): return 0.0
	var m := _mi(_sheet(corner, along, up, normal, b, no, 0.5), mat, w)
	m.layers = _room_layer(room)


# A wall face at x = wx facing `normal`, with a doorway if `door`.
func _m4_face(wx: float, normal: Vector3, room: int, door: bool, wm: Material, w: Node3D) -> void:
	if door:
		_m4_wall(Vector3(wx, 0, 0), Vector3(0, 0, DOOR_Z0), Vector3(0, 3, 0), normal, room, wm, w)
		_m4_wall(Vector3(wx, 0, DOOR_Z1), Vector3(0, 0, ROOM_D - DOOR_Z1), Vector3(0, 3, 0), normal, room, wm, w)
		_m4_wall(Vector3(wx, DOOR_H, DOOR_Z0), Vector3(0, 0, DOOR_Z1 - DOOR_Z0), Vector3(0, 3 - DOOR_H, 0), normal, room, wm, w)
	else:
		_m4_wall(Vector3(wx, 0, 0), Vector3(0, 0, ROOM_D), Vector3(0, 3, 0), normal, room, wm, w)


func _m4_build(far_door := false) -> Node3D:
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
		_m4_wall(Vector3(x0, 0, 0.0), Vector3(ROOM_W, 0, 0), Vector3(0, 3, 0), Vector3.BACK, r, wm, w)
		_m4_wall(Vector3(x0, 0, ROOM_D), Vector3(ROOM_W, 0, 0), Vector3(0, 3, 0), Vector3.FORWARD, r, wm, w)
		var west_door := r == 1 or (far_door and r == 2)
		var east_door := r == 0 or (far_door and r == 1)
		_m4_face(x0 + 0.1, Vector3.RIGHT, r, west_door, wm, w)
		_m4_face(x0 + ROOM_W - 0.1, Vector3.LEFT, r, east_door, wm, w)
	_m4_wall(Vector3(7.9, 0, DOOR_Z0), Vector3(0.2, 0, 0), Vector3(0, DOOR_H, 0), Vector3.BACK, 0, wm, w)
	_m4_wall(Vector3(7.9, 0, DOOR_Z1), Vector3(0.2, 0, 0), Vector3(0, DOOR_H, 0), Vector3.FORWARD, 1, wm, w)
	if far_door:
		_m4_wall(Vector3(15.9, 0, DOOR_Z0), Vector3(0.2, 0, 0), Vector3(0, DOOR_H, 0), Vector3.BACK, 1, wm, w)
		_m4_wall(Vector3(15.9, 0, DOOR_Z1), Vector3(0.2, 0, 0), Vector3(0, DOOR_H, 0), Vector3.FORWARD, 2, wm, w)
	return w


func _room_of(p: Vector3) -> int:
	return clampi(int(floor(p.x / ROOM_W)), 0, 2)


func _door_dist(p: Vector3, door_x := 8.0) -> float:
	var q := Vector3(door_x, clampf(p.y, 0.0, DOOR_H), clampf(p.z, DOOR_Z0, DOOR_Z1))
	return p.distance_to(q)


# Rule (ii), Decision 12: the light's room plus every room joined to it by an opening within reach.
func _mask_rule2(p: Vector3, reach: float, far_door := false) -> int:
	var r := _room_of(p)
	var m := _room_layer(r)
	if (r == 0 or r == 1) and _door_dist(p, 8.0) < reach:
		m |= _room_layer(0) | _room_layer(1)
	if far_door and (r == 1 or r == 2) and _door_dist(p, 16.0) < reach:
		m |= _room_layer(1) | _room_layer(2)
	return m


func _m4_points() -> Dictionary:
	var pts := {}
	for r in 3:
		var arr := []
		var x := r * ROOM_W + 0.95
		while x < (r + 1) * ROOM_W - 0.7:
			var z := 0.45
			while z < ROOM_D - 0.3:
				arr.append(Vector3(x, 0, z))
				z += 0.5
			x += 0.5
		pts[r] = arr
	return pts


# ---------------------------------------------------------------- step: Criterion 15 (item 2)
func step_c15() -> void:
	var m := _measure("criterion_15", "B2 (Criterion 15: a light carried through a doorway, rooms on light layers, rule (ii))")
	m.condition = "walking a torch (reach 10) from room A through the doorway into B at 1.4 m/s, 60 frames a second: no floor changes between two frames by more than 2 in 255 (the shot's own motion; llvmpipe, joined spike M4: 0.7 at most). The leak and the far door's cut-off have no pass line: art-director judges them"
	_sun_look_c()
	sun.light_cull_mask = 0xFFFFF
	haze_off()
	RenderingServer.global_shader_parameter_set("haze_near_rgb", Vector3(0.05, 0.05, 0.06))
	RenderingServer.global_shader_parameter_set("haze_far_rgb", Vector3(0.05, 0.05, 0.06))
	var world := _m4_build(false)
	_camera(Vector3(12, 26, 3.01), Vector3(12, 0, 3))
	var pts := _m4_points()
	var leak_pts := [Vector3(8.45, 0, 1.0), Vector3(8.45, 0, 5.0)]
	var through_pt := Vector3(9.0, 0, 3.0)
	var c_pts := [Vector3(16.8, 0, 3.0), Vector3(16.8, 0, 1.0)]
	var dark := await _grab()
	var step := 1.4 / 60.0
	var reach := 10.0
	var l := _omni(Vector3(1.0, 1.6, 3.0), 1.0, reach, TORCH_RGB)
	var x := 1.0
	l.light_cull_mask = _mask_rule2(l.position, reach)
	var prev := await _grab()
	var big := [0.0, 0.0, 0.0]
	var big_at := [0.0, 0.0, 0.0]
	var c_max := 0.0
	var leak_max := 0.0
	var leak_at := 0.0
	var at7 := ""
	var frames := 0
	while x < 12.0:
		x += step
		frames += 1
		l.position.x = x
		l.light_cull_mask = _mask_rule2(l.position, reach)
		var im := await _grab()
		for r in 3:
			var worst := 0.0
			for p in pts[r]:
				worst = maxf(worst, absf(_wl(im, _px(p), 1) - _wl(prev, _px(p), 1)))
			if worst > big[r]:
				big[r] = worst
				big_at[r] = x
		for p in c_pts:
			c_max = maxf(c_max, _wl(im, _px(p), 2) - _wl(dark, _px(p), 2))
		for p in leak_pts:
			var lk := _wl(im, _px(p), 2) - _wl(dark, _px(p), 2)
			if x < 7.9 and lk > leak_max:
				leak_max = lk
				leak_at = x
		if absf(x - 7.0) < step * 0.5:
			at7 = "light in A at x 7: B floor seen through the doorway +%.1f; B floor behind the wall (z 1) +%.1f (the leak); B's face of the shared wall +%.1f" % [_wl(im, _px(through_pt), 2) - _wl(dark, _px(through_pt), 2), _wl(im, _px(leak_pts[0]), 2) - _wl(dark, _px(leak_pts[0]), 2), _wl(im, _px(Vector3(8.1, 1.0, 1.0)), 1) - _wl(dark, _px(Vector3(8.1, 1.0, 1.0)), 1)]
		prev = im
	_note(m, "%d frames walked, %d floor points sampled in A, %d in B, %d in C" % [frames, pts[0].size(), pts[1].size(), pts[2].size()])
	_note(m, "largest change between two frames on each floor: A %.1f (light at x %.2f), B %.1f (x %.2f), C %.1f (in 255)" % [big[0], big_at[0], big[1], big_at[1], big[2]])
	_note(m, "the leak through the shared wall, light still in A: B floor behind the wall up to +%.1f (light at x %.2f); room C brightest +%.1f over dark (llvmpipe: +30 to +37 and +0.0)" % [leak_max, leak_at, c_max])
	if at7 != "":
		_note(m, at7)
	l.queue_free()
	world.queue_free()
	await _frame()
	# the far door: a doorway also between B and C; the light in A at x 7, rule (ii) gives A and B.
	world = _m4_build(true)
	var lf := _omni(Vector3(7.0, 1.6, 3.0), 1.0, reach, TORCH_RGB)
	lf.visible = false
	var dark2 := await _grab()
	lf.visible = true
	lf.light_cull_mask = _mask_rule2(lf.position, reach, true)
	var cut := await _grab()
	lf.light_cull_mask = _room_layer(0) | _room_layer(1) | _room_layer(2)
	var uncut := await _grab()
	var fl := ""
	for p in [Vector3(15.3, 0, 3.0), Vector3(16.6, 0, 3.0), Vector3(17.2, 0, 3.0)]:
		fl += "x %.1f: +%.2f with the cut-off, +%.2f without | " % [p.x, _wl(cut, _px(p), 2) - _wl(dark2, _px(p), 2), _wl(uncut, _px(p), 2) - _wl(dark2, _px(p), 2)]
	_note(m, "the far door (a doorway from B to C at x 16 added for this check), torch in A at x 7, rule (ii) mask A and B: floor along z 3 over dark: %s" % fl)
	_verdict(m, big[0] <= 2.0 and big[1] <= 2.0 and big[2] <= 2.0)
	_finish()


# ---------------------------------------------------------------- the fight cards (joined spike M3)
var card_alpha := {}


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


func _blend(under: Vector3, kind: String, c: Vector3, a: float) -> Vector3:
	var src := Vector3(_disp(c.x), _disp(c.y), _disp(c.z))
	if kind == "fire":
		return (under + src * a).clamp(Vector3.ZERO, Vector3.ONE)
	return under * (1.0 - a) + src * a


func _v3(im: Image, p: Vector2) -> Vector3:
	return _win(im, p, 1) / 255.0


func _fmt(v: Vector3) -> String:
	return "(%.0f %.0f %.0f)" % [v.x * 255.0, v.y * 255.0, v.z * 255.0]


func _maxerr(a: Vector3, b: Vector3) -> float:
	var d := (a - b).abs() * 255.0
	return maxf(d.x, maxf(d.y, d.z))


# ---------------------------------------------------------------- step: Criterion 19 (item 3)
func step_c19() -> void:
	var ma := _measure("criterion_19a", "B3 (Criterion 19 (a): overlapping cards drawn back to front)")
	ma.condition = "smoke, fire, smoke (and fire, smoke, fire) on one line from the eye, one render_priority: within 2 in 255 of the true back-to-front blend on every channel (llvmpipe, joined spike M3 (a): exact)"
	var mb := _measure("criterion_19b", "B3 (Criterion 19 (b): cards in haze)")
	mb.condition = "an added card (scaled by 1 - h) and a see-through card (colour toward the haze colour, alpha kept), near (5 m) and where the place's haze is h 0.5: error within 2 in 255 (mean of r g b, as the joined spike measured it) of the card in clear air with the haze over it. The joined spike's figures (M3 (b): 1.0 and 0.2) were taken with a linear haze (h 0.5 at 30 m); here h and its colour are env_haze's, so they compare only as information"
	var mc := _measure("criterion_19c", "B3 (Criterion 19 (c): a see-through card under the torch)")
	mc.condition = "a see-through card lit through the shared function (way B) in a dark part brightens under the torch by at least 8 in 255, and with the torch off is within 2 of the same card unshaded with the place light handed in (it does not glow) (llvmpipe, joined spike M3 (c): 48 to 101; 48 with the torch off)"
	var md := _measure("criterion_19d", "B3 (Criterion 19 (d): 60 cards with fades by instance uniform)")
	md.condition = "60 production added cards (fx_card_add, which carries the haze term) with fades 0 to 1, the fade an instance uniform on one shared material, against the same card with a material per card: every card centre within 2 in 255, at h 0 and at h 0.5 (the record as amended; joined spike M3 (d)'s 59 of 60 compared a card with no haze term against one with it, so it is not comparable)"
	_sun_look_c()
	_m1_build(_m1_mats("env_baked"))
	RenderingServer.set_default_clear_color(Color(HAZE_FAR.x, HAZE_FAR.y, HAZE_FAR.z))
	var fire_c := Vector3(1.0, 0.55, 0.2)
	var smoke_c := Vector3(0.5, 0.48, 0.45)
	var sun_place := 0.42
	var smoke_lit := smoke_c * sun_place * 2.0
	var a_fire := _centre_alpha("fire")
	var a_smoke := _centre_alpha("smoke")
	# (a) order. Haze off so the blend model is exact. Cards on the eye's middle ray.
	haze_off()
	var eye := Vector3(-5, EYE_H, 3)
	_camera(eye, Vector3(-5, 1.2, -10))
	var fwd := -cam.global_transform.basis.z
	var mid := Vector2(480, 270)
	var bg := _v3(await _grab(), mid)
	var worst_a := 0.0
	for kind in ["fire", "smoke"]:
		var c := _card(kind, eye + fwd * 5.0, 1.2, {"place_light": Vector3(sun_place, sun_place, sun_place), "colour": fire_c if kind == "fire" else smoke_c})
		var got := _v3(await _grab(), mid)
		var want := _blend(bg, kind, fire_c if kind == "fire" else smoke_lit, a_fire if kind == "fire" else a_smoke)
		_note(ma, "one %s card over ground %s: engine %s, model %s" % [kind, _fmt(bg), _fmt(got), _fmt(want)])
		c.queue_free()
	for arr in [["smoke", "fire", "smoke"], ["fire", "smoke", "fire"]]:
		var cards := []
		for i in 3:
			var kind: String = arr[i]
			var d := 4.0 + i
			cards.append(_card(kind, eye + fwd * d, 0.3 * d, {"place_light": Vector3(sun_place, sun_place, sun_place), "colour": fire_c if kind == "fire" else smoke_c}))
		var got := _v3(await _grab(), mid)
		var v := bg
		for i in [2, 1, 0]:
			v = _blend(v, arr[i], fire_c if arr[i] == "fire" else smoke_lit, a_fire if arr[i] == "fire" else a_smoke)
		worst_a = maxf(worst_a, _maxerr(got, v))
		_note(ma, "near to far %s, one priority: engine %s, true back-to-front %s, largest channel error %.1f" % ["-".join(arr), _fmt(got), _fmt(v), _maxerr(got, v)])
		for cc in cards:
			cc.queue_free()
	_verdict(ma, worst_a <= 2.0)
	# (b) haze: cards at 5 m and where the place's haze reaches h 0.5.
	haze_place()
	var d50 := HAZE_REACH * pow(log(2.0), 1.0 / HAZE_CURVE)
	cam.global_position = eye
	cam.rotation = Vector3.ZERO
	cam.look_at(Vector3(-5, 1.8, -20))
	var worst_b := 0.0
	var worst_b_max := 0.0
	for dist in [5.0, d50]:
		var at := eye + Vector3(0, 0.0, -dist)
		var h: float = _h(dist)
		var sp := _px(at)
		var bk: float = 0.3 * dist
		var back := _mi(_sheet(at + Vector3(-bk, -bk, -0.5), Vector3(2 * bk, 0, 0), Vector3(0, 2 * bk, 0), Vector3.BACK, func(_p): return Color(0.06, 0.06, 0.06, 0), func(_p): return 0.0, bk), _mat("env_baked", {"tile_tex": tex["grey"]}))
		var bgh := _v3(await _grab(), sp)
		for kind in ["fire", "smoke"]:
			var cd := _card(kind, at, 0.25 * dist, {"place_light": Vector3(sun_place, sun_place, sun_place), "colour": fire_c if kind == "fire" else smoke_c})
			var got := _v3(await _grab(), sp)
			cd.queue_free()
			var truth: Vector3
			if kind == "fire":
				var src := Vector3(_disp(fire_c.x), _disp(fire_c.y), _disp(fire_c.z)) * a_fire
				truth = (bgh + src * (1.0 - h)).clamp(Vector3.ZERO, Vector3.ONE)
			else:
				var s2 := Vector3(_disp(smoke_lit.x), _disp(smoke_lit.y), _disp(smoke_lit.z))
				var tone := _tone(dist)
				truth = bgh * (1.0 - a_smoke) + s2.lerp(Vector3(_disp(tone.x), _disp(tone.y), _disp(tone.z)), h) * a_smoke
			var mean_e := ((got - truth).abs().x + (got - truth).abs().y + (got - truth).abs().z) / 3.0 * 255.0
			worst_b = maxf(worst_b, mean_e)
			worst_b_max = maxf(worst_b_max, _maxerr(got, truth))
			_note(mb, "%s card at %.1f m (h %.3f): ground %s, engine %s, truth %s, error %.1f in 255 (mean of r g b, the joined spike's measure), largest single channel %.1f" % [kind, dist, h, _fmt(bgh), _fmt(got), _fmt(truth), mean_e, _maxerr(got, truth)])
		back.queue_free()
	_note(mb, "the place's haze (env_haze: reach %.0f, curve %.2f, most %.2f) reaches h 0.5 at %.1f m; largest error over the four cards: %.1f (mean of r g b), %.1f (single channel)" % [HAZE_REACH, HAZE_CURVE, HAZE_MOST, d50, worst_b, worst_b_max])
	_verdict(mb, worst_b <= 2.0)
	# (c) place light on see-through cards, in the dark part, torch at the eye.
	var eye_d := Vector3(4, EYE_H, 2)
	cam.global_position = eye_d
	cam.look_at(Vector3(4, 1.3, -6))
	var torch := _omni(eye_d + Vector3(0, -0.1, 0), 1.0, 10.0, TORCH_RGB)
	var dark_place := 0.14
	var at_c := Vector3(4, 1.4, -2)
	var cp := _px(at_c)
	var res := {}
	for w in [["A", {"place_light": Vector3(dark_place, dark_place, dark_place)}], ["B", {"place_light": Vector3(dark_place, dark_place, dark_place), "lit": true}]]:
		var p: Dictionary = w[1].duplicate()
		p["colour"] = smoke_c
		var cdd := _card("smoke", at_c, 1.2, p)
		torch.visible = false
		var off := _v3(await _grab(), cp)
		torch.visible = true
		var on := _v3(await _grab(), cp)
		res[w[0]] = [off, on]
		_note(mc, "smoke card, way %s (%s): torch off %s, torch on %s (card's centre)" % [w[0], "unshaded, place light handed in" if w[0] == "A" else "lit through the shared function", _fmt(off), _fmt(on)])
		cdd.queue_free()
	var b_off: Vector3 = res["B"][0]
	var b_on: Vector3 = res["B"][1]
	var a_off: Vector3 = res["A"][0]
	var gain := ((b_on - b_off).x + (b_on - b_off).y + (b_on - b_off).z) / 3.0 * 255.0
	_note(mc, "way B brightens under the torch by %.1f in 255 (mean of r g b); torch off, way B against way A: largest channel difference %.1f" % [gain, _maxerr(b_off, a_off)])
	_verdict(mc, gain >= 8.0 and _maxerr(b_off, a_off) <= 2.0)
	# (d) the fade: 60 production added cards, instance-uniform fade (one shared material) against
	# a material per card, both carrying the haze term, at h 0 and at h 0.5.
	var cols := 10
	var grid := func(i: int) -> Vector3: return Vector3(2.4 + (i % cols) * 0.36, 0.5 + (i / cols) * 0.36, -2.5)
	torch.visible = false
	var all_within := true
	for hcase in [["h 0 (haze_most 0)", 0.0], ["h 0.5 everywhere (haze_reach 0.01, haze_most 0.5)", 0.5]]:
		haze_place()
		RenderingServer.global_shader_parameter_set("haze_most", hcase[1])
		if hcase[1] > 0.0:
			RenderingServer.global_shader_parameter_set("haze_reach", 0.01)
		await _grab()
		var base_draws := _draws()
		var fade_res := {}
		for way in ["instance", "per card"]:
			var holder := Node3D.new()
			add_child(holder)
			var shm := _mat("fx_card_add_instance", {"card_tex": tex["fire"], "colour": fire_c})
			for i in 60:
				var c7 := MeshInstance3D.new()
				c7.mesh = QuadMesh.new()
				c7.scale = Vector3(0.3, 0.3, 1)
				c7.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if way == "instance":
					c7.material_override = shm
				else:
					c7.material_override = _mat("fx_card_add", {"card_tex": tex["fire"], "colour": fire_c, "fade": i / 59.0})
				holder.add_child(c7)
				c7.position = grid.call(i)
				if way == "instance":
					c7.set_instance_shader_parameter("fade", i / 59.0)
			var imd := await _grab()
			var cent := []
			for i in 60:
				cent.append(_v3(imd, _px(grid.call(i))))
			fade_res[way] = cent
			_note(md, "%s, %s: %d draw calls for 60 cards" % [hcase[0], "fx_card_add_instance (one shared material, fade an instance uniform)" if way == "instance" else "fx_card_add (one material per card)", _draws() - base_draws])
			holder.queue_free()
			await _frame()
		var within := 0
		var worst_d := 0.0
		for i in 60:
			var e := _maxerr(fade_res["instance"][i], fade_res["per card"][i])
			worst_d = maxf(worst_d, e)
			if e <= 2.0:
				within += 1
		_note(md, "%s: card centres within 2 in 255 of a material per card: %d of 60; largest channel difference %.1f" % [hcase[0], within, worst_d])
		all_within = all_within and within == 60
	_verdict(md, all_within)
	_finish()


# ---------------------------------------------------------------- step: Criterion 13 (item 4)
func step_c13() -> void:
	var m9 := _measure("criterion_13_nine", "B4 (Criterion 13: nine lights on one mesh, max_lights_per_object 8)")
	m9.condition = "with nine lights reaching one 16 m mesh, exactly one is left out (the limit of 8 holds on this driver) (llvmpipe, joined spike M2 (1): one dropped)"
	var m8 := _measure("criterion_13_eight", "B4 (Criterion 13: the game's count held to 8 on one mesh)")
	m8.condition = "with eight lights none is left out: each light's spot on the floor is at least 8 in 255 brighter with it on than off (Criterion 13 (b))"
	_sun_look_c()
	haze_off()
	_camera(Vector3(0, 13, 0.01), Vector3(0, 0, 0))
	var fight := Vector3(-2.0, 0, -1.5)
	var fx_pos := [Vector3(0.0, 1.0, 0.0), Vector3(1.0, 1.2, 0.5), Vector3(-1.0, 1.0, 0.8), Vector3(0.6, 1.5, -1.0),
		Vector3(-0.8, 0.8, -0.9), Vector3(1.6, 1.0, -0.3), Vector3(-1.5, 1.4, 0.0), Vector3(0.2, 1.1, 1.6)]
	var reach := [6.0, 4.0, 8.0, 5.0, 6.0, 4.0, 7.0, 5.0]
	var lights := [_omni(Vector3(3.0, 1.6, 3.4), 1.0, 10.0, TORCH_RGB)]
	var names := ["party"]
	for i in 8:
		lights.append(_omni(fight + fx_pos[i], 0.8, reach[i], KINDLE_RGB))
		names.append("fx%d" % i)
	var b := func(_p): return Color(0.06, 0.06, 0.06, 0)
	var no := func(_p): return 0.0
	_mi(_sheet(Vector3(-8, 0, -8), Vector3(16, 0, 0), Vector3(0, 0, 16), Vector3.UP, b, no, 1.0), _mat("env_baked", {"tile_tex": tex["grey"], "tile_metres": 2.0}))
	_note(m9, "max_lights_per_object %d, max_renderable_lights %d" % [ProjectSettings.get_setting("rendering/limits/opengl/max_lights_per_object"), ProjectSettings.get_setting("rendering/limits/opengl/max_renderable_lights")])
	var r9: Array = await _lights_drawn(lights, names)
	_note(m9, "nine lights on: drawn %s; left out %s; spot gain under each (in 255) %s | %s" % [str(r9[0]), str(r9[1]), r9[2], _info()])
	_verdict(m9, r9[1].size() == 1)
	lights[8].visible = false
	var r8: Array = await _lights_drawn(lights, names)
	_note(m8, "fx7 off, eight lights on: drawn %s; left out %s; spot gain under each (in 255) %s" % [str(r8[0]), str(r8[1]), r8[2]])
	_verdict(m8, r8[1].size() == 0 and r8[3] >= 8.0)
	_finish()


# Which lights are drawn: hiding a drawn light changes its spot on the floor.
func _lights_drawn(lights: Array, names: Array) -> Array:
	var all_on := await _grab()
	var drawn := []
	var dropped := []
	var gains := ""
	var least := 1e9
	for i in lights.size():
		if not lights[i].visible:
			continue
		lights[i].visible = false
		var im := await _grab()
		lights[i].visible = true
		var fp := _px(Vector3(lights[i].position.x, 0, lights[i].position.z))
		var g := _wl(all_on, fp, 3) - _wl(im, fp, 3)
		var d := _diff(all_on, im, func(x, y): return absf(x - fp.x) < 120 and absf(y - fp.y) < 120)
		if d.changed > 0:
			drawn.append(names[i])
			least = minf(least, g)
		else:
			dropped.append(names[i])
		gains += "%s %.1f, " % [names[i], g]
	return [drawn, dropped, gains, least]


# ---------------------------------------------------------------- frame timing (item 5)
# Medians over COST_FRAMES frames after COST_WARM frames: the GPU's time for this viewport, the
# render thread's CPU time for it, and the wall time between two frames (whole window, vsync off).
func _time_frames(each_frame: Callable = Callable()) -> Dictionary:
	var rid := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	for i in COST_WARM:
		if each_frame.is_valid():
			each_frame.call(i)
		await _frame()
	var gpu := []
	var cpu := []
	var wall := []
	var t := Time.get_ticks_usec()
	var t_end := t + int(COST_SECONDS * 1e6)
	for i in COST_FRAMES:
		if i >= 60 and Time.get_ticks_usec() > t_end:
			break
		if each_frame.is_valid():
			each_frame.call(COST_WARM + i)
		await _frame()
		var t2 := Time.get_ticks_usec()
		wall.append((t2 - t) / 1000.0)
		t = t2
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
		cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(rid))
	return {"gpu": _median(gpu), "cpu": _median(cpu), "wall": _median(wall), "wall95": _pct(wall, 95), "gpu_zero": gpu.count(0.0), "n": wall.size()}


func _median(a: Array) -> float:
	var s := a.duplicate()
	s.sort()
	return s[s.size() / 2] if s.size() > 0 else 0.0


func _pct(a: Array, p: float) -> float:
	var s := a.duplicate()
	s.sort()
	return s[clampi(int(ceil(p / 100.0 * s.size())) - 1, 0, s.size() - 1)] if s.size() > 0 else 0.0


func _tline(label: String, t: Dictionary) -> String:
	return "%s: GPU %.3f ms, render CPU %.3f ms, whole frame %.3f ms (95th %.3f) (medians over %d frames after %d unrecorded, frame 960 by 540)" % [label, t.gpu, t.cpu, t.wall, t.wall95, t.n, COST_WARM]


const COST_CONDITION := "no pass line in the record: the milliseconds go into ADR-0002's Last Verified and are judged by technical-director and performance-analyst against ADR-0013's budget (GPU 14 ms a frame for everything). NOT RUN if the GPU timer gives zeros"


# INFORMATION when every timed case has non-zero GPU times, else NOT RUN.
func _cost_verdict(m: Dictionary, cases: Array) -> void:
	for c in cases:
		if c.gpu <= 0.0 or c.gpu_zero > 0:
			m.verdict = "NOT RUN"
			m.reason = "the GPU timer gave zero times on this machine, so the GPU figures above are not real"
			return
	_information(m)


# Sixteen figures standing in view on the M1 place (half sun, half covered), with their list.
func _sixteen(sunlit_too := true) -> Array:
	var figs := []
	for i in 16:
		var x := -4.5 + (i % 4) * 2.2 if sunlit_too else 1.5 + (i % 4) * 2.4
		var z := -3.0 - (i / 4) * 2.5
		figs.append(_figure(Vector3(x, 0, z), _skin(0.42 if x < 0.0 else 0.14)))
	return figs


func _feet_of(figs: Array, t: float) -> Array:
	var list := []
	for i in figs.size():
		var f: Node3D = figs[i]
		f.position.z += 0.01 * sin(t * 0.1 + i)
		list.append(_feet(f.position))
	return list


func step_cost_lights() -> void:
	var m := _measure("verification_required_1", "B5 (Verification Required 1: frame time with fx_lights_max + 1 = 8 lights on)")
	m.condition = COST_CONDITION
	_sun_look_c()
	_camera(Vector3(0, EYE_H, 3), Vector3(0, 0.8, -12))
	_m1_build(_m1_mats("env_baked"))
	var figs := _sixteen()
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	RenderingServer.global_shader_parameter_set("skirt_on", 1.0)
	var lights := [_omni(Vector3(0, 1.6, 1.5), 1.0, 10.0, TORCH_RGB)]
	for i in 7:
		lights.append(_omni(Vector3(-3.0 + i, 1.2, -3.0 - (i % 3) * 2.0), 0.8, 6.0, KINDLE_RGB))
	var upd := func(i: int) -> void: _set_feet(_feet_of(figs, float(i)))
	for l in lights:
		l.visible = false
	var off: Dictionary = await _time_frames(upd)
	for l in lights:
		l.visible = true
	var on: Dictionary = await _time_frames(upd)
	_note(m, "scene: the M1 place (production include, look C sun, haze), 16 figures with patch and skirt, mover_feet 16 by 4 written every frame; the torch and 7 shot lights (reach 6 to 10) over the middle of the view")
	_note(m, _tline("lights off", off))
	_note(m, _tline("8 lights on", on))
	_note(m, "difference, 8 lights on minus off: GPU %+.3f ms, whole frame %+.3f ms | %s" % [on.gpu - off.gpu, on.wall - off.wall, _info()])
	_cost_verdict(m, [off, on])
	_finish()


func step_cost_patch() -> void:
	var m := _measure("criterion_16a", "B5 (Criterion 16 (a): the shade patch and the skirt each on and off, 16 movers, mover_feet 16 by 4 through ImageTexture.update every frame)")
	m.condition = COST_CONDITION
	_sun_look_c()
	_camera(Vector3(0, EYE_H, 3), Vector3(0, 0.8, -12))
	_m1_build(_m1_mats("env_baked"))
	var figs := _sixteen()
	_omni(Vector3(0, 1.6, 1.5), 1.0, 10.0, TORCH_RGB)
	var upd := func(i: int) -> void: _set_feet(_feet_of(figs, float(i)))
	var res := {}
	for cfg in [["patch off, skirt off (mover_count 0)", 0.0, 0.0], ["patch on, skirt off", 1.0, 0.0], ["patch off, skirt on", 0.0, 1.0], ["patch on, skirt on", 1.0, 1.0]]:
		RenderingServer.global_shader_parameter_set("patch_on", cfg[1])
		RenderingServer.global_shader_parameter_set("skirt_on", cfg[2])
		var f := upd
		if cfg[1] == 0.0 and cfg[2] == 0.0:
			f = func(_i: int) -> void: _set_feet([])
		res[cfg[0]] = await _time_frames(f)
		_note(m, _tline(cfg[0], res[cfg[0]]))
	var base: Dictionary = res["patch off, skirt off (mover_count 0)"]
	var both: Dictionary = res["patch on, skirt on"]
	_note(m, "scene: the M1 place, 16 figures in view (8 in sun, 8 under cover), torch on, look C sun, haze; the list written every frame in every case")
	_note(m, "difference against both off: patch %+.3f ms GPU, skirt %+.3f ms GPU, both %+.3f ms GPU (%+.3f ms whole frame)" % [res["patch on, skirt off"].gpu - base.gpu, res["patch off, skirt on"].gpu - base.gpu, both.gpu - base.gpu, both.wall - base.wall])
	_cost_verdict(m, res.values())
	_finish()


func step_cost_sun_indoors() -> void:
	var m := _measure("verification_required_12", "B5 (Verification Required 12: the sun's shadow pass indoors)")
	m.condition = COST_CONDITION
	_sun_look_c()
	_camera(Vector3(6.0, EYE_H, 3), Vector3(6.0, 0.8, -12))
	_m1_build(_m1_mats("env_baked"))
	var figs := _sixteen(false)
	_omni(Vector3(6.0, 1.6, 1.5), 1.0, 10.0, TORCH_RGB)
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	RenderingServer.global_shader_parameter_set("skirt_on", 1.0)
	var upd := func(i: int) -> void: _set_feet(_feet_of(figs, float(i)))
	sun.shadow_enabled = false
	var off: Dictionary = await _time_frames(upd)
	sun.shadow_enabled = true
	var on: Dictionary = await _time_frames(upd)
	_note(m, "scene: the eye inside the M1 place's covered part (s 0 under a ceiling at 3 m), 16 figures there casting, patch and skirt on, torch on")
	_note(m, _tline("sun's shadow off", off))
	_note(m, _tline("sun's shadow on", on))
	_note(m, "difference, shadow on minus off: GPU %+.3f ms, whole frame %+.3f ms | %s" % [on.gpu - off.gpu, on.wall - off.wall, _info()])
	_cost_verdict(m, [off, on])
	_finish()


# ---------------------------------------------------------------- step: S5 instance-uniform cap (item 6)
func step_s5() -> void:
	var m := _measure("s5_instance_uniform_cap", "B6 (ADR-0013 scene S5: the cap on instances carrying instance uniforms under Compatibility)")
	m.condition = "the count of instances holding their own value is at least 200 (instance_uniform_max in the render data; below 200 it becomes that count less 8, ADR-0013) (llvmpipe, joined spike M5 (5): 255)"
	RenderingServer.set_default_clear_color(Color(0, 0, 0))
	_camera(Vector3(0, 0, 10), Vector3(0, 0, 0))
	var mat := _mat("fx_probe_cap")
	var hold := Node3D.new()
	add_child(hold)
	var qq := QuadMesh.new()
	qq.size = Vector2(0.4, 0.4)
	var pos := func(i: int) -> Vector3: return Vector3(-9.3 + (i % 32) * 0.6, 4.5 - (i / 32) * 0.6, 0)
	var want := func(i: int) -> Vector3: return Vector3(((i % 8) + 1) / 9.0, (((i / 8) % 8) + 1) / 9.0, ((i / 64) + 1) / 9.0)
	for i in 512:
		var mi := MeshInstance3D.new()
		mi.mesh = qq
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hold.add_child(mi)
		mi.position = pos.call(i)
		mi.set_instance_shader_parameter("probe_colour", want.call(i))
	var im := await _grab()
	var own := 0
	var default_n := 0
	var other := 0
	var first_default := -1
	for i in 512:
		var got := _v3(im, _px(pos.call(i)))
		var w: Vector3 = want.call(i)
		var wd := Vector3(_disp(w.x), _disp(w.y), _disp(w.z))
		if _maxerr(got, wd) <= 3.0:
			own += 1
		elif got.length() * 255.0 < 3.0:
			default_n += 1
			if first_default < 0:
				first_default = i
		else:
			other += 1
	var cap := own
	_note(m, "512 quads, one instance uniform each (a colour encoding its number), read back: %d show their own colour, %d the default, %d something else; the lowest-numbered quad in the default colour is number %s (the engine does not hand out its slots in creation order)" % [own, default_n, other, str(first_default) if first_default >= 0 else "none (all 512 held)"])
	_note(m, "cap: %d%s" % [cap, " or more" if first_default < 0 else ""])
	_verdict(m, cap >= 200 and other == 0)
	_finish()




# ---------------------------------------------------------------- step: Criterion 25 (item 7)
# ADR-0002 Criterion 25 as amended (2026-12-13) and Decision 7, "The bound is per light".
func _c25_floor(s_value: float, shader: String) -> Node3D:
	var w := Node3D.new()
	add_child(w)
	var b := func(p): return Color(0.42 * 1.04, 0.42, 0.42 * 0.92, 0.0) * (1.0 + 0.05 * sin(p.x * 0.9 + p.z * 0.6))
	var s := func(_p): return s_value
	_mi(_sheet(Vector3(-12, 0, 5), Vector3(24, 0, 0), Vector3(0, 0, -40), Vector3.UP, b, s, 0.5), _mat(shader, {"tile_tex": tex["paving"], "tile_metres": 2.0}), w)
	return w


# Godot's output curve, the record's worked figure's (1.055 x light^(1/2.4) - 0.055, floor 0).
func _godot_out(l: float) -> float:
	return maxf(1.055 * pow(maxf(l, 0.0), 1.0 / 2.4) - 0.055, 0.0)


# Decision 7's worked figure for one shadow_keep k, in 255: the most that two passes added as
# display values (D1 + D2 <= 1, steps of 1/400) fall short of k of their sum taken back through
# to_light() (sRGB). The method of the record's author's sum (its "godot" case).
func _worked_figure(k: float) -> float:
	var fk := PackedFloat32Array()
	fk.resize(401)
	for i in 401:
		fk[i] = _godot_out(k * _lin(i / 400.0))
	var best := 0.0
	for i in 401:
		for j in 401 - i:
			best = maxf(best, (fk[i + j] - fk[i] - fk[j]) * 255.0)
	return best


# to_display(k x to_light(v / 255)) x 255 for v 0..255, one table a channel.
func _keep_tables() -> Array:
	var t := []
	for c in 3:
		var a := PackedFloat32Array()
		a.resize(256)
		for v in 256:
			a[v] = _srgb(KEEP[c] * _lin(v / 255.0)) * 255.0
		t.append(a)
	return t


# The sun-alone line: each channel of B at least to_display(k x to_light(A)), within tol.
func _c25_sun(a_img: Image, b_img: Image, tol: float) -> Dictionary:
	var pa := a_img.get_data()
	var pb := b_img.get_data()
	var kt := _keep_tables()
	var bad := 0
	var darkened := 0
	var worst := 0.0
	for i in range(0, pa.size(), 3):
		var any := false
		for c in 3:
			var a: int = pa[i + c]
			var b: int = pb[i + c]
			if b < a:
				any = true
			var short: float = kt[c][a] - float(b)
			worst = maxf(worst, short)
			if short > tol:
				bad += 1
		if any:
			darkened += 1
	return {"bad": bad, "darkened": darkened, "worst": worst, "n": pa.size() / 3}


# The torch's case: A (no figure, torch on), S (no figure, torch hidden), B (figure, torch on),
# T (figure, torch hidden). Each pass on its own, within 2: the sun's, T >= keep(S); the torch's,
# B - T >= keep(A - S), differences in display values. A pixel with a channel of A at 255 is left
# out and counted as clipped. Also the whole-pixel shortfall, B against keep(A), per channel.
func _c25_torch(a_img: Image, s_img: Image, b_img: Image, t_img: Image) -> Dictionary:
	var pa := a_img.get_data()
	var ps := s_img.get_data()
	var pb := b_img.get_data()
	var pt := t_img.get_data()
	var kt := _keep_tables()
	var clipped := 0
	var lit := 0
	var bad_sun := 0
	var bad_torch := 0
	var worst_sun := 0.0
	var worst_torch := 0.0
	var whole := Vector3.ZERO
	var patched_torch := 0
	for i in range(0, pa.size(), 3):
		if pa[i] == 255 or pa[i + 1] == 255 or pa[i + 2] == 255:
			clipped += 1
			continue
		var torch_here := false
		var darker_torch := false
		for c in 3:
			var a: int = pa[i + c]
			var s: int = ps[i + c]
			var b: int = pb[i + c]
			var t: int = pt[i + c]
			var short_s: float = kt[c][s] - float(t)
			worst_sun = maxf(worst_sun, short_s)
			if short_s > 2.0:
				bad_sun += 1
			var add := maxi(a - s, 0)
			if add > 0:
				torch_here = true
			if b - t < add - 2:   # darker than its own pass without the figure, past rounding
				darker_torch = true
			var short_t: float = kt[c][add] - float(b - t)
			worst_torch = maxf(worst_torch, short_t)
			if short_t > 2.0:
				bad_torch += 1
			whole[c] = maxf(whole[c], kt[c][a] - float(b))
		if torch_here:
			lit += 1
			if darker_torch:
				patched_torch += 1
	return {"clipped": clipped, "lit": lit, "bad_sun": bad_sun, "bad_torch": bad_torch, "worst_sun": worst_sun,
		"worst_torch": worst_torch, "whole": whole, "patched_torch": patched_torch, "n": pa.size() / 3}


func _c25_torch_line(t: Dictionary) -> String:
	return "%d of %d pixels lit by the torch, %d of them with the torch's pass darker under the figure by more than 2 in 255; clipped (a channel of A at 255, left out): %d; sun's pass (T against keep(S)): %d channel values short by more than 2, most short %.2f; torch's pass (B - T against keep(A - S)): %d short by more than 2, most short %.2f; whole pixel (B against keep(A)), most short r g b %.2f %.2f %.2f" % [
		t.lit, t.n, t.patched_torch, t.clipped, t.bad_sun, t.worst_sun, t.bad_torch, t.worst_torch, t.whole.x, t.whole.y, t.whole.z]


func step_c25() -> void:
	var m := _measure("criterion_25", "B7 (Criterion 25: never past the shadow tone, in sun and under the torch, production include)")
	var m1 := _measure("criterion_25_fixture_1", "B7 (Criterion 25's fixture (1): the patch without its (1 - s); meant to fail the sun-alone line at s 1 and 0.5)")
	m1.condition = "fixture (1) must fail the sun-alone line (some channel value short by more than 1 in 255) at s 1 and at s 0.5, where the production include passes it (kit version 1: by up to 21.6)"
	var m2 := _measure("criterion_25_fixture_2", "B7 (Criterion 25's fixture (2): the patch applied twice in the dynamic light's call of light(), shadow_keep squared under the figure; meant to fail the torch's pass)")
	m2.condition = "fixture (2) must fail the torch's pass line (B - T short of keep(A - S) by more than 2 in 255) at s 0 under the torch, where the production include passes it"
	var worked := Vector3(_worked_figure(KEEP.x), _worked_figure(KEEP.y), _worked_figure(KEEP.z))
	var whole_line := worked + Vector3.ONE
	m.condition = "the record's Criterion 25, at h 0 (haze_most 0), no ambient light and no emission, the torch casting no shadow; a figure (it only casts, so every pixel is ground) with its skirt at strength 0.7 and its patch at 1.0; shadow_keep %s. Sun alone, at s 1, 0.5 and 0: each channel of B at least to_display(shadow_keep x to_light(A)) within 1 in 255. Under the torch at s 0: the sun's pass, T at least to_display(shadow_keep x to_light(S)), and the torch's pass, B - T at least to_display(shadow_keep x to_light(A - S)), within 2 in 255; a pixel with a channel of A at 255 is reported as clipped, not judged. The whole-pixel shortfall under the torch, B against to_display(shadow_keep x to_light(A)), no more than Decision 7's worked figure for that channel's shadow_keep plus 1: r %.2f, g %.2f, b %.2f (worked %.2f %.2f %.2f; the record: about 5.5 at 0.30)" % [_v3s(KEEP, "%.2f"), whole_line.x, whole_line.y, whole_line.z, worked.x, worked.y, worked.z]
	haze_off()
	RenderingServer.set_default_clear_color(Color(0, 0, 0))
	_sun_look_c()
	_camera(Vector3(0, EYE_H, 3), Vector3(0, 0.3, -6))
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	RenderingServer.global_shader_parameter_set("skirt_on", 1.0)
	var fig := _figure(Vector3(0, 0, -4.0), _skin(0.3), true)
	var torch := _omni(Vector3(1.5, 1.6, -2.5), 1.0, 10.0, TORCH_RGB)
	var fe := _feet(fig.position, 1.0, 0.7)
	_note(m, "the figure's skirt (ADR-0014 Decision 8, from its box %s by %s m projected along the sun): centre %s, axis %.2f %.2f, half along %.2f m, half across %.2f m, strength 0.7; patch 0.6 by 0.5 m, strength 1.0" % [_v3s(fig_box.position, "%.2f"), _v3s(fig_box.size, "%.2f"), _v3s(fe.skirt_c, "%.2f"), fe.skirt_ax.x, fe.skirt_ax.y, fe.skirt_ha, fe.skirt_hc])
	# The conditions the torch line needs, checked before it is judged.
	var env_shader := _shader("env_baked")
	var inc: ShaderInclude = load("res://shaders/env_ground_light.gdshaderinc")
	var cond := {}
	cond["the torch casts no shadow"] = not torch.shadow_enabled
	cond["h is 0 (haze_most set to 0)"] = haze_most_now == 0.0
	cond["no environment (no ambient light) on the world or the camera"] = get_world_3d().environment == null and cam.environment == null
	cond["the ground shader has ambient_light_disabled and writes no EMISSION"] = env_shader.code.contains("ambient_light_disabled") and not env_shader.code.contains("EMISSION") and not inc.code.contains("EMISSION")
	var floor_n := _c25_floor(0.0, "env_baked")
	sun.visible = false
	torch.visible = false
	fig.visible = false
	_set_feet([])
	var dark := await _grab()
	var dark_max := 0
	for v in dark.get_data():
		dark_max = maxi(dark_max, v)
	cond["with the sun and the torch hidden the frame is black (the base pass draws nothing but the torch)"] = dark_max == 0
	sun.visible = true
	floor_n.queue_free()
	await _frame()
	var cl := ""
	var conds_ok := true
	for k in cond:
		cl += "%s: %s; " % [k, "yes" if cond[k] else "NO"]
		conds_ok = conds_ok and cond[k]
	_note(m, "conditions: " + cl + "largest value in the black frame %d" % dark_max)
	# Sun alone: production and fixture (1).
	var sun_ok := true
	var prod_sun := {}
	var fx1_failed := {}
	for shader in ["env_baked", "env_baked_fixture_noshare"]:
		for cs in [["s 1", 1.0], ["s 0.5", 0.5], ["s 0", 0.0]]:
			if shader != "env_baked" and cs[1] == 0.0:
				continue
			var fw := _c25_floor(cs[1], shader)
			torch.visible = false
			fig.visible = false
			_set_feet([])
			var a := await _grab()
			fig.visible = true
			_set_feet([fe])
			var b := await _grab()
			var r := _c25_sun(a, b, 1.0)
			var line := "%s, sun alone, %s: %d of %d pixels darkened by the figure; channel values short of keep(A) by more than 1 in 255: %d; most short %.2f" % [shader, cs[0], r.darkened, r.n, r.bad, r.worst]
			if shader == "env_baked":
				_note(m, line)
				sun_ok = sun_ok and r.bad == 0 and r.darkened > 0
				prod_sun[cs[0]] = r.bad
			else:
				_note(m1, line)
				fx1_failed[cs[0]] = r.bad > 0 and prod_sun[cs[0]] == 0
			fw.queue_free()
			await _frame()
	# Under the torch, s 0: production, fixture (2), and the kit's information fixture.
	var torch_res := {}
	for shader in ["env_baked", "env_baked_fixture_no_torch_patch", "env_baked_fixture_torch_patch_twice"]:
		var fw := _c25_floor(0.0, shader)
		fig.visible = false
		_set_feet([])
		torch.visible = true
		var a := await _grab()
		torch.visible = false
		var s := await _grab()
		fig.visible = true
		_set_feet([fe])
		torch.visible = true
		var b := await _grab()
		torch.visible = false
		var t := await _grab()
		var r := _c25_torch(a, s, b, t)
		torch_res[shader] = r
		var line := "%s, s 0, torch on: %s" % [shader, _c25_torch_line(r)]
		if shader == "env_baked":
			_note(m, line)
		else:
			_note(m2, line + (" (information: the patch left out of the torch's call, which the record leaves to Criterion 16 (b)'s share under the torch)" if shader.ends_with("no_torch_patch") else ""))
		fw.queue_free()
		await _frame()
	var tr: Dictionary = torch_res["env_baked"]
	var whole_ok: bool = tr.whole.x <= whole_line.x and tr.whole.y <= whole_line.y and tr.whole.z <= whole_line.z
	_note(m, "whole-pixel shortfall under the torch against its line (worked figure + 1), r g b: %.2f <= %.2f %s, %.2f <= %.2f %s, %.2f <= %.2f %s" % [
		tr.whole.x, whole_line.x, "yes" if tr.whole.x <= whole_line.x else "NO", tr.whole.y, whole_line.y, "yes" if tr.whole.y <= whole_line.y else "NO", tr.whole.z, whole_line.z, "yes" if tr.whole.z <= whole_line.z else "NO"])
	# Information: the torch case with the sun's shadow off (one pass, light added as light).
	sun.shadow_enabled = false
	var fw2 := _c25_floor(0.0, "env_baked")
	torch.visible = true
	fig.visible = false
	_set_feet([])
	var a2 := await _grab()
	fig.visible = true
	_set_feet([fe])
	var b2 := await _grab()
	var r2 := _c25_sun(a2, b2, 1.0)
	_note(m, "information: s 0, torch on, the sun's shadow OFF (one pass, sun and torch added as light): whole pixel, %d values short of keep(A) by more than 1 in 255; most short %.2f" % [r2.bad, r2.worst])
	fw2.queue_free()
	sun.shadow_enabled = true
	# Verdicts.
	if not conds_ok:
		m.verdict = "NOT RUN"
		m.reason = "a condition the torch line needs did not hold (see conditions); the figures above are not judged"
	else:
		_verdict(m, sun_ok and tr.bad_sun == 0 and tr.bad_torch == 0 and whole_ok)
		if m.verdict == "FAIL":
			var why := []
			if not sun_ok:
				why.append("a sun-alone case")
			if tr.bad_sun > 0:
				why.append("the sun's pass under the torch")
			if tr.bad_torch > 0:
				why.append("the torch's pass")
			if not whole_ok:
				why.append("the whole-pixel shortfall is over its line: Decision 7's explanation would be incomplete")
			m.reason = "failed: " + ", ".join(why)
	_note(m1, "meant to fail: the sun-alone line at s 1 and at s 0.5. Failed where production passes: s 1 %s, s 0.5 %s" % ["yes" if fx1_failed.get("s 1", false) else "NO", "yes" if fx1_failed.get("s 0.5", false) else "NO"])
	_verdict(m1, fx1_failed.get("s 1", false) and fx1_failed.get("s 0.5", false))
	var fx2: Dictionary = torch_res["env_baked_fixture_torch_patch_twice"]
	var fno: Dictionary = torch_res["env_baked_fixture_no_torch_patch"]
	var f2_failed: bool = fx2.bad_torch > 0 and tr.bad_torch == 0
	_note(m2, "meant to fail: the torch's pass line. Failed where production passes: %s (%d values short by more than 2, most short %.2f). Information: with the patch left out of the torch's call the line cannot fail (it is a lower bound and that fault only brightens the pass); pixels with the torch's pass darker under the figure by more than 2 in 255: production %d, patch left out %d" % [
		"yes" if f2_failed else "NO", fx2.bad_torch, fx2.worst_torch, tr.patched_torch, fno.patched_torch])
	_verdict(m2, f2_failed)
	_finish()
