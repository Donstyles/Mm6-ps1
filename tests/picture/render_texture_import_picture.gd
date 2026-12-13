## Period rendering story 028's picture test (ADR-0002 Implementation Guidelines, Textures;
## Validation 11; Verification Required 10 and 13): world textures are imported on purpose. The
## first imported tile (`assets/art/world/tiles/paving.png`) and the first imported cut-out
## (`assets/art/world/foliage/leafcard.png`), both the look test's own images (lead decision 9),
## are drawn on a grounded stand-in beside the same image loaded by script as the look test did.
## Run: `bash tests/picture/run_picture.sh render_texture_import`. Retained stills and the run's
## figures go to `production/qa/evidence/period-rendering-story-028-texture-import/` (or `--out DIR`)
## only with `-- --stills` given to the suite itself (run godot directly; the runner passes its
## trailing arguments to the engine).
## Checks:
##  1. The project's import default for textures and every `.import` file under `assets/art/world/`
##     carry the world settings: lossless (`compress/mode` 0), `mipmaps/generate` on,
##     `detect_3d/compress_to` 0 (off); a cut-out under `foliage/` also `process/fix_alpha_border`
##     on. The first tile and cut-out each have an `.import` file, load as a `CompressedTexture2D`
##     that holds mipmaps and is not block-compressed, and are no wider than 512 px (art bible
##     Section 6, 2026-12-14). Every setting the importer wrote is printed (the evidence's record).
##  2. Near view, the tile on a grounded floor (`spatial_env_baked`, `filter_linear_mipmap`): the
##     imported texture against the script-loaded one with its mipmaps made by `Image`: mean under
##     1 in 255 (Validation 11).
##  3. Near view, the cut-out on a standing card (`spatial_env_cutout`, as it is): the imported
##     texture against the script-loaded one with no mipmaps, as the look test loaded its cards:
##     mean under 1 in 255.
##  4. A far foliage crown of crossed cut-out cards at 30 m and 60 m, drawn with
##     `spatial_env_cutout` as it is (`filter_linear`: no mip level read) and with the same code
##     reading `filter_linear_mipmap` (the smaller mip levels): both draw; the share of the crown
##     each covers is printed. Whether the outline is kept is `art-director`'s judgement on the
##     stills, not this suite's (Verification Required 13).
## The value of `rendering/textures/default_filters/use_nearest_mipmap_filter` is printed; with
## `--stills` the near tile view is saved under that value's name, and when the other value's still
## is already in the folder (a run from a copy of the project with the setting flipped) the two are
## compared and the difference printed (Verification Required 10).
extends SceneTree

const VariantMesh = preload("res://tests/fixtures/render/variant_mesh.gd")
const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-028-texture-import/"
const BAKED: String = "res://src/render/shaders/spatial_env_baked.gdshader"
const CUTOUT_SHADER: String = "res://src/render/shaders/spatial_env_cutout.gdshader"
const WORLD_DIR: String = "res://assets/art/world/"
const FOLIAGE_DIR: String = "res://assets/art/world/foliage/"
## Lead decision 9: the look test's own images are the first world textures (stand-ins).
const TILE: String = "res://assets/art/world/tiles/paving.png"
const CUTOUT: String = "res://assets/art/world/foliage/leafcard.png"
const DEFAULTS_SETTING: String = "importer_defaults/texture"
const NEAREST_SETTING: String = "rendering/textures/default_filters/use_nearest_mipmap_filter"
## ADR-0002 Guidelines, Textures: every world texture's import settings (names read from the
## 4.7.2 importer's own `.import` output; ADR-0002 calls them unverified).
const WORLD_SETTINGS: Dictionary = {"compress/mode": 0, "mipmaps/generate": true, "detect_3d/compress_to": 0}
## A cut-out also keeps its colour out past its edge, so filtering finds no dark rim.
const CUTOUT_SETTINGS: Dictionary = {"process/fix_alpha_border": true}
## Art bible Section 6 (owner ruling 2026-12-14): no world texture is larger than 512 px.
const WORLD_TEXTURE_MOST: int = 512
## ADR-0002 Validation 11: imported against script-loaded, mean under 1 in 255.
const IMPORT_MEAN_LIMIT: float = 1.0

const SIZE: Vector2i = Vector2i(960, 540)
const FOV: float = 70.0
const EYE: Vector3 = Vector3(0.0, 1.6, 0.0)
const BACKGROUND: Color = Color(0.04, 0.05, 0.05)
## The near tile view: a floor from 2 m behind the eye to 60 m ahead, 4 m a tile (art bible: 512 px
## over 4 m), looked at 6 m ahead so the floor runs from full size to small mip levels.
const FLOOR_LOOK: Vector3 = Vector3(0.0, 0.0, -6.0)
const FLOOR_CORNER: Vector3 = Vector3(-20.0, 0.0, 2.0)
const FLOOR_ALONG: Vector3 = Vector3(40.0, 0.0, 0.0)
const FLOOR_UP: Vector3 = Vector3(0.0, 0.0, -62.0)
const TILE_METRES: float = 4.0
## Open ground with no bake: the vertex colour 0.5 is light x 1; `s` 1.
const NO_BAKE: Color = Color(0.5, 0.5, 0.5, 0.0)
const OPEN: float = 1.0
const SUN_FROM: Vector3 = Vector3(-0.5, 0.7, 0.3)
## The near cut-out view: a 2 m card 2.2 m ahead, at eye height.
const CARD_CORNER: Vector3 = Vector3(-1.0, 0.6, -2.2)
const CARD_SIDE: float = 2.0
const CARD_LOOK: Vector3 = Vector3(0.0, 1.6, -3.0)
## The far crown: cards of 2.5 m crossed about its centre, 6 m up, seen from the eye.
const CROWN_HEIGHT: float = 6.0
const CROWN_CARD: float = 2.5
const CROWN_DISTANCES: Array[float] = [30.0, 60.0]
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
	_check_imports()
	if _failures.is_empty():
		_start()
		await _check_tile()
		await _check_cutout()
		await _check_crown()
		if _stills:
			_save_stills()
		_stop()
	if _failures.is_empty():
		print("PICTURE PASS render_texture_import: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_texture_import: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- Check 1: the import settings -----------------------------------------------------------------

func _check_imports() -> void:
	var defaults: Variant = ProjectSettings.get_setting(DEFAULTS_SETTING, {})
	_expect(defaults is Dictionary, "the project sets no import default for textures (%s)" % DEFAULTS_SETTING)
	if defaults is Dictionary:
		_expect_settings("the project's import default (%s)" % DEFAULTS_SETTING, defaults, WORLD_SETTINGS)
	for path: String in [TILE, CUTOUT]:
		_expect(FileAccess.file_exists(path + ".import"), "%s has no .import file: a world texture is an imported file" % path)
	var imports: PackedStringArray = _import_files(WORLD_DIR)
	_expect(not imports.is_empty(), "no .import file under %s" % WORLD_DIR)
	for path: String in imports:
		var config: ConfigFile = ConfigFile.new()
		_expect(config.load(path) == OK, "%s could not be read" % path)
		_expect(config.get_value("remap", "importer", "") == "texture", "%s is not imported as a texture" % path)
		var params: Dictionary = {}
		for key: String in config.get_section_keys("params"):
			params[key] = config.get_value("params", key)
		_info("%s: %s" % [path.trim_prefix(WORLD_DIR), JSON.stringify(params, "", true)])
		_expect_settings(path, params, WORLD_SETTINGS)
		if path.begins_with(FOLIAGE_DIR):
			_expect_settings(path, params, CUTOUT_SETTINGS)
	for path: String in [TILE, CUTOUT]:
		if not FileAccess.file_exists(path + ".import"):
			continue
		var texture: Texture2D = load(path) as Texture2D
		_expect(texture is CompressedTexture2D, "%s does not load as a CompressedTexture2D" % path)
		if texture == null:
			continue
		var image: Image = texture.get_image()
		_expect(image.has_mipmaps(), "%s holds no mipmaps (mipmaps/generate)" % path)
		_expect(not image.is_compressed(), "%s is block-compressed (%s): world textures stay lossless" % [path, image.get_format()])
		_expect(maxi(image.get_width(), image.get_height()) <= WORLD_TEXTURE_MOST, "%s is %dx%d, over the art bible's %d px" % [path, image.get_width(), image.get_height(), WORLD_TEXTURE_MOST])
		_info("%s loads %dx%d, format %d, %d mip levels" % [path, image.get_width(), image.get_height(), image.get_format(), image.get_mipmap_count()])


func _expect_settings(where: String, have: Dictionary, wanted: Dictionary) -> void:
	for key: String in wanted:
		_expect(have.has(key) and have[key] == wanted[key], "%s: %s is %s, wanted %s" % [where, key, have.get(key, "(not set)"), wanted[key]])


func _import_files(folder: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".import"):
			found.append(folder.path_join(file))
	for sub: String in DirAccess.get_directories_at(folder):
		found.append_array(_import_files(folder.path_join(sub)))
	return found


# --- Rig and scenes ---------------------------------------------------------------------------------

func _start() -> void:
	_rig = RenderRig.new({}, null)
	_bridge = _rig.set_up()
	RenderingServer.global_shader_parameter_set("haze_reach", 1.0)
	RenderingServer.global_shader_parameter_set("haze_curve", 1.0)
	RenderingServer.global_shader_parameter_set("haze_most", 0.0)
	_info("%s = %s" % [NEAREST_SETTING, ProjectSettings.get_setting(NEAREST_SETTING, false)])


func _stop() -> void:
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	_rig.free_all()
	_rig = null
	_bridge = null


# The image at `path` loaded by script as the look test did (`Image` from the PNG, mipmaps made
# by `Image` only when `mipmaps`).
func _script_loaded(path: String, mipmaps: bool) -> ImageTexture:
	var image: Image = Image.new()
	var error: Error = image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	_expect(error == OK, "%s could not be read as a PNG (%s)" % [path, error_string(error)])
	if mipmaps:
		image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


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


func _flat(_p: Vector3) -> Color:
	return NO_BAKE


func _open(_p: Vector3) -> float:
	return OPEN


# --- Check 2: the tile ---------------------------------------------------------------------------------

func _draw_floor(texture: Texture2D) -> Image:
	var viewport: SubViewport = _scene(FLOOR_LOOK)
	var mesh: VariantMesh = VariantMesh.new()
	mesh.sheet(FLOOR_CORNER, FLOOR_ALONG, FLOOR_UP, Vector3.UP, _flat, _open, Vector3.ZERO, 1.0 / TILE_METRES)
	_body(viewport, mesh.build(), load(BAKED) as Shader, {"albedo_tex": texture})
	return await _grab(viewport)


func _check_tile() -> void:
	var imported: Image = await _draw_floor(load(TILE) as Texture2D)
	var scripted: Image = await _draw_floor(_script_loaded(TILE, true))
	_kept["tile_imported"] = imported
	_kept["tile_script"] = scripted
	_judge_pair("the tile, near view (spatial_env_baked, filter_linear_mipmap)", imported, scripted)


func _judge_pair(name: String, imported: Image, scripted: Image) -> void:
	_expect(not PictureMeasure.is_blank(imported), "%s: the imported texture drew nothing" % name)
	var figures: Dictionary = PictureMeasure.compare(scripted, imported)
	_info("%s: imported against script-loaded: mean %.4f in 255 (under %.1f to pass), worst %d, %.4f%% of pixels off by more than %d" % [
			name, figures["mean"], IMPORT_MEAN_LIMIT, figures["worst_diff"], figures["share_over"] * 100.0, PictureMeasure.OFF_STEPS])
	_expect(figures["mean"] < IMPORT_MEAN_LIMIT, "%s: imported against script-loaded, mean %.4f in 255, not under %.1f (Validation 11)" % [name, figures["mean"], IMPORT_MEAN_LIMIT])


# --- Check 3: the cut-out ----------------------------------------------------------------------------

func _draw_card(texture: Texture2D) -> Image:
	var viewport: SubViewport = _scene(CARD_LOOK)
	var mesh: VariantMesh = VariantMesh.new()
	mesh.card(CARD_CORNER, Vector3.RIGHT * CARD_SIDE, Vector3.UP * CARD_SIDE, Vector3.BACK, NO_BAKE, OPEN, Vector3.ZERO)
	_body(viewport, mesh.build(), load(CUTOUT_SHADER) as Shader, {"card_tex": texture})
	return await _grab(viewport)


func _check_cutout() -> void:
	var imported: Image = await _draw_card(load(CUTOUT) as Texture2D)
	var scripted: Image = await _draw_card(_script_loaded(CUTOUT, false))
	_kept["cutout_imported"] = imported
	_kept["cutout_script"] = scripted
	_judge_pair("the cut-out, near view (spatial_env_cutout, filter_linear_mipmap)", imported, scripted)


# --- Check 4: the far crown --------------------------------------------------------------------------

# The cut-out's own code reading its card with `filter_linear_mipmap`: the smaller mip levels.
func _mipmapped_cutout() -> Shader:
	var code: String = (load(CUTOUT_SHADER) as Shader).code
	var turned: String = code
	_expect(code.contains("card_tex : filter_linear_mipmap,"), "spatial_env_cutout.gdshader no longer reads card_tex with filter_linear_mipmap (story 037)")
	var shader: Shader = Shader.new()
	shader.code = turned
	return shader


# The cut-out's code reading its card with `filter_linear` (no mip level), the look test's read.
func _full_resolution_cutout() -> Shader:
	var shader: Shader = Shader.new()
	shader.code = (load(CUTOUT_SHADER) as Shader).code.replace("card_tex : filter_linear_mipmap,", "card_tex : filter_linear,")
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


func _check_crown() -> void:
	var production: Shader = _full_resolution_cutout()
	var mipmapped: Shader = _mipmapped_cutout()
	for distance: float in CROWN_DISTANCES:
		var as_is: Image = await _draw_crown(distance, production)
		var with_mips: Image = await _draw_crown(distance, mipmapped)
		var a: int = _covered(as_is)
		var b: int = _covered(with_mips)
		_expect(a > 0 and b > 0, "the crown at %d m drew nothing (as it is: %d pixels, mipmapped: %d)" % [distance, a, b])
		_info("crown at %d m: covers %d pixels as it is (filter_linear), %d with filter_linear_mipmap (%.1f%% of the first)" % [
				distance, a, b, 100.0 * float(b) / float(maxi(1, a))])
		_kept["crown_%dm_as_is" % distance] = as_is
		_kept["crown_%dm_mipmapped" % distance] = with_mips


# --- Stills -------------------------------------------------------------------------------------------

func _save_stills() -> void:
	var folder: String = ProjectSettings.globalize_path(_out) if _out.begins_with("res://") else _out
	DirAccess.make_dir_recursive_absolute(folder)
	_side_by_side(_kept["tile_imported"], _kept["tile_script"]).save_png(folder.path_join("tile_near_imported_left_script_right.png"))
	_side_by_side(_kept["cutout_imported"], _kept["cutout_script"]).save_png(folder.path_join("cutout_near_imported_left_script_right.png"))
	for distance: float in CROWN_DISTANCES:
		var pair: Image = _side_by_side(_kept["crown_%dm_as_is" % distance], _kept["crown_%dm_mipmapped" % distance])
		pair.save_png(folder.path_join("crown_%dm_linear_left_mipmap_right.png" % distance))
		_crop_crown(pair).save_png(folder.path_join("crown_%dm_linear_left_mipmap_right_crop.png" % distance))
	var nearest: bool = ProjectSettings.get_setting(NEAREST_SETTING, false)
	var own: Image = _kept["tile_imported"]
	own.save_png(folder.path_join("tile_near_use_nearest_mipmap_filter_%s.png" % nearest))
	var other_path: String = folder.path_join("tile_near_use_nearest_mipmap_filter_%s.png" % (not nearest))
	if FileAccess.file_exists(other_path):
		var other: Image = Image.load_from_file(other_path)
		other.convert(Image.FORMAT_RGBA8)
		var figures: Dictionary = PictureMeasure.compare(other, own)
		_info("%s %s against %s, tile near view: mean %.4f in 255, worst %d, %.4f%% of pixels off by more than %d" % [
				NEAREST_SETTING, nearest, not nearest, figures["mean"], figures["worst_diff"], figures["share_over"] * 100.0, PictureMeasure.OFF_STEPS])
	var file: FileAccess = FileAccess.open(folder.path_join("figures_use_nearest_mipmap_filter_%s.txt" % nearest), FileAccess.WRITE)
	file.store_string("\n".join(_figures) + "\n")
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
