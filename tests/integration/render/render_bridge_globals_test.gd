## Period rendering story 005: `RenderBridge.setup` adds every global shader value ADR-0002 names,
## with its type, before any world shader loads (Key Interfaces; Decisions 7 and 9; lead ruling 6:
## before any place, no haze and `shadow_keep` 1); `teardown()` removes them, so a second bridge
## in the same process (Boot's "Try again") adds them again with no engine error, and the first
## leaves nothing behind. Values are read from a recording writer (the headless renderer keeps
## names and types, not values: probed on 4.7.2); names and types from the engine itself; the
## compile-and-draw part runs in a windowed child under `xvfb-run` (headless draws nothing).
extends "res://tests/support/test_case.gd"

const _PROBE: String = "res://tests/integration/render/render_bridge_draw_probe.tscn"
## Every global ADR-0002 names, with the type it is added with (Key Interfaces: the haze figures
## as the look test's `env_haze` declares them, `shadow_keep`, the patch and skirt values, the
## three clocks; story 021: the sun flecks' pattern and the way to the sun they are read across).
const GLOBALS: Dictionary = {
	&"haze_reach": RenderingServer.GLOBAL_VAR_TYPE_FLOAT,
	&"haze_curve": RenderingServer.GLOBAL_VAR_TYPE_FLOAT,
	&"haze_most": RenderingServer.GLOBAL_VAR_TYPE_FLOAT,
	&"haze_end": RenderingServer.GLOBAL_VAR_TYPE_FLOAT,
	&"haze_tone_span": RenderingServer.GLOBAL_VAR_TYPE_VEC2,
	&"haze_near_rgb": RenderingServer.GLOBAL_VAR_TYPE_VEC3,
	&"haze_far_rgb": RenderingServer.GLOBAL_VAR_TYPE_VEC3,
	&"shadow_keep": RenderingServer.GLOBAL_VAR_TYPE_VEC3,
	&"mover_feet": RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D,
	&"mover_count": RenderingServer.GLOBAL_VAR_TYPE_INT,
	&"patch_on": RenderingServer.GLOBAL_VAR_TYPE_FLOAT,
	&"skirt_on": RenderingServer.GLOBAL_VAR_TYPE_FLOAT,
	&"patch_reach_h": RenderingServer.GLOBAL_VAR_TYPE_FLOAT,
	&"world_time": RenderingServer.GLOBAL_VAR_TYPE_FLOAT,
	&"stage_time": RenderingServer.GLOBAL_VAR_TYPE_FLOAT,
	&"interface_time": RenderingServer.GLOBAL_VAR_TYPE_FLOAT,
	&"dapple_pattern": RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D,
	&"sun_toward": RenderingServer.GLOBAL_VAR_TYPE_VEC3,
}

var _rigs: Array[RenderRig] = []


func after_each() -> void:
	super()
	for rig: RenderRig in _rigs:
		rig.free_all()
	_rigs.clear()


func _rig(overrides: Dictionary, globals: ShaderGlobalWriter) -> RenderRig:
	var rig: RenderRig = RenderRig.new(overrides, globals)
	_rigs.append(rig)
	return rig


func _engine_list() -> Array[StringName]:
	var names: Array[StringName] = []
	names.assign(RenderingServer.global_shader_parameter_get_list())
	return names


func test_setup_adds_every_global_with_its_type() -> void:
	# Arrange
	var globals: RecordingShaderGlobalWriter = RecordingShaderGlobalWriter.new()
	var rig: RenderRig = _rig({}, globals)
	# Act
	rig.set_up()
	# Assert
	assert_eq(globals.added.size(), GLOBALS.size(), str(globals.added.keys()))
	for global_name: StringName in GLOBALS:
		assert_eq(globals.type_added(global_name), GLOBALS[global_name], String(global_name))
	assert_eq(rig.sink.fault_count(), 0, str(rig.sink.entries))


func test_with_both_switches_on_the_patch_and_skirt_values_are_set() -> void:
	# Arrange
	var globals: RecordingShaderGlobalWriter = RecordingShaderGlobalWriter.new()
	var rig: RenderRig = _rig({"shade_patch": true, "shadow_skirt": true}, globals)
	# Act
	var bridge: RenderBridge = rig.set_up()
	# Assert
	assert_eq(globals.value_added(&"patch_on"), 1.0)
	assert_eq(globals.value_added(&"skirt_on"), 1.0)
	assert_eq(globals.value_added(&"patch_reach_h"), rig.knobs.patch_reach_h)
	assert_eq(globals.value_added(&"patch_reach_h"), 0.5)
	assert_eq(globals.value_added(&"mover_count"), 0, "no mover is written before Figures' first frame")
	assert_not_null(bridge.mover_feet())
	if bridge.mover_feet() != null:
		assert_true(globals.value_added(&"mover_feet") == bridge.mover_feet().texture(),
				"mover_feet is the bridge's MoverFeet texture")


func test_before_any_place_there_is_no_haze_and_shadow_keep_is_1() -> void:
	# Arrange
	var globals: RecordingShaderGlobalWriter = RecordingShaderGlobalWriter.new()
	# Act
	_rig({}, globals).set_up()
	# Assert
	assert_eq(globals.value_added(&"haze_most"), 0.0)
	assert_eq(globals.value_added(&"haze_end"), 0.0, "story 035: no climb until a place is held")
	assert_eq(globals.value_added(&"shadow_keep"), Vector3.ONE)
	for clock: StringName in [&"world_time", &"stage_time", &"interface_time"]:
		assert_eq(globals.value_added(clock), 0.0, String(clock))


func test_the_flecks_pattern_is_the_fixed_one_and_the_sun_is_overhead_before_one_is_handed() -> void:
	# Arrange
	var globals: RecordingShaderGlobalWriter = RecordingShaderGlobalWriter.new()
	var rig: RenderRig = _rig({}, globals)
	# Act
	rig.set_up()
	# Assert
	var pattern: Variant = globals.value_added(&"dapple_pattern")
	assert_true(pattern is ImageTexture, "the pattern is a texture the bridge built: %s" % pattern)
	if pattern is ImageTexture:
		assert_eq((pattern as ImageTexture).get_size(), Vector2(DapplePattern.SIDE, DapplePattern.SIDE))
	assert_eq(globals.value_added(&"sun_toward"), Vector3.UP)


func test_present_after_hand_sun_writes_the_way_to_the_sun() -> void:
	# Arrange: a sun 45 degrees down, travelling along +x, so the way to it is up and along -x.
	var globals: RecordingShaderGlobalWriter = RecordingShaderGlobalWriter.new()
	var rig: RenderRig = _rig({}, globals)
	rig.set_up()
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45.0, -90.0, 0.0)
	# Act
	rig.bridge.hand_sun(sun)
	rig.bridge.present(ClockView.new())
	# Assert
	var written: Array[Vector3] = globals.vec3_values_of(&"sun_toward")
	assert_eq(written.size(), 1, str(written))
	if written.size() == 1:
		var toward: Vector3 = written[0]
		var expected: Vector3 = Vector3(-1.0, 1.0, 0.0).normalized()
		assert_almost_eq(toward.distance_to(expected), 0.0, 0.0001, "%s against %s" % [toward, expected])
	# A present with no new sun writes nothing more.
	rig.bridge.present(ClockView.new())
	assert_eq(globals.vec3_values_of(&"sun_toward").size(), 1)
	sun.free()


func test_with_both_switches_off_patch_on_skirt_on_and_mover_count_are_0() -> void:
	# Arrange
	var globals: RecordingShaderGlobalWriter = RecordingShaderGlobalWriter.new()
	var rig: RenderRig = _rig({"shade_patch": false, "shadow_skirt": false}, globals)
	# Act
	rig.set_up()
	# Assert
	assert_eq(globals.value_added(&"patch_on"), 0.0)
	assert_eq(globals.value_added(&"skirt_on"), 0.0)
	assert_eq(globals.value_added(&"mover_count"), 0)


func test_the_engine_holds_every_global_with_its_type_after_setup_and_none_after_teardown() -> void:
	# Arrange
	var rig: RenderRig = _rig({}, null)
	# Act
	rig.set_up()
	# Assert
	var listed: Array[StringName] = _engine_list()
	for global_name: StringName in GLOBALS:
		assert_true(listed.has(global_name), "%s added: %s" % [global_name, listed])
		if listed.has(global_name):
			assert_eq(int(RenderingServer.global_shader_parameter_get_type(global_name)), GLOBALS[global_name], String(global_name))
	rig.bridge.teardown()
	listed = _engine_list()
	for global_name: StringName in GLOBALS:
		assert_false(listed.has(global_name), "%s removed by teardown" % global_name)
	rig.bridge.free()
	rig.bridge = null


func test_a_second_bridge_after_teardown_adds_again_and_the_first_leaves_nothing() -> void:
	# Arrange: the first bridge, set up with the engine's own writer, and weak references to it,
	# its MoverFeet and the texture behind the global.
	var first: RenderRig = RenderRig.new({}, null)
	first.set_up()
	var bridge_ref: WeakRef = weakref(first.bridge)
	var feet_ref: WeakRef = weakref(first.bridge.mover_feet())
	var texture_ref: WeakRef = weakref(first.bridge.mover_feet().texture())
	var pattern_ref: WeakRef = weakref(RenderingServer.global_shader_parameter_get(&"dapple_pattern"))
	# Act: Boot's "Try again": teardown, free, a second bridge set up in the same process.
	first.free_all()
	first = null
	var second: RenderRig = _rig({}, null)
	second.set_up()
	# Assert: no engine error (run.sh fails the run on any), every global there again.
	var listed: Array[StringName] = _engine_list()
	for global_name: StringName in GLOBALS:
		assert_true(listed.has(global_name), "%s added again" % global_name)
	assert_null(bridge_ref.get_ref(), "the first bridge is gone")
	assert_null(feet_ref.get_ref(), "the first bridge's MoverFeet is gone")
	assert_null(texture_ref.get_ref(), "the first bridge's mover_feet texture is gone")
	assert_null(pattern_ref.get_ref(), "the first bridge's flecks pattern is gone")
	assert_eq(second.sink.fault_count(), 0, str(second.sink.entries))


func test_setup_twice_on_one_bridge_is_one_fault_and_adds_nothing_more() -> void:
	# Arrange
	var globals: RecordingShaderGlobalWriter = RecordingShaderGlobalWriter.new()
	var rig: RenderRig = _rig({}, globals)
	rig.set_up()
	# Act
	rig.bridge.setup(rig.knobs, rig.view, rig.view_knobs, rig.place, rig.viewport, rig.picture,
			rig.fx_lights_max, rig.logger)
	# Assert
	assert_eq(globals.add_order.size(), GLOBALS.size())
	assert_eq(rig.sink.fault_count(), 1)


func test_a_shader_declaring_every_global_compiles_and_draws_windowed() -> void:
	# Arrange: the child sets up a bridge, loads the shader after setup and draws it, frees it,
	# tears down, sets up a second bridge (both switches off) and draws a new material. Under
	# Compatibility a global the shader uses but nobody added draws as 0 with only a warning
	# (measured on 4.7.2), so any "Shader uses global parameter" line fails the test.
	# Act
	var result: Dictionary = ProbeRun.run_windowed(_PROBE)
	# Assert
	var lines: Array[String] = result["lines"]
	var report: String = "\n".join(lines)
	assert_eq(result["code"], 0, report)
	assert_true(lines.has("PROBE set up first"), report)
	assert_true(lines.has("PROBE set up second"), report)
	# patch_on 1, skirt_on 1, patch_reach_h 0.5 (128 in 255), times shadow_keep 1, plus no haze,
	# no mover and an empty mover_feet texel: every global was read with the bridge's values.
	assert_true(lines.has("PROBE drew first 255 255 128"), report)
	# The second bridge's values: both switches off.
	assert_true(lines.has("PROBE drew second 0 0 128"), report)
	for line: String in lines:
		assert_false(line.contains("ERROR"), "engine error in the windowed run: " + line)
		assert_false(line.contains("leaked") or line.contains("still in use at exit"), line)
		assert_false(line.contains("Shader uses global parameter"), "a global the shader uses was not added: " + line)
