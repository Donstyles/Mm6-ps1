## Period rendering story 016 (ADR-0002 Decision 11 and Key Interfaces): the bridge sets the sun it is
## handed from `shadow_look` in its `present`: look C a 2048 map with the soft filter high, D 1024 low,
## E 1024 high; the sun's own fixed settings are the same for all (shadow on, one orthogonal split,
## reach 40 m, normal bias 0, angular distance 0, blur 1). Nothing is set before `present`. The map
## size and the filter are applied through `RenderingServer` (which has no getter), so the look the
## bridge applied is read from `applied_shadow_look()`; the picture suite measures what they draw.
extends "res://tests/support/test_case.gd"

var _rig: RenderRig
var _sun: DirectionalLight3D
var _clocks: ClockView


func before_each() -> void:
	_sun = DirectionalLight3D.new()
	_sun.shadow_enabled = false
	_sun.shadow_normal_bias = 2.0
	_sun.light_angular_distance = 0.5
	_clocks = ClockView.new()


func after_each() -> void:
	super()
	if _rig != null:
		_rig.free_all()
		_rig = null
	_sun.free()


func _bridge_for(look: String) -> RenderBridge:
	_rig = RenderRig.new({"shadow_look": look}, RecordingShaderGlobalWriter.new())
	return _rig.set_up()


func _assert_fixed_sun_settings() -> void:
	assert_true(_sun.shadow_enabled, "shadow on")
	assert_eq(_sun.directional_shadow_mode, DirectionalLight3D.SHADOW_ORTHOGONAL, "one split")
	assert_eq(_sun.directional_shadow_max_distance, 40.0, "reach 40 m")
	assert_eq(_sun.shadow_normal_bias, 0.0, "normal bias 0")
	assert_eq(_sun.light_angular_distance, 0.0, "angular distance 0")
	assert_eq(_sun.shadow_blur, 1.0, "blur 1")


func test_look_c_sets_a_2048_map_with_the_soft_filter_high_and_the_suns_fixed_settings() -> void:
	var bridge: RenderBridge = _bridge_for("c")
	bridge.hand_sun(_sun)
	bridge.present(_clocks)
	assert_eq(bridge.applied_shadow_look().map_size, 2048)
	assert_eq(bridge.applied_shadow_look().filter, &"soft_high")
	_assert_fixed_sun_settings()


func test_look_d_is_a_1024_map_with_the_filter_low() -> void:
	var bridge: RenderBridge = _bridge_for("d")
	bridge.hand_sun(_sun)
	bridge.present(_clocks)
	assert_eq(bridge.applied_shadow_look().map_size, 1024)
	assert_eq(bridge.applied_shadow_look().filter, &"soft_low")
	_assert_fixed_sun_settings()


func test_look_e_is_a_1024_map_with_the_filter_high() -> void:
	var bridge: RenderBridge = _bridge_for("e")
	bridge.hand_sun(_sun)
	bridge.present(_clocks)
	assert_eq(bridge.applied_shadow_look().map_size, 1024)
	assert_eq(bridge.applied_shadow_look().filter, &"soft_high")
	_assert_fixed_sun_settings()


func test_handing_a_sun_changes_nothing_until_present() -> void:
	var bridge: RenderBridge = _bridge_for("c")
	bridge.hand_sun(_sun)
	assert_false(_sun.shadow_enabled)
	assert_eq(_sun.shadow_normal_bias, 2.0)
	assert_eq(bridge.applied_shadow_look(), null)
	bridge.present(_clocks)
	assert_true(_sun.shadow_enabled)


func test_a_sun_is_applied_once_not_again_every_present() -> void:
	var bridge: RenderBridge = _bridge_for("c")
	bridge.hand_sun(_sun)
	bridge.present(_clocks)
	_sun.shadow_blur = 0.25
	bridge.present(_clocks)
	assert_eq(_sun.shadow_blur, 0.25, "present left a sun it had set alone")


func test_present_with_no_sun_handed_applies_no_look() -> void:
	var bridge: RenderBridge = _bridge_for("c")
	bridge.present(_clocks)
	assert_eq(bridge.applied_shadow_look(), null)
