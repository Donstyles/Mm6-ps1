## Period rendering story 020's picture test (ADR-0002 Decision 5's table, Decision 10's cut-outs):
## the blended ground (`spatial_env_blend`), the cut-out card (`spatial_env_cutout`) and the leaf
## spray turned to the eye (`spatial_env_sprite`) are grounded like `spatial_env_baked`: each takes a
## mover's shadow and the torch's light through the shared `light()`, and with nothing casting and
## no dynamic light each draws exactly what it draws forced unshaded. The geometry carries the bake,
## `s` and the room's haze through `tests/fixtures/render/variant_mesh.gd` (ADR-0001 is Blocked).
## Run: `bash tests/picture/run_picture.sh render_grounded_variants`. Retained stills and the run's
## figures go to `production/qa/evidence/period-rendering-story-020-grounded-variants/` only with
## `-- --stills` given to the suite itself (run godot directly; the runner passes its trailing
## arguments to the engine).
## Checks (all under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. The three shader files: each starts with its comment, is shaded with ambient light and
##     highlights off, takes the shared light, and is never blended; the cut-out and the spray cut
##     by `ALPHA_SCISSOR_THRESHOLD`; the blend's tiles filter with `filter_linear_mipmap`.
##  2. The light spike's scene `l3` (its tiles, card, bake, haze colour and eye; the torch at the eye,
##     energy 1.5, range 8, (1, 0.86, 0.68)): with the torch on, the blended wall brightens by 24.3
##     and 26.4 in 255 on its two measured tiles, the cut-out card by 24.8 and the spray by 36.0,
##     each within 2 (the spike's 5 by 5 window of mean display value, at the spike's points).
##  3. The same scene with the torch off, and the shadow scene with no caster: each shader against
##     its own code forced unshaded, 0 in 255 over the whole view.
##  4. The spray wound with its back face to the eye fails check 2's line (its normal is turned round,
##     so the torch adds nothing).
##  5. A caster's shadow over `s` 1 ground, no haze, `shadow_keep` 0.30 0.32 0.36: the card keeps
##     0.547 and the ground seen through its holes 0.562 of their display value in red (where the
##     keep is 0.30), each within 0.02; every judged pixel of the card, the ground through its holes,
##     the spray and the blended ground is within 2 in 255 of `to_display(keep x to_light(open))`.
##  6. A cut-out mover casts a shadow with its holes in it: the ground under a hole's middle keeps its
##     light, under a solid block's middle it is in full shadow; the same mover with no holes shades
##     the hole's middles too (so the holes come from the threshold).
extends SceneTree

const VariantMesh = preload("res://tests/fixtures/render/variant_mesh.gd")
const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-020-grounded-variants/"
const BAKED: String = "res://src/render/shaders/spatial_env_baked.gdshader"
const BLEND: String = "res://src/render/shaders/spatial_env_blend.gdshader"
const CUTOUT: String = "res://src/render/shaders/spatial_env_cutout.gdshader"
const SPRITE: String = "res://src/render/shaders/spatial_env_sprite.gdshader"
const INCLUDE: String = "res://src/render/shaders/env_ground_light.gdshaderinc"
## The light spike's tiles, copied from `prototypes/dynamic-light-spike/textures/` so this suite never leans on a prototype (lead ruling 2); not imported, read as images.
const SPIKE_TEXTURES: String = "res://tests/fixtures/render/spike_tiles/"

## The light spike's scene `l3` (prototypes/dynamic-light-spike/main.gd, `_run_l3`).
const L3_SIZE: Vector2i = Vector2i(960, 540)
const L3_FOV: float = 70.0
const L3_EYE: Vector3 = Vector3(0.0, 1.6, 0.5)
const L3_LOOK: Vector3 = Vector3(0.2, 0.9, -3.5)
const L3_CLEAR: Color = Color(0.05, 0.05, 0.06)
const SUN_FROM: Vector3 = Vector3(-0.5, 0.7, 0.3)
const HAZE_DARK: Vector3 = Vector3(0.06, 0.06, 0.07)
const TORCH_COLOUR: Color = Color(1.0, 0.86, 0.68)
const TORCH_ENERGY: float = 1.5
const TORCH_RANGE: float = 8.0
## The spike's haze was d / 60 m, straight; the production haze is 1 - exp(-(d / reach)^curve). A
## reach of 57.3 m at curve 1 matches it within 0.001 at the measured points (4.5 m and 6.1 m).
const L3_HAZE_REACH: float = 57.3
const L3_HAZE_CURVE: float = 1.0
const L3_HAZE_MOST: float = 0.93
## The spike's card and spray colour: the bake at 0.15 (dim, in shade), s 0.
const DIM: Color = Color(0.15, 0.15, 0.15, 0.0)
const L3_WINDOW: int = 2
## The record's figures (ADR-0002 Decision 5, light spike L3), each at the spike's point.
const L3_POINTS: Array[Dictionary] = [
	{"name": "blend wall, paving side", "at": Vector3(-2.6, 1.8, -5.0), "adds": 24.3},
	{"name": "blend wall, stone side", "at": Vector3(2.6, 1.8, -5.0), "adds": 26.4},
	{"name": "cut-out card", "at": Vector3(-1.85, 0.8, -3.5), "adds": 24.8},
	{"name": "leaf spray", "at": Vector3(2.05, 0.85, -3.4), "adds": 36.0},
]
const SPRAY_POINT: int = 3
const TORCH_TOLERANCE: float = 2.0
## The light spike's layout: blend wall weight from x -1 to 1; tiles of 1.5 m; floor tile 2 m.
const BLEND_TILE: float = 1.5
const FLOOR_TILE: float = 2.0
const CARD_TEX_SIZE: int = 32
const CARD_RGB: Color = Color(0.36, 0.48, 0.24)
const SPRAY_AT: Vector3 = Vector3(2.1, 0.9, -3.4)
const SPRAY_HALF: float = 0.45

## The shadow scene: `s` 1 ground, no haze, a broad unseen caster 4 m up whose shadow ends at x 4.5.
const SHADOW_SIZE: Vector2i = Vector2i(640, 360)
const SHADOW_FOV: float = 60.0
const SHADOW_EYE: Vector3 = Vector3(0.0, 2.6, 3.5)
const SHADOW_LOOK: Vector3 = Vector3(0.0, 0.5, -0.5)
const SHADOW_KEEP: Vector3 = Vector3(0.30, 0.32, 0.36)
const GREY: float = 0.5
const NO_BAKE: Color = Color(0.5, 0.5, 0.5, 0.0)
const SLAB_HEIGHT: float = 4.0
const SLAB_X: Vector2 = Vector2(-14.0, 0.5)
const SLAB_Z: float = 24.0
const SHADOW_CARD_CORNER: Vector3 = Vector3(-1.2, 0.0, 0.0)
const SHADOW_CARD_SIZE: Vector2 = Vector2(1.2, 1.4)
const SHADOW_SPRAY_AT: Vector3 = Vector3(1.9, 0.9, 0.3)
## Where the grey floor gives way to the blended floor, and where the blend's first weight runs 0 to 1.
const FLOOR_SPLIT: float = 0.9
const BLEND_RAMP: Vector2 = Vector2(1.5, 4.0)
## The blended ground judged: x and z on the floor, in front of the spray and inside the shadow.
const BLEND_JUDGED: Rect2 = Rect2(1.2, 0.0, 1.8, 1.2)
## The record's figures (ADR-0002 Decision 5, the first form's reviewers): display kept in full shadow.
const CARD_KEEPS: float = 0.547
const HOLE_GROUND_KEEPS: float = 0.562
const KEEPS_TOLERANCE: float = 0.02
## Each shadowed pixel against `to_display(keep x to_light(open))`, in 8-bit steps, per channel.
const LINE_TOLERANCE: float = 2.0
## At least this many pixels of each kind must be judged, or the check measures nothing.
const JUDGED_AT_LEAST: int = 200

## The mover scene: a 4 m cut-out card 0.5 m over `s` 1 ground, seen straight down from 10 m, with
## 4 by 4 blocks of 1 m, every other one a hole; the sun travels +x at 45 degrees, so its shadow lies
## 0.5 m along +x. A block's middle is judged when it is this far inside its block.
const MOVER_SIZE: Vector2i = Vector2i(256, 256)
const MOVER_FOV: float = 30.0
const MOVER_EYE_HEIGHT: float = 10.0
const MOVER_SIDE: float = 4.0
const MOVER_HEIGHT: float = 0.5
const MOVER_BLOCKS: int = 4
const MOVER_TEXELS_PER_BLOCK: int = 2
const MOVER_MARGIN: float = 0.35
## Ground under a hole's middle keeps its light: no channel more than this many steps darker.
const OPEN_WITHIN: int = 2
const GROUND_HALF: float = 8.0

const BACKGROUND: Color = Color(0.04, 0.05, 0.05)
const BACKGROUND_NAME: String = "near black (0.04, 0.05, 0.05)"
const SETTLE_FRAMES: int = 4

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _stills: bool = false
var _rig: RenderRig = null
var _bridge: RenderBridge = null
var _tiles: Dictionary = {}
var _kept: Dictionary = {}
var _figures: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _info(line: String) -> void:
	print("PICTURE info: ", line)
	_figures.append(line)


func _run() -> void:
	_compat = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	_stills = OS.get_cmdline_user_args().has("--stills")
	_check_code()
	if _failures.is_empty():
		_start()
		await _check_light()
		await _check_shadow()
		await _check_mover()
		if _stills:
			_make_stills()
		_stop()
	if _failures.is_empty():
		print("PICTURE PASS render_grounded_variants: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_grounded_variants: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- Check 1: the shader files ------------------------------------------------------------------

func _check_code() -> void:
	for path: String in [BLEND, CUTOUT, SPRITE]:
		var name: String = path.get_file()
		_expect(FileAccess.file_exists(path), "%s does not exist" % name)
		if not FileAccess.file_exists(path):
			continue
		var code: String = FileAccess.get_file_as_string(path)
		var mode: RegExMatch = RegEx.create_from_string("render_mode([^;]*);").search(code)
		var modes: String = mode.get_string(1) if mode != null else ""
		_expect(code.begins_with("// Draws:"), "%s does not start with its comment (what it draws, its texture reads, which surfaces use it)" % name)
		_expect(code.contains("Texture reads:") and code.contains("Used by:"), "%s's comment does not name its texture reads and the surfaces that use it" % name)
		_expect(modes.contains("ambient_light_disabled") and modes.contains("specular_disabled"), "%s does not switch ambient light and highlights off (render_mode%s)" % [name, modes])
		_expect(not RegEx.create_from_string("\\bunshaded\\b").search(modes), "%s is unshaded: a grounded shader is shaded" % name)
		_expect(code.contains("#include \"%s\"" % INCLUDE), "%s does not take the shared light (%s)" % [name, INCLUDE.get_file()])
		_expect(not modes.contains("blend_") and not modes.contains("depth_draw_never"), "%s blends (render_mode%s): a grounded surface and a cut-out are never blended" % [name, modes])
	if FileAccess.file_exists(CUTOUT) and FileAccess.file_exists(SPRITE):
		for path: String in [CUTOUT, SPRITE]:
			_expect(FileAccess.get_file_as_string(path).contains("ALPHA_SCISSOR_THRESHOLD ="), "%s does not cut by ALPHA_SCISSOR_THRESHOLD (Decision 10)" % path.get_file())
	if FileAccess.file_exists(BLEND):
		var tiles: int = FileAccess.get_file_as_string(BLEND).count(": filter_linear_mipmap")
		_expect(tiles >= 3, "spatial_env_blend.gdshader filters %d tiles with filter_linear_mipmap, wanted 3" % tiles)


# --- Rig and scenes -----------------------------------------------------------------------------

func _start() -> void:
	_rig = RenderRig.new({"shadow_look": "c"}, null)
	_bridge = _rig.set_up()
	RenderingServer.global_shader_parameter_set("shadow_keep", SHADOW_KEEP)
	_set_haze(0.0, 1.0, 1.0)
	_tiles["paving"] = _spike_tile("paving")
	_tiles["dressed"] = _spike_tile("dressed")
	_tiles["grey"] = _flat_texture(Color(GREY, GREY, GREY))
	_tiles["card"] = _spike_card()
	_tiles["mover_holes"] = _mover_card(true)
	_tiles["mover_solid"] = _mover_card(false)


func _stop() -> void:
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	_rig.free_all()
	_rig = null
	_bridge = null


func _set_haze(most: float, reach: float, curve: float) -> void:
	RenderingServer.global_shader_parameter_set("haze_reach", reach)
	RenderingServer.global_shader_parameter_set("haze_curve", curve)
	RenderingServer.global_shader_parameter_set("haze_most", most)


func _spike_tile(name: String) -> ImageTexture:
	var path: String = SPIKE_TEXTURES + name + ".png"
	var image: Image = Image.new()
	var error: Error = image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	_expect(error == OK, "the light spike's tile %s could not be read (%s): the record's figures were measured on it" % [path, error_string(error)])
	if error != OK:
		image = Image.create(4, 4, false, Image.FORMAT_RGB8)
	image.convert(Image.FORMAT_RGB8)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


# The light spike's standing card: blocks of leaf green with holes, cut by the threshold.
func _spike_card() -> ImageTexture:
	var image: Image = Image.create(CARD_TEX_SIZE, CARD_TEX_SIZE, false, Image.FORMAT_RGBA8)
	for y: int in CARD_TEX_SIZE:
		for x: int in CARD_TEX_SIZE:
			var solid: bool = ((x / 4) * 7 + (y / 4) * 3) % 5 != 0 and x > 1 and x < CARD_TEX_SIZE - 2
			image.set_pixel(x, y, Color(CARD_RGB.r, CARD_RGB.g, CARD_RGB.b, 1.0 if solid else 0.0))
	return ImageTexture.create_from_image(image)


# The mover's card: 4 by 4 blocks, every other one a hole (`holes`), or every block solid.
func _mover_card(holes: bool) -> ImageTexture:
	var side: int = MOVER_BLOCKS * MOVER_TEXELS_PER_BLOCK
	var image: Image = Image.create(side, side, false, Image.FORMAT_RGBA8)
	for y: int in side:
		for x: int in side:
			var solid: bool = not holes or _mover_block_solid(x / MOVER_TEXELS_PER_BLOCK, y / MOVER_TEXELS_PER_BLOCK)
			image.set_pixel(x, y, Color(CARD_RGB.r, CARD_RGB.g, CARD_RGB.b, 1.0 if solid else 0.0))
	return ImageTexture.create_from_image(image)


func _mover_block_solid(bx: int, by: int) -> bool:
	return (bx + by) % 2 == 0


func _flat_texture(value: Color) -> ImageTexture:
	var image: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(value)
	return ImageTexture.create_from_image(image)


func _scene(size: Vector2i, fov: float, from: Vector3, to: Vector3, clear: Color, up: Vector3 = Vector3.UP) -> Dictionary:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.fov = fov
	camera.far = 200.0
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = clear
	camera.environment = environment
	viewport.add_child(camera)
	root.add_child(viewport)
	camera.look_at_from_position(from, to, up)
	return {"viewport": viewport, "camera": camera}


# The shader at `path`, or its own code forced unshaded (no light(), the same colour work): story 015's
# reference, built here from the production code so it can never drift from it.
func _shader(path: String, unshaded: bool) -> Shader:
	var production: Shader = load(path) as Shader
	if not unshaded:
		return production
	var shader: Shader = Shader.new()
	shader.code = production.code.replace("render_mode ", "render_mode unshaded, ")
	return shader


func _body(viewport: SubViewport, mesh: Mesh, path: String, unshaded: bool, parameters: Dictionary,
		casting: GeometryInstance3D.ShadowCastingSetting = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF) -> MeshInstance3D:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = mesh
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = _shader(path, unshaded)
	for key: String in parameters:
		material.set_shader_parameter(key, parameters[key])
	body.material_override = material
	body.cast_shadow = casting
	viewport.add_child(body)
	return body


func _sun_towards(viewport: SubViewport, from: Vector3) -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	viewport.add_child(sun)
	sun.look_at_from_position(from.normalized() * 30.0, Vector3.ZERO)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())


# The sun, 45 degrees down, travelling along +x (story 019's).
func _sun_along_x(viewport: SubViewport) -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45.0, -90.0, 0.0)
	viewport.add_child(sun)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())


func _torch(viewport: SubViewport, at: Vector3) -> Light3D:
	var light: OmniLight3D = OmniLight3D.new()
	light.position = at
	light.light_color = TORCH_COLOUR
	light.light_energy = TORCH_ENERGY
	light.omni_range = TORCH_RANGE
	light.omni_attenuation = 1.0
	light.light_specular = 0.0
	light.shadow_enabled = false
	viewport.add_child(light)
	return light


func _grab(viewport: SubViewport) -> Image:
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


# The light spike's dark bake (warm-tinted shade varying across the room).
func _dark_bake(p: Vector3) -> Color:
	var v: float = 0.15 + 0.05 * sin(p.z * 0.45 + p.y * 0.8 + p.x * 0.7)
	return Color(v * 1.03, v, v * 0.94, 0.0)


func _no_sun(_p: Vector3) -> float:
	return 0.0


func _full_sun(_p: Vector3) -> float:
	return 1.0


func _no_bake(_p: Vector3) -> Color:
	return NO_BAKE


func _spike_weight(p: Vector3) -> Vector2:
	return Vector2(clampf((p.x + 1.0) / 2.0, 0.0, 1.0), 0.0)


func _ramp_weight(p: Vector3) -> Vector2:
	return Vector2(clampf((p.x - BLEND_RAMP.x) / (BLEND_RAMP.y - BLEND_RAMP.x), 0.0, 1.0), 0.0)


func _blend_parameters() -> Dictionary:
	return {"base_tex": _tiles["paving"], "over_tex": _tiles["dressed"], "second_tex": _tiles["dressed"],
			"tile_metres": Vector3(BLEND_TILE, BLEND_TILE, BLEND_TILE)}


# --- Checks 2 to 4: the light spike's scene l3 --------------------------------------------------

# The spike's l3 scene with the three shaders (forced unshaded when `unshaded`; the spray wound back
# to the eye when `spray_back`). Returns the torch-off and torch-on frames and the camera's points.
func _l3(unshaded: bool, spray_back: bool) -> Dictionary:
	var scene: Dictionary = _scene(L3_SIZE, L3_FOV, L3_EYE, L3_LOOK, L3_CLEAR)
	var viewport: SubViewport = scene["viewport"]
	var camera: Camera3D = scene["camera"]
	var floor_mesh: VariantMesh = VariantMesh.new()
	floor_mesh.sheet(Vector3(-4, 0, 1), Vector3(8, 0, 0), Vector3(0, 0, -6), Vector3.UP, _dark_bake, _no_sun, HAZE_DARK, 1.0 / FLOOR_TILE)
	_body(viewport, floor_mesh.build(), BAKED, unshaded, {"albedo_tex": _tiles["paving"]})
	var wall: VariantMesh = VariantMesh.new()
	wall.sheet(Vector3(-4, 0, -5), Vector3(8, 0, 0), Vector3(0, 3, 0), Vector3.BACK, _dark_bake, _no_sun, HAZE_DARK, 1.0, _spike_weight)
	_body(viewport, wall.build(), BLEND, unshaded, _blend_parameters())
	var card: VariantMesh = VariantMesh.new()
	card.card(Vector3(-2.3, 0, -3.5), Vector3(0.9, 0, 0), Vector3(0, 1.4, 0), Vector3.BACK, DIM, 0.0, HAZE_DARK)
	_body(viewport, card.build(), CUTOUT, unshaded, {"card_tex": _tiles["card"]})
	var spray: VariantMesh = VariantMesh.new()
	spray.sprite(SPRAY_AT, SPRAY_HALF, DIM, 0.0, HAZE_DARK, spray_back)
	_body(viewport, spray.build(), SPRITE, unshaded, {"card_tex": _tiles["card"]})
	_sun_towards(viewport, SUN_FROM)
	var torch: Light3D = _torch(viewport, L3_EYE)
	torch.visible = false
	var off: Image = await _grab(viewport)
	torch.visible = true
	var on: Image = await _grab(viewport)
	var points: Array[Vector2] = []
	for point: Dictionary in L3_POINTS:
		points.append(camera.unproject_position(point["at"]))
	viewport.free()
	return {"off": off, "on": on, "points": points}


# The light spike's measure: the mean display value (mean of r, g, b) of a (2r + 1) square, in 255.
func _window(image: Image, at: Vector2, r: int) -> float:
	var sum: float = 0.0
	var count: int = 0
	for y: int in range(int(at.y) - r, int(at.y) + r + 1):
		for x: int in range(int(at.x) - r, int(at.x) + r + 1):
			if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height():
				continue
			var c: Color = image.get_pixel(x, y)
			sum += (c.r + c.g + c.b) / 3.0
			count += 1
	return sum / maxf(count, 1) * 255.0


func _adds(frames: Dictionary, index: int) -> float:
	var at: Vector2 = frames["points"][index]
	return _window(frames["on"], at, L3_WINDOW) - _window(frames["off"], at, L3_WINDOW)


func _check_light() -> void:
	_set_haze(L3_HAZE_MOST, L3_HAZE_REACH, L3_HAZE_CURVE)
	var lit: Dictionary = await _l3(false, false)
	var plain: Dictionary = await _l3(true, false)
	var back: Dictionary = await _l3(false, true)
	_set_haze(0.0, 1.0, 1.0)
	_kept["l3"] = lit
	_kept["l3_unshaded"] = plain
	_kept["l3_spray_back"] = back
	if not _compat:
		_expect(not PictureMeasure.is_blank(lit["on"]), "the l3 view drew blank")
		return
	for i: int in L3_POINTS.size():
		var point: Dictionary = L3_POINTS[i]
		var adds: float = _adds(lit, i)
		var at: Vector2 = lit["points"][i]
		_info("torch on l3, %s at pixel (%d, %d): off %.1f, on %.1f, adds %.1f in 255 (the record: +%.1f, within %.0f)" % [
				point["name"], int(at.x), int(at.y), _window(lit["off"], at, L3_WINDOW), _window(lit["on"], at, L3_WINDOW), adds, point["adds"], TORCH_TOLERANCE])
		_expect(absf(adds - float(point["adds"])) <= TORCH_TOLERANCE, "torch on l3, %s: adds %.1f in 255, the record says %.1f within %.0f" % [point["name"], adds, point["adds"], TORCH_TOLERANCE])
	var same: Dictionary = PictureMeasure.compare(plain["off"], lit["off"])
	_info("l3 torch off against the same shaders forced unshaded: mean %.4f, worst %d in 255 at (%d, %d)" % [same["mean"], same["worst_diff"], same["worst_at"].x, same["worst_at"].y])
	_expect(int(same["worst_diff"]) == 0, "l3 torch off: the grounded shaders differ from their forced-unshaded draw by %d in 255 at (%d, %d) (drawn %s, unshaded %s)" % [
			same["worst_diff"], same["worst_at"].x, same["worst_at"].y, same["drawn_rgb"], same["kept_rgb"]])
	var back_adds: float = _adds(back, SPRAY_POINT)
	var spray: Dictionary = L3_POINTS[SPRAY_POINT]
	var back_fails: bool = absf(back_adds - float(spray["adds"])) > TORCH_TOLERANCE
	_info("the spray wound with its back face to the eye: the torch adds %.1f in 255 (the line is %.1f within %.0f): %s" % [
			back_adds, spray["adds"], TORCH_TOLERANCE, "caught, it fails the line" if back_fails else "NOT caught"])
	_expect(back_fails, "the spray wound back to the eye passes the torch line (adds %.1f against %.1f within %.0f): the check cannot catch the winding" % [back_adds, spray["adds"], TORCH_TOLERANCE])


# --- Check 5: the shadow on the card, the ground through its holes, the spray and the blend --------

# The shadow scene, forced unshaded when `unshaded`. Frames A (no caster) and B (the slab casting),
# and for each pixel what it shows: "card", "hole" (ground through the card), "spray", "blend".
func _shadow_scene(unshaded: bool) -> Dictionary:
	var scene: Dictionary = _scene(SHADOW_SIZE, SHADOW_FOV, SHADOW_EYE, SHADOW_LOOK, BACKGROUND)
	var viewport: SubViewport = scene["viewport"]
	var camera: Camera3D = scene["camera"]
	var grey: VariantMesh = VariantMesh.new()
	grey.sheet(Vector3(-GROUND_HALF, 0, GROUND_HALF), Vector3(GROUND_HALF + FLOOR_SPLIT, 0, 0), Vector3(0, 0, -2.0 * GROUND_HALF), Vector3.UP, _no_bake, _full_sun, Vector3.ZERO)
	_body(viewport, grey.build(), BAKED, unshaded, {"albedo_tex": _tiles["grey"]})
	var blend: VariantMesh = VariantMesh.new()
	blend.sheet(Vector3(FLOOR_SPLIT, 0, GROUND_HALF), Vector3(GROUND_HALF - FLOOR_SPLIT, 0, 0), Vector3(0, 0, -2.0 * GROUND_HALF), Vector3.UP, _no_bake, _full_sun, Vector3.ZERO, 1.0, _ramp_weight)
	_body(viewport, blend.build(), BLEND, unshaded, _blend_parameters())
	var card: VariantMesh = VariantMesh.new()
	card.card(SHADOW_CARD_CORNER, Vector3(SHADOW_CARD_SIZE.x, 0, 0), Vector3(0, SHADOW_CARD_SIZE.y, 0), Vector3.BACK, NO_BAKE, 1.0, Vector3.ZERO)
	_body(viewport, card.build(), CUTOUT, unshaded, {"card_tex": _tiles["card"]})
	var spray: VariantMesh = VariantMesh.new()
	spray.sprite(SHADOW_SPRAY_AT, SPRAY_HALF, NO_BAKE, 1.0, Vector3.ZERO)
	_body(viewport, spray.build(), SPRITE, unshaded, {"card_tex": _tiles["card"]})
	var slab: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3(SLAB_X.y - SLAB_X.x, 0.2, SLAB_Z)
	slab.mesh = box
	slab.position = Vector3((SLAB_X.x + SLAB_X.y) * 0.5, SLAB_HEIGHT, 0.0)
	slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	viewport.add_child(slab)
	_sun_along_x(viewport)
	slab.visible = false
	var open: Image = await _grab(viewport)
	slab.visible = true
	var shaded: Image = await _grab(viewport)
	var kinds: Dictionary = _shadow_kinds(camera, open)
	viewport.free()
	return {"A": open, "B": shaded, "kinds": kinds}


# Each judged pixel's kind, by what the open frame shows there and where its ray meets the floor. A
# pixel is judged only when its 3 by 3 neighbours show the same kind (no edge pixel is judged).
func _shadow_kinds(camera: Camera3D, open: Image) -> Dictionary:
	var raw: PackedByteArray = PackedByteArray()
	raw.resize(SHADOW_SIZE.x * SHADOW_SIZE.y)
	var card_rect: Rect2 = _screen_rect(camera, [SHADOW_CARD_CORNER, SHADOW_CARD_CORNER + Vector3(SHADOW_CARD_SIZE.x, 0, 0),
			SHADOW_CARD_CORNER + Vector3(0, SHADOW_CARD_SIZE.y, 0), SHADOW_CARD_CORNER + Vector3(SHADOW_CARD_SIZE.x, SHADOW_CARD_SIZE.y, 0)])
	var right: Vector3 = camera.global_basis.x * SPRAY_HALF
	var up: Vector3 = camera.global_basis.y * SPRAY_HALF
	var spray_rect: Rect2 = _screen_rect(camera, [SHADOW_SPRAY_AT - right - up, SHADOW_SPRAY_AT + right - up,
			SHADOW_SPRAY_AT - right + up, SHADOW_SPRAY_AT + right + up])
	for y: int in SHADOW_SIZE.y:
		for x: int in SHADOW_SIZE.x:
			var c: Color = open.get_pixel(x, y)
			var leafy: bool = c.g8 - c.b8 > 30
			var greyish: bool = absi(c.r8 - c.g8) <= 3 and absi(c.g8 - c.b8) <= 3 and c.r8 > 60
			var p: Vector2 = Vector2(x + 0.5, y + 0.5)
			var kind: int = 0
			if card_rect.has_point(p):
				kind = 1 if leafy else (2 if greyish else 0)
			elif spray_rect.has_point(p):
				kind = 3 if leafy else 0
			else:
				var ground: Vector3 = _floor_point(camera, p)
				if BLEND_JUDGED.has_point(Vector2(ground.x, ground.z)):
					kind = 4
			raw[y * SHADOW_SIZE.x + x] = kind
	var names: Array[String] = ["", "card", "hole", "spray", "blend"]
	var kinds: Dictionary = {"card": [], "hole": [], "spray": [], "blend": []}
	for y: int in range(1, SHADOW_SIZE.y - 1):
		for x: int in range(1, SHADOW_SIZE.x - 1):
			var kind: int = raw[y * SHADOW_SIZE.x + x]
			if kind == 0:
				continue
			var alike: bool = true
			for dy: int in range(-1, 2):
				for dx: int in range(-1, 2):
					alike = alike and raw[(y + dy) * SHADOW_SIZE.x + x + dx] == kind
			if alike:
				(kinds[names[kind]] as Array).append(Vector2i(x, y))
	return kinds


func _screen_rect(camera: Camera3D, corners: Array) -> Rect2:
	var rect: Rect2 = Rect2(camera.unproject_position(corners[0]), Vector2.ZERO)
	for corner: Vector3 in corners:
		rect = rect.expand(camera.unproject_position(corner))
	return rect


# Where the ray through screen point `p` meets the floor (y 0); far away when it does not.
func _floor_point(camera: Camera3D, p: Vector2) -> Vector3:
	var origin: Vector3 = camera.project_ray_origin(p)
	var direction: Vector3 = camera.project_ray_normal(p)
	if direction.y >= 0.0:
		return Vector3(INF, 0.0, INF)
	return origin + direction * (-origin.y / direction.y)


# Over `pixels`: the red display kept (sum of B over sum of A), and the worst distance of B from
# `to_display(keep x to_light(A))` per channel, with where it was.
func _keeps(open: Image, shaded: Image, pixels: Array) -> Dictionary:
	var sum_open: float = 0.0
	var sum_shaded: float = 0.0
	var worst: float = 0.0
	var worst_at: Vector2i = Vector2i.ZERO
	var worst_text: String = ""
	for at: Vector2i in pixels:
		var a: Color = open.get_pixelv(at)
		var b: Color = shaded.get_pixelv(at)
		sum_open += a.r
		sum_shaded += b.r
		for channel: int in 3:
			var line: float = PictureMeasure.to_display(SHADOW_KEEP[channel] * PictureMeasure.to_light(a[channel])) * 255.0
			var off: float = absf(b[channel] * 255.0 - line)
			if off > worst:
				worst = off
				worst_at = at
				worst_text = "%s open %d, shaded %d, line %.1f" % [["red", "green", "blue"][channel], roundi(a[channel] * 255.0), roundi(b[channel] * 255.0), line]
	return {"keeps": sum_shaded / maxf(sum_open, 0.0001), "worst": worst, "worst_at": worst_at, "worst_text": worst_text, "count": pixels.size()}


func _check_shadow() -> void:
	var lit: Dictionary = await _shadow_scene(false)
	var plain: Dictionary = await _shadow_scene(true)
	_kept["shadow"] = lit
	if not _compat:
		_expect(not PictureMeasure.is_blank(lit["B"]), "the shadow view drew blank")
		return
	var same: Dictionary = PictureMeasure.compare(plain["A"], lit["A"])
	_info("shadow scene, no caster (s 1, the sun on), against the same shaders forced unshaded: mean %.4f, worst %d in 255" % [same["mean"], same["worst_diff"]])
	_expect(int(same["worst_diff"]) == 0, "shadow scene with nothing casting: the grounded shaders differ from their forced-unshaded draw by %d in 255 at (%d, %d)" % [
			same["worst_diff"], same["worst_at"].x, same["worst_at"].y])
	var kinds: Dictionary = lit["kinds"]
	var wanted: Dictionary = {"card": CARD_KEEPS, "hole": HOLE_GROUND_KEEPS}
	var described: Dictionary = {"card": "the cut-out card", "hole": "the ground seen through the card's holes", "spray": "the leaf spray", "blend": "the blended ground"}
	for kind: String in ["card", "hole", "spray", "blend"]:
		var pixels: Array = kinds[kind]
		_expect(pixels.size() >= JUDGED_AT_LEAST, "%s: only %d pixels judged (at least %d): the view does not show it" % [described[kind], pixels.size(), JUDGED_AT_LEAST])
		if pixels.is_empty():
			continue
		var found: Dictionary = _keeps(lit["A"], lit["B"], pixels)
		var against: String = " (the record: %.3f within %.2f)" % [wanted[kind], KEEPS_TOLERANCE] if wanted.has(kind) else ""
		_info("full shadow, %s: keeps %.3f of its red display%s over %d pixels; worst %.1f in 255 from the keep line at (%d, %d), %s" % [
				described[kind], found["keeps"], against, found["count"], found["worst"], found["worst_at"].x, found["worst_at"].y, found["worst_text"]])
		if wanted.has(kind):
			_expect(absf(float(found["keeps"]) - float(wanted[kind])) <= KEEPS_TOLERANCE, "full shadow, %s keeps %.3f of its red display, the record says %.3f within %.2f" % [
					described[kind], found["keeps"], wanted[kind], KEEPS_TOLERANCE])
		_expect(float(found["worst"]) <= LINE_TOLERANCE, "full shadow, %s: pixel (%d, %d) is %.1f in 255 from to_display(keep x to_light(open)), over %.0f (%s)" % [
				described[kind], found["worst_at"].x, found["worst_at"].y, found["worst"], LINE_TOLERANCE, found["worst_text"]])


# --- Check 6: a cut-out mover's shadow has its holes in it ---------------------------------------

func _check_mover() -> void:
	var eye: Vector3 = Vector3(MOVER_HEIGHT, MOVER_EYE_HEIGHT, 0.0)
	var scene: Dictionary = _scene(MOVER_SIZE, MOVER_FOV, eye, Vector3(MOVER_HEIGHT, 0.0, 0.0), BACKGROUND, Vector3.FORWARD)
	var viewport: SubViewport = scene["viewport"]
	var camera: Camera3D = scene["camera"]
	var ground: VariantMesh = VariantMesh.new()
	ground.sheet(Vector3(-GROUND_HALF, 0, GROUND_HALF), Vector3(2.0 * GROUND_HALF, 0, 0), Vector3(0, 0, -2.0 * GROUND_HALF), Vector3.UP, _no_bake, _full_sun, Vector3.ZERO)
	_body(viewport, ground.build(), BAKED, false, {"albedo_tex": _tiles["grey"]})
	var half: float = MOVER_SIDE * 0.5
	var card: VariantMesh = VariantMesh.new()
	card.card(Vector3(-half, MOVER_HEIGHT, half), Vector3(MOVER_SIDE, 0, 0), Vector3(0, 0, -MOVER_SIDE), Vector3.UP, NO_BAKE, 1.0, Vector3.ZERO)
	var mover: MeshInstance3D = _body(viewport, card.build(), CUTOUT, false, {"card_tex": _tiles["mover_holes"]},
			GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY)
	_sun_along_x(viewport)
	mover.visible = false
	var open: Image = await _grab(viewport)
	mover.visible = true
	var holed: Image = await _grab(viewport)
	(mover.material_override as ShaderMaterial).set_shader_parameter("card_tex", _tiles["mover_solid"])
	var solid: Image = await _grab(viewport)
	# Every pixel: the floor point, the card point whose shadow lands there (0.5 m back along -x), its
	# block, and how far inside the block it lies.
	var hole_pixels: Array = []
	var solid_pixels: Array = []
	var block: float = MOVER_SIDE / MOVER_BLOCKS
	for y: int in MOVER_SIZE.y:
		for x: int in MOVER_SIZE.x:
			var g: Vector3 = _floor_point(camera, Vector2(x + 0.5, y + 0.5))
			var u: float = (g.x - MOVER_HEIGHT + half) / block
			var v: float = (g.z + half) / block
			if u < 0.0 or v < 0.0 or u >= MOVER_BLOCKS or v >= MOVER_BLOCKS:
				continue
			var inside: float = minf(minf(u - floorf(u), 1.0 - (u - floorf(u))), minf(v - floorf(v), 1.0 - (v - floorf(v)))) * block
			if inside < MOVER_MARGIN:
				continue
			# The card's texture v is (z + half) / side (its row 0 at the far, -z, edge), so the block row is floor(v).
			if _mover_block_solid(int(u), int(v)):
				solid_pixels.append(Vector2i(x, y))
			else:
				hole_pixels.append(Vector2i(x, y))
	viewport.free()
	_kept["mover"] = {"A": open, "B": holed, "C": solid}
	if not _compat:
		# The open frame is one flat grey by design; the shadow gives the casting frame its structure.
		_expect(not PictureMeasure.is_blank(holed), "the mover view drew blank")
		return
	_expect(hole_pixels.size() >= JUDGED_AT_LEAST and solid_pixels.size() >= JUDGED_AT_LEAST, "the mover view judges %d hole and %d solid pixels (at least %d each)" % [hole_pixels.size(), solid_pixels.size(), JUDGED_AT_LEAST])
	var darkest_hole: int = 0
	var darkest_at: Vector2i = Vector2i.ZERO
	for at: Vector2i in hole_pixels:
		var a: Color = open.get_pixelv(at)
		var b: Color = holed.get_pixelv(at)
		for channel: int in 3:
			var drop: int = roundi((a[channel] - b[channel]) * 255.0)
			if drop > darkest_hole:
				darkest_hole = drop
				darkest_at = at
	var under_solid: Dictionary = _keeps(open, holed, solid_pixels)
	var no_holes: Dictionary = _keeps(open, solid, hole_pixels)
	_info("a cut-out mover 0.5 m up: under its holes' middles the ground darkens by at most %d in 255 (at (%d, %d)); under its solid blocks it keeps %.3f of its red display (worst %.1f from the keep line); the same mover with no holes leaves the holes' ground at %.3f (worst %.1f from the line)" % [
			darkest_hole, darkest_at.x, darkest_at.y, under_solid["keeps"], under_solid["worst"], no_holes["keeps"], no_holes["worst"]])
	_expect(darkest_hole <= OPEN_WITHIN, "a cut-out mover's shadow has no holes: the ground under a hole's middle darkens by %d in 255 at (%d, %d) (at most %d)" % [darkest_hole, darkest_at.x, darkest_at.y, OPEN_WITHIN])
	_expect(float(under_solid["worst"]) <= LINE_TOLERANCE, "a cut-out mover's solid blocks do not cast the full shadow: %.1f in 255 from the keep line at (%d, %d) (%s)" % [
			under_solid["worst"], under_solid["worst_at"].x, under_solid["worst_at"].y, under_solid["worst_text"]])
	_expect(float(no_holes["worst"]) <= LINE_TOLERANCE, "the mover with no holes leaves the holes' ground lit (%.1f in 255 from the keep line): the holes are not the threshold's" % no_holes["worst"])


# --- Stills -------------------------------------------------------------------------------------

func _save(image: Image, name: String, scale: int) -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var copy: Image = image.duplicate()
	copy.resize(copy.get_width() * scale, copy.get_height() * scale, Image.INTERPOLATE_NEAREST)
	copy.save_png(out_dir.path_join(name + ".png"))


func _make_stills() -> void:
	_save(_kept["l3"]["off"], "l3_torch_off", 1)
	_save(_kept["l3"]["on"], "l3_torch_on", 1)
	_save(_kept["l3_unshaded"]["off"], "l3_forced_unshaded", 1)
	_save(_kept["l3_spray_back"]["on"], "l3_torch_on_spray_wound_back", 1)
	_save(_kept["shadow"]["A"], "shadow_open", 2)
	_save(_kept["shadow"]["B"], "shadow_cast", 2)
	_save(_kept["mover"]["A"], "mover_open", 2)
	_save(_kept["mover"]["B"], "mover_with_holes_casting", 2)
	_save(_kept["mover"]["C"], "mover_without_holes_casting", 2)
	var stamp: String = "Story 020 stills. Godot %s, %s, adapter %s, written %s.\n%s\nThe run's figures:\n%s\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(),
			Time.get_datetime_string_from_system(), _stills_list(), "\n".join(_figures)]
	var file: FileAccess = FileAccess.open(ProjectSettings.globalize_path(OUT_DIR).path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()


func _stills_list() -> String:
	return ("l3_torch_off / l3_torch_on (960 by 540, as drawn): the light spike's scene l3 drawn with the production shaders on its clear colour (0.05, 0.05, 0.06): a paved floor (spatial_env_baked), a wall where paving runs into dressed stone (spatial_env_blend), a standing cut-out card (spatial_env_cutout, left) and a leaf spray turned to the eye (spatial_env_sprite, right), all on the spike's dark bake in a dark room's haze; the torch at the eye (energy 1.5, range 8, (1, 0.86, 0.68)) off, then on.\n"
			+ "l3_forced_unshaded: the same, torch off, every shader forced unshaded (the plain picture the grounded ones must equal).\n"
			+ "l3_torch_on_spray_wound_back: the torch on with the spray wound back to the eye: it stays dark (the check catches it).\n"
			+ "shadow_open / shadow_cast (enlarged 2 times, nearest): s 1 ground with no haze on %s: grey ground, blended ground to the right, the cut-out card and the spray; then an unseen slab 4 m up casting the sun's shadow over all but the far right (shadow_keep %s).\n" % [BACKGROUND_NAME, SHADOW_KEEP]
			+ "mover_open / mover_with_holes_casting / mover_without_holes_casting (enlarged 2 times): straight down on s 1 grey ground; an unseen 4 m cut-out mover 0.5 m up casts, first with every other 1 m block a hole, then with none.\n")
