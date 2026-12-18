## Place pipeline story 027's defect, fix ruling 5 (baked water never drew): the test-only place
## `wood_proving` is baked by a second engine process, as the owner bakes it, and its cell 0_0 is
## loaded from `cell.scn` and drawn through the production shaders with the manifest's haze, shadow
## keep and sun. One eye looks straight down on the pond `mere`, north up, and draws three views of
## the cell's blended ground and its water, everything else hidden (plants, so a pad or a reed is
## never measured as water):
##   bed    the ground with the water hidden;
##   with   the ground and the water, as the place is drawn;
##   alone  the water with the ground hidden, over a plain pale background.
## A pixel is wet where `alone` differs from its background. A wet pixel's cover is measured, not
## assumed: `with = bed x (1 - a) + water x a` and `alone = pale x (1 - a) + water x a`, so
## `a = 1 - (with - alone) / (bed - pale)`, summed over the three channels.
## Checks (under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. The water draws: wet pixels fill a good share of the picture, and over them `with` differs
##     from `bed`.
##  2. Over the pond's middle the water is bluer or greyer than the mud under it: its red less blue
##     is lower than the bed's.
##  3. The water reads as water under an overcast sky, not as a black sheet (ruling 11 after the
##     first hand-back): over the middle the picture is lighter than the bed drawn without it.
##  4. The rim is clearer than the middle: the median cover of wet pixels beside a dry one is lower
##     than the median cover about the pond's middle. The shore fades in (ruling 10): the rim's
##     lies from 0 to `water_alpha_shallow`, the middle's from there to `water_alpha_deep`.
## Run: `bash tests/picture/run_picture.sh place_water_shows`. Retained stills go to
## `production/qa/evidence/place-pipeline-story-027-water-shows/` only with `-- --stills` after the
## script.
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/place-pipeline-story-027-water-shows/"
const PLACE: String = "wood_proving"
const BAKE_OUT: String = "user://place_water_shows_picture"
const CELL: String = "0_0"
## The bake's limit here, seconds (the place bakes in about 15).
const BAKE_LIMIT: String = "170"
const SIZE: Vector2i = Vector2i(320, 180)
const FOV: float = 75.0
const VIEW_NEAR: float = 0.1
const VIEW_FAR: float = 1000.0
const SETTLE_FRAMES: int = 12
## The pond's middle on its surface, metres (the layout's `mere`: about 9 by 7 m, surface -0.35).
const POND_POINT: Vector3 = Vector3(9.5, -0.35, 41.5)
## The eye's height over the surface, metres: the whole pond and its banks are in the picture.
const EYE_HEIGHT: float = 6.0
## The shaders whose meshes are the ground and the water (a cell mesh's `shader` metadata).
const GROUND_SHADER: StringName = &"spatial_env_blend"
const WATER_SHADER: StringName = &"spatial_env_water"
## The plain background `alone` is drawn over.
const PALE: Color = Color(0.9, 0.9, 0.9, 1.0)
## A pixel is wet where `alone` is off its background by more than this, summed over the channels, in 255ths.
const WET_MIN: float = 24.0
## At least this share of the picture is wet (the pond fills about a fifth of it).
const WET_SHARE_MIN: float = 0.12
## Over a wet pixel `with` differs from `bed` by at least this, summed over the channels, in
## 255ths, on at least `CHANGED_SHARE_MIN` of the wet pixels.
const CHANGED_MIN: float = 6.0
const CHANGED_SHARE_MIN: float = 0.8
## The middle: wet pixels within this many pixels of the picture's centre (about 1 m).
const MIDDLE_PIXELS: float = 20.0
## The rim: wet pixels with a dry pixel this many pixels to one side (about 0.3 m).
const RIM_PIXELS: int = 6
## The water's red less blue is under the bed's by at least this over the middle, in 255ths.
const BLUER_MIN: float = 4.0
## The rim's median cover is under the middle's by at least this.
const CLEARER_MIN: float = 0.2
## The picture over the middle is lighter than the bed by at least this, summed over the channels,
## in 255ths.
const LIGHTER_MIN: float = 20.0
## The covers the bake's knobs start at (`water_alpha_shallow`, `water_alpha_deep`), and how far
## the middle's measured median may stand over the deep one. The rim's lies from 0 to the shallow
## one, the middle's from the shallow one up.
const COVER_RANGE: Vector2 = Vector2(0.35, 0.85)
const COVER_SLACK: float = 0.06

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
		await _check_water(scene)
	# The cell's materials go before the bridge takes the globals away (a material would warn).
	scene = null
	_manifest = null
	if OS.get_cmdline_user_args().has("--stills"):
		_save_stills()
	await process_frame
	await process_frame
	_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS place_water_shows: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL place_water_shows: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- The checks ---------------------------------------------------------------------------------

func _check_water(scene: PackedScene) -> void:
	var far: Color = _manifest.haze.far_colour
	var sky: Color = Color(far.r, far.g, far.b, 1.0)
	var bed: Image = await _look_down(scene, [GROUND_SHADER], sky)
	var with: Image = await _look_down(scene, [GROUND_SHADER, WATER_SHADER], sky)
	var alone: Image = await _look_down(scene, [WATER_SHADER], PALE)
	_kept["picture-pond-bed-without-water"] = bed
	_kept["picture-pond-from-above"] = with
	_kept["picture-pond-water-alone"] = alone
	for image: Image in [bed, with, alone]:
		if image == null or image.is_empty():
			_expect(false, "a view of the pond did not draw")
			return
	if PictureMeasure.is_blank(bed):
		_expect(false, "the pond's bed drew blank")
		return
	if not _compat:
		return
	# The background as `alone` drew it: its first pixel, far from the pond.
	var pale: Vector3 = _px(alone, 0, 0)
	var wet: PackedByteArray = PackedByteArray()
	wet.resize(SIZE.x * SIZE.y)
	var wet_count: int = 0
	var changed: int = 0
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			if _off(_px(alone, x, y), pale) > WET_MIN:
				wet[y * SIZE.x + x] = 1
				wet_count += 1
				if _off(_px(with, x, y), _px(bed, x, y)) >= CHANGED_MIN:
					changed += 1
	var wet_share: float = float(wet_count) / float(SIZE.x * SIZE.y)
	var changed_share: float = float(changed) / float(maxi(wet_count, 1))
	print("PICTURE info: %d of %d pixels are wet (%.3f of the picture); over %d of them (%.3f) the picture differs from the bed by %.0f in 255 or more" % [
			wet_count, SIZE.x * SIZE.y, wet_share, changed, changed_share, CHANGED_MIN])
	_expect(wet_share >= WET_SHARE_MIN, "the water alone draws on %.3f of the picture, under %.2f: the pond's surface does not show" % [wet_share, WET_SHARE_MIN])
	_expect(wet_count > 0 and changed_share >= CHANGED_SHARE_MIN, "over the water the picture differs from the bed drawn without it on %.3f of the wet pixels, under %.2f: the surface is clear" % [
			changed_share, CHANGED_SHARE_MIN])
	var centre: Vector2 = Vector2(SIZE) * 0.5
	var bed_sum: Vector3 = Vector3.ZERO
	var with_sum: Vector3 = Vector3.ZERO
	var middle: PackedFloat32Array = PackedFloat32Array()
	var rim: PackedFloat32Array = PackedFloat32Array()
	for y: int in SIZE.y:
		for x: int in SIZE.x:
			if wet[y * SIZE.x + x] == 0:
				continue
			var b: Vector3 = _px(bed, x, y)
			var w: Vector3 = _px(with, x, y)
			var a: Vector3 = _px(alone, x, y)
			var room: float = (b.x + b.y + b.z) - (pale.x + pale.y + pale.z)
			if absf(room) < WET_MIN:
				continue
			var cover: float = 1.0 - ((w.x + w.y + w.z) - (a.x + a.y + a.z)) / room
			if Vector2(x + 0.5, y + 0.5).distance_to(centre) <= MIDDLE_PIXELS:
				middle.append(cover)
				bed_sum += b
				with_sum += w
			elif _beside_dry(wet, x, y):
				rim.append(cover)
	if middle.is_empty() or rim.is_empty():
		_expect(false, "no wet pixel about the pond's middle (%d) or beside its rim (%d): the cover cannot be measured" % [middle.size(), rim.size()])
		return
	var bed_mean: Vector3 = bed_sum / float(middle.size())
	var with_mean: Vector3 = with_sum / float(middle.size())
	var bed_lean: float = bed_mean.x - bed_mean.z
	var with_lean: float = with_mean.x - with_mean.z
	print("PICTURE info: over the middle (%d pixels) the bed is %s (red less blue %.1f) and the water over it %s (red less blue %.1f), in 255ths" % [
			middle.size(), _text(bed_mean), bed_lean, _text(with_mean), with_lean])
	_expect(with_lean <= bed_lean - BLUER_MIN, "the water over the middle is not bluer or greyer than the mud: its red less blue is %.1f in 255, the bed's %.1f, not under it by %.1f" % [
			with_lean, bed_lean, BLUER_MIN])
	var bed_light: float = bed_mean.x + bed_mean.y + bed_mean.z
	var with_light: float = with_mean.x + with_mean.y + with_mean.z
	_expect(with_light >= bed_light + LIGHTER_MIN, "the water over the middle is not lighter than its bed: it sums to %.1f in 255, the bed to %.1f, not over it by %.0f: the surface reads as a dark sheet" % [
			with_light, bed_light, LIGHTER_MIN])
	var middle_cover: float = _median(middle)
	var rim_cover: float = _median(rim)
	print("PICTURE info: the median cover is %.3f about the middle (%d pixels) and %.3f beside the rim (%d pixels)" % [
			middle_cover, middle.size(), rim_cover, rim.size()])
	_expect(rim_cover <= middle_cover - CLEARER_MIN, "the rim is not clearer than the middle: its median cover is %.3f, the middle's %.3f, not under it by %.2f" % [
			rim_cover, middle_cover, CLEARER_MIN])
	_expect(rim_cover >= 0.0 and rim_cover <= COVER_RANGE.x,
			"the rim's cover %.3f lies outside 0 to %.2f: the shore does not fade in" % [rim_cover, COVER_RANGE.x])
	_expect(middle_cover >= COVER_RANGE.x and middle_cover <= COVER_RANGE.y + COVER_SLACK,
			"the middle's cover %.3f lies outside %.2f to %.2f by more than %.2f" % [
			middle_cover, COVER_RANGE.x, COVER_RANGE.y, COVER_SLACK])


# True when a pixel `RIM_PIXELS` to one side of (`x`, `y`) is dry, or off the picture.
func _beside_dry(wet: PackedByteArray, x: int, y: int) -> bool:
	for step: Vector2i in [Vector2i(RIM_PIXELS, 0), Vector2i(-RIM_PIXELS, 0), Vector2i(0, RIM_PIXELS), Vector2i(0, -RIM_PIXELS)]:
		var at: Vector2i = Vector2i(x, y) + step
		if at.x < 0 or at.y < 0 or at.x >= SIZE.x or at.y >= SIZE.y or wet[at.y * SIZE.x + at.x] == 0:
			return true
	return false


# A pixel's colour, in 255ths.
static func _px(image: Image, x: int, y: int) -> Vector3:
	var c: Color = image.get_pixel(x, y)
	return Vector3(c.r, c.g, c.b) * 255.0


# How far two colours stand apart, summed over the channels.
static func _off(a: Vector3, b: Vector3) -> float:
	return absf(a.x - b.x) + absf(a.y - b.y) + absf(a.z - b.z)


static func _median(values: PackedFloat32Array) -> float:
	var sorted: PackedFloat32Array = values.duplicate()
	sorted.sort()
	return sorted[sorted.size() / 2]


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


# Draws the cell's meshes of `shaders` (every other mesh hidden) from `EYE_HEIGHT` over the pond,
# looking straight down with north up, under the manifest's sun, over `background`.
func _look_down(scene: PackedScene, shaders: Array, background: Color) -> Image:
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
	camera.look_at_from_position(POND_POINT + Vector3(0.0, EYE_HEIGHT, 0.0), POND_POINT, Vector3(0.0, 0.0, -1.0))
	var sun: DirectionalLight3D = _bridge.make_sun()
	sun.basis = Basis.looking_at(-_manifest.sun_direction.normalized(), Vector3.UP)
	viewport.add_child(sun)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())
	var cell: Node = scene.instantiate()
	for node: Node in cell.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).visible = shaders.has(node.get_meta(&"shader", &""))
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
	var stamp: String = "Story 027 (water shows) picture-test stills. Godot %s, %s, adapter %s, written %s.\nwood_proving baked by tools/bake_place.gd in a second process; cell 0_0 loaded from its cell.scn and drawn through the production shaders with the manifest's haze, shadow keep and sun, the eye %.1f m over the pond's middle at (9.5, 41.5) looking straight down with north up, 320 by 180 enlarged 3 times with nearest filtering. Only the blended ground and the water are drawn (plants hidden).\npicture-pond-bed-without-water: the ground with the water hidden.\npicture-pond-from-above: the ground and the water.\npicture-pond-water-alone: the water with the ground hidden, over a plain pale background.\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system(), EYE_HEIGHT]
	var file: FileAccess = FileAccess.open(out_dir.path_join("picture-stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()
