# PROTOTYPE - NOT FOR PRODUCTION
# Soft-shadow spike for The Folded Kingdom. How wide and soft can a mover's shadow be made on a
# grounded surface (ADR-0002 Decision 7), and what is drawn under a mover where the sun does
# not reach? main.gd builds each scene in code, takes its pictures, prints its measures as plain
# lines and quits. Arguments after `--`: --scene <name> [--shots <dir>] [scene options].
extends Node3D

const SUN_UP_DEG := 50.0
const EYE_H := 1.7
const SETTLE := 3
const KEEP := Vector3(0.30, 0.32, 0.36)
const QNAMES := ["hard", "soft_very_low", "soft_low", "soft_medium", "soft_high", "soft_ultra"]

var opt := {}
var shot_dir := ""
var sun: DirectionalLight3D
var cam: Camera3D
var ground_mat: ShaderMaterial
var tile_flat: ImageTexture
var tile_noise: ImageTexture
var feet_image: Image
var feet_tex: ImageTexture
var movers: Array = []
var light_dir := Vector3.DOWN


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var i := 0
	while i < a.size():
		if a[i].begins_with("--"):
			if i + 1 < a.size() and not a[i + 1].begins_with("--"):
				opt[a[i].substr(2)] = a[i + 1]
				i += 2
				continue
			opt[a[i].substr(2)] = "1"
		i += 1
	shot_dir = opt.get("shots", "")
	print("renderer: ", RenderingServer.get_current_rendering_method(), " on ", RenderingServer.get_video_adapter_name())

	feet_image = Image.create(16, 2, false, Image.FORMAT_RGBAF)
	feet_tex = ImageTexture.create_from_image(feet_image)
	RenderingServer.global_shader_parameter_add("haze_colour", RenderingServer.GLOBAL_VAR_TYPE_VEC3, Vector3(0.62, 0.66, 0.70))
	RenderingServer.global_shader_parameter_add("haze_far", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 1.0e6)
	RenderingServer.global_shader_parameter_add("mover_feet", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, feet_tex)
	RenderingServer.global_shader_parameter_add("mover_count", RenderingServer.GLOBAL_VAR_TYPE_INT, 0)
	RenderingServer.global_shader_parameter_add("patch_on", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	RenderingServer.global_shader_parameter_add("patch_reach_h", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.5)

	tile_flat = _tile(true)
	tile_noise = _tile(false)
	ground_mat = ShaderMaterial.new()
	ground_mat.shader = load("res://shaders/spatial_env_grounded.gdshader")
	ground_mat.set_shader_parameter("tile_tex", tile_flat)
	ground_mat.set_shader_parameter("shadow_keep", KEEP)

	if opt.has("start-size"):
		RenderingServer.directional_shadow_atlas_set_size(int(opt["start-size"]), true)

	cam = Camera3D.new()
	add_child(cam)
	cam.make_current()
	_make_sun(float(opt.get("azimuth", "0")))

	match opt.get("scene", "s1"):
		"s1": await _run_s1()
		"s2": await _run_s2()
		"s3": await _run_s3()
		"s5": await _run_s5()
		"s6": await _run_s6()
		"s8": await _run_s8()
		"arrays": await _run_arrays()
	get_tree().quit()


# ------------------------------------------------------------------ settings
# A setting is "size:quality:reach:blur:angle:bias:normal_bias:mode", any tail left out.
func _parse_cfg(s: String) -> Dictionary:
	var p := s.split(":")
	var c := {"size": 4096, "q": 2, "reach": 40.0, "blur": 1.0, "angle": 0.0, "bias": 0.1, "nbias": 1.0, "mode": "o"}
	var keys := ["size", "q", "reach", "blur", "angle", "bias", "nbias", "mode"]
	for k in mini(p.size(), keys.size()):
		if p[k] == "":
			continue
		if keys[k] == "mode":
			c["mode"] = p[k]
		elif keys[k] in ["size", "q"]:
			c[keys[k]] = int(p[k])
		else:
			c[keys[k]] = float(p[k])
	return c


func _cfg_name(c: Dictionary) -> String:
	return "%d %s reach%d blur%.1f ang%.1f bias%.2f nb%.1f %s" % [c.size, QNAMES[c.q], int(c.reach), c.blur, c.angle, c.bias, c.nbias, "1split" if c.mode == "o" else "2splits"]


func _apply(c: Dictionary) -> void:
	if not opt.has("no-runtime-size"):
		RenderingServer.directional_shadow_atlas_set_size(c.size, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(c.q)
	sun.directional_shadow_max_distance = c.reach
	sun.shadow_blur = c.blur
	sun.light_angular_distance = c.angle
	sun.shadow_bias = c.bias
	sun.shadow_normal_bias = c.nbias
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if c.mode == "o" else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS


func _make_sun(azimuth_deg: float) -> void:
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)
	var el := deg_to_rad(SUN_UP_DEG)
	var az := deg_to_rad(azimuth_deg)
	var to_sun := Vector3(cos(el) * cos(az), sin(el), -cos(el) * sin(az))
	sun.look_at_from_position(to_sun * 50.0, Vector3.ZERO)
	light_dir = -to_sun


# ------------------------------------------------------------------ S1: edge widths
# A plate that casts but is not drawn, 1 m up, long along the view; its shadow's left edge on
# the ground runs along x = 0 straight away from the eye. Lit at x < 0, shadow at x > 0.
func _edge_world(flat := true) -> void:
	ground_mat.set_shader_parameter("tile_tex", tile_flat if flat else tile_noise)
	_mi(_sheet(Vector3(-70, 0, 20), Vector3(140, 0, 0), Vector3(0, 0, -140), Vector3.UP, func(_p): return 1.0, 2.0), ground_mat)
	var lift := float(opt.get("lift", "1.0"))
	# The plate's edge (along z) lands on the ground shifted along x by this much.
	var off := lift / tan(deg_to_rad(SUN_UP_DEG)) * cos(deg_to_rad(float(opt.get("azimuth", "0"))))
	var plate := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(12, 0.05, 70)
	plate.mesh = bm
	plate.position = Vector3(off + 6.0, lift, -30)
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(plate)
	cam.look_at_from_position(Vector3(0, EYE_H, 0), Vector3(0, 0, -8))


func _run_s1() -> void:
	_edge_world()
	var cfgs: Array = []
	if opt.has("list"):
		for s in opt["list"].split(","):
			cfgs.append(_parse_cfg(s))
	else:
		for reach in [40, 20]:
			for size in [4096, 2048, 1024, 512, 256]:
				for q in 6:
					cfgs.append(_parse_cfg("%d:%d:%d" % [size, q, reach]))
	# The lit level: every light value the flat ground can have is the same.
	sun.shadow_enabled = false
	var off := await _shot("s1_off")
	var l0 := _lum(off.get_pixelv(_px(Vector3(-2, 0, -5))))
	sun.shadow_enabled = true
	print("lit level %.4f (5 m) %.4f (15 m)" % [l0, _lum(off.get_pixelv(_px(Vector3(-2, 0, -15))))])
	var n := 0
	for c in cfgs:
		_apply(c)
		var im := await _shot("s1_%02d" % n)
		var line := "S1 | %s" % _cfg_name(c)
		for d in [5.0, 15.0]:
			var e := _edge(im, d, l0)
			line += " | %dm: %.1f cm = %.2f px across (%.2f px along the view), x50 %+.1f cm, full %.3f" % [int(d), e.w_cm, e.w_px, e.w_px_depth, e.x50 * 100.0, e.full]
		print(line)
		n += 1


# Distance between the 10% and 90% points of the shadow's full depth, across the edge at
# x = 0, at ground distance d (rows around that point, averaged). Full depth is read inside.
func _edge(im: Image, d: float, l0: float, xg := 0.0) -> Dictionary:
	var lin := _lum(im.get_pixelv(_px(Vector3(xg + 4.0, 0, -d))))
	var full := (l0 - lin) / l0
	var centre := _px(Vector3(xg, 0, -d))
	var c0 := int(_pxf(Vector3(xg - 3.0, 0, -d)).x)
	var c1 := int(_pxf(Vector3(xg + 3.5, 0, -d)).x)
	var ws := 0.0
	var x50s := 0.0
	var cnt := 0
	for r in range(centre.y - 2, centre.y + 3):
		var prev := 0.0
		var cross := {}
		for col in range(maxi(c0, 0), mini(c1, im.get_width() - 1)):
			var dep := (l0 - _lum(im.get_pixel(col, r))) / (l0 - lin)
			for t in [0.1, 0.5, 0.9]:
				if not cross.has(t) and dep >= t and col > c0:
					cross[t] = float(col - 1) + (t - prev) / maxf(dep - prev, 1e-6)
			prev = dep
		if cross.size() < 3:
			continue
		var x10 := _ground(Vector2(cross[0.1] + 0.5, r + 0.5)).x
		var x90 := _ground(Vector2(cross[0.9] + 0.5, r + 0.5)).x
		ws += absf(x90 - x10)
		x50s += _ground(Vector2(cross[0.5] + 0.5, r + 0.5)).x
		cnt += 1
	var w := ws / maxf(cnt, 1)
	var lat := _ppc_lat(Vector3(xg, 0, -d))
	var dep := _ppc_depth(Vector3(xg, 0, -d))
	return {"w_cm": w * 100.0, "w_px": w * 100.0 * lat, "w_px_depth": w * 100.0 * dep, "x50": x50s / maxf(cnt, 1), "full": full, "rows": cnt, "ppc": lat}


func _ppc_lat(p: Vector3) -> float:
	return absf(cam.unproject_position(p + Vector3(0.05, 0, 0)).x - cam.unproject_position(p - Vector3(0.05, 0, 0)).x) / 10.0


func _ppc_depth(p: Vector3) -> float:
	return absf(cam.unproject_position(p + Vector3(0, 0, 0.05)).y - cam.unproject_position(p - Vector3(0, 0, 0.05)).y) / 10.0


# ------------------------------------------------------------------ S2: steadiness
func _run_s2() -> void:
	var c := _parse_cfg(opt.get("cfg", "4096:2:40"))
	_apply(c)
	print("S2 setting: ", _cfg_name(c))
	_edge_world()
	var group := Node3D.new()
	add_child(group)
	# Kept clear of the rows where the plate's edge is measured (5 m and 15 m away).
	var fig := _figure(group, Vector3(-5.0, 0, -7.2), 0.0, true)
	var quad := _quadruped(group, Vector3(-4.6, 0, -11.0), 0.0, true)
	var spear := _spear(group, Vector3(-3.0, 0, -8.6), true)
	var probe_names := {"figure body": fig.get_node("p_body"), "figure raised arm (mid)": fig.get_node("p_arm_mid"), "figure arm tip": fig.get_node("p_arm_tip"), "spear (mid)": spear.get_node("p_mid")}
	for k in 4:
		probe_names["beast leg %d" % k] = quad.get_node("p_leg%d" % k)
	var base_cam := cam.global_transform
	await RenderingServer.frame_post_draw
	for pn in probe_names:
		var gp: Vector3 = _on_ground(probe_names[pn].global_position)
		print("S2 probe %s at %s, its shadow at %s, pixel %s" % [pn, probe_names[pn].global_position, gp, _px(gp)])

	sun.shadow_enabled = false
	var off := await _shot("s2_off")
	var l0 := _lum(off.get_pixelv(_px(Vector3(-2, 0, -5))))
	sun.shadow_enabled = true

	for phase in ["caster moves 1 cm a frame", "eye slides 1 cm a frame", "eye turns 0.1 degree a frame"]:
		var series := {}
		group.position = Vector3.ZERO
		var plate_base: MeshInstance3D = null
		for ch in get_children():
			if ch is MeshInstance3D and ch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY and ch.mesh is BoxMesh:
				plate_base = ch
		var plate_x0 := plate_base.position.x
		for f in 120:
			cam.global_transform = base_cam
			plate_base.position.x = plate_x0
			if phase.begins_with("caster"):
				group.position.x = f * 0.01
				plate_base.position.x = plate_x0 + f * 0.01
			elif phase.begins_with("eye slides"):
				cam.global_transform = base_cam.translated(Vector3(f * 0.01, 0, 0))
			else:
				cam.global_transform = Transform3D(base_cam.basis.rotated(Vector3.UP, deg_to_rad(0.1 * f)), base_cam.origin)
			var im := await _shot("s2_%s_%03d" % [phase.substr(0, 5), f], f % 60 == 0)
			var edge_shift := f * 0.01 if phase.begins_with("caster") else 0.0
			for d in [5.0, 15.0]:
				var e := _edge(im, d, l0, edge_shift)
				_push(series, "edge50 %dm" % int(d), e.x50)
				_push(series, "ppc %dm" % int(d), e.ppc)
				_push(series, "width %dm" % int(d), e.w_cm)
			var full_ref := (l0 - _lum(im.get_pixelv(_px(Vector3(4.0 + edge_shift, 0, -5))))) / l0
			_push(series, "plate middle depth", full_ref)
			for pn in probe_names:
				var g := _on_ground(probe_names[pn].global_position)
				_push(series, pn, _depth_max(im, g, l0, full_ref))
		print("S2 ---- %s ---- %s" % [phase, _cfg_name(c)])
		for d in [5, 15]:
			var ys: Array = series["edge50 %dm" % d]
			var fit := _line_fit(ys)
			var ppc: float = series["ppc %dm" % d][0]
			var ws: Array = series["width %dm" % d]
			print("S2 %s | edge middle at %dm: slope %.3f cm/frame, strays from straight fit max %.2f cm = %.2f px, rms %.2f cm = %.2f px, steps between frames max %.2f cm; width %.1f..%.1f cm" % [phase, d, fit.slope * 100.0, fit.max * 100.0, fit.max * 100.0 * ppc, fit.rms * 100.0, fit.rms * 100.0 * ppc, fit.step * 100.0, _min(ws), _max(ws)])
		for k in series:
			if k.begins_with("edge") or k.begins_with("ppc") or k.begins_with("width"):
				continue
			var v: Array = series[k]
			var low := 0
			for x in v:
				if x < 0.15:
					low += 1
			print("S2 %s | depth under %s: min %.3f mean %.3f max %.3f spread %.3f, sd %.3f, largest frame-to-frame jump %.3f, frames under 0.15: %d of 120" % [phase, k, _min(v), _mean(v), _max(v), _max(v) - _min(v), _sd(v), _jump(v), low])


func _push(d: Dictionary, k: String, v: float) -> void:
	if not d.has(k):
		d[k] = []
	d[k].append(v)


func _line_fit(ys: Array) -> Dictionary:
	var n := float(ys.size())
	var sx := 0.0
	var sy := 0.0
	var sxx := 0.0
	var sxy := 0.0
	for i in ys.size():
		sx += i
		sy += ys[i]
		sxx += i * i
		sxy += i * ys[i]
	var slope := (n * sxy - sx * sy) / (n * sxx - sx * sx)
	var icpt := (sy - slope * sx) / n
	var mx := 0.0
	var ss := 0.0
	var step := 0.0
	for i in ys.size():
		var r: float = ys[i] - (icpt + slope * i)
		mx = maxf(mx, absf(r))
		ss += r * r
		if i > 0:
			step = maxf(step, absf(ys[i] - ys[i - 1]))
	return {"slope": slope, "max": mx, "rms": sqrt(ss / n), "step": step}


func _min(v: Array) -> float:
	var m := 1e9
	for x in v: m = minf(m, x)
	return m


func _max(v: Array) -> float:
	var m := -1e9
	for x in v: m = maxf(m, x)
	return m


func _mean(v: Array) -> float:
	var s := 0.0
	for x in v: s += x
	return s / maxf(v.size(), 1)


func _sd(v: Array) -> float:
	var m := _mean(v)
	var s := 0.0
	for x in v: s += (x - m) * (x - m)
	return sqrt(s / maxf(v.size(), 1))


func _jump(v: Array) -> float:
	var j := 0.0
	for i in range(1, v.size()): j = maxf(j, absf(v[i] - v[i - 1]))
	return j


# The deepest shadow within 2 px of where a point's shadow falls, as a share of the full depth.
func _depth_max(im: Image, g: Vector3, l0: float, full: float) -> float:
	var p := _px(g)
	var best := 0.0
	for y in range(p.y - 2, p.y + 3):
		for x in range(p.x - 2, p.x + 3):
			if x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height():
				continue
			best = maxf(best, (l0 - _lum(im.get_pixel(x, y))) / l0 / maxf(full, 1e-4))
	return best


func _on_ground(p: Vector3) -> Vector3:
	return p + light_dir * (p.y / -light_dir.y)


# ------------------------------------------------------------------ S3: pictures
func _caster_set(parent: Node, shadows_only := false) -> Dictionary:
	var fig := _figure(parent, Vector3(0.0, 0, -5.0), 0.0, shadows_only)
	var quad := _quadruped(parent, Vector3(2.3, 0, -5.6), 20.0, shadows_only)
	var spear := _spear(parent, Vector3(-1.4, 0, -4.4), shadows_only)
	return {"fig": fig, "quad": quad, "spear": spear}


func _run_s3() -> void:
	ground_mat.set_shader_parameter("tile_tex", tile_noise)
	_mi(_sheet(Vector3(-40, 0, 10), Vector3(80, 0, 0), Vector3(0, 0, -80), Vector3.UP, func(_p): return 1.0, 2.0, 0.5), ground_mat)
	_caster_set(self)
	cam.look_at_from_position(Vector3(-0.4, 3.6, -1.2), Vector3(0.3, 0.1, -4.4))
	var labels: PackedStringArray = opt.get("labels", "").split(",")
	var crops: Array = []
	var n := 0
	for s in opt.get("list", "4096:2:40").split(","):
		var c := _parse_cfg(s)
		_apply(c)
		var im := await _shot("s3_%d" % n, true)
		crops.append(im)
		print("S3 picture %d: %s" % [n, _cfg_name(c)])
		n += 1
	if opt.has("row"):
		await _compose(crops, labels, "s3_row", Rect2i(230, 150, 460, 240))


# Lays crops of several pictures side by side with a label over each, and takes the picture.
func _compose(images: Array, labels: PackedStringArray, shot_name: String, crop: Rect2i) -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.1, 0.1)
	bg.size = Vector2(960, 540)
	layer.add_child(bg)
	var cols := 3 if images.size() > 4 else images.size()
	var rows := int(ceil(images.size() / float(cols)))
	var cw := 960.0 / cols
	var ch := 540.0 / rows
	var scale := minf((cw - 4) / crop.size.x, (ch - 4) / crop.size.y)
	for i in images.size():
		var im: Image = images[i].get_region(crop)
		var tr := TextureRect.new()
		tr.texture = ImageTexture.create_from_image(im)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.size = Vector2(crop.size) * scale
		tr.position = Vector2((i % cols) * cw + (cw - tr.size.x) / 2.0, (i / cols) * ch + (ch - tr.size.y) / 2.0)
		layer.add_child(tr)
		var lb := Label.new()
		lb.text = labels[i] if i < labels.size() else str(i)
		lb.position = tr.position + Vector2(6, 4)
		lb.add_theme_font_size_override("font_size", 18)
		lb.add_theme_color_override("font_color", Color(1, 1, 1))
		lb.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		lb.add_theme_constant_override("outline_size", 5)
		layer.add_child(lb)
	await _shot(shot_name, true)
	layer.queue_free()
	await RenderingServer.frame_post_draw


# ------------------------------------------------------------------ S5: the patch in shade
func _run_arrays() -> void:
	# Does a global shader value take an array?
	var ok := true
	var err := ""
	var types := RenderingServer.GLOBAL_VAR_TYPE_MAX
	print("ARRAY global variable types the server offers: ", types, " (VEC4 is ", RenderingServer.GLOBAL_VAR_TYPE_VEC4, ")")
	var arr := PackedVector4Array()
	for k in 16:
		arr.append(Vector4(0.5 if k == 3 else 0.0, 0, 0, 0))
	RenderingServer.global_shader_parameter_add("feet_probe", RenderingServer.GLOBAL_VAR_TYPE_VEC4, arr)
	print("ARRAY value read back: ", RenderingServer.global_shader_parameter_get("feet_probe"))
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(4, 4)
	q.mesh = qm
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/spatial_fx_array_probe.gdshader")
	q.material_override = m
	q.position = Vector3(0, 0, -1)
	cam.add_child(q)
	var im := await _shot("arrays")
	print("ARRAY probe pixel (red 0.5 would mean feet_probe[3].x arrived): ", im.get_pixel(480, 270))


func _set_feet(list: Array) -> void:
	# list of {feet: Vector3, along: float, across: float, facing: float (deg), strength: float}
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


func _sun_share_split(p: Vector3) -> float:
	# Sun (s = 1) for x < -0.5, shade (s = 0) for x > 0.5, a fade between.
	return clampf(0.5 - p.x, 0.0, 1.0)


func _run_s5() -> void:
	_apply(_parse_cfg(opt.get("cfg", "4096:2:40")))
	ground_mat.set_shader_parameter("tile_tex", tile_noise)
	# Baked light is lower where the bake found no sun, as it would be.
	var baked := func(p: Vector3) -> float: return 0.3 * (0.55 + 0.45 * _sun_share_split(p))
	_mi(_sheet(Vector3(-12, 0, 6), Vector3(24, 0, 0), Vector3(0, 0, -24), Vector3.UP, _sun_share_split, 0.5, 0.3, baked), ground_mat)
	# A stair in shade (s = 0), rising away from the eye: five steps of 0.18 m by 0.35 m.
	var sx := 3.4
	var sz := -3.2
	for k in 6:
		var y := 0.18 * k
		var z0 := sz - 0.35 * k
		if k > 0:
			_mi(_sheet(Vector3(sx, y - 0.18, z0), Vector3(2.0, 0, 0), Vector3(0, 0.18, 0), Vector3(0, 0, 1), func(_p): return 0.0, 0.09, 0.12), ground_mat)
		_mi(_sheet(Vector3(sx, y, z0), Vector3(2.0, 0, 0), Vector3(0, 0, -0.35 if k < 5 else -3.0), Vector3.UP, func(_p): return 0.0, 0.0875 if k < 5 else 0.25, 0.165), ground_mat)
	var in_sun := _figure(self, Vector3(-2.4, 0, -4.5), 0.0)
	var in_shade := _figure(self, Vector3(1.4, 0, -4.0), 0.0)
	var on_stair := _figure(self, Vector3(sx + 1.0, 0.36, sz - 0.35 * 2 - 0.175), 0.0)
	var beast := _quadruped(self, Vector3(1.7, 0, -7.6), 20.0)
	var feet := []
	for f in [in_sun, in_shade, on_stair]:
		feet.append({"feet": f.position, "along": 0.6, "across": 0.5, "facing": 0.0, "strength": 0.85})
	feet.append({"feet": beast.position, "along": 1.1, "across": 0.6, "facing": 20.0, "strength": 0.85})
	_set_feet(feet)
	cam.look_at_from_position(Vector3(0.6, 3.2, 2.2), Vector3(1.4, 0.2, -5.0))
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	var no_patch := await _shot("s5_no_patch", true)
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	var with_patch := await _shot("s5_patch", true)
	# Where did the patch change the picture? Count on the sun side (x < -0.5) and the rest.
	var sun_px := 0
	var shade_px := 0
	var maxsun := 0.0
	for y in 540:
		for x in 960:
			var dv := absf(_lum(no_patch.get_pixel(x, y)) - _lum(with_patch.get_pixel(x, y)))
			if dv <= 0.5 / 255.0:
				continue
			var g := _ground(Vector2(x + 0.5, y + 0.5))
			if g.x < -0.5:
				sun_px += 1
				maxsun = maxf(maxsun, dv)
			else:
				shade_px += 1
	print("S5 the patch changes %d pixels where s < 1 and %d where s = 1 (largest change there %.1f in 255)" % [shade_px, sun_px, maxsun * 255.0])
	for f in [["figure in shade", in_shade.position], ["figure in sun", in_sun.position]]:
		for dz in [0.15, 0.3, 0.45, 0.6]:
			var k := _keep_px(no_patch, with_patch, f[1] + Vector3(0, 0, dz))
			print("S5 %s, %.2f m in front of the feet: keeps %.3f %.3f %.3f of its light (light measure)" % [f[0], dz, k.x, k.y, k.z])
	# The stair figure hides the steps behind it: measure the stair with it hidden (the patch
	# does not depend on the figure being drawn).
	on_stair.visible = false
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	no_patch = await _shot("s5_stair_measure_off")
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	with_patch = await _shot("s5_stair_measure_on")
	on_stair.visible = true
	for k in [-2, -1, 1, 2]:
		var step: int = 2 + k
		var top := Vector3(on_stair.position.x, 0.18 * step, sz - 0.35 * step - 0.175)
		var kk := _keep_px(no_patch, with_patch, top)
		print("S5 stair step %+d from the feet (height %+.2f m, %.2f m along the ground from the feet): keeps %.3f (green)" % [k, 0.18 * k, absf(0.35 * k), kk.y])
	var kk0 := _keep_px(no_patch, with_patch, on_stair.position + Vector3(0.0, 0, 0.15))
	print("S5 stair, the feet's own step, 0.15 m in front of the feet: keeps %.3f (green)" % kk0.y)
	cam.look_at_from_position(Vector3(sx - 0.9, 2.2, -0.6), Vector3(sx + 1.0, 0.3, -4.2))
	await _shot("s5_stair_patch", true)
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	await _shot("s5_stair_no_patch", true)
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	print("S5 shader cost: a loop of up to 16 movers, 2 texelFetch reads each: 32 reads a pixel at 16 movers, %d at the %d movers here" % [2 * feet.size(), feet.size()])


func _keep_px(off: Image, on: Image, p: Vector3) -> Vector3:
	var q := _px(p)
	var a := off.get_pixelv(q)
	var b := on.get_pixelv(q)
	return Vector3(_lin(b.r) / _lin(a.r), _lin(b.g) / _lin(a.g), _lin(b.b) / _lin(a.b))


# ------------------------------------------------------------------ S6: Decision 7 beside the soft setting
func _run_s6() -> void:
	var c := _parse_cfg(opt.get("cfg", "4096:2:40"))
	_apply(c)
	print("S6 setting: ", _cfg_name(c))
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	# (a) a mover on an upper floor; the floor below has s = 0.
	var lower := _mi(_sheet(Vector3(-10, 0, 4), Vector3(20, 0, 0), Vector3(0, 0, -20), Vector3.UP, func(_p): return 0.0, 1.0), ground_mat)
	var upper := _mi(_sheet(Vector3(-3, 3, -2), Vector3(6, 0, 0), Vector3(0, 0, -6), Vector3.UP, func(_p): return 1.0, 0.5), ground_mat)
	upper.visible = false
	var up_fig := _figure(self, Vector3(0, 3, -5), 0.0, true)
	_set_feet([{"feet": up_fig.position, "along": 0.42, "across": 0.32, "facing": 0.0, "strength": 0.85}])
	cam.look_at_from_position(Vector3(0, EYE_H, 2.0), Vector3(-1.5, 0, -6))
	for patch in [0.0, 1.0]:
		RenderingServer.global_shader_parameter_set("patch_on", patch)
		_casts(up_fig, false)
		var a := await _shot("s6a_off")
		_casts(up_fig, true)
		var b := await _shot("s6a_on")
		print("S6 (a) mover on the upper floor, floor below with s 0, patch %s: %s" % ["on" if patch > 0 else "off", _changed(a, b)])
	lower.queue_free()
	upper.queue_free()
	up_fig.queue_free()
	await RenderingServer.frame_post_draw
	# (b) ground in full baked shade.
	var shade := _mi(_sheet(Vector3(-10, 0, 4), Vector3(20, 0, 0), Vector3(0, 0, -20), Vector3.UP, func(_p): return 0.0, 1.0), ground_mat)
	var fig := _figure(self, Vector3(0, 0, -4), 0.0, true)
	_set_feet([{"feet": fig.position, "along": 0.42, "across": 0.32, "facing": 0.0, "strength": 0.85}])
	for patch in [0.0, 1.0]:
		RenderingServer.global_shader_parameter_set("patch_on", patch)
		_casts(fig, false)
		var a := await _shot("s6b_off")
		_casts(fig, true)
		var b := await _shot("s6b_on")
		print("S6 (b) mover's sun shadow on ground with s 0, patch %s: casting against not casting %s" % ["on" if patch > 0 else "off", _changed(a, b)])
	shade.queue_free()
	await RenderingServer.frame_post_draw
	# (c) open ground at the eye's feet: depth under the body, the arm, the legs.
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	var open := _mi(_sheet(Vector3(-20, 0, 10), Vector3(40, 0, 0), Vector3(0, 0, -60), Vector3.UP, func(_p): return 1.0, 2.0), ground_mat)
	fig.position = Vector3(0.8, 0, -2.5)
	cam.look_at_from_position(Vector3(0, EYE_H, 0), Vector3(-0.4, 0, -3.0))
	_casts(fig, false)
	var off := await _shot("s6c_off")
	_casts(fig, true)
	var on := await _shot("s6c_on", true)
	for pn in ["p_body", "p_head", "p_arm_mid", "p_arm_tip", "p_leg"]:
		var g := _on_ground(fig.get_node(pn).global_position)
		var k := _keep_at(off, on, g)
		print("S6 (c) under %s, %.1f m from the eye: keeps %.3f %.3f %.3f of the light (shadow_keep %.2f %.2f %.2f; within 0.02: %s)" % [pn.substr(2), g.distance_to(cam.global_position), k.x, k.y, k.z, KEEP.x, KEEP.y, KEEP.z, "yes" if absf(k.x - KEEP.x) <= 0.02 and absf(k.y - KEEP.y) <= 0.02 and absf(k.z - KEEP.z) <= 0.02 else "no"])
	# (d) fades with the haze: the figure at 8, 20 and 38 m, haze_far 60.
	RenderingServer.global_shader_parameter_set("haze_far", 60.0)
	cam.look_at_from_position(Vector3(0, EYE_H, 0), Vector3(0, 0, -15))
	for dist in [8.0, 20.0, 30.0, 38.0]:
		fig.position = Vector3(1.0, 0, -dist)
		_casts(fig, false)
		var a2 := await _shot("s6d_off")
		_casts(fig, true)
		var b2 := await _shot("s6d_on")
		var g := _on_ground(fig.get_node("p_body").global_position)
		var k := _keep_at(a2, b2, g)
		print("S6 (d) haze_far 60, body's shadow %.0f m away: keeps %.3f (green), %.3f with no haze would be shadow_keep" % [g.distance_to(cam.global_position), k.y, KEEP.y])
	RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)


# The share of light kept (in light measure, per channel) at the darkest pixel near g.
func _keep_at(off: Image, on: Image, g: Vector3) -> Vector3:
	var p := _px(g)
	var best := Vector3.ONE
	var bl := 2.0
	for y in range(p.y - 2, p.y + 3):
		for x in range(p.x - 2, p.x + 3):
			var a := off.get_pixel(x, y)
			var b := on.get_pixel(x, y)
			var k := Vector3(_lin(b.r) / _lin(a.r), _lin(b.g) / _lin(a.g), _lin(b.b) / _lin(a.b))
			if k.y < bl:
				bl = k.y
				best = k
	return best


func _changed(a: Image, b: Image) -> String:
	var n := 0
	var mx := 0.0
	for y in a.get_height():
		for x in a.get_width():
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			var dv := maxf(absf(p.r - q.r), maxf(absf(p.g - q.g), absf(p.b - q.b)))
			if dv > 0.0:
				n += 1
				mx = maxf(mx, dv)
	return "%d pixels changed, largest change %.1f in 255" % [n, mx * 255.0]


# ------------------------------------------------------------------ S8: reach
func _run_s8() -> void:
	var c := _parse_cfg(opt.get("cfg", "4096:2:40"))
	_apply(c)
	ground_mat.set_shader_parameter("tile_tex", tile_flat)
	_mi(_sheet(Vector3(-30, 0, 10), Vector3(60, 0, 0), Vector3(0, 0, -80), Vector3.UP, func(_p): return 1.0, 2.0), ground_mat)
	# Turned side-on to the sun (from +x), so their shadows lie across the view, not along it.
	var fig := _figure(self, Vector3(1.0, 0, -10), 90.0, true)
	var quad := _quadruped(self, Vector3(3.0, 0, -10), 90.0, true)
	cam.look_at_from_position(Vector3(0, EYE_H, 0), Vector3(0, 0, -25))
	sun.shadow_enabled = false
	var off := await _shot("s8_off")
	sun.shadow_enabled = true
	var l0 := _lum(off.get_pixelv(_px(Vector3(-2, 0, -20))))
	for dist in [10.0, 20.0, 25.0, 30.0, 33.0, 35.0, 37.0, 39.0, 41.0]:
		fig.position = Vector3(1.0, 0, -dist)
		quad.position = Vector3(3.5, 0, -dist)
		var im := await _shot("s8_%d" % int(dist), dist == 35.0)
		# The deepest shadow and the count of pixels darkened by 5% or more, in a box around where
		# each caster's shadow lies (sun from +x: the shadow runs 1.5 m toward -x from the feet).
		var line := ""
		for who in [[fig, 1.5], [quad, 0.85]]:
			var c0 := _px(who[0].position + Vector3(0.3, 0, 0))
			var c1 := _px(who[0].position - Vector3(who[1] + 0.3, 0, 0))
			var deep := 0.0
			var cnt := 0
			for y in range(mini(c0.y, c1.y) - 6, maxi(c0.y, c1.y) + 7):
				for x in range(mini(c0.x, c1.x) - 3, maxi(c0.x, c1.x) + 4):
					if x < 0 or y < 0 or x >= 960 or y >= 540:
						continue
					var dd := (l0 - _lum(im.get_pixel(x, y))) / l0
					deep = maxf(deep, dd)
					if dd > 0.05:
						cnt += 1
			line += " | %s: deepest %.3f, %d px darkened 5%%+" % ["figure" if who[0] == fig else "beast", deep, cnt]
		print("S8 %s | casters at %.0f m%s" % [_cfg_name(c), dist, line])


# ------------------------------------------------------------------ casters
func _part(parent: Node3D, mesh: Mesh, at: Vector3, rot_deg := Vector3.ZERO, shadows_only := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = at
	m.rotation_degrees = rot_deg
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/spatial_char_mover.gdshader")
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if shadows_only else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(m)
	return m


func _box(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = s
	return b


func _cap(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	return c


func _marker(parent: Node3D, n: String, at: Vector3) -> void:
	var m := Node3D.new()
	m.name = n
	m.position = at
	parent.add_child(m)


# A standing figure 1.8 m tall of boxes and capsules, its right arm raised up and out (+x).
func _figure(parent: Node, at: Vector3, yaw: float, shadows_only := false) -> Node3D:
	var f := Node3D.new()
	f.position = at
	f.rotation_degrees.y = yaw
	parent.add_child(f)
	_part(f, _box(Vector3(0.14, 0.86, 0.16)), Vector3(-0.1, 0.43, 0), Vector3.ZERO, shadows_only)
	_part(f, _box(Vector3(0.14, 0.86, 0.16)), Vector3(0.1, 0.43, 0), Vector3.ZERO, shadows_only)
	_part(f, _box(Vector3(0.42, 0.62, 0.24)), Vector3(0, 1.17, 0), Vector3.ZERO, shadows_only)
	_part(f, _cap(0.11, 0.3), Vector3(0, 1.65, 0), Vector3.ZERO, shadows_only)
	_part(f, _cap(0.055, 0.68), Vector3(-0.28, 1.12, 0), Vector3(0, 0, -6), shadows_only)
	_part(f, _cap(0.055, 0.68), Vector3(0.38, 1.72, 0), Vector3(0, 0, -25), shadows_only)
	_marker(f, "p_body", Vector3(0, 1.17, 0))
	_marker(f, "p_head", Vector3(0, 1.65, 0))
	_marker(f, "p_arm_mid", Vector3(0.38, 1.72, 0))
	_marker(f, "p_arm_tip", Vector3(0.50, 1.99, 0))
	_marker(f, "p_leg", Vector3(-0.1, 0.43, 0))
	return f


# A four-legged body 1.0 m at the shoulder, its length along its own x.
func _quadruped(parent: Node, at: Vector3, yaw: float, shadows_only := false) -> Node3D:
	var f := Node3D.new()
	f.position = at
	f.rotation_degrees.y = yaw
	parent.add_child(f)
	_part(f, _box(Vector3(1.2, 0.42, 0.36)), Vector3(0, 0.79, 0), Vector3.ZERO, shadows_only)
	_part(f, _box(Vector3(0.36, 0.26, 0.22)), Vector3(0.75, 1.0, 0), Vector3(0, 0, 20), shadows_only)
	var k := 0
	for lx in [-0.48, 0.48]:
		for lz in [-0.12, 0.12]:
			_part(f, _cap(0.05, 0.64), Vector3(lx, 0.31, lz), Vector3.ZERO, shadows_only)
			_marker(f, "p_leg%d" % k, Vector3(lx, 0.31, lz))
			k += 1
	_marker(f, "p_body", Vector3(0, 0.79, 0))
	return f


# A spear 3 cm thick and 2 m long, planted, leaning 12 degrees.
func _spear(parent: Node, at: Vector3, shadows_only := false) -> Node3D:
	var f := Node3D.new()
	f.position = at
	parent.add_child(f)
	var cy := CylinderMesh.new()
	cy.top_radius = 0.015
	cy.bottom_radius = 0.015
	cy.height = 2.0
	var lean := Node3D.new()
	lean.rotation_degrees = Vector3(0, 0, 12)
	f.add_child(lean)
	_part(lean, cy, Vector3(0, 1.0, 0), Vector3.ZERO, shadows_only)
	var p := Node3D.new()
	p.name = "p_mid"
	f.add_child(p)
	p.position = Vector3(-sin(deg_to_rad(12)) * 1.0, cos(deg_to_rad(12)) * 1.0, 0)
	return f


# A shadows-only mover casting, or not there at all (so the picture without it is clean).
func _casts(n: Node3D, on: bool) -> void:
	for ch in n.find_children("*", "MeshInstance3D", true, false):
		ch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	n.visible = on


# ------------------------------------------------------------------ helpers
func _shot(n: String, keep := false) -> Image:
	for k in SETTLE:
		await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	if keep and shot_dir != "":
		im.save_png(shot_dir.path_join(n + ".png"))
	return im


func _pxf(p: Vector3) -> Vector2:
	return cam.unproject_position(p)


func _px(p: Vector3) -> Vector2i:
	var v := cam.unproject_position(p)
	return Vector2i(int(v.x), int(v.y))


func _ground(px: Vector2) -> Vector3:
	var o := cam.project_ray_origin(px)
	var d := cam.project_ray_normal(px)
	return o + d * (-o.y / d.y)


func _lum(c: Color) -> float:
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b


func _lin(v: float) -> float:
	return v / 12.92 if v < 0.04045 else pow((v + 0.055) / 1.055, 2.4)


func _mi(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


# A flat sheet cut into squares of `step`; s from share(point) goes to CUSTOM0.r.
func _sheet(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, share: Callable, step := 0.5, light := 0.3, light_of := Callable()) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	var na := maxi(1, int(round(along.length() / step)))
	var nu := maxi(1, int(round(up.length() / step)))
	for iu in nu:
		for ia in na:
			for cc: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				var at := corner + along * (float(ia + cc.x) / na) + up * (float(iu + cc.y) / nu)
				var l: float = light_of.call(at) if light_of.is_valid() else light
				st.set_color(Color(l * 1.04, l, l * 0.92, 0.0))
				st.set_uv(Vector2(at.x + at.y, at.z + at.y) / 2.0)
				st.set_normal(normal)
				st.set_custom(0, Color(share.call(at), 0, 0, 0))
				st.add_vertex(at)
	return st.commit()


func _tile(flat: bool) -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var image := Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			var v := 0.9 if flat else 0.78 + rng.randf() * 0.16
			image.set_pixel(x, y, Color(v, v * 0.97, v * 0.9))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
