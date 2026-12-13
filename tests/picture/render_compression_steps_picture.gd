## Period rendering story 036's picture test (ADR-0020 Decision 10; ADR-0002 amendment 2026-12-14,
## third, Textures; Validation 1's thresholds): a compression step passes only when each compressed
## texture's mean stays within 1 percent a channel of its lossless self and no block edge shows at the
## near read. The world's stand-ins (story 028, lead decision 9) take each step that would take their
## kind: `assets/art/world/tiles/paving.png` as a far-mass tile (steps 1 and 4) and as ground (step 2),
## `assets/art/world/foliage/leafcard.png` as a foliage atlas (step 3). The compressed texture is the
## importer's own output: the source is imported with `CompressionSteps.import_params(step)` in a
## throwaway project by a second engine process (the probe of 2026-12-13 found the importer's DXT1
## differs from `Image.compress`); the lossless texture is the project's own import.
## Run: `bash tests/picture/run_picture.sh render_compression_steps`. Retained stills and the run's
## figures go to `production/qa/evidence/period-rendering-story-036-compression-steps/` (or `--out
## DIR`) only with `-- --stills` given to the suite itself (run godot directly).
## Checks:
##  1. Each step's import gives `CompressionSteps.format_of(step)` with the lossless mip count.
##  2. Each step's texture mean within 1 percent a channel of the lossless one
##     (`CompressionSteps.judge_means`; a step past it is refused naming the texture, and fails).
##  3. Step 2, the near read of a ground, rock, masonry or bark tile: a wall 1 m ahead, face on, and
##     story 028's floor, lossless against compressed within the picture test's threshold (mean under
##     2 in 255, under 0.1 percent of pixels off by more than 12). A planted picture with every 4 by 4
##     block made flat (block edges and nothing else) must fail the wall's view, else the near read
##     cannot see a block edge and the check fails.
##  4. Step 3, the foliage atlas on story 028's near card (`spatial_env_cutout`): the whole view within
##     the threshold; the cut-out edge band's figures (pixels whose cover differs) are printed.
##  5. Steps 1 and 4, far-mass tiles at their nearest read (a face 100 m ahead, no haze: the worst
##     case of "more than 100 m from any path, under at least 30 percent haze"): within the threshold.
##  6. The places: every place source under `assets/places/` that names a texture of a step is listed;
##     a world texture already imported compressed under `assets/art/world/` with no case here fails
##     (its views and its places' are owed), and so does `import_s3tc_bptc` off while one is.
extends SceneTree

const VariantMesh = preload("res://tests/fixtures/render/variant_mesh.gd")
const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-036-compression-steps/"
const IMPORT_ROOT: String = "user://compression_steps_import"
const BAKED: String = "res://src/render/shaders/spatial_env_baked.gdshader"
const CUTOUT_SHADER: String = "res://src/render/shaders/spatial_env_cutout.gdshader"
const WORLD_DIR: String = "res://assets/art/world/"
const PLACES_DIR: String = "res://assets/places/"
const TILE: String = "res://assets/art/world/tiles/paving.png"
const CUTOUT: String = "res://assets/art/world/foliage/leafcard.png"
## The world import settings (story 028) every throwaway import carries beside its step's.
const WORLD_SETTINGS: Dictionary = {"mipmaps/generate": true, "detect_3d/compress_to": 0}
const CUTOUT_SETTINGS: Dictionary = {"process/fix_alpha_border": true}
## Each case: the stand-in, the kind it stands for, whether it has a cut-out, the step, its view.
const CASES: Array[Dictionary] = [
	{"texture": TILE, "kind": &"far_mass", "cutout": false, "step": 1, "view": "far"},
	{"texture": TILE, "kind": &"ground", "cutout": false, "step": 2, "view": "near"},
	{"texture": CUTOUT, "kind": &"foliage_atlas", "cutout": true, "step": 3, "view": "card"},
	{"texture": TILE, "kind": &"far_mass", "cutout": false, "step": 4, "view": "far"},
]
const IMPORT_SECONDS: String = "200"
const BLOCK: int = 4

const SIZE: Vector2i = Vector2i(960, 540)
const FOV: float = 70.0
const EYE: Vector3 = Vector3(0.0, 1.6, 0.0)
const BACKGROUND: Color = Color(0.04, 0.05, 0.05)
const TILE_METRES: float = 4.0
const NO_BAKE: Color = Color(0.5, 0.5, 0.5, 0.0)
const OPEN: float = 1.0
const SUN_FROM: Vector3 = Vector3(-0.5, 0.7, 0.3)
## The near wall: face on, 1 m ahead of the eye (512 px over 4 m: a 4 by 4 block about 20 px wide).
const WALL_CORNER: Vector3 = Vector3(-3.0, -0.4, -1.0)
const WALL_ALONG: Vector3 = Vector3(6.0, 0.0, 0.0)
const WALL_UP: Vector3 = Vector3(0.0, 4.0, 0.0)
const WALL_LOOK: Vector3 = Vector3(0.0, 1.6, -1.0)
## Story 028's floor: from 2 m behind the eye to 60 m ahead, looked at 6 m ahead.
const FLOOR_CORNER: Vector3 = Vector3(-20.0, 0.0, 2.0)
const FLOOR_ALONG: Vector3 = Vector3(40.0, 0.0, 0.0)
const FLOOR_UP: Vector3 = Vector3(0.0, 0.0, -62.0)
const FLOOR_LOOK: Vector3 = Vector3(0.0, 0.0, -6.0)
## Story 028's near card: 2 m, 2.2 m ahead, at eye height.
const CARD_CORNER: Vector3 = Vector3(-1.0, 0.6, -2.2)
const CARD_SIDE: float = 2.0
const CARD_LOOK: Vector3 = Vector3(0.0, 1.6, -3.0)
## The far-mass face: 100 m ahead, 160 by 90 m, face on.
const FAR_CORNER: Vector3 = Vector3(-80.0, -40.0, -100.0)
const FAR_ALONG: Vector3 = Vector3(160.0, 0.0, 0.0)
const FAR_UP: Vector3 = Vector3(0.0, 90.0, 0.0)
const FAR_LOOK: Vector3 = Vector3(0.0, 1.6, -100.0)
## A pixel is covered by the card when a channel is more than this many steps off the background.
const COVER_STEPS: int = 2
const SETTLE_FRAMES: int = 4
## The stills' close crops: the middle of the frame, blown up with no smoothing.
const CROP: Rect2i = Rect2i(400, 190, 160, 160)
const CROP_SCALE: int = 3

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
	_info("renderer %s, adapter '%s'; s3tc %s, bptc %s; %s = %s" % [RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), RenderingServer.has_os_feature("s3tc"), RenderingServer.has_os_feature("bptc"),
			CompressionSteps.SETTING, ProjectSettings.get_setting(CompressionSteps.SETTING, false)])
	_check_places()
	var textures: Dictionary = _import_all()
	if _failures.is_empty():
		_start()
		for case: Dictionary in CASES:
			await _check_case(case, textures)
		if _stills:
			_save_stills()
		_stop()
	_remove_tree(ProjectSettings.globalize_path(IMPORT_ROOT))
	if _failures.is_empty():
		print("PICTURE PASS render_compression_steps: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_compression_steps: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- The importer's own output -----------------------------------------------------------------------

# Each case's compressed texture, keyed `texture|high_quality` (steps 1 and 2 import alike).
func _import_all() -> Dictionary:
	var made: Dictionary = {}
	for case: Dictionary in CASES:
		var params: Dictionary = CompressionSteps.import_params(case["step"])
		var key: String = "%s|%s" % [case["texture"], params["compress/high_quality"]]
		if made.has(key):
			continue
		var image: Image = _import_with(case["texture"], params, case["cutout"], made.size())
		_expect(image != null, "%s did not import with %s" % [case["texture"], params])
		if image != null:
			made[key] = image
	return made


# Imports `source` with `params` in a throwaway project and returns the imported texture's image.
func _import_with(source: String, params: Dictionary, cutout: bool, index: int) -> Image:
	var dir: String = ProjectSettings.globalize_path(IMPORT_ROOT).path_join("p%d" % index)
	_remove_tree(dir)
	DirAccess.make_dir_recursive_absolute(dir)
	var file_name: String = source.get_file()
	_write(dir.path_join("project.godot"), "config_version=5\n\n[application]\n\nconfig/name=\"compression_steps_import\"\n\n[rendering]\n\nrenderer/rendering_method=\"gl_compatibility\"\n")
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(source)
	var png: FileAccess = FileAccess.open(dir.path_join(file_name), FileAccess.WRITE)
	png.store_buffer(bytes)
	png.close()
	var config: ConfigFile = ConfigFile.new()
	config.set_value("remap", "importer", "texture")
	config.set_value("remap", "type", "CompressedTexture2D")
	var all: Dictionary = WORLD_SETTINGS.duplicate()
	all.merge(params, true)
	if cutout:
		all.merge(CUTOUT_SETTINGS, true)
	for key: String in all:
		config.set_value("params", key, all[key])
	config.save(dir.path_join(file_name + ".import"))
	var out: Array = []
	var code: int = OS.execute("timeout", [IMPORT_SECONDS, OS.get_executable_path(), "--headless", "--path", dir, "--import"], out, true)
	var written: ConfigFile = ConfigFile.new()
	if code != 0 or written.load(dir.path_join(file_name + ".import")) != OK or not written.has_section_key("deps", "dest_files"):
		print("PICTURE info: the import of %s exited %d:\n%s" % [source, code, "\n".join(out)])
		return null
	var dest: String = String((written.get_value("deps", "dest_files") as Array)[0]).replace("res://", dir + "/")
	var texture: CompressedTexture2D = CompressedTexture2D.new()
	if texture.load(dest) != OK:
		return null
	_info("%s imported with %s: %s" % [source, JSON.stringify(params, "", true), dest.get_file()])
	return texture.get_image()


func _write(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _remove_tree(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	for sub: String in DirAccess.get_directories_at(path):
		_remove_tree(path.path_join(sub))
	for file: String in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(file))
	DirAccess.remove_absolute(path)


# --- Check 6: the places and the textures already compressed -------------------------------------------

func _check_places() -> void:
	var sources: PackedStringArray = _files(PLACES_DIR, [".tscn", ".tres", ".gd"])
	var steps_taken: int = 0
	for path: String in _files(WORLD_DIR, [".import"]):
		var config: ConfigFile = ConfigFile.new()
		if config.load(path) != OK:
			continue
		if int(config.get_value("params", "compress/mode", 0)) == 0:
			continue
		steps_taken += 1
		var texture: String = path.trim_suffix(".import")
		var covered: bool = false
		for case: Dictionary in CASES:
			covered = covered or case["texture"] == texture
		_expect(covered, "%s is imported compressed and has no step case here: its near view and its places' views are owed (story 036)" % texture)
	for texture: String in [TILE, CUTOUT]:
		var users: PackedStringArray = PackedStringArray()
		for source: String in sources:
			if FileAccess.get_file_as_string(source).contains(texture):
				users.append(source)
		_info("%s is used by %s" % [texture, ", ".join(users) if not users.is_empty() else "no place yet (the stand-in views stand in, Validation 1)"])
	var problem: String = CompressionSteps.setting_problem(steps_taken, ProjectSettings.get_setting(CompressionSteps.SETTING, false))
	_expect(problem == "", problem)


func _files(folder: String, endings: Array) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if not DirAccess.dir_exists_absolute(folder):
		return found
	for file: String in DirAccess.get_files_at(folder):
		for ending: String in endings:
			if file.ends_with(ending):
				found.append(folder.path_join(file))
	for sub: String in DirAccess.get_directories_at(folder):
		found.append_array(_files(folder.path_join(sub), endings))
	return found


# --- Checks 1 to 5: each case -------------------------------------------------------------------------

func _check_case(case: Dictionary, textures: Dictionary) -> void:
	var step: int = case["step"]
	var name: String = "step %d, %s as %s" % [step, String(case["texture"]).get_file(), case["kind"]]
	_expect(CompressionSteps.takes(step, case["kind"], case["cutout"]), "%s: the step does not take this kind" % name)
	var lossless_texture: Texture2D = load(case["texture"]) as Texture2D
	var lossless: Image = lossless_texture.get_image()
	var compressed: Image = textures.get("%s|%s" % [case["texture"], CompressionSteps.import_params(step)["compress/high_quality"]])
	if compressed == null:
		return
	_expect(compressed.get_format() == CompressionSteps.format_of(step), "%s: imported as format %d, wanted %d" % [name, compressed.get_format(), CompressionSteps.format_of(step)])
	_expect(compressed.get_mipmap_count() == lossless.get_mipmap_count(), "%s: %d mip levels, the lossless has %d" % [name, compressed.get_mipmap_count(), lossless.get_mipmap_count()])
	_info("%s: lossless format %d, %d bytes; compressed format %d, %d bytes" % [name, lossless.get_format(), lossless.get_data().size(), compressed.get_format(), compressed.get_data().size()])
	var verdict: Dictionary = CompressionSteps.judge_means(case["texture"], step, lossless, compressed)
	_info(verdict["line"])
	_expect(verdict["passed"], verdict["line"])
	_info("%s: block-edge contrast (mean step across 4-texel block seams over within blocks, top level): lossless %.3f, compressed %.3f" % [
			name, _seam_ratio(lossless), _seam_ratio(compressed)])
	var compressed_texture: ImageTexture = ImageTexture.create_from_image(compressed)
	match case["view"]:
		"near":
			var wall_l: Image = await _draw_sheet(lossless_texture, WALL_CORNER, WALL_ALONG, WALL_UP, Vector3.BACK, WALL_LOOK)
			var wall_c: Image = await _draw_sheet(compressed_texture, WALL_CORNER, WALL_ALONG, WALL_UP, Vector3.BACK, WALL_LOOK)
			_judge("%s, near wall 1 m" % name, wall_l, wall_c, true)
			var planted: Image = await _draw_sheet(ImageTexture.create_from_image(_flat_blocks(lossless)), WALL_CORNER, WALL_ALONG, WALL_UP, Vector3.BACK, WALL_LOOK)
			var caught: Dictionary = PictureMeasure.compare(wall_l, planted)
			_info("planted flat 4x4 blocks, near wall 1 m: mean %.4f, %.4f%% of pixels off by more than %d" % [caught["mean"], caught["share_over"] * 100.0, PictureMeasure.OFF_STEPS])
			_expect(not _within(caught), "the near wall does not see planted block edges (mean %.4f, %.4f%%): the near read cannot judge a step" % [caught["mean"], caught["share_over"] * 100.0])
			var floor_l: Image = await _draw_sheet(lossless_texture, FLOOR_CORNER, FLOOR_ALONG, FLOOR_UP, Vector3.UP, FLOOR_LOOK)
			var floor_c: Image = await _draw_sheet(compressed_texture, FLOOR_CORNER, FLOOR_ALONG, FLOOR_UP, Vector3.UP, FLOOR_LOOK)
			_judge("%s, near floor" % name, floor_l, floor_c, true)
			_kept["step%d_wall" % step] = [wall_l, wall_c]
			_kept["step%d_floor" % step] = [floor_l, floor_c]
			_kept["planted_wall"] = [wall_l, planted]
		"card":
			var card_l: Image = await _draw_card(lossless_texture)
			var card_c: Image = await _draw_card(compressed_texture)
			_judge("%s, near card" % name, card_l, card_c, true)
			_edge_figures(name, card_l, card_c)
			_kept["step%d_card" % step] = [card_l, card_c]
		"far":
			var far_l: Image = await _draw_sheet(lossless_texture, FAR_CORNER, FAR_ALONG, FAR_UP, Vector3.BACK, FAR_LOOK)
			var far_c: Image = await _draw_sheet(compressed_texture, FAR_CORNER, FAR_ALONG, FAR_UP, Vector3.BACK, FAR_LOOK)
			_judge("%s, far face 100 m" % name, far_l, far_c, true)
			_kept["step%d_far" % step] = [far_l, far_c]


func _within(figures: Dictionary) -> bool:
	return figures["mean"] < PictureMeasure.MEAN_LIMIT and figures["share_over"] < PictureMeasure.OFF_SHARE_LIMIT


func _judge(name: String, lossless: Image, compressed: Image, gate: bool) -> void:
	_expect(not PictureMeasure.is_blank(lossless) and not PictureMeasure.is_blank(compressed), "%s: drew nothing" % name)
	var figures: Dictionary = PictureMeasure.compare(lossless, compressed)
	_info("%s: compressed against lossless: mean %.4f in 255 (under %.1f), worst %d, %.4f%% of pixels off by more than %d (under %.1f%%)" % [
			name, figures["mean"], PictureMeasure.MEAN_LIMIT, figures["worst_diff"], figures["share_over"] * 100.0,
			PictureMeasure.OFF_STEPS, PictureMeasure.OFF_SHARE_LIMIT * 100.0])
	if gate:
		_expect(_within(figures), "%s: a block edge shows (mean %.4f, %.4f%% of pixels off by more than %d): the step is refused for this texture" % [
				name, figures["mean"], figures["share_over"] * 100.0, PictureMeasure.OFF_STEPS])


# The cut-out edge: pixels covered in one picture and not the other, and the band around the edge.
func _edge_figures(name: String, lossless: Image, compressed: Image) -> void:
	var a: PackedByteArray = lossless.get_data()
	var b: PackedByteArray = compressed.get_data()
	var covered_l: int = 0
	var covered_c: int = 0
	var flipped: int = 0
	var band: int = 0
	var band_sum: float = 0.0
	var w: int = lossless.get_width()
	var h: int = lossless.get_height()
	for y: int in range(1, h - 1):
		for x: int in range(1, w - 1):
			var i: int = (y * w + x) * 4
			var cl: bool = _covered(a, i)
			var cc: bool = _covered(b, i)
			covered_l += int(cl)
			covered_c += int(cc)
			flipped += int(cl != cc)
			if _on_edge(a, w, x, y, cl):
				band += 1
				for k: int in 3:
					band_sum += absi(a[i + k] - b[i + k])
	_info("%s: cut-out edge: covered %d pixels lossless, %d compressed (%.3f%%), %d flipped; the lossless edge band of %d pixels differs by a mean of %.3f in 255" % [
			name, covered_l, covered_c, 100.0 * float(covered_c) / float(maxi(1, covered_l)), flipped, band, band_sum / float(maxi(1, band * 3))])


func _covered(data: PackedByteArray, i: int) -> bool:
	return absi(data[i] - BACKGROUND.r8) > COVER_STEPS or absi(data[i + 1] - BACKGROUND.g8) > COVER_STEPS or absi(data[i + 2] - BACKGROUND.b8) > COVER_STEPS


func _on_edge(data: PackedByteArray, w: int, x: int, y: int, here: bool) -> bool:
	for dy: int in [-1, 0, 1]:
		for dx: int in [-1, 0, 1]:
			if _covered(data, ((y + dy) * w + x + dx) * 4) != here:
				return true
	return false


# The top level's mean step across 4-texel block seams over its mean step inside blocks (1 when the
# seams are like any other texel step; higher when the blocks show).
func _seam_ratio(image: Image) -> float:
	var top: Image = image.duplicate() as Image
	if top.is_compressed():
		top.decompress()
	top.clear_mipmaps()
	top.convert(Image.FORMAT_RGB8)
	var data: PackedByteArray = top.get_data()
	var w: int = top.get_width()
	var seam: float = 0.0
	var inside: float = 0.0
	var seams: int = 0
	var insides: int = 0
	for y: int in top.get_height():
		for x: int in range(1, w):
			var i: int = (y * w + x) * 3
			var step: int = absi(data[i] - data[i - 3]) + absi(data[i + 1] - data[i - 2]) + absi(data[i + 2] - data[i - 1])
			if x % BLOCK == 0:
				seam += step
				seams += 1
			else:
				inside += step
				insides += 1
	return (seam / maxf(1.0, seams)) / maxf(0.001, inside / maxf(1.0, insides))


# The planted control: every 4 by 4 block of the top level made its own mean, mipmaps made again.
func _flat_blocks(image: Image) -> Image:
	var top: Image = image.duplicate() as Image
	if top.is_compressed():
		top.decompress()
	top.clear_mipmaps()
	top.convert(Image.FORMAT_RGBA8)
	for by: int in range(0, top.get_height(), BLOCK):
		for bx: int in range(0, top.get_width(), BLOCK):
			var sum: Color = Color(0, 0, 0, 0)
			for y: int in BLOCK:
				for x: int in BLOCK:
					sum += top.get_pixel(bx + x, by + y)
			top.fill_rect(Rect2i(bx, by, BLOCK, BLOCK), sum / float(BLOCK * BLOCK))
	top.generate_mipmaps()
	return top


# --- Rig and scenes ---------------------------------------------------------------------------------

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
	camera.far = 300.0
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


func _draw_sheet(texture: Texture2D, corner: Vector3, along: Vector3, up: Vector3, normal: Vector3, look: Vector3) -> Image:
	var viewport: SubViewport = _scene(look)
	var mesh: VariantMesh = VariantMesh.new()
	mesh.sheet(corner, along, up, normal, _flat, _open, Vector3.ZERO, 1.0 / TILE_METRES)
	_body(viewport, mesh.build(), load(BAKED) as Shader, {"albedo_tex": texture})
	return await _grab(viewport)


func _draw_card(texture: Texture2D) -> Image:
	var viewport: SubViewport = _scene(CARD_LOOK)
	var mesh: VariantMesh = VariantMesh.new()
	mesh.card(CARD_CORNER, Vector3.RIGHT * CARD_SIDE, Vector3.UP * CARD_SIDE, Vector3.BACK, NO_BAKE, OPEN, Vector3.ZERO)
	_body(viewport, mesh.build(), load(CUTOUT_SHADER) as Shader, {"card_tex": texture})
	return await _grab(viewport)


# --- Stills -------------------------------------------------------------------------------------------

func _save_stills() -> void:
	var folder: String = ProjectSettings.globalize_path(_out) if _out.begins_with("res://") else _out
	DirAccess.make_dir_recursive_absolute(folder)
	for key: String in _kept:
		var pair: Array = _kept[key]
		var right: String = "planted" if key == "planted_wall" else "compressed"
		_side_by_side(pair[0], pair[1]).save_png(folder.path_join("%s_lossless_left_%s_right.png" % [key, right]))
		_side_by_side(_crop(pair[0]), _crop(pair[1])).save_png(folder.path_join("%s_lossless_left_%s_right_crop_x%d.png" % [key, right, CROP_SCALE]))
	var file: FileAccess = FileAccess.open(folder.path_join("figures.txt"), FileAccess.WRITE)
	file.store_string("\n".join(_figures) + "\n")
	file.close()
	print("PICTURE info: stills saved to ", folder)


func _side_by_side(left: Image, right: Image) -> Image:
	var gap: int = 8
	var image: Image = Image.create_empty(left.get_width() + gap + right.get_width(), left.get_height(), false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	image.blit_rect(left, Rect2i(Vector2i.ZERO, left.get_size()), Vector2i.ZERO)
	image.blit_rect(right, Rect2i(Vector2i.ZERO, right.get_size()), Vector2i(left.get_width() + gap, 0))
	return image


func _crop(image: Image) -> Image:
	var part: Image = image.get_region(CROP)
	part.resize(CROP.size.x * CROP_SCALE, CROP.size.y * CROP_SCALE, Image.INTERPOLATE_NEAREST)
	return part
