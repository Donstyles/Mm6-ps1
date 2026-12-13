## Period rendering story 039 (ADR-0002 Decision 4, Decision 12 and Key Interfaces "Light layers";
## world-structure story 007 ruling 1): the render bridge makes the place's Sun. `make_sun` returns a
## new DirectionalLight3D each call, not in the tree, with the sun's fixed shadow settings, a cull mask
## of every render layer and the bridge's fixed energy, and hands nothing to the bridge itself. The
## place load with it as the maker is `render_bridge_sun_maker_place_test.gd`.
extends "res://tests/support/test_case.gd"

## Every one of the 20 render layers (ADR-0002 Decision 12: the sun's mask holds every layer).
const ALL_LAYERS: int = (1 << 20) - 1

var _rig: RenderRig
var _made: Array[DirectionalLight3D] = []


func before_each() -> void:
	_rig = RenderRig.new({}, RecordingShaderGlobalWriter.new())
	_rig.set_up()


func after_each() -> void:
	for sun: DirectionalLight3D in _made:
		if is_instance_valid(sun):
			sun.free()
	_made.clear()
	_rig.free_all()
	_rig = null


func test_make_sun_returns_a_new_light_not_in_the_tree() -> void:
	var first: DirectionalLight3D = _rig.bridge.make_sun()
	var second: DirectionalLight3D = _rig.bridge.make_sun()
	_made.append(first)
	_made.append(second)
	assert_not_null(first)
	assert_ne(first, second, "each call makes a new light")
	assert_false(first.is_inside_tree(), "not in the tree")
	assert_null(first.get_parent(), "no parent")


func test_make_sun_sets_the_suns_fixed_shadow_settings() -> void:
	var sun: DirectionalLight3D = _rig.bridge.make_sun()
	_made.append(sun)
	assert_true(sun.shadow_enabled, "shadow on")
	assert_eq(sun.directional_shadow_mode, DirectionalLight3D.SHADOW_ORTHOGONAL, "one split")
	assert_eq(sun.directional_shadow_max_distance, RenderBridge.SUN_SHADOW_REACH, "reach")
	assert_eq(sun.shadow_normal_bias, 0.0, "normal bias")
	assert_eq(sun.light_angular_distance, 0.0, "angular distance")
	assert_eq(sun.shadow_blur, RenderBridge.SUN_SHADOW_BLUR, "blur")


func test_make_sun_cull_mask_holds_every_layer() -> void:
	var sun: DirectionalLight3D = _rig.bridge.make_sun()
	_made.append(sun)
	assert_eq(sun.light_cull_mask, ALL_LAYERS, "layers 1 to 20, held-back ones too")


func test_make_sun_energy_is_the_bridges_and_bakes_no_colour() -> void:
	var sun: DirectionalLight3D = _rig.bridge.make_sun()
	_made.append(sun)
	assert_eq(sun.light_energy, RenderBridge.SUN_ENERGY, "energy")
	assert_eq(sun.light_color, Color(1.0, 1.0, 1.0, 1.0), "white: the sun takes no colour of its own")


func test_make_sun_hands_nothing_to_the_bridge_before_place_loaded() -> void:
	var sun: DirectionalLight3D = _rig.bridge.make_sun()
	_made.append(sun)
	_rig.bridge.present(ClockView.new())
	assert_null(_rig.bridge.applied_shadow_look(), "the bridge takes its sun from place_loaded, not from make_sun")
	assert_eq(_rig.sink.fault_count(), 0, str(_rig.sink.entries))

