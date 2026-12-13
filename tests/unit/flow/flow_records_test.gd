## Frame-loop story 006: Game flow's records, token and narrow bases are as ADR-0004's Appendix
## gives them. The three bases are also in `app_narrow_bases_test.gd`.
extends "res://tests/support/test_case.gd"

const ROW_TYPES: Dictionary = {
	"mode_id": TYPE_STRING_NAME, "kind": TYPE_INT, "level": TYPE_INT, "context": TYPE_STRING_NAME,
	"phases": TYPE_ARRAY, "phase_contexts": TYPE_ARRAY, "phase_plates": TYPE_ARRAY,
	"entered_from": TYPE_ARRAY, "pause_menu": TYPE_BOOL, "priority": TYPE_INT,
	"choices": TYPE_ARRAY,
}
const CHANGE_TYPES: Dictionary = {
	"kind": TYPE_INT, "mode_entered": TYPE_STRING_NAME, "mode_left": TYPE_STRING_NAME,
	"closed": TYPE_ARRAY,
}
const TOP_TYPES: Dictionary = {
	"mode_id": TYPE_STRING_NAME, "base_mode_id": TYPE_STRING_NAME, "phase": TYPE_STRING_NAME,
	"context": TYPE_STRING_NAME, "reasons": TYPE_ARRAY, "notice_kind": TYPE_STRING_NAME,
	"choices": TYPE_ARRAY, "plates_wanted": TYPE_BOOL, "message_key": TYPE_STRING_NAME,
}
const ANSWER_TYPES: Dictionary = {"answer": TYPE_INT, "why": TYPE_STRING_NAME}
const TUNING_TYPES: Dictionary = {
	"max_world_step": TYPE_FLOAT, "slow_max_duration": TYPE_FLOAT, "resume_delay": TYPE_FLOAT,
	"max_stack_depth": TYPE_INT, "loading_stall_time": TYPE_FLOAT, "party_down_hold": TYPE_FLOAT,
}


# Name -> Variant.Type of the public script variables of `record`.
func _public_vars(record: Object) -> Dictionary:
	var found: Dictionary = {}
	var script: Script = record.get_script() as Script
	for property: Dictionary in script.get_script_property_list():
		var name: String = property["name"]
		if name.begins_with("_") or not (int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		found[name] = property["type"]
	return found


func _signal_names(script: Script) -> Array[String]:
	var names: Array[String] = []
	for entry: Dictionary in script.get_script_signal_list():
		names.append(String(entry["name"]))
	names.sort()
	return names


func _method_names(script: Script) -> Array[String]:
	var names: Array[String] = []
	for entry: Dictionary in script.get_script_method_list():
		names.append(String(entry["name"]))
	names.sort()
	return names


func test_mode_row_fields_are_the_appendixs() -> void:
	assert_eq(_public_vars(ModeRow.new()), ROW_TYPES)


func test_mode_row_lists_are_typed() -> void:
	var row: ModeRow = FlowFactory.row(&"defeat")

	assert_eq(row.phases.get_typed_builtin(), TYPE_STRING_NAME)
	assert_eq(row.phase_contexts.get_typed_builtin(), TYPE_STRING_NAME)
	assert_eq(row.phase_plates.get_typed_builtin(), TYPE_BOOL)
	assert_eq(row.entered_from.get_typed_builtin(), TYPE_STRING_NAME)
	assert_eq(row.choices.get_typed_builtin(), TYPE_STRING_NAME)


func test_mode_row_defaults_are_empty_lists_and_false() -> void:
	var row: ModeRow = ModeRow.new()

	assert_eq(row.mode_id, &"")
	assert_eq(row.kind, ModeRow.Kind.BASE)
	assert_eq(row.level, ClockView.Level.RUNNING)
	assert_eq(row.phases.size() + row.phase_contexts.size() + row.phase_plates.size(), 0)
	assert_eq(row.entered_from.size() + row.choices.size(), 0)
	assert_false(row.pause_menu)


func test_from_row_builds_a_sealed_row_and_turns_words_into_enums() -> void:
	var row: ModeRow = FlowFactory.row(&"exploring")

	assert_eq(row.mode_id, &"exploring")
	assert_eq(row.kind, ModeRow.Kind.BASE)
	assert_eq(row.level, ClockView.Level.RUNNING)
	assert_eq(row.context, &"exploring")
	assert_true(row.pause_menu)
	assert_eq(row.priority, 100)
	assert_true(row._sealed)
	assert_true(row.entered_from.is_read_only())


func test_from_row_fills_missing_plates_with_false() -> void:
	var values: Dictionary = FlowFactory.row_values(&"defeat")
	values["phase_plates"] = [] as Array[bool]

	var row: ModeRow = ModeRow.from_row(values)

	assert_eq(row.phase_plates, [false, false] as Array[bool])


func test_the_factory_has_rule_11s_values() -> void:
	var defeat: ModeRow = FlowFactory.row(&"defeat")

	assert_eq(defeat.kind, ModeRow.Kind.OVERLAY)
	assert_eq(defeat.level, ClockView.Level.STAGED)
	assert_eq(defeat.phases, [&"watching", &"menu"] as Array[StringName])
	assert_eq(defeat.phase_contexts, [&"watching", &"menu"] as Array[StringName])
	assert_eq(defeat.phase_plates, [true, false] as Array[bool])
	assert_eq(defeat.priority, 90)
	assert_eq(FlowFactory.row(&"notice").priority, 95)
	assert_eq(FlowFactory.row(&"pause").priority, 60)
	assert_eq(FlowFactory.row(&"boot").entered_from, [&"launch"] as Array[StringName])
	assert_eq(FlowFactory.row(&"pause").choices, [&"resume", &"quit"] as Array[StringName])
	assert_eq(FlowFactory.combat_room().size(), 6)
	assert_null(FlowFactory.row(&"nonesuch"))


func test_the_factory_takes_overrides() -> void:
	var row: ModeRow = FlowFactory.row(&"conversation", {"priority": 77, "level": &"staged"})

	assert_eq(row.priority, 77)
	assert_eq(row.level, ClockView.Level.STAGED)


func test_mode_change_fields_and_defaults() -> void:
	var change: ModeChange = ModeChange.new()

	assert_eq(_public_vars(change), CHANGE_TYPES)
	assert_eq(change.kind, ModeChange.Kind.ENTERED)
	assert_eq(change.mode_entered, &"")
	assert_eq(change.closed.size(), 0)
	assert_eq(change.closed.get_typed_builtin(), TYPE_STRING_NAME)
	assert_eq(ModeChange.Kind.keys(), ["ENTERED", "LEFT", "REPLACED", "BASE_REPLACED", "PHASE_CHANGED"])


func test_top_state_fields_and_defaults() -> void:
	var top: TopState = TopState.new()

	assert_eq(_public_vars(top), TOP_TYPES)
	assert_eq(top.mode_id, &"")
	assert_eq(top.reasons.size() + top.choices.size(), 0)
	assert_eq(top.reasons.get_typed_builtin(), TYPE_STRING_NAME)
	assert_false(top.plates_wanted)
	assert_eq(top.message_key, &"")


func test_request_answer_fields_and_defaults() -> void:
	var answer: RequestAnswer = RequestAnswer.new()

	assert_eq(_public_vars(answer), ANSWER_TYPES)
	assert_eq(RequestAnswer.Answer.keys(), ["YES", "NO", "HELD"])
	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_eq(answer.why, &"")


func test_flow_tuning_fields_and_the_gdds_values() -> void:
	var tuning: FlowTuning = FlowFactory.tuning()

	assert_eq(_public_vars(tuning), TUNING_TYPES)
	assert_almost_eq(tuning.max_world_step, 0.10, 0.00001)
	assert_almost_eq(tuning.slow_max_duration, 1.0, 0.00001)
	assert_almost_eq(tuning.resume_delay, 0.0, 0.00001)
	assert_eq(tuning.max_stack_depth, 6)
	assert_almost_eq(tuning.loading_stall_time, 30.0, 0.00001)
	assert_almost_eq(tuning.party_down_hold, 1.5, 0.00001)
	assert_true(tuning._sealed)
	assert_almost_eq(FlowFactory.tuning({"max_world_step": 0.05}).max_world_step, 0.05, 0.00001)


func test_two_askers_with_one_label_are_not_the_same_token() -> void:
	var first: ModeAsker = ModeAsker.new(&"title")
	var second: ModeAsker = ModeAsker.new(&"title")

	assert_eq(first.label(), &"title")
	assert_false(is_same(first, second))
	assert_true(is_same(first, first))


func test_mode_requests_declares_exactly_the_five_signals() -> void:
	var script: Script = RecordingModeRequests.new().get_script().get_base_script() as Script

	assert_eq(_signal_names(script),
			["asker_told", "closing_began", "level_changed", "mode_changed", "top_changed"] as Array[String])
	var args: Dictionary = {}
	for entry: Dictionary in script.get_script_signal_list():
		var list: Array[String] = []
		for arg: Dictionary in entry["args"]:
			list.append("%s:%d:%s" % [arg["name"], arg["type"], arg["class_name"]])
		args[String(entry["name"])] = list
	assert_eq(args["mode_changed"], ["change:24:ModeChange"] as Array[String])
	assert_eq(args["level_changed"], ["level:2:ClockView.Level"] as Array[String])
	assert_eq(args["top_changed"], ["top:24:TopState"] as Array[String])
	assert_eq(args["asker_told"], ["asker:24:ModeAsker", "mode_id:21:", "event:21:"] as Array[String])
	assert_eq(args["closing_began"], [] as Array[String])


func test_the_bases_declare_exactly_the_interface_methods() -> void:
	var requests: Script = RecordingModeRequests.new().get_script().get_base_script() as Script
	var choices: Script = RecordingModeChoices.new().get_script().get_base_script() as Script
	var task_log: Array[String] = []
	var task: Script = RecordingLoadingTask.new(&"t", task_log).get_script().get_base_script() as Script

	assert_eq(_method_names(requests), ["is_announcing", "leave", "next_phase", "request",
			"request_loading", "slow", "swap", "top"] as Array[String])
	assert_eq(_method_names(choices), ["choose"] as Array[String])
	assert_eq(_method_names(task), ["abandon", "begin", "failure_text_key", "run_slice", "task_id"] as Array[String])
	assert_eq(LoadingTask.Status.keys(), ["WORKING", "PROGRESSED", "DONE", "FAILED"])


func test_the_loading_task_fake_logs_and_follows_its_script() -> void:
	var task_log: Array[String] = []
	var statuses: Array[LoadingTask.Status] = [LoadingTask.Status.PROGRESSED, LoadingTask.Status.DONE]
	var task: RecordingLoadingTask = RecordingLoadingTask.new(&"room", task_log, statuses, &"sys.load_failed")
	var clocks: ClockView = ClockView.new()

	task.begin()
	var first: LoadingTask.Status = task.run_slice(clocks)
	var second: LoadingTask.Status = task.run_slice(clocks)
	var third: LoadingTask.Status = task.run_slice(clocks)
	task.abandon()

	assert_eq(first, LoadingTask.Status.PROGRESSED)
	assert_eq(second, LoadingTask.Status.DONE)
	assert_eq(third, LoadingTask.Status.DONE)
	assert_eq(task_log, ["room:begin", "room:run_slice", "room:run_slice", "room:run_slice", "room:abandon"] as Array[String])
	assert_eq(task.task_id(), &"room")
	assert_eq(task.failure_text_key(), &"sys.load_failed")


func test_the_requests_fake_records_and_emits_through_a_base_typed_variable() -> void:
	var fake: RecordingModeRequests = RecordingModeRequests.new()
	var heard: ModeRequests = fake
	var seen: Array[ModeChange] = []
	heard.mode_changed.connect(func(change: ModeChange) -> void: seen.append(change))
	var asker: ModeAsker = ModeAsker.new(&"test")

	var answer: RequestAnswer = heard.request(&"pause", asker)
	fake.mode_changed.emit(ModeChange.new())

	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_eq(fake.calls.size(), 1)
	assert_eq(fake.calls[0][0], "request")
	assert_eq(seen.size(), 1)
