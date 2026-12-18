## Period rendering story 021's picture test (ADR-0002 Decisions 5, 9 and 10): the sky, water, falls,
## mist and a place's glows are plain. They take no light and no shadow, show what lies beneath, and
## draw in their fixed order. With the lead's carry-overs (2026-12-14): the sun flecks (`env_dapple`,
## read from the vertex colour's alpha) in every grounded shader, and the flecks never lift a shadow
## past its keep. The geometry carries the bake, its alpha, `s` and the room's haze through
## `tests/fixtures/render/variant_mesh.gd` (ADR-0001 is Blocked).
## Run: `bash tests/picture/run_picture.sh render_plain_surfaces`. Retained stills and the run's
## figures go to `production/qa/evidence/period-rendering-story-021-plain-surfaces/` only with
## `-- --stills` given to the suite itself (run godot directly; the runner passes its trailing
## arguments to the engine).
## Checks (all under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. The files: the four plain shaders start with their comment, are `unshaded`, read no clock (none
##     animates: lead decision 10); water and falls `blend_mix`, glows `blend_add`, both
##     `depth_draw_never`; the sky blends nothing and applies no haze; water and falls mix toward the
##     room's haze; the glow scales by (1 - h) and never mixes toward the haze. Every grounded shader
##     reads the flecks (`env_dapple`, the vertex colour's alpha, its place set in `vertex()`), and the
##     flecks' include reads no clock.
##  2. Water over a grounded floor (`s` 1, no haze): a torch 1 m up changes the view, and with the
##     floor removed changes 0 pixels; under the water the change is (1 - alpha) of the floor's own,
##     within 2 in 255 a pixel. A caster's shadow on the floor shows through the water the same way,
##     and with the floor removed changes 0 pixels. The sky (beside a fall, mist and a glow card, all
##     in the torch's reach and one caster's shadow) changes 0 pixels under the torch and the shadow.
##  3. Water, a fall, mist and a glow card on one line from the eye, in all 24 depth orders: each draws
##     as water, then the fall, then mist, then the glow, composited by hand, within 2 in 255; at least
##     12 of the 24 orders draw differently back to front, so the check tells the orders apart.
##  4. A glow card at h 0.5 is within 2 in 255 of the same card in clear air times (1 - h), per pixel.
##  5. The flecks show: at weight 1 they lift part of the ground and leave whole stretches as at weight 0.
##  6. The flecks never lift a shadow past its keep: under a broad caster's full shadow (`s` 1) every
##     flecked pixel of the ground, the blended ground, a flat cut-out card and a spray is within 2 in
##     255 of `to_display(keep x to_light(open))`, and under a figure's patch at full (`s` 0) every
##     flecked ground pixel is too.
##  7. The flecks do not move: the same view at two world times is the same to 0 in 255, and the eye
##     moved sideways by whole pixels sees the ground, a flat card and a spray within 1 in 255 where the
##     two views overlap.
extends SceneTree

const VariantMesh = preload("res://tests/fixtures/render/variant_mesh.gd")
const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-021-plain-surfaces/"
const SHADERS: String = "res://src/render/shaders/"
const SKY: String = SHADERS + "spatial_env_sky.gdshader"
const WATER: String = SHADERS + "spatial_env_water.gdshader"
const FALL: String = SHADERS + "spatial_env_fall.gdshader"
const GLOW: String = SHADERS + "spatial_fx_glow.gdshader"
const BAKED: String = SHADERS + "spatial_env_baked.gdshader"
const BLEND: String = SHADERS + "spatial_env_blend.gdshader"
const CUTOUT: String = SHADERS + "spatial_env_cutout.gdshader"
const SPRITE: String = SHADERS + "spatial_env_sprite.gdshader"
const DAPPLE: String = SHADERS + "env_dapple.gdshaderinc"
const PLAIN: Array[String] = [SKY, WATER, FALL, GLOW]
const GROUNDED: Array[String] = [BAKED, BLEND, CUTOUT, SPRITE]
const CLOCKS: Array[String] = ["world_time", "stage_time", "interface_time"]
## The one clock the fall shader reads, to scroll its sheet (place pipeline story 030, lead ruling
## 1), and the clocks it must not.
const SCROLL_CLOCK: String = "world_time"
const OTHER_CLOCKS: Array[String] = ["stage_time", "interface_time", "TIME"]
const SPIKE_TEXTURES: String = "res://tests/fixtures/render/spike_tiles/"

const BACKGROUND: Color = Color(0.04, 0.05, 0.05)
const BACKGROUND_NAME: String = "near black (0.04, 0.05, 0.05)"
const SHADOW_KEEP: Vector3 = Vector3(0.30, 0.32, 0.36)
const SETTLE_FRAMES: int = 4
const GREY: float = 0.5
## The vertex colour with no bake (0.5) and no fleck weight, and with a fleck weight of 1.
const NO_BAKE: Color = Color(0.5, 0.5, 0.5, 0.0)
const NO_BAKE_FLECKED: Color = Color(0.5, 0.5, 0.5, 1.0)

## Check 2: the water scene. The eye, the torch 1 m over the floor, the water's alpha and colour, the
## sun's way, the two unseen casters (one over the water, one throwing onto the sky).
const WATER_SIZE: Vector2i = Vector2i(480, 270)
const WATER_FOV: float = 60.0
const WATER_EYE: Vector3 = Vector3(0.0, 2.2, 3.0)
const WATER_LOOK: Vector3 = Vector3(0.0, 0.0, -1.0)
const TORCH_AT: Vector3 = Vector3(0.0, 1.0, -1.0)
const TORCH_COLOUR: Color = Color(1.0, 0.86, 0.68)
const TORCH_ENERGY: float = 1.0
const TORCH_RANGE: float = 10.0
const WATER_ALPHA: float = 0.55
const WATER_RGB: Color = Color(0.15, 0.35, 0.30)
const WATER_HEIGHT: float = 0.1
const SUN_FROM: Vector3 = Vector3(-0.5, 0.7, 0.5)
const FLOOR_CASTER: AABB = AABB(Vector3(-0.9, 0.9, -1.1), Vector3(0.6, 0.6, 0.6))
const SKY_CASTER: AABB = AABB(Vector3(0.4, 2.2, -3.2), Vector3(0.8, 0.8, 0.8))
const SKY_RGB: Color = Color(0.55, 0.70, 0.90)
const SKY_HORIZON: Vector3 = Vector3(0.70, 0.72, 0.75)
const FALL_RGBA: Color = Color(0.90, 0.92, 0.95, 0.8)
const MIST_RGBA: Color = Color(0.70, 0.72, 0.78, 0.5)
const GLOW_RGB: Color = Color(0.60, 0.35, 0.10)
## Under the water the torch must add at least this much, and the shadow take at least this much,
## in 8-bit steps somewhere, or the check measures nothing; each pixel within this of (1 - alpha) of
## the floor's own change.
const SHOWS_AT_LEAST: int = 15
const THROUGH_TOLERANCE: float = 2.0
const JUDGED_AT_LEAST: int = 200

## Check 3: the order. Four quads on the eye's line at these depths, in every order.
const ORDER_SIZE: Vector2i = Vector2i(160, 90)
const ORDER_FOV: float = 40.0
const ORDER_DEPTHS: Array[float] = [2.0, 3.0, 4.0, 5.0]
const ORDER_HALF: float = 0.6
const ORDER_BACK: Color = Color(0.40, 0.40, 0.40)
const ORDER_KINDS: Array[StringName] = [&"water", &"fall", &"mist", &"glow"]
const ORDER_WATER: Color = Color(0.10, 0.45, 0.40, 0.6)
const ORDER_FALL: Color = Color(0.95, 0.95, 0.95, 0.5)
const ORDER_MIST: Color = Color(0.55, 0.35, 0.75, 0.45)
## Every channel of what the glow adds is 0.2 or more: Compatibility shows a darker value it hands the
## screen darker still (0.05 as 7 in 255; screen.gdshaderinc), so a dark added channel would not add as composited.
const ORDER_GLOW: Color = Color(0.30, 0.25, 0.20)
const ORDER_TOLERANCE: float = 2.0
const ORDER_APART: float = 6.0
const ORDERS_APART_AT_LEAST: int = 12
const ORDER_WINDOW: int = 1

## Check 4: the glow in haze: a 1 m card 10 m off on black, the haze taking half at 10 m.
const GLOW_SIZE: Vector2i = Vector2i(128, 128)
const GLOW_FOV: float = 12.0
const GLOW_DISTANCE: float = 10.0
const GLOW_HALF: float = 0.5
## Bright enough that at h 0.5 every channel stays 0.2 or more (Compatibility's dark end, as above).
const GLOW_CARD: Color = Color(0.90, 0.70, 0.50)
const HAZE_RGB: Vector3 = Vector3(0.75, 0.78, 0.82)
const GLOW_H: float = 0.5
const GLOW_TOLERANCE: float = 2.0

## Checks 5 to 7: the flecks, top down on ground seen orthographically, `ORTHO_SIZE` metres tall.
const FLECK_SIZE: Vector2i = Vector2i(256, 256)
const ORTHO_SIZE: float = 12.0
const ORTHO_HEIGHT: float = 10.0
const FLECK_HALF: float = 6.0
## A flecked pixel: the flecks add at least this much in some channel.
const FLECKED_AT_LEAST: int = 12
## Check 5: the share of the view the flecks lift, at least and at most (whole stretches empty).
const FLECK_SHARE: Vector2 = Vector2(0.05, 0.8)
const FLECK_LIFT_AT_LEAST: int = 60
## Check 6: the full-shadow core is where the weight-0 pair is within this of the keep line.
const CORE_WITHIN: float = 1.0
const KEEP_TOLERANCE: float = 2.0
const FLECKED_JUDGED_AT_LEAST: int = 40
## The broad unseen caster 4 m up, the sun 45 degrees down along +x.
const SLAB: AABB = AABB(Vector3(-12.0, 4.0, -12.0), Vector3(24.0, 0.2, 24.0))
## The flat card and the spray in the fleck views (x, z on the ground; the spray's height and half).
const FLAT_CARD: Rect2 = Rect2(-4.5, -4.0, 3.0, 3.0)
const FLAT_CARD_Y: float = 0.02
## The spray stands where the pattern has flecks across it (found by reading the pattern on the CPU).
const FLECK_SPRAY_AT: Vector3 = Vector3(3.0, 0.6, -4.0)
const FLECK_SPRAY_HALF: float = 1.2
const CARD_RGB: Color = Color(0.36, 0.48, 0.24)
## The patch: one figure at the origin, a wide patch at full strength so its core holds flecks. It is
## exactly full inside 0.3 of its radius (Decision 7's ellipse); judged inside `PATCH_CORE` of it.
const PATCH_HALF: float = 8.0
const PATCH_CORE: float = 0.28
## Check 7: the eye moved by whole pixels, and two world times.
const SHIFT_PIXELS: int = 37
const MOVE_TOLERANCE: int = 1
const WORLD_TIME_LATER: float = 1234.5

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _stills: bool = false
var _rig: RenderRig = null
var _bridge: RenderBridge = null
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
		await _check_water()
		await _check_order()
		await _check_glow_haze()
		await _check_flecks_show()
		await _check_flecks_keep()
		await _check_flecks_still()
		if _stills:
			await _make_stills()
		_stop()
	if _failures.is_empty():
		print("PICTURE PASS render_plain_surfaces: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_plain_surfaces: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- Check 1: the files -------------------------------------------------------------------------

func _modes(code: String) -> String:
	var mode: RegExMatch = RegEx.create_from_string("render_mode([^;]*);").search(code)
	return mode.get_string(1) if mode != null else ""


# Whether the code (its comments left out: a comment may say which clock it would read) names a clock.
func _reads_a_clock(code: String, clocks: Array[String] = CLOCKS) -> bool:
	var bare: String = RegEx.create_from_string("//[^\n]*").sub(code, "", true)
	for clock: String in clocks:
		if RegEx.create_from_string("\\b%s\\b" % clock).search(bare) != null:
			return true
	return false


func _check_code() -> void:
	for path: String in PLAIN:
		var name: String = path.get_file()
		_expect(FileAccess.file_exists(path), "%s does not exist" % name)
		if not FileAccess.file_exists(path):
			continue
		var code: String = FileAccess.get_file_as_string(path)
		var modes: String = _modes(code)
		_expect(code.begins_with("// Draws:"), "%s does not start with its comment (what it draws)" % name)
		_expect(code.contains("Texture reads:") and code.contains("Used by:"), "%s's comment does not name its texture reads and the surfaces that use it" % name)
		_expect(RegEx.create_from_string("\\bunshaded\\b").search(modes) != null, "%s is not unshaded: a plain surface takes no light and no shadow (render_mode%s)" % [name, modes])
		_expect(not code.contains("env_ground_light"), "%s takes the shared light: a plain surface takes none" % name)
		if path == FALL:
			# Place pipeline story 030, lead ruling 1 (the lead's sign-off for period-rendering): the
			# fall's sheet scrolls by the world's clock, and by no other.
			_expect(_reads_a_clock(code, [SCROLL_CLOCK]), "%s does not read %s: a fall scrolls by the world's clock (place pipeline story 030 ruling 1)" % [name, SCROLL_CLOCK])
			_expect(not _reads_a_clock(code, OTHER_CLOCKS), "%s reads a clock other than %s: a fall scrolls by the world's clock only" % [name, SCROLL_CLOCK])
		else:
			_expect(not _reads_a_clock(code), "%s reads a clock: no plain shader animates until lead decision 10 says which do" % name)
		_expect(code.contains("ALBEDO = to_screen("), "%s does not hand its colour to the screen with to_screen()" % name)
	if _failures.size() > 0:
		return
	var water: String = _modes(FileAccess.get_file_as_string(WATER))
	var fall: String = _modes(FileAccess.get_file_as_string(FALL))
	var glow: String = _modes(FileAccess.get_file_as_string(GLOW))
	var sky_code: String = FileAccess.get_file_as_string(SKY)
	for pair: Array in [["spatial_env_water", water], ["spatial_env_fall", fall]]:
		_expect(pair[1].contains("blend_mix") and pair[1].contains("depth_draw_never"), "%s does not blend over what is behind it with blend_mix and depth_draw_never (render_mode%s)" % pair)
	_expect(glow.contains("blend_add") and glow.contains("depth_draw_never"), "spatial_fx_glow does not add its light with blend_add and depth_draw_never (render_mode%s)" % glow)
	_expect(not _modes(sky_code).contains("blend_"), "spatial_env_sky blends: the sky is opaque")
	_expect(not sky_code.contains("apply_haze") and not sky_code.contains("haze_amount"), "spatial_env_sky applies the haze: the sky softens its own horizon and takes none (Decision 9)")
	for path: String in [WATER, FALL]:
		_expect(FileAccess.get_file_as_string(path).contains("apply_haze_room("), "%s does not sink into the room's haze (apply_haze_room)" % path.get_file())
	var glow_code: String = FileAccess.get_file_as_string(GLOW)
	_expect(glow_code.contains("haze_amount(") and glow_code.contains("(1.0 - h)"), "spatial_fx_glow is not scaled by (1 - h) (Decision 9)")
	_expect(not glow_code.contains("apply_haze"), "spatial_fx_glow mixes toward the haze colour: an added surface is only scaled by (1 - h)")
	# The flecks, in every grounded shader at once (story 020 ruling 6).
	_expect(FileAccess.file_exists(DAPPLE), "%s does not exist" % DAPPLE.get_file())
	if FileAccess.file_exists(DAPPLE):
		var dapple: String = FileAccess.get_file_as_string(DAPPLE)
		_expect(dapple.begins_with("// Draws:"), "env_dapple.gdshaderinc does not start with its comment")
		_expect(not _reads_a_clock(dapple), "env_dapple.gdshaderinc reads a clock: flecks do not move (art bible, How a wood is lit)")
	for path: String in GROUNDED:
		var code: String = FileAccess.get_file_as_string(path)
		var name: String = path.get_file()
		_expect(code.contains("#include \"%s\"" % DAPPLE), "%s does not take the sun flecks (%s)" % [name, DAPPLE.get_file()])
		_expect(code.contains("DAPPLE_SET_AT("), "%s does not set where its flecks are read in vertex() (DAPPLE_SET_AT)" % name)
		_expect(code.contains("COLOR.a"), "%s does not read the flecks' weight from the vertex colour's alpha" % name)


# --- Rig and scenes -----------------------------------------------------------------------------

func _start() -> void:
	_rig = RenderRig.new({"shadow_look": "c"}, null)
	_bridge = _rig.set_up()
	RenderingServer.global_shader_parameter_set("shadow_keep", SHADOW_KEEP)
	_set_haze(0.0, 1.0, 1.0)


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


func _flat(value: Color) -> ImageTexture:
	var image: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(value)
	return ImageTexture.create_from_image(image)


func _spike(name: String) -> ImageTexture:
	var image: Image = Image.new()
	var error: Error = image.load_png_from_buffer(FileAccess.get_file_as_bytes(SPIKE_TEXTURES + name + ".png"))
	_expect(error == OK, "the light spike's tile %s could not be read (%s)" % [name, error_string(error)])
	if error != OK:
		image = Image.create(4, 4, false, Image.FORMAT_RGB8)
	image.convert(Image.FORMAT_RGB8)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


# The light spike's standing card: blocks of leaf green with holes (story 020's).
func _leaf_card() -> ImageTexture:
	var side: int = 32
	var image: Image = Image.create(side, side, false, Image.FORMAT_RGBA8)
	for y: int in side:
		for x: int in side:
			var solid: bool = ((x / 4) * 7 + (y / 4) * 3) % 5 != 0 and x > 1 and x < side - 2
			image.set_pixel(x, y, Color(CARD_RGB.r, CARD_RGB.g, CARD_RGB.b, 1.0 if solid else 0.0))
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


# Top down, orthographic, `ORTHO_SIZE` metres tall, centred over (x, z).
func _ortho_scene(x: float, z: float) -> Dictionary:
	var scene: Dictionary = _scene(FLECK_SIZE, 30.0, Vector3(x, ORTHO_HEIGHT, z), Vector3(x, 0.0, z), BACKGROUND, Vector3.FORWARD)
	var camera: Camera3D = scene["camera"]
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = ORTHO_SIZE
	return scene


func _body(viewport: SubViewport, mesh: Mesh, path: String, parameters: Dictionary, priority: int = 0) -> MeshInstance3D:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = mesh
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(path) as Shader
	material.render_priority = priority
	for key: String in parameters:
		material.set_shader_parameter(key, parameters[key])
	body.material_override = material
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viewport.add_child(body)
	return body


func _caster(viewport: SubViewport, box: AABB) -> MeshInstance3D:
	var body: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = box.size
	body.mesh = mesh
	body.position = box.get_center()
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	viewport.add_child(body)
	return body


func _sun_towards(viewport: SubViewport, from: Vector3) -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	viewport.add_child(sun)
	sun.look_at_from_position(from.normalized() * 30.0, Vector3.ZERO)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())


# The sun 45 degrees down, travelling along +x (story 019's).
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


func _full_sun(_p: Vector3) -> float:
	return 1.0


func _no_sun(_p: Vector3) -> float:
	return 0.0


func _no_bake(_p: Vector3) -> Color:
	return NO_BAKE


func _flecked(_p: Vector3) -> Color:
	return NO_BAKE_FLECKED


# A quad from `corner` along `along` and `up`, facing `normal`, one vertex colour (its alpha the
# surface's own: water's depth, a fall's thinning, a grounded surface's fleck weight).
func _quad(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, colour: Color, sun: float = 0.0) -> ArrayMesh:
	var mesh: VariantMesh = VariantMesh.new()
	mesh.card(corner, along, up, normal, colour, sun, Vector3.ZERO)
	return mesh.build()


# Pixels where `image` is not the clear colour `clear` (within 1 step).
func _mask(image: Image, clear: Color) -> Dictionary:
	var found: Dictionary = {}
	for y: int in image.get_height():
		for x: int in image.get_width():
			var c: Color = image.get_pixel(x, y)
			if absf(c.r - clear.r) * 255.0 > 1.5 or absf(c.g - clear.g) * 255.0 > 1.5 or absf(c.b - clear.b) * 255.0 > 1.5:
				found[Vector2i(x, y)] = true
	return found


func _changed(a: Image, b: Image) -> Dictionary:
	var same: Dictionary = PictureMeasure.compare(a, b)
	var count: int = 0
	for y: int in a.get_height():
		for x: int in a.get_width():
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				count += 1
	same["count"] = count
	return same


# --- Check 2: water over a grounded floor; the sky ------------------------------------------------

func _check_water() -> void:
	RenderingServer.global_shader_parameter_set("haze_far_rgb", SKY_HORIZON)
	var scene: Dictionary = _scene(WATER_SIZE, WATER_FOV, WATER_EYE, WATER_LOOK, BACKGROUND)
	var viewport: SubViewport = scene["viewport"]
	var ground: VariantMesh = VariantMesh.new()
	ground.sheet(Vector3(-3, 0, 2), Vector3(6, 0, 0), Vector3(0, 0, -8), Vector3.UP, _no_bake, _full_sun, Vector3.ZERO)
	var floor_body: MeshInstance3D = _body(viewport, ground.build(), BAKED, {"albedo_tex": _flat(Color(GREY, GREY, GREY))})
	var water: MeshInstance3D = _body(viewport, _quad(Vector3(-1.5, WATER_HEIGHT, 0.0), Vector3(3, 0, 0), Vector3(0, 0, -3), Vector3.UP,
			Color(0.5, 0.5, 0.5, WATER_ALPHA)), WATER, {"water_tex": _flat(WATER_RGB)}, RenderPriorities.WATER)
	var sky: MeshInstance3D = _body(viewport, _quad(Vector3(-3, 0, -4), Vector3(6, 0, 0), Vector3(0, 3, 0), Vector3.BACK, NO_BAKE),
			SKY, {"sky_tex": _flat(SKY_RGB)})
	var others: Array[MeshInstance3D] = [
		_body(viewport, _quad(Vector3(2.6, 0, -1), Vector3(0.8, 0, 0), Vector3(0, 1.6, 0), Vector3.BACK, Color(0.5, 0.5, 0.5, FALL_RGBA.a)),
				FALL, {"fall_tex": _flat(Color(FALL_RGBA.r, FALL_RGBA.g, FALL_RGBA.b, 1.0))}, RenderPriorities.FALL),
		_body(viewport, _quad(Vector3(2.4, 0, -0.6), Vector3(0.8, 0, 0), Vector3(0, 1.0, 0), Vector3.BACK, Color(0.5, 0.5, 0.5, MIST_RGBA.a)),
				FALL, {"fall_tex": _flat(Color(MIST_RGBA.r, MIST_RGBA.g, MIST_RGBA.b, 1.0))}, RenderPriorities.MIST),
		_body(viewport, _quad(Vector3(-3.4, 0.2, -1), Vector3(0.8, 0, 0), Vector3(0, 1.2, 0), Vector3.BACK, NO_BAKE),
				GLOW, {"glow_tex": _flat(GLOW_RGB)}, RenderPriorities.GLOW),
	]
	var casters: Array[MeshInstance3D] = [_caster(viewport, FLOOR_CASTER), _caster(viewport, SKY_CASTER)]
	_sun_towards(viewport, SUN_FROM)
	var torch: Light3D = _torch(viewport, TORCH_AT)
	var frames: Dictionary = {}
	# name, floor seen, water seen, torch on, casters on, sky seen, the fall, mist and glow seen
	var order: Array = [
		["A", true, true, false, false, true, true], ["T", true, true, true, false, true, true], ["C", true, true, false, true, true, true],
		["A_no_floor", false, true, false, false, true, true], ["T_no_floor", false, true, true, false, true, true], ["C_no_floor", false, true, false, true, true, true],
		["A_no_water", true, false, false, false, false, false], ["T_no_water", true, false, true, false, false, false], ["C_no_water", true, false, false, true, false, false],
		["water_only", false, true, false, false, false, false], ["others_only", false, false, false, false, true, true],
		["sky_only", false, false, false, false, true, false], ["cards_only", false, false, false, false, false, true],
	]
	for step: Array in order:
		floor_body.visible = step[1]
		water.visible = step[2]
		torch.visible = step[3]
		for caster: MeshInstance3D in casters:
			caster.visible = step[4]
		sky.visible = step[5]
		for other: MeshInstance3D in others:
			other.visible = step[6]
		frames[step[0]] = await _grab(viewport)
	viewport.free()
	RenderingServer.global_shader_parameter_set("haze_far_rgb", Vector3.ZERO)
	_kept["water"] = frames
	if not _compat:
		_expect(not PictureMeasure.is_blank(frames["T"]), "the water view drew blank")
		return
	for pair: Array in [["T_no_floor", "the torch"], ["C_no_floor", "the casters' shadow"]]:
		var change: Dictionary = _changed(frames["A_no_floor"], frames[pair[0]])
		_info("the floor removed: %s changes %d pixels of water, sky, fall, mist and glow (worst %d in 255)" % [pair[1], change["count"], change["worst_diff"]])
		_expect(int(change["count"]) == 0, "with the floor removed %s changes %d pixels (worst %d in 255 at (%d, %d)): a plain surface takes no light and no shadow" % [
				pair[1], change["count"], change["worst_diff"], change["worst_at"].x, change["worst_at"].y])
	var water_mask: Dictionary = _mask(frames["water_only"], BACKGROUND)
	var others_mask: Dictionary = _mask(frames["others_only"], BACKGROUND)
	var under: Array[Vector2i] = []
	for at: Vector2i in water_mask:
		if not others_mask.has(at):
			under.append(at)
	_expect(under.size() >= JUDGED_AT_LEAST, "the water view shows %d pixels of water (at least %d)" % [under.size(), JUDGED_AT_LEAST])
	for pair: Array in [["T", "T_no_water", "the torch", 1.0], ["C", "C_no_water", "the shadow", -1.0]]:
		var worst: float = 0.0
		var worst_at: Vector2i = Vector2i.ZERO
		var most: float = 0.0
		for at: Vector2i in under:
			for channel: int in 3:
				var floor_change: float = (frames[pair[1]].get_pixelv(at)[channel] - frames["A_no_water"].get_pixelv(at)[channel]) * 255.0
				var seen: float = (frames[pair[0]].get_pixelv(at)[channel] - frames["A"].get_pixelv(at)[channel]) * 255.0
				most = maxf(most, seen * pair[3])
				var off: float = absf(seen - (1.0 - WATER_ALPHA) * floor_change)
				if off > worst:
					worst = off
					worst_at = at
		_info("under the water, %s: changes the view by up to %.0f in 255; the change is (1 - %.2f) of the floor's own within %.1f in 255 (worst at (%d, %d)), over %d pixels" % [
				pair[2], most, WATER_ALPHA, worst, worst_at.x, worst_at.y, under.size()])
		_expect(most >= SHOWS_AT_LEAST, "under the water %s changes the view by only %.0f in 255 (at least %d): it does not show through" % [pair[2], most, SHOWS_AT_LEAST])
		_expect(worst <= THROUGH_TOLERANCE, "under the water %s: pixel (%d, %d) is %.1f in 255 from (1 - alpha) of the floor's own change (over %.0f): the water is lit or shaded itself" % [
				pair[2], worst_at.x, worst_at.y, worst, THROUGH_TOLERANCE])
	# The sky with the floor in place: its own pixels, where no card or water stands in front of it.
	# (The fall, mist and glow show the floor through them, so with the floor in place they change as
	# the floor does; they are judged with the floor removed, above.)
	var cards_mask: Dictionary = _mask(frames["cards_only"], BACKGROUND)
	var sky_pixels: int = 0
	var sky_changed: int = 0
	for at: Vector2i in _mask(frames["sky_only"], BACKGROUND):
		if water_mask.has(at) or cards_mask.has(at):
			continue
		sky_pixels += 1
		for name: String in ["T", "C"]:
			if frames[name].get_pixelv(at) != frames["A"].get_pixelv(at):
				sky_changed += 1
	_info("the sky in the torch's reach and a caster's shadow, the floor in place (%d pixels): %d change under the torch and the shadow" % [sky_pixels, sky_changed])
	_expect(sky_pixels >= JUDGED_AT_LEAST and sky_changed == 0, "the sky changes %d pixels under the torch and the shadow (of %d)" % [sky_changed, sky_pixels])


# --- Check 3: the order -------------------------------------------------------------------------

func _permutations(items: Array) -> Array:
	if items.size() <= 1:
		return [items.duplicate()]
	var out: Array = []
	for i: int in items.size():
		var rest: Array = items.duplicate()
		var first: Variant = rest.pop_at(i)
		for tail: Array in _permutations(rest):
			out.append([first] + tail)
	return out


func _round8(c: Vector3) -> Vector3:
	return Vector3(roundf(clampf(c.x, 0.0, 1.0) * 255.0), roundf(clampf(c.y, 0.0, 1.0) * 255.0), roundf(clampf(c.z, 0.0, 1.0) * 255.0)) / 255.0


# The display colour after drawing `kinds` in that order over ORDER_BACK, each layer rounded to 8 bits.
func _composite(kinds: Array) -> Vector3:
	var c: Vector3 = Vector3(ORDER_BACK.r, ORDER_BACK.g, ORDER_BACK.b)
	for kind: StringName in kinds:
		match kind:
			&"water": c = c.lerp(Vector3(ORDER_WATER.r, ORDER_WATER.g, ORDER_WATER.b), ORDER_WATER.a)
			&"fall": c = c.lerp(Vector3(ORDER_FALL.r, ORDER_FALL.g, ORDER_FALL.b), ORDER_FALL.a)
			&"mist": c = c.lerp(Vector3(ORDER_MIST.r, ORDER_MIST.g, ORDER_MIST.b), ORDER_MIST.a)
			&"glow": c = c + Vector3(ORDER_GLOW.r, ORDER_GLOW.g, ORDER_GLOW.b)
		c = _round8(c)
	return c


func _centre(image: Image) -> Vector3:
	var sum: Vector3 = Vector3.ZERO
	var count: int = 0
	var mid: Vector2i = image.get_size() / 2
	for y: int in range(mid.y - ORDER_WINDOW, mid.y + ORDER_WINDOW + 1):
		for x: int in range(mid.x - ORDER_WINDOW, mid.x + ORDER_WINDOW + 1):
			var c: Color = image.get_pixel(x, y)
			sum += Vector3(c.r, c.g, c.b)
			count += 1
	return sum / count


func _order_body(viewport: SubViewport, kind: StringName, depth: float) -> void:
	var corner: Vector3 = Vector3(-ORDER_HALF, -ORDER_HALF, -depth)
	var along: Vector3 = Vector3(ORDER_HALF * 2.0, 0, 0)
	var up: Vector3 = Vector3(0, ORDER_HALF * 2.0, 0)
	match kind:
		&"water":
			_body(viewport, _quad(corner, along, up, Vector3.BACK, Color(0.5, 0.5, 0.5, ORDER_WATER.a)), WATER,
					{"water_tex": _flat(Color(ORDER_WATER.r, ORDER_WATER.g, ORDER_WATER.b))}, RenderPriorities.of(kind))
		&"fall", &"mist":
			var rgba: Color = ORDER_FALL if kind == &"fall" else ORDER_MIST
			_body(viewport, _quad(corner, along, up, Vector3.BACK, Color(0.5, 0.5, 0.5, rgba.a)), FALL,
					{"fall_tex": _flat(Color(rgba.r, rgba.g, rgba.b, 1.0))}, RenderPriorities.of(kind))
		&"glow":
			_body(viewport, _quad(corner, along, up, Vector3.BACK, NO_BAKE), GLOW, {"glow_tex": _flat(ORDER_GLOW)}, RenderPriorities.of(kind))


func _check_order() -> void:
	var fixed: Vector3 = _composite(ORDER_KINDS)
	var worst: float = 0.0
	var worst_text: String = ""
	var apart: int = 0
	var frames: Dictionary = {}
	for depths: Array in _permutations([0, 1, 2, 3]):
		var scene: Dictionary = _scene(ORDER_SIZE, ORDER_FOV, Vector3.ZERO, Vector3(0, 0, -1), ORDER_BACK)
		var viewport: SubViewport = scene["viewport"]
		var by_depth: Array = []
		for i: int in ORDER_KINDS.size():
			_order_body(viewport, ORDER_KINDS[i], ORDER_DEPTHS[depths[i]])
			by_depth.append([ORDER_DEPTHS[depths[i]], ORDER_KINDS[i]])
		var image: Image = await _grab(viewport)
		viewport.free()
		var name: String = "-".join(by_depth.map(func(e: Array) -> String: return "%s@%.0f" % [e[1], e[0]]))
		frames[name] = image
		by_depth.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		var back_to_front: Vector3 = _composite(by_depth.map(func(e: Array) -> StringName: return e[1]))
		var seen: Vector3 = _centre(image)
		var off: float = maxf(maxf(absf(seen.x - fixed.x), absf(seen.y - fixed.y)), absf(seen.z - fixed.z)) * 255.0
		var spread: float = maxf(maxf(absf(back_to_front.x - fixed.x), absf(back_to_front.y - fixed.y)), absf(back_to_front.z - fixed.z)) * 255.0
		if spread >= ORDER_APART:
			apart += 1
		if off > worst:
			worst = off
			worst_text = "%s: drew %s, the fixed order gives %s" % [name, seen * 255.0, fixed * 255.0]
		if not _compat:
			_expect(not PictureMeasure.is_blank(image), "the order view %s drew blank" % name)
	_kept["order"] = frames
	if not _compat:
		return
	_info("water, fall, mist and glow on one line in 24 depth orders: the worst is %.1f in 255 from water, fall, mist, glow composited by hand (%s); %d of 24 orders draw at least %.0f apart back to front" % [
			worst, worst_text, apart, ORDER_APART])
	_expect(worst <= ORDER_TOLERANCE, "the blended surfaces do not draw in the fixed order: %.1f in 255 off (%s)" % [worst, worst_text])
	_expect(apart >= ORDERS_APART_AT_LEAST, "only %d of 24 depth orders differ back to front (at least %d): the check cannot tell the orders apart" % [apart, ORDERS_APART_AT_LEAST])


# --- Check 4: a glow in haze --------------------------------------------------------------------

func _glow_frame(most: float) -> Dictionary:
	_set_haze(most, GLOW_DISTANCE / log(2.0), 1.0)
	var scene: Dictionary = _scene(GLOW_SIZE, GLOW_FOV, Vector3.ZERO, Vector3(0, 0, -1), Color(0, 0, 0))
	var viewport: SubViewport = scene["viewport"]
	_body(viewport, _quad(Vector3(-GLOW_HALF, -GLOW_HALF, -GLOW_DISTANCE), Vector3(GLOW_HALF * 2.0, 0, 0), Vector3(0, GLOW_HALF * 2.0, 0), Vector3.BACK, NO_BAKE),
			GLOW, {"glow_tex": _flat(GLOW_CARD)}, RenderPriorities.GLOW)
	var image: Image = await _grab(viewport)
	var camera: Camera3D = scene["camera"]
	var low: Vector2 = camera.unproject_position(Vector3(-GLOW_HALF * 0.8, GLOW_HALF * 0.8, -GLOW_DISTANCE))
	var high: Vector2 = camera.unproject_position(Vector3(GLOW_HALF * 0.8, -GLOW_HALF * 0.8, -GLOW_DISTANCE))
	viewport.free()
	return {"image": image, "rect": Rect2i(Vector2i(low), Vector2i(high - low))}


func _check_glow_haze() -> void:
	RenderingServer.global_shader_parameter_set("haze_near_rgb", HAZE_RGB)
	RenderingServer.global_shader_parameter_set("haze_far_rgb", HAZE_RGB)
	RenderingServer.global_shader_parameter_set("haze_tone_span", Vector2(0.0, 1000.0))
	var clear: Dictionary = await _glow_frame(0.0)
	var hazed: Dictionary = await _glow_frame(0.93)
	_set_haze(0.0, 1.0, 1.0)
	RenderingServer.global_shader_parameter_set("haze_near_rgb", Vector3.ZERO)
	RenderingServer.global_shader_parameter_set("haze_far_rgb", Vector3.ZERO)
	RenderingServer.global_shader_parameter_set("haze_tone_span", Vector2(0.0, 1.0))
	_kept["glow"] = {"clear": clear["image"], "hazed": hazed["image"]}
	if not _compat:
		_expect(not PictureMeasure.is_blank(hazed["image"]), "the glow view drew blank")
		return
	var rect: Rect2i = clear["rect"]
	var worst: float = 0.0
	var worst_text: String = ""
	var count: int = 0
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var a: Color = clear["image"].get_pixel(x, y)
			var b: Color = hazed["image"].get_pixel(x, y)
			count += 1
			for channel: int in 3:
				var off: float = absf(b[channel] - a[channel] * (1.0 - GLOW_H)) * 255.0
				if off > worst:
					worst = off
					worst_text = "(%d, %d) %s: clear %d, hazed %d, clear x (1 - h) %.1f" % [x, y, ["red", "green", "blue"][channel], roundi(a[channel] * 255.0), roundi(b[channel] * 255.0), a[channel] * (1.0 - GLOW_H) * 255.0]
	var centre: Vector2i = rect.get_center()
	_info("a glow card 10 m off at h %.2f (haze colour %s): clear %s, hazed %s at its centre; worst %.1f in 255 from clear x (1 - h) over %d pixels, %s" % [
			GLOW_H, HAZE_RGB, clear["image"].get_pixelv(centre), hazed["image"].get_pixelv(centre), worst, count, worst_text])
	_expect(count >= JUDGED_AT_LEAST, "the glow view judges %d pixels (at least %d)" % [count, JUDGED_AT_LEAST])
	_expect(worst <= GLOW_TOLERANCE, "a glow card at h %.1f is %.1f in 255 from the clear card x (1 - h) (over %.0f): %s" % [GLOW_H, worst, GLOW_TOLERANCE, worst_text])


# --- Checks 5 and 6: the flecks show, and keep to the shadow tone -------------------------------

# The fleck view: top down over ground at fleck weight `weight`, `s` from `sun` (1 or 0): grounded
# ground (x below 0), blended ground (x above 0), a flat cut-out card and a spray, the sun along +x.
# `slab` adds the broad caster; `listed` lists one figure at the origin with a wide patch at full.
func _fleck_frame(weight: float, s: float, slab: bool, listed: bool) -> Dictionary:
	var scene: Dictionary = _ortho_scene(0.0, 0.0)
	var viewport: SubViewport = scene["viewport"]
	var camera: Camera3D = scene["camera"]
	var colour: Color = Color(0.5, 0.5, 0.5, weight)
	var grey: ImageTexture = _flat(Color(GREY, GREY, GREY))
	var sun_at: Callable = _full_sun if s >= 1.0 else _no_sun
	var bake: Callable = func(_p: Vector3) -> Color: return colour
	var left: VariantMesh = VariantMesh.new()
	left.sheet(Vector3(-FLECK_HALF - 1.0, 0, FLECK_HALF + 1.0), Vector3(FLECK_HALF + 1.0, 0, 0), Vector3(0, 0, -2.0 * FLECK_HALF - 2.0), Vector3.UP, bake, sun_at, Vector3.ZERO)
	_body(viewport, left.build(), BAKED, {"albedo_tex": grey})
	var right: VariantMesh = VariantMesh.new()
	right.sheet(Vector3(0, 0, FLECK_HALF + 1.0), Vector3(FLECK_HALF + 1.0, 0, 0), Vector3(0, 0, -2.0 * FLECK_HALF - 2.0), Vector3.UP, bake, sun_at, Vector3.ZERO)
	_body(viewport, right.build(), BLEND, {"base_tex": grey, "over_tex": grey, "second_tex": grey})
	var card: VariantMesh = VariantMesh.new()
	card.card(Vector3(FLAT_CARD.position.x, FLAT_CARD_Y, FLAT_CARD.end.y), Vector3(FLAT_CARD.size.x, 0, 0), Vector3(0, 0, -FLAT_CARD.size.y), Vector3.UP, colour, s, Vector3.ZERO)
	_body(viewport, card.build(), CUTOUT, {"card_tex": _flat(CARD_RGB)})
	var spray: VariantMesh = VariantMesh.new()
	spray.sprite(FLECK_SPRAY_AT, FLECK_SPRAY_HALF, colour, s, Vector3.ZERO)
	_body(viewport, spray.build(), SPRITE, {"card_tex": _flat(CARD_RGB)})
	if slab:
		_caster(viewport, SLAB)
	_sun_along_x(viewport)
	var patches: Array[FeetPatch] = []
	if listed:
		var patch: FeetPatch = FeetPatch.new()
		patch.centre = Vector3.ZERO
		patch.facing = Vector2(0.0, -1.0)
		patch.half_along = PATCH_HALF
		patch.half_across = PATCH_HALF
		patch.strength = 1.0
		patches.append(patch)
	_bridge.mover_feet().write(patches, [] as Array[FeetSkirt])
	var image: Image = await _grab(viewport)
	_bridge.mover_feet().write([] as Array[FeetPatch], [] as Array[FeetSkirt])
	var kinds: Dictionary = _fleck_kinds(camera)
	viewport.free()
	return {"image": image, "kinds": kinds}


# Each pixel of the fleck view by what it shows: "ground", "blend", "card", "spray" (a margin left
# round each edge, so no pixel is half one thing).
func _fleck_kinds(camera: Camera3D) -> Dictionary:
	var kinds: Dictionary = {}
	var margin: float = 0.1
	var spray_reach: float = FLECK_SPRAY_HALF + margin
	for y: int in FLECK_SIZE.y:
		for x: int in FLECK_SIZE.x:
			var p: Vector3 = camera.project_ray_origin(Vector2(x + 0.5, y + 0.5))
			var kind: String = "ground" if p.x < -margin else ("blend" if p.x > margin else "")
			if FLAT_CARD.grow(margin).has_point(Vector2(p.x, p.z)):
				kind = "card" if FLAT_CARD.grow(-margin).has_point(Vector2(p.x, p.z)) else ""
			if absf(p.x - FLECK_SPRAY_AT.x) < spray_reach and absf(p.z - FLECK_SPRAY_AT.z) < spray_reach:
				kind = "spray" if absf(p.x - FLECK_SPRAY_AT.x) < FLECK_SPRAY_HALF - margin and absf(p.z - FLECK_SPRAY_AT.z) < FLECK_SPRAY_HALF - margin else ""
			if kind != "":
				kinds[Vector2i(x, y)] = kind
	return kinds


func _check_flecks_show() -> void:
	var bare: Dictionary = await _fleck_frame(0.0, 0.0, false, false)
	var flecked: Dictionary = await _fleck_frame(1.0, 0.0, false, false)
	_kept["flecks_show"] = {"bare": bare["image"], "flecked": flecked["image"]}
	if not _compat:
		_expect(not PictureMeasure.is_blank(flecked["image"]), "the fleck view drew blank")
		return
	var counts: Dictionary = {}
	var lifted: Dictionary = {}
	var most: Dictionary = {}
	for at: Vector2i in bare["kinds"]:
		var kind: String = bare["kinds"][at]
		counts[kind] = int(counts.get(kind, 0)) + 1
		var lift: int = _lift(bare["image"], flecked["image"], at)
		most[kind] = maxi(int(most.get(kind, 0)), lift)
		if lift >= FLECKED_AT_LEAST:
			lifted[kind] = int(lifted.get(kind, 0)) + 1
	for kind: String in ["ground", "blend", "card", "spray"]:
		var share: float = float(lifted.get(kind, 0)) / maxf(float(counts.get(kind, 0)), 1.0)
		_info("the flecks at weight 1 on the %s: lift %.1f%% of it by %d in 255 or more, by up to %d" % [kind, share * 100.0, FLECKED_AT_LEAST, most.get(kind, 0)])
		_expect(int(most.get(kind, 0)) >= FLECK_LIFT_AT_LEAST, "the flecks on the %s lift it by only %d in 255 (at least %d): they are not read" % [kind, most.get(kind, 0), FLECK_LIFT_AT_LEAST])
		if kind == "ground" or kind == "blend":
			_expect(share >= FLECK_SHARE.x and share <= FLECK_SHARE.y, "the flecks on the %s lift %.1f%% of it (between %.0f%% and %.0f%%: flecks with whole stretches empty)" % [
					kind, share * 100.0, FLECK_SHARE.x * 100.0, FLECK_SHARE.y * 100.0])


# The most the flecks add to one pixel, in 8-bit steps, over the three channels.
func _lift(bare: Image, flecked: Image, at: Vector2i) -> int:
	var a: Color = bare.get_pixelv(at)
	var b: Color = flecked.get_pixelv(at)
	return maxi(maxi(roundi((b.r - a.r) * 255.0), roundi((b.g - a.g) * 255.0)), roundi((b.b - a.b) * 255.0))


# The worst distance of `shut` from `to_display(keep x to_light(open))`, per channel, over `pixels`.
func _from_keep(open: Image, shut: Image, at: Vector2i) -> Dictionary:
	var worst: float = 0.0
	var text: String = ""
	for channel: int in 3:
		var a: float = open.get_pixelv(at)[channel]
		var line: float = PictureMeasure.to_display(SHADOW_KEEP[channel] * PictureMeasure.to_light(a)) * 255.0
		var off: float = absf(shut.get_pixelv(at)[channel] * 255.0 - line)
		if off > worst:
			worst = off
			text = "%s open %d, shaded %d, keep line %.1f" % [["red", "green", "blue"][channel], roundi(a * 255.0), roundi(shut.get_pixelv(at)[channel] * 255.0), line]
	return {"off": worst, "text": text}


# The shadow's full-strength core (from the weight-0 pair) and, in it, each flecked pixel of the
# weight-1 pair judged against the keep line. `kinds_judged` names the kinds that must be judged.
func _judge_keep(label: String, bare_open: Dictionary, bare_shut: Dictionary, open: Dictionary, shut: Dictionary, kinds_judged: Array, within: float = INF) -> void:
	var judged: Dictionary = {}
	var worst: Dictionary = {}
	var worst_text: Dictionary = {}
	var metres_per_pixel: float = ORTHO_SIZE / float(FLECK_SIZE.y)
	for at: Vector2i in bare_open["kinds"]:
		var kind: String = bare_open["kinds"][at]
		var ground_at: Vector2 = (Vector2(at) + Vector2(0.5, 0.5) - Vector2(FLECK_SIZE) * 0.5) * metres_per_pixel
		if ground_at.length() > within:
			continue
		if float(_from_keep(bare_open["image"], bare_shut["image"], at)["off"]) > CORE_WITHIN:
			continue
		if _lift(bare_open["image"], open["image"], at) < FLECKED_AT_LEAST:
			continue
		judged[kind] = int(judged.get(kind, 0)) + 1
		var found: Dictionary = _from_keep(open["image"], shut["image"], at)
		if float(found["off"]) >= float(worst.get(kind, -1.0)):
			worst[kind] = found["off"]
			worst_text[kind] = "(%d, %d) %s" % [at.x, at.y, found["text"]]
	for kind: String in kinds_judged:
		_info("%s, flecked %s: %d pixels judged in the core; worst %.1f in 255 from the keep line, %s" % [label, kind, judged.get(kind, 0), worst.get(kind, 0.0), worst_text.get(kind, "none")])
		_expect(int(judged.get(kind, 0)) >= FLECKED_JUDGED_AT_LEAST, "%s: only %d flecked %s pixels in the core (at least %d): the check measures nothing" % [label, judged.get(kind, 0), kind, FLECKED_JUDGED_AT_LEAST])
		_expect(float(worst.get(kind, 0.0)) <= KEEP_TOLERANCE, "%s: a fleck lifts the %s past its keep: %s, %.1f in 255 off (over %.0f)" % [label, kind, worst_text.get(kind, ""), worst.get(kind, 0.0), KEEP_TOLERANCE])


func _check_flecks_keep() -> void:
	var bare_open: Dictionary = await _fleck_frame(0.0, 1.0, false, false)
	var bare_shut: Dictionary = await _fleck_frame(0.0, 1.0, true, false)
	var open: Dictionary = await _fleck_frame(1.0, 1.0, false, false)
	var shut: Dictionary = await _fleck_frame(1.0, 1.0, true, false)
	var patch_bare_open: Dictionary = await _fleck_frame(0.0, 0.0, false, false)
	var patch_bare_shut: Dictionary = await _fleck_frame(0.0, 0.0, false, true)
	var patch_open: Dictionary = await _fleck_frame(1.0, 0.0, false, false)
	var patch_shut: Dictionary = await _fleck_frame(1.0, 0.0, false, true)
	_kept["flecks_shadow"] = {"open": open["image"], "shut": shut["image"]}
	_kept["flecks_patch"] = {"open": patch_open["image"], "shut": patch_shut["image"]}
	if not _compat:
		_expect(not PictureMeasure.is_blank(shut["image"]), "the fleck shadow view drew blank")
		return
	_judge_keep("full shadow at s 1", bare_open, bare_shut, open, shut, ["ground", "blend", "card", "spray"])
	_judge_keep("the patch at full at s 0", patch_bare_open, patch_bare_shut, patch_open, patch_shut, ["ground", "blend"], PATCH_HALF * PATCH_CORE)


# --- Check 7: the flecks do not move ------------------------------------------------------------

# The fleck view at weight 1, s 0, from an eye over (x, 0) at world time `time`.
func _still_frame(x: float, time: float) -> Image:
	var scene: Dictionary = _ortho_scene(x, 0.0)
	var viewport: SubViewport = scene["viewport"]
	var colour: Color = Color(0.5, 0.5, 0.5, 1.0)
	var grey: ImageTexture = _flat(Color(GREY, GREY, GREY))
	var ground: VariantMesh = VariantMesh.new()
	ground.sheet(Vector3(-3.0 * FLECK_HALF, 0, FLECK_HALF + 1.0), Vector3(6.0 * FLECK_HALF, 0, 0), Vector3(0, 0, -2.0 * FLECK_HALF - 2.0), Vector3.UP,
			func(_p: Vector3) -> Color: return colour, _no_sun, Vector3.ZERO)
	_body(viewport, ground.build(), BAKED, {"albedo_tex": grey})
	var card: VariantMesh = VariantMesh.new()
	card.card(Vector3(FLAT_CARD.position.x, FLAT_CARD_Y, FLAT_CARD.end.y), Vector3(FLAT_CARD.size.x, 0, 0), Vector3(0, 0, -FLAT_CARD.size.y), Vector3.UP, colour, 0.0, Vector3.ZERO)
	_body(viewport, card.build(), CUTOUT, {"card_tex": _flat(CARD_RGB)})
	var spray: VariantMesh = VariantMesh.new()
	spray.sprite(FLECK_SPRAY_AT, FLECK_SPRAY_HALF, colour, 0.0, Vector3.ZERO)
	_body(viewport, spray.build(), SPRITE, {"card_tex": _flat(CARD_RGB)})
	_sun_along_x(viewport)
	RenderingServer.global_shader_parameter_set("world_time", time)
	var image: Image = await _grab(viewport)
	RenderingServer.global_shader_parameter_set("world_time", 0.0)
	viewport.free()
	return image


func _check_flecks_still() -> void:
	var step: float = ORTHO_SIZE / float(FLECK_SIZE.y)
	var first: Image = await _still_frame(0.0, 0.0)
	var later: Image = await _still_frame(0.0, WORLD_TIME_LATER)
	var moved: Image = await _still_frame(SHIFT_PIXELS * step, 0.0)
	_kept["flecks_still"] = {"first": first, "moved": moved}
	if not _compat:
		_expect(not PictureMeasure.is_blank(first), "the fleck view drew blank")
		return
	var change: Dictionary = _changed(first, later)
	_info("the flecks at world time 0 and %.1f s: %d pixels differ (worst %d in 255)" % [WORLD_TIME_LATER, change["count"], change["worst_diff"]])
	_expect(int(change["count"]) == 0, "the flecks change with world time: %d pixels differ (worst %d in 255)" % [change["count"], change["worst_diff"]])
	var worst: int = 0
	var worst_at: Vector2i = Vector2i.ZERO
	for y: int in FLECK_SIZE.y:
		for x: int in range(SHIFT_PIXELS, FLECK_SIZE.x):
			var a: Color = first.get_pixel(x, y)
			var b: Color = moved.get_pixel(x - SHIFT_PIXELS, y)
			var off: int = maxi(maxi(absi(roundi((a.r - b.r) * 255.0)), absi(roundi((a.g - b.g) * 255.0))), absi(roundi((a.b - b.b) * 255.0)))
			if off > worst:
				worst = off
				worst_at = Vector2i(x, y)
	_info("the eye moved %d pixels (%.3f m) sideways: the ground, the flat card and the spray where the views overlap differ by at most %d in 255 (at (%d, %d))" % [
			SHIFT_PIXELS, SHIFT_PIXELS * step, worst, worst_at.x, worst_at.y])
	_expect(worst <= MOVE_TOLERANCE, "the flecks move as the eye moves: %d in 255 at (%d, %d) where the two views overlap (at most %d)" % [worst, worst_at.x, worst_at.y, MOVE_TOLERANCE])


# --- Stills -------------------------------------------------------------------------------------

# Story 020's sign-off: a spray and a card standing in flecked shade, with a trunk, at the eye's height.
func _flecked_shade(weight: float) -> Image:
	var scene: Dictionary = _scene(Vector2i(960, 540), 60.0, Vector3(0.0, 1.6, 4.0), Vector3(0.0, 0.8, -2.0), Color(0.16, 0.22, 0.17))
	var viewport: SubViewport = scene["viewport"]
	var shade: Color = Color(0.22, 0.27, 0.20, weight)
	var ground: VariantMesh = VariantMesh.new()
	ground.sheet(Vector3(-8, 0, 6), Vector3(16, 0, 0), Vector3(0, 0, -16), Vector3.UP, func(_p: Vector3) -> Color: return shade, _no_sun, Vector3.ZERO, 0.5)
	_body(viewport, ground.build(), BAKED, {"albedo_tex": _spike("paving")})
	var trunk: VariantMesh = VariantMesh.new()
	trunk.sheet(Vector3(-0.3, 0, -2.5), Vector3(0.6, 0, 0), Vector3(0, 4, 0), Vector3.BACK, func(_p: Vector3) -> Color: return shade, _no_sun, Vector3.ZERO, 1.0)
	_body(viewport, trunk.build(), BAKED, {"albedo_tex": _spike("dressed")})
	var card: VariantMesh = VariantMesh.new()
	card.card(Vector3(-2.2, 0, -1.0), Vector3(1.0, 0, 0), Vector3(0, 1.4, 0), Vector3.BACK, shade, 0.0, Vector3.ZERO)
	_body(viewport, card.build(), CUTOUT, {"card_tex": _leaf_card()})
	var spray: VariantMesh = VariantMesh.new()
	spray.sprite(Vector3(1.6, 0.9, -0.8), 0.6, shade, 0.0, Vector3.ZERO)
	_body(viewport, spray.build(), SPRITE, {"card_tex": _leaf_card()})
	_sun_towards(viewport, SUN_FROM)
	var image: Image = await _grab(viewport)
	viewport.free()
	return image


func _save(image: Image, name: String, scale: int) -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var copy: Image = image.duplicate()
	copy.resize(copy.get_width() * scale, copy.get_height() * scale, Image.INTERPOLATE_NEAREST)
	copy.save_png(out_dir.path_join(name + ".png"))


func _make_stills() -> void:
	var water: Dictionary = _kept["water"]
	_save(water["A"], "water_over_floor_torch_off", 2)
	_save(water["T"], "water_over_floor_torch_on", 2)
	_save(water["C"], "water_over_floor_caster_shadow", 2)
	_save(water["T_no_floor"], "water_floor_removed_torch_on", 2)
	var order: Dictionary = _kept["order"]
	_save(order["water@2-fall@3-mist@4-glow@5"], "four_overlapping_water_nearest", 4)
	_save(order["water@5-fall@4-mist@3-glow@2"], "four_overlapping_water_farthest", 4)
	_save(_kept["glow"]["clear"], "glow_clear_air", 2)
	_save(_kept["glow"]["hazed"], "glow_in_haze_h50", 2)
	_save(await _flecked_shade(1.0), "flecked_shade_spray_and_card", 1)
	_save(await _flecked_shade(0.0), "shade_spray_and_card_no_flecks", 1)
	_save(_kept["flecks_shadow"]["open"], "flecks_s1_open", 2)
	_save(_kept["flecks_shadow"]["shut"], "flecks_s1_full_shadow", 2)
	_save(_kept["flecks_patch"]["open"], "flecks_s0_open", 2)
	_save(_kept["flecks_patch"]["shut"], "flecks_s0_patch_at_full", 2)
	var stamp: String = "Story 021 stills. Godot %s, %s, adapter %s, written %s.\n%s\nThe run's figures:\n%s\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(),
			Time.get_datetime_string_from_system(), _stills_list(), "\n".join(_figures)]
	var file: FileAccess = FileAccess.open(ProjectSettings.globalize_path(OUT_DIR).path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()


func _stills_list() -> String:
	return ("Every view is drawn by the renderer on %s unless named, enlarged with nearest filtering by the factor given.\n" % BACKGROUND_NAME
			+ "water_over_floor_torch_off / _torch_on / _caster_shadow (2x): a grey grounded floor (s 1, no haze) under still water (alpha %.2f), the sky quad behind, a fall and mist to the right, a glow card to the left; the torch 1 m over the floor (energy 1, range 10, warm) off, then on; then two unseen casters, one throwing onto the floor under the water, one onto the sky.\n" % WATER_ALPHA
			+ "water_floor_removed_torch_on (2x): the same with the floor removed and the torch on: the water, sky, fall, mist and glow are as with the torch off.\n"
			+ "four_overlapping_water_nearest / _water_farthest (4x, on grey 0.40): water, a fall, mist and a glow card on one line from the eye at 2 to 5 m, water nearest, then water farthest: the centre is the same colour (water, fall, mist, glow, whatever their depths).\n"
			+ "glow_clear_air / glow_in_haze_h50 (2x, on black): a glow card 10 m off with no haze, then with the haze taking half there (haze colour %s): the card is half as bright and never greyed.\n" % HAZE_RGB
			+ "flecked_shade_spray_and_card / shade_spray_and_card_no_flecks (960 by 540, as drawn, on dark green (0.16, 0.22, 0.17)): the eye at 1.6 m in green shade (bake 0.22, 0.27, 0.20, s 0) over the light spike's paving, a trunk of its dressed stone, a standing cut-out card (left) and a leaf spray (right) with fleck weight 1, the sun from %s; then the same at weight 0.\n" % SUN_FROM
			+ "flecks_s1_open / flecks_s1_full_shadow (2x): top down, s 1, fleck weight 1: grounded ground (left), blended ground (right), a flat cut-out card and a spray; then a broad unseen slab casting the sun's shadow over all of it (shadow_keep %s): the flecks sink with the ground to the keep.\n" % SHADOW_KEEP
			+ "flecks_s0_open / flecks_s0_patch_at_full (2x): the same at s 0, then one figure listed at the centre with a wide patch at full strength.\n")
