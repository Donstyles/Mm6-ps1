## Period rendering story 029 (ADR-0002 Key Interfaces `_on_place_loaded` and `present`; Decisions 4
## and 9): the bridge's handler records the place's name only; that frame's `present` points the
## place's one sun the manifest's way with `shadow_look`, writes the eight globals from the
## manifest (story 035 added `haze_end`), `sun_toward` from the manifest's direction (lead carry-over, story 021 ruling 1),
## clears the camera to the far haze colour and makes it current, and writes none of it again the
## next frame. A null manifest, or no sun or two, is one fault and the last values stand.
extends "res://tests/support/test_case.gd"

const _NAMES: Array[StringName] = [&"haze_reach", &"haze_curve", &"haze_most", &"haze_end", &"haze_tone_span",
		&"haze_near_rgb", &"haze_far_rgb", &"shadow_keep", &"sun_toward"] as Array[StringName]

var _rig: RenderRig
var _writer: RecordingShaderGlobalWriter
var _sun: DirectionalLight3D
var _camera: Camera3D
var _other_camera: Camera3D
var _clocks: ClockView
var _manifest: PlaceManifest


func before_each() -> void:
	_writer = RecordingShaderGlobalWriter.new()
	_rig = RenderRig.new({"shadow_look": "c"}, _writer)
	_rig.set_up()
	_sun = DirectionalLight3D.new()
	_sun.shadow_enabled = false
	# The bridge's own camera (story 007) is made current; a stand-in is in the tree too and the
	# bridge's camera is set not current, so `place_loaded`'s make-current is seen.
	_other_camera = Camera3D.new()
	scene_root.add_child(_other_camera)
	scene_root.add_child(_rig.bridge.party_view_node())
	_camera = _rig.bridge.party_view_node().get_child(0) as Camera3D
	_camera.current = false
	_clocks = ClockView.new()
	_manifest = _make_manifest()
	_rig.place.held_manifest = _manifest
	_rig.place.held_suns = [_sun] as Array[DirectionalLight3D]


func after_each() -> void:
	super()
	_rig.free_all()
	_sun.free()


func _make_manifest() -> PlaceManifest:
	var m: PlaceManifest = PlaceManifest.new()
	m.sun_direction = Vector3(0.3, 0.8, 0.2).normalized()
	m.shadow_keep = Color(0.25, 0.3, 0.4, 1.0)
	m.haze = HazeFigures.new()
	m.haze.reach = 60.0
	m.haze.curve = 1.5
	m.haze.most = 0.7
	m.haze.tone_span = Vector2(0.1, 0.9)
	m.haze.near_colour = Color(0.5, 0.6, 0.7, 1.0)
	m.haze.far_colour = Color(0.8, 0.7, 0.6, 1.0)
	return m


func _writes() -> int:
	var count: int = _writer.vec3_calls.size() + _writer.vec2_calls.size()
	for name: StringName in _NAMES:
		count += _writer.values_of(name).size()
	return count


func test_the_handler_changes_nothing_but_its_record() -> void:
	var before: Basis = _sun.basis
	_rig.bridge._on_place_loaded(&"gate_court")
	assert_eq(_writer.vec3_calls.size(), 0, "no vec3 written")
	assert_eq(_writer.vec2_calls.size(), 0, "no vec2 written")
	assert_eq(_sun.basis, before, "the sun is not turned")
	assert_false(_sun.shadow_enabled, "the sun's shadow is not touched")
	assert_false(_camera.current, "the camera is not made current")
	assert_eq(_rig.bridge.recorded_place(), &"gate_court")


func test_present_points_the_sun_the_manifests_way_with_the_shadow_look() -> void:
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	assert_true(_sun.basis.z.is_equal_approx(_manifest.sun_direction), "the sun's +Z is the way to it")
	assert_true(_sun.shadow_enabled, "shadow on")
	assert_eq(_rig.bridge.applied_shadow_look().map_size, 2048, "look c")
	assert_eq(_rig.sink.fault_count(), 0, str(_rig.sink.entries))


func test_present_writes_the_eight_globals_from_the_manifest() -> void:
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	assert_eq(_writer.values_of(&"haze_reach"), [60.0] as Array[float])
	assert_eq(_writer.values_of(&"haze_curve"), [1.5] as Array[float])
	assert_almost_eq(_writer.values_of(&"haze_most")[0], 0.7, 0.0001)
	assert_eq(_writer.values_of(&"haze_end"), [HazeFormulas.haze_end(_manifest.far_far, _manifest.view_far,
			_rig.view_knobs.view_far)] as Array[float], "story 035: the haze end")
	assert_eq(_writer.vec2_calls, [[&"haze_tone_span", Vector2(0.1, 0.9)]])
	assert_eq(_writer.vec3_values_of(&"haze_near_rgb"), [Vector3(0.5, 0.6, 0.7)] as Array[Vector3])
	assert_eq(_writer.vec3_values_of(&"haze_far_rgb"), [Vector3(0.8, 0.7, 0.6)] as Array[Vector3])
	assert_eq(_writer.vec3_values_of(&"shadow_keep"), [Vector3(0.25, 0.3, 0.4)] as Array[Vector3])


func test_sun_toward_is_the_manifests_direction() -> void:
	_sun.rotation = Vector3(0.0, 2.0, 0.0)   # a handed basis that disagrees
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	var toward: Array[Vector3] = _writer.vec3_values_of(&"sun_toward")
	assert_eq(toward.size(), 1)
	assert_true(toward[0].is_equal_approx(_manifest.sun_direction), str(toward))


func test_the_camera_clears_to_the_far_haze_colour_and_is_current() -> void:
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	assert_not_null(_camera.environment)
	assert_eq(_camera.environment.background_mode, Environment.BG_COLOR)
	assert_eq(_camera.environment.background_color, Color(0.8, 0.7, 0.6, 1.0))
	assert_true(_camera.current, "the bridge's camera is current")


func test_the_same_values_stand_in_the_next_frame_without_being_written_again() -> void:
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	var written: int = _writes()
	assert_ge(written, 8.0)
	_rig.bridge.present(_clocks)
	assert_eq(_writes(), written, "no second write")


func test_a_null_manifest_is_one_fault_and_the_last_values_stand() -> void:
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	var written: int = _writes()
	_rig.place.held_manifest = null
	_rig.bridge._on_place_loaded(&"other")
	_rig.bridge.present(_clocks)
	_rig.bridge.present(_clocks)
	assert_eq(_rig.sink.fault_count(), 1, str(_rig.sink.entries))
	assert_eq(_writes(), written, "nothing written")


func test_no_sun_is_one_fault_and_nothing_is_written() -> void:
	_rig.place.held_suns = [] as Array[DirectionalLight3D]
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	assert_eq(_rig.sink.fault_count(), 1, str(_rig.sink.entries))
	assert_eq(_writes(), 0)
	assert_false(_camera.current)


func test_two_suns_is_one_fault_and_neither_is_turned() -> void:
	var second: DirectionalLight3D = DirectionalLight3D.new()
	_rig.place.held_suns = [_sun, second] as Array[DirectionalLight3D]
	var before: Basis = _sun.basis
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	assert_eq(_rig.sink.fault_count(), 1, str(_rig.sink.entries))
	assert_eq(_sun.basis, before)
	assert_eq(second.basis, Basis.IDENTITY)
	assert_eq(_writes(), 0)
	second.free()


func test_a_zero_sun_direction_is_one_fault_and_nothing_is_written() -> void:
	_manifest.sun_direction = Vector3.ZERO
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	assert_eq(_rig.sink.fault_count(), 1, str(_rig.sink.entries))
	assert_eq(_writes(), 0)


func test_a_present_with_no_place_loaded_recorded_writes_none_of_it() -> void:
	_rig.bridge.present(_clocks)
	assert_eq(_writes(), 0)
	assert_eq(_rig.sink.fault_count(), 0)


func test_a_second_place_loaded_points_the_sun_again() -> void:
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)
	_manifest.sun_direction = Vector3(-1, 1, 0).normalized()
	_rig.bridge._on_place_loaded(&"second")
	_rig.bridge.present(_clocks)
	assert_true(_sun.basis.z.is_equal_approx(_manifest.sun_direction))
