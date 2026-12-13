## Period rendering story 035 (ADR-0020 Decision 4, condition 4): every far form draws with the one
## far material `FarPicture.far_form_material()` (the plain far shader), whose `haze_end` the bridge
## sets in the `present` after `place_loaded`: the place's `far_far`, else its `view_far`, else the
## view knob's. The values the shader draws are the picture suite's, `render_far_forms_one_air`.
extends "res://tests/support/test_case.gd"

var _rig: RenderRig
var _clocks: ClockView
var _sun: DirectionalLight3D


func before_each() -> void:
	_rig = RenderRig.new({}, RecordingShaderGlobalWriter.new())
	_rig.set_up()
	_clocks = ClockView.new()
	_sun = DirectionalLight3D.new()


func after_each() -> void:
	super()
	_rig.free_all()
	_sun.free()


func _load(view_far: float, far_far: float) -> void:
	var m: PlaceManifest = PlaceManifest.new()
	m.sun_direction = Vector3.UP
	m.haze = HazeFigures.new()
	m.haze.most = 0.9
	m.view_far = view_far
	m.far_near = 1000.0 if far_far > 0.0 else 0.0
	m.far_far = far_far
	_rig.place.held_manifest = m
	_rig.place.held_suns = [_sun] as Array[DirectionalLight3D]
	_rig.bridge._on_place_loaded(&"fixture")
	_rig.bridge.present(_clocks)


func _end() -> float:
	return _rig.bridge.far_picture().far_form_material().get_shader_parameter(&"haze_end")


func test_the_far_form_material_is_the_plain_far_shader() -> void:
	var material: ShaderMaterial = _rig.bridge.far_picture().far_form_material()
	assert_not_null(material)
	assert_eq(material.shader.resource_path, "res://src/render/shaders/spatial_env_far.gdshader")
	assert_true(material == _rig.bridge.far_picture().far_form_material(), "one material for every far form")


func test_a_place_with_a_far_picture_spreads_the_haze_to_its_far_far() -> void:
	_load(1800.0, 5500.0)
	assert_eq(_end(), 5500.0)


func test_a_place_with_no_far_picture_spreads_it_to_its_view_far() -> void:
	_load(1800.0, 0.0)
	assert_eq(_end(), 1800.0)


func test_a_place_with_neither_baked_takes_the_knobs_view_far() -> void:
	_load(0.0, 0.0)
	assert_eq(_end(), _rig.view_knobs.view_far)
