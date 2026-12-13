## An `InputSystem` with its reader, clocks and event pushers, for the input story tests. Event
## names are read at once, since the system reuses its `ActionEvent` records.
class_name InputRig
extends RefCounted

## The system under test.
var system: InputSystem
## Its reader; tests may push events straight in.
var reader: InputReader

var _view: ClockView
var _writer: ClockWriter


## Builds the system from `defs`, `tuning` and `options`; `parent` holds the reader node.
func _init(parent: Node, defs: Array[ActionDef], tuning: InputTuning, options: InputOptions) -> void:
	reader = InputReader.new()
	var logger: Log = Log.new(RecordingLogSink.new())
	reader.setup(logger)
	parent.add_child(reader)
	system = InputSystem.new(defs, tuning, options, [] as Array[Dictionary], reader, FakeInputHost.new(), logger)
	var made: Array = InputDefs.clocks()
	_view = made[0]
	_writer = made[1]


## One input step; the events as "action:kind".
func frame() -> Array:
	return _run(false)


## One input step; the events as "action:kind:order".
func frame_ordered() -> Array:
	return _run(true)


## Moves the live context the way Game flow's `top_changed` does.
func top(context: StringName) -> void:
	var state: TopState = TopState.new()
	state.context = context
	system._on_top_changed(state)


## Pushes a key press or release.
func key(code: Key, pressed: bool) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	reader.push_event(event)


## Pushes a pad button press or release.
func button(index: JoyButton, pressed: bool) -> void:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = index
	event.pressed = pressed
	reader.push_event(event)


## Pushes a pad axis reading.
func axis(which: JoyAxis, value: float) -> void:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.axis = which
	event.axis_value = value
	reader.push_event(event)


## Pushes mouse motion of `relative`.
func mouse_move(relative: Vector2) -> void:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.relative = relative
	reader.push_event(event)


func _run(with_order: bool) -> Array:
	_writer.write(0.0, 0.0, 0.25, 1.0, ClockView.Level.RUNNING, true)
	system.read_input(_view)
	var out: Array[ActionEvent] = []
	system.events(out)
	var names: Array = []
	for event: ActionEvent in out:
		if with_order:
			names.append("%s:%d:%d" % [event.action, event.kind, event.order])
		else:
			names.append("%s:%d" % [event.action, event.kind])
	return names
