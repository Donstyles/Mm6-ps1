## Input story 002 (TR-input-004): Input's data files are checked at load, and bad defaults refuse
## the actions file (ADR-0009 Decision 10).
extends "res://tests/support/test_case.gd"

const ROOT: String = "res://assets/data/input/"


func _knobs(overrides: Dictionary = {}) -> Dictionary:
	var knobs: Dictionary = {
		"dz_outer": 0.95, "curve_exp_move": 1.0, "curve_exp_look": 1.5, "trig_press": 0.25,
		"trig_release": 0.15, "stick_press": 0.5, "stick_release": 0.3, "switch_stick_min": 0.5,
		"switch_mouse_min": 80, "switch_window": 0.25, "nav_repeat_delay": 0.4,
		"nav_repeat_interval": 0.1, "capture_stick_min": 0.7, "capture_timeout": 5.0,
	}
	knobs.merge(overrides, true)
	return knobs


func _load(action_rows: Array, knobs: Dictionary = {}) -> DataHarness:
	var schemas: Array[Schema] = [SettingsSchema.new(), InputSchema.new()]
	return DataHarness.run({
		"res://assets/data/settings/settings_options.json": DataHarness.rows_text([]),
		"res://assets/data/settings/settings_knobs.json": DataHarness.knobs_text({"write_delay": 0.5, "retry_delay": 5.0}),
		ROOT + "input_actions.json": DataHarness.rows_text(action_rows),
		ROOT + "input_knobs.json": DataHarness.knobs_text(_knobs(knobs)),
		ROOT + "input_options.json": DataHarness.rows_text([]),
	}, schemas)


func _stop_count(harness: DataHarness) -> int:
	return harness.report.count_of(ValidationReport.Outcome.STOP)


func test_good_rows_become_sealed_action_defs() -> void:
	var harness: DataHarness = _load(ActionDefs.code_rows({"move": {
		"id": "move", "shape": "pair", "contexts": ["exploring"], "name_key": "action.move.name",
		"essential_keys": true, "essential_pad": true,
		"keys_1": ["key:W", "key:S", "key:A", "key:D"], "keys_2": ["key:Up", "key:Down", "key:Left", "key:Right"],
		"pad_1": ["pad:left_stick"], "pad_2": [],
	}}))
	var defs: Array[ActionDef] = []
	defs.assign(harness.catalog.records(&"input_actions"))

	assert_eq(harness.report.entries().size(), 0, str(harness.report.as_lines()))
	assert_eq(defs.size(), InputSchema.CODE_ACTIONS.size())
	var move: ActionDef = defs[InputSchema.CODE_ACTIONS.find(&"move")]
	assert_eq(move.id, &"move")
	assert_eq(move.shape, ActionDef.Shape.PAIR)
	assert_eq(move.contexts, [&"exploring"] as Array[StringName])
	assert_true(move.essential_keys)
	assert_eq(move.keys_1[0], InputCode.key(KEY_W))
	assert_eq(move.keys_2.size(), 4)
	assert_eq(move.pad_1, [InputCode.pad_stick(0)] as Array[int])
	assert_eq(move.name_key, &"action.move.name")


func test_the_knobs_become_a_sealed_input_tuning() -> void:
	var harness: DataHarness = _load(ActionDefs.code_rows())
	var tuning: InputTuning = harness.catalog.knobs(&"input_knobs") as InputTuning

	assert_almost_eq(tuning.trig_press, 0.25, 0.0001)
	assert_almost_eq(tuning.capture_timeout, 5.0, 0.0001)
	assert_eq(tuning.switch_mouse_min, 80.0)


func test_trig_release_is_held_to_press_minus_point_oh_five_with_one_clamped() -> void:
	var harness: DataHarness = _load(ActionDefs.code_rows(), {"trig_press": 0.25, "trig_release": 0.30})
	var tuning: InputTuning = harness.catalog.knobs(&"input_knobs") as InputTuning

	assert_almost_eq(tuning.trig_release, 0.20, 0.0001)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.CLAMPED), 1)
	assert_eq(harness.report.entries().size(), 1, str(harness.report.as_lines()))


func test_stick_release_is_held_the_same_way() -> void:
	var harness: DataHarness = _load(ActionDefs.code_rows(), {"stick_press": 0.5, "stick_release": 0.5})
	var tuning: InputTuning = harness.catalog.knobs(&"input_knobs") as InputTuning

	assert_almost_eq(tuning.stick_release, 0.45, 0.0001)


func test_a_knob_outside_its_safe_range_is_clamped() -> void:
	var harness: DataHarness = _load(ActionDefs.code_rows(), {"dz_outer": 2.0})
	var tuning: InputTuning = harness.catalog.knobs(&"input_knobs") as InputTuning

	assert_almost_eq(tuning.dz_outer, 1.0, 0.0001)
	assert_eq(harness.report.count_of(ValidationReport.Outcome.CLAMPED), 1)


func test_a_slot_that_does_not_fit_the_shape_refuses_the_row() -> void:
	var two_keys: Dictionary = ActionDefs.row("attack", "key:Q")
	two_keys["keys_1"] = ["key:Q", "key:R"]
	var pad_in_keys: Dictionary = ActionDefs.row("use", "pad:a")
	var harness: DataHarness = _load(ActionDefs.code_rows({"attack": two_keys, "use": pad_in_keys}))

	assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 2, str(harness.report.as_lines()))


func test_a_stick_in_a_button_slot_refuses_the_row() -> void:
	var harness: DataHarness = _load(ActionDefs.code_rows({"use": ActionDefs.row("use", "", "pad:left_stick")}))

	assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 1, str(harness.report.as_lines()))


func test_two_actions_sharing_a_context_with_the_same_default_stop_boot() -> void:
	var harness: DataHarness = _load(ActionDefs.code_rows({"use": ActionDefs.row("use", "key:Q"), "attack": ActionDefs.row("attack", "key:Q")}))

	assert_eq(_stop_count(harness), 1, str(harness.report.as_lines()))


func test_the_same_default_in_different_contexts_is_allowed() -> void:
	var menu_row: Dictionary = ActionDefs.row("confirm", "key:Q")
	menu_row["contexts"] = ["menu"]
	var harness: DataHarness = _load(ActionDefs.code_rows({"use": ActionDefs.row("use", "key:Q"), "confirm": menu_row}))

	assert_eq(_stop_count(harness), 0, str(harness.report.as_lines()))


func test_an_essential_action_with_no_default_on_a_device_stops_boot() -> void:
	var bare: Dictionary = ActionDefs.row("attack", "key:Q")
	bare["essential_pad"] = true
	var harness: DataHarness = _load(ActionDefs.code_rows({"attack": bare}))

	assert_eq(_stop_count(harness), 1, str(harness.report.as_lines()))


func test_a_reserved_input_in_a_slot_stops_boot() -> void:
	var system: Dictionary = ActionDefs.row("open_system_menu")
	system["reserved_keys"] = ["key:Escape"]
	var thief: Dictionary = ActionDefs.row("use", "key:Escape")
	var harness: DataHarness = _load(ActionDefs.code_rows({"open_system_menu": system, "use": thief}))

	assert_true(_stop_count(harness) >= 1, str(harness.report.as_lines()))


func test_an_action_named_in_code_but_missing_stops_boot() -> void:
	var rows: Array = ActionDefs.code_rows()
	rows.pop_back()
	var harness: DataHarness = _load(rows)

	assert_eq(_stop_count(harness), 1, str(harness.report.as_lines()))
