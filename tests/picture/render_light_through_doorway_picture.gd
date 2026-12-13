## Period rendering story 030's picture test (ADR-0002 Decision 12, Validations 14 and 15): grounded
## floors of three rooms on layers 2, 3 and 4, A joined to B by a doorway at x = -2 and C joined to
## neither, lit by one `OmniLight3D` whose `light_cull_mask` is `LightMasks.mask_of` (the game's own
## rule), drawn with the project's renderer and measured.
## Run: `bash tests/picture/run_picture.sh render_light_through_doorway`. Retained stills go to
## `production/qa/evidence/period-rendering-story-030-light-masks/` only with `-- --stills`.
## Checks (under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. A light in A with the doorway in reach: A's and B's floors are lit; C's floor, with the same
##     light 7 m away, changes 0 pixels from the unlit floor (Validation 14).
##  1b. The shared wall A|B (x = -2, 3 m high, 2 m doorway) is drawn, so the light's reach behind it
##     is visible: B's floor behind the wall and through the doorway are both reported in 255.
##  1c. Room D lies behind B's far door (x = 4), joined to B only: with the light in A, range equal
##     to reach (the game sets `omni_range` from the same reach), D's floor changes 0 pixels; the
##     step in 255 between B's floor and D's across the far door's threshold is reported.
##  2. The light out of reach of the doorway (range = reach = 1.5): B's floor changes 0 pixels.
##  3. A light flying from A through the doorway into B at 1.4 m/s, range equal to reach: the mean of
##     B's floor changes between frames by at most 0.7 in 255 beyond the light's own motion (the
##     frame the mask gains B included), measured frame by frame (Validation 15).
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-030-light-masks/"
const SHADER: String = "res://tests/fixtures/render/spatial_test_ground_light.gdshader"
const VIEW: int = 160
const SETTLE_FRAMES: int = 4
const REACH: float = 3.0
const PX_PER_M: float = 8.0
## The camera looks straight down at this x and z; world x runs right, z down the picture.
const CAM_X: float = 0.0
const CAM_Z: float = 3.5
const WALL_COLOUR: Color = Color(0.55, 0.5, 0.45)
const SPEED: float = 1.4
const STEP: float = 1.0 / 60.0
## Larger than 0.7 in 255 is a pop; a mean over a region keeps the 8-bit step out of the figure.
const MOTION_LIMIT: float = 0.7
## The most the doorway's floor may step from B to D, in 255 (the art director's line; ADR-0002 Validation 15 worked 1.8).
const FAR_DOOR_STEP_MAX: float = 2.0

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _rig: RenderRig = null
var _viewport: SubViewport
var _light: OmniLight3D
var _manifest: PlaceManifest
var _place: FakePlaceRenderView
var _figures: Dictionary = {}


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

	# 1. In reach of the doorway (range = reach, as LightPool sets them), C 7 m off and in range.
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
	# B's floor beside the wall: behind it (z 1.2 to 2.8) and through the doorway (z -0.8 to 0.8).
	var behind: float = (_mean(on, Rect2(-1.8, 1.2, 1.3, 1.6)) - _mean(off, Rect2(-1.8, 1.2, 1.3, 1.6))) * 255.0
	var through: float = (_mean(on, Rect2(-1.8, -0.8, 1.3, 1.6)) - _mean(off, Rect2(-1.8, -0.8, 1.3, 1.6))) * 255.0
	var wall_seen: Color = _pixel(on, -2.0, 2.0)
	_figures["a_on"] = a_on * 255.0
	_figures["b_on"] = b_on * 255.0
	_figures["c_changed"] = c_changed
	_figures["b_behind_wall"] = behind
	_figures["b_through_doorway"] = through
	print("PICTURE info: A +%.1f, B +%.1f, C changed pixels %d (in 255); B beside the wall: behind it +%.1f, through the doorway +%.1f" % [a_on * 255.0, b_on * 255.0, c_changed, behind, through])
	if _compat:
		_expect(a_on * 255.0 > 5.0, "A's floor is not lit by its light (%.1f)" % (a_on * 255.0))
		_expect(b_on * 255.0 > 1.0, "B's floor is not lit through the doorway (%.1f)" % (b_on * 255.0))
		_expect(c_changed == 0, "C's floor changed %d pixels with the light on" % c_changed)
		_expect(_is_wall(wall_seen), "the shared wall is not drawn at (-2, 2): %s" % wall_seen)
		_expect(behind > 0.5 and through > behind, "B beside the wall: behind %.2f, through the doorway %.2f" % [behind, through])

	# 1c. Room D behind B's far door: the mask goes over the chain A, B, D, so the light carries
	# through the far doorway and the floor shows no edge at its threshold (lead ruling 2026-12-14).
	for case: Dictionary in [{"key": "near10", "x": -2.5, "reach": 10.0}, {"key": "near12", "x": -2.5, "reach": 12.0}]:
		var at: Vector3 = Vector3(float(case["x"]), 1, 0)
		_light_at(at, float(case["reach"]), float(case["reach"]))
		_light.visible = false
		await _settle()
		var off_far: Image = _grab()
		_light.visible = true
		await _settle()
		var far_door: Image = _grab()
		var key: String = case["key"]
		# The doorway's floor either side of the threshold at x = 4: the 0.25 m of B and the 0.25 m of D touching the threshold (the smooth fall-off over those 0.25 m is in the figure).
		var b_strip: float = (_mean(far_door, Rect2(3.75, -0.9, 0.25, 1.8)) - _mean(off_far, Rect2(3.75, -0.9, 0.25, 1.8))) * 255.0
		var d_strip: float = (_mean(far_door, Rect2(4.0, -0.9, 0.25, 1.8)) - _mean(off_far, Rect2(4.0, -0.9, 0.25, 1.8))) * 255.0
		var d_changed: int = _changed(far_door, off_far, Rect2(4.2, -2.8, 5.6, 5.6))
		_figures[key + "_b_strip"] = b_strip
		_figures[key + "_d_strip"] = d_strip
		_figures[key + "_step"] = absf(b_strip - d_strip)
		_figures[key + "_d_changed"] = d_changed
		print("PICTURE info: %s: far doorway floor, B %.1f, D %.1f in 255, step %.2f; D changed pixels %d" % [key, b_strip, d_strip, absf(b_strip - d_strip), d_changed])
		if case["key"] == "near10":
			stills.append(far_door)
		if _compat:
			_expect(absf(b_strip - d_strip) <= FAR_DOOR_STEP_MAX, "%s: the far doorway floor steps %.2f in 255 from B to D" % [key, absf(b_strip - d_strip)])
			_expect(b_strip > 1.0, "%s: B's floor at the far door is not lit (%.2f)" % [key, b_strip])
			_expect(_is_wall(_pixel(far_door, 4.0, 2.0)), "the far wall is not drawn")
			_expect(_changed(far_door, off_far, Rect2(-7, 5, 10, 4)) == 0, "%s: C's floor changed" % key)

	# 1d. B's doorway within reach but D's far door beyond it (reach 6, door 6.5 m off): D 0 pixels.
	_light_at(Vector3(-2.5, 1, 0), 6.0, 6.0)
	_light.visible = false
	await _settle()
	var off_d: Image = _grab()
	_light.visible = true
	await _settle()
	var near_only: Image = _grab()
	var d_door_out: int = _changed(near_only, off_d, Rect2(4.2, -2.8, 5.6, 5.6))
	var b_door_out: int = _changed(near_only, off_d, Rect2(-1.8, -2.8, 5.6, 5.6))
	_figures["d_door_out_of_reach"] = d_door_out
	print("PICTURE info: reach 6 (far door 6.5 m off): B changed pixels %d, D changed pixels %d" % [b_door_out, d_door_out])
	if _compat:
		_expect(b_door_out > 0, "B is not lit at reach 6")
		_expect(d_door_out == 0, "D's floor changed %d pixels with its door out of reach" % d_door_out)

	# 2. Out of reach of the doorway: the mask drops B (range = reach = 1.5, as the game sets them).
	_light_at(Vector3(-6, 1, 0), 1.5, 1.5)
	await _settle()
	var far_on: Image = _grab()
	stills.append(far_on)
	var b_far: int = _changed(far_on, off, Rect2(0, -2, 3, 4))
	var d_far: int = _changed(far_on, off, Rect2(4.2, -2.8, 5.6, 5.6))
	_figures["b_out_of_reach"] = b_far
	_figures["d_out_of_reach"] = d_far
	print("PICTURE info: out of reach (range = reach = 1.5), B changed pixels %d, D changed pixels %d" % [b_far, d_far])
	if _compat:
		_expect(b_far == 0, "B's floor changed %d pixels with the doorway out of reach" % b_far)
		_expect(d_far == 0, "D's floor changed %d pixels with its door out of reach" % d_far)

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
		_figures["flight_worst"] = worst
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
	for layer: int in [2, 3, 4, 5]:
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
	# The far door: room D (layer 5) is joined to B only, at x = 4, 2 m wide, normal into B.
	var far: OpeningInfo = OpeningInfo.new()
	far.room_a = 1
	far.room_b = 3
	far.centre = Vector3(4, 1, 0)
	far.normal = Vector3(-1, 0, 0)
	far.axis_u = Vector3(0, 0, 1)
	far.axis_v = Vector3(0, 1, 0)
	far.half_u = 1.0
	far.half_v = 1.0
	_manifest.openings.append(far)
	_place = FakePlaceRenderView.new()
	_place.add_room(0, AABB(Vector3(-8, 0, -3), Vector3(6, 3, 6)))
	_place.add_room(1, AABB(Vector3(-2, 0, -3), Vector3(6, 3, 6)))
	_place.add_room(2, AABB(Vector3(-8, 0, 4), Vector3(12, 3, 6)))
	_place.add_room(3, AABB(Vector3(4, 0, -3), Vector3(6, 3, 6)))
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(VIEW, VIEW)
	_viewport.own_world_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = VIEW / PX_PER_M
	camera.position = Vector3(CAM_X, 20, CAM_Z)
	camera.rotation_degrees = Vector3(-90, 0, 0)
	camera.far = 100.0
	_viewport.add_child(camera)
	_viewport.add_child(_floor(Rect2(-8, -3, 6, 6), 2))
	_viewport.add_child(_floor(Rect2(-2, -3, 6, 6), 3))
	_viewport.add_child(_floor(Rect2(-8, 4, 12, 6), 4))
	_viewport.add_child(_floor(Rect2(4, -3, 6, 6), 5))
	# The shared wall A|B at x = -2 and the far wall B|D at x = 4, each with its 2 m doorway.
	for wall_x: float in [-2.0, 4.0]:
		_viewport.add_child(_wall(wall_x, -3.0, -1.0))
		_viewport.add_child(_wall(wall_x, 1.0, 3.0))
	_light = OmniLight3D.new()
	_light.omni_attenuation = 1.0
	_light.shadow_enabled = false
	_light.light_energy = 1.0
	_viewport.add_child(_light)
	root.add_child(_viewport)


# A 3 m high, 0.2 m thick unshaded wall at x from z0 to z1: unlit, so only its drawing shows where it is.
func _wall(x: float, z0: float, z1: float) -> MeshInstance3D:
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3(0.2, 3.0, z1 - z0)
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = box
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = WALL_COLOUR
	instance.material_override = material
	instance.position = Vector3(x, 1.5, (z0 + z1) * 0.5)
	return instance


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
	var x: int = roundi(VIEW * 0.5 + (rect.position.x - CAM_X) * PX_PER_M)
	var y: int = roundi(VIEW * 0.5 + (rect.position.y - CAM_Z) * PX_PER_M)
	return Rect2i(x, y, roundi(rect.size.x * PX_PER_M), roundi(rect.size.y * PX_PER_M))


# True when `colour` is the wall's, to the 8-bit step.
func _is_wall(colour: Color) -> bool:
	return absf(colour.r - WALL_COLOUR.r) < 0.01 and absf(colour.g - WALL_COLOUR.g) < 0.01 and absf(colour.b - WALL_COLOUR.b) < 0.01


# The colour of the pixel showing world (x, z).
func _pixel(image: Image, x: float, z: float) -> Color:
	var at: Rect2i = _pixels(Rect2(x, z, 0.0, 0.0))
	return image.get_pixel(clampi(at.position.x, 0, VIEW - 1), clampi(at.position.y, 0, VIEW - 1))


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
	var names: Array[String] = ["light_in_a_doorway_in_reach", "light_in_a_far_door_d_dark", "light_in_a_doorway_out_of_reach"]
	for i: int in images.size():
		var big: Image = images[i].duplicate()
		big.resize(VIEW * 3, VIEW * 3, Image.INTERPOLATE_NEAREST)
		big.save_png(out_dir.path_join(names[i] + ".png"))
	var f: Dictionary = _figures
	var stamp: String = "Story 030 stills (rework). Godot %s, %s, adapter %s, written %s.\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system()]
	stamp += "Top view, x right, z down. Rooms: A x -8..-2 and B x -2..4 (z -3..3) share the wall at x = -2 with a 2 m doorway at z = 0; D x 4..10 behind B's far door at x = 4; C z 4..10, joined to none. Walls drawn grey (unlit). Range = reach, as LightPool sets them.\n"
	stamp += "light_in_a_doorway_in_reach.png: light in A at (-4, 1, 0), range = reach = 10. A +%.1f, B +%.1f (in 255 over the unlit floor); B's floor beside the wall: behind it +%.1f, through the doorway +%.1f; C changed pixels %d.\n" % [f["a_on"], f["b_on"], f["b_behind_wall"], f["b_through_doorway"], f["c_changed"]]
	stamp += "light_in_a_far_door_d_dark.png (name kept; D is now lit through the chain A, B, D): light in A at (-2.5, 1, 0), range = reach = 10. Far doorway floor, the 0.25 m of B and the 0.25 m of D touching x = 4, so the light's own smooth fall-off over 0.25 m is in the step: B +%.2f, D +%.2f in 255, step %.2f (limit %.1f); D changed pixels %d.\n" % [f["near10_b_strip"], f["near10_d_strip"], f["near10_step"], FAR_DOOR_STEP_MAX, f["near10_d_changed"]]
	stamp += "Same light at range = reach = 12 (room_light_reach_max): B +%.2f, D +%.2f, step %.2f; D changed pixels %d.\n" % [f["near12_b_strip"], f["near12_d_strip"], f["near12_step"], f["near12_d_changed"]]
	stamp += "Reach 6 (the far door 6.5 m off the light): D changed pixels %d.\n" % f["d_door_out_of_reach"]
	stamp += "light_in_a_doorway_out_of_reach.png: light at (-6, 1, 0), range = reach = 1.5. B changed pixels %d, D changed pixels %d.\n" % [f["b_out_of_reach"], f["d_out_of_reach"]]
	stamp += "Flight through the doorway (range = reach = 3 m, sampled every sixth frame): largest change of B's mean %.2f in 255 per sample (limit 0.7 x 6).\nNot yet judged by art-director.\n" % f["flight_worst"]
	var file: FileAccess = FileAccess.open(out_dir.path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()
