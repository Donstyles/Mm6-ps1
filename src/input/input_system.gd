## Input and bindings (system 1): drains the reader once a frame, first in `f2_input`, and gives
## every press, release and cancel an interface-clock stamp and an order (ADR-0009 Decision 3).
## Built by this story: button actions in Exploring, focus notes as signals, saved bindings.
## Contexts, rule 17 and Blocked or Watching (stories 009, 010) are built here too.
## Analog input (stories 011 to 014): sticks and triggers are read raw and shaped by `InputFormulas`;
## a trigger or stick direction bound to a button is a button with two points; `move` and `look`
## are worked out once a step from held state, which a context change does not touch.
## Later stories: device switching (015), capture (024).
class_name InputSystem
extends InputActions

var _bindings: Bindings
var _reader: InputReader
var _host: InputHost
var _logger: Log
var _tuning: InputTuning
var _options: InputOptions
var _pending_options: InputOptions
var _marked: Array[StringName] = []
var _notice_owed: bool = false
var _batch: RawBatch = RawBatch.new()
var _events: Array[ActionEvent] = []  # reused; the first _count are this frame's
var _count: int = 0
var _context: StringName = &"exploring"
var _pending_context: StringName = &"exploring"  # the top's context, applied at the next step
var _context_changed: bool = false  # true when this step changed the live context
var _holders: Dictionary = {}  # action -> number of inputs holding it
var _down_by: Dictionary = {}  # input code -> action it pressed, or &"" when it fires nothing here
var _waiting: Dictionary = {}  # input code -> true: held across a context change, fires nothing
var _press_device: Dictionary = {}  # action -> InputCode.DeviceKind of its press
var _press_pad: Dictionary = {}  # action -> pad index of its press
var _pressed_at: Dictionary = {}  # action -> stamp
var _focus_signals: Array[bool] = []
var _held: Dictionary = {}  # input code -> press number, for every input down (rule 17 does not touch it)
var _press_count: int = 0
var _axes: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]  # by JoyAxis: sticks, then triggers
var _analog_down: Dictionary = {}  # pull code -> true while past its press point
var _scratch: Array[int] = []
var _f32_box: PackedFloat32Array = PackedFloat32Array([0.0])
var _move: Vector2 = Vector2.ZERO
var _look_rate: Vector2 = Vector2.ZERO
var _look_distance: Vector2 = Vector2.ZERO
var _mouse_moved: Vector2 = Vector2.ZERO


## Builds the bindings from `defs` and `saved` rows (`settings.saved_binding_rows()`).
func _init(defs: Array[ActionDef], tuning: InputTuning, options: InputOptions,
		saved: Array[Dictionary], reader: InputReader, host: InputHost, logger: Log) -> void:
	_tuning = tuning
	_options = options
	_reader = reader
	_host = host
	_logger = logger
	_bindings = Bindings.new(defs, host, logger)
	_notice_owed = _bindings.apply_saved(saved, _marked)


## First step of `f2_input`: drains the reader and delivers this frame's events.
func read_input(clocks: ClockView) -> void:
	_count = 0
	if _pending_options != null:
		_options = _pending_options
		_pending_options = null
	var stamp: float = clocks.interface_time()
	_context_changed = false
	_mouse_moved = Vector2.ZERO
	if _pending_context != _context:
		_apply_context(stamp)
	_reader.take(_batch)
	_focus_signals.clear()
	for index: int in _batch.notes.size():
		match _batch.notes[index]:
			RawBatch.Note.EVENT:
				_handle_event(_batch.events[index], stamp)
			RawBatch.Note.FOCUS_OUT:
				_focus_signals.append(false)
			RawBatch.Note.FOCUS_IN:
				_focus_signals.append(true)
	_work_out_move_and_look()
	if _context_changed:
		context_changed.emit(_context)
	for gained: bool in _focus_signals:
		if gained:
			focus_regained.emit()
		else:
			focus_lost.emit()


## Game flow's `top_changed` (an R listener, ADR-0009 Decision 6): records the top's context and
## nothing else; `read_input` applies it at the next input step.
func _on_top_changed(top: TopState) -> void:
	_pending_context = top.context


## Only stores the options for the next `read_input`: no signal, no engine call.
func set_options(options: InputOptions) -> void:
	_pending_options = options


## Fills `out` with the rows of every slot that differs from the defaults.
func saved_bindings(out: Array[Dictionary]) -> void:
	_bindings.saved_rows(out)


## True when the player is owed a notice about bindings given away (rule 7, new actions).
func notice_owed() -> bool:
	return _notice_owed


## The actions left unbound or stripped by the saved rows, for the bindings screen.
func marked_actions() -> Array[StringName]:
	return _marked.duplicate()


## Drops every incoming connection (ADR-0006 Decision 3), then lets go of the reader, the host and
## the bindings. Safe to call twice; emits nothing.
func teardown() -> void:
	for connection: Dictionary in get_incoming_connections():
		var source: Signal = connection["signal"]
		var handler: Callable = connection["callable"]
		if source.is_connected(handler):
			source.disconnect(handler)
	_reader = null
	_host = null
	_bindings = null


func events(out: Array[ActionEvent]) -> void:
	out.clear()
	for index: int in _count:
		out.append(_events[index])


func is_down(action: StringName) -> bool:
	return _holders.get(action, 0) > 0


func pressed_at(action: StringName) -> float:
	return _pressed_at.get(action, -1.0)


func move() -> Vector2:
	return _move


func look(out: LookValue) -> void:
	out.rate = _look_rate
	out.distance = _look_distance


func scroll() -> float:
	return 0.0


func active_device() -> InputCode.DeviceKind:
	return InputCode.DeviceKind.KEYS_MOUSE


func active_pad() -> int:
	return -1


func live_context() -> StringName:
	return _context


func pointer(out: PointerState) -> void:
	out.mode = PointerState.Mode.LOOKING


func bound_inputs(action: StringName, device: InputCode.DeviceKind, out: Array[int]) -> void:
	_bindings.bound(action, device, out)


func printed_key(code: int) -> Key:
	if InputCode.kind_of(code) != InputCode.Kind.KEY:
		return KEY_NONE
	return _host.printed_key((code & 0xFFFFFF) as Key)


func capture_state(out: CaptureState) -> void:
	out.phase = CaptureState.Phase.NONE


func any_meaningful_input() -> bool:
	return false


func _handle_event(event: InputEvent, stamp: float) -> void:
	var device: int = InputCode.device_kind_of_event(event)
	if device == InputCode.NO_DEVICE:
		return
	var kind: InputCode.DeviceKind = device as InputCode.DeviceKind
	var pad: int = event.device if kind == InputCode.DeviceKind.PAD else -1
	if event is InputEventKey:
		var key_event: InputEventKey = event
		if key_event.echo or key_event.physical_keycode == KEY_NONE:
			return
		_change(InputCode.key(key_event.physical_keycode, key_event.location), key_event.pressed, kind, pad, stamp)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event, stamp)
	elif event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event
		_change(InputCode.pad_button(button.button_index), button.pressed, kind, pad, stamp)
	elif event is InputEventJoypadMotion:
		_handle_axis(event, kind, pad, stamp)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event)


# Stores the reading, then moves every button that rides on this axis (formula 5). A stick's
# directions all follow its length, so both axes of the stick are looked at.
func _handle_axis(event: InputEventJoypadMotion, kind: InputCode.DeviceKind, pad: int, stamp: float) -> void:
	var axis: int = event.axis
	if axis < 0 or axis >= _axes.size():
		return
	_axes[axis] = event.axis_value
	if _tuning == null:
		return
	if axis >= JOY_AXIS_TRIGGER_LEFT:
		var raw: float = maxf(event.axis_value, 0.0)
		_follow_pull(InputCode.pad_pull(event.axis, 1), raw, _tuning.trig_press, _tuning.trig_release, kind, pad, stamp)
		return
	var stick: int = axis >> 1
	var scaled: Vector2 = _stick_scaled(stick)
	for stick_axis: int in [stick * 2, stick * 2 + 1]:
		var component: float = scaled.x if stick_axis == stick * 2 else scaled.y
		_follow_pull(InputCode.pad_pull(stick_axis as JoyAxis, -1), maxf(-component, 0.0), _tuning.stick_press, _tuning.stick_release, kind, pad, stamp)
		_follow_pull(InputCode.pad_pull(stick_axis as JoyAxis, 1), maxf(component, 0.0), _tuning.stick_press, _tuning.stick_release, kind, pad, stamp)


func _follow_pull(code: int, raw: float, press_at: float, release_at: float,
		kind: InputCode.DeviceKind, pad: int, stamp: float) -> void:
	var was_down: bool = _analog_down.get(code, false)
	var now_down: bool = InputFormulas.analog_down(raw, was_down,
			InputFormulas.as_event_float(press_at, _f32_box), InputFormulas.as_event_float(release_at, _f32_box))
	if now_down == was_down:
		return
	_analog_down[code] = now_down
	_change(code, now_down, kind, pad, stamp)


func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if not _bindings.fires_in(&"look", _context):
		return
	_bindings.bound(&"look", InputCode.DeviceKind.KEYS_MOUSE, _scratch)
	if _scratch.has(InputCode.mouse_motion()):
		_mouse_moved += event.relative


func _handle_mouse_button(event: InputEventMouseButton, stamp: float) -> void:
	var index: int = event.button_index
	if index == MOUSE_BUTTON_WHEEL_UP or index == MOUSE_BUTTON_WHEEL_DOWN:
		if not event.pressed:
			return  # the engine's wheel release is ignored
		var code: int = InputCode.wheel(-1 if index == MOUSE_BUTTON_WHEEL_UP else 1)
		var notches: int = maxi(1, roundi(event.factor))
		for _notch: int in notches:
			_change(code, true, InputCode.DeviceKind.KEYS_MOUSE, -1, stamp)
			_change(code, false, InputCode.DeviceKind.KEYS_MOUSE, -1, stamp)
		return
	if index == MOUSE_BUTTON_WHEEL_LEFT or index == MOUSE_BUTTON_WHEEL_RIGHT:
		return
	_change(InputCode.mouse_button(event.button_index), event.pressed, InputCode.DeviceKind.KEYS_MOUSE, -1, stamp)


# One input goes down or up. A second input pressed while the action is held is no second press.
# An input that fires nothing here (Blocked, Watching, bound to nothing) is still noted as down,
# so rule 17 can make it wait when the context changes.
func _change(code: int, down: bool, device: InputCode.DeviceKind, pad: int, stamp: float) -> void:
	if down:
		if not _held.has(code):
			_press_count += 1
			_held[code] = _press_count
	else:
		_held.erase(code)
	if down:
		if _down_by.has(code) or _waiting.has(code):
			return
		var action: StringName = _bindings.action_for(_context, code)
		if action == &"" or not _is_button(action):
			_down_by[code] = &""
			return
		_down_by[code] = action
		var held: int = _holders.get(action, 0)
		_holders[action] = held + 1
		if held == 0:
			_pressed_at[action] = stamp
			_press_device[action] = device
			_press_pad[action] = pad
			_emit(action, ActionEvent.Kind.PRESSED, device, pad, stamp)
	else:
		if _waiting.erase(code):
			return  # let go after a context change: no release of anything
		if not _down_by.has(code):
			return
		var released: StringName = _down_by[code]
		_down_by.erase(code)
		if released == &"":
			return
		var left: int = int(_holders[released]) - 1
		_holders[released] = left
		if left == 0:
			_pressed_at.erase(released)
			_emit(released, ActionEvent.Kind.RELEASED, device, pad, stamp)


# Rule 17: on a change of live context every Down action gives CANCELLED first, and every input
# that was down waits until it is let go. Only `move`, `look` and `scroll` (later stories) read
# held inputs at once, from their own state.
func _apply_context(stamp: float) -> void:
	for action: StringName in _holders:
		if int(_holders[action]) > 0:
			_emit(action, ActionEvent.Kind.CANCELLED, _press_device[action] as InputCode.DeviceKind, _press_pad[action], stamp)
	for code: int in _down_by:
		_waiting[code] = true
	_down_by.clear()
	_holders.clear()
	_pressed_at.clear()
	_context = _pending_context
	_context_changed = true


func _is_button(action: StringName) -> bool:
	return _bindings.is_button(action)


func _emit(action: StringName, kind: ActionEvent.Kind, device: InputCode.DeviceKind, pad: int, stamp: float) -> void:
	if _count == _events.size():
		_events.append(ActionEvent.new())
	var event: ActionEvent = _events[_count]
	event.action = action
	event.kind = kind
	event.stamp = stamp
	event.order = _count
	event.device = device
	event.pad = pad
	event.dir = ActionEvent.Dir.NONE
	event.repeat = false
	_count += 1


# `move` and `look` read held inputs from `_held` and `_axes`, never from the Waiting set, so a key
# held across a context change moves at once when its context returns (rule 17).
func _work_out_move_and_look() -> void:
	_move = Vector2.ZERO
	_look_rate = Vector2.ZERO
	_look_distance = Vector2.ZERO
	var pad_active: bool = active_device() == InputCode.DeviceKind.PAD
	if _bindings.fires_in(&"move", _context):
		var curve_move: float = _tuning.curve_exp_move if _tuning != null else 1.0
		_move = InputFormulas.combine(_button_direction(&"move"), _stick_shaped(&"move", curve_move), pad_active)
	if _bindings.fires_in(&"look", _context):
		var curve_look: float = _tuning.curve_exp_look if _tuning != null else 1.0
		var shaped: Vector2 = InputFormulas.combine(_button_direction(&"look"), _stick_shaped(&"look", curve_look), pad_active)
		_look_rate = InputFormulas.look_rate(shaped, _options.look_sens_stick, _options.invert_x_stick, _options.invert_y_stick)
		_look_distance = InputFormulas.look_distance(_mouse_moved, _options.look_sens_mouse, _options.invert_x_mouse, _options.invert_y_mouse)


# Four buttons bound to an action (up, down, left, right), as a direction of length 0 or 1.
func _button_direction(action: StringName) -> Vector2:
	var seqs: Array[int] = [0, 0, 0, 0]
	for device: int in 2:
		for slot_index: int in [1, 2]:
			_bindings.slot(action, device as InputCode.DeviceKind, slot_index, _scratch)
			if _scratch.size() != 4:
				continue
			for index: int in 4:
				seqs[index] = maxi(seqs[index], int(_held.get(_scratch[index], 0)))
	var x: int = InputFormulas.key_axis(seqs[2], seqs[3])
	var y: int = InputFormulas.key_axis(seqs[0], seqs[1])
	return Vector2(x, y).normalized()


# The direction of the longest stick bound to `action`, times formula 2's result.
func _stick_shaped(action: StringName, curve_exp: float) -> Vector2:
	var best: Vector2 = Vector2.ZERO
	if _tuning == null:
		return best
	for slot_index: int in [1, 2]:
		_bindings.slot(action, InputCode.DeviceKind.PAD, slot_index, _scratch)
		if _scratch.size() != 1 or InputCode.kind_of(_scratch[0]) != InputCode.Kind.PAD_STICK:
			continue
		var scaled: Vector2 = _stick_scaled(_scratch[0] & 1)
		var shaped: Vector2 = scaled.normalized() * InputFormulas.stick_shaped(scaled.length(), curve_exp)
		if shaped.length() > best.length():
			best = shaped
	return best


# Formula 1 for `stick` (0 left, 1 right): its direction times its scaled length.
func _stick_scaled(stick: int) -> Vector2:
	var raw: Vector2 = Vector2(_axes[stick * 2], _axes[stick * 2 + 1])
	var inner: float = _options.dz_inner_right if stick == 1 else _options.dz_inner_left
	return raw.normalized() * InputFormulas.stick_scaled(raw.length(), inner, _tuning.dz_outer)
