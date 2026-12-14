## Period rendering story 034 (ADR-0017 amendment 2026-12-14; ADR-0020 Decision 4): `place_loaded`
## is recorded only, and that frame's `present` sets the world camera's `far` from the manifest's
## `view_far` (the knob's with no place held); every frame the far camera takes the world camera's
## pose and `fov`, with `near` and `far` from the manifest's `far_near` and `far_far`. The frame-late
## and depth checks are the picture suite `render_far_camera_picture.gd`.
extends "res://tests/support/test_case.gd"

var _rig: RenderRig
var _clocks: ClockView
var _sun: DirectionalLight3D
var _camera: Camera3D
var _manifest: PlaceManifest


func before_each() -> void:
	_rig = RenderRig.new({}, RecordingShaderGlobalWriter.new())
	_rig.set_up()
	_clocks = ClockView.new()
	_sun = DirectionalLight3D.new()
	# The bridge's own camera (story 007), in the tree as World structure puts it.
	scene_root.add_child(_rig.bridge.party_view_node())
	_camera = _rig.bridge.party_view_node().get_child(0) as Camera3D
	_manifest = PlaceManifest.new()
	_manifest.sun_direction = Vector3(0.3, 0.8, 0.2).normalized()
	_manifest.shadow_keep = Color(0.25, 0.3, 0.4, 1.0)
	_manifest.haze = HazeFigures.new()
	_manifest.haze.reach = 60.0
	_manifest.haze.curve = 1.5
	_manifest.haze.most = 0.7
	_manifest.haze.tone_span = Vector2(0.1, 0.9)
	_manifest.haze.near_colour = Color(0.5, 0.6, 0.7, 1.0)
	_manifest.haze.far_colour = Color(0.8, 0.7, 0.6, 1.0)
	_manifest.view_far = 1500.0
	_manifest.far_near = 1800.0
	_manifest.far_far = 6200.0
	_rig.place.held_manifest = _manifest
	_rig.place.held_suns = [_sun] as Array[DirectionalLight3D]


func after_each() -> void:
	super()
	_rig.free_all()
	_sun.free()


func test_the_handler_records_only_and_that_frames_present_sets_the_worlds_far() -> void:
	var before: float = _camera.far
	_rig.bridge._on_place_loaded(&"gate_court")
	assert_eq(_camera.far, before, "the handler changes nothing")
	_rig.bridge.present(_clocks)
	assert_eq(_camera.far, 1500.0, "the manifest's view_far")


func test_with_no_place_held_the_worlds_far_is_the_knobs_view_far() -> void:
	_rig.bridge.present(_clocks)
	assert_eq(_camera.far, _rig.view_knobs.view_far)


func test_a_manifest_that_bakes_no_view_far_leaves_the_knobs() -> void:
	_manifest.view_far = 0.0
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	assert_eq(_camera.far, _rig.view_knobs.view_far)


func test_the_far_camera_has_the_world_cameras_pose_and_fov_every_frame() -> void:
	_rig.bridge._on_place_loaded(&"gate_court")
	var far_camera: Camera3D = _rig.bridge.far_camera()
	assert_not_null(far_camera)
	for i: int in 5:
		# The view moves; the bridge writes its camera, then the far camera, in one present.
		_rig.view.pose.origin = Vector3(i, 2.0 * i, -3.0 * i)
		_rig.view.pose.yaw = 0.5 * i
		_rig.view.pose.pitch = 0.1 * i
		_rig.view.fov = 50.0 + 3.0 * i
		_rig.bridge.present(_clocks)
		assert_eq(_camera.fov, 50.0 + 3.0 * i, "the world camera's fov in frame %d" % i)
		assert_eq(far_camera.transform, _camera.global_transform, "pose in frame %d" % i)
		assert_eq(far_camera.fov, _camera.fov, "fov in frame %d" % i)


func test_the_far_cameras_near_and_far_come_from_the_manifest() -> void:
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	var far_camera: Camera3D = _rig.bridge.far_camera()
	assert_eq(far_camera.near, 1800.0)
	assert_eq(far_camera.far, 6200.0)


func test_a_place_with_no_far_picture_gives_the_far_camera_the_worlds_range() -> void:
	_manifest.far_near = 0.0
	_manifest.far_far = 0.0
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	var far_camera: Camera3D = _rig.bridge.far_camera()
	assert_eq(far_camera.near, _camera.near)
	assert_eq(far_camera.far, _camera.far)


func test_the_far_camera_looks_through_the_far_viewport_and_is_current_there() -> void:
	var far_camera: Camera3D = _rig.bridge.far_camera()
	assert_eq(far_camera.get_parent(), _rig.bridge.far_picture().viewport())
	assert_true(far_camera.current)


func test_the_far_camera_is_written_by_the_bridge_only_nothing_else_names_it() -> void:
	var offenders: Array[String] = []
	for path: String in _gd_files("res://src"):
		if path == "res://src/render/render_bridge.gd":
			continue
		var text: String = FileAccess.get_file_as_string(path)
		if text.contains("far_camera") or text.contains("FarCamera"):
			offenders.append(path)
	assert_eq(offenders, [] as Array[String], "far camera named outside the bridge")


func _gd_files(dir_path: String) -> Array[String]:
	var found: Array[String] = []
	for file: String in DirAccess.get_files_at(dir_path):
		if file.ends_with(".gd"):
			found.append(dir_path.path_join(file))
	for sub: String in DirAccess.get_directories_at(dir_path):
		found.append_array(_gd_files(dir_path.path_join(sub)))
	return found
