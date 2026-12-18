## Place pipeline story 029's picture test (criterion 3; lead ruling 14): the test-only place
## `wood_proving` is baked by a second engine process, as the owner bakes it, and its cell 0_0 is
## loaded from `cell.scn` and drawn through the production shaders with the manifest's haze, shadow
## keep and sun, as `tests/integration/places/kit_trees_shot.gd` draws it. Every eye looks straight
## down, north up, so a column of the picture is a line across the ground running north to south.
## Checks (under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. The border: from an eye over the dirt path's north border, the picture's top rows are grass
##     coloured (green over red), its bottom rows road coloured (red over green), and between them
##     stands a band of rows whose colour lies between the two. No hard line: down the picture, no
##     row's mean colour steps from the row above by more than `STEP_MAX`.
##  2. The bake's light still varies across the blended ground: grass in a tree's shade is darker
##     than grass in the open.
## Each row's colour is its mean across the picture, so a tile's own speckle does not count as a step.
## Run: `bash tests/picture/run_picture.sh place_ground_blend`. Retained stills go to
## `production/qa/evidence/place-pipeline-story-029-ground-blend/` only with `-- --stills` after the
## script.
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/place-pipeline-story-029-ground-blend/"
const PLACE: String = "wood_proving"
const BAKE_OUT: String = "user://place_ground_blend_picture"
const CELL: String = "0_0"
## The bake's limit here, seconds (the place bakes in about 15).
const BAKE_LIMIT: String = "170"
const SIZE: Vector2i = Vector2i(320, 180)
const FOV: float = 75.0
const VIEW_NEAR: float = 0.1
const VIEW_FAR: float = 1000.0
const SETTLE_FRAMES: int = 12
## A point of the path's north border in open light, metres: the path runs west to east, 3 m wide
## about z 32, so north of this is grass and south of it is road.
const BORDER_POINT: Vector3 = Vector3(36.0, 0.0, 30.5)
## The border eye's height over the place's base, metres: close enough that the fall is many rows.
const BORDER_HEIGHT: float = 1.2
## Open grass north-west of the arrival, and grass in a tree's shade north of the path, metres.
const LIT_POINT: Vector3 = Vector3(27.0, 0.0, 24.7)
const SHADED_POINT: Vector3 = Vector3(44.7, 0.0, 29.3)
## The light eyes' height over the place's base, metres.
const LIGHT_HEIGHT: float = 1.0
## The rows whose mean is the grass colour (the picture's top) and the road colour (its bottom).
const GRASS_ROWS: Vector2i = Vector2i(4, 24)
const ROAD_ROWS: Vector2i = Vector2i(156, 176)
## Grass is green over red, and road red over green, by at least this, in 255ths.
const KIND_MARGIN: float = 8.0
## A band row's red less green lies between these shares of the way from grass to road.
const BAND_SPAN: Vector2 = Vector2(0.25, 0.75)
## At least this many rows stand in the band (a hard line leaves none, or one; the fall drawn here fills 12).
const BAND_ROWS_MIN: int = 8
## No row's mean steps from the row above by more than this on any channel, in 255ths.
const STEP_MAX: float = 2.0
## Shaded grass is at most this share of open grass, mean of the three channels.
const SHADE_SHARE_MAX: float = 0.8

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _rig: RenderRig = null
var _bridge: RenderBridge = null
var _manifest: PlaceManifest = null
var _kept: Dictionary = {}


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _run() -> void:
	_compat = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	var scene: PackedScene = _bake()
	_rig = RenderRig.new()
	_bridge = _rig.set_up()
	if scene == null or _manifest == null:
		_expect(false, "%s did not bake, or its manifest or its cell %s did not load" % [PLACE, CELL])
	else:
		_write_globals()
		await _check_border(scene)
		await _check_light(scene)
	# The cell's materials go before the bridge takes the globals away (a material would warn).
	scene = null
	_manifest = null
	if OS.get_cmdline_user_args().has("--stills"):
		_save_stills()
	await process_frame
	await process_frame
	_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS place_ground_blend: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL place_ground_blend: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- Check 1: the border ------------------------------------------------------------------------

func _check_border(scene: PackedScene) -> void:
	var image: Image = await _look_down(scene, BORDER_POINT, BORDER_HEIGHT)
	_kept["picture-path-border-from-above"] = image
	if image == null or image.is_empty() or PictureMeasure.is_blank(image):
		_expect(false, "the border view drew blank")
		return
	var rows: Array[Vector3] = _row_means(image)
	var grass: Vector3 = _mean_of(rows, GRASS_ROWS)
	var road: Vector3 = _mean_of(rows, ROAD_ROWS)
	var grass_lean: float = grass.x - grass.y
	var road_lean: float = road.x - road.y
	print("PICTURE info: grass rows %d to %d mean %s (red less green %.1f); road rows %d to %d mean %s (red less green %.1f), in 255ths" % [
			GRASS_ROWS.x, GRASS_ROWS.y, _text(grass), grass_lean, ROAD_ROWS.x, ROAD_ROWS.y, _text(road), road_lean])
	if not _compat:
		return
	_expect(grass_lean <= -KIND_MARGIN, "north of the border is not grass coloured: red less green is %.1f in 255, over %.1f" % [grass_lean, -KIND_MARGIN])
	_expect(road_lean >= KIND_MARGIN, "south of the border is not road coloured: red less green is %.1f in 255, under %.1f (the path is not drawn)" % [road_lean, KIND_MARGIN])
	var span: float = road_lean - grass_lean
	var band: int = 0
	var band_first: int = -1
	var band_last: int = -1
	var worst: float = 0.0
	var worst_row: int = 0
	for y: int in range(1, rows.size()):
		var step: Vector3 = (rows[y] - rows[y - 1]).abs()
		var most: float = maxf(step.x, maxf(step.y, step.z))
		if most > worst:
			worst = most
			worst_row = y
		var share: float = (rows[y].x - rows[y].y - grass_lean) / span if span > 0.0 else -1.0
		if share >= BAND_SPAN.x and share <= BAND_SPAN.y:
			band += 1
			band_first = y if band_first < 0 else band_first
			band_last = y
	print("PICTURE info: %d rows stand between grass and road (%.2f to %.2f of the way), rows %d to %d; the worst step between two rows is %.2f in 255 at row %d" % [
			band, BAND_SPAN.x, BAND_SPAN.y, band_first, band_last, worst, worst_row])
	_expect(band >= BAND_ROWS_MIN, "only %d rows stand between the grass and the road colour, under %d: the border is a hard line" % [band, BAND_ROWS_MIN])
	_expect(worst <= STEP_MAX, "row %d steps from the row above by %.2f in 255, over %.1f: the border is a hard line" % [worst_row, worst, STEP_MAX])


# --- Check 2: the bake's light ------------------------------------------------------------------

func _check_light(scene: PackedScene) -> void:
	var lit: Image = await _look_down(scene, LIT_POINT, LIGHT_HEIGHT)
	var shaded: Image = await _look_down(scene, SHADED_POINT, LIGHT_HEIGHT)
	_kept["picture-grass-in-the-open"] = lit
	_kept["picture-grass-in-shade"] = shaded
	if lit == null or shaded == null or lit.is_empty() or shaded.is_empty() or PictureMeasure.is_blank(lit):
		_expect(false, "a light view drew blank")
		return
	var all: Vector2i = Vector2i(0, SIZE.y)
	var open_mean: Vector3 = _mean_of(_row_means(lit), all)
	var shade_mean: Vector3 = _mean_of(_row_means(shaded), all)
	var open_level: float = (open_mean.x + open_mean.y + open_mean.z) / 3.0
	var shade_level: float = (shade_mean.x + shade_mean.y + shade_mean.z) / 3.0
	print("PICTURE info: grass in the open %s (mean %.1f), grass in shade %s (mean %.1f), in 255ths: the shade is %.2f of the open" % [
			_text(open_mean), open_level, _text(shade_mean), shade_level, shade_level / maxf(open_level, 0.001)])
	if not _compat:
		return
	_expect(open_mean.y - open_mean.x >= KIND_MARGIN, "the open grass is not grass coloured: %s" % _text(open_mean))
	_expect(shade_level <= open_level * SHADE_SHARE_MAX, "grass in shade (mean %.1f) is not darker than %.2f of grass in the open (mean %.1f): the bake's light does not vary across the ground" % [
			shade_level, SHADE_SHARE_MAX, open_level])


# --- helpers ------------------------------------------------------------------------------------

# Bakes the place as `bake_place.gd` is run by the owner; loads its manifest and cell 0_0's scene.
func _bake() -> PackedScene:
	var args: Array[String] = [BAKE_LIMIT, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", PLACE, "--out", BAKE_OUT]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0:
		print("PICTURE info: the bake exited %d:\n%s" % [code, "\n".join(out)])
		return null
	var manifest_path: String = BAKE_OUT + "/manifest.res"
	var path: String = BAKE_OUT + "/" + CELL + "/cell.scn"
	if not FileAccess.file_exists(manifest_path) or not FileAccess.file_exists(path):
		return null
	_manifest = ResourceLoader.load(manifest_path, "", ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene


# The manifest's figures, as `RenderBridge._write_manifest_globals` writes them for a held place.
func _write_globals() -> void:
	var haze: HazeFigures = _manifest.haze
	RenderingServer.global_shader_parameter_set(&"haze_reach", haze.reach)
	RenderingServer.global_shader_parameter_set(&"haze_curve", haze.curve)
	RenderingServer.global_shader_parameter_set(&"haze_most", haze.most)
	RenderingServer.global_shader_parameter_set(&"haze_end", HazeFormulas.haze_end(_manifest.far_far, _manifest.view_far, VIEW_FAR))
	RenderingServer.global_shader_parameter_set(&"haze_tone_span", haze.tone_span)
	RenderingServer.global_shader_parameter_set(&"haze_near_rgb", _rgb(haze.near_colour))
	RenderingServer.global_shader_parameter_set(&"haze_far_rgb", _rgb(haze.far_colour))
	RenderingServer.global_shader_parameter_set(&"shadow_keep", _rgb(_manifest.shadow_keep))


static func _rgb(colour: Color) -> Vector3:
	return Vector3(colour.r, colour.g, colour.b)


# Draws the cell from `height` metres over `point`, looking straight down with north up, under the
# manifest's sun.
func _look_down(scene: PackedScene, point: Vector3, height: float) -> Image:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = SIZE
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var camera: Camera3D = Camera3D.new()
	camera.fov = FOV
	camera.near = VIEW_NEAR
	camera.far = VIEW_FAR
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	var far: Color = _manifest.haze.far_colour
	environment.background_color = Color(far.r, far.g, far.b, 1.0)
	camera.environment = environment
	viewport.add_child(camera)
	camera.look_at_from_position(point + Vector3(0.0, height, 0.0), point, Vector3(0.0, 0.0, -1.0))
	var sun: DirectionalLight3D = _bridge.make_sun()
	sun.basis = Basis.looking_at(-_manifest.sun_direction.normalized(), Vector3.UP)
	viewport.add_child(sun)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())
	viewport.add_child(scene.instantiate())
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGBA8)
	_bridge.hand_sun(null)
	viewport.free()
	return image


# Each row's mean colour across the picture, in 255ths.
func _row_means(image: Image) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for y: int in image.get_height():
		var sum: Vector3 = Vector3.ZERO
		for x: int in image.get_width():
			var c: Color = image.get_pixel(x, y)
			sum += Vector3(c.r, c.g, c.b)
		out.append(sum * 255.0 / float(image.get_width()))
	return out


# The mean of `rows` from `span.x` up to, not counting, `span.y`.
func _mean_of(rows: Array[Vector3], span: Vector2i) -> Vector3:
	var sum: Vector3 = Vector3.ZERO
	for y: int in range(span.x, span.y):
		sum += rows[y]
	return sum / float(maxi(span.y - span.x, 1))


func _text(colour: Vector3) -> String:
	return "(%.1f, %.1f, %.1f)" % [colour.x, colour.y, colour.z]


func _save_stills() -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	for key: String in _kept:
		var image: Image = _kept[key]
		if image == null or image.is_empty():
			continue
		var copy: Image = image.duplicate()
		copy.resize(copy.get_width() * 3, copy.get_height() * 3, Image.INTERPOLATE_NEAREST)
		copy.save_png(out_dir.path_join(key + ".png"))
	var stamp: String = "Story 029 picture-test stills. Godot %s, %s, adapter %s, written %s.\nwood_proving baked by tools/bake_place.gd in a second process; cell 0_0 loaded from its cell.scn and drawn through the production shaders with the manifest's haze, shadow keep and sun, every eye looking straight down with north up, 320 by 180 enlarged 3 times with nearest filtering.\npicture-path-border-from-above: from %.1f m over the path's north border at (36, 30.5): grass above, road below, the fall between them.\npicture-grass-in-the-open: grass from %.1f m over (27, 24.7), in open light.\npicture-grass-in-shade: grass from %.1f m over (44.7, 29.3), in a tree's shade.\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system(),
			BORDER_HEIGHT, LIGHT_HEIGHT, LIGHT_HEIGHT]
	var file: FileAccess = FileAccess.open(out_dir.path_join("picture-stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()
