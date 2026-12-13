# PROTOTYPE - NOT FOR PRODUCTION
# The owner's look (ADR-0002, Validation Criteria A). One staged scene, built in code from the
# earlier spikes' parts: the figure route spike's fifth pass (the Needlejaw, soft form shading B at
# form_depth 0.8, the shadow copy grown 0.07 m, the place's shadow_keep 0.12, the foot patch from
# the four toes), ADR-0014 probe P2's soft skirt round the sun shadow (Decision 8), the joined
# spike's fight cards, the dynamic light spike's torch. The haze colour by room, faded across the
# mouth over 4 m by ADR-0002 Decision 7's formula, per vertex on the world and per frame on the
# figure and the dust card.
#
# Everything is driven by one fixed clock (1/30 s a picture), never by wall time, so the clip is
# the same every run. The world is drawn at 960 by 540 in a SubViewport and shown smoothed up
# (linear) in the 1920 by 1080 window, as the game will.
#
# Run (see README.md and make_clip.sh):
#   timeout 3000 xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 \
#     --rendering-method gl_compatibility -- --out <scratch dir> --shots <shots dir> [--part clip|stills|all] [--every N]
extends Node

const FPS := 30.0
const DT := 1.0 / FPS
const CLIP_LEN := 15.9
const W := 960
const H := 540
const SUN_UP_DEG := 50.0
# Second pass: the haze is the look test's env_haze (ADR-0002 Decision 9) with its day figures:
# haze_reach 125, haze_curve 1.15, haze_most 0.93, tone from near to far over 20 to 260 m (the
# defaults of shaders/env_haze.gdshaderinc). The day room's colour handed to the shaders is
# haze_near_rgb; the shaders take the tone from there by distance (haze_tone_by_room()).
const HAZE_DAY := Vector3(0.690, 0.715, 0.655)   # haze_near_rgb, the look test's spring wood
const HAZE_FAR_RGB := Vector3(0.830, 0.845, 0.790)   # haze_far_rgb: the clear colour and the sky's horizon
const HAZE_DARK := Vector3(0.03, 0.03, 0.035)   # ADR-0002 Decision 7's measured dark room colour
const HAZE_BLEND := 4.0                          # haze_blend (depth of the fade)
const HAZE_SIDE := 1.0                           # haze_blend_side: 1.0 m (judgement 2, section 3; the technical director's ruling)
const HAZE_FAR := 60.0                           # first pass only (the linear haze); no longer read by a shader
const TORCH_RGB := Color(1.0, 0.86, 0.68)
const KINDLE_RGB := Color(1.0, 0.55, 0.22)
const EYE_H := 1.6
const VIEW_FOV := 60.0                           # view_fov (vertical), the game's
const SUN_BAKE := 0.42
const SHADE_BAKE := 0.14
const PICK_KEEP := Vector3(0.1125, 0.12, 0.135)  # the place's shadow_keep (fifth pass)
const GROW := 0.07                               # shadow_grow, the Needlejaw (ADR-0014 Decision 5)
const FORM_DEPTH := 0.8                          # soft form shading B (ADR-0014 Decision 4)
const SKIRT_ALONG := 1.0                         # ADR-0014 Decision 8, picked
const SKIRT_ACROSS := 1.3
const SKIRT_STRENGTH := 0.5
const LIGHT_EASE := 0.15                         # figure_light_ease (ADR-0014 Decision 2)
const KINDLE_RANGE := 6.0
const KINDLE_STRENGTH := 1.0
const KINDLE_RISE := 0.1
const KINDLE_FADE := 0.3
const CARD_FADE := 0.12                          # fx_fade_out
const COR_LEN := 24.0                            # the corridor: x 0 (the mouth) to 24, 3 m wide, 3 m high
const COR_HW := 1.5
const COR_H := 3.0
const HALL_O := Vector3(0, 0, 300)               # the wide dark room with the door, far from the rest

var args := {}
var out_dir := ""
var shot_dir := ""
var sub: SubViewport
var world: Node3D
var cam: Camera3D
var sun: DirectionalLight3D
var torch: OmniLight3D
var kindle: OmniLight3D
var to_sun := Vector3.UP
var tex := {}
var feet_image: Image
var feet_tex: ImageTexture
var poses := {}
var clips := {}
var walk_clip := {}
var boxes: Array = []
var world_nodes: Array = []
var black: StandardMaterial3D
var fig := {}
var fire_card: MeshInstance3D
var dust_card: MeshInstance3D
var walk_speed := 1.12      # the walk clip's planted-foot speed at 1x, measured at load
var haze_side := HAZE_SIDE   # haze_blend_side now (section C renders 1.0 and 0.5 beside 4.0)
var fade_ease := false       # H 4: the depth fade eased (smoothstep over the same 4 m)
var hall_fine := 0.25        # > 0: the door wall's inner face and the hall floor get this grid near the door (haze_fade_edge 0.26 m: cut at 0.25 m)
var hall_tris := 0           # triangles in those sheets as built
var hall_tris_coarse := 0    # and on the 0.5 m grid

# the openings (ADR-0002 Decision 7): centre c, n into the darker room, axes u, v, half-sizes a, b
var openings := {
	"corridor": {"c": Vector3(0, 1.5, 0), "n": Vector3(1, 0, 0), "u": Vector3(0, 0, 1), "a": 1.5, "v": Vector3(0, 1, 0), "b": 1.5},
	"hall": {"c": HALL_O + Vector3(0, 1.5, 0), "n": Vector3(0, 0, -1), "u": Vector3(1, 0, 0), "a": 1.0, "v": Vector3(0, 1, 0), "b": 1.5},
}


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	for i in a.size():
		if a[i].begins_with("--"):
			var v := "1"
			if i + 1 < a.size() and not a[i + 1].begins_with("--"):
				v = a[i + 1]
			args[a[i].substr(2)] = v
	out_dir = args.get("out", "")
	if args.has("undressed"):
		dressed = false
	kept_skin = args.get("skin", kept_skin)
	v_skin = kept_skin
	if args.has("sun_bake"):
		sun_bake = float(args["sun_bake"])
	shot_dir = args.get("shots", "")
	for d in [out_dir, shot_dir]:
		if d != "":
			DirAccess.make_dir_recursive_absolute(d)
	if out_dir != "":
		DirAccess.make_dir_recursive_absolute(out_dir.path_join("frames"))
		DirAccess.make_dir_recursive_absolute(out_dir.path_join("stills"))
	feet_image = Image.create(16, 2, false, Image.FORMAT_RGBAF)
	feet_tex = ImageTexture.create_from_image(feet_image)
	RenderingServer.global_shader_parameter_add("haze_colour", RenderingServer.GLOBAL_VAR_TYPE_VEC3, HAZE_DAY)
	RenderingServer.global_shader_parameter_add("haze_far", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, HAZE_FAR)
	RenderingServer.global_shader_parameter_add("mover_feet", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, feet_tex)
	RenderingServer.global_shader_parameter_add("mover_count", RenderingServer.GLOBAL_VAR_TYPE_INT, 0)
	RenderingServer.global_shader_parameter_add("patch_on", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 1.0)
	RenderingServer.global_shader_parameter_add("patch_reach_h", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.5)
	RenderingServer.global_shader_parameter_add("skirt_c", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(0, -100, 0, 0))
	RenderingServer.global_shader_parameter_add("skirt_ax", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(1, 0, 1, 1))
	RenderingServer.global_shader_parameter_add("skirt_inner", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.3)
	RenderingServer.set_default_clear_color(Color(HAZE_FAR_RGB.x, HAZE_FAR_RGB.y, HAZE_FAR_RGB.z))
	for n in ["paving", "dressed", "earth", "moss", "rubble", "timber"]:
		tex[n] = _tex("res://textures/%s.png" % n)
	tex["sky"] = _tex("res://textures/sky.jpg", false)
	tex["skin"] = _tex("res://model/crea_needlejaw_a_128.png")
	tex["skin_v5"] = _tex("res://model/crea_needlejaw_a_128_v5.png")   # tools/skin_v5.py
	tex["skin_m"] = _tex("res://model/crea_needlejaw_a_128_m.png")     # tools/skin_v5.py --m
	var fl := Image.load_from_file(ProjectSettings.globalize_path("res://textures/flame.png"))
	fl.convert(Image.FORMAT_RGBA8)
	fl.generate_mipmaps()
	tex["flame"] = ImageTexture.create_from_image(fl)   # the look test's ragged flame (judgement F 2)
	_card_textures()
	var pj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/poses.json"))
	poses = pj["poses"]
	clips = pj["clips"]
	walk_clip = JSON.parse_string(FileAccess.get_file_as_string("res://data/walk_clip.json"))["clips"]["Walking"]
	black = StandardMaterial3D.new()
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color.BLACK
	_viewport()
	_sun()
	_world()
	_hall()
	cam = Camera3D.new()
	cam.fov = VIEW_FOV
	cam.near = 0.05
	cam.far = 900.0
	world.add_child(cam)
	cam.make_current()
	torch = _omni(Vector3.ZERO, 1.0, 10.0, TORCH_RGB)
	kindle = _omni(Vector3.ZERO, 0.0, KINDLE_RANGE, KINDLE_RGB)
	kindle.visible = false
	_make_figure()
	_make_cards()
	print("renderer ", RenderingServer.get_current_rendering_method(), " | ", RenderingServer.get_video_adapter_name())
	var part: String = args.get("part", "all")
	_plan()
	if part == "uvdump":
		_uvdump()
	if part == "posecheck":
		_posecheck2()
	if part == "all" or part == "clip":
		await _clip()
	if part == "all" or part == "stills":
		await _stills()
	var sa := part == "stage_a"
	if sa or part == "restage":
		await _part_restage()
	if sa or part == "variants_b":
		await _part_variants_b()
	if sa or part == "near":
		await _part_near()
	if sa or part == "hall_c":
		await _part_hall_c()
	if sa or part == "hit_f":
		await _part_hit_f()
	if sa or part == "shadow_g":
		await _part_shadow_g()
	if sa or part == "line_h":
		await _part_line_h()
	if part == "dress_d":
		await _part_dress_d()
	if part == "check":
		await _part_check()
	if part == "skin_m":
		await _part_skin_m()
	if part == "crit4":
		await _part_crit4()
	if part == "final":
		await _part_final()
	if part == "day":
		await _day_ratio("final/check")
	if part == "torch_steady":
		await _part_torch_steady()
	print("done")
	get_tree().quit()


# ---------------------------------------------------------------- the picture: 960 by 540, smoothed up
func _viewport() -> void:
	sub = SubViewport.new()
	sub.size = Vector2i(W, H)
	sub.msaa_3d = Viewport.MSAA_2X
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sub)
	world = Node3D.new()
	sub.add_child(world)
	var show := TextureRect.new()
	show.texture = sub.get_texture()
	show.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	show.stretch_mode = TextureRect.STRETCH_SCALE
	show.position = Vector2.ZERO
	show.size = Vector2(1920, 1080)
	add_child(show)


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


# The fire card's soft picture (as the joined spike draws it), and a dust card's: a soft blob
# broken by a fixed pattern (no random numbers, so every run draws the same).
func _card_textures() -> void:
	var fire := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	var dust := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var p := Vector2((x + 0.5) / 16.0 - 1.0, (y + 0.5) / 16.0 - 1.0)
			fire.set_pixel(x, y, Color(1, 1, 1, 1.0 - smoothstep(0.15, 0.95, p.length())))
	for y in 64:
		for x in 64:
			var p := Vector2((x + 0.5) / 32.0 - 1.0, (y + 0.5) / 32.0 - 1.0)
			var lump := 0.5 + 0.25 * sin(p.x * 7.1 + p.y * 3.3) * sin(p.y * 6.3 - p.x * 2.1) + 0.15 * sin(p.x * 13.0 + p.y * 11.0)
			var a := (1.0 - smoothstep(0.2, 1.0, p.length())) * clampf(lump + 0.35, 0.0, 1.0)
			dust.set_pixel(x, y, Color(1, 1, 1, clampf(a, 0.0, 1.0) * 0.8))
	fire.generate_mipmaps()
	var amax := 0.0
	for y in 64:
		for x in 64:
			amax = maxf(amax, dust.get_pixel(x, y).a)
	dust_alpha_max = amax
	dust.generate_mipmaps()
	tex["fire"] = ImageTexture.create_from_image(fire)
	tex["dust"] = ImageTexture.create_from_image(dust)


# ADR-0002 Decision 11, look C: 2048, soft high. No shadow from the torch or the spell.
func _sun() -> void:
	RenderingServer.directional_shadow_atlas_set_size(2048, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	sun.shadow_normal_bias = 0.0
	sun.light_angular_distance = 0.0
	sun.shadow_blur = 1.0
	world.add_child(sun)
	# the sun stands over the court's far right as seen from the mouth: its ground direction is
	# (-0.5, +0.866), so shadows fall toward +x, -z; it lights the facade and the door's wall
	var el := deg_to_rad(SUN_UP_DEG)
	to_sun = Vector3(-0.5 * cos(el), sin(el), 0.866 * cos(el)).normalized()
	sun.look_at_from_position(to_sun * 50.0, Vector3.ZERO)


func _omni(at: Vector3, energy: float, rng: float, col: Color) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = 1.0
	l.light_color = col
	l.light_specular = 0.0
	l.shadow_enabled = false
	world.add_child(l)
	l.position = at
	return l


# ---------------------------------------------------------------- the stand-in bake
func _ray_hits(p: Vector3, stones := true) -> bool:
	if _ray_list(p, boxes):
		return true
	return stones and _ray_list(p, occ_stones)


const COT_SUN := 0.8391   # 1 / tan(50 degrees): how far the sun's ray runs sideways per metre it climbs


func _ray_list(p: Vector3, list: Array) -> bool:
	for b: AABB in list:
		# quick rejects: the ray climbs, so a box wholly below the point, or further off sideways than
		# the ray can go before it clears the box's top, cannot be hit
		var top := b.end.y
		if top <= p.y:
			continue
		var dx := maxf(maxf(b.position.x - p.x, p.x - b.end.x), 0.0)
		var dz := maxf(maxf(b.position.z - p.z, p.z - b.end.z), 0.0)
		var reach := (top - p.y) * COT_SUN + 0.01
		if dx * dx + dz * dz > reach * reach:
			continue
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


# Which room's air a point is in: "corridor", "hall" or "" (the outdoors, the place's colour).
# The air boxes reach 0.7 m into the walls' thickness (but not out of the opening), so a wall face's
# last vertex, which lies in the corner behind the meeting wall, still takes its room's colour
# (without it a pale seam showed at the corridor's end and in the hall's corners).
func _room(p: Vector3) -> String:
	if p.x > -0.001 and p.x < COR_LEN + 0.7 and absf(p.z) < COR_HW + 0.001 and p.y > -0.01 and p.y < COR_H + 0.001:
		return "corridor"
	var q := p - HALL_O
	if q.x > -15.701 and q.x < 15.701 and q.z > -24.701 and q.z < 0.001 and q.y > -0.01 and q.y < 5.001:
		return "hall"
	return ""


# ADR-0002 Decision 7, the fade's formula, for one opening of the point's room.
func _fade_w(p: Vector3, o: Dictionary) -> float:
	var r: Vector3 = p - o["c"]
	var d := r.dot(o["n"])
	if d < 0.0:
		return 0.0
	var x := maxf(0.0, absf(r.dot(o["u"])) - o["a"])
	var y := maxf(0.0, absf(r.dot(o["v"])) - o["b"])
	var wd := 1.0 - clampf(d / HAZE_BLEND, 0.0, 1.0)
	if fade_ease:
		wd = smoothstep(0.0, 1.0, wd)
	return wd * (1.0 - clampf(x / haze_side, 0.0, 1.0)) * (1.0 - clampf(y / haze_side, 0.0, 1.0))


# haze_colour_at(): the haze colour of the room a point (in its air) belongs to, faded at the opening.
func _haze_at_air(p: Vector3) -> Vector3:
	var room := _room(p)
	if room == "":
		return HAZE_DAY
	return HAZE_DARK.lerp(HAZE_DAY, _fade_w(p, openings[room]))


# The bake's share of sun s at a surface point with normal n.
func _s(p: Vector3, n: Vector3) -> float:
	if n.dot(to_sun) <= 0.0:
		return 0.0
	return 0.0 if _ray_hits(p + n * 0.03) else 1.0


# The baked light at a surface point: shade light by room, plus the sun where s says so.
func _bake(p: Vector3, n: Vector3, s: float) -> Color:
	var room := _room(p + n * 0.05)
	var nl := clampf(n.dot(to_sun) / sin(deg_to_rad(SUN_UP_DEG)), 0.0, 1.15)
	var wob := 0.015 * sin(p.z * 0.9 + p.x * 0.6 + p.y * 0.7)
	var v: float
	if room == "corridor":
		# the bounce from the day falls off with depth; the ceiling is darker still
		v = lerpf(SHADE_BAKE, 0.085, clampf(p.x / 8.0, 0.0, 1.0)) + wob
		if n.y < -0.5:
			v *= 0.8
		v += (SUN_BAKE - SHADE_BAKE) * s * nl
	elif room == "hall":
		v = 0.12 + wob
		if n.y < -0.5:
			v *= 0.8
		v += (SUN_BAKE - SHADE_BAKE) * s * nl
	else:
		v = SHADE_BAKE + (sun_bake - SHADE_BAKE) * s * nl + wob
	return Color(v * 1.04, v, v * 0.92, 0.0)


func _sheet(corner: Vector3, along: Vector3, up: Vector3, step := 0.5) -> ArrayMesh:
	var normal := along.cross(up).normalized()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	# wound so the front face looks along `normal` (the fourth pass's fix)
	var order: Array = [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
	var na := maxi(1, int(ceil(along.length() / step - 0.001)))
	var nu := maxi(1, int(ceil(up.length() / step - 0.001)))
	var fa := _fractions(corner, along, na)
	var fu := _fractions(corner, up, nu)
	if _hall_door_sheet(corner, along, up, normal):
		hall_tris_coarse += 2 * na * nu
		hall_tris += 2 * (fa.size() - 1) * (fu.size() - 1)
	na = fa.size() - 1
	nu = fu.size() - 1
	var cache := {}
	for iu in nu:
		for ia in na:
			for c: Vector2i in order:
				var key := Vector2i(ia + c.x, iu + c.y)
				var p := corner + along * fa[key.x] + up * fu[key.y]
				if not cache.has(key):
					var s := _s(p, normal)
					cache[key] = [s, _dress_bake(p, normal, _bake(p, normal, s)), _haze_at_air(p + normal * 0.05)]
				var e: Array = cache[key]
				var hz: Vector3 = e[2]
				st.set_color(e[1])
				var uv := Vector2(p.x + p.z, p.y) if absf(normal.y) < 0.5 else Vector2(p.x, p.z)
				if sheet_uv_swap and absf(normal.y) >= 0.5:
					uv = Vector2(p.z, p.x)
				st.set_uv(uv)
				st.set_custom(0, Color(e[0], hz.x, hz.y, hz.z))
				st.set_normal(normal)
				st.add_vertex(p)
	return st.commit()


# Section C: is this sheet the hall's door wall inner face or the hall floor (the surfaces the door's
# fade lies on)?
func _hall_door_sheet(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3) -> bool:
	var o := HALL_O
	var mid := corner + (along + up) * 0.5
	if absf(mid.x - o.x) > 16.0 or mid.z > o.z + 0.01 or mid.z < o.z - 24.01:
		return false
	if normal.z < -0.9 and absf(corner.z - o.z) < 0.01:
		return true
	return normal.y > 0.9 and absf(corner.y) < 0.01


# The grid's fractions along one edge of a sheet: n even steps, and where hall_fine is set, the
# band round the hall's door at hall_fine spacing too.
func _fractions(corner: Vector3, edge: Vector3, n: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in n + 1:
		out.append(float(i) / n)
	if hall_fine <= 0.0:
		return out
	var o := HALL_O
	var ax := 0 if absf(edge.x) > 0.5 else (1 if absf(edge.y) > 0.5 else 2)
	var lo := 0.0
	var hi := 0.0
	if ax == 0:
		lo = o.x - 1.0 - haze_side - 0.5
		hi = o.x + 1.0 + haze_side + 0.5
	elif ax == 1:
		lo = 0.0
		hi = 3.0 + haze_side + 0.5
	else:
		lo = o.z - 4.5
		hi = o.z + 0.01
	var mid := corner + edge * 0.5
	if absf(mid.z - o.z) > 30.0:
		return out
	var len := edge.length()
	var start := corner[ax]
	var sgn := signf(edge[ax])
	var w := lo
	while w <= hi:
		var f := (w - start) * sgn / len
		if f > 0.0 and f < 1.0:
			out.append(f)
		w += hall_fine
	out.sort()
	var uniq := PackedFloat32Array()
	for f in out:
		if uniq.is_empty() or f - uniq[uniq.size() - 1] > 0.001:
			uniq.append(f)
	if uniq[uniq.size() - 1] < 0.9999:
		uniq.append(1.0)
	return uniq


# Rebuilds the place (section C and H 4 change what the bake writes into the vertices).
func _rebuild_world() -> void:
	for nd in world_nodes:
		nd.queue_free()
	world_nodes = []
	boxes = []
	hall_tris = 0
	hall_tris_coarse = 0
	_world()
	_hall()
	await get_tree().process_frame


func _mi(mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(m)
	world_nodes.append(m)
	return m


# A box of world stone: five faces (no bottom), baked. Walls and roofs have thickness.
func _box(lo: Vector3, hi: Vector3, mat: Material) -> void:
	var sz := hi - lo
	_mi(_sheet(Vector3(lo.x, hi.y, lo.z), Vector3(0, 0, sz.z), Vector3(sz.x, 0, 0)), mat)      # top, +Y
	_mi(_sheet(Vector3(lo.x, lo.y, hi.z), Vector3(sz.x, 0, 0), Vector3(0, sz.y, 0)), mat)      # +Z
	_mi(_sheet(Vector3(hi.x, lo.y, lo.z), Vector3(-sz.x, 0, 0), Vector3(0, sz.y, 0)), mat)     # -Z
	_mi(_sheet(Vector3(hi.x, lo.y, hi.z), Vector3(0, 0, -sz.z), Vector3(0, sz.y, 0)), mat)     # +X
	_mi(_sheet(Vector3(lo.x, lo.y, lo.z), Vector3(0, 0, sz.z), Vector3(0, sz.y, 0)), mat)      # -X


func _wmat(t: String, metres: float) -> ShaderMaterial:
	return _mat("env_baked_vhaze_form", {"tile_tex": tex[t], "tile_metres": metres, "shadow_keep": PICK_KEEP})


func _floor(x0: float, x1: float, z0: float, z1: float, mat: Material, y := 0.0) -> void:
	_mi(_sheet(Vector3(x0, y, z0), Vector3(0, 0, z1 - z0), Vector3(x1 - x0, 0, 0)), mat)


func _ceiling(x0: float, x1: float, z0: float, z1: float, y: float, mat: Material) -> void:
	_mi(_sheet(Vector3(x1, y, z0), Vector3(0, 0, z1 - z0), Vector3(x0 - x1, 0, 0)), mat)


func _world() -> void:
	occ_stones = []
	contact_segs = []
	contact_discs = []
	dress_st = {}
	dress_jobs = []
	if dressed:
		_world_dressed()
	else:
		_world_plain()


# The court (sunlit ground), the facade with the corridor's mouth, the corridor: undressed, as
# stage A drew it.
func _world_plain() -> void:
	var paving := _wmat("paving", 2.0)
	var earth := _wmat("earth", 3.0)
	var stone := _wmat("dressed", 1.5)
	var rubble := _wmat("rubble", 1.5)
	var moss := _wmat("moss", 1.5)
	var walls := [
		[Vector3(-16.6, 0, -12.6), Vector3(-16.0, 3.2, 12.6)],      # west wall
		[Vector3(-16.0, 0, 12.0), Vector3(0.0, 3.0, 12.6)],         # north wall
		[Vector3(-16.0, 0, -12.6), Vector3(0.0, 3.0, -12.0)],       # south wall
		[Vector3(0.0, 0, -12.6), Vector3(0.6, 4.6, -COR_HW)],       # facade, left of the mouth
		[Vector3(0.0, 0, COR_HW), Vector3(0.6, 4.6, 12.6)],         # facade, right of the mouth
		[Vector3(0.0, COR_H, -COR_HW), Vector3(0.6, 4.6, COR_HW)],  # lintel over the mouth
		[Vector3(0.6, 0, -COR_HW - 0.6), Vector3(COR_LEN + 0.6, COR_H, -COR_HW)],   # corridor walls
		[Vector3(0.6, 0, COR_HW), Vector3(COR_LEN + 0.6, COR_H, COR_HW + 0.6)],
		[Vector3(COR_LEN, 0, -COR_HW), Vector3(COR_LEN + 0.6, COR_H, COR_HW)],      # its end
		[Vector3(0.6, COR_H, -COR_HW - 0.6), Vector3(COR_LEN + 0.6, COR_H + 0.5, COR_HW + 0.6)],   # its roof, 0.5 m thick
		[Vector3(-10.0, 0, 3.0), Vector3(-3.0, 2.2, 3.6)],          # the garden wall: its baked shadow to compare
	]
	var blocks := [
		[Vector3(-12.5, 0, -8.0), Vector3(-11.5, 0.6, -7.0)],
		[Vector3(-13.8, 0, 6.0), Vector3(-12.6, 0.8, 7.4)],
		[Vector3(-7.0, 0, -9.6), Vector3(-4.5, 0.55, -8.9)],
	]
	for w in walls:
		boxes.append(AABB(w[0], w[1] - w[0]))
	for b in blocks:
		boxes.append(AABB(b[0], b[1] - b[0]))
	# the hall's boxes too (built in _hall), so every bake sees every occluder
	for w in _hall_walls():
		boxes.append(AABB(w[0], w[1] - w[0]))
	_floor(-16.0, -14.0, -12.0, 12.0, earth)
	_floor(-14.0, 0.0, -12.0, 12.0, paving)
	_floor(0.0, COR_LEN, -COR_HW, COR_HW, paving)
	_ceiling(0.0, COR_LEN, -COR_HW, COR_HW, COR_H, stone)
	for w in walls:
		_box(w[0], w[1], stone)
	for i in blocks.size():
		_box(blocks[i][0], blocks[i][1], rubble if i < 2 else moss)
	var sky := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 400.0
	sph.height = 800.0
	sky.mesh = sph
	sky.material_override = _mat("sky_plain", {"sky_tex": tex["sky"], "horizon": HAZE_FAR_RGB})
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(sky)
	world_nodes.append(sky)


# ---------------------------------------------------------------- the dressing (stage B, judgement D)
# Court items 1 to 5, corridor items 8 to 10. Everything is baked into the vertices the way the
# place's bake already writes them (sun share, light, haze colour); contact shade, tone patches and
# the earth strip's weight are written into the same vertex light, never laid on as another sheet.
var dressed := true
var kept_skin := "skin_v5"     # the skin the final clip uses: M failed the jaw and throat line at the tell (1.12 against 1.3), so v5
var sun_bake := 0.48           # the court's baked sun share: 0.42 read 1.18 times the torch-lit wall, under the 1.3 asked (judgement 2, 5), so raised to 0.48
var dress_st := {}             # material key -> SurfaceTool
var dress_jobs: Array = []     # surfaces waiting for every occluder to be in place before they bake
var dress_tris := 0
var occ_stones: Array = []     # fallen stones: they shade the ground and walls but not themselves
var contact_segs: Array = []   # wall feet (xz) for the ground's contact shade
var contact_discs: Array = []  # fallen stones' feet (xz centre, radius)
var sheet_uv_swap := false     # the corridor's ceiling: its long joints run across
const CONTACT_SINK := 0.55     # at a wall's foot the bake sinks this far toward 0.6 of the room's shade light
const CONTACT_REACH := 0.4     # over the lowest 0.4 m of a wall and the 0.4 m of ground before it
const TONE_PATCH := 0.08       # ground tone patches: up to 8% lighter or darker, about 4 m across


func _hash(i: int, j: int, k: int, salt: int) -> float:
	var x := (i * 73856093) ^ (j * 19349663) ^ (k * 83492791) ^ (salt * 2654435761)
	x = (x ^ (x >> 13)) * 1274126177
	x = x ^ (x >> 16)
	return float(x & 0xffff) / 65535.0 * 2.0 - 1.0


# Slow value noise, -1 to 1 (fixed: no random numbers, every run builds the same place).
func _n3(p: Vector3, f: float, salt: int) -> float:
	var q := p * f
	var i := Vector3i(floori(q.x), floori(q.y), floori(q.z))
	var fr := q - Vector3(i)
	var w := fr * fr * (Vector3(3, 3, 3) - 2.0 * fr)
	var r := 0.0
	for c in 8:
		var dx := c & 1
		var dy := (c >> 1) & 1
		var dz := (c >> 2) & 1
		var wt := (w.x if dx == 1 else 1.0 - w.x) * (w.y if dy == 1 else 1.0 - w.y) * (w.z if dz == 1 else 1.0 - w.z)
		r += wt * _hash(i.x + dx, i.y + dy, i.z + dz, salt)
	return r


func _wobble(p: Vector3, salt: int) -> float:
	return clampf(1.6 * (0.65 * _n3(p, 0.7, salt) + 0.35 * _n3(p, 1.9, salt + 1)), -1.0, 1.0)


func _top_noise(p: Vector3, salt: int) -> float:
	return clampf(1.6 * (0.6 * _n3(p, 0.45, salt) + 0.4 * _n3(p, 1.3, salt + 1)), -1.0, 1.0)


func _contact_d(p: Vector3) -> float:
	var q := Vector2(p.x, p.z)
	var d := 99.0
	for sg in contact_segs:
		var a: Vector2 = sg[0]
		var ab: Vector2 = sg[1] - a
		var t := clampf((q - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		d = minf(d, q.distance_to(a + ab * t))
	for dc in contact_discs:
		d = minf(d, maxf(q.distance_to(dc[0]) - dc[1], 0.0))
	return d


func _cseg(x0: float, z0: float, x1: float, z1: float) -> void:
	contact_segs.append([Vector2(x0, z0), Vector2(x1, z1)])


# The earth strip's weight along the court's walls: 1.5 to 2.5 m wide, its edge moved by noise
# (and broken further by the earth tile itself in the shader). Not before the mouth.
func _earth_w(p: Vector3) -> float:
	if p.x < -16.05 or p.x > 0.05 or absf(p.z) > 12.05:
		return 0.0
	var d := minf(p.x + 16.0, minf(12.0 - p.z, p.z + 12.0))
	if absf(p.z) > 4.5:
		d = minf(d, -p.x)
	var wdt := 1.5 + 0.5 * (1.0 + clampf(1.6 * _n3(p, 0.35, 71), -1.0, 1.0))
	return clampf(1.0 - smoothstep(wdt - 0.7, wdt + 0.2, d) + 0.25 * _n3(p, 1.4, 72), 0.0, 1.0)


# What the dressing adds to the bake at a vertex: tone patches on the ground, contact shade at wall
# feet (and under the corridor's ceiling), the earth weight in the alpha. The hall is left alone.
func _dress_bake(p: Vector3, n: Vector3, col: Color) -> Color:
	if not dressed or p.z > 150.0:
		return col
	var room := _room(p + n * 0.05)
	var v := col.g
	var on_floor := n.y > 0.5 and p.y < 0.05
	if on_floor:
		v *= 1.0 + TONE_PATCH * clampf(1.6 * _n3(p, 0.25, 7), -1.0, 1.0)
	var k := 0.0
	if absf(n.y) <= 0.5:
		k = 1.0 - smoothstep(0.0, CONTACT_REACH, p.y)
		if room == "corridor":
			k = maxf(k, smoothstep(COR_H - CONTACT_REACH, COR_H, p.y))
	elif on_floor:
		k = 1.0 - smoothstep(0.0, CONTACT_REACH, _contact_d(p))
	elif n.y < -0.5 and room == "corridor":
		k = 1.0 - smoothstep(0.0, CONTACT_REACH, COR_HW - absf(p.z))
	var shade := (0.085 if room == "corridor" else SHADE_BAKE) * 0.6
	v = lerpf(v, minf(v, shade), CONTACT_SINK * k)
	var a := _earth_w(p) if (on_floor and room == "") else 0.0
	return Color(v * 1.04, v, v * 0.92, a)


func _dst(key: String) -> SurfaceTool:
	if not dress_st.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
		dress_st[key] = st
	return dress_st[key]


# A grid of points (rows of PackedVector3Array) to be built as one surface; hint points outward.
func _patch(key: String, P: Array, hint: Vector3, stone := false) -> void:
	dress_jobs.append([key, P, hint, stone])


func _dress_flush() -> void:
	for jb in dress_jobs:
		_patch_now(jb[0], jb[1], jb[2], jb[3])
	dress_jobs = []


# Builds one grid: cell normals, then each vertex's normal smoothed over the cells round it that lie
# within 52 degrees of the cell being drawn (the art bible's rule), then baked.
func _patch_now(key: String, P: Array, hint: Vector3, stone: bool) -> void:
	var nu := P.size() - 1
	var na: int = (P[0] as PackedVector3Array).size() - 1
	var cn := []
	for j in nu:
		var row := []
		for i in na:
			var a: Vector3 = P[j][i]
			var b: Vector3 = P[j][i + 1]
			var c: Vector3 = P[j + 1][i]
			var d: Vector3 = P[j + 1][i + 1]
			var nn := (d - a).cross(c - b)
			if nn.length() < 1e-7:
				row.append(Vector3.ZERO)
				continue
			nn = nn.normalized()
			if nn.dot(hint) < 0.0:
				nn = -nn
			row.append(nn)
		cn.append(row)
	var hn := hint.normalized()
	var uvm := 0 if absf(hn.y) > 0.6 else (1 if absf(hn.x) > absf(hn.z) else 2)
	var st := _dst(key)
	var cache := {}
	var lim := cos(deg_to_rad(52.0))
	for j in nu:
		for i in na:
			var n0: Vector3 = cn[j][i]
			if n0 == Vector3.ZERO:
				continue
			var q := [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i, j + 1), Vector2i(i + 1, j + 1)]
			for t in [[q[0], q[1], q[2]], [q[1], q[3], q[2]]]:
				var A: Vector3 = P[t[0].y][t[0].x]
				var B: Vector3 = P[t[1].y][t[1].x]
				var C: Vector3 = P[t[2].y][t[2].x]
				if (B - A).cross(C - A).length() < 1e-9:
					continue
				var tt: Array = t
				if (B - A).cross(C - A).dot(n0) > 0.0:
					tt = [t[0], t[2], t[1]]
				dress_tris += 1
				for g: Vector2i in tt:
					var nv := Vector3.ZERO
					for dj in [-1, 0]:
						for di in [-1, 0]:
							var ci: int = g.x + di
							var cj: int = g.y + dj
							if ci < 0 or cj < 0 or ci >= na or cj >= nu:
								continue
							var m: Vector3 = cn[cj][ci]
							if m != Vector3.ZERO and m.dot(n0) > lim:
								nv += m
					nv = nv.normalized()
					var p: Vector3 = P[g.y][g.x]
					var ck := Vector4i(g.x, g.y, int(round(nv.x * 64.0)), int(round(nv.y * 64.0)) * 1000 + int(round(nv.z * 64.0)))
					if not cache.has(ck):
						var s := 0.0
						if nv.dot(to_sun) > 0.0 and not _ray_hits(p + nv * 0.06, not stone):
							s = 1.0
						cache[ck] = [s, _dress_bake(p, nv, _bake(p, nv, s)), _haze_at_air(p + nv * 0.05)]
					var e: Array = cache[ck]
					var hz: Vector3 = e[2]
					st.set_color(e[1])
					var uv := Vector2(p.x, p.z)
					if uvm == 1:
						uv = Vector2(p.z, p.y)
					elif uvm == 2:
						uv = Vector2(p.x, p.y)
					st.set_uv(uv)
					st.set_custom(0, Color(e[0], hz.x, hz.y, hz.z))
					st.set_normal(nv)
					st.add_vertex(p)


func _step_top(steps: Array, s: float) -> float:
	var h: float = steps[0][1]
	for stp in steps:
		if s >= stp[0]:
			h = stp[1]
	return h


# A wall point: on side sd (-1, 0, 1) of the centre line, s along it, y up; moved by slow noise in the
# face (up to amp) and a third of that along the wall. The noise is read at the unmoved point, so
# every face that shares an edge moves it the same way.
func _wp(w: Dictionary, sd: float, s: float, y: float) -> Vector3:
	var u: Vector3 = w["u"]
	var n: Vector3 = w["n"]
	var a: Vector3 = w["a"]
	var base := a + u * s + n * (sd * float(w["half"])) + Vector3(0, y, 0)
	var amp: float = w["amp"]
	var th: float = w["taper_h"]
	if th > 0.0:
		amp *= sin(PI * clampf(y / th, 0.0, 1.0))
	var nf: Callable = w["near"]
	if nf.is_valid():
		amp *= float(nf.call(base))
	if amp <= 0.0:
		return base
	var salt: int = w["salt"]
	return base + n * (sd * amp * _wobble(base, salt)) + u * (amp * 0.33 * _n3(base, 1.1, salt + 2))


func _wall_dict(a: Vector3, b: Vector3, thick: float, o: Dictionary) -> Dictionary:
	var u := (b - a).normalized()
	return {"a": a, "u": u, "n": Vector3(-u.z, 0, u.x), "half": thick * 0.5, "amp": o.get("amp", 0.15),
		"salt": o.get("salt", 1), "taper_h": o.get("taper_h", 0.0), "near": o.get("near", Callable()),
		"len": (b - a).length()}


# A thick ragged wall (judgement D 1, the bible's three cheap things): cells of about 0.5 m, every
# vertex moved by slow noise (0.15 m in the face, 0.3 m along the top), normals smoothed under 52
# degrees, its thickness shown at its ends. steps: [[s, top height], ...] for breaks and stepped ends.
func _rwall(a: Vector3, b: Vector3, thick: float, steps: Array, o: Dictionary = {}) -> void:
	var w := _wall_dict(a, b, thick, o)
	var u: Vector3 = w["u"]
	var n: Vector3 = w["n"]
	var L: float = w["len"]
	var top_amp: float = o.get("top_amp", 0.3)
	var top_salt: int = o.get("top_salt", int(w["salt"]) + 50)
	var cols := []
	var nc := maxi(1, int(ceil(L / 0.5)))
	for i in nc + 1:
		cols.append(L * i / nc)
	for k in range(1, steps.size()):
		var b0: float = steps[k][0]
		for x in [b0 - 0.015, b0 + 0.015]:
			if x > 0.02 and x < L - 0.02:
				cols.append(x)
	cols.sort()
	var cs := PackedFloat32Array()
	for x in cols:
		if cs.is_empty() or x - cs[cs.size() - 1] > 0.01:
			cs.append(x)
	var tops := PackedFloat32Array()
	var hmax := 0.0
	for s in cs:
		var h := _step_top(steps, s)
		if top_amp > 0.0:
			h += top_amp * _top_noise(a + u * s, top_salt)
		tops.append(h)
		hmax = maxf(hmax, h)
	var nr := maxi(2, int(ceil(hmax / 0.5)))
	var fr := PackedFloat32Array([0.0])
	var r0 := CONTACT_REACH / hmax
	for j in nr:
		fr.append(r0 + (1.0 - r0) * j / (nr - 1))
	var mat: String = o.get("mat", "rubble")
	for sd in o.get("sides", [-1.0, 1.0]):
		var P := []
		for f in fr:
			var row := PackedVector3Array()
			for i in cs.size():
				row.append(_wp(w, sd, cs[i], tops[i] * f))
			P.append(row)
		_patch(mat, P, n * sd)
	if o.get("top", true):
		var P := []
		for sd in [-1.0, 0.0, 1.0]:
			var row := PackedVector3Array()
			for i in cs.size():
				row.append(_wp(w, sd, cs[i], tops[i] + (0.05 if sd == 0.0 else 0.0)))
			P.append(row)
		_patch(mat, P, Vector3.UP)
	var ends: Array = o.get("ends", [true, true])
	for e in 2:
		if not ends[e]:
			continue
		var i := 0 if e == 0 else cs.size() - 1
		var P := []
		for f in fr:
			var row := PackedVector3Array()
			for sd in [-1.0, 0.0, 1.0]:
				row.append(_wp(w, sd, cs[i], tops[i] * f + (0.05 if sd == 0.0 and f == 1.0 else 0.0)))
			P.append(row)
		_patch(o.get("end_mat", "dressed"), P, -u if e == 0 else u)
	if o.get("occ", true):
		# the bake's occluders: 1 m at a time, pulled 0.17 m in from each face and set below the top,
		# so a face moved inward never shades itself
		var s0 := 0.0
		var hf: float = w["half"]
		while s0 < L - 0.01:
			var s1 := minf(L, s0 + 1.0)
			var h := 99.0
			for i in cs.size():
				if cs[i] >= s0 - 0.01 and cs[i] <= s1 + 0.01:
					h = minf(h, tops[i])
			var c0 := a + u * s0 - n * (hf - 0.17)
			var c1 := a + u * s1 + n * (hf - 0.17)
			var lo := Vector3(minf(c0.x, c1.x), 0.0, minf(c0.z, c1.z))
			var hi := Vector3(maxf(c0.x, c1.x), h - 0.05, maxf(c0.z, c1.z))
			boxes.append(AABB(lo, hi - lo))
			s0 = s1


# Eight corners (bit 0: x side, bit 1: y side, bit 2: z side of the block's own frame) as six flat faces.
func _hexa(key: String, c: Array, stone := false) -> void:
	var mid := Vector3.ZERO
	for p in c:
		mid += p
	mid /= 8.0
	for ax in 3:
		var o1 := (ax + 1) % 3
		var o2 := (ax + 2) % 3
		for sd in 2:
			var P := []
			for bb in 2:
				var row := PackedVector3Array()
				for aa in 2:
					row.append(c[(sd << ax) | (aa << o1) | (bb << o2)])
				P.append(row)
			var fm: Vector3 = (P[0][0] + P[0][1] + P[1][0] + P[1][1]) * 0.25
			_patch(key, P, fm - mid, stone)


# A fallen stone: a box turned and tilted, sunk a third of its height into the ground.
func _stone(at: Vector2, half: Vector3, yaw_deg: float, tilt_deg: float, key := "rubble") -> void:
	var bs := Basis(Vector3.UP, deg_to_rad(yaw_deg)) * Basis(Vector3.RIGHT, deg_to_rad(tilt_deg)) * Basis(Vector3.FORWARD, deg_to_rad(tilt_deg * 0.6))
	var ctr := Vector3(at.x, half.y * 2.0 * (0.5 - 1.0 / 3.0), at.y)
	var c := []
	for i in 8:
		var l := Vector3(half.x * (1 if i & 1 else -1), half.y * (1 if i & 2 else -1), half.z * (1 if i & 4 else -1))
		c.append(ctr + bs * l)
	_hexa(key, c, true)
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	for p: Vector3 in c:
		lo = lo.min(p)
		hi = hi.max(p)
	var sh := (hi - lo) * 0.2
	occ_stones.append(AABB(lo + sh, hi - lo - sh * 2.0))
	contact_discs.append([at, 0.85 * maxf(half.x, half.z)])


# The mouth as a round arch (judgement D 3): radius 1.5 m on jambs 1.5 m high, through the facade's
# 0.6 m; eleven separate arch stones and jamb stones long and short in turn, 3 to 5 cm proud.
const ARCH_R := 1.5
const ARCH_SPRING := 1.5
const ARCH_STONES := 11


func _arch_y(z: float) -> float:
	return ARCH_SPRING + sqrt(maxf(0.0, ARCH_R * ARCH_R - z * z))


func _mouth() -> void:
	for i in ARCH_STONES:
		var gap := 0.006
		var ta := PI * i / ARCH_STONES + gap
		var tb := PI * (i + 1) / ARCH_STONES - gap
		var r_out := 2.05 + (0.12 if i % 2 == 0 else 0.0)
		var front := -(0.03 + 0.02 * (0.5 + 0.5 * _hash(i, 1, 0, 91)))
		var back := 0.62
		var turn := deg_to_rad(1.2 * _hash(i, 2, 0, 91))
		var shift := 0.008 * _hash(i, 3, 0, 91)
		var tm := (ta + tb) * 0.5
		var pivot := Vector3(0.3, ARCH_SPRING + 1.8 * sin(tm), 1.8 * cos(tm))
		var c := []
		for k in 8:
			var x := back if k & 1 else front
			var r := r_out if k & 2 else ARCH_R
			var t := tb if k & 4 else ta
			var p := Vector3(x, ARCH_SPRING + r * sin(t), r * cos(t))
			p = pivot + Basis(Vector3.RIGHT, turn) * (p - pivot) + Vector3(0, sin(tm), cos(tm)) * shift
			c.append(p)
		_hexa("dressed", c)
	for sgn in [-1.0, 1.0]:
		for k in 4:
			var y0 := 0.375 * k + 0.006
			var y1 := 0.375 * (k + 1) - 0.006
			var ln := 0.6 if (k + (1 if sgn > 0 else 0)) % 2 == 0 else 0.35
			var z_in: float = sgn * (ARCH_R - 0.02)
			var z_out: float = sgn * (ARCH_R + ln)
			var front := -(0.03 + 0.02 * (0.5 + 0.5 * _hash(k, int(sgn), 1, 93)))
			var turn := deg_to_rad(1.0 * _hash(k, int(sgn), 2, 93))
			var pivot := Vector3(0.3, (y0 + y1) * 0.5, (z_in + z_out) * 0.5)
			var c := []
			for m in 8:
				var p := Vector3(0.62 if m & 1 else front, y1 if m & 2 else y0, z_out if m & 4 else z_in)
				c.append(pivot + Basis(Vector3.UP, turn) * (p - pivot))
			_hexa("dressed", c)


func _world_dressed() -> void:
	var stone := _wmat("dressed", 1.5)
	var beam_mat := _wmat("dressed", 1.0)   # stone beams (timber.png laid on a beam's faces read as streaks)
	var paving := _wmat("paving", 2.0)
	var earth := _wmat("earth", 3.0)
	var court_floor := _mat("env_baked_vhaze_form_blend", {"tile_tex": tex["paving"], "tile_metres": 2.0,
		"tile2_tex": tex["earth"], "tile2_metres": 3.0, "shadow_keep": PICK_KEEP})
	dress_tris = 0
	# --- the court's walls (item 1), the far wall's mass and breach (item 2)
	# final pass: the breach's steps uneven (heights and widths differ) and the breach moved 1.8 m off
	# the arch's centre line; s = z + 12.6: the breach at z -5.1 to -3.5 at its foot
	var west_steps := [[0.0, 3.2], [6.0, 2.95], [6.2, 2.55], [6.75, 2.3], [6.95, 1.6], [7.5, 1.1],
		[9.1, 1.45], [9.3, 2.05], [9.85, 2.25], [10.05, 2.9], [10.6, 3.2]]
	_rwall(Vector3(-16.3, 0, -12.6), Vector3(-16.3, 0, 12.6), 0.6, west_steps, {"salt": 11, "ends": [false, false]})
	var mass_steps := [[0.0, 5.6], [0.35, 6.2], [1.55, 6.35], [1.8, 7.05], [3.3, 6.75]]   # uneven (final pass)
	_rwall(Vector3(-16.3, 0, 2.2), Vector3(-16.3, 0, 6.2), 1.2, mass_steps, {"salt": 21})
	_rwall(Vector3(-16.0, 0, 12.3), Vector3(0.0, 0, 12.3), 0.6, [[0.0, 3.0]], {"salt": 31, "ends": [false, false]})
	_rwall(Vector3(-16.0, 0, -12.3), Vector3(0.0, 0, -12.3), 0.6, [[0.0, 3.0]], {"salt": 41, "ends": [false, false]})
	# the garden wall stays where it was (its baked shadow); its near end breaks down in steps
	var garden_steps := [[0.0, 2.2], [5.0, 1.85], [5.4, 1.5], [5.8, 1.15], [6.2, 0.8], [6.6, 0.45]]
	_rwall(Vector3(-10.0, 0, 3.3), Vector3(-3.0, 0, 3.3), 0.6, garden_steps, {"salt": 61, "top_amp": 0.2})
	# --- the facade in rubble with a ragged top, quiet near the arch so its stones stay proud (item 3)
	var near := func(p: Vector3) -> float:
		var z := absf(p.z)
		var d := maxf(z - 2.1, 0.0) if p.y <= ARCH_SPRING else maxf(Vector2(z, p.y - ARCH_SPRING).length() - 2.1, 0.0)
		return clampf(d / 1.0, 0.1, 1.0)
	var fo := {"salt": 51, "top_salt": 55, "near": near}
	_rwall(Vector3(0.3, 0, -12.6), Vector3(0.3, 0, -COR_HW), 0.6, [[0.0, 4.6]], fo)
	_rwall(Vector3(0.3, 0, COR_HW), Vector3(0.3, 0, 12.6), 0.6, [[0.0, 4.6]], fo)
	# the spandrel over the arch: the same facade, its rows from the arch's curve up to the top
	var sw := _wall_dict(Vector3(0.3, 0, -COR_HW), Vector3(0.3, 0, COR_HW), 0.6, fo)
	var zs := PackedFloat32Array()
	for i in 13:
		zs.append(-COR_HW + 3.0 * i / 12.0)
	var stops := PackedFloat32Array()
	for z in zs:
		stops.append(4.6 + 0.3 * _top_noise(Vector3(0.3, 0, z), 55))
	for sd in [-1.0, 1.0]:
		var P := []
		for j in 7:
			var row := PackedVector3Array()
			for i in zs.size():
				var y0 := _arch_y(zs[i])
				row.append(_wp(sw, sd, zs[i] + COR_HW, y0 + (stops[i] - y0) * j / 6.0))
			P.append(row)
		_patch("rubble", P, sw["n"] * sd)
	var PT := []
	for sd in [-1.0, 0.0, 1.0]:
		var row := PackedVector3Array()
		for i in zs.size():
			row.append(_wp(sw, sd, zs[i] + COR_HW, stops[i] + (0.05 if sd == 0.0 else 0.0)))
		PT.append(row)
	_patch("rubble", PT, Vector3.UP)
	for i in 12:
		var zm := minf(absf(zs[i]), absf(zs[i + 1])) if zs[i] * zs[i + 1] > 0.0 else 0.0
		var hi_y := minf(stops[i], stops[i + 1]) - 0.05
		var lo := Vector3(0.17, _arch_y(zm) + 0.05, zs[i])
		boxes.append(AABB(lo, Vector3(0.43, hi_y, zs[i + 1]) - lo))
	_mouth()
	# --- fallen stones in place of the three boxes (item 4): none within 5 m of the fight
	var spill := [[-15.55, -4.80, 0.35, 0.3, 0.3, 20.0, 12.0], [-15.25, -4.10, 0.25, 0.2, 0.3, 55.0, -9.0],
		[-15.6, -3.50, 0.4, 0.28, 0.3, -30.0, 15.0], [-14.85, -4.55, 0.18, 0.15, 0.2, 10.0, 20.0],
		[-15.05, -3.00, 0.22, 0.18, 0.25, 75.0, -14.0], [-14.6, -5.20, 0.15, 0.13, 0.17, -50.0, 8.0]]   # under the breach (moved with it, final pass)
	var others := [[-2.5, 4.5, 0.3, 0.22, 0.25, 35.0, 10.0], [-3.5, 4.9, 0.2, 0.17, 0.22, -20.0, -16.0],   # the garden wall's broken end
		[-12.4, -7.8, 0.35, 0.25, 0.3, 25.0, 9.0], [-13.4, 6.9, 0.3, 0.25, 0.4, -40.0, 14.0], [-6.8, -9.6, 0.28, 0.2, 0.22, 60.0, -11.0]]
	for sx in spill + others:
		_stone(Vector2(sx[0], sx[1]), Vector3(sx[2], sx[3], sx[4]), sx[5], sx[6])
	# --- the corridor: walls moved up to 0.06 m (item 10), stones against one wall 4 to 8 m in
	var cwo := {"salt": 81, "amp": 0.06, "taper_h": COR_H, "top": false, "ends": [false, false], "occ": false, "mat": "dressed", "top_amp": 0.0}
	cwo["sides"] = [1.0]
	_rwall(Vector3(0.6, 0, -COR_HW - 0.3), Vector3(COR_LEN, 0, -COR_HW - 0.3), 0.6, [[0.0, COR_H]], cwo)
	var cwo2 := cwo.duplicate()
	cwo2["sides"] = [-1.0]
	cwo2["salt"] = 85
	_rwall(Vector3(0.6, 0, COR_HW + 0.3), Vector3(COR_LEN, 0, COR_HW + 0.3), 0.6, [[0.0, COR_H]], cwo2)
	for sx in [[4.6, 1.2, 0.28, 0.22, 0.3, 15.0, 10.0], [5.5, 1.28, 0.18, 0.15, 0.2, -35.0, -12.0], [7.4, 1.22, 0.24, 0.2, 0.26, 50.0, 8.0]]:
		_stone(Vector2(sx[0], sx[1]), Vector3(sx[2], sx[3], sx[4]), sx[5], sx[6], "dressed")
	var corr := [
		[Vector3(0.6, 0, -COR_HW - 0.6), Vector3(COR_LEN + 0.6, COR_H, -COR_HW - 0.1)],
		[Vector3(0.6, 0, COR_HW + 0.1), Vector3(COR_LEN + 0.6, COR_H, COR_HW + 0.6)],
		[Vector3(COR_LEN, 0, -COR_HW), Vector3(COR_LEN + 0.6, COR_H, COR_HW)],
		[Vector3(0.6, COR_H, -COR_HW - 0.6), Vector3(COR_LEN + 0.6, COR_H + 0.5, COR_HW + 0.6)],
	]
	# the ceiling as slabs on cross beams (item 9): beams 0.25 by 0.25 every 1.5 m, undersides at 2.75
	var beams := []
	var bx := 1.5
	while bx < COR_LEN - 0.5:
		beams.append([Vector3(bx, 2.75, -COR_HW), Vector3(bx + 0.25, COR_H, COR_HW)])
		bx += 1.5
	for bxx in corr + beams:
		boxes.append(AABB(bxx[0], bxx[1] - bxx[0]))
	for w in _hall_walls():
		boxes.append(AABB(w[0], w[1] - w[0]))
	# --- contact lines: every wall foot the ground meets
	_cseg(-16.0, -12.0, -16.0, 12.0)
	_cseg(-15.7, 1.0, -15.7, 5.0)
	_cseg(-16.0, 12.0, 0.0, 12.0)
	_cseg(-16.0, -12.0, 0.0, -12.0)
	_cseg(0.0, -12.0, 0.0, -COR_HW - 0.6)
	_cseg(0.0, COR_HW + 0.6, 0.0, 12.0)
	_cseg(-0.04, -COR_HW, 0.6, -COR_HW)
	_cseg(-0.04, COR_HW, 0.6, COR_HW)
	_cseg(-10.0, 3.0, -3.0, 3.0)
	_cseg(-10.0, 3.6, -3.0, 3.6)
	_cseg(-10.0, 3.0, -10.0, 3.6)
	_cseg(-3.0, 3.0, -3.0, 3.6)
	_cseg(0.6, -COR_HW, COR_LEN, -COR_HW)
	_cseg(0.6, COR_HW, COR_LEN, COR_HW)
	_cseg(COR_LEN, -COR_HW, COR_LEN, COR_HW)
	# --- now every occluder is in place: bake and build
	_dress_flush()
	var mats := {"rubble": _mat("env_baked_vhaze_form_twoscale", {"tile_tex": tex["rubble"], "tile_metres": 1.5, "shadow_keep": PICK_KEEP}), "dressed": stone}   # final pass: two layings, no countable grid
	for key in dress_st:
		var st: SurfaceTool = dress_st[key]
		_mi(st.commit(), mats[key])
	# the court's ground reaches under the walls (their faces are moved by up to 0.15 m) and under the
	# facade beside the mouth, so no crack shows at a wall's foot
	_floor(-16.6, 0.0, -12.6, 12.6, court_floor)
	_floor(0.0, 0.6, -12.6, -COR_HW, court_floor)
	_floor(0.0, 0.6, COR_HW, 12.6, court_floor)
	_floor(0.0, COR_LEN, -COR_HW, COR_HW, paving)
	sheet_uv_swap = true
	_ceiling(0.0, COR_LEN, -COR_HW, COR_HW, COR_H, _wmat("dressed", 2.4))
	sheet_uv_swap = false
	for bm in beams:
		_box(bm[0], bm[1], beam_mat)
	_box(corr[2][0], corr[2][1], stone)
	# beyond the court: ground seen through the breach, and the far strip (item 2's farther layer)
	_mi(_sheet(Vector3(-76.0, 0, -36.0), Vector3(0, 0, 72.0), Vector3(59.4, 0, 0), 2.0), earth)
	_far_strip()
	_sky()


# The farther layer: a hill or tree line 68 m out (about 70 m from the eye), a plain strip with a ragged top in the haze's
# far tone (judgement D 2).
func _far_strip() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x := -68.0
	var z := -130.0
	var prev := Vector2.ZERO
	var first := true
	while z <= 130.0:
		var p := Vector3(x, 0, z)
		var h := 12.0 + 2.2 * _n3(p, 0.03, 101) + 1.2 * _n3(p, 0.15, 102) + 0.4 * _hash(int(z), 0, 0, 103)
		var cur := Vector2(z, h)
		if not first:
			for v in [Vector3(x, -1.0, prev.x), Vector3(x, prev.y, prev.x), Vector3(x, -1.0, cur.x),
					Vector3(x, -1.0, cur.x), Vector3(x, prev.y, prev.x), Vector3(x, cur.y, cur.x)]:
				st.set_normal(Vector3.RIGHT)
				st.add_vertex(v)
		prev = cur
		first = false
		z += 1.5
	var f := smoothstep(20.0, 260.0, 70.0)
	var tone := HAZE_DAY.lerp(HAZE_FAR_RGB, f)
	_mi(st.commit(), _mat("far_strip", {"tone_rgb": tone}))


func _sky() -> void:
	var sky := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 400.0
	sph.height = 800.0
	sky.mesh = sph
	sky.material_override = _mat("sky_plain", {"sky_tex": tex["sky"], "horizon": HAZE_FAR_RGB})
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(sky)
	world_nodes.append(sky)


# Triangles as built: the court and corridor (with the facade), the ground and strip beyond, the hall.
func _tri_count() -> Dictionary:
	var r := {"place": 0, "beyond": 0, "hall": 0}
	for nd in world_nodes:
		var mi := nd as MeshInstance3D
		if mi == null or mi.mesh is SphereMesh:
			continue
		var n := mi.mesh.get_faces().size() / 3
		var c := mi.get_aabb().get_center()
		if c.z > 150.0:
			r["hall"] += n
		elif c.x < -30.0:
			r["beyond"] += n
		else:
			r["place"] += n
	return r


# Section D: the dressed place, before the clip. Two stills: the court from still 01's eye with no
# creature, the corridor from frame 0's eye (torch out as at frame 0, and lit); and 04's view.
func _part_dress_d() -> void:
	var dir := "variants/D"
	var t0 := Time.get_ticks_msec()
	var counts := {}
	for dd in [false, true]:
		dressed = dd
		await _rebuild_world()
		counts[dd] = _tri_count()
		print("dress %s: triangles %s, built in %.1f s" % [dd, counts[dd], (Time.get_ticks_msec() - t0) / 1000.0])
		t0 = Time.get_ticks_msec()
		var tag := "dressed" if dd else "undressed"
		var views := [["court_from_still01_eye", T_STILL_01, -1.0], ["corridor_from_frame0_eye_torch_out", 0.0, -1.0],
			["corridor_from_frame0_eye_torch_lit", 0.0, 1.0], ["mouth_from_still04_eye", T_STILL_04, -1.0]]
		for vw in views:
			_reset_clock()
			_run_to(int(round(float(vw[1]) * FPS)))
			var r: Node3D = fig["root"]
			r.visible = false
			var caster: MeshInstance3D = fig["caster"]
			caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			RenderingServer.global_shader_parameter_set("skirt_c", Vector4(0, -100, 0, 0))
			RenderingServer.global_shader_parameter_set("mover_count", 0)
			torch_force = vw[2]
			if torch_force >= 0.0:
				_place_torch(cam.global_position, 1.0)
			await _save_still("%s_%s" % [vw[0], tag], dir)
			torch_force = -1.0
			r.visible = true
			caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			RenderingServer.global_shader_parameter_set("mover_count", 1)
	var lines := ["what\tundressed\tdressed"]
	for k in ["place", "beyond", "hall"]:
		lines.append("%s\t%d\t%d" % [k, counts[false][k], counts[true][k]])
	_tsv(dir + "/triangles.tsv", lines)


# The wide dark room: 30 m along its long wall, 24 m deep, 5 m high; a door 2 by 3 m in the middle
# of the long wall at local z 0, the room at z < 0, sunlit ground outside at z > 0.6.
func _hall_walls() -> Array:
	var o := HALL_O
	return [
		[o + Vector3(-15.6, 0, 0), o + Vector3(-1.0, 5.0, 0.6)],
		[o + Vector3(1.0, 0, 0), o + Vector3(15.6, 5.0, 0.6)],
		[o + Vector3(-1.0, 3.0, 0), o + Vector3(1.0, 5.0, 0.6)],
		[o + Vector3(-15.6, 0, -24.6), o + Vector3(15.6, 5.0, -24.0)],
		[o + Vector3(-15.6, 0, -24.0), o + Vector3(-15.0, 5.0, 0.0)],
		[o + Vector3(15.0, 0, -24.0), o + Vector3(15.6, 5.0, 0.0)],
		[o + Vector3(-15.6, 5.0, -24.6), o + Vector3(15.6, 5.6, 0.6)],     # roof, 0.6 m thick
		[o + Vector3(-16.0, 0, 14.0), o + Vector3(16.0, 3.0, 14.6)],       # the far wall outside
		[o + Vector3(4.0, 0, 6.0), o + Vector3(5.2, 0.8, 7.0)],            # a block outside
	]


func _hall() -> void:
	var o := HALL_O
	var paving := _wmat("paving", 2.0)
	var earth := _wmat("earth", 3.0)
	var stone := _wmat("dressed", 1.5)
	_floor(o.x - 15.0, o.x + 15.0, o.z - 24.0, o.z, paving)
	_floor(o.x - 1.0, o.x + 1.0, o.z, o.z + 0.6, paving)
	_floor(o.x - 16.0, o.x + 16.0, o.z + 0.6, o.z + 14.0, earth)
	_ceiling(o.x - 15.0, o.x + 15.0, o.z - 24.0, o.z, 5.0, stone)
	for w in _hall_walls():
		_box(w[0], w[1], stone)


# ---------------------------------------------------------------- the figure
func _make_figure() -> void:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(ProjectSettings.globalize_path("res://model/crea_needlejaw_a.glb"), st)
	var root: Node3D = doc.generate_scene(st)
	world.add_child(root)
	var skel: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D = root.find_children("*", "MeshInstance3D", true, false)[0]
	var m := _mat("char_mover_form", {"skin_tex": tex["skin"], "baked_light": Vector3(0.14, 0.14, 0.14), "form_mode": 3, "form_wrap": 0.0, "form_depth": FORM_DEPTH, "shadow_keep": PICK_KEEP})
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var caster: MeshInstance3D = mi.duplicate()
	mi.get_parent().add_child(caster)
	caster.material_override = _mat("char_shadow_grow", {"grow": GROW})
	caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	var ap := AnimationPlayer.new()
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	root.add_child(ap)
	ap.root_node = NodePath("..")
	var lib := AnimationLibrary.new()
	var sp := str(root.get_path_to(skel))
	for c in clips:
		lib.add_animation(c, _pose_clip(skel, sp, clips[c]))
	lib.add_animation("walk", _service_clip(skel, sp, walk_clip))
	ap.add_animation_library("", lib)
	fig = {"root": root, "skel": skel, "ap": ap, "mat": m, "mesh": mi, "caster": caster}
	_measure_walk()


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


# The service's walk (the second pass's loader): joint rotations and translations as given, but
# for one change (second pass of this spike): the root's track is moved along the ground so its
# first key sits on the root's rest place, as the hand-written poses do. The service's clip had the
# body 9 cm ahead of them, so it stepped 9 cm each time it stopped or started walking.
func _service_clip(skel: Skeleton3D, sp: String, c: Dictionary) -> Animation:
	var rest_root := skel.get_bone_rest(skel.find_bone("root")).origin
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
			var shift := Vector3.ZERO
			if bone == "root":
				var p0: Array = t["translation"]["v"][0]
				shift = Vector3(rest_root.x - p0[0], 0.0, rest_root.z - p0[2])
				print("walk: root track moved by %s to sit on the rest place" % shift)
			for i in t["translation"]["t"].size():
				var p: Array = t["translation"]["v"][i]
				an.position_track_insert_key(tp, float(t["translation"]["t"][i]), Vector3(p[0], p[1], p[2]) + shift)
	return an


# The walk's planted-foot speed (as the second pass measured it), so the figure is carried at the
# speed its feet travel: the clip advances by distance walked / that speed (ADR-0014 Decision 3).
func _measure_walk() -> void:
	var skel: Skeleton3D = fig["skel"]
	var ap: AnimationPlayer = fig["ap"]
	var toe := skel.find_bone("frontToe.L")
	var ln: float = float(walk_clip["length"])
	var n := 40
	var zs: Array = []
	var ys: Array = []
	ap.play("walk", 0.0)
	for k in n:
		ap.seek(ln * k / n, true)
		var p := skel.get_bone_global_pose(toe).origin
		zs.append(p.z)
		ys.append(p.y)
	var ymin: float = ys.min()
	var v := 0.0
	var cnt := 0
	for k in n:
		var k2 := (k + 1) % n
		if ys[k] < ymin + 0.01 and ys[k2] < ymin + 0.01:
			v += -(zs[k2] - zs[k]) / (ln / n)
			cnt += 1
	if cnt > 0 and v / cnt > 0.2:
		walk_speed = v / cnt
	var rb := skel.find_bone("root")
	print("walk: planted foot speed %.3f m/s at 1x (%d samples); root rest %s" % [walk_speed, cnt, skel.get_bone_rest(rb).origin])


# The foot patch from the four toes (fifth pass) and the skirt from the shadow copy's box (P2).
func _feet() -> void:
	var r: Node3D = fig["root"]
	var skel: Skeleton3D = fig["skel"]
	var fw := r.global_transform.basis.z
	var fd := Vector2(fw.x, fw.z).normalized()
	var pts: Array = []
	for bn in ["frontToe.L", "frontToe.R", "rearToe.L", "rearToe.R"]:
		var bi := skel.find_bone(bn)
		pts.append(skel.global_transform * skel.get_bone_global_pose(bi).origin)
	var c: Vector3 = (pts[0] + pts[1] + pts[2] + pts[3]) / 4.0
	c.y = r.position.y
	var side := Vector2(-fd.y, fd.x)
	var ea := 0.0
	var ec := 0.0
	for p: Vector3 in pts:
		var d := Vector2(p.x - c.x, p.z - c.z)
		ea = maxf(ea, absf(d.dot(fd)))
		ec = maxf(ec, absf(d.dot(side)))
	var ha := maxf(ea / 0.45, 0.3)
	var hc := maxf(ec / 0.45, 0.22)
	feet_image.set_pixel(0, 0, Color(c.x, c.y, c.z, ha))
	feet_image.set_pixel(0, 1, Color(fd.x, fd.y, hc, 0.85))
	feet_tex.update(feet_image)
	RenderingServer.global_shader_parameter_set("mover_count", 1)
	# the skirt: the shadow copy's box projected along the sun onto the ground at the feet. Second
	# pass: the box is the posed body's (every joint, grown by SKIRT_BOX_GROW), not the mesh's rest
	# box turned with the root, so a lying body gets a lying skirt.
	var bb := _posed_box()
	var gp: Array = []
	var gy: float = r.position.y
	for i in 8:
		var e := bb.get_endpoint(i)
		var t := (e.y - gy) / to_sun.y
		var g := e - to_sun * t
		gp.append(Vector2(g.x, g.z))
	var m := Vector2.ZERO
	for p: Vector2 in gp:
		m += p
	m /= 8.0
	var sxx := 0.0
	var sxy := 0.0
	var syy := 0.0
	for p: Vector2 in gp:
		var d := p - m
		sxx += d.x * d.x
		sxy += d.x * d.y
		syy += d.y * d.y
	var ang := 0.5 * atan2(2.0 * sxy, sxx - syy)
	var ax := Vector2(cos(ang), sin(ang))
	var sa := 0.0
	var sc := 0.0
	for p: Vector2 in gp:
		var d := p - m
		sa = maxf(sa, absf(d.dot(ax)))
		sc = maxf(sc, absf(d.dot(Vector2(-ax.y, ax.x))))
	RenderingServer.global_shader_parameter_set("skirt_c", Vector4(m.x, gy, m.y, SKIRT_STRENGTH))
	RenderingServer.global_shader_parameter_set("skirt_ax", Vector4(ax.x, ax.y, sa * SKIRT_ALONG, sc * SKIRT_ACROSS))


const SKIRT_BOX_GROW := 0.12   # joints lie inside the body; this brings the box out to the skin


func _posed_box() -> AABB:
	var skel: Skeleton3D = fig["skel"]
	var bb := AABB(skel.global_transform * skel.get_bone_global_pose(0).origin, Vector3.ZERO)
	for i in skel.get_bone_count():
		bb = bb.expand(skel.global_transform * skel.get_bone_global_pose(i).origin)
	return bb.grow(SKIRT_BOX_GROW)


func _make_cards() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	fire_card = MeshInstance3D.new()
	fire_card.mesh = q
	fire_card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fire_card.material_override = _mat("fx_card_add", {"card_tex": tex["fire"], "colour": Vector3(1.0, 0.55, 0.2)})
	fire_card.visible = false
	world.add_child(fire_card)
	dust_card = MeshInstance3D.new()
	dust_card.mesh = q
	dust_card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust_card.material_override = _mat("fx_card_mix_lit_room", {"card_tex": tex["dust"], "colour": Vector3(0.5, 0.48, 0.45)})
	dust_card.visible = false
	world.add_child(dust_card)
	# one render_priority for every fight card (joined spike, M3): the engine sorts them by distance
	# the design's chips for a solid blow (rule 23, solid: 6), as the figure route spike draws them:
	# thin dark pieces with thickness, in the jaw's dark tone, lit like the figure
	var ci := Image.create(4, 4, false, Image.FORMAT_RGB8)
	ci.fill(Color(0.16, 0.17, 0.10))
	tex["chip"] = ImageTexture.create_from_image(ci)
	chip_mat = _mat("char_mover_form", {"skin_tex": tex["chip"], "baked_light": Vector3(0.14, 0.14, 0.14), "form_mode": 3, "form_wrap": 0.0, "form_depth": FORM_DEPTH, "shadow_keep": PICK_KEEP})
	var bm := BoxMesh.new()
	bm.size = Vector3(0.07, 0.014, 0.045)
	for i in CHIP_N:
		var c := MeshInstance3D.new()
		c.mesh = bm
		c.material_override = chip_mat
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c.visible = false
		world.add_child(c)
		chips.append(c)


const CHIP_N := 10           # meshes made: a telling blow throws 10, a solid one 6 (rule 23)
const CHIP_LIFE := 0.6       # piece_life: a piece flies, falls and lies; removed 0.6 s after it was thrown
const DUST_PEAK := 0.5       # the dust card at its thickest lets at least half of what is behind it show
const DUST_LIFE := 0.3       # it lives 0.3 s ...
const DUST_FADE := 0.12      # ... the last 0.12 s of that as its fade
var dust_alpha_max := 0.8    # the dust picture's own highest alpha (measured in _card_textures)


# The chips' flight: thrown away from the blow (and a little up), falling, tumbling; gone after
# CHIP_LIFE or on the ground.
func _chips_at(ek: float, at: Vector3, away: Vector3, hz: Vector3, n: int) -> void:
	var side := away.cross(Vector3.UP).normalized()
	chip_mat.set_shader_parameter("baked_light", shown_light)
	for i in n:
		var c: MeshInstance3D = chips[i]
		var k := float(i) / n
		var v := away * (1.1 + 0.9 * fmod(k * 2.7, 1.0)) + side * (k - 0.5) * 1.8 + Vector3(0, 0.9 + 0.7 * sin(k * 9.0), 0)
		# when it reaches the ground it lies there, flat, until piece_life
		var a := -4.9
		var y0 := at.y
		var t_land := (v.y + sqrt(v.y * v.y - 4.0 * a * y0)) / (-2.0 * a)
		var tt := minf(ek, t_land)
		var p := at + side * (k - 0.5) * 0.12 + v * tt + Vector3(0, a * tt * tt, 0)
		c.visible = ek >= 0.0 and ek < CHIP_LIFE
		if ek < t_land:
			c.position = p
			c.rotation = Vector3(k * 5.1 + ek * 14.0, k * 3.3 + 0.4 + ek * 9.0, k * 7.7 + ek * 11.0)
		else:
			c.position = Vector3(p.x, 0.008, p.z)
			c.rotation = Vector3(0, k * 3.3 + 0.4 + t_land * 9.0, 0)
		c.set_instance_shader_parameter("haze_colour", hz)
		c.set_instance_shader_parameter("sun_share", shown_sun)


# ---------------------------------------------------------------- the script, on one fixed clock
# Monotone cubic (Fritsch and Carlson) through keys [t, v]: no overshoot, holds stay still.
func _mono(keys: Array, t: float) -> float:
	var n := keys.size()
	if t <= keys[0][0]:
		return keys[0][1]
	if t >= keys[n - 1][0]:
		return keys[n - 1][1]
	var i := 0
	while keys[i + 1][0] < t:
		i += 1
	var sl: Array = []
	for k in n - 1:
		sl.append((keys[k + 1][1] - keys[k][1]) / (keys[k + 1][0] - keys[k][0]))
	var tan: Array = []
	for k in n:
		if k == 0:
			tan.append(sl[0])
		elif k == n - 1:
			tan.append(sl[n - 2])
		elif sl[k - 1] * sl[k] <= 0.0:
			tan.append(0.0)
		else:
			var h0: float = keys[k][0] - keys[k - 1][0]
			var h1: float = keys[k + 1][0] - keys[k][0]
			var w1 := 2.0 * h1 + h0
			var w2 := h1 + 2.0 * h0
			tan.append((w1 + w2) / (w1 / sl[k - 1] + w2 / sl[k]))
	if absf(sl[i]) < 1e-9:
		tan[i] = 0.0
		tan[i + 1] = 0.0
	var h: float = keys[i + 1][0] - keys[i][0]
	var u: float = (t - keys[i][0]) / h
	var h00 := 2 * u * u * u - 3 * u * u + 1
	var h10 := u * u * u - 2 * u * u + u
	var h01 := -2 * u * u * u + 3 * u * u
	var h11 := u * u * u - u * u
	return h00 * keys[i][1] + h10 * h * tan[i] + h01 * keys[i + 1][1] + h11 * h * tan[i + 1]


# The party's eye (x, z), 1.6 m up (final pass). It stands in the dark while the torch is lit,
# walks in along the right-hand side and stops 11 m inside; once the first bite's aim is locked it
# steps across the corridor and a little back, so the bite misses by its angle; it follows the
# creature out into the court (the torch fading out across the mouth) and steps back as the second
# bite lands.
const EYE_X := [[0.0, 20.0], [0.4, 20.0], [1.0, 19.2], [2.0, 15.8], [3.0, 11.8], [3.5, 10.4], [4.0, 9.5],
	[4.6, 9.0], [6.25, 9.0], [6.55, 9.4], [7.9, 9.4], [8.5, 8.7], [9.5, 5.8], [10.1, 3.8], [11.1, 0.6],
	[11.6, -0.7], [12.0, -1.4], [12.8, -1.4], [13.4, -1.25], [30.0, -1.25]]
const EYE_Z := [[0.0, 0.45], [6.25, 0.45], [6.55, -1.05], [7.9, -1.05], [8.5, -0.6], [10.4, -0.6],
	[11.6, -1.2], [12.0, -1.55], [12.8, -1.55], [13.4, -0.6], [30.0, -0.6]]
# The creature's walk in from the court, through the mouth and the fade (in the fade by 3 s);
# struck by the full-form kindle at 3.4 s (about 7.5 m from the eye, in the fade), it recoils where
# it stands, then trots on to where the first tell begins at 6.0 s (edge gap 2.3 m; closing brings
# it to 2.0 m at the lock).
const FIG_IN_X := [[0.0, -5.6], [1.0, -4.4], [2.0, -2.0], [3.0, 1.0], [3.4, 2.4], [3.7, 2.45], [4.6, 3.9], [6.0, 6.15]]
const FIG_IN_Z := [[0.0, 1.3], [1.0, 1.1], [2.0, 0.7], [3.4, 0.3], [3.7, 0.25], [6.0, -0.3]]
# Its flight out after the first hit, recoil and step back; the first key is where the step back
# ended (set by _plan). It darts out at up to about 6 m/s (the darter's move_speed), so it is seen
# from behind briefly; in the court it swings off to the left (never straight away from the eye),
# paces across the party's view and stands 0.7 s facing it.
var flee_x := [[7.6, 0.0], [7.9, 7.9], [8.4, 4.9], [8.9, 1.9], [9.3, -0.5], [9.55, -0.9], [9.85, -1.1], [10.2, -1.3],
	[10.6, -1.35], [11.0, -2.15], [11.6, -1.9]]
var flee_z := [[7.6, 0.0], [7.9, 0.6], [8.4, 0.35], [8.9, 0.1], [9.3, 0.0], [9.55, -1.1], [9.85, -2.4], [10.2, -3.5],
	[10.6, -4.4], [11.0, -4.2], [11.6, -4.55]]
const FLEE_END := 11.6
const COURT_FACE_T := 9.5      # from here (out of the mouth) the creature does not turn its back fully on the party
const COURT_AWAY_MAX := 0.35

# `dart_bite` (design/gdd/creature-behaviour.md, the act table, rule 27; registry act row):
# band 2.0 to 3.0 m; tell 0.5 s, closing, 90 degrees a second, lock 0.2 s; lunge 2.5 m in 0.2 s;
# reach 1.0 m, 30 degrees; recovery 1.2 s, open 0.5 s, whiff_scale 1.5 (formula 6: stepped out of,
# recovery 1.8 s, open 0.75 s). The lunge stops at the party's body (rule 30).
const TELL := 0.5
const AIM_LOCK := 0.2
const TELL_TURN := 90.0
const LUNGE_DIST := 2.5
const LUNGE_TIME := 0.2
const REACH := 1.0
const REACH_ANGLE := 30.0
const RECOVERY := 1.2
const OPEN := 0.5
const WHIFF_SCALE := 1.5
const CLOSE_SPEED := 1.0     # staged: the tell starts at 2.3 m and closes to 2.0 m at the lock
const PARTY_R := 0.4         # body_radius (Party movement and camera)
const FIG_R := 0.3           # the darter's body_radius
const FLINCH := 0.3
const BACK := 0.4            # after the recoil, a step back (judgement 2, 8.3: no statue) ...
const BACK_DIST := 0.45      # ... of this much, away from the party
# The two fights: the first in the dark 6 m inside the mouth, stepped out of (a whiff); the second
# in sun, landed. Hits on frames, so each has a frame of its own.
const ACTS := [
	{"start": 6.0, "whiff": true, "kindle": 207.0 / 30.0, "death": false},
	{"start": 12.3, "whiff": false, "kindle": 396.0 / 30.0, "death": true},
]
# kindle's three casts: frame 246 (8.2 s, at the creature in the fade), 324 (10.8 s), 534 (17.8 s).
# Each is drawn full or dim by formula 9's cover rule (Combat presentation, rule 49).
const KINDLES := [102.0 / 30.0, 207.0 / 30.0, 396.0 / 30.0]
const KINDLE_R := 2.5        # kindle's burst radius (formula 9's worked boundary)
const COVER_MAX := 0.25      # bright_cover_max
const DIM_SHARE := 0.3       # light_dim_share
const TORCH_ON := 0.2        # the torch is lit from 0.2 s ...
const TORCH_RISE := 1.3      # ... over 1.3 s (0.3 s or more asked; at 1.0 s a wall 1 m away changed 4.26 in 255 in a frame, over the 4 allowed)
var TORCH_EASE := 0.35       # the party's sun share eased like a mover's; 0.15 s (figure_light_ease) let a wall at the mouth change 7.4 in 255 in a frame, so lengthened to 0.35 s
var party_sun := 0.0
var torch_trace: Array = []
const TORCH_CURVE := 2.2     # energy = share ^ 2.2, so the picture changes about evenly over the ramp
const LIGHT_RISE := 0.1      # light_rise (registry): the dim burst's light rises over this; the torch does not use it
var torch_off := 99.0        # when the torch is out (found by _plan)
# How much the eye follows the creature (0: looks at the mouth).
const TRACK := [[0.0, 0.0], [1.6, 0.0], [3.0, 1.0], [30.0, 1.0]]
const LOOK_DOWN_MAX := 45.0   # close in, the eye looks down as far as this, aimed at the head and the struck part
const LOOK_DOWN_SUN_TELL := 20.0   # at the sun tell's hold, no further (judgement 2, 8.5)
const T_STILL_04 := 3.0      # the party 12 m inside, the creature in the fade

var t_now := 0.0
var frame := 0
var mode := ""
var mode_key := ""
var mode_start := 0.0
var yaw := 0.0
var shown_light := Vector3(0.14, 0.14, 0.14)
var shown_sun := 1.0
var look := Vector3(0, 1.2, 0)
var fig_pos := Vector3.ZERO
var act_i := -1              # the act now running, or -1
var act_pos := Vector3.ZERO
var lunge_from := Vector3.ZERO
var lunge_dir := Vector3.FORWARD
var act_log := []            # per act: gap at the tell's start, at the lock, at the release, whiff
var behind := 0              # frames in which the creature is in view and seen from behind
var behind_frames: Array = []
var kindle_log := []
# variants for the art director (v0 is as decided)
var v_atten := 1.0
var v_gain := 1.0
var v_wrap := 0
var v_torch := 1.0
var v_skin := "skin"
var v_dust := Vector3(0.5, 0.48, 0.45)
var v_hit := "final"         # "final" (judgement 2, 4), or stage A's "decided" / "changed"
var v_form := ""             # "" by the cover rule, or "full" / "dim" forced
var torch_off_eye := Vector3(0, -0.1, 0)   # the torch's place from the eye (H 5: 0.4 right, 0.3 down)
var torch_force := -1.0      # >= 0: the torch's energy forced (stills)
var back_from := Vector3.ZERO
var back_dir := Vector3.BACK
var back_clip := 0.0
var chips: Array = []
var chip_mat: ShaderMaterial


func _eye_at(t: float) -> Vector3:
	return Vector3(_mono(EYE_X, t), EYE_H, _mono(EYE_Z, t))


func _gap(p: Vector3, eye: Vector3) -> float:
	return Vector2(p.x - eye.x, p.z - eye.z).length() - PARTY_R - FIG_R


# The first act ends with the step back after the recoil; the flight starts there.
func _act0_end() -> float:
	return float(ACTS[0]["kindle"]) + FLINCH + BACK


func _rec_end(a: Dictionary) -> float:
	return a["start"] + TELL + RECOVERY * (WHIFF_SCALE if a["whiff"] else 1.0)


# What the creature is doing at t: [mode, the moment it began, which act or -1].
func _mode_at(t: float) -> Array:
	var a0: Dictionary = ACTS[0]
	var a1: Dictionary = ACTS[1]
	if t < a0["start"]:
		var k0: float = KINDLES[0]
		if t >= k0 and t < k0 + FLINCH:
			return ["flinch", k0, -1]
		return ["walk", 0.0 if t < k0 else k0 + FLINCH, -1]
	if t < _act0_end():
		return _act_mode(a0, t, 0)
	if t < FLEE_END:
		return ["walk", _act0_end(), -1]
	if t < a1["start"]:
		return ["stand", FLEE_END, -1]
	return _act_mode(a1, t, 1)


func _act_mode(a: Dictionary, t: float, i: int) -> Array:
	var k: float = a["kindle"]
	if t >= k and t < k + FLINCH:
		return ["flinch", k, i]
	if t >= k + FLINCH:
		if a["death"]:
			return ["death", k + FLINCH, i]
		return ["back", k + FLINCH, i]
	return ["bite", a["start"], i]


# The bite clip's time for an act's elapsed time: tell at 1x (wind-up to 0.3, lock to 0.5, the
# release pose at 0.533), then its open pose held for `open`, then the guarded fight pose.
func _bite_clip_time(e: float, whiff: bool) -> float:
	var sc := WHIFF_SCALE if whiff else 1.0
	var open_now := OPEN * sc
	var rec_now := RECOVERY * sc
	if e < 0.6:
		return e
	if e < TELL + open_now:
		return 0.6 + 0.5 * (e - 0.6) / maxf(TELL + open_now - 0.6, 0.01)
	return 1.1 + 0.6 * clampf((e - TELL - open_now) / maxf(rec_now - open_now, 0.01), 0.0, 1.0)


func _wrap(a: float) -> float:
	return fposmod(a + PI, TAU) - PI


# How far along the lunge the body may go before it meets the party's body (rule 30).
func _lunge_limit(from: Vector3, dir: Vector3, eye: Vector3) -> float:
	var rel := Vector2(eye.x - from.x, eye.z - from.z)
	var d2 := Vector2(dir.x, dir.z)
	var along := rel.dot(d2)
	var perp := absf(rel.dot(Vector2(-d2.y, d2.x)))
	var touch := PARTY_R + FIG_R
	if along <= 0.0 or perp >= touch:
		return LUNGE_DIST
	return clampf(along - sqrt(touch * touch - perp * perp), 0.0, LUNGE_DIST)


# The flight's first key is where the first lunge ended, and the torch goes out where the eye
# leaves the corridor: both found by running the clock once.
func _plan() -> void:
	_reset_clock()
	var rec0 := _act0_end()
	_run_to(int(floor(rec0 * FPS)) - 1)
	flee_x[0] = [rec0, act_pos.x]
	flee_z[0] = [rec0, act_pos.z]
	_reset_clock()
	_run_to(int(round(CLIP_LEN * FPS)) - 1)
	for i in act_log.size():
		var l: Dictionary = act_log[i]
		print("act %d: gap at the tell's start %.2f m, at the lock %.2f m, at the release %.2f m (party off the facing by %.0f degrees): %s" % [i + 1, l["start"], l["lock"], l["release"], l["angle"], "stepped out of (whiff)" if l["whiff"] else "lands"])
	for l in kindle_log:
		print(l)
	var t_court := 8.0
	while t_court < 25.0 and _mono(EYE_X, t_court) > 0.0:
		t_court += DT
	var f_in := -1
	var f_out := -1
	for f in torch_trace.size():
		if f * DT > 7.0 and f_in < 0 and torch_trace[f] < 0.99:
			f_in = f
		if f * DT > 7.0 and f_out < 0 and torch_trace[f] < 0.01:
			f_out = f
	torch_off = f_out * DT
	print("torch lit %.2f to %.2f s; it thins from frame %d (%.2f s) and is under 1%% from frame %d (%.2f s; eye at x %.2f); first court frame %d (%.2f s); clip %d frames (%.1f s); seen from behind on %d frames: %s" % [TORCH_ON, TORCH_ON + TORCH_RISE, f_in, f_in * DT, f_out, f_out * DT, _mono(EYE_X, f_out * DT), int(ceil(t_court * FPS)), t_court, int(round(CLIP_LEN * FPS)), CLIP_LEN, behind, _runs(behind_frames)])
	_reset_clock()


func _runs(fr: Array) -> String:
	var out := ""
	var i := 0
	while i < fr.size():
		var j := i
		while j + 1 < fr.size() and fr[j + 1] == fr[j] + 1:
			j += 1
		out += "%d-%d " % [fr[i], fr[j]]
		i = j + 1
	return out


func _reset_clock() -> void:
	frame = 0
	mode = ""
	mode_key = ""
	act_i = -1
	act_log = []
	behind = 0
	behind_frames = []
	kindle_log = []
	torch_trace = []


# Is kindle cast `tk` full? Formula 9: a disc of the burst's radius at its distance over the
# picture's area there (2.37 d squared at view_fov 60 and 16:9); over bright_cover_max, dim.
func _kindle_full(d: float) -> bool:
	if v_form == "full":
		return true
	if v_form == "dim":
		return false
	return PI * KINDLE_R * KINDLE_R / (2.37 * d * d) <= COVER_MAX


# One step of the fixed clock: everything follows from the step count, so every run is the same.
func _step(first: bool) -> void:
	var t := t_now
	var eye := _eye_at(t)
	var m := _mode_at(t)
	var new_mode: String = m[0]
	var r: Node3D = fig["root"]
	var ap: AnimationPlayer = fig["ap"]
	var ai: int = m[2]
	var p := fig_pos
	var walked := 0.0
	if ai < 0:
		act_i = -1
		var p_prev: Vector3
		if t < ACTS[0]["start"]:
			p = Vector3(_mono(FIG_IN_X, t), 0, _mono(FIG_IN_Z, t))
			p_prev = Vector3(_mono(FIG_IN_X, t - DT), 0, _mono(FIG_IN_Z, t - DT))
		else:
			var tf := minf(t, FLEE_END)
			p = Vector3(_mono(flee_x, tf), 0, _mono(flee_z, tf))
			p_prev = Vector3(_mono(flee_x, minf(t - DT, FLEE_END)), 0, _mono(flee_z, minf(t - DT, FLEE_END)))
		var vel := (p - p_prev) / DT
		walked = (p - p_prev).length()
		var target := yaw
		if new_mode == "walk" and vel.length() > 0.3:
			target = atan2(vel.x, vel.z)
			if t >= COURT_FACE_T:
				# in the court it keeps a flank or its face to the party: its facing is never nearer
				# than COURT_AWAY_MAX (as a cosine) to straight away from the eye; the body crabs a little
				var aw := Vector2(p.x - eye.x, p.z - eye.z).normalized()
				var f2 := Vector2(sin(target), cos(target))
				var dd := f2.dot(aw)
				if dd > COURT_AWAY_MAX:
					var nn := Vector2(aw.y, -aw.x)
					if nn.dot(f2) < 0.0:
						nn = -nn
					var f3 := aw * COURT_AWAY_MAX + nn * sqrt(1.0 - COURT_AWAY_MAX * COURT_AWAY_MAX)
					target = atan2(f3.x, f3.y)
		elif new_mode == "stand":
			target = atan2(eye.x - p.x, eye.z - p.z)
		if first:
			yaw = target
		elif new_mode != "flinch":
			yaw += _wrap(target - yaw) * (1.0 - exp(-DT * 7.0))
	else:
		var a: Dictionary = ACTS[ai]
		var e: float = t - a["start"]
		if act_i != ai:
			act_i = ai
			act_pos = fig_pos
			act_log.append({"start": _gap(act_pos, eye), "lock": 0.0, "locked": false, "release": 0.0, "released": false, "angle": 0.0, "whiff": false})
		if new_mode == "back":
			# the step back after the recoil: away from the party, still facing it, eased
			var bt: float = t - float(m[1])
			if mode != "back":
				back_from = act_pos
				back_dir = Vector3(act_pos.x - eye.x, 0, act_pos.z - eye.z).normalized()
			var prev := act_pos
			act_pos = back_from + back_dir * BACK_DIST * smoothstep(0.0, 1.0, clampf(bt / BACK, 0.0, 1.0))
			walked = (act_pos - prev).length()
			var want_b := atan2(eye.x - act_pos.x, eye.z - act_pos.z)
			yaw += _wrap(want_b - yaw) * (1.0 - exp(-DT * 7.0))
		elif e < TELL - AIM_LOCK:
			# tracking: turn toward the party at tell_turn, walk at it (closing) until touching
			var want := atan2(eye.x - act_pos.x, eye.z - act_pos.z)
			var dy := _wrap(want - yaw)
			yaw += clampf(dy, -deg_to_rad(TELL_TURN) * DT, deg_to_rad(TELL_TURN) * DT)
			var to := Vector3(eye.x - act_pos.x, 0, eye.z - act_pos.z)
			var room := to.length() - PARTY_R - FIG_R
			act_pos += to.normalized() * minf(CLOSE_SPEED * DT, maxf(room, 0.0))
			lunge_from = act_pos
		else:
			if not act_log[ai]["locked"]:
				act_log[ai]["locked"] = true
				lunge_dir = Vector3(sin(yaw), 0, cos(yaw))
				lunge_from = act_pos
				act_log[ai]["lock"] = _gap(act_pos, eye)
			var u := clampf((e - (TELL - LUNGE_TIME)) / LUNGE_TIME, 0.0, 1.0)
			var lim := _lunge_limit(lunge_from, lunge_dir, eye)
			var s := minf(LUNGE_DIST * u, lim)
			var cand := lunge_from + lunge_dir * s
			# once the lunge is over the body stays; it never slides back
			if e < TELL + DT * 0.5:
				act_pos = cand
			if e >= TELL - 1e-4 and not act_log[ai]["released"]:
				act_log[ai]["released"] = true
				var to_e := Vector2(eye.x - act_pos.x, eye.z - act_pos.z)
				var ang := rad_to_deg(absf(Vector2(lunge_dir.x, lunge_dir.z).angle_to(to_e)))
				act_log[ai]["release"] = _gap(act_pos, eye)
				act_log[ai]["angle"] = ang
				act_log[ai]["whiff"] = _gap(act_pos, eye) > REACH or ang > REACH_ANGLE
		p = act_pos
	r.rotation = Vector3(0, yaw, 0)
	r.position = p
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	# the pose
	var key := "%s@%.3f" % [new_mode, m[1]]
	if key != mode_key:
		var was := mode
		mode = new_mode
		mode_key = key
		mode_start = m[1]
		if mode == "walk":
			ap.play("walk", 0.2 if was != "" else 0.0)
		elif mode == "back":
			ap.play("walk", 0.0)
			back_clip = 0.5
		elif mode == "stand":
			ap.play("fight", 0.2 if was == "walk" else 0.0)
		else:
			ap.play(mode, 0.0)
	var e2 := t - mode_start
	if mode == "walk":
		ap.advance(walked / walk_speed if not first else 0.0)
	elif mode == "back":
		# the walk clip run backwards at the speed the feet travel
		var ln := ap.get_animation("walk").length
		back_clip = fposmod(back_clip - walked / walk_speed, ln)
		ap.seek(back_clip, true)
	elif mode == "stand":
		ap.advance(DT if not first else 0.0)
	elif mode == "bite":
		ap.seek(_bite_clip_time(e2, ACTS[ai]["whiff"]), true)
	else:
		ap.seek(e2, true)
	# the light of the ground under the feet (ADR-0014 Decision 2), eased; the room's haze colour
	var feet := r.position
	var sh := _s(feet, Vector3.UP)
	var b := _bake(feet, Vector3.UP, sh)
	var sample := Vector3(b.r, b.g, b.b)
	if first:
		shown_light = sample
		shown_sun = sh
	else:
		var k := 1.0 - exp(-DT / LIGHT_EASE)
		shown_light += (sample - shown_light) * k
		shown_sun += (sh - shown_sun) * k
	_figure_material(shown_light, shown_sun, _haze_at_air(feet + Vector3(0, 0.05, 0)))
	_feet()
	fig_pos = r.position
	# the eye looks toward the creature; close in, it looks no more than LOOK_DOWN_MAX down, as a
	# player would, so the creature fills the lower part of the view rather than the middle
	# final pass: the eye aims between the head and the struck part, so the near fight stays in the
	# frame's middle; at the sun tell's hold it looks no more than 20 degrees down
	var jaw_tip := _head_world() + fwd * 0.35 + Vector3(0, -0.08, 0)
	var focus := jaw_tip.lerp(_struck(r.position, fwd, eye), 0.5)
	var want_l := Vector3(0, 1.2, 0).lerp(focus, _mono(TRACK, t))
	var flat := Vector3(want_l.x - eye.x, 0, want_l.z - eye.z)
	var fd := maxf(flat.length(), 0.01)
	var cap := LOOK_DOWN_MAX
	var a1s: float = ACTS[1]["start"]
	if t >= a1s - 0.6 and t < a1s + TELL - LUNGE_TIME + DT:
		cap = LOOK_DOWN_SUN_TELL
	var gain := 9.0
	for ac in ACTS:
		var ea: float = t - float(ac["start"])
		if ea >= TELL - LUNGE_TIME and ea < TELL + 0.5:
			gain = 24.0   # the eye follows the lunge quickly, so the jaw is not cut at the strike's end
			cap = maxf(cap, 68.0)   # final pass: no knock-back, so the party's own look tips further down
	var down := minf(atan2(EYE_H - want_l.y, fd), deg_to_rad(cap))
	want_l = eye + flat / fd * 3.0 + Vector3(0, -3.0 * tan(down), 0)
	if first:
		look = want_l
	else:
		look += (want_l - look) * (1.0 - exp(-DT * gain))
	cam.look_at_from_position(eye, look)
	# from behind: in view, and its facing within 60 degrees of straight away from the eye
	var away := Vector2(r.position.x - eye.x, r.position.z - eye.z).normalized()
	if not cam.is_position_behind(r.position) and Vector2(fwd.x, fwd.z).dot(away) > 0.5 and _gap(r.position, eye) < 30.0:
		behind += 1
		behind_frames.append(frame)
	# the torch the party carries: off for the first second, lit over light_rise, put out over the
	# same as the eye leaves the corridor (the coordinator's ruling: no torch in the court)
	var ps := _s(Vector3(eye.x, 0.0, eye.z), Vector3.UP)
	if first:
		party_sun = ps
	else:
		party_sun += (ps - party_sun) * (1.0 - exp(-DT / TORCH_EASE))
	torch_trace.append(_torch_energy(t, eye))
	_place_torch(eye, _torch_energy(t, eye))
	_kindle_at(t, eye, r.position, fwd, _haze_at_air(feet + Vector3(0, 0.05, 0)))


# The torch: lit over TORCH_RISE (energy the share to the power TORCH_CURVE, so the picture
# changes about evenly), then the proposed rule (the coordinator's ruling on the game designer's
# advice): its strength times (1 - the party's sun share), the baked sun share of the ground under
# the party, eased the way a mover eases its sun_share, over TORCH_EASE.
func _torch_energy(t: float, eye: Vector3) -> float:
	var on := clampf((t - TORCH_ON) / TORCH_RISE, 0.0, 1.0)
	if args.has("torch_held"):
		return pow(on, TORCH_CURVE)   # measure only: strength held, so a change is the light moving
	return pow(on, TORCH_CURVE) * (1.0 - party_sun)


func _head_world() -> Vector3:
	var skel: Skeleton3D = fig["skel"]
	var hb := skel.find_bone("head")
	return skel.global_transform * skel.get_bone_global_pose(hb).origin


# Where a blow lands: the near side of the chest and neck.
func _struck(pos: Vector3, fwd: Vector3, eye: Vector3) -> Vector3:
	var toward := eye - pos
	toward.y = 0.0
	toward = toward.normalized()
	return pos + fwd * 0.28 + Vector3(0, 0.38, 0) + toward * 0.15


func _figure_material(light: Vector3, sun_share: float, hz: Vector3) -> void:
	var mat: ShaderMaterial = fig["mat"]
	mat.set_shader_parameter("baked_light", light)
	mat.set_shader_parameter("dyn_gain", v_gain)
	mat.set_shader_parameter("dyn_wrap", v_wrap)
	mat.set_shader_parameter("skin_tex", tex[v_skin])
	var mi: MeshInstance3D = fig["mesh"]
	mi.set_instance_shader_parameter("haze_colour", hz)
	mi.set_instance_shader_parameter("sun_share", sun_share)


func _place_torch(eye: Vector3, energy: float) -> void:
	var b := cam.global_transform.basis
	torch.position = eye + b.x * torch_off_eye.x + Vector3(0, torch_off_eye.y, 0)
	var en := energy * v_torch if torch_force < 0.0 else torch_force
	torch.light_energy = en
	torch.visible = en > 0.0
	torch.omni_attenuation = v_atten
	kindle.omni_attenuation = v_atten


# kindle's burst. As decided (the record and the design): the light rises over 0.1 s and fades
# over 0.3 s, reach 6 m, 0.15 m toward the eye from the hit; one added fire card (a soft disc,
# 0.6 m) and one see-through dust card, full in the first frame and gone over 0.12 s. Changed
# (judgement F 1 to 5): the light full in the first frame, reach 4 m, standing 0.45 m toward the
# eye from the hit; the fire card the look test's ragged flame, 0.75 m across, 0.45 m
# toward the eye, its core paler than its rim, growing by a third as it fades; the dust card
# living 0.3 s at the hit point below the head. In the dim form (formula 9) the light reaches
# light_dim_share of its strength and the fire card is drawn at the same share.
func _kindle_at(t: float, eye: Vector3, pos: Vector3, fwd: Vector3, hz: Vector3) -> void:
	kindle.visible = false
	fire_card.visible = false
	dust_card.visible = false
	for c in chips:
		c.visible = false
	if v_hit == "final":
		_kindle_final(t, eye, pos, fwd, hz)
		return
	var ch := v_hit == "changed"
	var rise := 0.0 if ch else KINDLE_RISE
	var dust_life := 0.3 if ch else CARD_FADE
	for tk: float in KINDLES:
		var ek := t - tk
		if ek < -1e-6 or ek > rise + KINDLE_FADE + 0.01:
			continue
		var toward := eye - pos
		toward.y = 0.0
		toward = toward.normalized()
		var hit := pos + fwd * 0.28 + Vector3(0, 0.36, 0) + toward * 0.25
		var d := (hit - eye).length()
		var full := _kindle_full(d)
		var share := 1.0 if full else DIM_SHARE
		if absf(ek) < 1e-4:
			kindle_log.append("kindle at %.2f s: %.2f m from the eye, %s form (%s)" % [tk, d, "full" if full else "dim", v_hit])
		var en: float
		if ch:
			en = 1.0 - ek / KINDLE_FADE
		else:
			en = ek / KINDLE_RISE if ek < KINDLE_RISE else 1.0 - (ek - KINDLE_RISE) / KINDLE_FADE
		en = clampf(en, 0.0, 1.0) * KINDLE_STRENGTH * share
		kindle.visible = en > 0.001
		kindle.light_energy = en
		kindle.omni_range = 4.0 if ch else KINDLE_RANGE
		kindle.position = hit + toward * 0.45 if ch else hit + toward * 0.15
		var fm := fire_card.material_override as ShaderMaterial
		if ek < CARD_FADE - 1e-6:
			var f := 1.0 - ek / CARD_FADE
			fire_card.visible = true
			if ch:
				fire_card.position = hit + toward * 0.45
				var g := 1.0 + 0.33 * (1.0 - f)
				fire_card.scale = Vector3(0.75 * g, 1.0 * g, 1)
				fm.set_shader_parameter("card_tex", tex["flame"])
				fm.set_shader_parameter("core_mix", 1.0)
			else:
				fire_card.position = hit + toward * 0.05
				fire_card.scale = Vector3(0.6, 0.6, 1)
				fm.set_shader_parameter("card_tex", tex["fire"])
				fm.set_shader_parameter("core_mix", 0.0)
			fm.set_shader_parameter("fade", f * share)
		if ek < dust_life - 1e-6:
			var f2 := 1.0 - ek / dust_life
			dust_card.visible = true
			if ch:
				dust_card.position = pos + fwd * 0.3 + Vector3(0, 0.2, 0) + toward * 0.35
			else:
				# the dust puff beside and above the fire, so the two cards read apart
				dust_card.position = hit + Vector3(0, 0.14, 0) + Vector3(-toward.z, 0, toward.x) * 0.22
			dust_card.scale = Vector3(0.9, 0.9, 1)
			var dm := dust_card.material_override as ShaderMaterial
			dm.set_shader_parameter("fade", f2)
			dm.set_shader_parameter("colour", v_dust)
			dm.set_shader_parameter("place_light", shown_light)
			dust_card.set_instance_shader_parameter("haze_colour", hz)


# The hit as picked (judgement 2, section 4, and the coordinator's rulings on the game designer's
# advice). Every hit is a kindle burst striking the creature. The light: one per burst; full in the
# first frame for a full burst; in the dim form it starts at 0 and rises over light_rise (0.1 s) to
# light_dim_share (the coordinator's correction); then it fades over 0.3 s,
# reach 6 m (the design's), standing min(0.45 m, half the way to the eye) from the struck part on
# the eye's side, never in the body, a wall or the floor. The fire card: the look test's ragged
# flame with a paler core, centred on the struck part and nudged 0.15 m toward the eye, 0.9 m wide by
# 0.7 m high, turned a different quarter each hit, growing by a third as it fades over 0.12 s (at
# 0.3 in the dim form). Blow quality (rule 23): the far hit is SOLID (6 chips, no dust card); the two
# at fight distance are TELLING (10 chips and the one see-through dust card, peak opacity 0.5, 0.3 s
# with a 0.12 s fade, below the head). Chips and dust have no dim form. The recoil comes from the
# act table (flinch) at every hit, the creature being in no tell when struck.
const HIT_QUALITY := ["solid", "telling", "telling"]


func _standoff(hit: Vector3, eye: Vector3) -> float:
	return minf(0.45, 0.5 * (eye - hit).length())


func _kindle_final(t: float, eye: Vector3, pos: Vector3, fwd: Vector3, hz: Vector3) -> void:
	for idx in KINDLES.size():
		var tk: float = KINDLES[idx]
		var ek := t - tk
		if ek < -1e-6 or ek > CHIP_LIFE + 0.05:
			continue
		var toward := eye - pos
		toward.y = 0.0
		toward = toward.normalized()
		var hit := _struck(pos, fwd, eye)
		var d := (hit - eye).length()
		var full := _kindle_full(d)
		var share := 1.0 if full else DIM_SHARE
		var telling: bool = HIT_QUALITY[idx] == "telling"
		var to_eye := (eye - hit).normalized()
		var so := _standoff(hit, eye)
		var lp := hit + to_eye * so
		lp.y = maxf(lp.y, 0.1)
		lp.z = clampf(lp.z, -COR_HW + 0.1, COR_HW - 0.1) if _room(lp) == "corridor" else lp.z
		if absf(ek) < 1e-4:
			kindle_log.append("kindle at %.2f s (frame %d): %.2f m from the eye, %s form, %s blow, light stands %.2f m toward the eye" % [tk, int(round(tk * FPS)), d, "full" if full else "dim", HIT_QUALITY[idx], so])
		# a full burst's light is whole in its first frame; a dim one's starts at 0 and rises over
		# light_rise to its dim share, then fades (coordinator's correction: a dim burst may come
		# many times a second, so its light must not step)
		var lv: float
		if full:
			lv = 1.0 - ek / KINDLE_FADE
		else:
			lv = ek / LIGHT_RISE if ek < LIGHT_RISE else 1.0 - (ek - LIGHT_RISE) / KINDLE_FADE
		var en := clampf(lv, 0.0, 1.0) * KINDLE_STRENGTH * share
		kindle.visible = en > 0.001
		kindle.light_energy = en
		kindle.omni_range = KINDLE_RANGE
		kindle.position = lp
		var fm := fire_card.material_override as ShaderMaterial
		if ek < CARD_FADE - 1e-6:
			var f := 1.0 - ek / CARD_FADE
			var g := 1.0 + 0.33 * (1.0 - f)
			fire_card.visible = true
			fire_card.position = hit + toward * 0.15
			fire_card.scale = Vector3(0.9 * g, 0.7 * g, 1)
			fm.set_shader_parameter("card_tex", tex["flame"])
			fm.set_shader_parameter("core_mix", 1.0)
			fm.set_shader_parameter("quarter", (idx + 1) % 4)
			fm.set_shader_parameter("fade", f * share)
		if telling and ek < DUST_LIFE - 1e-6:
			var f2 := clampf((DUST_LIFE - ek) / DUST_FADE, 0.0, 1.0)
			dust_card.visible = true
			dust_card.position = pos + fwd * 0.3 + Vector3(0, 0.2, 0) + toward * 0.35
			dust_card.scale = Vector3(0.9, 0.9, 1)
			var dm := dust_card.material_override as ShaderMaterial
			dm.set_shader_parameter("fade", f2 * DUST_PEAK / dust_alpha_max)
			dm.set_shader_parameter("colour", v_dust)
			dm.set_shader_parameter("place_light", shown_light)
			dust_card.set_instance_shader_parameter("haze_colour", hz)
		_chips_at(ek, hit, -toward, hz, 10 if telling else 6)


# Steps the clock from 0 to frame `to` (state only), so a part can start anywhere and match.
func _run_to(to: int) -> void:
	while frame <= to:
		t_now = frame * DT
		_step(frame == 0)
		frame += 1


func _draw() -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw


func _world_image() -> Image:
	var im := sub.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	return im


func _shown_image() -> Image:
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	return im


func _clip() -> void:
	var n := int(round(CLIP_LEN * FPS))
	var every := int(args.get("every", "1"))
	var first := int(args.get("from", "0"))
	var last := int(args.get("to", str(n - 1)))
	var t0 := Time.get_ticks_msec()
	_reset_clock()
	for i in range(first, last + 1):
		_run_to(i)
		if i % every != 0:
			continue
		await _draw()
		if out_dir != "":
			_world_image().save_png(out_dir.path_join("frames/f_%04d.png" % i))
		if i % 30 == 0:
			print("clip frame %d of %d, t %.2f s, figure at (%.2f, %.2f), gap %.2f m, mode %s, %.1f s so far" % [i, n, t_now, fig_pos.x, fig_pos.z, _gap(fig_pos, _eye_at(t_now)), mode, (Time.get_ticks_msec() - t0) / 1000.0])
	print("clip: %d frames in %.1f s" % [last - first + 1, (Time.get_ticks_msec() - t0) / 1000.0])


# ---------------------------------------------------------------- stills
func _save_still(name: String, dir := "stills") -> Image:
	await _draw()
	var im := _shown_image()
	if out_dir != "":
		DirAccess.make_dir_recursive_absolute(out_dir.path_join(dir))
		im.save_png(out_dir.path_join("%s/%s.png" % [dir, name]))
	if shot_dir != "" and dir == "stills":
		im.save_jpg(shot_dir.path_join(name + ".jpg"), 0.92)
	print("still %s/%s, gap %.2f m" % [dir, name, _gap(fig_pos, cam.global_position)])
	return im


func _clip_still(name: String, t: float, dir := "stills") -> void:
	_reset_clock()
	_run_to(int(round(t * FPS)))
	await _save_still(name, dir)


# Pose the figure by hand for a staged still (not on the clip's path).
func _stage_figure(at: Vector3, yaw_deg: float, clip: String, ct: float) -> void:
	var r: Node3D = fig["root"]
	var ap: AnimationPlayer = fig["ap"]
	r.position = at
	r.rotation = Vector3(0, deg_to_rad(yaw_deg), 0)
	yaw = deg_to_rad(yaw_deg)
	fig_pos = at
	ap.play(clip, 0.0)
	ap.seek(ct, true)
	var s := _s(at, Vector3.UP)
	var b := _bake(at, Vector3.UP, s)
	shown_light = Vector3(b.r, b.g, b.b)
	_figure_material(shown_light, s, _haze_at_air(at + Vector3(0, 0.05, 0)))
	_feet()
	kindle.visible = false
	fire_card.visible = false
	dust_card.visible = false


func _stage_eye(eye: Vector3, at: Vector3, torch_energy := 1.0) -> void:
	cam.look_at_from_position(eye, at)
	_place_torch(eye, torch_energy)


func _face(from: Vector3, to: Vector3) -> float:
	return rad_to_deg(atan2(to.x - from.x, to.z - from.z))


const T_STILL_01 := 12.6     # the second tell's hold (at the lock), in sun (torch out)
const T_STILL_02 := 6.3      # the first tell's hold (at the lock), 2.0 m, under the torch in the dark
const T_STILL_03 := 102.0 / 30.0   # the full-form kindle at about 7.5 m, its first frame


func _stills() -> void:
	await _clip_still("01_warning_move_in_sun_with_shadow", T_STILL_01)
	await _clip_still("02_tell_held_under_the_torch_in_the_dark", T_STILL_02)
	await _clip_still("03_kindle_hit_close", T_STILL_03)
	await _clip_still("04_mouth_from_11m_day_beyond_creature_in_fade", T_STILL_04)
	# 05: from the sunlit ground into the mouth, the creature 1.6 m inside (in the fade), coming out
	_stage_figure(Vector3(1.6, 0, 0.2), -95.0, "walk", 0.2)
	_stage_eye(Vector3(-4.2, EYE_H, -0.9), Vector3(1.6, 0.9, 0.2), 0.0)
	await _save_still("05_mouth_from_outside_creature_in_fade")
	# 06: the door in the middle of the long wall, from 20 m inside the wide dark room
	_stage_figure(Vector3(-12, 0, -11), 0.0, "fight", 0.0)
	_stage_eye(HALL_O + Vector3(0, EYE_H, -20.0), HALL_O + Vector3(0, 1.6, 0), 0.0)
	await _save_still("06_door_in_long_wall_from_20m_inside")
	# 07: walking in sun, seen from the side: the outline and the shadow
	_stage_figure(Vector3(-8.0, 0, -4.5), -90.0, "walk", 0.25)
	_stage_eye(Vector3(-7.6, EYE_H, -0.9), Vector3(-8.0, 0.5, -4.5), 0.0)
	await _save_still("07_walking_in_sun_from_the_side")


# ---------------------------------------------------------------- measures
func _lum_at(im: Image, at: Vector3, r := 2) -> float:
	var p := cam.unproject_position(at)
	var s := 0.0
	var n := 0
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			s += im.get_pixel(clampi(int(p.x) + dx, 0, W - 1), clampi(int(p.y) + dy, 0, H - 1)).get_luminance()
			n += 1
	return s / n * 255.0


# The mean of a w by h window centred on a world point's place in the picture, in 255.
func _win(im: Image, at: Vector3, w: int, h: int) -> float:
	var p := cam.unproject_position(at)
	var s := 0.0
	var n := 0
	for dy in range(-h / 2, h - h / 2):
		for dx in range(-w / 2, w - w / 2):
			var x := int(p.x) + dx
			var y := int(p.y) + dy
			if x < 0 or y < 0 or x >= W or y >= H:
				continue
			s += im.get_pixel(x, y).get_luminance()
			n += 1
	return s / maxf(n, 1) * 255.0


func _mask() -> Image:
	var mi: MeshInstance3D = fig["mesh"]
	var keep := [torch.visible, fire_card.visible, dust_card.visible, kindle.visible]
	var chip_keep := []
	for c in chips:
		chip_keep.append(c.visible)
		c.visible = false
	mi.material_override = black
	for nd in world_nodes:
		nd.visible = false
	torch.visible = false
	kindle.visible = false
	fire_card.visible = false
	dust_card.visible = false
	RenderingServer.set_default_clear_color(Color.WHITE)
	await _draw()
	var im := _world_image()
	mi.material_override = fig["mat"]
	for nd in world_nodes:
		nd.visible = true
	torch.visible = keep[0]
	fire_card.visible = keep[1]
	dust_card.visible = keep[2]
	kindle.visible = keep[3]
	for i in chips.size():
		chips[i].visible = chip_keep[i]
	RenderingServer.set_default_clear_color(Color(HAZE_FAR_RGB.x, HAZE_FAR_RGB.y, HAZE_FAR_RGB.z))
	return im


# The figure's width in the frame, from its mask: [pixels, share of the width].
func _width(mask: Image) -> Array:
	var mn := W
	var mx := -1
	for y in range(0, H, 2):
		for x in W:
			if mask.get_pixel(x, y).v < 0.5:
				mn = mini(mn, x)
				mx = maxi(mx, x)
	var w := maxi(mx - mn + 1, 0)
	return [w, 100.0 * w / W]


# The flank (judgement B): a 12 by 12 window of the figure's largest field, clear of the rim (every
# pixel 3 or more inside the outline), on the side toward the torch. Found among the windows wholly
# inside whose spread is small (standard deviation under 10 in 255, so no tooth or belly edge is in
# one): the brighter quarter's lowest is taken (the lit side of the largest field, not the belly or
# the teeth, which are small). Smaller windows (8, 6) if no 12 fits. Returns [mean, size, count].
func _flank(im: Image, mask: Image) -> Array:
	var w1 := W + 1
	var ins := PackedFloat32Array()
	ins.resize(W * H)
	for y in range(3, H - 3):
		for x in range(3, W - 3):
			if mask.get_pixel(x, y).v < 0.5 and mask.get_pixel(x - 3, y).v < 0.5 and mask.get_pixel(x + 3, y).v < 0.5 and mask.get_pixel(x, y - 3).v < 0.5 and mask.get_pixel(x, y + 3).v < 0.5:
				ins[y * W + x] = 1.0
	var ci := PackedFloat32Array()
	var cs := PackedFloat32Array()
	var cq := PackedFloat32Array()
	ci.resize(w1 * (H + 1))
	cs.resize(w1 * (H + 1))
	cq.resize(w1 * (H + 1))
	for y in H:
		var ri := 0.0
		var rs := 0.0
		var rq := 0.0
		for x in W:
			var a := ins[y * W + x]
			var v := 0.0
			if a > 0.0:
				v = im.get_pixel(x, y).get_luminance() * 255.0
			ri += a
			rs += v
			rq += v * v
			var o := (y + 1) * w1 + x + 1
			ci[o] = ci[o - w1] + ri
			cs[o] = cs[o - w1] + rs
			cq[o] = cq[o - w1] + rq
	for ws: int in [12, 8, 6]:
		var means: Array = []
		var n := float(ws * ws)
		for y in range(0, H - ws, 2):
			for x in range(0, W - ws, 2):
				var a := y * w1 + x
				var b := y * w1 + x + ws
				var c := (y + ws) * w1 + x
				var d := (y + ws) * w1 + x + ws
				if ci[d] - ci[b] - ci[c] + ci[a] < n - 0.5:
					continue
				var m := (cs[d] - cs[b] - cs[c] + cs[a]) / n
				var q := (cq[d] - cq[b] - cq[c] + cq[a]) / n
				if q - m * m < 100.0:
					means.append(m)
		if means.size() >= 3:
			means.sort()
			return [means[int(means.size() * 0.75)], ws, means.size()]
	return [-1.0, 0, 0]


# The floor beside the feet (judgement B): 40 by 12 windows at the same distance from the eye,
# 0.9 m to either side of the feet across the view (outside the foot patch); their mean.
func _floor_beside(im: Image, at: Vector3) -> float:
	var side := cam.global_transform.basis.x
	side.y = 0.0
	side = side.normalized() * 0.9
	return (_win(im, at + side, 40, 12) + _win(im, at - side, 40, 12)) / 2.0


# The corridor's wall faces at the creature's depth, 1.0 m up: 12 by 12 windows; their mean.
func _wall_beside(im: Image, at: Vector3) -> float:
	var s := 0.0
	var n := 0
	for z in [-COR_HW + 0.01, COR_HW - 0.01]:
		var q := Vector3(at.x, 1.0, z)
		if cam.is_position_behind(q):
			continue
		var p := cam.unproject_position(q)
		if p.x < 6 or p.x > W - 6 or p.y < 6 or p.y > H - 6:
			continue
		s += _win(im, q, 12, 12)
		n += 1
	return s / maxf(n, 1) if n > 0 else -1.0


func _look_at_fig(eye: Vector3, at: Vector3) -> Vector3:
	var flat := Vector3(at.x - eye.x, 0, at.z - eye.z)
	var fd := maxf(flat.length(), 0.01)
	var down := minf(atan2(EYE_H - lerpf(EYE_H, at.y + 0.35, 0.85), fd), deg_to_rad(LOOK_DOWN_MAX))
	return eye + flat / fd * 3.0 + Vector3(0, -3.0 * tan(down), 0)


func _tsv(name: String, lines: Array) -> void:
	if out_dir == "":
		return
	var f := FileAccess.open(out_dir.path_join(name), FileAccess.WRITE)
	for l in lines:
		f.store_line(l)
	f.close()


func _set_variant(v: String) -> void:
	v_atten = 1.0
	v_gain = 1.0
	v_wrap = 0
	v_torch = 1.0
	v_skin = "skin"
	if v in ["v1", "v4", "v7"]:
		v_atten = 0.5
	if v in ["v2", "v6"]:
		v_gain = 2.0
	if v in ["v3", "v4", "v6"]:
		v_wrap = 1
	if v in ["v5", "v6", "v7"]:
		v_skin = "skin_v5"
	if v == "v7":
		v_torch = 0.8


const VARIANT_NAMES := {
	"v0": "as decided",
	"v1": "omni_attenuation 0.5 (torch and burst)",
	"v2": "figure dyn_gain 2.0",
	"v3": "figure dyn_wrap 1 (wrap 0.5)",
	"v4": "v1 with v3",
	"v5": "skin v5, lights as decided",
	"v6": "v5 with v2 and v3",
	"v7": "v5 with v1, torch energy 0.8",
}


# ---------------------------------------------------------------- stage C parts (the final pass)
# The fight effects shown or hidden: [light, fire card, dust card, chips], restored from `keep`.
func _fx_keep() -> Array:
	var ch := []
	for c in chips:
		ch.append(c.visible)
	return [kindle.visible, fire_card.visible, dust_card.visible, ch]


func _fx_show(keep: Array, light: bool, fire: bool, dust: bool, chip: bool) -> void:
	kindle.visible = keep[0] and light
	fire_card.visible = keep[1] and fire
	dust_card.visible = keep[2] and dust
	for i in chips.size():
		chips[i].visible = keep[3][i] and chip


func _px(im: Image, p: Vector2) -> float:
	return im.get_pixel(clampi(int(p.x), 0, W - 1), clampi(int(p.y), 0, H - 1)).get_luminance() * 255.0


# Mean of (a - b) over the figure's pixels within r of a picture point.
func _mask_rise(a: Image, b: Image, mask: Image, c: Vector2, r: int) -> float:
	var s := 0.0
	var n := 0
	for y in range(int(c.y) - r, int(c.y) + r + 1):
		for x in range(int(c.x) - r, int(c.x) + r + 1):
			if x < 0 or y < 0 or x >= W or y >= H or Vector2(x - c.x, y - c.y).length() > r:
				continue
			if mask.get_pixel(x, y).v >= 0.5:
				continue
			s += (a.get_pixel(x, y).get_luminance() - b.get_pixel(x, y).get_luminance()) * 255.0
			n += 1
	return s / maxf(n, 1)


# Pixels that differ by more than `by` in 255 between two pictures.
func _changed(a: Image, b: Image, by: float) -> int:
	var n := 0
	for y in H:
		for x in W:
			if absf(a.get_pixel(x, y).get_luminance() - b.get_pixel(x, y).get_luminance()) * 255.0 > by:
				n += 1
	return n


func _edges(mask: Image) -> String:
	var out := ""
	for side in ["left", "right", "top", "bottom"]:
		var hit := false
		for i in (H if side in ["left", "right"] else W):
			var x: int = 0 if side == "left" else (W - 1 if side == "right" else i)
			var y: int = i if side in ["left", "right"] else (0 if side == "top" else H - 1)
			if mask.get_pixel(x, y).v < 0.5:
				hit = true
				break
		if hit:
			out += side + " "
	return out if out != "" else "none"


# The figure's pixels inside a picture window, as luminances in 255, sorted.
func _fig_lums(im: Image, mask: Image, c: Vector2, r: int) -> Array:
	var out: Array = []
	for y in range(int(c.y) - r, int(c.y) + r + 1):
		for x in range(int(c.x) - r, int(c.x) + r + 1):
			if x < 0 or y < 0 or x >= W or y >= H:
				continue
			if mask.get_pixel(x, y).v < 0.5:
				out.append(im.get_pixel(x, y).get_luminance() * 255.0)
	out.sort()
	return out


func _mean(a: Array) -> float:
	var s := 0.0
	for v in a:
		s += v
	return s / maxf(a.size(), 1)


# The framing at the moments the art director named, the hits' measures, the day's ratio.
func _part_check() -> void:
	var dir := "final/check"
	var fr_lines: Array = ["moment\tframe\thead_x_pct\thead_y_pct\thit_x_pct\thit_y_pct\thead_and_hit_in_middle_60\tpitch_down_deg\tfigure_touches_edge\tgap_m"]
	var moments := [["full kindle (solid), first frame", 102], ["first tell held (lock)", 189], ["first strike's end", 195],
		["first fight kindle (telling), first frame", 207], ["sun tell held (lock)", 378], ["second strike's end", 384],
		["second fight kindle (telling), first frame", 396]]
	for mo in moments:
		_reset_clock()
		_run_to(mo[1])
		await _draw()
		await _save_still("f%03d" % mo[1], dir)
		var mk := await _mask()
		var fwd := Vector3(sin(yaw), 0, cos(yaw))
		var eye := cam.global_position
		var hp := cam.unproject_position(_head_world())
		var sp := cam.unproject_position(_struck(fig_pos, fwd, eye))
		var inside := hp.x > 0.2 * W and hp.x < 0.8 * W and hp.y > 0.2 * H and hp.y < 0.8 * H and sp.x > 0.2 * W and sp.x < 0.8 * W and sp.y > 0.2 * H and sp.y < 0.8 * H
		var pitch := rad_to_deg(asin(clampf(cam.global_transform.basis.z.y, -1.0, 1.0)))
		fr_lines.append("%s\t%d\t%.0f\t%.0f\t%.0f\t%.0f\t%s\t%.1f\t%s\t%.2f" % [mo[0], mo[1], 100.0 * hp.x / W, 100.0 * hp.y / H, 100.0 * sp.x / W, 100.0 * sp.y / H, "yes" if inside else "NO", pitch, _edges(mk), _gap(fig_pos, eye)])
		print(fr_lines[-1])
	_tsv(dir + "/framing.tsv", fr_lines)
	# the hits: what each part adds, against the same frame with every effect hidden
	var h_lines: Array = ["hit\tframe\tplace\tform\tquality\tlight_standoff_m\tstruck_side_rise_light\tfloor_rise_light\tstruck_side_rise_all\tdust_card_rise\tdust_card_px_over_8\tfire_card_px_over_20\tchips_px_over_8_f0\tchips_px_over_8_f6\tchips_px_over_8_f15"]
	for idx in KINDLES.size():
		var f := int(round(KINDLES[idx] * FPS))
		var row := {}
		for sub_f in [0, 6, 15]:
			_reset_clock()
			_run_to(f + sub_f)
			await _draw()
			var all := _world_image()
			var keep := _fx_keep()
			var mk := await _mask()
			_fx_show(keep, false, false, false, false)
			await _draw()
			var none := _world_image()
			_fx_show(keep, false, false, false, true)
			await _draw()
			row["chips%d" % sub_f] = _changed(_world_image(), none, 8.0)
			if sub_f == 0:
				var eye := cam.global_position
				var fwd := Vector3(sin(yaw), 0, cos(yaw))
				var hit := _struck(fig_pos, fwd, eye)
				var toward := (eye - fig_pos)
				toward.y = 0
				toward = toward.normalized()
				var spt := cam.unproject_position(hit - toward * 0.1)
				_fx_show(keep, true, false, false, false)
				await _draw()
				var light := _world_image()
				_fx_show(keep, false, false, true, false)
				await _draw()
				var dust := _world_image()
				_fx_show(keep, false, true, false, false)
				await _draw()
				var fire := _world_image()
				_fx_show(keep, true, true, true, true)
				var fl := 0.0
				var fp := _floor_points(fig_pos, mk)
				for q in fp:
					fl += _win(light, q, 12, 12) - _win(none, q, 12, 12)
				fl /= maxf(fp.size(), 1)
				var dp := cam.unproject_position(dust_card.global_position)
				row["standoff"] = _standoff(hit, eye)
				row["struck_l"] = _mask_rise(light, none, mk, spt, 10)
				row["struck_a"] = _mask_rise(all, none, mk, spt, 10)
				row["floor"] = fl
				row["dust"] = (_px_win(dust, int(dp.x), int(dp.y), 24) - _px_win(none, int(dp.x), int(dp.y), 24)) if keep[2] else 0.0
				row["dust_px"] = _changed(dust, none, 8.0) if keep[2] else 0
				row["fire_px"] = _changed(fire, none, 20.0)
				row["place"] = "corridor" if _room(fig_pos + Vector3(0, 0.1, 0)) == "corridor" else "court (sun)"
				row["form"] = "full" if _kindle_full((hit - eye).length()) else "dim"
				for nm in [["all", all], ["none", none], ["light", light], ["dust", dust], ["fire", fire]]:
					(nm[1] as Image).save_png(out_dir.path_join("%s/hit%d_f%d_%s.png" % [dir, idx + 1, f, nm[0]]))
		h_lines.append("%d\t%d\t%s\t%s\t%s\t%.2f\t%.1f\t%.1f\t%.1f\t%.1f\t%d\t%d\t%d\t%d\t%d" % [idx + 1, f, row["place"], row["form"], HIT_QUALITY[idx], row["standoff"], row["struck_l"], row["floor"], row["struck_a"], row["dust"], row["dust_px"], row["fire_px"], row["chips0"], row["chips6"], row["chips15"]])
		print(h_lines[-1])
	_tsv(dir + "/hits.tsv", h_lines)
	await _day_ratio(dir)


# The day against the torch (judgement 2, 5): sunlit paving 2 to 3 m from the eye in the sun tell's
# still against the torch-lit wall nearest the eye in the corridor tell's still.
func _day_ratio(dir: String) -> float:
	_reset_clock()
	_run_to(int(round(T_STILL_01 * FPS)))
	await _draw()
	var im := _world_image()
	var mk := await _mask()
	var eye := cam.global_position
	var fwd := -cam.global_transform.basis.z
	fwd.y = 0
	fwd = fwd.normalized()
	var side := Vector3(-fwd.z, 0, fwd.x)
	var pav: Array = []
	var maxc := 0.0
	for dd in [2.0, 2.5, 3.0]:
		for sx in [-1.2, -0.6, 0.0, 0.6, 1.2]:
			var q: Vector3 = Vector3(eye.x, 0, eye.z) + fwd * dd + side * sx
			var pp := cam.unproject_position(q)
			if pp.x < 10 or pp.x > W - 10 or pp.y < 10 or pp.y > H - 10 or cam.is_position_behind(q):
				continue
			if mk.get_pixel(int(pp.x), int(pp.y)).v < 0.5 or _s(q, Vector3.UP) < 0.5:
				continue
			var cl := _earth_w(q)
			if cl > 0.05:
				continue
			# skip the creature's shadow and the skirt: only paving whose 12 by 12 window is lit as open ground
			pav.append(_win(im, q, 12, 12))
			for y in range(int(pp.y) - 6, int(pp.y) + 6):
				for x in range(int(pp.x) - 6, int(pp.x) + 6):
					var c := im.get_pixel(clampi(x, 0, W - 1), clampi(y, 0, H - 1))
					maxc = maxf(maxc, maxf(c.r, maxf(c.g, c.b)))
	pav.sort()
	var paving := _mean(pav.slice(pav.size() / 2)) if pav.size() > 0 else -1.0   # the lit half (out of the creature's shadow)
	_reset_clock()
	_run_to(int(round(T_STILL_02 * FPS)))
	await _draw()
	var im2 := _world_image()
	var eye2 := cam.global_position
	var fwd2 := -cam.global_transform.basis.z
	fwd2.y = 0
	fwd2 = fwd2.normalized()
	var wall := -1.0
	var wd := 0.0
	for k in 30:
		var ahead := 0.6 + 0.1 * k
		for z in [COR_HW - 0.02, -COR_HW + 0.02]:
			var q: Vector3 = Vector3(eye2.x + fwd2.x * ahead, 1.2, z)
			var pp := cam.unproject_position(q)
			if cam.is_position_behind(q) or pp.x < 12 or pp.x > W - 12 or pp.y < 12 or pp.y > H - 12:
				continue
			if wall < 0.0:
				wall = _win(im2, q, 12, 12)
				wd = (q - eye2).length()
	var ratio := paving / maxf(wall, 1.0)
	var line := "day: sunlit paving 2 to 3 m from the eye (frame %d) %.1f in 255 (%d windows, the lit half), brightest channel there %.0f; torch-lit wall %.2f m from the eye (frame %d) %.1f; ratio %.2f (1.30 asked); SUN_BAKE %.3f" % [int(round(T_STILL_01 * FPS)), paving, pav.size(), maxc * 255.0, wd, int(round(T_STILL_02 * FPS)), wall, ratio, sun_bake]
	print(line)
	_tsv(dir + "/day.tsv", [line])
	return ratio


# Skin M (judgement 2, 1): torch only at a gap of 3.0 m and at the first tell's hold; M beside v5.
func _part_skin_m() -> void:
	var dir := "final/skin"
	var lines: Array = ["skin\twhere\tflank\tfloor_beside\tflank_over_floor\tjaw_throat\tjaw_over_floor\tteeth\tbody\tteeth_over_body"]
	for sk in ["skin_m", "skin_v5", "skin"]:
		v_skin = sk
		# 3.0 m, the B sheet's eye and pose
		var eye := Vector3(9.0, EYE_H, 0.45)
		var cd := 3.0 + PARTY_R + FIG_R
		var at := Vector3(eye.x - sqrt(cd * cd - 0.75 * 0.75), 0, -0.3)
		_stage_figure(at, _face(at, eye), "bite", 0.2)
		_stage_eye(eye, _look_at_fig(eye, at), 1.0)
		await _draw()
		var im := _world_image()
		await _save_still("g3_%s" % sk, dir)
		var mk := await _mask()
		var fl := _flank(im, mk)
		var flo := _floor_beside(im, at)
		var hp := cam.unproject_position(_head_world())
		var lum := _fig_lums(im, mk, hp, 40)
		var teeth := _mean(lum.slice(int(lum.size() * 0.95)))
		lines.append("%s\tgap 3.0 m\t%.1f\t%.1f\t%.2f\t\t\t%.1f\t%.1f\t%.2f" % [sk, fl[0], flo, fl[0] / maxf(flo, 0.1), teeth, fl[0], teeth / maxf(fl[0], 0.1)])
		print(lines[-1])
		# the first tell's hold in the clip: the open jaw and throat (the figure's pixels within 0.18 m
		# of the head, darker half left out so the eye socket and the far side do not count)
		_reset_clock()
		_run_to(int(round(T_STILL_02 * FPS)))
		await _draw()
		var im2 := _world_image()
		await _save_still("tell_hold_%s" % sk, dir)
		var mk2 := await _mask()
		var head := _head_world()
		var hp2 := cam.unproject_position(head)
		var rpx := int(absf(cam.unproject_position(head + cam.global_transform.basis.x * 0.18).x - hp2.x))
		var lum2 := _fig_lums(im2, mk2, hp2, maxi(rpx, 6))
		var jaw := _mean(lum2.slice(lum2.size() / 4, int(lum2.size() * 0.9)))
		var teeth2 := _mean(lum2.slice(int(lum2.size() * 0.95)))
		var flo2 := _floor_beside(im2, fig_pos)
		var fl2 := _flank(im2, mk2)
		lines.append("%s\tfirst tell hold (frame %d)\t%.1f\t%.1f\t%.2f\t%.1f\t%.2f\t%.1f\t%.1f\t%.2f" % [sk, int(round(T_STILL_02 * FPS)), fl2[0], flo2, fl2[0] / maxf(flo2, 0.1), jaw, jaw / maxf(flo2, 0.1), teeth2, fl2[0], teeth2 / maxf(fl2[0], 0.1)])
		print(lines[-1])
	v_skin = kept_skin
	_tsv(dir + "/skin_m.tsv", lines)


# Criterion 4 as written (the technical director's ruling 2): from above, sun alone, no haze, the
# creature on open sunlit ground beside the garden wall's baked shadow on the same ground; patch and
# skirt off, then on. The ground's texture is a flat grey for the measure, so a ratio of two pixels
# is the ratio of their light. Ratios are of light (display values taken back to linear).
func _part_crit4() -> void:
	var dir := "final/crit4"
	DirAccess.make_dir_recursive_absolute(out_dir.path_join(dir))
	var flat := Image.create(4, 4, true, Image.FORMAT_RGB8)
	flat.fill(Color(0.5, 0.5, 0.5))
	flat.generate_mipmaps()
	var flat_t := ImageTexture.create_from_image(flat)
	dressed = false   # the plain ground: no tone patches, no earth, the garden wall's box; the shadow code is the same
	await _rebuild_world()
	for nd in world_nodes:
		var mi := nd as MeshInstance3D
		if mi == null or not (mi.material_override is ShaderMaterial):
			continue
		var sm := mi.material_override as ShaderMaterial
		if sm.shader.resource_path.ends_with("env_baked_vhaze_form.gdshader"):
			sm = sm.duplicate()
			sm.set_shader_parameter("tile_tex", flat_t)
			sm.set_shader_parameter("haze_most", 0.0)
			mi.material_override = sm
	(fig["mat"] as ShaderMaterial).set_shader_parameter("haze_most", 0.0)
	v_skin = "skin_m" if kept_skin == "skin_m" else kept_skin
	var at := Vector3(-6.4, 0, -0.4)
	var lines: Array = []
	torch.visible = false
	for take in ["patch and skirt off", "patch and skirt on"]:
		_stage_figure(at, 60.0, "fight", 0.0)
		torch_force = 0.0
		cam.look_at_from_position(Vector3(-6.0, 7.5, -0.2), Vector3(-6.0, 0, 0.4), Vector3(0, 0, -1))
		torch.visible = false
		var on: bool = take.ends_with("on")
		RenderingServer.global_shader_parameter_set("patch_on", 1.0 if on else 0.0)
		if not on:
			RenderingServer.global_shader_parameter_set("skirt_c", Vector4(0, -100, 0, 0))
		await _draw()
		var with_c := _world_image()
		with_c.save_png(out_dir.path_join(dir + "/%s.png" % take.replace(" ", "_")))
		var mk := await _mask()
		var r: Node3D = fig["root"]
		var caster: MeshInstance3D = fig["caster"]
		r.visible = false
		caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		RenderingServer.global_shader_parameter_set("mover_count", 0)
		RenderingServer.global_shader_parameter_set("skirt_c", Vector4(0, -100, 0, 0))
		await _draw()
		var without := _world_image()
		without.save_png(out_dir.path_join(dir + "/%s_creature_hidden.png" % take.replace(" ", "_")))
		r.visible = true
		caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		RenderingServer.global_shader_parameter_set("mover_count", 1)
		# the creature's shadow: darkest 3 by 3 of with / without, off the creature's own pixels
		var darkest := 9.0
		var rim := 9.0
		var dk_rgb := Vector3.ONE
		var c2 := Vector2(cam.unproject_position(at))
		var m_per_px := 0.0
		var p1 := cam.unproject_position(at + Vector3(1, 0, 0))
		m_per_px = 1.0 / maxf(Vector2(p1).distance_to(c2), 1.0)
		for y in range(2, H - 2):
			for x in range(2, W - 2):
				if mk.get_pixel(x, y).v < 0.5:
					continue
				var a := Vector3.ZERO
				var b := Vector3.ZERO
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						var ca := with_c.get_pixel(x + dx, y + dy)
						var cb := without.get_pixel(x + dx, y + dy)
						a += Vector3(_lin(ca.r), _lin(ca.g), _lin(ca.b))
						b += Vector3(_lin(cb.r), _lin(cb.g), _lin(cb.b))
				var rt := a / b
				var g := rt.y
				if g < darkest:
					darkest = g
					dk_rgb = rt
				var dist := Vector2(x, y).distance_to(c2) * m_per_px
				if dist > 0.45 and dist < 0.7:
					rim = minf(rim, g)
		# the baked shadow beside it: inside the garden wall's shadow against open sun beside it
		var q_in := Vector3(-6.5, 0, 2.2)
		var q_out := Vector3(-6.5, 0, 0.9)
		var bi := _lin_win(without, q_in, 9)
		var bo := _lin_win(without, q_out, 9)
		var baked := bi / bo
		lines.append("%s: creature's shadow darkest keeps %.3f (r %.3f g %.3f b %.3f) of the ground's light; at 0.45 to 0.7 m from its centre (the skirt's rim) %.3f; garden wall's baked shadow keeps %.3f (r %.3f g %.3f b %.3f); shadow_keep (%.4f, %.4f, %.4f); creature minus baked %.3f" % [take, darkest, dk_rgb.x, dk_rgb.y, dk_rgb.z, rim, baked.y, baked.x, baked.y, baked.z, PICK_KEEP.x, PICK_KEEP.y, PICK_KEEP.z, darkest - baked.y])
		print(lines[-1])
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	torch_force = -1.0
	(fig["mat"] as ShaderMaterial).set_shader_parameter("haze_most", 0.93)
	v_skin = kept_skin
	dressed = true
	await _rebuild_world()
	_tsv(dir + "/criterion4.tsv", lines)


# The torch alone, frame to frame: the camera held still on a few surfaces near the eye's path
# while the clip runs (the torch moves with the eye and takes the clip's strength), so the change in
# a window is the light's, not the picture sliding past. Two stretches: the lighting at the start and
# the walk out of the mouth, where the torch follows one minus the party's sun share.
func _part_torch_steady() -> void:
	var stretches := [
		["start: corridor wall 1 m beside the eye", 0, 45, Vector3(20.0, 1.6, 0.0), Vector3(19.5, 1.2, COR_HW - 0.01)],
		["start: corridor floor 1.5 m ahead", 0, 45, Vector3(20.0, 1.6, 0.0), Vector3(18.5, 0.0, 0.3)],
		["mouth: corridor right wall at the jamb", 290, 365, Vector3(1.6, 1.6, 0.4), Vector3(0.8, 1.2, -COR_HW + 0.01)],
		["mouth: corridor left wall at the jamb", 290, 365, Vector3(1.6, 1.6, -0.6), Vector3(0.8, 1.2, COR_HW - 0.01)],
		["mouth: floor just inside", 290, 365, Vector3(2.2, 1.6, 0.0), Vector3(0.9, 0.0, -0.5)],
		["mouth: paving just outside", 290, 365, Vector3(1.4, 1.6, 0.6), Vector3(-0.8, 0.0, -0.7)],
	]
	var lines: Array = ["window\tfirst_frame\tlast_frame\tlargest_change_in_255\tat_frame\tlevel_there"]
	for st in stretches:
		_reset_clock()
		var prev := -1.0
		var worst := 0.0
		var at := -1
		var lvl := 0.0
		for f in range(int(st[1]), int(st[2]) + 1):
			_run_to(f)
			cam.look_at_from_position(st[3], st[4], Vector3.UP)
			(fig["root"] as Node3D).visible = false
			await _draw()
			var v := _win(_world_image(), st[4], 12, 12)
			if prev >= 0.0 and absf(v - prev) > worst:
				worst = absf(v - prev)
				at = f
				lvl = v
			prev = v
		(fig["root"] as Node3D).visible = true
		lines.append("%s\t%d\t%d\t%.2f\t%d\t%.1f" % [st[0], st[1], st[2], worst, at, lvl])
		print(lines[-1])
	_tsv("final/torch_steady.tsv", lines)


# The final clip: every frame into <out>/final/frames, the frame-to-frame change of fixed windows
# outside the hits, the four stills for the owner (1920 by 1080) into <out>/final and --shots.
const STEADY_POINTS := [
	["corridor floor 1.2 m from the left wall", Vector3(12.0, 0.0, 1.2)],
	["corridor floor near the mouth", Vector3(2.5, 0.0, -1.0)],
	["corridor left wall", Vector3(13.0, 1.4, COR_HW - 0.01)],
	["corridor right wall", Vector3(5.0, 1.4, -COR_HW + 0.01)],
	["court paving, open sun", Vector3(-7.0, 0.0, -3.5)],
	["court paving by the garden wall", Vector3(-6.5, 0.0, 2.2)],
	["facade beside the mouth (court side)", Vector3(-0.02, 1.5, -3.5)],
]


func _part_final() -> void:
	var n := int(round(CLIP_LEN * FPS))
	var dir := out_dir.path_join("final/frames")
	DirAccess.make_dir_recursive_absolute(dir)
	var prev := {}
	var worst := {}
	var t0 := Time.get_ticks_msec()
	_reset_clock()
	for i in n:
		_run_to(i)
		await _draw()
		var im := _world_image()
		im.save_png(dir.path_join("f_%04d.png" % i))
		var in_hit := false
		for tk: float in KINDLES:
			if t_now >= tk - 1e-4 and t_now < tk + CHIP_LIFE + DT:
				in_hit = true
		var figp := cam.unproject_position(fig_pos + Vector3(0, 0.3, 0))
		for sp in STEADY_POINTS:
			var q: Vector3 = sp[1]
			var key: String = sp[0]
			var pp := cam.unproject_position(q)
			var ok := not cam.is_position_behind(q) and pp.x > 20 and pp.x < W - 20 and pp.y > 20 and pp.y < H - 20 and (q - cam.global_position).length() < 25.0
			ok = ok and (cam.is_position_behind(fig_pos) or pp.distance_to(figp) > 160.0)
			if not ok:
				prev.erase(key)
				continue
			var v := _win(im, q, 10, 10)
			if prev.has(key) and not in_hit:
				var dv := absf(v - float(prev[key]))
				if not worst.has(key) or dv > worst[key][0]:
					worst[key] = [dv, i]
			prev[key] = v
		if i % 60 == 0:
			print("final frame %d of %d, %.0f s" % [i, n, (Time.get_ticks_msec() - t0) / 1000.0])
	var lines: Array = ["window\tlargest_change_in_255\tat_frame (outside the hits)"]
	for k in worst:
		lines.append("%s\t%.2f\t%d" % [k, worst[k][0], worst[k][1]])
		print(lines[-1])
	_tsv("final/frame_to_frame.tsv", lines)
	# the four stills (best hit frame chosen with --hit_still)
	var hs := int(args.get("hit_still", "201"))
	var picks := [["01_warning_move_in_sun_with_its_shadow", int(round(T_STILL_01 * FPS))],
		["02_warning_move_under_the_torch_in_the_corridor", int(round(T_STILL_02 * FPS))],
		["03_kindle_light_on_the_corridor_at_7_5m", int(round(T_STILL_03 * FPS))],
		[args.get("hit_name", "04_side_on_at_its_nearest_under_the_torch_after_the_first_strike"), hs]]
	for pk in picks:
		_reset_clock()
		_run_to(pk[1])
		var im := await _save_still(pk[0], "final")
		if shot_dir != "":
			im.save_jpg(shot_dir.path_join(pk[0] + ".jpg"), 0.92)


func _lin(c: float) -> float:
	return c / 12.92 if c <= 0.04045 else pow((c + 0.055) / 1.055, 2.4)


func _lin_win(im: Image, at: Vector3, r: int) -> Vector3:
	var p := cam.unproject_position(at)
	var s := Vector3.ZERO
	var n := 0
	for y in range(int(p.y) - r, int(p.y) + r + 1):
		for x in range(int(p.x) - r, int(p.x) + r + 1):
			var c := im.get_pixel(clampi(x, 0, W - 1), clampi(y, 0, H - 1))
			s += Vector3(_lin(c.r), _lin(c.g), _lin(c.b))
			n += 1
	return s / n


# ---------------------------------------------------------------- stage A parts
# 1. The restaged clip, every `every` frames, for a contact sheet; and its key figures.
func _part_restage() -> void:
	var every := int(args.get("every", "6"))
	var n := int(round(CLIP_LEN * FPS))
	_reset_clock()
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("variants/restage"))
	for i in range(0, n, every):
		_run_to(i)
		await _draw()
		_world_image().save_png(out_dir.path_join("variants/restage/f_%04d.png" % i))
	var lines: Array = ["moment\tt_s\tframe\tedge_gap_m\twidth_px\twidth_pct\tmode"]
	for pick in [["first tell begins", 9.9], ["first tell held, at the lock", 10.2], ["first strike's end (missed)", 10.4], ["first kindle (frame after)", 325.0 / 30.0], ["second tell held, at the lock", 17.2], ["second strike's end (lands)", 17.4], ["second kindle (frame after)", 535.0 / 30.0], ["last frame", (n - 1) * DT]]:
		_reset_clock()
		_run_to(int(round(pick[1] * FPS)))
		var mk := await _mask()
		var wd := _width(mk)
		lines.append("%s\t%.2f\t%d\t%.2f\t%d\t%.0f\t%s" % [pick[0], t_now, frame - 1, _gap(fig_pos, _eye_at(t_now)), wd[0], wd[1], mode])
		print(lines[-1])
	_tsv("variants/restage/key_moments.tsv", lines)


# 3. Section B: v0 to v7 at gaps 6, 3 and 1 m from one eye in the corridor, torch only.
func _part_variants_b() -> void:
	var eye := Vector3(9.0, EYE_H, 0.45)
	var dir := "variants/B"
	var lines: Array = ["gap_m\tvariant\tsetting\tflank\tfloor_beside\twall_same_depth\tflank_over_floor\tflank_over_wall\tflank_window\twidth_pct"]
	for g in [[6.0, "walk", 0.25], [3.0, "bite", 0.2], [1.0, "bite", 0.55]]:
		var cd := float(g[0]) + PARTY_R + FIG_R
		var at := Vector3(eye.x - sqrt(cd * cd - 0.75 * 0.75), 0, -0.3)
		for v in ["v0", "v1", "v2", "v3", "v4", "v5", "v6", "v7"]:
			_set_variant(v)
			_stage_figure(at, _face(at, eye), g[1], g[2])
			_stage_eye(eye, _look_at_fig(eye, at), 1.0)
			await _draw()
			var im := _world_image()
			await _save_still("g%.0f_%s" % [g[0], v], dir)
			var mk := await _mask()
			var fl := _flank(im, mk)
			var flo := _floor_beside(im, at)
			var wal := _wall_beside(im, at)
			var wd := _width(mk)
			lines.append("%.1f\t%s\t%s\t%.1f\t%.1f\t%.1f\t%.2f\t%.2f\t%dpx/%d\t%.0f" % [g[0], v, VARIANT_NAMES[v], fl[0], flo, wal, fl[0] / maxf(flo, 0.1), fl[0] / maxf(wal, 0.1), fl[1], fl[2], wd[1]])
			print(lines[-1])
	_set_variant("v0")
	_tsv(dir + "/measures.tsv", lines)
	# v5's skin once in sun from still 01's view (the second tell, torch out), beside v0
	for v in ["v0", "v5"]:
		_set_variant(v)
		await _clip_still("sun_still01_view_%s" % v, 17.15, dir)
	_set_variant("v0")


# 8. One near still at a gap of 1.0 m, in sun (torch out) and under the torch, v0 and v6.
func _part_near() -> void:
	var dir := "variants/near"
	var eye_sun := Vector3(-1.6, EYE_H, -1.6)
	var eye_dark := Vector3(9.0, EYE_H, 0.45)
	for v in ["v0", "v6"]:
		_set_variant(v)
		var at := Vector3(-1.6 - 1.55, 0, -1.6 + 0.65)
		_stage_figure(at, _face(at, eye_sun), "bite", 0.55)
		_stage_eye(eye_sun, _look_at_fig(eye_sun, at), 0.0)
		await _save_still("near_1m_sun_%s" % v, dir)
		var at2 := Vector3(eye_dark.x - 1.526, 0, -0.3)
		_stage_figure(at2, _face(at2, eye_dark), "bite", 0.55)
		_stage_eye(eye_dark, _look_at_fig(eye_dark, at2), 1.0)
		await _save_still("near_1m_torch_%s" % v, dir)
	_set_variant("v0")


# 4. Section C: the door in the long wall at haze_blend_side 4.0 (as now), 1.0 and 0.5 m, from 20
# m and from 6 m inside, with the judgement's four checks; the hall rebuilt with a finer grid
# round the door for each (side / 4 within the band the fade touches).
func _part_hall_c() -> void:
	var dir := "variants/C"
	var lines: Array = ["side_m\tfrom_m\twall_1.5m_beside_frame\twall_4m_along\tdiff\tpale_band_m\tpale_ends_above_lintel_at_y\tfloor_1.5m_inside_door\ttriangles_door_wall_and_floor\textra_over_0.5m_grid"]
	for side in [4.0, 1.0, 0.5]:
		haze_side = side
		hall_fine = side / 4.0 if side < 2.0 else 0.0
		hall_tris = 0
		await _rebuild_world()
		var base := hall_tris_coarse
		for from in [20.0, 6.0]:
			_stage_figure(Vector3(-12, 0, -11) + HALL_O, 0.0, "fight", 0.0)
			_stage_eye(HALL_O + Vector3(0, EYE_H, -from), HALL_O + Vector3(0, 1.6, 0), 0.0)
			await _draw()
			var im := _world_image()
			await _save_still("door_side%.1f_from%.0fm" % [side, from], dir)
			var o := HALL_O + Vector3(0, 0, -0.01)
			var w15 := (_win(im, o + Vector3(-2.5, 1.5, 0), 6, 6) + _win(im, o + Vector3(2.5, 1.5, 0), 6, 6)) / 2.0
			var w4 := (_win(im, o + Vector3(-5.0, 1.5, 0), 6, 6) + _win(im, o + Vector3(5.0, 1.5, 0), 6, 6)) / 2.0
			var far := (_lum_at(im, o + Vector3(-8.0, 1.5, 0), 2) + _lum_at(im, o + Vector3(8.0, 1.5, 0), 2)) / 2.0
			var band := 0.0
			var x := 1.05
			while x < 8.0:
				var v := (_lum_at(im, o + Vector3(-x, 1.5, 0), 1) + _lum_at(im, o + Vector3(x, 1.5, 0), 1)) / 2.0
				if v - far <= 3.0:
					break
				band = x - 1.0
				x += 0.05
			var top := (_lum_at(im, o + Vector3(6.0, 4.0, 0), 2) + _lum_at(im, o + Vector3(-6.0, 4.0, 0), 2)) / 2.0
			var y := 3.05
			var ends := 3.0
			while y < 4.95:
				if _lum_at(im, o + Vector3(0, y, 0), 1) - top <= 3.0:
					break
				ends = y
				y += 0.05
			var fl := _win(im, HALL_O + Vector3(0, 0, -1.5), 12, 6)
			lines.append("%.1f\t%.0f\t%.1f\t%.1f\t%.1f\t%.2f\t%s\t%.1f\t%d\t%d" % [side, from, w15, w4, w15 - w4, band, ("%.2f" % ends) if ends < 4.95 else "reaches the ceiling", fl, hall_tris, hall_tris - base])
			print(lines[-1])
	haze_side = HAZE_SIDE
	hall_fine = 0.25
	await _rebuild_world()
	_tsv(dir + "/checks.tsv", lines)


# 5. Section F: the hit as decided beside the hit changed, frames 0 to 12 after the hit, in the
# corridor (cast 2, 10.8 s) and in sun (cast 3, 17.8 s), full and dim forms; with figures. Each
# figure is the burst's own part: the frame drawn with the burst less the same frame without it.
func _part_hit_f() -> void:
	var dir := "variants/F"
	var lines: Array = ["place\thit\tform\tfloor_rise_frame0\tfloor_rise_peak\tframe0_share_of_peak\tpeak_frame\tedges_L_R_at_peak\tdust_card_at_peak\tfire_card_px_across_frame0\tstruck_side_rise_at_peak"]
	for pl in [["corridor", 324], ["sun", 534]]:
		for h in ["decided", "changed"]:
			for fm in ["full", "dim"]:
				v_hit = h
				v_form = fm
				var rises: Array = []
				var data: Array = []
				var pts: Array = []
				for k in 13:
					_reset_clock()
					_run_to(int(pl[1]) + k)
					var at := fig_pos
					await _draw()
					var im := _world_image()
					im.save_png(out_dir.path_join("%s/%s_%s_%s_f%02d.png" % [dir, pl[0], h, fm, k]))
					var vis := [kindle.visible, fire_card.visible, dust_card.visible]
					fire_card.visible = false
					dust_card.visible = false
					await _draw()
					var iml := _world_image()
					kindle.visible = false
					await _draw()
					var im0 := _world_image()
					var mk := await _mask()
					if k == 0:
						pts = _floor_points(at, mk)
					var fl := 0.0
					for q: Vector3 in pts:
						fl += (_win(iml, q, 40, 12) - _win(im0, q, 40, 12)) / maxf(pts.size(), 1)
					rises.append(fl)
					var row := {"im": im, "im0": im0, "at": at, "vis": vis, "dpos": dust_card.global_position}
					# the struck side: the figure's flank lit by the burst's light (cards left out)
					row["flank"] = _flank(iml, mk)[0] - _flank(im0, mk)[0]
					data.append(row)
				var pk := 0
				for k in 13:
					if rises[k] > rises[pk]:
						pk = k
				var pr: Dictionary = data[pk]
				var eL := _px_win(pr["im"], 16, 200, 12) - _px_win(pr["im0"], 16, 200, 12)
				var eR := _px_win(pr["im"], W - 16, 200, 12) - _px_win(pr["im0"], W - 16, 200, 12)
				# the dust card at the peak, alone: drawn against not drawn
				var dd := "gone"
				if pr["vis"][2]:
					_reset_clock()
					_run_to(int(pl[1]) + pk)
					await _draw()
					var a1 := _world_image()
					dust_card.visible = false
					await _draw()
					var a0 := _world_image()
					dd = "%.1f" % absf(_win(a1, pr["dpos"], 16, 16) - _win(a0, pr["dpos"], 16, 16))
				# the fire card alone in frame 0
				_reset_clock()
				_run_to(int(pl[1]))
				await _draw()
				var f_on := _world_image()
				fire_card.visible = false
				await _draw()
				var f_off := _world_image()
				var across := _card_width(f_on, f_off)
				var fs: float = data[pk]["flank"]
				lines.append("%s\t%s\t%s\t%.1f\t%.1f\t%.2f\t%d\t%.1f / %.1f\t%s\t%d\t%.1f" % [pl[0], h, fm, rises[0], rises[pk], rises[0] / maxf(rises[pk], 0.1), pk, eL, eR, dd, across, fs])
				print(lines[-1])
	v_hit = "decided"
	v_form = ""
	_tsv(dir + "/figures.tsv", lines)


# Floor points 0.9 m round the feet whose 40 by 12 window lies in the frame, off the figure.
func _floor_points(at: Vector3, mask: Image) -> Array:
	var out: Array = []
	for i in 8:
		var a := TAU * i / 8.0
		var q := at + Vector3(sin(a), 0, cos(a)) * 0.9
		if cam.is_position_behind(q):
			continue
		var pp := cam.unproject_position(q)
		if pp.x < 22 or pp.x > W - 22 or pp.y < 8 or pp.y > H - 8:
			continue
		if mask.get_pixel(int(pp.x), int(pp.y)).v < 0.5:
			continue
		out.append(q)
	return out


func _px_win(im: Image, cx: int, cy: int, r: int) -> float:
	var s := 0.0
	var n := 0
	for y in range(cy - r / 2, cy + r / 2):
		for x in range(cx - r / 2, cx + r / 2):
			s += im.get_pixel(clampi(x, 0, W - 1), clampi(y, 0, H - 1)).get_luminance()
			n += 1
	return s / n * 255.0


# The widest row of pixels the fire card changes by 20 in 255 or more (frame 0, card on and off).
func _card_width(on: Image, off: Image) -> int:
	var best := 0
	for y in range(0, H, 2):
		var mn := W
		var mx := -1
		for x in W:
			if (on.get_pixel(x, y).get_luminance() - off.get_pixel(x, y).get_luminance()) * 255.0 > 20.0:
				mn = mini(mn, x)
				mx = maxi(mx, x)
		best = maxi(best, mx - mn + 1)
	return best


# 6. Section G: still 01 (the second tell, in sun) with the torch out, and the creature's shadow and
# the garden wall's at one distance from the eye; also with the torch on, as the first pass had it.
func _part_shadow_g() -> void:
	var dir := "variants/G"
	var lines: Array = ["torch\tcreature_shadow_darkest_keeps\tits_distance_m\twall_shadow_keeps_at_that_distance\twall_sample_distance_m\tcore_width_m"]
	for te in [0.0, 1.0]:
		_reset_clock()
		_run_to(int(round(17.15 * FPS)))
		torch_force = te
		_place_torch(cam.global_position, 1.0)
		await _save_still("still01_torch_%s" % ("out" if te == 0.0 else "on"), dir)
		var mask := await _mask()
		await _draw()
		var on := _world_image()
		var caster: MeshInstance3D = fig["caster"]
		caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		RenderingServer.global_shader_parameter_set("skirt_c", Vector4(0, -100, 0, 0))
		await _draw()
		var off := _world_image()
		caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		_feet()
		var kmin := 1.0
		var kp := Vector2i.ZERO
		var dark_px := 0
		for y in range(3, H - 3, 2):
			for x in range(3, W - 3, 2):
				if mask.get_pixel(x, y).v < 0.5:
					continue
				var so := 0.0
				var sf := 0.0
				for dy in range(-2, 3):
					for dx in range(-2, 3):
						so += on.get_pixel(x + dx, y + dy).get_luminance()
						sf += off.get_pixel(x + dx, y + dy).get_luminance()
				var k := so / maxf(sf, 0.1)
				if k < kmin:
					kmin = k
					kp = Vector2i(x, y)
		# the darkest point's place on the ground, and its distance from the eye
		var org := cam.project_ray_origin(Vector2(kp))
		var dv := cam.project_ray_normal(Vector2(kp))
		var gp := org + dv * (-org.y / dv.y)
		var dist := (gp - cam.global_position).length()
		# the core's width: along the row through the darkest point, the run kept under kmin + 0.1
		var run := 0
		for x in range(0, W):
			var so2 := on.get_pixel(x, kp.y).get_luminance()
			var sf2 := off.get_pixel(x, kp.y).get_luminance()
			if mask.get_pixel(x, kp.y).v >= 0.5 and so2 / maxf(sf2, 0.001) < kmin + 0.1:
				run += 1
		var p0 := cam.project_ray_origin(Vector2(kp.x, kp.y))
		var p1n := cam.project_ray_normal(Vector2(kp.x + run, kp.y))
		var g1 := p0 + p1n * (-p0.y / p1n.y)
		var core := (g1 - gp).length()
		# the garden wall's shadow (beside it at z 2.4, x -9.5 to -3.2) at the same distance
		var best := Vector3.ZERO
		var bd := 99.0
		var x2 := -9.5
		while x2 <= -3.2:
			var q := Vector3(x2, 0, 2.4)
			var dq := (q - cam.global_position).length()
			if absf(dq - dist) < bd:
				bd = absf(dq - dist)
				best = q
			x2 += 0.1
		var keep := -1.0
		if not cam.is_position_behind(best):
			var pq := cam.unproject_position(best)
			if pq.x > 4 and pq.x < W - 4 and pq.y > 4 and pq.y < H - 4:
				keep = _lum_at(on, best, 3) / maxf(_lum_at(on, best + Vector3(0, 0, -1.5), 3), 0.1)
		lines.append("%s\t%.3f\t%.2f\t%.3f\t%.2f\t%.2f" % ["out" if te == 0.0 else "on", kmin, dist, keep, (best - cam.global_position).length(), core])
		print(lines[-1])
	torch_force = -1.0
	# the same two shadows at one distance from the eye, staged: the creature in its tell pose in
	# sun near the garden wall, the eye placed so the creature's shadow and the wall's baked shadow
	# lie about 4 m from it, torch out
	var c := Vector3(-4.0, 0, 0.6)
	var eye := Vector3(-7.2, EYE_H, -1.8)
	_stage_figure(c, _face(c, eye), "bite", 0.2)
	torch_force = 0.0
	_stage_eye(eye, Vector3(-5.35, 0.3, 1.15), 0.0)
	await _save_still("staged_both_shadows_4m", dir)
	var mask2 := await _mask()
	await _draw()
	var on2 := _world_image()
	var caster2: MeshInstance3D = fig["caster"]
	caster2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RenderingServer.global_shader_parameter_set("skirt_c", Vector4(0, -100, 0, 0))
	await _draw()
	var off2 := _world_image()
	caster2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	_feet()
	var km := 1.0
	var kq := Vector2i.ZERO
	for y in range(3, H - 3, 2):
		for x in range(3, W - 3, 2):
			if mask2.get_pixel(x, y).v < 0.5:
				continue
			var so := 0.0
			var sf := 0.0
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					so += on2.get_pixel(x + dx, y + dy).get_luminance()
					sf += off2.get_pixel(x + dx, y + dy).get_luminance()
			if so / maxf(sf, 0.1) < km:
				km = so / maxf(sf, 0.1)
				kq = Vector2i(x, y)
	var o2 := cam.project_ray_origin(Vector2(kq))
	var n2 := cam.project_ray_normal(Vector2(kq))
	var g2 := o2 + n2 * (-o2.y / n2.y)
	var sw := Vector3(-7.0, 0, 2.2)
	var su := Vector3(-4.5, 0, 1.1)
	var wk := _lum_at(on2, sw, 3) / maxf(_lum_at(on2, su, 3), 0.1)
	lines.append("staged, out\t%.3f\t%.2f\t%.3f\t%.2f / sunlit sample %.2f\t" % [km, (g2 - eye).length(), wk, (sw - eye).length(), (su - eye).length()])
	print(lines[-1])
	torch_force = -1.0
	_tsv(dir + "/shadow.tsv", lines)


# 7. H 4: still 04 with the fade as decided (a straight ramp over 4 m) beside it eased (smoothstep
# over the same 4 m), and the wall's value along its length at 1 m up; H 5: the corridor with the
# torch 0.4 m right of and 0.3 m below the eye, beside the torch at the eye (0.1 m below it).
func _part_line_h() -> void:
	var dir := "variants/H"
	var lines: Array = ["fade\tx_m\tleft_wall_1m\tright_wall_1m"]
	for ease in [false, true]:
		fade_ease = ease
		await _rebuild_world()
		_reset_clock()
		_run_to(int(round(T_STILL_04 * FPS)))
		var im := await _save_still("still04_fade_%s" % ("eased" if ease else "straight"), dir)
		await _draw()
		var wi := _world_image()
		var x := 0.6
		while x <= 9.0:
			lines.append("%s\t%.1f\t%.1f\t%.1f" % ["eased" if ease else "straight", x, _lum_at(wi, Vector3(x, 1.0, -COR_HW + 0.01), 1), _lum_at(wi, Vector3(x, 1.0, COR_HW - 0.01), 1)])
			x += 0.2
	fade_ease = false
	await _rebuild_world()
	_tsv(dir + "/wall_profile.tsv", lines)
	for off in [["at_eye", Vector3(0, -0.1, 0)], ["right_0.4_down_0.3", Vector3(0.4, -0.3, 0)]]:
		torch_off_eye = off[1]
		await _clip_still("corridor_tell_torch_%s" % off[0], 10.2, dir)
		var eye := Vector3(9.0, EYE_H, 0.45)
		var at := Vector3(eye.x - 2.9, 0, -0.3)
		_stage_figure(at, _face(at, eye), "bite", 0.2)
		_stage_eye(eye, _look_at_fig(eye, at), 1.0)
		await _save_still("corridor_staged_3m_torch_%s" % off[0], dir)
	torch_off_eye = Vector3(0, -0.1, 0)


# For the skin script (tools/skin_v5.py): each triangle's UVs and its heaviest bone, as JSON.
func _uvdump() -> void:
	var mi: MeshInstance3D = fig["mesh"]
	var skel: Skeleton3D = fig["skel"]
	var arr := mi.mesh.surface_get_arrays(0)
	var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var vx: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var bones = arr[Mesh.ARRAY_BONES]
	var wts = arr[Mesh.ARRAY_WEIGHTS]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var per: int = wts.size() / vx.size()
	var names := []
	for b in skel.get_bone_count():
		names.append(skel.get_bone_name(b))
	var out := {"bones": names, "uv": [], "bone": [], "pos": [], "tri": Array(idx)}
	for i in vx.size():
		var best := 0
		var bw := -1.0
		for k in per:
			if float(wts[i * per + k]) > bw:
				bw = float(wts[i * per + k])
				best = int(bones[i * per + k])
		out["uv"].append([uv[i].x, uv[i].y])
		out["bone"].append(best)
		out["pos"].append([vx[i].x, vx[i].y, vx[i].z])
	var f := FileAccess.open(args.get("dump", "/tmp/uv.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(out))
	f.close()
	print("uvdump: %d vertices, %d triangles, %d weights each" % [vx.size(), idx.size() / 3, per])




func _posecheck2() -> void:
	var skel: Skeleton3D = fig["skel"]
	for t in [10.2, 16.5, 17.2]:
		_reset_clock()
		_run_to(int(round(t * FPS)))
		var r: Node3D = fig["root"]
		var hip := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("hips")).origin
		var ch := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("chest")).origin
		var hd := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("jaw_01")).origin
		var d := ch - hip
		var e := hd - ch
		print("t %.2f mode %s: root yaw %.1f, body yaw %.1f, head-to-jaw yaw %.1f, to eye %.1f" % [t, mode, rad_to_deg(r.rotation.y), rad_to_deg(atan2(d.x, d.z)), rad_to_deg(atan2(e.x, e.z)), _face(r.position, cam.global_position)])
