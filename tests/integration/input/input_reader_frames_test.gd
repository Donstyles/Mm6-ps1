## Input story 004 (TR-input-013): a stepped loop hands frame k exactly the events pushed in frame
## k, in arrival order, with frame k's stamp; frame k + 1 gets none; every `_input` event is
## marked handled.
extends "res://tests/support/test_case.gd"

var _log_events: Array = []  # [frame index, names] seen by the step
var _system: InputSystem
var _reader: InputReader
var _loop: FrameLoop
var _signals: Array = []


func _step(clocks: ClockView) -> void:
	_system.read_input(clocks)
	var out: Array[ActionEvent] = []
	_system.events(out)
	var seen: Array = []
	for event: ActionEvent in out:
		seen.append("%s:%d@%s" % [event.action, event.kind, event.stamp])
	_log_events.append(seen)


func _on_lost() -> void:
	_signals.append("lost")


func _on_regained() -> void:
	_signals.append("regained")


func after_each() -> void:
	_system.focus_lost.disconnect(_on_lost)
	_system.focus_regained.disconnect(_on_regained)
	_system.teardown()


func test_frame_k_gets_its_events_with_its_stamp_and_frame_k_plus_1_none() -> void:
	var view: ClockView = ClockView.new()
	var writer: ClockWriter = ClockWriter.new(view)
	var logger: Log = Log.new(RecordingLogSink.new())
	_reader = InputReader.new()
	_reader.setup(logger)
	scene_root.add_child(_reader)
	_system = InputSystem.new(InputDefs.defaults(), null, InputOptions.new(), [] as Array[Dictionary], _reader, FakeInputHost.new(), logger)
	_system.focus_lost.connect(_on_lost)
	_system.focus_regained.connect(_on_regained)
	_loop = FrameLoop.new()
	_loop.setup(Deferrer.new(1000, logger), ManualClockSource.new(writer), view, logger, false)
	_loop.add_step(&"f2_input", _step)
	scene_root.add_child(_loop)
	var press: InputEventKey = InputEventKey.new()
	press.physical_keycode = KEY_E
	press.pressed = true
	var release: InputEventKey = InputEventKey.new()
	release.physical_keycode = KEY_E
	release.pressed = false
	var attack: InputEventMouseButton = InputEventMouseButton.new()
	attack.button_index = MOUSE_BUTTON_LEFT
	attack.pressed = true

	_reader._input(press)
	_reader.push_focus(false)
	_reader._input(release)
	_reader._input(attack)
	_reader.push_focus(true)
	_loop.run_frames(1, 0.5)
	_loop.run_frames(1, 0.5)

	assert_eq(_log_events.size(), 2)
	var stamp: float = _log_events[0][0].split("@")[1].to_float()
	assert_eq(_log_events[0], ["use:0@%s" % stamp, "use:2@%s" % stamp])  # story 020: the loss cancels `use`; the release and the click while out are dropped
	assert_true(stamp > 0.0)
	assert_eq(_log_events[1], [])
	assert_eq(_signals, ["lost", "regained"])
	assert_true(_reader.get_viewport().is_input_handled())
