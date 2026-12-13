## Input story 006 (TR-input-019; AC-36 third clause): saved binding rows are checked and applied
## at construction; a bad row is dropped alone and the rest kept (ADR-0009 Decision 11).
extends "res://tests/support/test_case.gd"

var _sink: RecordingLogSink


func _build(rows: Array[Dictionary]) -> InputSystem:
	_sink = RecordingLogSink.new()
	var reader: InputReader = InputReader.new()
	reader.setup(Log.new(_sink))
	scene_root.add_child(reader)
	return InputSystem.new(InputDefs.defaults(), null, InputOptions.new(), rows, reader, FakeInputHost.new(), Log.new(_sink))


func _row(action: String, device: String, slot: Variant, inputs: Array) -> Dictionary:
	return {"action": action, "device": device, "slot": slot, "inputs": inputs}


func _warns() -> int:
	var count: int = 0
	for entry: Array in _sink.entries:
		if entry[0] == Log.Level.WARN:
			count += 1
	return count


func _slot(system: InputSystem, action: StringName, device: InputCode.DeviceKind) -> Array[int]:
	var out: Array[int] = []
	system.bound_inputs(action, device, out)
	return out


func test_a_good_change_is_in_force_and_saved_back() -> void:
	var system: InputSystem = _build([_row("hero_pick_1", "keys", 1, ["key:F"])] as Array[Dictionary])

	assert_eq(_slot(system, &"hero_pick_1", InputCode.DeviceKind.KEYS_MOUSE), [InputCode.key(KEY_F)] as Array[int])
	var out: Array[Dictionary] = []
	system.saved_bindings(out)
	assert_eq(out, [_row("hero_pick_1", "keys", 1, ["key:F"])] as Array[Dictionary])
	assert_eq(_warns(), 0)
	assert_false(system.notice_owed())


func test_each_bad_row_is_dropped_alone_with_one_log_line_and_keeps_its_default() -> void:
	var rows: Array[Dictionary] = [
		_row("hero_pick_1", "keys", 1, ["key:F"]),
		_row("ghost", "keys", 1, ["key:G"]),
		_row("use", "keys", 1, ["key:Nope"]),
		_row("use", "keys", 3, ["key:H"]),
		_row("attack", "keys", 1, []),
		_row("use", "mouse", 1, ["key:H"]),
		_row("use", "keys", 2, ["key:Escape"]),
		_row("use", "keys", 2, ["pad:a"]),
	]

	var system: InputSystem = _build(rows)

	assert_eq(_warns(), 7)
	assert_eq(_slot(system, &"hero_pick_1", InputCode.DeviceKind.KEYS_MOUSE), [InputCode.key(KEY_F)] as Array[int])
	assert_eq(_slot(system, &"use", InputCode.DeviceKind.KEYS_MOUSE), [InputCode.key(KEY_E)] as Array[int])
	assert_eq(_slot(system, &"attack", InputCode.DeviceKind.KEYS_MOUSE), [InputCode.mouse_button(MOUSE_BUTTON_LEFT)] as Array[int])
	var out: Array[Dictionary] = []
	system.saved_bindings(out)
	assert_eq(out.size(), 1)


func test_a_new_action_whose_default_was_given_away_is_left_unbound_and_marked() -> void:
	# open_map (new, not essential) defaults to M; the player gave M to use's second slot.
	var system: InputSystem = _build([_row("use", "keys", 2, ["key:M"])] as Array[Dictionary])

	assert_eq(_slot(system, &"use", InputCode.DeviceKind.KEYS_MOUSE), [InputCode.key(KEY_E), InputCode.key(KEY_M)] as Array[int])
	assert_eq(_slot(system, &"open_map", InputCode.DeviceKind.KEYS_MOUSE), [] as Array[int])
	assert_eq(system.marked_actions(), [&"open_map"] as Array[StringName])
	assert_true(system.notice_owed())
	var out: Array[Dictionary] = []
	system.saved_bindings(out)
	assert_eq(out.size(), 2)
	assert_eq(_warns(), 0)


func test_an_essential_new_action_keeps_its_default_and_the_other_loses_the_input() -> void:
	# use is essential and defaults to E; the player gave E to open_map's slot 2.
	var system: InputSystem = _build([_row("open_map", "keys", 2, ["key:E"])] as Array[Dictionary])

	assert_eq(_slot(system, &"use", InputCode.DeviceKind.KEYS_MOUSE), [InputCode.key(KEY_E)] as Array[int])
	assert_eq(_slot(system, &"open_map", InputCode.DeviceKind.KEYS_MOUSE), [InputCode.key(KEY_M)] as Array[int])
	assert_eq(system.marked_actions(), [&"open_map"] as Array[StringName])
	assert_true(system.notice_owed())


func test_a_swap_saved_as_two_rows_is_kept_whatever_the_row_order() -> void:
	var rows: Array[Dictionary] = [_row("quick_spell", "keys", 1, ["mouse:left"]), _row("attack", "keys", 1, ["mouse:right"])]

	var system: InputSystem = _build(rows)

	assert_eq(_warns(), 0)
	assert_eq(_slot(system, &"attack", InputCode.DeviceKind.KEYS_MOUSE), [InputCode.mouse_button(MOUSE_BUTTON_RIGHT)] as Array[int])
	assert_eq(_slot(system, &"quick_spell", InputCode.DeviceKind.KEYS_MOUSE), [InputCode.mouse_button(MOUSE_BUTTON_LEFT)] as Array[int])


func test_two_rows_giving_one_input_to_two_actions_keep_the_first() -> void:
	var rows: Array[Dictionary] = [_row("hero_pick_1", "keys", 1, ["key:F"]), _row("use", "keys", 2, ["key:F"])]

	var system: InputSystem = _build(rows)

	assert_eq(_warns(), 1)
	assert_eq(_slot(system, &"hero_pick_1", InputCode.DeviceKind.KEYS_MOUSE), [InputCode.key(KEY_F)] as Array[int])
	assert_eq(_slot(system, &"use", InputCode.DeviceKind.KEYS_MOUSE), [InputCode.key(KEY_E)] as Array[int])


func test_saved_bindings_spec_refuses_the_rows_the_spec_names() -> void:
	var spec: FileSpec = InputSchema.saved_bindings_spec(InputDefs.defaults(), 1)
	var schema: Schema = Schema.new(&"input")
	schema.table_file(spec.file_id, spec.version, false, spec.rows, spec.record_maker)
	var rows: Array = [
		_row("hero_pick_1", "keys", 1, ["key:F"]),
		_row("ghost", "keys", 1, ["key:G"]),
		_row("use", "keys", 1, ["key:Nope"]),
		_row("use", "keys", 3, ["key:H"]),
		_row("use", "mouse", 1, ["key:H"]),
		_row("use", "keys", 2, ["key:A", "key:B"]),
	]
	var harness: DataHarness = DataHarness.run({
		"res://assets/data/input/input_bindings.json": DataHarness.rows_text(rows),
	}, [schema] as Array[Schema])

	assert_eq(harness.catalog.records(&"input_bindings").size(), 1, str(harness.report.as_lines()))
	assert_eq(harness.report.count_of(ValidationReport.Outcome.REFUSED), 5, str(harness.report.as_lines()))


func test_options_are_read_from_a_view_and_set_options_only_stores() -> void:
	var defs: Array[OptionDef] = []
	var view: FixedOptions = FixedOptions.new(defs)
	view.put(&"input.dz_inner_left", 0.2)
	view.put(&"input.look_sens_stick", 2.0)
	view.put(&"input.invert_y_mouse", true)
	view.put(&"input.vibration_enabled", false)
	view.put(&"input.vibration_strength", 0.5)
	view.put(&"input.dz_inner_right", 0.1)
	view.put(&"input.look_sens_mouse", 1.5)
	view.put(&"input.invert_x_mouse", false)
	view.put(&"input.invert_x_stick", true)
	view.put(&"input.invert_y_stick", false)
	view.put(&"input.toggles", [&"walk_slowly"])

	var options: InputOptions = InputOptions.from_options(view)

	assert_eq(options.dz_inner_left, 0.2)
	assert_eq(options.look_sens_stick, 2.0)
	assert_true(options.invert_y_mouse)
	assert_false(options.vibration_enabled)
	assert_eq(options.toggles, [&"walk_slowly"] as Array[StringName])
