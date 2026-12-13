## Period rendering story 037's picture test (art director's sign-off on story 028, conditions on the
## switch; art bible Section 6, "every world texture is read with linear filtering and mipmaps"):
## `spatial_env_cutout` reads its card with `filter_linear_mipmap`, and a far crown of the stand-in
## leaf card keeps at least 95 percent of the pixels the full-resolution crown covers.
## Run: `bash tests/picture/run_picture.sh render_cutout_mips`. Retained stills and `stamp.txt` go to
## `production/qa/evidence/period-rendering-story-037-cutout-mips/` (or `--out DIR`) only with
## `-- --stills` given to the suite itself (run godot directly; the runner passes its trailing
## arguments to the engine).
## Checks:
##  1. The production shader declares `card_tex` with `filter_linear_mipmap`.
##  2. A crown of crossed cut-out cards (story 028's crown) at 30, 60 and 100 m, drawn with the
##     production shader and with the same code reading `filter_linear` (the full-resolution crown,
##     the baseline): the production crown covers at least 95 percent of the baseline's pixels.
##  3. The near cut-out (story 028's view): imported against script-loaded, mean under 1 in 255.
## The figures are printed, and with `--stills` written to `stamp.txt` beside the stills.
extends SceneTree

const VariantMesh = preload("res://tests/fixtures/render/variant_mesh.gd")
const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-037-cutout-mips/"
const CUTOUT_SHADER: String = "res://src/render/shaders/spatial_env_cutout.gdshader"
const CUTOUT: String = "res://assets/art/world/foliage/leafcard.png"
const MIPPED_READ: String = "card_tex : filter_linear_mipmap,"
const FULL_READ: String = "card_tex : filter_linear,"
## Story 037: the share of the full-resolution crown's pixels the mipmapped crown must keep.
const COVERAGE_LEAST: float = 0.95
## ADR-0002 Validation 11: imported against script-loaded, mean under 1 in 255.
const IMPORT_MEAN_LIMIT: float = 1.0

const SIZE: Vector2i = Vector2i(960, 540)
const FOV: float = 70.0
const EYE: Vector3 = Vector3(0.0, 1.6, 0.0)
const BACKGROUND: Color = Color(0.04, 0.05, 0.05)
const NO_BAKE: Color = Color(0.5, 0.5, 0.5, 0.0)
const OPEN: float = 1.0
const SUN_FROM: Vector3 = Vector3(-0.5, 0.7, 0.3)
const CARD_CORNER: Vector3 = Vector3(-1.0, 0.6, -2.2)
const CARD_SIDE: float = 2.0
const CARD_LOOK: Vector3 = Vector3(0.0, 1.6, -3.0)
## The far crown: cards of 2.5 m crossed about its centre, 6 m up, seen from the eye (as story 028).
const CROWN_HEIGHT: float = 6.0
const CROWN_CARD: float = 2.5
const CROWN_DISTANCES: Array[float] = [30.0, 60.0, 100.0]
## Each card: its centre's offset from the crown's centre (m) and its turn about the upright (deg).
const CROWN_CARDS: Array[Vector4] = [
	Vector4(0.0, 0.0, 0.0, 0.0), Vector4(0.0, 0.0, 0.0, 60.0), Vector4(0.0, 0.0, 0.0, 120.0),
	Vector4(-1.2, 0.6, 0.3, 30.0), Vector4(1.1, 0.5, -0.2, 90.0), Vector4(0.2, 1.3, 0.1, 150.0),
	Vector4(-0.6, -0.9, -0.4, 75.0), Vector4(0.8, -0.8, 0.5, 15.0), Vector4(-0.1, 0.4, 1.0, 105.0),
]
## A pixel belongs to the crown when a channel is more than this many steps off the background.
const COVER_STEPS: int = 2
const SETTLE_FRAMES: int = 4

var _failures: Array[String] = []
var _checks: int = 0
var _stills: bool = false
var _out: String = OUT_DIR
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
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_stills = args.has("--stills")
	var at: int = args.find("--out")
	if at >= 0 and at + 1 < args.size():
		_out = args[at + 1]
	var code: String = (load(CUTOUT_SHADER) as Shader).code
	_expect(code.contains(MIPPED_READ), "spatial_env_cutout.gdshader does not read card_tex with filter_linear_mipmap (art bible Section 6)")
	_start()
	await _check_crown(code)
	await _check_near()
	if _stills:
		_save_stills()
	_stop()
	if _failures.is_empty():
		print("PICTURE PASS render_cutout_mips: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_cutout_mips: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


func _start() -> void:
	_rig = RenderRig.new({}, null)
	_bridge = _rig.set_up()
	RenderingServer.global_shader_parameter_set("haze_reach", 1.0)
	RenderingServer.global_shader_parameter_set("haze_curve", 1.0)
	RenderingServer.global_shader_parameter_set("haze_most", 0.0)


func _stop() -> void:
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	_rig.free_all()
	_rig = null
	_bridge = null


func _scene(look: Vector3) -> SubViewport:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = SIZE
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.fov = FOV
	camera.far = 200.0
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = BACKGROUND
	camera.environment = environment
	viewport.add_child(camera)
	root.add_child(viewport)
	camera.look_at_from_position(EYE, look)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	viewport.add_child(sun)
	sun.look_at_from_position(SUN_FROM.normalized() * 30.0, Vector3.ZERO)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())
	return viewport


func _body(viewport: SubViewport, mesh: Mesh, shader: Shader, parameters: Dictionary) -> void:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = mesh
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	for key: String in parameters:
		material.set_shader_parameter(key, parameters[key])
	body.material_override = material
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viewport.add_child(body)


func _grab(viewport: SubViewport) -> Image:
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	viewport.free()
	await process_frame
	return image


# The image at `path` loaded by script as the look test did, no mipmaps.
func _script_loaded(path: String) -> ImageTexture:
	var image: Image = Image.new()
	var error: Error = image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	_expect(error == OK, "%s could not be read as a PNG (%s)" % [path, error_string(error)])
	return ImageTexture.create_from_image(image)


# --- Check 2: the far crown ---------------------------------------------------------------------------

# The production code reading its card at full resolution only (`filter_linear`): the baseline.
func _full_resolution(code: String) -> Shader:
	var turned: String = code.replace(MIPPED_READ, FULL_READ)
	var shader: Shader = Shader.new()
	shader.code = turned
	return shader


func _draw_crown(distance: float, shader: Shader) -> Image:
	var centre: Vector3 = Vector3(0.0, CROWN_HEIGHT, -distance)
	var viewport: SubViewport = _scene(centre)
	var mesh: VariantMesh = VariantMesh.new()
	for card: Vector4 in CROWN_CARDS:
		var turn: float = deg_to_rad(card.w)
		var along: Vector3 = Vector3(cos(turn), 0.0, sin(turn)) * CROWN_CARD
		var up: Vector3 = Vector3.UP * CROWN_CARD
		var middle: Vector3 = centre + Vector3(card.x, card.y, card.z)
		mesh.card(middle - along * 0.5 - up * 0.5, along, up, along.cross(up).normalized(), NO_BAKE, OPEN, Vector3.ZERO)
	_body(viewport, mesh.build(), shader, {"card_tex": load(CUTOUT) as Texture2D})
	return await _grab(viewport)


func _covered(image: Image) -> int:
	var data: PackedByteArray = image.get_data()
	var back: PackedByteArray = PackedByteArray([BACKGROUND.r8, BACKGROUND.g8, BACKGROUND.b8])
	var count: int = 0
	for i: int in range(0, data.size(), 4):
		if absi(data[i] - back[0]) > COVER_STEPS or absi(data[i + 1] - back[1]) > COVER_STEPS or absi(data[i + 2] - back[2]) > COVER_STEPS:
			count += 1
	return count


func _check_crown(code: String) -> void:
	var production: Shader = load(CUTOUT_SHADER) as Shader
	var full: Shader = _full_resolution(code)
	for distance: float in CROWN_DISTANCES:
		var baseline: Image = await _draw_crown(distance, full)
		var mipped: Image = await _draw_crown(distance, production)
		var a: int = _covered(baseline)
		var b: int = _covered(mipped)
		_expect(a > 0 and b > 0, "the crown at %d m drew nothing (full resolution: %d pixels, production: %d)" % [distance, a, b])
		var share: float = float(b) / float(maxi(1, a))
		_info("crown at %d m: covers %d pixels at full resolution (filter_linear), %d as the shader is (%.1f%%, at least %.0f%% to pass)" % [
				distance, a, b, 100.0 * share, 100.0 * COVERAGE_LEAST])
		_expect(share >= COVERAGE_LEAST, "the crown at %d m keeps %.1f%% of the full-resolution coverage, under %.0f%%" % [distance, 100.0 * share, 100.0 * COVERAGE_LEAST])
		_kept["crown_%dm" % distance] = [baseline, mipped]



# --- Check 3: the near cut-out --------------------------------------------------------------------------

func _draw_card(texture: Texture2D) -> Image:
	var viewport: SubViewport = _scene(CARD_LOOK)
	var mesh: VariantMesh = VariantMesh.new()
	mesh.card(CARD_CORNER, Vector3.RIGHT * CARD_SIDE, Vector3.UP * CARD_SIDE, Vector3.BACK, NO_BAKE, OPEN, Vector3.ZERO)
	_body(viewport, mesh.build(), load(CUTOUT_SHADER) as Shader, {"card_tex": texture})
	return await _grab(viewport)


func _check_near() -> void:
	var imported: Image = await _draw_card(load(CUTOUT) as Texture2D)
	var scripted: Image = await _draw_card(_script_loaded(CUTOUT))
	_kept["near"] = [imported, scripted]
	_expect(_covered(imported) > 0, "the imported cut-out drew nothing at the near view")
	var figures: Dictionary = PictureMeasure.compare(scripted, imported)
	_info("the cut-out, near view: imported against script-loaded: mean %.4f in 255 (under %.1f to pass), worst %d" % [figures["mean"], IMPORT_MEAN_LIMIT, figures["worst_diff"]])
	_expect(figures["mean"] < IMPORT_MEAN_LIMIT, "the near cut-out, imported against script-loaded, mean %.4f in 255, not under %.1f" % [figures["mean"], IMPORT_MEAN_LIMIT])


# --- Stills -----------------------------------------------------------------------------------------------

func _save_stills() -> void:
	var folder: String = ProjectSettings.globalize_path(_out) if _out.begins_with("res://") else _out
	DirAccess.make_dir_recursive_absolute(folder)
	for distance: float in CROWN_DISTANCES:
		var pair: Array = _kept["crown_%dm" % distance]
		_side_by_side(pair[0], pair[1]).save_png(folder.path_join("crown_%dm_full_resolution_left_mipmap_right.png" % distance))
		_crop_crown(_side_by_side(pair[0], pair[1])).save_png(folder.path_join("crown_%dm_full_resolution_left_mipmap_right_crop.png" % distance))
	var near: Array = _kept["near"]
	_side_by_side(near[0], near[1]).save_png(folder.path_join("cutout_near_imported_left_script_right.png"))
	var file: FileAccess = FileAccess.open(folder.path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string("Story 037, spatial_env_cutout card_tex filter_linear_mipmap\n" + "\n".join(_figures) + "\n")
	file.close()
	print("PICTURE info: stills saved to ", folder)


func _side_by_side(left: Image, right: Image) -> Image:
	var both: Image = Image.create(left.get_width() * 2, left.get_height(), false, Image.FORMAT_RGBA8)
	both.blit_rect(left, Rect2i(Vector2i.ZERO, left.get_size()), Vector2i.ZERO)
	both.blit_rect(right, Rect2i(Vector2i.ZERO, right.get_size()), Vector2i(left.get_width(), 0))
	return both


# The middle band of a side-by-side crown pair, scaled up 4 times with no smoothing, to judge by eye.
func _crop_crown(pair: Image) -> Image:
	var half: int = pair.get_width() / 2
	var box: Vector2i = Vector2i(160, 120)
	var crop: Image = Image.create(box.x * 2, box.y, false, Image.FORMAT_RGBA8)
	for side: int in 2:
		var from: Vector2i = Vector2i(side * half + half / 2 - box.x / 2, pair.get_height() / 2 - box.y / 2)
		crop.blit_rect(pair, Rect2i(from, box), Vector2i(side * box.x, 0))
	crop.resize(box.x * 2 * 4, box.y * 4, Image.INTERPOLATE_NEAREST)
	return crop
