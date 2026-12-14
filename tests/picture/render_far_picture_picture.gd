## Period rendering story 033's picture test (ADR-0020 Decision 4; ADR-0002 amendment 2026-12-14
## third): the far picture drawn with the project's renderer and measured.
## Run: `bash tests/picture/run_picture.sh render_far_picture`. Retained stills go to
## `production/qa/evidence/period-rendering-story-033-far-picture/` only with `-- --stills`.
## Checks:
##  1. The far picture clears to the place's far haze colour (dome hidden): the corner reads it.
##  2. The world picture's sky mesh shows the far picture at SCREEN_UV: with only the sky mesh in
##     view, the two images agree (mean under 1.5 in 255), red form top left in both, blue bottom
##     right in both (a flipped or shifted show would swap them).
##  3. The far frame holds at most 32 draw calls and 100,000 primitives, and with the world's own
##     they stay within 1,000 and 300,000.
##  4. A cave (row wants no far picture): the far viewport is UPDATE_DISABLED, the frame draws the
##     room only.
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-033-far-picture/"
const FAR_COLOUR: Color = Color(0.83, 0.845, 0.79)
const SETTLE: int = 4
const FORM_SHADER: String = "shader_type spatial;\nrender_mode unshaded, cull_disabled;\nuniform vec3 c;\nvoid fragment() { ALBEDO = c; }\n"

var _failures: Array[String] = []
var _checks: int = 0
var _rig: RenderRig = null
var _camera: Camera3D = null
var _sun: DirectionalLight3D = null
var _source: FakeFarRowSource = FakeFarRowSource.new()


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _material(colour: Color) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	var shader: Shader = Shader.new()
	shader.code = FORM_SHADER
	material.shader = shader
	material.set_shader_parameter(&"c", Vector3(colour.r, colour.g, colour.b))
	return material


func _quad(centre: Vector3, size: Vector2, colour: Color) -> MeshInstance3D:
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = size
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _material(colour)
	instance.position = centre
	return instance


func _settle() -> void:
	for _i: int in SETTLE:
		await RenderingServer.frame_post_draw


func _grab(viewport: SubViewport) -> Image:
	var image: Image = viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


func _near(a: Color, b: Color, steps: float) -> bool:
	return absf(a.r - b.r) * 255.0 <= steps and absf(a.g - b.g) * 255.0 <= steps and absf(a.b - b.b) * 255.0 <= steps


func _run() -> void:
	_rig = RenderRig.new()
	_rig.set_up()
	root.add_child(_rig.viewport)
	_rig.viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# The bridge's own camera (period-rendering story 007), moved through the rig's view.
	_rig.view.fov = 75.0
	_rig.viewport.add_child(_rig.bridge.party_view_node())
	_camera = _rig.bridge.party_view_node().get_child(0) as Camera3D
	_sun = DirectionalLight3D.new()
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.sun_direction = Vector3(0.3, 0.8, 0.2).normalized()
	manifest.shadow_keep = Color(0.3, 0.3, 0.3, 1.0)
	manifest.haze = HazeFigures.new()
	manifest.haze.reach = 125.0
	manifest.haze.curve = 1.15
	manifest.haze.most = 0.93
	manifest.haze.tone_span = Vector2(20.0, 260.0)
	manifest.haze.near_colour = Color(0.69, 0.715, 0.655)
	manifest.haze.far_colour = FAR_COLOUR
	manifest.view_far = 300.0
	manifest.far_near = 1000.0
	manifest.far_far = 8000.0
	_rig.place.held_manifest = manifest
	_rig.place.held_suns = [_sun] as Array[DirectionalLight3D]
	_rig.bridge.hand_far_row_source(_source)
	_rig.bridge._on_place_loaded(&"fixture")
	var clocks: ClockView = ClockView.new()
	var far: FarPicture = _rig.bridge.far_picture()
	var far_vp: SubViewport = far.viewport()

	# The fixture: a red form up left, a blue one down right, six heavy forms for the budget, and the
	# world's sky mesh (a dome 50 m out) showing the far picture.
	far.forms_root().add_child(_quad(Vector3(-1500.0, 900.0, -3000.0), Vector2(1200.0, 900.0), Color(1, 0, 0)))
	far.forms_root().add_child(_quad(Vector3(1500.0, -400.0, -3000.0), Vector2(1200.0, 900.0), Color(0, 0, 1)))
	var ball: SphereMesh = SphereMesh.new()
	ball.radial_segments = 50
	ball.rings = 50
	for i: int in 6:
		var heavy: MeshInstance3D = MeshInstance3D.new()
		heavy.mesh = ball
		heavy.material_override = _material(Color(0.4, 0.5, 0.4))
		heavy.position = Vector3(-3000.0 + 1200.0 * i, -200.0, -4500.0)
		heavy.scale = Vector3.ONE * 300.0
		far.forms_root().add_child(heavy)
	var world_sky: MeshInstance3D = MeshInstance3D.new()
	world_sky.mesh = FarPicture.dome_mesh()
	world_sky.scale = Vector3.ONE * 50.0
	world_sky.material_override = far.world_sky_material()
	_rig.viewport.add_child(world_sky)
	var room: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3(10.0, 10.0, 10.0)
	room.mesh = box
	var room_material: ShaderMaterial = _material(Color(0.3, 0.25, 0.2))
	room.material_override = room_material
	room.visible = false
	_rig.viewport.add_child(room)
	var pillar: MeshInstance3D = _quad(Vector3(1.0, 0.0, -4.0), Vector2(1.5, 6.0), Color(0.7, 0.6, 0.4))
	pillar.visible = false
	_rig.viewport.add_child(pillar)

	# --- 1: the clear colour, dome hidden ------------------------------------------------------
	far.sky().visible = false
	_rig.bridge.present(clocks)
	await _settle()
	var far_image: Image = _grab(far_vp)
	var corner: Color = far_image.get_pixel(far_image.get_width() / 2, far_image.get_height() - 2)
	print("PICTURE info: clear shows %d %d %d" % [corner.r8, corner.g8, corner.b8])
	_expect(_near(corner, FAR_COLOUR, 1.5), "the far picture clears to %s, shows %s" % [FAR_COLOUR, corner])
	far.sky().visible = true
	await _settle()

	# --- 2: the show at SCREEN_UV --------------------------------------------------------------
	_rig.bridge.present(clocks)
	await _settle()
	far_image = _grab(far_vp)
	var world_image: Image = _grab(_rig.viewport)
	var width: int = far_image.get_width()
	var height: int = far_image.get_height()
	_expect(world_image.get_size() == far_image.get_size(), "the two pictures differ in size")
	var total: float = 0.0
	for y: int in range(0, height, 3):
		for x: int in range(0, width, 3):
			var a: Color = far_image.get_pixel(x, y)
			var b: Color = world_image.get_pixel(x, y)
			total += (absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)) / 3.0
	var mean: float = total / float((width / 3 + 1) * (height / 3 + 1)) * 255.0
	print("PICTURE info: mean difference far vs world %.3f in 255" % mean)
	_expect(mean < 1.5, "the world's sky mesh differs from the far picture by %.2f in 255" % mean)
	var red_world: int = _count(world_image, Rect2i(0, 0, width / 2, height / 2), Color(1, 0, 0))
	var red_far: int = _count(far_image, Rect2i(0, 0, width / 2, height / 2), Color(1, 0, 0))
	var swapped: int = _count(world_image, Rect2i(width / 2, height / 2, width / 2, height / 2), Color(1, 0, 0))
	_expect(red_far > 1000 and red_world > 1000 and swapped == 0, "the red form is not top left in both (far %d, world %d, wrong corner %d)" % [red_far, red_world, swapped])
	var blue_world: int = _count(world_image, Rect2i(width / 2, height / 2, width / 2, height / 2), Color(0, 0, 1))
	_expect(blue_world > 1000, "the blue form is not bottom right in the world picture (%d)" % blue_world)
	var open_air: Image = world_image

	# --- 3: the counters -----------------------------------------------------------------------
	var far_rid: RID = far_vp.get_viewport_rid()
	var far_calls: int = RenderingServer.viewport_get_render_info(far_rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
	var far_prims: int = RenderingServer.viewport_get_render_info(far_rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
	var world_rid: RID = _rig.viewport.get_viewport_rid()
	var world_calls: int = RenderingServer.viewport_get_render_info(world_rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
	var world_prims: int = RenderingServer.viewport_get_render_info(world_rid, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
	print("PICTURE info: far %d calls, %d primitives; world %d calls, %d primitives" % [far_calls, far_prims, world_calls, world_prims])
	_expect(far_calls > 0 and far_prims > 0, "the engine's counters read nothing for the far picture")
	_expect(far_calls <= 32 and far_prims <= 100000, "the far frame holds %d calls and %d primitives" % [far_calls, far_prims])
	_expect(far_calls + world_calls <= 1000 and far_prims + world_prims <= 300000, "the two pictures together hold %d calls and %d primitives" % [far_calls + world_calls, far_prims + world_prims])

	# --- 4: the cave -----------------------------------------------------------------------------
	world_sky.visible = false
	room.visible = true
	pillar.visible = true
	_source.wanted = false
	_rig.bridge.present(clocks)
	await _settle()
	_expect(far_vp.render_target_update_mode == SubViewport.UPDATE_DISABLED, "the far viewport still updates in a cave")
	var cave: Image = _grab(_rig.viewport)
	_expect(_count(cave, Rect2i(0, 0, width, height), Color(1, 0, 0)) == 0, "the cave shows a far form")
	_source.wanted = true
	_rig.bridge.present(clocks)
	await _settle()
	_expect(far_vp.render_target_update_mode == SubViewport.UPDATE_ALWAYS, "the far viewport does not update again")

	if OS.get_cmdline_user_args().has("--stills"):
		_save_stills(open_air, cave, far_image)

	_rig.viewport.remove_child(world_sky)
	world_sky.free()
	room.free()
	pillar.free()
	_sun.free()
	await process_frame
	_rig.viewport.get_parent().remove_child(_rig.viewport)
	_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS render_far_picture: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_far_picture: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# Pixels within 20 steps of `colour` in `rect`.
func _count(image: Image, rect: Rect2i, colour: Color) -> int:
	var n: int = 0
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			if _near(image.get_pixel(x, y), colour, 20.0):
				n += 1
	return n


func _save_stills(open_air: Image, cave: Image, far_image: Image) -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	open_air.save_png(out_dir.path_join("open_air_world_picture.png"))
	far_image.save_png(out_dir.path_join("open_air_far_picture.png"))
	cave.save_png(out_dir.path_join("cave_world_picture.png"))
	var file: FileAccess = FileAccess.open(out_dir.path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string("Story 033 stills. Godot %s, %s, adapter %s, written %s.\nopen_air_world_picture.png: the world picture, its sky mesh showing the far picture (a red form up left, a blue one down right, six heavy forms).\nopen_air_far_picture.png: the far picture itself.\ncave_world_picture.png: a cave view, the far viewport UPDATE_DISABLED, a box room around the eye.\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system()])
	file.close()
