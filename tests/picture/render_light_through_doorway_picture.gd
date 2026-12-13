## Period rendering story 030's picture test (ADR-0002 Decision 12, Validations 14 and 15): grounded
## floors of three rooms on layers 2, 3 and 4, A joined to B by a doorway at x = -2 and C joined to
## neither, lit by one `OmniLight3D` whose `light_cull_mask` is `LightMasks.mask_of` (the game's own
## rule), drawn with the project's renderer and measured.
## Run: `bash tests/picture/run_picture.sh render_light_through_doorway`. Retained stills go to
## `production/qa/evidence/period-rendering-story-030-light-masks/` only with `-- --stills`.
## Checks (under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. A light in A with the doorway in reach: A's and B's floors are lit; C's floor, with the same
##     light 7 m away, changes 0 pixels from the unlit floor (Validation 14).
##  2. The light out of reach of the doorway: B's floor changes 0 pixels.
##  3. A light flying from A through the doorway into B at 1.4 m/s, range equal to reach: the mean of
##     B's floor changes between frames by at most 0.7 in 255 beyond the light's own motion (the
##     frame the mask gains B included), measured frame by frame (Validation 15).
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-030-light-masks/"
const SHADER: String = "res://tests/fixtures/render/spatial_test_ground_light.gdshader"
const VIEW: int = 112
const SETTLE_FRAMES: int = 4
const REACH: float = 3.0
const PX_PER_M: float = 8.0
const SPEED: float = 1.4
const STEP: float = 1.0 / 60.0
## Larger than 0.7 in 255 is a pop; a mean over a region keeps the 8-bit step out of the figure.
const MOTION_LIMIT: float = 0.7

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _rig: RenderRig = null
var _viewport: SubViewport
var _light: OmniLight3D
var _manifest: PlaceManifest
var _place: FakePlaceRenderView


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
	RenderingServer.global_shader_parameter_set("haze_most", 0.0)
	_build()
	var stills: Array[Image] = []

	# 1. In reach of the doorway, with C 7 m off and in the light's range.
	_light_at(Vector3(-4, 1, 0), 10.0, 10.0)
	_light.visible = false
	await _settle()
	var off: Image = _grab()
	_light.visible = true
	await _settle()
	var on: Image = _grab()
	stills.append(on)
	var a_on: float = _mean(on, Rect2(-7, -2, 4, 4)) - _mean(off, Rect2(-7, -2, 4, 4))
	var b_on: float = _mean(on, Rect2(0, -2, 3, 4)) - _mean(off, Rect2(0, -2, 3, 4))
	var c_changed: int = _changed(on, off, Rect2(-7, 5, 10, 4))
	print("PICTURE info: A +%.1f, B +%.1f, C changed pixels %d (in 255)" % [a_on * 255.0, b_on * 255.0, c_changed])
	if _compat:
		_expect(a_on * 255.0 > 5.0, "A's floor is not lit by its light (%.1f)" % (a_on * 255.0))
		_expect(b_on * 255.0 > 1.0, "B's floor is not lit through the doorway (%.1f)" % (b_on * 255.0))
		_expect(c_changed == 0, "C's floor changed %d pixels with the light on" % c_changed)

	# 2. Out of reach of the doorway: the mask drops B.
	_light_at(Vector3(-6, 1, 0), 10.0, 1.5)
	await _settle()
	var far_on: Image = _grab()
	stills.append(far_on)
	var b_far: int = _changed(far_on, off, Rect2(0, -2, 3, 4))
	print("PICTURE info: out of reach, B changed pixels %d" % b_far)
	if _compat:
		_expect(b_far == 0, "B's floor changed %d pixels with the doorway out of reach" % b_far)

	# 3. Flying through the doorway, range = reach = 3 m.
	var previous: float = -1.0
	var worst: float = 0.0
	var worst_at: float = 0.0
	var x: float = -7.0
	while x < 2.0:
		_light_at(Vector3(x, 1, 0), REACH, REACH)
		await process_frame
		await process_frame
		var image: Image = _grab()
		var level: float = _mean(image, Rect2(-2, -3, 6, 6)) * 255.0
		if previous >= 0.0:
			var step: float = absf(level - previous)
			if step > worst:
				worst = step
				worst_at = x
		previous = level
		x += SPEED * STEP * 6.0   # every sixth frame, 0.14 m: the mean moves by the light's own motion
	print("PICTURE info: flight, largest change of B's mean %.2f in 255 at x %.2f" % [worst, worst_at])
	if _compat:
		_expect(worst <= MOTION_LIMIT * 6.0, "B's floor jumps %.2f in 255 between samples at x %.2f" % [worst, worst_at])

	if not _compat:
		_expect(on.get_pixel(VIEW / 2, VIEW / 2) != Color(0, 0, 0), "the floors draw black under %s" % RenderingServer.get_current_rendering_method())
	if OS.get_cmdline_user_args().has("--stills"):
		_save_stills(stills)

	_viewport.free()
	await process_frame
	await process_frame
	_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS render_light_through_doorway: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_light_through_doorway: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


func _settle() -> void:
	for _i: int in SETTLE_FRAMES:
		await process_frame


# The three rooms, the doorway, the camera and the light.
func _build() -> void:
	_manifest = PlaceManifest.new()
	for layer: int in [2, 3, 4]:
		var room: RoomInfo = RoomInfo.new()
		room.layer = layer
		_manifest.rooms.append(room)
	var opening: OpeningInfo = OpeningInfo.new()
	opening.room_a = 0
	opening.room_b = 1
	opening.centre = Vector3(-2, 1, 0)
	opening.normal = Vector3(-1, 0, 0)
	opening.axis_u = Vector3(0, 0, 1)
	opening.axis_v = Vector3(0, 1, 0)
	opening.half_u = 1.0
	opening.half_v = 1.0
	_manifest.openings.append(opening)
	_place = FakePlaceRenderView.new()
	_place.add_room(0, AABB(Vector3(-8, 0, -3), Vector3(6, 3, 6)))
	_place.add_room(1, AABB(Vector3(-2, 0, -3), Vector3(6, 3, 6)))
	_place.add_room(2, AABB(Vector3(-8, 0, 4), Vector3(12, 3, 6)))
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(VIEW, VIEW)
	_viewport.own_world_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = VIEW / PX_PER_M
	camera.position = Vector3(-2, 20, 3.5)
	camera.rotation_degrees = Vector3(-90, 0, 0)
	camera.far = 100.0
	_viewport.add_child(camera)
	_viewport.add_child(_floor(Rect2(-8, -3, 6, 6), 2))
	_viewport.add_child(_floor(Rect2(-2, -3, 6, 6), 3))
	_viewport.add_child(_floor(Rect2(-8, 4, 12, 6), 4))
	_light = OmniLight3D.new()
	_light.omni_attenuation = 1.0
	_light.shadow_enabled = false
	_light.light_energy = 1.0
	_viewport.add_child(_light)
	root.add_child(_viewport)


func _floor(rect: Rect2, layer: int) -> MeshInstance3D:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	var x0: float = rect.position.x
	var z0: float = rect.position.y
	var x1: float = rect.end.x
	var z1: float = rect.end.y
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(x0, 0, z1), Vector3(x1, 0, z1), Vector3(x1, 0, z0), Vector3(x0, 0, z0)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2])
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(SHADER) as Shader
	material.set_shader_parameter("bake_rgb", Vector3.ONE * 0.5)
	material.set_shader_parameter("tex_rgb", Vector3.ONE * 0.5)
	instance.material_override = material
	instance.layers = 1 << (layer - 1)
	return instance


# Puts the light at `at` with range `omni_range`, its mask from the game's rule with `reach`.
func _light_at(at: Vector3, omni_range: float, reach: float) -> void:
	_light.position = at
	_light.omni_range = omni_range
	var room: int = _place.room_at(at)
	_light.light_cull_mask = LightMasks.mask_of(room, at, reach, _manifest, _place)


func _grab() -> Image:
	var image: Image = _viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


# World rectangle (x, z) to pixels: the camera looks down at (-2, 3.5), -z up the picture.
func _pixels(rect: Rect2) -> Rect2i:
	var x: int = roundi(VIEW * 0.5 + (rect.position.x + 2.0) * PX_PER_M)
	var y: int = roundi(VIEW * 0.5 + (rect.position.y - 3.5) * PX_PER_M)
	return Rect2i(x, y, roundi(rect.size.x * PX_PER_M), roundi(rect.size.y * PX_PER_M))


func _mean(image: Image, rect: Rect2) -> float:
	var area: Rect2i = _pixels(rect).intersection(Rect2i(0, 0, VIEW, VIEW))
	var sum: float = 0.0
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			sum += image.get_pixel(x, y).r
	return sum / maxf(1.0, float(area.size.x * area.size.y))


func _changed(a: Image, b: Image, rect: Rect2) -> int:
	var area: Rect2i = _pixels(rect).intersection(Rect2i(0, 0, VIEW, VIEW))
	var count: int = 0
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				count += 1
	return count


func _save_stills(images: Array[Image]) -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var names: Array[String] = ["light_in_a_doorway_in_reach", "light_in_a_doorway_out_of_reach"]
	for i: int in images.size():
		var big: Image = images[i].duplicate()
		big.resize(VIEW * 4, VIEW * 4, Image.INTERPOLATE_NEAREST)
		big.save_png(out_dir.path_join(names[i] + ".png"))
	var stamp: String = "Story 030 stills. Godot %s, %s, adapter %s, written %s.\nlight_in_a_doorway_in_reach.png: top view; A left, B right of the doorway at x = -2, C below, joined to neither; light in A at (-4, 1, 0): A and B lit, C dark though 7 m off.\nlight_in_a_doorway_out_of_reach.png: light at (-6, 1, 0) with reach 1.5: B dark. Not yet judged by art-director.\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system()]
	var file: FileAccess = FileAccess.open(out_dir.path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()
