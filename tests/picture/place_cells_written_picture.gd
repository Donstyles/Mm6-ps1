## Place pipeline story 011's picture test (ADR-0001 Decision 6 step 9; ADR-0002 Criterion 20;
## story 002 ruling 3): the fixture court is baked by a second engine process, as the owner bakes
## it, and its cell 0_0 is loaded from `cell.scn` and drawn through the production shader.
## Checks (under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. Front faces are drawn: the court floor seen from above draws, and seen from below it is
##     culled (the shader culls back faces), so the bake's clockwise corners are the engine's front.
##  2. The packing: the cell as saved draws as the same arrays added unpacked, 0 in 255
##     (`PlaceCellWriter.PACK_FLAGS` is none). The difference `ARRAY_FLAG_COMPRESS_ATTRIBUTES`
##     makes is measured and printed (the writer refuses it on read-back).
## Run: `bash tests/picture/run_picture.sh place_cells_written`. Retained stills go to
## `production/qa/evidence/place-pipeline-story-011-cells/` only with `-- --stills` after the script.
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/place-pipeline-story-011-cells/"
const SOURCES: String = "res://tests/fixtures/places/fixture_court"
const BAKE_OUT: String = "user://place_cells_picture"
const CELL: String = "0_0"
const BACKGROUND_NAME: String = "near black (0.04, 0.05, 0.05)"
const BACKGROUND: Color = Color(0.04, 0.05, 0.05)
const SHADOW_KEEP: Vector3 = Vector3(0.43, 0.47, 0.54)
const NEAR_RGB: Vector3 = Vector3(0.690, 0.715, 0.655)
const FAR_RGB: Vector3 = Vector3(0.830, 0.845, 0.790)
const SIZE: Vector2i = Vector2i(320, 180)
const SETTLE_FRAMES: int = 6
## A floor pixel differs from the background by more than this, in 255ths, on any channel.
const DRAWN_MIN: int = 10
## The floor's point every view looks at: open court ground in cell 0_0, clear of the wall and shed.
const FLOOR_POINT: Vector3 = Vector3(20, 0, 8)

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _rig: RenderRig = null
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
	_rig = RenderRig.new()
	_rig.set_up()
	RenderingServer.global_shader_parameter_set("shadow_keep", SHADOW_KEEP)
	_set_haze()
	var scene: PackedScene = _bake()
	if scene == null:
		_expect(false, "the fixture court did not bake, or its cell %s did not load" % CELL)
	else:
		await _check_front_faces(scene)
		await _check_packing(scene)
		await _oblique(scene)
	# The cell's materials go before the bridge takes the globals away (a material would warn).
	scene = null
	if OS.get_cmdline_user_args().has("--stills"):
		_save_stills()
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	await process_frame
	await process_frame
	_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS place_cells_written: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL place_cells_written: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- Check 1: front faces -----------------------------------------------------------------------

func _check_front_faces(scene: PackedScene) -> void:
	var above: Image = await _draw(scene, FLOOR_POINT + Vector3(0, 12, 0.01), FLOOR_POINT)
	var below: Image = await _draw(scene, FLOOR_POINT + Vector3(0, -12, 0.01), FLOOR_POINT)
	_kept["front_faces_from_above"] = above
	_kept["back_faces_from_below"] = below
	if above == null or below == null:
		_expect(false, "a front-face view did not draw")
		return
	var top: int = _off_background(above)
	var under: int = _off_background(below)
	print("PICTURE info: the floor's centre pixel off the background by %d in 255 from above, %d from below" % [top, under])
	_expect(top > DRAWN_MIN, "the court floor seen from above is not drawn (%d in 255 off the background): its front faces are not up" % top)
	if _compat:
		_expect(under <= 1, "the court floor seen from below is drawn (%d in 255 off the background): back faces are not culled, or the corners are wound the other way" % under)


# --- Check 2: the packing -----------------------------------------------------------------------

func _check_packing(scene: PackedScene) -> void:
	var from: Vector3 = Vector3(8, 5, 14)
	var to: Vector3 = Vector3(40, 0, 6)
	var saved: Image = await _draw(scene, from, to)
	var unpacked: Image = await _draw(_rebuilt(scene, 0), from, to)
	var compressed: Image = await _draw(_rebuilt(scene, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES), from, to)
	_kept["cell_as_saved"] = saved
	if saved == null or unpacked == null or compressed == null or PictureMeasure.is_blank(saved):
		_expect(false, "a packing view drew blank")
		return
	var same: Dictionary = PictureMeasure.compare(unpacked, saved)
	var moved: Dictionary = PictureMeasure.compare(saved, compressed)
	print("PICTURE info: the saved cell against its arrays unpacked: mean %.3f, worst %d" % [same["mean"], same["worst_diff"]])
	print("PICTURE info: ARRAY_FLAG_COMPRESS_ATTRIBUTES against the saved cell: mean %.3f, worst %d, share over %.4f (refused by read-back)" % [moved["mean"], moved["worst_diff"], moved["share_over"]])
	if _compat:
		_expect(same["worst_diff"] == 0, "the saved cell differs from its arrays unpacked by up to %d in 255 at %s" % [same["worst_diff"], same["worst_at"]])


func _oblique(scene: PackedScene) -> void:
	_kept["court_cell_0_0_oblique"] = await _draw(scene, Vector3(4, 7, 22), Vector3(44, 0, 4))


# --- helpers ------------------------------------------------------------------------------------

# Bakes the fixture court as `bake_place.gd` is run by the owner, and loads cell 0_0's scene.
func _bake() -> PackedScene:
	var args: Array[String] = ["120", OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "fixture_court", "--source-dir", SOURCES, "--out", BAKE_OUT]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0:
		print("PICTURE info: the bake exited %d:\n%s" % [code, "\n".join(out)])
		return null
	var path: String = BAKE_OUT + "/" + CELL + "/cell.scn"
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene if FileAccess.file_exists(path) else null


# The cell with every mesh made again from its read-back arrays with `flags`, same material.
func _rebuilt(scene: PackedScene, flags: int) -> Node3D:
	var cell: Node3D = scene.instantiate() as Node3D
	for child: Node in cell.get_children():
		var mi: MeshInstance3D = child as MeshInstance3D
		var made: ArrayMesh = ArrayMesh.new()
		var arrays: Array = mi.mesh.surface_get_arrays(0)
		# A grounded surface carries CUSTOM1 as R float (story 079); its format must say so.
		var keep_format: int = PlaceCellWriter.GROUNDED_FORMAT if arrays[Mesh.ARRAY_CUSTOM1] != null else 0
		made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {},
				PlaceCellWriter.FORMAT | keep_format | flags)
		made.surface_set_material(0, mi.mesh.surface_get_material(0))
		mi.mesh = made
	return cell


# Draws `what` (a PackedScene or a node) from `from` looking at `to` with the fixture's sun.
func _draw(what: Variant, from: Vector3, to: Vector3) -> Image:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = SIZE
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.fov = 60.0
	camera.far = 500.0
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = BACKGROUND
	camera.environment = environment
	viewport.add_child(camera)
	root.add_child(viewport)
	camera.look_at_from_position(from, to, Vector3.UP)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-30, -90, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	sun.shadow_normal_bias = 0.0
	sun.light_angular_distance = 0.0
	viewport.add_child(sun)
	viewport.add_child((what as PackedScene).instantiate() if what is PackedScene else what as Node)
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGBA8)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	return image


func _off_background(image: Image) -> int:
	var c: Color = image.get_pixel(image.get_width() / 2, image.get_height() / 2)
	return int(round(maxf(maxf(absf(c.r - BACKGROUND.r), absf(c.g - BACKGROUND.g)), absf(c.b - BACKGROUND.b)) * 255.0))


func _set_haze() -> void:
	RenderingServer.global_shader_parameter_set("haze_reach", 400.0)
	RenderingServer.global_shader_parameter_set("haze_curve", 1.15)
	RenderingServer.global_shader_parameter_set("haze_most", 0.5)
	RenderingServer.global_shader_parameter_set("haze_tone_span", Vector2(20.0, 260.0))
	RenderingServer.global_shader_parameter_set("haze_near_rgb", NEAR_RGB)
	RenderingServer.global_shader_parameter_set("haze_far_rgb", FAR_RGB)


func _save_stills() -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	for key: String in _kept:
		var image: Image = _kept[key]
		if image == null:
			continue
		var copy: Image = image.duplicate()
		copy.resize(copy.get_width() * 3, copy.get_height() * 3, Image.INTERPOLATE_NEAREST)
		copy.save_png(out_dir.path_join(key + ".png"))
	var stamp: String = "Story 011 stills. Godot %s, %s, adapter %s, written %s.\nThe fixture court baked by tools/bake_place.gd in a second process; cell 0_0 loaded from its cell.scn and drawn through spatial_env_baked with a sun, on the named background %s, enlarged 3 times with nearest filtering.\nfront_faces_from_above: the court floor seen from 12 m above (drawn: the bake's clockwise corners are the engine's front faces).\nback_faces_from_below: the same floor seen from 12 m below (background only: the back faces are culled).\ncell_as_saved: the cell as saved, which draws as its arrays unpacked to 0 in 255.\ncourt_cell_0_0_oblique: the cell from the court's west end, the shading wall and the shed beyond.\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system(), BACKGROUND_NAME]
	var file: FileAccess = FileAccess.open(out_dir.path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()
