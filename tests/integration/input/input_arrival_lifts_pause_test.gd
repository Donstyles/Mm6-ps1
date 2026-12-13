## Input story 021 follow-up (Lead rulings 2026-12-13, item 4; GDD Game flow rule 17, ADR-0009
## Decision 8): with the real `GameFlow` wired to the real `InputSystem` in a stepped loop, a lost
## controller's reason holds until the next input from any device, and that input ends it.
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
	_host.pads = [0] as Array[int]
	var defs: Array[ActionDef] = InputDefs.defaults()
	defs.append_array(InputDefs.move_and_look())
	_system = InputSystem.new(defs, InputDefs.tuning(), InputOptions.new(), [] as Array[Dictionary], _reader, _host, logger)
	_rig = FlowRig.new()
	_rig.input_step = _system.read_input
	_rig.build(false, [&"pause"] as Array[StringName], false)
	_rig.flow.top_changed.connect(_system._on_top_changed)
	Wiring.new().wire_game_flow(_rig.flow, _system)
	_press_pad_button()
	_rig.run(2)


func after_each() -> void:
	if _rig != null:
		if _rig.flow.top_changed.is_connected(_system._on_top_changed):
			_rig.flow.top_changed.disconnect(_system._on_top_changed)
		_system.teardown()
		_rig.free_all()
	super()


func _press_pad_button() -> void:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_A
	event.pressed = true
	_reader.push_event(event)


func _press_key() -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = KEY_E
	event.pressed = true
	_reader.push_event(event)


func _lose_the_pad() -> void:
	_host.pads = [] as Array[int]
	_rig.run(2)
	assert_eq(_rig.flow.top().mode_id, &"pause")
	assert_eq(_rig.flow._held_reasons(), [&"controller lost"] as Array[StringName])


func test_a_key_after_the_loss_ends_the_reason_and_the_pad_returning_does_not() -> void:
	_lose_the_pad()
	_host.pads = [0] as Array[int]
	_rig.run(2)
	assert_eq(_rig.flow._held_reasons(), [&"controller lost"] as Array[StringName], "back, but no input yet")

	_press_key()
	_rig.run(1)

	assert_eq(_rig.flow._held_reasons(), [] as Array[StringName])


func test_a_key_ends_the_reason_with_the_pad_still_gone() -> void:
	_lose_the_pad()
	_press_key()
	_rig.run(1)
	assert_eq(_rig.flow._held_reasons(), [] as Array[StringName], "input from the other device counts")
