## Input story 009 (TR-input-003; AC-03, AC-20; ADR-0009 Decision 6, Validation 4): the live
## context follows Game flow's top at the next input step, and a held action is cancelled and
## waits on a change (rule 17).
##
## The right trigger is `attack` in Exploring and `shown_hero_next` in Menu (story 012's pulls).
## Key E stands in elsewhere. Open here: the `navigate` half of the W clause (story 016) and AC-46
## (story 023's `set_slot`).
extends "res://tests/support/test_case.gd"

var _reader: InputReader
var _system: InputSystem
var _view: ClockView
var _writer: ClockWriter
var _context_signals: Array[StringName] = []


func before_each() -> void:
	_reader = InputReader.new()
	var logger: Log = Log.new(RecordingLogSink.new())
	_reader.setup(logger)
	scene_root.add_child(_reader)
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append(InputDefs.def("tab_next", "button", ["menu"], [["key:E"]], [["pad:right_shoulder"]]))
	defs.append(InputDefs.def("shown_hero_next", "button", ["menu"], [["key:C"]], [["pad:trigger_right"]]))
	defs.append_array(InputDefs.move_and_look())
	defs.append(InputDefs.navigate())
	_system = InputSystem.new(defs, InputDefs.tuning(),  InputOptions.new(), [] as Array[Dictionary], _reader, FakeInputHost.new(), logger)
	_system.context_changed.connect(_on_context_changed)
	var made: Array = InputDefs.clocks()
	_view = made[0]
	_writer = made[1]


func _on_context_changed(context: StringName) -> void:
	_context_signals.append(context)


# One frame; answers its events as "action:kind" at once, since the system reuses event records.
func _frame() -> Array:
	_writer.write(0.0, 0.0, 0.25, 1.0, ClockView.Level.RUNNING, true)
	_system.read_input(_view)
	var out: Array[ActionEvent] = []
	_system.events(out)
	var names: Array = []
	for event: ActionEvent in out:
		names.append("%s:%d" % [event.action, event.kind])
	return names


func _top(context: StringName) -> void:
	var top: TopState = TopState.new()
	top.context = context
	_system._on_top_changed(top)


func _key(code: Key, pressed: bool) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	return event


func test_the_context_changes_at_the_next_input_step_and_not_at_the_announcement() -> void:
	_top(&"menu")

	assert_eq(_system.live_context(), &"exploring")
	assert_eq(_context_signals.size(), 0)
	_frame()
	assert_eq(_system.live_context(), &"menu")
	assert_eq(_context_signals, [&"menu"] as Array[StringName])
	_frame()
	assert_eq(_context_signals.size(), 1, "no second signal while the context holds")


func test_the_same_context_announced_again_cancels_nothing() -> void:
	_reader.push_event(_key(KEY_E, true))
	_frame()
	_top(&"exploring")

	assert_eq(_frame(), [])
	assert_true(_system.is_down(&"use"))
	assert_eq(_context_signals.size(), 0)


func test_a_held_action_is_cancelled_first_when_the_context_changes() -> void:
	_reader.push_event(_key(KEY_E, true))
	_frame()
	_top(&"menu")

	var names: Array = _frame()

	assert_eq(names, ["use:2"], "CANCELLED once, first")
	assert_false(_system.is_down(&"use"))
	assert_eq(_system.pressed_at(&"use"), -1.0)


func test_the_held_input_fires_the_menu_action_only_after_it_is_let_go_and_pressed_again() -> void:
	_reader.push_event(_key(KEY_E, true))
	_frame()
	_top(&"menu")
	_frame()
	assert_false(_system.is_down(&"tab_next"))
	_frame()
	_reader.push_event(_key(KEY_E, false))
	var let_go: Array = _frame()
	_reader.push_event(_key(KEY_E, true))
	var pulled: Array = _frame()

	assert_eq(let_go, [], "a Waiting input's release is no release of anything")
	assert_eq(pulled, ["tab_next:0"])
	assert_true(_system.is_down(&"tab_next"))


func test_a_fresh_press_in_menu_fires_the_menu_action_once_and_no_exploring_action() -> void:
	_top(&"menu")
	_frame()
	_reader.push_event(_key(KEY_E, true))

	assert_eq(_frame(), ["tab_next:0"])
	assert_eq(_frame(), [])


func test_a_key_held_through_the_change_fires_nothing_bound_to_it_in_the_new_context() -> void:
	_reader.push_event(_key(KEY_C, true))  # bound to nothing in Exploring
	_frame()
	_top(&"menu")

	assert_eq(_frame(), [])
	assert_false(_system.is_down(&"shown_hero_next"))


func test_a_menu_action_held_back_into_exploring_is_cancelled_and_waits_there_too() -> void:
	_top(&"menu")
	_frame()
	_reader.push_event(_key(KEY_E, true))
	_frame()
	_top(&"exploring")

	assert_eq(_frame(), ["tab_next:2"])
	assert_false(_system.is_down(&"use"), "E is held, Waiting, so `use` does not fire")
	_reader.push_event(_key(KEY_E, false))
	_frame()
	_reader.push_event(_key(KEY_E, true))
	assert_eq(_frame(), ["use:0"])


func test_two_actions_held_are_both_cancelled_in_one_step() -> void:
	_reader.push_event(_key(KEY_E, true))
	var mouse: InputEventMouseButton = InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	_reader.push_event(mouse)
	_frame()
	_top(&"menu")

	var names: Array = _frame()

	assert_eq(names.size(), 2)
	assert_true(names.has("use:2") and names.has("attack:2"))


func _axis(value: float) -> InputEventJoypadMotion:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_TRIGGER_RIGHT
	event.axis_value = value
	return event


func test_a_trigger_held_into_menu_cancels_attack_once_and_fires_the_menu_action_only_after_a_new_pull() -> void:
	_reader.push_event(_axis(0.9))
	assert_eq(_frame(), ["attack:0"])
	_top(&"menu")
	assert_eq(_frame(), ["attack:2"], "CANCELLED once, first")
	assert_eq(_frame(), [])
	_reader.push_event(_axis(0.95))
	assert_eq(_frame(), [], "still held, so no shown_hero_next")
	_reader.push_event(_axis(0.0))
	assert_eq(_frame(), [], "the let-go of a Waiting input is no event")
	_reader.push_event(_axis(0.9))
	assert_eq(_frame(), ["shown_hero_next:0"])
	assert_eq(_frame(), [])


func test_a_fresh_full_pull_in_menu_fires_the_menu_action_once_and_no_attack() -> void:
	_top(&"menu")
	_frame()
	_reader.push_event(_axis(1.0))

	assert_eq(_frame(), ["shown_hero_next:0"])
	assert_eq(_frame(), [])


func test_w_held_into_menu_fires_no_navigate_until_it_is_let_go_and_pressed_again() -> void:
	_reader.push_event(_key(KEY_W, true))
	_frame()
	_top(&"menu")
	assert_eq(_frame(), [], "W is Waiting: no navigate")
	assert_eq(_frame(), [], "and it does not repeat")
	_reader.push_event(_key(KEY_W, false))
	assert_eq(_frame(), [], "letting it go is no event")
	_reader.push_event(_key(KEY_W, true))
	assert_eq(_frame(), ["navigate:0"], "a fresh press navigates")


func test_w_held_across_menu_and_back_moves_at_once_because_move_reads_held_state_apart_from_waiting() -> void:
	var event: InputEventKey = _key(KEY_W, true)
	_reader.push_event(event)
	_frame()
	_top(&"menu")
	_frame()
	assert_eq(_system.move(), Vector2.ZERO)
	_top(&"exploring")
	assert_eq(_frame(), [], "the key is Waiting, so it fires no button")
	assert_eq(_system.move(), Vector2(0.0, -1.0), "and move still reads it as held")
