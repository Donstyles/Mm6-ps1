## Input story 018 (TR-input-007; AC-42; ADR-0009 Decisions 6 and 12, ADR-0004 Decision 5): with the
## real `GameFlow` in a stepped loop, a change from Exploring to a Menu mode frees the pointer of a
## mouse user in the frame the change applies, keeps it Hidden for a pad user, and stops Exploring
## actions in that same frame.
extends "res://tests/support/test_case.gd"

var _rig: FlowRig
var _system: InputSystem
var _reader: InputReader
var _host: FakeInputHost


func before_each() -> void:
	super()
	_reader = InputReader.new()
	var logger: Log = Log.new(RecordingLogSink.new())
	_reader.setup(logger)
	scene_root.add_child(_reader)
	_host = FakeInputHost.new()
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append_array(InputDefs.move_and_look())
	defs.append(InputDefs.free_pointer())
	_system = InputSystem.new(defs, InputDefs.tuning(), InputOptions.new(), [] as Array[Dictionary], _reader, _host, logger)
	_rig = FlowRig.new()
	_rig.input_step = _system.read_input
	_rig.build(false, [&"pause"] as Array[StringName], false)
	_rig.flow.top_changed.connect(_system._on_top_changed)
	_rig.run(1)
	_host.modes.clear()
	_host.warps.clear()


func after_each() -> void:
	if _rig != null:
		if _rig.flow.top_changed.is_connected(_system._on_top_changed):
			_rig.flow.top_changed.disconnect(_system._on_top_changed)
		_rig.free_all()
	super()


func _pointer() -> PointerState:
	var out: PointerState = PointerState.new()
	_system.pointer(out)
	return out


func _events() -> Array:
	var out: Array[ActionEvent] = []
	_system.events(out)
	var names: Array = []
	for event: ActionEvent in out:
		names.append("%s:%d" % [event.action, event.kind])
	return names


func _key(code: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	_reader.push_event(event)


func _button(index: JoyButton, pressed: bool) -> void:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = index
	event.pressed = pressed
	_reader.push_event(event)


func _open_menu() -> void:
	assert_eq(_rig.flow.request(&"pause", _rig.asker).answer, RequestAnswer.Answer.YES)


func test_the_mouse_users_pointer_frees_in_the_frame_the_menu_applies_and_use_does_not_fire() -> void:
	assert_eq(_system.live_context(), &"exploring")
	assert_eq(_pointer().mode, PointerState.Mode.LOOKING)
	_open_menu()
	_key(KEY_E)  # `use` in Exploring
	_rig.run(1)

	assert_eq(_rig.flow.top().mode_id, &"pause")
	assert_eq(_system.live_context(), &"menu")
	assert_eq(_pointer().mode, PointerState.Mode.FREE)
	assert_eq(_host.modes, [Input.MOUSE_MODE_HIDDEN] as Array[int])
	assert_eq(_host.warps.size(), 1)
	assert_false(_events().has("use:0"), "no Exploring action fires in that frame")


func test_the_pad_users_pointer_stays_hidden_and_exploring_actions_stop() -> void:
	_button(JOY_BUTTON_A, true)
	_rig.run(1)
	_button(JOY_BUTTON_A, false)
	_rig.run(1)
	assert_eq(_system.active_device(), InputCode.DeviceKind.PAD)
	assert_eq(_pointer().mode, PointerState.Mode.HIDDEN)
	_host.modes.clear()
	_open_menu()
	_button(JOY_BUTTON_A, true)  # `use` in Exploring
	_rig.run(1)

	assert_eq(_system.live_context(), &"menu")
	assert_eq(_pointer().mode, PointerState.Mode.HIDDEN)
	assert_eq(_host.modes, [] as Array[int], "no mode change")
	assert_false(_events().has("use:0"))
