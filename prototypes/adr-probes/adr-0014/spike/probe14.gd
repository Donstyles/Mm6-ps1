# PROTOTYPE - NOT FOR PRODUCTION
# Probes P1, P2 and P6 of ADR-0014, on the figure route spike's fifth pass (copied, not changed in
# place). P1: the sun's light_angular_distance against the rim. P2: a soft skirt laid round the
# mover's sun shadow in the ground shader. P6: a mover that takes the sun's shadow.
# Run: timeout 600 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 \
#   --rendering-method gl_compatibility res://probe14.tscn -- --shots <dir>
extends "res://pass5.gd"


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
	RenderingServer.global_shader_parameter_add("skirt_c", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(0, -100, 0, 0))
	RenderingServer.global_shader_parameter_add("skirt_ax", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(1, 0, 1, 1))
	RenderingServer.global_shader_parameter_add("skirt_inner", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.3)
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
	await _scene_rim()
	print("done")
	get_tree().quit()


func _frame_ms(n := 30) -> float:
	await RenderingServer.frame_post_draw
	var t0 := Time.get_ticks_usec()
	for i in n:
		await RenderingServer.frame_post_draw
	return (Time.get_ticks_usec() - t0) / 1000.0 / n


func _skirt_for(f: Dictionary, scale_along: float, scale_across: float, strength: float) -> void:
	# project the caster's box corners onto the ground along the sun; lay an ellipse on them
	var mi: MeshInstance3D = f["caster"]
	var bb: AABB = mi.global_transform * mi.get_aabb()
	var pts: Array = []
	var gy: float = f["root"].position.y
	for i in 8:
		var c := bb.get_endpoint(i)
		var t := (c.y - gy) / to_sun.y
		var g := c - to_sun * t
		pts.append(Vector2(g.x, g.z))
	var m := Vector2.ZERO
	for p: Vector2 in pts:
		m += p
	m /= 8.0
	var sxx := 0.0
	var sxy := 0.0
	var syy := 0.0
	for p: Vector2 in pts:
		var d := p - m
		sxx += d.x * d.x
		sxy += d.x * d.y
		syy += d.y * d.y
	var ang := 0.5 * atan2(2.0 * sxy, sxx - syy)
	var ax := Vector2(cos(ang), sin(ang))
	var ha := 0.0
	var hc := 0.0
	for p: Vector2 in pts:
		var d := p - m
		ha = maxf(ha, absf(d.dot(ax)))
		hc = maxf(hc, absf(d.dot(Vector2(-ax.y, ax.x))))
	RenderingServer.global_shader_parameter_set("skirt_c", Vector4(m.x, gy, m.y, strength))
	RenderingServer.global_shader_parameter_set("skirt_ax", Vector4(ax.x, ax.y, ha * scale_along, hc * scale_across))
	print("  skirt centre (%.2f, %.2f), half sizes %.2f by %.2f m from the box's %.2f by %.2f" % [m.x, m.y, ha * scale_along, hc * scale_across, ha, hc])


func _skirt_off() -> void:
	RenderingServer.global_shader_parameter_set("skirt_c", Vector4(0, -100, 0, 0))


func _scene_rim() -> void:
	RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
	_sun("c")
	_set_keep(PICK_KEEP)
	grow = 0.07
	var a := Vector3(-0.7, 0, -1.5)
	var b := Vector3(-3.0, 0, -1.5)
	_top((a + b) * 0.5)
	var im := await _grab()
	wall_keep = _win(im, a) / _win(im, b)
	print("wall shadow on the cobbles keeps %.3f" % wall_keep)
	var ppm := _px_per_m()
	# P1: the sun's angular distance (degrees); everything else look C
	for deg in [0.0, 0.5, 1.0, 2.0, 3.0, 5.0]:
		sun.light_angular_distance = deg
		var f := _figure(FIG_SUN, 160.0, 3)
		_pose(f, "fight", 0.0)
		_top(f["root"].position + Vector3(-0.4, 0, -0.4))
		var mask := await _mask()
		var on := await _grab()
		var ms_on := await _frame_ms()
		if deg in [0.0, 2.0, 5.0]:
			_save(on, "p1_top_angular_%s" % str(deg))
		_cast(f, false)
		var off := await _grab()
		var ms_off := await _frame_ms()
		var st := _sh_stats(on, off, mask, wall_keep, ppm)
		print("P1 angular %.1f deg: darkest %.3f, core %.2f m2, deep %.2f m2, all under 0.9 %.2f m2, rim %.2f m2, extent %.2f by %.2f m; llvmpipe frame %.2f ms (caster off %.2f)" % [deg, st.kmin, st.core, st.deep, st.any, st.any - st.core, st.w, st.h, ms_on, ms_off])
		if deg in [0.0, 2.0]:
			_cast(f, true)
			RenderingServer.global_shader_parameter_set("haze_far", 60.0)
			_eye(FIG_SUN + PARTY_OFF.normalized() * 3.4 + Vector3(0, EYE_H, 0), FIG_SUN + Vector3(-0.3, 0.35, 0.2), 60.0)
			_save(await _grab(), "p1_eye_angular_%s" % str(deg))
			RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
		_clear()
	sun.light_angular_distance = 0.0
	# P2: the skirt, with look C's engine shadow kept for the core
	for cfg in [[1.0, 1.3, 0.5], [1.15, 1.6, 0.5], [1.15, 1.6, 0.7], [1.3, 2.0, 0.6]]:
		var f := _figure(FIG_SUN, 160.0, 3)
		_pose(f, "fight", 0.0)
		_top(f["root"].position + Vector3(-0.4, 0, -0.4))
		var mask := await _mask()
		_skirt_for(f, cfg[0], cfg[1], cfg[2])
		var on := await _grab()
		var ms_on := await _frame_ms()
		_save(on, "p2_top_skirt_%s_%s_%s" % [str(cfg[0]), str(cfg[1]), str(cfg[2])])
		_cast(f, false)
		_skirt_off()
		var off := await _grab()
		var ms_off := await _frame_ms()
		var st := _sh_stats(on, off, mask, wall_keep, ppm)
		print("P2 skirt along x%.2f across x%.2f strength %.2f: darkest %.3f, core %.2f m2, deep %.2f m2, all under 0.9 %.2f m2, rim %.2f m2, extent %.2f by %.2f m; llvmpipe frame %.2f ms (off %.2f)" % [cfg[0], cfg[1], cfg[2], st.kmin, st.core, st.deep, st.any, st.any - st.core, st.w, st.h, ms_on, ms_off])
		if cfg == [1.15, 1.6, 0.5]:
			_cast(f, true)
			_skirt_for(f, cfg[0], cfg[1], cfg[2])
			RenderingServer.global_shader_parameter_set("haze_far", 60.0)
			_eye(FIG_SUN + PARTY_OFF.normalized() * 3.4 + Vector3(0, EYE_H, 0), FIG_SUN + Vector3(-0.3, 0.35, 0.2), 60.0)
			_save(await _grab(), "p2_eye_skirt")
			RenderingServer.global_shader_parameter_set("haze_far", 1.0e6)
			_skirt_off()
		_clear()
	# P6: a mover that takes the sun's shadow, its own grown caster on
	RenderingServer.global_shader_parameter_set("haze_far", 60.0)
	var f6 := _figure(FIG_SUN, 160.0, 3)
	_pose(f6, "fight", 0.0)
	_eye(FIG_SUN + PARTY_OFF.normalized() * 3.4 + Vector3(0, EYE_H, 0), FIG_SUN + Vector3(-0.3, 0.35, 0.2), 60.0)
	var mask6 := await _mask()
	var base := _fig_stats(await _grab(), mask6)
	var take := _mat("char_mover_take", {"skin_tex": tex["skin"], "baked_light": f6["mat"].get_shader_parameter("baked_light"), "form_mode": 3, "form_depth": 0.8, "form_wrap": 0.0, "shadow_keep": PICK_KEEP})
	f6["mat"].set_shader_parameter("form_depth", 0.8)
	f6["mat"].set_shader_parameter("form_wrap", 0.0)
	f6["mat"].set_shader_parameter("shadow_keep", PICK_KEEP)
	base = _fig_stats(await _grab(), mask6)
	var keep_mat: ShaderMaterial = f6["mat"]
	f6["mesh"].material_override = take
	f6["mat"] = take
	var took := _fig_stats(await _grab(), mask6)
	_save(await _grab(), "p6_takes_shadow_own_caster")
	_cast(f6, false)
	var took_nocast := _fig_stats(await _grab(), mask6)
	print("P6 figure mean luminance: takes none %.1f; takes the sun's shadow with its own grown caster %.1f (5th pct %.1f vs %.1f); takes it, caster off %.1f" % [base.mean, took.mean, took.p5, base.p5, took_nocast.mean])
	_clear()
	RenderingServer.global_shader_parameter_set("haze_far", 60.0)
