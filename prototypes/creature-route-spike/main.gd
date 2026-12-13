# PROTOTYPE - NOT FOR PRODUCTION
# Creature route spike: ONE creature (the Needlejaw) made three ways, staged in the owner's look's
# torch-lit corridor and sunlit court (copied from prototypes/owners-look-spike/, the place
# unchanged), so the owner can pick a route from pictures side by side.
#   route a: the service's model kept at fidelity (15,000 triangles, 1024 px texture, filtered and
#            mipmapped), drawn with a plain soft lit material (shaders/char_lit.gdshader) that takes
#            the place's light, the sun and its shadow, and the torch
#   route b: pre-rendered sprites of route a's model (8 directions), a camera-facing billboard
#            locked to the up axis, tinted by the light where it stands, a soft blob shadow
#   route c: the owner's picture through tools/route_c.py, then drawn as route a
# The world code between the "copied" markers is the owner's look's main.gd, unchanged.
#
# Run (from this folder, see README.md):
#   timeout 600 xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 \
#     --rendering-method gl_compatibility -- --route a|b|c --part stills|clip|clipsheet|bake \
#     --out <scratch dir> [--shots <dir>]
extends Node

const FPS := 30.0
const DT := 1.0 / FPS
const W := 960
const H := 540
const SUN_UP_DEG := 50.0
const HAZE_DAY := Vector3(0.690, 0.715, 0.655)
const HAZE_FAR_RGB := Vector3(0.830, 0.845, 0.790)
const HAZE_DARK := Vector3(0.03, 0.03, 0.035)
const HAZE_BLEND := 4.0
const HAZE_SIDE := 1.0
const HAZE_FAR := 60.0
const TORCH_RGB := Color(1.0, 0.86, 0.68)
const EYE_H := 1.6
const VIEW_FOV := 60.0
const SUN_BAKE := 0.42
const SHADE_BAKE := 0.14
const PICK_KEEP := Vector3(0.1125, 0.12, 0.135)
const COR_LEN := 24.0
const COR_HW := 1.5
const COR_H := 3.0
const HALL_O := Vector3(0, 0, 300)

var args := {}
var out_dir := ""
var shot_dir := ""
var route := "a"
var sub: SubViewport
var world: Node3D
var cam: Camera3D
var sun: DirectionalLight3D
var torch: OmniLight3D
var to_sun := Vector3.UP
var tex := {}
var boxes: Array = []
var world_nodes: Array = []
var haze_side := HAZE_SIDE
var fade_ease := false
var hall_fine := 0.0
var hall_tris := 0
var hall_tris_coarse := 0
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
	shot_dir = args.get("shots", "")
	route = args.get("route", "a")
	for d in [out_dir, shot_dir]:
		if d != "":
			DirAccess.make_dir_recursive_absolute(d)
	var feet_image := Image.create(16, 2, false, Image.FORMAT_RGBAF)
	var feet_tex := ImageTexture.create_from_image(feet_image)
	RenderingServer.global_shader_parameter_add("haze_colour", RenderingServer.GLOBAL_VAR_TYPE_VEC3, HAZE_DAY)
	RenderingServer.global_shader_parameter_add("haze_far", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, HAZE_FAR)
	RenderingServer.global_shader_parameter_add("mover_feet", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, feet_tex)
	RenderingServer.global_shader_parameter_add("mover_count", RenderingServer.GLOBAL_VAR_TYPE_INT, 0)
	RenderingServer.global_shader_parameter_add("patch_on", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	RenderingServer.global_shader_parameter_add("patch_reach_h", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.5)
	RenderingServer.global_shader_parameter_add("skirt_c", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(0, -100, 0, 0))
	RenderingServer.global_shader_parameter_add("skirt_ax", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(1, 0, 1, 1))
	RenderingServer.global_shader_parameter_add("skirt_inner", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.3)
	RenderingServer.set_default_clear_color(Color(HAZE_FAR_RGB.x, HAZE_FAR_RGB.y, HAZE_FAR_RGB.z))
	for n in ["paving", "dressed", "earth", "moss", "rubble"]:
		tex[n] = _tex("res://textures/%s.png" % n)
	tex["sky"] = _tex("res://textures/sky.jpg", false)
	var part: String = args.get("part", "stills")
	if part == "bake":
		await _part_bake()
		get_tree().quit()
		return
	_viewport()
	_sun()
	_world()
	cam = Camera3D.new()
	cam.fov = VIEW_FOV
	cam.near = 0.05
	cam.far = 900.0
	world.add_child(cam)
	cam.make_current()
	torch = _omni(Vector3.ZERO, 1.0, 10.0, TORCH_RGB)
	_make_creature()
	print("renderer ", RenderingServer.get_current_rendering_method(), " | ", RenderingServer.get_video_adapter_name(), " | route ", route)
	if part == "stills":
		await _part_stills()
	elif part == "clip":
		await _part_clip()
	elif part == "clipsheet":
		await _part_clipsheet()
	print("done")
	get_tree().quit()


# ======================================================== copied from prototypes/owners-look-spike/main.gd (unchanged)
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


# ======================================================== end of the copied world code


# ---------------------------------------------------------------- the creature (routes a, b, c)
const IDLE_CLIP := "wolf_idle_fight"   # picked from the library clips (see README)
const TELL_RISE := 0.45                # the warning move rises over this, then holds
const BITE_STRIKE := 0.13              # the bite snaps forward over this ...
const BITE_HOLD := 0.10                # ... holds ...
const BITE_BACK := 0.55                # ... and draws back over this
const BITE_LUNGE := 0.75               # metres forward at the strike
# the warning move: extra pitch (degrees, about the creature's own side axis; minus lifts) per bone
const TELL_PITCH := {"spine_03": -6.0, "chest": -12.0, "neck_01": -22.0, "neck1": -18.0, "neck2": -12.0, "head": 45.0}
# the head turns back down against the raised neck so the snout points at the party (about 25 deg up)
const STRIKE_PITCH := {"spine_03": 3.0, "chest": 5.0, "neck_01": 12.0, "neck1": 9.0, "neck2": 6.0, "head": -30.0}
const TELL_PITCH_A := {"spine_03": -6.0, "chest": -12.0, "neck_01": -22.0, "neck1": 16.0}
const STRIKE_PITCH_A := {"spine_03": 3.0, "chest": 5.0, "neck_01": 12.0, "neck1": -10.0}
const JAW_OPEN := {"jaw": 28.0}       # route c's rig has a jaw bone: it gapes in the warning and snaps shut on the strike (route a has none)
const WALK_RATE := 1.5                 # the walk clip played this much faster in the clip (and carried faster to match)
const CASTER_GROW := -0.012           # metres along the normal (see _make_3d)
const BREATH := 2.6                    # the idle's breathing period (seconds)
const BLOB_SIZE := Vector2(0.75, 2.1)  # the soft dark blob: across, along (metres)

var cr := {}
var clipdata := {}
var walk_speed := 1.0
var cr_pos := Vector3.ZERO
var cr_yaw := 0.0
var cr_lunge := 0.0
var cr_action := "idle"
var cr_t := 0.0
var spr := {}        # route b: sheets and their layout


func _make_creature() -> void:
	if route == "b":
		_make_sprite()
	else:
		cr = _make_3d("res://model/needlejaw_%s.glb" % route, "res://data/clips_%s.json" % route, world)
	_make_blob()


func _make_3d(glb: String, clips_json: String, parent: Node3D) -> Dictionary:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_file(ProjectSettings.globalize_path(glb), st)
	if err != OK:
		push_error("could not read " + glb)
	var root: Node3D = doc.generate_scene(st)
	parent.add_child(root)
	var skel: Skeleton3D = root.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D = root.find_children("*", "MeshInstance3D", true, false)[0]
	var src := mi.get_active_material(0) as BaseMaterial3D
	var img: Image = src.albedo_texture.get_image()
	img.decompress()
	img.convert(Image.FORMAT_RGB8)
	img.generate_mipmaps()
	var skin := ImageTexture.create_from_image(img)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/char_lit.gdshader")
	m.set_shader_parameter("skin_tex", skin)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# the sun's shadow comes from a copy drawn only into the shadow map, shrunk a little so the
	# creature's own surface is not shaded by itself where the sun's bias is 0 (the place's setting)
	var caster: MeshInstance3D = mi.duplicate()
	mi.get_parent().add_child(caster)
	var cm := ShaderMaterial.new()
	cm.shader = load("res://shaders/char_shadow_grow.gdshader")
	cm.set_shader_parameter("grow", CASTER_GROW)
	caster.material_override = cm
	caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	for old in root.find_children("*", "AnimationPlayer", true, false):
		old.queue_free()
	var ap := AnimationPlayer.new()
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	root.add_child(ap)
	ap.root_node = NodePath("..")
	var lib := AnimationLibrary.new()
	var sp := str(root.get_path_to(skel))
	var cd: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(clips_json))["clips"]
	for c in cd:
		lib.add_animation("walk" if c == "Walking" else c, _service_clip(skel, sp, cd[c], c == "Walking"))
	var rest_an := Animation.new()
	rest_an.length = 0.1
	for bi in skel.get_bone_count():
		var tr := rest_an.add_track(Animation.TYPE_ROTATION_3D)
		rest_an.track_set_path(tr, NodePath(sp + ":" + skel.get_bone_name(bi)))
		rest_an.rotation_track_insert_key(tr, 0.0, skel.get_bone_rest(bi).basis.get_rotation_quaternion())
		var tp := rest_an.add_track(Animation.TYPE_POSITION_3D)
		rest_an.track_set_path(tp, NodePath(sp + ":" + skel.get_bone_name(bi)))
		rest_an.position_track_insert_key(tp, 0.0, skel.get_bone_rest(bi).origin)
	lib.add_animation("RESET_POSE", rest_an)
	ap.add_animation_library("", lib)
	var d := {"root": root, "skel": skel, "ap": ap, "mesh": mi, "mat": m, "tris": mi.mesh.get_faces().size() / 3,
		"tex": img.get_width()}
	clipdata = cd
	walk_speed = _measure_walk(d)
	print("creature %s: %d triangles, texture %d px, %d joints, clips %s, walk %.2f m/s" % [glb, d["tris"], d["tex"],
		skel.get_bone_count(), cd.keys(), walk_speed])
	return d


# The service's clips as given (joint rotations and translations), but the root's track is moved
# along the ground so its first key sits on the root's rest place; a clip that is not the walk keeps
# its first key's place throughout (no drifting off), only its height moves.
func _service_clip(skel: Skeleton3D, sp: String, c: Dictionary, loop: bool) -> Animation:
	var rest_root := skel.get_bone_rest(skel.find_bone("root")).origin
	var an := Animation.new()
	an.length = float(c["length"])
	an.loop_mode = Animation.LOOP_LINEAR if loop or c["length"] < 2.5 else Animation.LOOP_NONE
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
			var p0: Array = t["translation"]["v"][0]
			for i in t["translation"]["t"].size():
				var p: Array = t["translation"]["v"][i]
				var v := Vector3(p[0], p[1], p[2])
				if bone == "root":
					v = Vector3(rest_root.x + (p[0] - p0[0]) * (1.0 if loop else 0.0), p[1], rest_root.z + (p[2] - p0[2]) * (1.0 if loop else 0.0))
				an.position_track_insert_key(tp, float(t["translation"]["t"][i]), v)
	return an


# The walk's planted-foot speed, so the figure is carried at the speed its feet travel.
func _measure_walk(d: Dictionary) -> float:
	var skel: Skeleton3D = d["skel"]
	var ap: AnimationPlayer = d["ap"]
	var toe := skel.find_bone("frontToe.L")
	var ln: float = ap.get_animation("walk").length
	var n := 60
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
	if cnt > 0 and v / cnt > 0.1:
		return v / cnt
	return 1.0


# Turns a bone about the creature's own side axis (skeleton space x), keeping its children with it.
func _pitch_bone(skel: Skeleton3D, bone_name: String, deg: float) -> void:
	var b := skel.find_bone(bone_name)
	if b < 0 or absf(deg) < 0.01:
		return
	var p := skel.get_bone_parent(b)
	var gp := skel.get_bone_global_pose(p) if p >= 0 else Transform3D()
	var gb := skel.get_bone_global_pose(b)
	var nb := Basis(Vector3.RIGHT, deg_to_rad(deg)) * gb.basis.orthonormalized()
	skel.set_bone_pose_rotation(b, (gp.basis.orthonormalized().inverse() * nb).get_rotation_quaternion())


func _ease(x: float) -> float:
	return smoothstep(0.0, 1.0, clampf(x, 0.0, 1.0))


func _bite_len() -> float:
	return BITE_STRIKE + BITE_HOLD + BITE_BACK


# What the bite does at time t: (share of the strike pitch against the tell pitch, lunge share).
# s = 0 is the held warning move; s = 1 the strike; it ends back at the fighting stance.
func _bite_shape(t: float) -> Vector3:
	if t < BITE_STRIKE:
		var e := _ease(t / BITE_STRIKE)
		return Vector3(1.0 - e, e, e)
	if t < BITE_STRIKE + BITE_HOLD:
		return Vector3(0.0, 1.0, 1.0)
	var e2 := _ease((t - BITE_STRIKE - BITE_HOLD) / BITE_BACK)
	return Vector3(0.0, 1.0 - e2, 1.0 - e2)   # tell share, strike share, lunge share


# Poses the 3D figure: action idle | walk | tell | bite at its own time t (seconds).
func _pose3d(d: Dictionary, action: String, t: float) -> float:
	var ap: AnimationPlayer = d["ap"]
	var skel: Skeleton3D = d["skel"]
	var lunge := 0.0
	if action == "walk":
		ap.play("walk", 0.0)
		ap.seek(fmod(t, ap.get_animation("walk").length), true)
		return 0.0
	# the stance is the model's own pose (as generated, the way the picture drew it), breathing; the
	# library's idles crouch it with the head down, which hid the jaw (see README)
	ap.play("RESET_POSE", 0.0)
	ap.seek(0.0, true)
	var br := sin(TAU * t / BREATH)
	if action == "idle":
		_pitch_bone(skel, "chest", -1.2 * br)
		_pitch_bone(skel, "neck_01", 1.5 * br)
		_pitch_bone(skel, "head", -1.0 * br)
		return 0.0
	var tell := 0.0
	var strike := 0.0
	if action == "tell":
		tell = _ease(t / TELL_RISE)
	elif action == "bite":
		var b := _bite_shape(t)
		tell = b.x
		strike = b.y
		lunge = b.z * BITE_LUNGE
	# route a's rig puts the skull base at neck1 and runs neck2 and head down the snout, so it needs its own table
	var tp: Dictionary = TELL_PITCH_A if skel.find_bone("neck_04") < 0 else TELL_PITCH
	var sp: Dictionary = STRIKE_PITCH_A if skel.find_bone("neck_04") < 0 else STRIKE_PITCH
	for bn in tp:
		_pitch_bone(skel, bn, tp[bn] * tell + sp[bn] * strike)
	for bn in JAW_OPEN:
		_pitch_bone(skel, bn, JAW_OPEN[bn] * tell)
	return lunge


# ---------------------------------------------------------------- route b: the sprite figure
const SPR_DIRS := 8
const SPR_CELL := Vector2i(576, 288)   # one frame in the sheet (pixels) ...
const SPR_CELL_M := Vector2(2.4, 1.2)  # ... and what it covers (metres): 240 px a metre
const SPR_ELEV := 12.0                 # the sprite camera looks down this many degrees
const SPR_GROUND := 0.80               # the creature's foot point sits this far down the frame
const SPR_SS := 3                      # rendered at 3 times the frame and filtered down
const SPR_ACTIONS := {"idle": 6, "walk": 8, "tell": 6, "bite": 6}


func _make_sprite() -> void:
	var quad := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(SPR_CELL_M.x, SPR_CELL_M.y / cos(deg_to_rad(SPR_ELEV)))
	qm.center_offset = Vector3(0, qm.size.y * (0.5 - (1.0 - SPR_GROUND)), 0)
	quad.mesh = qm
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/sprite_billboard.gdshader")
	quad.material_override = m
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(quad)
	var sheets := {}
	for a in SPR_ACTIONS:
		var im := Image.load_from_file(ProjectSettings.globalize_path("res://sprites/needlejaw_b_%s.png" % a))
		im.generate_mipmaps()
		sheets[a] = ImageTexture.create_from_image(im)
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://sprites/needlejaw_b.json"))
	walk_speed = float(meta["walk_speed"])
	spr = {"sheets": sheets, "meta": meta}
	cr = {"quad": quad, "mat": m}
	print("sprites: cell %s, %d directions, frames %s, walk %.2f m/s" % [SPR_CELL, SPR_DIRS, SPR_ACTIONS, walk_speed])


# The frame (column) of an action at its time t, as the bake sampled it.
func _spr_frame(action: String, t: float) -> int:
	var n: int = SPR_ACTIONS[action]
	var meta: Dictionary = spr["meta"] if not spr.is_empty() else {}
	if action == "idle":
		var ln := BREATH
		return int(floor(fmod(t, ln) / ln * n)) % n
	if action == "walk":
		var lw := float(meta.get("walk_len", 0.67))
		return int(floor(fmod(t, lw) / lw * n)) % n
	if action == "tell":
		return clampi(int(round(_ease(t / TELL_RISE) * (n - 1))), 0, n - 1)
	# bite: frames 0..n-1 are the bake's sample times (see _bite_times)
	var times := _bite_times()
	var best := 0
	for i in times.size():
		if t >= times[i] - 0.001:
			best = i
	return best


func _bite_times() -> Array:
	return [0.0, BITE_STRIKE * 0.5, BITE_STRIKE, BITE_STRIKE + BITE_HOLD + BITE_BACK * 0.3, BITE_STRIKE + BITE_HOLD + BITE_BACK * 0.65, _bite_len()]


func _bake_time(action: String, i: int, d: Dictionary) -> float:
	var n: int = SPR_ACTIONS[action]
	var ap: AnimationPlayer = d["ap"]
	if action == "idle":
		return BREATH * (i + 0.5) / n
	if action == "walk":
		return ap.get_animation("walk").length * (i + 0.5) / n
	if action == "tell":
		# frame i shows the rise at share i / (n - 1); invert the ease by search
		var want := float(i) / (n - 1)
		var tt := 0.0
		while _ease(tt / TELL_RISE) < want - 0.001 and tt < TELL_RISE:
			tt += 0.001
		return tt
	return _bite_times()[i]


# ---------------------------------------------------------------- the blob shadow (both routes)
func _make_blob() -> void:
	var blob := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = BLOB_SIZE
	blob.mesh = pm
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/blob_shadow.gdshader")
	blob.material_override = m
	blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(blob)
	cr["blob"] = blob
	cr["blob_mat"] = m


# ---------------------------------------------------------------- placing and lighting it each frame
func _put(pos: Vector3, yaw_deg: float, action: String, t: float) -> void:
	cr_pos = pos
	cr_yaw = deg_to_rad(yaw_deg)
	cr_action = action
	cr_t = t
	var fwd := Vector3(sin(cr_yaw), 0, cos(cr_yaw))
	var lunge := 0.0
	if action == "bite":
		lunge = _bite_shape(t).z * BITE_LUNGE
	var at := pos + fwd * lunge
	var room := _room(at + Vector3(0, 0.05, 0))
	var sh := _bake(at, Vector3.UP, 0.0)
	var sun_add := (sun_bake - SHADE_BAKE) if room == "" else 0.0
	var in_sun := 0.0
	if room == "":
		in_sun = _s(at + Vector3(0, 0.3, 0), Vector3.UP)
	var hz := _haze_at_air(at + Vector3(0, 0.3, 0))
	var mat: ShaderMaterial = cr["mat"]
	mat.set_shader_parameter("shade_light", Vector3(sh.r, sh.g, sh.b))
	mat.set_shader_parameter("sun_light", Vector3(sun_add * 1.04, sun_add, sun_add * 0.92))
	if route == "b":
		var quad: MeshInstance3D = cr["quad"]
		quad.position = at
		quad.set_instance_shader_parameter("haze_colour", hz)
		var eye := cam.global_position
		var to_eye := eye - at
		quad.rotation = Vector3(0, atan2(to_eye.x, to_eye.z), 0)
		var rel := wrapf(atan2(to_eye.x, to_eye.z) - cr_yaw, 0.0, TAU)
		var dir := int(round(rel / (TAU / SPR_DIRS))) % SPR_DIRS
		var col := _spr_frame(action, t)
		var n: int = SPR_ACTIONS[action]
		mat.set_shader_parameter("sheet", spr["sheets"][action])
		mat.set_shader_parameter("cell", Vector4(float(col) / n, float(dir) / SPR_DIRS, 1.0 / n, 1.0 / SPR_DIRS))
	else:
		var root: Node3D = cr["root"]
		root.position = at
		root.rotation = Vector3(0, cr_yaw, 0)
		_pose3d(cr, action, t)
		var mi: MeshInstance3D = cr["mesh"]
		mi.set_instance_shader_parameter("haze_colour", hz)
	# the blob: full in shade, light where the sun's own shadow already lies (route a's real shadow)
	var blob: MeshInstance3D = cr["blob"]
	blob.position = at + Vector3(0, 0.012, 0)
	blob.rotation = Vector3(0, cr_yaw, 0)
	var strength := 0.55 if route == "b" else 0.35
	if route != "b":
		strength *= 1.0 - 0.8 * in_sun
	(cr["blob_mat"] as ShaderMaterial).set_shader_parameter("strength", strength)


func _look(eye: Vector3, at: Vector3, torch_on: float) -> void:
	cam.look_at_from_position(eye, at)
	torch.position = eye + Vector3(0, -0.1, 0)
	torch.light_energy = torch_on
	torch.visible = torch_on > 0.0


func _draw() -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw


func _shown_image() -> Image:
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	return im


func _world_image() -> Image:
	var im := sub.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	return im


# ---------------------------------------------------------------- the four stills
const STILLS := [
	# name, creature place, facing (deg), action, its time, eye, look at, torch
	["1_side_on_2m_torch_corridor", Vector3(6.0, 0, 0.7), -90.0, "idle", 0.4, Vector3(6.0, 1.6, -1.3), Vector3(6.0, 0.3, 0.7), 1.0],
	["2_three_quarter_4m_sun_court", Vector3(-7.0, 0, -3.0), 8.0, "idle", 0.4, Vector3(-3.8, 1.6, -0.6), Vector3(-6.8, 0.3, -3.2), 0.0],
	["3_warning_move_2_5m_corridor", Vector3(6.5, 0, 0.25), 58.0, "tell", 1.0, Vector3(9.0, 1.6, 0.0), Vector3(6.6, 0.45, 0.15), 1.0],
	["4_walk_8m_court", Vector3(-9.0, 0, -4.0), 130.0, "walk", 0.2, Vector3(-2.0, 1.6, 0.0), Vector3(-9.0, 0.3, -4.0), 0.0],
]


func _part_stills() -> void:
	for s in STILLS:
		_look(s[5], s[6], s[7])
		_put(s[1], s[2], s[3], s[4])
		await _draw()
		await _draw()
		var im := _world_image()
		im.resize(1920, 1080, Image.INTERPOLATE_BILINEAR)   # the window's own smoothing up, done here so the screen size does not matter
		var nm: String = "%s_%s" % [route.to_upper(), s[0]]
		if out_dir != "":
			im.save_png(out_dir.path_join(nm + ".png"))
		if shot_dir != "":
			im.save_jpg(shot_dir.path_join(nm + ".jpg"), 0.9)
		print("still ", nm, " gap %.2f m" % Vector2(s[5].x - s[1].x, s[5].z - s[1].z).length())


# ---------------------------------------------------------------- the clip: it walks in, warns, bites
const CLIP_EYE := Vector3(9.0, 1.6, 0.0)
const CLIP_FROM := Vector3(1.6, 0, -0.35)
const CLIP_TO := Vector3(6.5, 0, 0.0)
const CLIP_PAUSE := 0.4      # idle after the walk, before the warning
const CLIP_TELL_HOLD := 0.55
const CLIP_END_HOLD := 0.9


func _clip_plan() -> Dictionary:
	var dist := CLIP_FROM.distance_to(CLIP_TO)
	var t_walk := dist / (walk_speed * WALK_RATE)
	var t1 := t_walk + CLIP_PAUSE
	var t2 := t1 + TELL_RISE + CLIP_TELL_HOLD
	var t3 := t2 + _bite_len()
	return {"walk": t_walk, "tell": t1, "bite": t2, "end": t3 + CLIP_END_HOLD}


func _clip_at(t: float) -> void:
	var pl := _clip_plan()
	var yaw := rad_to_deg(atan2(CLIP_TO.x - CLIP_FROM.x, CLIP_TO.z - CLIP_FROM.z))
	var pos: Vector3
	var action := "walk"
	var at := t
	if t < pl["walk"]:
		pos = CLIP_FROM.lerp(CLIP_TO, t / pl["walk"])
		at = t * WALK_RATE   # the walk clip sped up, carried at its feet's speed times the same
	else:
		pos = CLIP_TO
		if t < pl["tell"]:
			action = "idle"
			at = t - pl["walk"]
		elif t < pl["bite"]:
			action = "tell"
			at = t - pl["tell"]
		elif t < pl["bite"] + _bite_len():
			action = "bite"
			at = t - pl["bite"]
		else:
			action = "idle"
			at = t - pl["bite"] - _bite_len()
	_put(pos, yaw, action, at)
	var head := cr_pos + Vector3(0, 0.35, 0)
	_look(CLIP_EYE, Vector3(head.x, lerpf(0.6, 0.35, clampf(t / 3.0, 0.0, 1.0)), head.z * 0.5), 1.0)


func _part_clip() -> void:
	var pl := _clip_plan()
	var n := int(ceil(pl["end"] * FPS))
	print("clip plan ", pl, " frames ", n)
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("frames_" + route))
	var t0 := Time.get_ticks_msec()
	for i in n:
		_clip_at(i * DT)
		await _draw()
		_world_image().save_png(out_dir.path_join("frames_%s/f_%04d.png" % [route, i]))
		if i % 30 == 0:
			print("frame %d of %d, %s %.2f, %.1f s" % [i, n, cr_action, cr_t, (Time.get_ticks_msec() - t0) / 1000.0])


# ---------------------------------------------------------------- a contact sheet of the clips (to choose them)
func _part_clipsheet() -> void:
	var rows: Array = args.get("rows", "walk,%s,wolf_alert,leopard_idle_fight,tell,bite" % IDLE_CLIP).split(",")
	var cols := 6
	var cw := 480
	var ch := 270
	var sheet := Image.create(cw * cols, ch * rows.size(), false, Image.FORMAT_RGB8)
	var at := Vector3(-7.0, 0, -3.0)
	for r in rows.size():
		for c in cols:
			var nm: String = rows[r]
			var t := 0.0
			var act := nm
			if nm in ["walk", "idle", "tell", "bite"]:
				var ln: float = {"walk": 0.67, "idle": BREATH, "tell": TELL_RISE, "bite": _bite_len()}[nm]
				t = ln * c / (cols - 1)
				_put(at, -90.0, act, t)
			else:
				_put(at, -90.0, "idle", 0.0)
				var ap: AnimationPlayer = cr["ap"]
				ap.play(nm, 0.0)
				ap.seek(ap.get_animation(nm).length * c / (cols - 1), true)
			_look(at + Vector3(0, 0.75, 2.6), at + Vector3(0, 0.35, 0), 0.0)
			await _draw()
			var im := _world_image()
			im.resize(cw, ch, Image.INTERPOLATE_BILINEAR)
			sheet.blit_rect(im, Rect2i(0, 0, cw, ch), Vector2i(c * cw, r * ch))
	sheet.save_png(out_dir.path_join("clipsheet_%s.png" % route))
	print("clipsheet rows ", rows)


# ---------------------------------------------------------------- route b's bake: route a's model, offline
func _part_bake() -> void:
	var size := SPR_CELL * SPR_SS
	sub = SubViewport.new()
	sub.size = size
	sub.transparent_bg = true
	sub.own_world_3d = true
	sub.msaa_3d = Viewport.MSAA_4X
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sub)
	world = Node3D.new()
	sub.add_child(world)
	var show := TextureRect.new()
	show.texture = sub.get_texture()
	add_child(show)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	we.environment = env
	world.add_child(we)
	# soft key from the upper front left of the camera, a dim fill from the right (the omni)
	RenderingServer.directional_shadow_atlas_set_size(4096, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	var key := DirectionalLight3D.new()
	key.shadow_enabled = true
	key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	key.directional_shadow_max_distance = 8.0
	key.shadow_blur = 2.0
	world.add_child(key)
	var cam_dir := Vector3(0, -sin(deg_to_rad(SPR_ELEV)), -cos(deg_to_rad(SPR_ELEV)))
	key.look_at_from_position(Vector3(-3.0, 4.0, 3.0), Vector3.ZERO)
	var fill := OmniLight3D.new()
	fill.omni_range = 40.0
	fill.omni_attenuation = 0.0
	fill.light_energy = float(args.get("fill", "0.55"))
	fill.light_color = Color(0.85, 0.9, 1.0)
	fill.light_specular = 0.0
	world.add_child(fill)
	fill.position = Vector3(6.0, 2.0, 5.0)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = SPR_CELL_M.y
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.near = 0.1
	cam.far = 40.0
	world.add_child(cam)
	var ty := (SPR_GROUND - 0.5) * SPR_CELL_M.y / cos(deg_to_rad(SPR_ELEV))
	var target := Vector3(0, ty, 0)
	cam.look_at_from_position(target - cam_dir * 12.0, target)
	cam.make_current()
	var d := _make_3d("res://model/needlejaw_a.glb", "res://data/clips_a.json", world)
	var mat: ShaderMaterial = d["mat"]
	mat.set_shader_parameter("shade_light", Vector3(0.16, 0.16, 0.16))
	mat.set_shader_parameter("sun_light", Vector3(0.30, 0.30, 0.30))
	mat.set_shader_parameter("haze_most", 0.0)
	var mi: MeshInstance3D = d["mesh"]
	mi.set_instance_shader_parameter("haze_colour", HAZE_DAY)
	var root: Node3D = d["root"]
	var dir_out := ProjectSettings.globalize_path("res://sprites")
	var t0 := Time.get_ticks_msec()
	var meta := {"walk_speed": walk_speed, "idle_len": BREATH,
		"walk_len": (d["ap"] as AnimationPlayer).get_animation("walk").length, "cell": [SPR_CELL.x, SPR_CELL.y],
		"cell_m": [SPR_CELL_M.x, SPR_CELL_M.y], "elev": SPR_ELEV, "ground": SPR_GROUND, "dirs": SPR_DIRS, "frames": SPR_ACTIONS,
		"_comment": "PROTOTYPE - NOT FOR PRODUCTION. Route b's sprite sheets: rows are directions (camera at k * 45 degrees round from the creature's face, counter-clockwise seen from above), columns are frames."}
	for action in SPR_ACTIONS:
		var n: int = SPR_ACTIONS[action]
		var sheet := Image.create(SPR_CELL.x * n, SPR_CELL.y * SPR_DIRS, false, Image.FORMAT_RGBA8)
		for k in SPR_DIRS:
			root.rotation = Vector3(0, -k * TAU / SPR_DIRS, 0)
			for i in n:
				root.position = Vector3.ZERO
				_pose3d(d, action, _bake_time(action, i, d))
				await _draw()
				var im := sub.get_texture().get_image()
				im.convert(Image.FORMAT_RGBA8)
				if out_dir != "" and k == 2 and i == 0:
					im.save_png(out_dir.path_join("bake_full_%s.png" % action))
				im.fix_alpha_edges()
				im.resize(SPR_CELL.x, SPR_CELL.y, Image.INTERPOLATE_LANCZOS)
				sheet.blit_rect(im, Rect2i(Vector2i.ZERO, SPR_CELL), Vector2i(i * SPR_CELL.x, k * SPR_CELL.y))
		sheet.fix_alpha_edges()
		sheet.save_png(dir_out.path_join("needlejaw_b_%s.png" % action))
		print("baked %s: %d frames x %d directions, %.1f s" % [action, n, SPR_DIRS, (Time.get_ticks_msec() - t0) / 1000.0])
	var f := FileAccess.open(dir_out.path_join("needlejaw_b.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(meta, " "))
	f.close()
