## An `InputSystem` with its reader, clocks and event pushers, for the input story tests. Event
## names are read at once, since the system reuses its `ActionEvent` records.
class_name InputRig
extends RefCounted

## The system under test.
var system: InputSystem
## Its reader; tests may push events straight in.
var reader: InputReader
## The host it was given; records the mouse modes and warps.
var host: FakeInputHost
## Interface seconds each `frame` adds.
var interface_step: float = 0.25
## What the system logged, each entry `[level, tag, text]`.
var log_sink: RecordingLogSink = RecordingLogSink.new()

var _view: ClockView
var _writer: ClockWriter


## Builds the system from `defs`, `tuning` and `options`; `parent` holds the reader node.
func _init(parent: Node, defs: Array[ActionDef], tuning: InputTuning, options: InputOptions) -> void:
	reader = InputReader.new()
	var logger: Log = Log.new(log_sink)
	reader.setup(logger)
	parent.add_child(reader)
	host = FakeInputHost.new()
	system = InputSystem.new(defs, tuning, options, [] as Array[Dictionary], reader, host, logger)
	var made: Array = InputDefs.clocks()
	_view = made[0]
	_writer = made[1]


## One input step; the events as "action:kind".
func frame() -> Array:
	return _run(false)


## One input step; the events as "action:kind:order".
func frame_ordered() -> Array:
	return _run(true)


## One input step and nothing else: no event list is read, so the step itself makes nothing.
func step() -> void:
	_writer.write(0.0, 0.0, interface_step, 1.0, ClockView.Level.RUNNING, true)
	system.read_input(_view)


## Moves the live context the way Game flow's `top_changed` does.
func top(context: StringName) -> void:
	var state: TopState = TopState.new()
	state.context = context
	system._on_top_changed(state)


## Pushes a key press or release; `echo` marks the platform's repeat of a key held down.
func key(code: Key, pressed: bool, location: KeyLocation = KEY_LOCATION_UNSPECIFIED, echo: bool = false) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.echo = echo
	event.physical_keycode = code
	event.location = location
	event.pressed = pressed
	reader.push_event(event)


## Pushes a pad button press or release.
func button(index: JoyButton, pressed: bool, pad: int = 0) -> void:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.device = pad
	event.button_index = index
	event.pressed = pressed
	reader.push_event(event)


## Pushes a pad axis reading from pad `pad`.
func axis(which: JoyAxis, value: float, pad: int = 0) -> void:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.axis = which
	event.axis_value = value
	event.device = pad
	reader.push_event(event)


## Pushes mouse motion of `relative`, arriving at `position`.
func mouse_move(relative: Vector2, position: Vector2 = Vector2.ZERO) -> void:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.relative = relative
	event.position = position
	reader.push_event(event)


## Pushes a mouse button press or release at `position` (window pixels).
func mouse_button(index: MouseButton, pressed: bool, position: Vector2 = Vector2.ZERO) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = index
	event.pressed = pressed
	event.position = position
	reader.push_event(event)


## Pushes one wheel notch, down or up.
func wheel(down: bool) -> void:
	mouse_button(MOUSE_BUTTON_WHEEL_DOWN if down else MOUSE_BUTTON_WHEEL_UP, true)


## True when some logged line holds `part`.
func logged(part: String) -> bool:
	for entry: Array in log_sink.entries:
		if String(entry[2]).contains(part):
			return true
	return false


## The interface time the last frame ended at.
func now() -> float:
	return _view.interface_time()


## One input step; the events as "action:kind:dir:repeat" (`dir` and `repeat` matter to `navigate`).
func frame_detail() -> Array:
	_writer.write(0.0, 0.0, interface_step, 1.0, ClockView.Level.RUNNING, true)
	system.read_input(_view)
	var out: Array[ActionEvent] = []
	system.events(out)
	var names: Array = []
	for event: ActionEvent in out:
		names.append("%s:%d:%d:%s" % [event.action, event.kind, event.dir, event.repeat])
	return names


## Runs `count` steps and gives, for each step that fired `navigate`, "dir:repeat@time".
func navigate_fires(count: int) -> Array:
	var fires: Array = []
	for _step: int in count:
		_writer.write(0.0, 0.0, interface_step, 1.0, ClockView.Level.RUNNING, true)
		system.read_input(_view)
		var out: Array[ActionEvent] = []
		system.events(out)
		for event: ActionEvent in out:
			if event.action == &"navigate":
				fires.append("%d:%s@%.4f" % [event.dir, event.repeat, event.stamp])
	return fires


func _run(with_order: bool) -> Array:
	_writer.write(0.0, 0.0, interface_step, 1.0, ClockView.Level.RUNNING, true)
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
