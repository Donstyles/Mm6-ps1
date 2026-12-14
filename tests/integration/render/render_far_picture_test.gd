## Period rendering story 033 (ADR-0020 Decision 4 and Decision 3's far-picture row; ADR-0002
## amendment 2026-12-14 third): the far picture is a `SubViewport` child of `WorldViewport` with its
## own `World3D` and no light, the same size after every resize, clearing to the place's far haze
## colour; its update mode follows the eye's row (`FarRowSource`). The draw-call and primitive
## counters and the SCREEN_UV show are measured in the picture suite `render_far_picture_picture.gd`
## (a headless run draws nothing).
extends "res://tests/support/test_case.gd"

var _rig: RenderRig
var _clocks: ClockView
var _sun: DirectionalLight3D
var _camera: Camera3D
var _source: FakeFarRowSource


func before_each() -> void:
	_rig = RenderRig.new({}, RecordingShaderGlobalWriter.new())
	_rig.set_up()
	_clocks = ClockView.new()
	_source = FakeFarRowSource.new()


func after_each() -> void:
	super()
	_rig.free_all()
	if _sun != null:
		_sun.free()
		_sun = null


func _hold_place(far_colour: Color = Color(0.8, 0.7, 0.6, 1.0)) -> void:
	_sun = DirectionalLight3D.new()
	scene_root.add_child(_rig.bridge.party_view_node())
	_camera = _rig.bridge.party_view_node().get_child(0) as Camera3D
	var m: PlaceManifest = PlaceManifest.new()
	m.sun_direction = Vector3(0.3, 0.8, 0.2).normalized()
	m.shadow_keep = Color(0.25, 0.3, 0.4, 1.0)
	m.haze = HazeFigures.new()
	m.haze.reach = 60.0
	m.haze.curve = 1.5
	m.haze.most = 0.7
	m.haze.tone_span = Vector2(0.1, 0.9)
	m.haze.near_colour = Color(0.5, 0.6, 0.7, 1.0)
	m.haze.far_colour = far_colour
	_rig.place.held_manifest = m
	_rig.place.held_suns = [_sun] as Array[DirectionalLight3D]
	_rig.bridge._on_place_loaded(&"gate_court")
	_rig.bridge.present(_clocks)


func _lights_under(node: Node) -> int:
	var count: int = 1 if node is Light3D else 0
	for child: Node in node.get_children():
		count += _lights_under(child)
	return count


func test_the_far_viewport_is_a_child_of_the_world_viewport_with_its_own_world() -> void:
	var far: SubViewport = _rig.bridge.far_picture().viewport()
	assert_not_null(far)
	assert_eq(far.get_parent(), _rig.viewport, "a child of WorldViewport, so the engine draws it first")
	assert_true(far.own_world_3d, "its own World3D")
	assert_ne(far.find_world_3d(), _rig.viewport.find_world_3d(), "not the world picture's World3D")


func test_the_far_world_holds_the_sky_mesh_and_the_forms_root_and_no_light() -> void:
	var picture: FarPicture = _rig.bridge.far_picture()
	var far: SubViewport = picture.viewport()
	assert_not_null(picture.sky())
	assert_eq(picture.sky().get_parent(), far)
	assert_eq(picture.forms_root().get_parent(), far)
	assert_eq(_lights_under(far), 0, "no light in the far world")
	assert_true(far.get_node_or_null(NodePath(String(FarPicture.SKY_NAME))) == picture.sky())


func test_the_far_viewport_is_the_world_viewports_size_after_every_resize() -> void:
	var far: SubViewport = _rig.bridge.far_picture().viewport()
	assert_eq(far.size, _rig.viewport.size, "at setup")
	for window_px: Vector2i in [Vector2i(1440, 1080), Vector2i(3840, 1080), Vector2i(1366, 768)]:
		_rig.window.set_pixels(window_px)
		_rig.bridge.present(_clocks)
		assert_eq(far.size, _rig.viewport.size, "after a resize to %s" % window_px)
		assert_ne(far.size, Vector2i(512, 512))


func test_the_far_picture_clears_to_the_places_far_haze_colour() -> void:
	_hold_place(Color(0.8, 0.7, 0.6, 1.0))
	var env: Environment = _rig.bridge.far_picture().clear_environment()
	assert_not_null(env)
	assert_eq(env.background_mode, Environment.BG_COLOR)
	assert_eq(env.background_color, Color(0.8, 0.7, 0.6, 1.0))


func test_the_far_viewport_stops_updating_when_the_row_wants_no_far_picture() -> void:
	_hold_place()
	_rig.bridge.hand_far_row_source(_source)
	var far: SubViewport = _rig.bridge.far_picture().viewport()
	_source.wanted = true
	_rig.bridge.present(_clocks)
	assert_eq(far.render_target_update_mode, SubViewport.UPDATE_ALWAYS, "open air")
	_source.wanted = false
	_rig.bridge.present(_clocks)
	assert_eq(far.render_target_update_mode, SubViewport.UPDATE_DISABLED, "in that frame, a cave")
	_source.wanted = true
	_rig.bridge.present(_clocks)
	assert_eq(far.render_target_update_mode, SubViewport.UPDATE_ALWAYS, "the frame the eye returns")


func test_with_no_source_handed_the_far_picture_keeps_updating() -> void:
	_rig.bridge.present(_clocks)
	assert_eq(_rig.bridge.far_picture().viewport().render_target_update_mode, SubViewport.UPDATE_ALWAYS)


func test_teardown_takes_the_far_viewport_out_of_the_world_viewport() -> void:
	var far: SubViewport = _rig.bridge.far_picture().viewport()
	_rig.bridge.teardown()
	assert_false(is_instance_valid(far), "freed with the bridge's teardown")
	assert_null(_rig.bridge.far_picture())
	assert_eq(_rig.viewport.get_child_count(), 0, "nothing the bridge made stays in the viewport")
