## Input story 012 (TR-input-008; AC-31, AC-44; ADR-0009 Decisions 3, 5): a trigger or a stick
## direction is a button with a press point and a lower release point, in arrival order.
extends "res://tests/support/test_case.gd"

const ROOT: String = "res://assets/data/input/"


func _rig(tuning: InputTuning = null) -> InputRig:
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append(InputDefs.def("step_right", "button", ["exploring"], [], [["pad:left_stick_right"]]))
	return InputRig.new(scene_root, defs, tuning if tuning != null else InputDefs.tuning({"dz_outer": 1.0}), InputOptions.new())


func test_the_trigger_reads_up_down_down_up_with_one_press_and_one_release() -> void:
	var rig: InputRig = _rig()
	var frames: Array = []
	var downs: Array[bool] = []
	for value: float in [0.10, 0.25, 0.20, 0.15]:
		rig.axis(JOY_AXIS_TRIGGER_RIGHT, value)
		frames.append(rig.frame())
		downs.append(rig.system.is_down(&"attack"))

	assert_eq(frames, [[], ["attack:0"], [], ["attack:1"]])
	assert_eq(downs, [false, true, true, false])


func test_a_pull_and_release_inside_one_batch_is_a_press_then_a_release() -> void:
	var rig: InputRig = _rig()
	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.9)
	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.0)

	assert_eq(rig.frame_ordered(), ["attack:0:0", "attack:1:1"])
	assert_false(rig.system.is_down(&"attack"))


func test_a_trigger_crossing_then_a_face_button_keeps_that_order() -> void:
	var rig: InputRig = _rig()
	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.9)
	rig.button(JOY_BUTTON_A, true)

	assert_eq(rig.frame_ordered(), ["attack:0:0", "use:0:1"])


func test_a_face_button_then_a_trigger_crossing_keeps_that_order() -> void:
	var rig: InputRig = _rig()
	rig.button(JOY_BUTTON_A, true)
	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.9)

	assert_eq(rig.frame_ordered(), ["use:0:0", "attack:0:1"])


func test_a_value_between_the_points_leaves_the_button_as_it_was() -> void:
	var rig: InputRig = _rig()
	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.20)
	assert_eq(rig.frame(), [], "0.20 from rest is below the press point")
	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.30)
	rig.frame()
	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.20)
	assert_eq(rig.frame(), [])
	assert_true(rig.system.is_down(&"attack"))


func test_a_stick_direction_bound_to_a_button_uses_the_stick_points() -> void:
	var rig: InputRig = _rig()
	var frames: Array = []
	for value: float in [0.4, 0.6, 0.4, 0.3]:
		rig.axis(JOY_AXIS_LEFT_X, value)
		frames.append(rig.frame())

	assert_eq(frames, [[], ["step_right:0"], [], ["step_right:1"]])


func test_a_stick_direction_the_other_way_does_not_press_it() -> void:
	var rig: InputRig = _rig()
	rig.axis(JOY_AXIS_LEFT_X, -0.9)

	assert_eq(rig.frame(), [])


func test_the_press_point_is_data_so_a_changed_file_moves_it_with_no_code_change() -> void:
	var schemas: Array[Schema] = [SettingsSchema.new(), InputSchema.new()]
	var harness: DataHarness = DataHarness.run({
		"res://assets/data/settings/settings_options.json": DataHarness.rows_text([]),
		"res://assets/data/settings/settings_knobs.json": DataHarness.knobs_text({"write_delay": 0.5, "retry_delay": 5.0}),
		ROOT + "input_actions.json": DataHarness.rows_text(ActionDefs.code_rows()),
		ROOT + "input_knobs.json": DataHarness.knobs_text(InputDefs.knobs_row({"trig_press": 0.60, "trig_release": 0.50})),
		ROOT + "input_options.json": DataHarness.rows_text([]),
	}, schemas)
	var tuning: InputTuning = harness.catalog.knobs(&"input_knobs") as InputTuning
	var rig: InputRig = _rig(tuning)

	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.55)
	assert_eq(rig.frame(), [], "0.55 is up")
	rig.axis(JOY_AXIS_TRIGGER_RIGHT, 0.60)
	assert_eq(rig.frame(), ["attack:0"], "0.60 is down")
