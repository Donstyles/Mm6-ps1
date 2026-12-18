## Place pipeline story 030, criterion 3 and lead ruling 9 (the fall moves with the world's clock
## and only with it): the test-only place `fall_proving` is baked by a second engine process, as
## the owner bakes it, and its cell 0_0 is loaded from `cell.scn` and drawn through the production
## shaders with the manifest's haze, shadow keep and sun, from the pool's far bank. The global
## `world_time` is written as the render bridge writes it. Four views:
##   at_t      the place at `world_time` t;
##   again     the place at t once more (the world stopped);
##   at_later  the place at t + 0.5;
##   alone     the sheet's mesh alone (fall shader, fall tile) over a plain pale background.
## A pixel is on the sheet where `alone` differs from its background. Checks (under Compatibility;
## under Mobile or Forward+ only that the views draw):
##  1. The sheet draws: its pixels fill a share of the picture.
##  2. Stopped, nothing moves: `again` is `at_t` within the kept pictures' limits, on the sheet and
##     off it.
##  3. Running, the sheet moves: a good share of the sheet's pixels differ between `at_t` and
##     `at_later`.
##  4. Nothing else moves: off the sheet (and a pixel's margin round it) `at_later` is `at_t`
##     within the same limits.
## Run: `bash tests/picture/run_picture.sh place_waterfall_moves`. Retained stills go to
## `production/qa/evidence/place-pipeline-story-030-waterfall/` only with `-- --stills` after the
## script.
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/place-pipeline-story-030-waterfall/"
const PLACE: String = "fall_proving"
const BAKE_OUT: String = "user://place_waterfall_moves_picture"
const CELL: String = "0_0"
## The bake's limit here, seconds (the place bakes in well under 15).
const BAKE_LIMIT: String = "170"
const SIZE: Vector2i = Vector2i(320, 180)
const FOV: float = 75.0
const VIEW_NEAR: float = 0.1
const VIEW_FAR: float = 1000.0
const SETTLE_FRAMES: int = 12
## The eye, on the pool's far bank, and what it looks at, metres.
const EYE: Vector3 = Vector3(32.5, 1.7, 45.5)
const LOOK_AT: Vector3 = Vector3(32.0, 6.0, 27.0)
## The clock's two readings, seconds: the criterion's t and t + 0.5.
const T: float = 10.0
const LATER: float = 0.5
const WORLD_TIME: StringName = &"world_time"
const FALL_SHADER: StringName = &"spatial_env_fall"
const FALL_TILE: String = "res://assets/art/world/tiles/fall.png"
## The plain background `alone` is drawn over.
const PALE: Color = Color(0.1, 0.9, 0.1, 1.0)
## A pixel is on the sheet where `alone` is off its background by more than this, summed over the
## channels, in 255ths.
const SHEET_MIN: float = 24.0
## At least this share of the picture is sheet.
const SHEET_SHARE_MIN: float = 0.02
## A sheet pixel has moved when the two pictures differ there by at least this, summed over the
## channels, in 255ths; at least `MOVED_SHARE_MIN` of the sheet's pixels must.
const MOVED_MIN: float = 9.0
const MOVED_SHARE_MIN: float = 0.3
## How many pixels round the sheet are left out of "off the sheet" (the blended edge's filtering).
const MARGIN: int = 2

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
		await _check_fall(scene)
	# The cell's materials go before the bridge takes the globals away (a material would warn).
	scene = null
	_manifest = null
	if OS.get_cmdline_user_args().has("--stills"):
		_save_stills()
	await process_frame
	await process_frame
	_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS place_waterfall_moves: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL place_waterfall_moves: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- The checks ---------------------------------------------------------------------------------

func _check_fall(scene: PackedScene) -> void:
	var far: Color = _manifest.haze.far_colour
	var sky: Color = Color(far.r, far.g, far.b, 1.0)
	var at_t: Image = await _look(scene, T, false, sky)
	var again: Image = await _look(scene, T, false, sky)
	var at_later: Image = await _look(scene, T + LATER, false, sky)
	var alone: Image = await _look(scene, T, true, PALE)
	_kept["picture-fall-at-t"] = at_t
	_kept["picture-fall-at-t-plus-half-a-second"] = at_later
	_kept["picture-fall-sheet-alone"] = alone
	for image: Image in [at_t, again, at_later, alone]:
		if image == null or image.is_empty():
			_expect(false, "a view of the fall did not draw")
			return
	if PictureMeasure.is_blank(at_t):
		_expect(false, "the fall's place drew blank")
		return
	if not _compat:
		return
	# The background as `alone` drew it: its first pixel, far from the sheet.
	var pale: Vector3 = _px(alone, 0, 0)
	var sheet: PackedByteArray = PackedByteArray()
	sheet.resize(SIZE.x * SIZE.y)
	var sheet_count: int = 0
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			if _off(_px(alone, x, y), pale) > SHEET_MIN:
				sheet[y * SIZE.x + x] = 1
				sheet_count += 1
	var sheet_share: float = float(sheet_count) / float(SIZE.x * SIZE.y)
	_expect(sheet_share >= SHEET_SHARE_MIN, "the sheet alone draws on %.4f of the picture, under %.2f: the fall does not show" % [
			sheet_share, SHEET_SHARE_MIN])
	# 2. Stopped, nothing moves.
	var still: Dictionary = PictureMeasure.compare(at_t, again)
	print("PICTURE info: drawn twice at world_time %.1f the pictures differ by a mean of %.3f, %.5f of pixels over %d steps, the worst %d" % [
			T, still["mean"], still["share_over"], PictureMeasure.OFF_STEPS, still["worst_diff"]])
	_expect(float(still["mean"]) < PictureMeasure.MEAN_LIMIT and float(still["share_over"]) < PictureMeasure.OFF_SHARE_LIMIT,
			"with the world stopped two frames differ (mean %.3f, share over %.5f): the fall moves by something other than world_time" % [
			still["mean"], still["share_over"]])
	var still_moved: int = 0
	var moved: int = 0
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			if sheet[y * SIZE.x + x] == 0:
				continue
			if _off(_px(at_t, x, y), _px(again, x, y)) >= MOVED_MIN:
				still_moved += 1
			if _off(_px(at_t, x, y), _px(at_later, x, y)) >= MOVED_MIN:
				moved += 1
	_expect(still_moved == 0, "with the world stopped %d of the sheet's %d pixels differ by %.0f in 255 or more" % [
			still_moved, sheet_count, MOVED_MIN])
	# 3. Running, the sheet moves.
	var moved_share: float = float(moved) / float(maxi(sheet_count, 1))
	print("PICTURE info: the sheet covers %d pixels (%.4f of the picture); from world_time %.1f to %.1f, %d of them (%.3f) differ by %.0f in 255 or more" % [
			sheet_count, sheet_share, T, T + LATER, moved, moved_share, MOVED_MIN])
	_expect(sheet_count > 0 and moved_share >= MOVED_SHARE_MIN, "from world_time %.1f to %.1f only %.3f of the sheet's pixels differ, under %.2f: the sheet does not scroll" % [
			T, T + LATER, moved_share, MOVED_SHARE_MIN])
	# 4. Nothing else moves: the sheet's pixels (and a margin) are set alike in both, then compared.
	var a: Image = at_t.duplicate()
	var b: Image = at_later.duplicate()
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			if _near_sheet(sheet, x, y):
				a.set_pixel(x, y, Color.BLACK)
				b.set_pixel(x, y, Color.BLACK)
	var rest: Dictionary = PictureMeasure.compare(a, b)
	print("PICTURE info: off the sheet the two pictures differ by a mean of %.3f, %.5f of pixels over %d steps, the worst %d at %s" % [
			rest["mean"], rest["share_over"], PictureMeasure.OFF_STEPS, rest["worst_diff"], rest["worst_at"]])
	_expect(float(rest["mean"]) < PictureMeasure.MEAN_LIMIT and float(rest["share_over"]) < PictureMeasure.OFF_SHARE_LIMIT,
			"off the sheet the picture changes with world_time (mean %.3f, share over %.5f, worst %d at %s): something other than the sheet moves" % [
			rest["mean"], rest["share_over"], rest["worst_diff"], rest["worst_at"]])


# True when (`x`, `y`) or a pixel within `MARGIN` of it is on the sheet.
func _near_sheet(sheet: PackedByteArray, x: int, y: int) -> bool:
	for dy: int in range(-MARGIN, MARGIN + 1):
		for dx: int in range(-MARGIN, MARGIN + 1):
			var at: Vector2i = Vector2i(x + dx, y + dy)
			if at.x >= 0 and at.y >= 0 and at.x < SIZE.x and at.y < SIZE.y and sheet[at.y * SIZE.x + at.x] == 1:
				return true
	return false


# A pixel's colour, in 255ths.
static func _px(image: Image, x: int, y: int) -> Vector3:
	var c: Color = image.get_pixel(x, y)
	return Vector3(c.r, c.g, c.b) * 255.0


# How far two colours stand apart, summed over the channels.
static func _off(a: Vector3, b: Vector3) -> float:
	return absf(a.x - b.x) + absf(a.y - b.y) + absf(a.z - b.z)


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


# Draws the cell from `EYE` under the manifest's sun over `background`, with the global
# `world_time` at `seconds` (wrapped as the render bridge wraps it); with `sheet_only` every mesh
# but the sheet's is hidden.
func _look(scene: PackedScene, seconds: float, sheet_only: bool, background: Color) -> Image:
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
	environment.background_color = background
	camera.environment = environment
	viewport.add_child(camera)
	camera.look_at_from_position(EYE, LOOK_AT, Vector3.UP)
	var sun: DirectionalLight3D = _bridge.make_sun()
	sun.basis = Basis.looking_at(-_manifest.sun_direction.normalized(), Vector3.UP)
	viewport.add_child(sun)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())
	# The world's clock, written after `present` (which writes a new clock's 0) as it writes it.
	RenderingServer.global_shader_parameter_set(WORLD_TIME, RenderBridge.wrapped_clock(seconds))
	var cell: Node = scene.instantiate()
	if sheet_only:
		for node: Node in cell.find_children("*", "MeshInstance3D", true, false):
			(node as MeshInstance3D).visible = node.get_meta(&"shader", &"") == FALL_SHADER and node.get_meta(&"tile", "") == FALL_TILE
	viewport.add_child(cell)
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGBA8)
	_bridge.hand_sun(null)
	viewport.free()
	return image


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
	var stamp: String = "Story 030 (the waterfall moves) picture-test stills. Godot %s, %s, adapter %s.\nfall_proving baked by tools/bake_place.gd in a second process; cell 0_0 loaded from its cell.scn and drawn through the production shaders with the manifest's haze, shadow keep and sun, the eye at %s looking at %s, 320 by 180 enlarged 3 times with nearest filtering.\npicture-fall-at-t: world_time %.1f.\npicture-fall-at-t-plus-half-a-second: world_time %.1f.\npicture-fall-sheet-alone: the sheet's mesh alone over a plain background.\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), EYE, LOOK_AT, T, T + LATER]
	var file: FileAccess = FileAccess.open(out_dir.path_join("picture-stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()
