## Input story 010 (TR-input-003; AC-24, AC-45; ADR-0009 Decision 6, Validation 17): Blocked and
## Watching fire nothing (Watching: only `open_system_menu`), and nothing pressed there fires
## after they end.
extends "res://tests/support/test_case.gd"

var _reader: InputReader
var _system: InputSystem
var _view: ClockView
var _writer: ClockWriter


func before_each() -> void:
	_reader = InputReader.new()
	var logger: Log = Log.new(RecordingLogSink.new())
	_reader.setup(logger)
	scene_root.add_child(_reader)
	var defs: Array[ActionDef] = []
	for def: ActionDef in InputDefs.defaults():
		if def.id != &"open_system_menu":
			defs.append(def)
	defs.append(ActionDef.from_row({
		"id": "open_system_menu", "shape": "button", "contexts": ["exploring", "watching"],
		"name_key": "input.open_system_menu.name", "essential_keys": true, "essential_pad": true,
		"reserved_keys": ["key:Escape"], "reserved_pad": ["pad:start"],
		"keys_1": [], "keys_2": [], "pad_1": [], "pad_2": [],
	}))
	_system = InputSystem.new(defs, null, InputOptions.new(), [] as Array[Dictionary], _reader, FakeInputHost.new(), logger)
	var made: Array = InputDefs.clocks()
	_view = made[0]
	_writer = made[1]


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


func _mouse(pressed: bool) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	return event


func _pad(button: JoyButton, pressed: bool) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	return event


func test_nothing_fires_in_blocked_and_a_held_press_does_not_fire_when_blocked_ends() -> void:
	_top(&"blocked")
	_frame()
	_reader.push_event(_mouse(true))
	_reader.push_event(_key(KEY_E, true))
	_reader.push_event(_pad(JOY_BUTTON_A, true))
	var during: Array = _frame()
	_top(&"exploring")
	var after: Array = _frame()
	var later: Array = _frame()

	assert_eq(during, [])
	assert_eq(after, [])
	assert_eq(later, [])
	assert_false(_system.is_down(&"attack"))
	assert_false(_system.is_down(&"use"))


func test_a_press_let_go_inside_blocked_is_not_replayed() -> void:
	_top(&"blocked")
	_frame()
	_reader.push_event(_key(KEY_E, true))
	_reader.push_event(_key(KEY_E, false))
	var during: Array = _frame()
	_top(&"exploring")
	var after: Array = _frame()

	assert_eq(during, [])
	assert_eq(after, [])


func test_a_held_input_fires_once_it_is_let_go_and_pressed_again_after_blocked() -> void:
	_top(&"blocked")
	_frame()
	_reader.push_event(_key(KEY_E, true))
	_frame()
	_top(&"exploring")
	_frame()
	_reader.push_event(_key(KEY_E, false))
	assert_eq(_frame(), [])
	_reader.push_event(_key(KEY_E, true))

	assert_eq(_frame(), ["use:0"])


func test_watching_fires_only_the_system_menu_and_the_held_presses_do_not_fire_after_it() -> void:
	_top(&"watching")
	_frame()
	_reader.push_event(_mouse(true))
	_reader.push_event(_key(KEY_E, true))
	_reader.push_event(_key(KEY_SHIFT, true))
	var during: Array = _frame()
	_top(&"exploring")
	var after: Array = _frame()

	assert_eq(during, [])
	assert_eq(after, [])
	assert_false(_system.is_down(&"attack"))


func test_the_escape_key_fires_the_system_menu_once_in_watching() -> void:
	_top(&"watching")
	_frame()
	_reader.push_event(_key(KEY_ESCAPE, true))
	_reader.push_event(_mouse(true))

	assert_eq(_frame(), ["open_system_menu:0"])
	assert_eq(_frame(), [])


func test_the_controller_menu_button_fires_the_system_menu_once_in_watching() -> void:
	_top(&"watching")
	_frame()
	_reader.push_event(_pad(JOY_BUTTON_START, true))

	assert_eq(_frame(), ["open_system_menu:0"])
	assert_eq(_frame(), [])
