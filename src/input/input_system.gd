## Input and bindings (system 1): drains the reader once a frame, first in `f2_input`, and gives
## every press, release and cancel an interface-clock stamp and an order (ADR-0009 Decision 3).
## Built by this story: button actions in Exploring, focus notes as signals, saved bindings.
## Contexts, rule 17 and Blocked or Watching (stories 009, 010) are built here too.
## Later stories: analog actions (011 on), device switching (015), capture (024).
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


## Lets go of the reader, the host and the bindings.
func teardown() -> void:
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
	return Vector2.ZERO


func look(out: LookValue) -> void:
	out.rate = Vector2.ZERO
	out.distance = Vector2.ZERO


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
