## Input and bindings (system 1): drains the reader once a frame, first in `f2_input`, and gives
## every press, release and cancel an interface-clock stamp and an order (ADR-0009 Decision 3).
## Built by this story: button actions in Exploring, focus notes as signals, saved bindings.
## Contexts, rule 17 and Blocked or Watching (stories 009, 010) are built here too.
## Analog input (stories 011 to 014): sticks and triggers are read raw and shaped by `InputFormulas`;
## a trigger or stick direction bound to a button is a button with two points; `move` and `look`
## are worked out once a step from held state, which a context change does not touch.
## The active device (story 015) is set by a key or button going down, a stick past formula 7's
## threshold or mouse travel inside `switch_window`; `navigate` (016) repeats on the interface clock;
## the pointer (017) is worked out once a step and written to the host on a change.
## After a controller loss, the first meaningful input (the same inputs as rule 9) emits
## `input_arrived_after_loss` once. Rebinding (023): `set_slot` and the resets change `Bindings` at
## once and emit `bindings_changed` once per change at the next `read_input`. Capture (024): an
## overlay asked for through `requests()`, live from the next step, that takes the next input of
## the slot's device (rule 8) and applies it through `set_slot`. Text entry (026): the reader passes
## every key to the kit's field except the taken set (Decision 2), rebuilt after a binding change;
## only the taken keys bound to `confirm` and `back` fire; a letter board makes the live context Menu.
class_name InputSystem
extends InputActions

## The frame rate the mouse travel ring is sized for; past it the oldest entry is dropped.
const MOUSE_RING_FRAMES_PER_SECOND: int = 240
## The ring's least size.
const MOUSE_RING_MIN: int = 8
## Readings a pad keeps: four stick axes and two triggers.
const PAD_AXES: int = 6
## Where a pad's index sits in the key of its pull state, above any input code's bits.
const PULL_PAD_SHIFT: int = 32
## `navigate`'s four-button slots, in slot order.
const NAV_DIRS: Array[ActionEvent.Dir] = [ActionEvent.Dir.UP, ActionEvent.Dir.DOWN, ActionEvent.Dir.LEFT, ActionEvent.Dir.RIGHT]
## The live context of the bindings screen, the only one Capture starts from (States and Transitions 1).
const MENU: StringName = &"menu"
## The Capture overlay's context (ADR-0009 Decision 6).
const CAPTURE: StringName = &"capture"
## The Text entry overlay's context.
const TEXT_ENTRY: StringName = &"text_entry"
## The base contexts Text entry starts from (States and Transitions 1).
const TEXT_ENTRY_FROM: Array[StringName] = [&"menu", &"conversation"]
## Decision 2's set 2, shared with ADR-0011: the focus-walk keys taken in Text entry, firing nothing.
const TEXT_ENTRY_WALK_KEYS: Array[Key] = [KEY_TAB, KEY_UP, KEY_DOWN, KEY_PAGEUP, KEY_PAGEDOWN]
## The two binding slots of every action and device, iterated without making an array each step.
const SLOTS: Array[int] = [1, 2]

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
var _buttons: Array[PointerButton] = []  # reused; the first _button_count are this frame's (story 035)
var _button_count: int = 0
var _arrivals: int = 0  # the next `order` this frame, shared by ActionEvents and PointerButtons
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
var _focused: bool = true  # false between a focus-out note and the next focus-in note
var _blind: Dictionary = {}  # input code -> true: held across a focus or pad loss, so `move`, `look` and `navigate` ignore it
var _pad_down_out: Dictionary = {}  # pad code -> true: down now, kept across a focus loss
var _click_guard: int = 0  # steps left in which the next mouse press is held back (the click that brings focus back)
var _known_pads: Array[int] = []  # the pads the last poll found
var _poll_scratch: Array[int] = []
var _pad_loss_outstanding: bool = false
var _arrival_owed: bool = false  # a loss has not yet been followed by meaningful input (rule 17)
var _arrival_now: bool = false  # meaningful input came in this step: announce `input_arrived_after_loss`
var _pad_signals: Array[bool] = []  # true: a controller returned, false: the active one was lost
var _latched: Dictionary = {}  # toggle mode (rule 13): action -> true while its toggle is Down
var _toggle_mode: Dictionary = {}  # action -> true while the inputs now holding it pressed it in toggle mode
var _held: Dictionary = {}  # input code -> press number, for every input down (rule 17 does not touch it)
var _press_count: int = 0
var _pad_axes: Dictionary = {}  # pad index -> Array[float] by JoyAxis: sticks, then triggers
var _analog_down: Dictionary = {}  # pull code -> true while past its press point
var _scratch: Array[int] = []
var _seqs: Array[int] = [0, 0, 0, 0]  # reused: press numbers of four directions (story 029's code rule)
var _f32_box: PackedFloat32Array = PackedFloat32Array([0.0])
var _move: Vector2 = Vector2.ZERO
var _look_rate: Vector2 = Vector2.ZERO
var _look_distance: Vector2 = Vector2.ZERO
var _mouse_moved: Vector2 = Vector2.ZERO
var _device: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE
var _device_at_start: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE
var _pad: int = -1  # the pad that last produced meaningful input
var _capture_live: bool = false
var _bindings_owed: int = 0  # bindings_changed signals the next read_input emits
var _revision_seen: int = 0  # the Bindings revision last counted
var _frame_travel: float = 0.0  # mouse distance moved in this step's batch
var _travel_times: PackedFloat64Array = PackedFloat64Array()  # ring: the stamp of each step with travel
var _travel_dists: PackedFloat64Array = PackedFloat64Array()  # ring: that step's travel
var _travel_head: int = 0
var _travel_size: int = 0
var _pointer_state: PointerState.Mode = PointerState.Mode.LOOKING
var _pointer_position: Vector2 = Vector2.ZERO
var _mouse_mode_set: int = -1  # the Input.MouseMode last given to the host, -1 before the first step
var _nav_dir: ActionEvent.Dir = ActionEvent.Dir.NONE  # the direction of the hold in progress
var _nav_start: float = 0.0  # the stamp the hold began at
var _nav_seen: int = 0  # formula 8's fires accounted for in this hold
var _nav_tap: ActionEvent.Dir = ActionEvent.Dir.NONE  # a navigate input that went down in this batch
var _nav_stick_down: bool = false  # the navigate stick is past formula 5's press point
var _nav_stick_waiting: bool = false  # it was pushed when the context changed and has not come back
var _nav_device: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE
var _nav_pad: int = -1
var _base: StringName = &"exploring"  # the base context last applied
var _overlay: StringName = &""  # the live overlay, or &""
var _pending_overlay: StringName = &""  # an overlay granted and not yet live
var _overlay_cancel_owed: bool = false  # cancel_capture asked; applied at the next step
var _pending_capture_action: StringName = &""
var _pending_capture_device: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE
var _pending_capture_slot: int = 1
var _capture: CaptureState = CaptureState.new()
var _capture_result: RebindResult = RebindResult.new()
var _capture_refusal: RebindResult = RebindResult.new()
var _capture_parts: Array[int] = []  # the buttons taken so far, up, down, left, right
var _capture_started: float = 0.0  # Capture's start, or its last direction taken (rule 8)
var _capture_still_at: float = -1.0  # the stamp of a still frame mouse travel counts from, -1 before one
var _capture_ended_owed: bool = false
var _board_open: bool = false  # a letter board is open: the live context is Menu (ruling R30)
var _pending_board: bool = false
var _text_end_owed: bool = false  # end_text_entry asked; applied at the next step
var _taken_keys: Array[int] = []  # Decision 2's sets 1 and 2, as handed to the reader
var _text_fire_keys: Array[int] = []  # set 1 alone: the keys that fire in Text entry
var _taken_revision: int = -1  # the Bindings revision the taken set was built from
var _scratch_actions: Array[StringName] = []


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
	var capacity: int = MOUSE_RING_FRAMES_PER_SECOND
	if tuning != null:
		capacity = maxi(MOUSE_RING_MIN, ceili(tuning.switch_window * MOUSE_RING_FRAMES_PER_SECOND) + 1)
	_travel_times.resize(capacity)
	_travel_dists.resize(capacity)
	_pointer_position = host.window_centre() if host != null else Vector2.ZERO


## First step of `f2_input`: drains the reader and delivers this frame's events.
func read_input(clocks: ClockView) -> void:
	_count = 0
	_button_count = 0
	_arrivals = 0
	if _pending_options != null:
		_options = _pending_options
		_pending_options = null
	var stamp: float = clocks.interface_time()
	_context_changed = false
	_pad_signals.clear()
	_arrival_now = false
	_mouse_moved = Vector2.ZERO
	_frame_travel = 0.0
	_nav_tap = ActionEvent.Dir.NONE
	_device_at_start = _device
	_step_overlays(stamp)
	if _overlay == TEXT_ENTRY and _bindings.revision() != _taken_revision:
		_rebuild_taken()  # Decision 9 step 4: the reader's taken set follows a binding change
		if _reader != null:
			_reader.set_key_passthrough(true, _taken_keys)
	_follow_live_context(stamp)
	_poll_pads(stamp)
	_reader.take(_batch)
	_focus_signals.clear()
	for index: int in _batch.notes.size():
		match _batch.notes[index]:
			RawBatch.Note.EVENT:
				_handle_event(_batch.events[index], stamp)
			RawBatch.Note.FOCUS_OUT:
				_focus_out(stamp)
				_focus_signals.append(false)
			RawBatch.Note.FOCUS_IN:
				_focus_in()
				_focus_signals.append(true)
	_note_mouse_travel(stamp)
	_check_capture_timeout(stamp)
	_follow_live_context(stamp)
	_resolve_pointer()
	_work_out_move_and_look()
	_work_out_navigate(stamp)
	if _context_changed:
		context_changed.emit(_context)
	if _capture_ended_owed:
		_capture_ended_owed = false
		capture_ended.emit(_capture)  # the system's own record: copy what is kept
	for gained: bool in _focus_signals:
		if gained:
			focus_regained.emit()
		else:
			focus_lost.emit()
	for returned: bool in _pad_signals:
		if returned:
			controller_returned.emit()
		else:
			controller_lost.emit()
	if _arrival_now:
		input_arrived_after_loss.emit()
	var owed: int = _bindings_owed
	_bindings_owed = 0
	for _change_index: int in owed:
		bindings_changed.emit()
	if _device != _device_at_start:
		device_changed.emit(_device)
	if _click_guard > 0:
		_click_guard -= 1


## Game flow's `top_changed` (an R listener, ADR-0009 Decision 6): records the top's context and
## nothing else; `read_input` applies it at the next input step.
func _on_top_changed(top: TopState) -> void:
	_pending_context = top.context


## Tells the system a Capture is live, so the active device holds still (rule 9). Capture calls
## it when it goes live and when it ends.
func set_capture_live(live: bool) -> void:
	_capture_live = live


## The adapter the kit holds (architecture 6.2): Text entry, Capture and the letter board. A new
## adapter each call; it holds the system, the system does not hold it.
func requests() -> InputRequests:
	return _Requests.new(self)


## Only stores the options for the next `read_input`: no signal, no engine call.
func set_options(options: InputOptions) -> void:
	_pending_options = options


## Sets one slot under rule 7 (ADR-0009 Decision 9) and fills `out` at once; an applied change
## emits `bindings_changed` at the next `read_input`. The kit's direct change; Capture uses it too.
func set_slot(action: StringName, device: InputCode.DeviceKind, index: int, codes: Array[int], out: RebindResult) -> void:
	_bindings.set_slot(action, device, index, codes, out)
	if out.outcome != RebindResult.Outcome.REFUSED and _bindings.revision() != _revision_seen:
		_revision_seen = _bindings.revision()
		_bindings_owed += 1


## Puts `action`'s slots back to their defaults through rule 7.
func reset_action_bindings(action: StringName) -> void:
	_bindings.reset_action(action)
	_note_reset()


## Puts every slot on `device` back to its default.
func reset_device_bindings(device: InputCode.DeviceKind) -> void:
	_bindings.reset_device(device)
	_note_reset()


## Puts every binding back to its default.
func reset_all_bindings() -> void:
	_bindings.reset_all()
	_note_reset()


## True when Capture would accept `action`'s slot `slot_index` (1 or 2) on `device`, whatever the
## live context: the action exists, the slot is real, and it is not a keyboard slot of an action
## whose keyboard slots are fixed (`delete`'s). The bindings screen offers only these slots.
func capturable(action: StringName, device: InputCode.DeviceKind, slot_index: int) -> bool:
	if not _bindings.has_action(action) or slot_index < 1 or slot_index > 2:
		return false
	return not (device == InputCode.DeviceKind.KEYS_MOUSE and Bindings.FIXED_KEYS_ACTIONS.has(action))


## Fills `out` with one slot (`index` 1 or 2) of `action` on `device`, for the bindings screen.
func bound_slot(action: StringName, device: InputCode.DeviceKind, index: int, out: Array[int]) -> void:
	_bindings.slot(action, device, index, out)


# One reset is one change, whatever it touched; a reset that changed nothing emits nothing.
func _note_reset() -> void:
	if _bindings.revision() != _revision_seen:
		_revision_seen = _bindings.revision()
		_bindings_owed += 1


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
	return _latched.has(action) or (_holders.get(action, 0) > 0 and not _toggle_mode.has(action))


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
	return _device


func active_pad() -> int:
	return _pad if _device == InputCode.DeviceKind.PAD else -1


func nav_repeat_interval() -> float:
	return _tuning.nav_repeat_interval if _tuning != null else 0.0


func live_context() -> StringName:
	return _context


func pointer(out: PointerState) -> void:
	out.mode = _pointer_state
	out.position = _pointer_position


func pointer_buttons(out: Array[PointerButton]) -> void:
	out.clear()
	for index: int in _button_count:
		out.append(_buttons[index])


func bound_inputs(action: StringName, device: InputCode.DeviceKind, out: Array[int]) -> void:
	_bindings.bound(action, device, out)


func printed_key(code: int) -> Key:
	if InputCode.kind_of(code) != InputCode.Kind.KEY:
		return KEY_NONE
	return _host.printed_key((code & 0xFFFFFF) as Key)


func capture_state(out: CaptureState) -> void:
	out.phase = _capture.phase
	out.action = _capture.action
	out.device = _capture.device
	out.slot = _capture.slot
	out.direction = _capture.direction
	out.seconds_left = _capture.seconds_left
	out.wrong_device = _capture.wrong_device
	out.refusal = _capture.refusal
	out.result = _capture.result


func any_meaningful_input() -> bool:
	return false


func _handle_event(event: InputEvent, stamp: float) -> void:
	var device: int = InputCode.device_kind_of_event(event)
	if device == InputCode.NO_DEVICE:
		return
	var kind: InputCode.DeviceKind = device as InputCode.DeviceKind
	var pad: int = event.device if kind == InputCode.DeviceKind.PAD else -1
	if not _focused and kind != InputCode.DeviceKind.PAD:
		return  # key and mouse events are discarded while the window is out of focus
	if event is InputEventKey:
		var key_event: InputEventKey = event
		if key_event.physical_keycode == KEY_NONE:
			return
		if key_event.echo:
			_note_echo(key_event)
			return
		if key_event.pressed:
			_switch_to(InputCode.DeviceKind.KEYS_MOUSE, -1)
		var key_code: int = InputCode.key(key_event.physical_keycode, key_event.location)
		var fires: bool = _overlay != TEXT_ENTRY or _text_fire_keys.has(key_code)  # the field's keys fire nothing
		_change(key_code, key_event.pressed, kind, pad, stamp, fires)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event, stamp)
	elif event is InputEventJoypadButton:
		var button: InputEventJoypadButton = event
		if button.pressed:
			_switch_to(InputCode.DeviceKind.PAD, pad)
		_change(InputCode.pad_button(button.button_index), button.pressed, kind, pad, stamp)
	elif event is InputEventJoypadMotion:
		_handle_axis(event, kind, pad, stamp)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event)


# Stores the reading for its pad, switches the device by formula 7's stick half, then moves every
# button that rides on this axis (formula 5). A stick's directions all follow its length, so both
# axes of the stick are looked at.
func _handle_axis(event: InputEventJoypadMotion, kind: InputCode.DeviceKind, pad: int, stamp: float) -> void:
	var axis: int = event.axis
	if axis < 0 or axis >= PAD_AXES:
		return
	var axes: Array[float] = _axes_of(pad)
	axes[axis] = event.axis_value
	if _tuning == null:
		return
	if axis >= JOY_AXIS_TRIGGER_LEFT:
		var raw: float = maxf(event.axis_value, 0.0)
		_follow_pull(InputCode.pad_pull(event.axis, 1), raw, _tuning.trig_press, _tuning.trig_release, kind, pad, stamp, true)
		return
	var stick: int = axis >> 1
	var inner: float = _options.dz_inner_right if stick == 1 else _options.dz_inner_left
	var length: float = Vector2(axes[stick * 2], axes[stick * 2 + 1]).length()
	if InputFormulas.stick_switches(length, _tuning.switch_stick_min, inner):
		_switch_to(InputCode.DeviceKind.PAD, pad)
	var scaled: Vector2 = _scaled_of(axes, stick)
	if _capture_waiting() and _bindings.buttons_per_slot(_capture.action) > 1 and _capture_parts.is_empty() \
			and scaled.length() >= _tuning.capture_stick_min:
		_capture_stick(stick, kind)
	for half: int in 2:
		var stick_axis: int = stick * 2 + half
		var component: float = scaled.x if stick_axis == stick * 2 else scaled.y
		_follow_pull(InputCode.pad_pull(stick_axis as JoyAxis, -1), maxf(-component, 0.0), _tuning.stick_press, _tuning.stick_release, kind, pad, stamp, false)
		_follow_pull(InputCode.pad_pull(stick_axis as JoyAxis, 1), maxf(component, 0.0), _tuning.stick_press, _tuning.stick_release, kind, pad, stamp, false)


# `switches`: a pull going down switches the device (a trigger does, a stick direction leaves it to
# formula 7's stick half).
func _follow_pull(code: int, raw: float, press_at: float, release_at: float,
		kind: InputCode.DeviceKind, pad: int, stamp: float, switches: bool) -> void:
	var key: int = code + ((pad + 1) << PULL_PAD_SHIFT)
	var was_down: bool = _analog_down.get(key, false)
	var now_down: bool = InputFormulas.analog_down(raw, was_down,
			InputFormulas.as_event_float(press_at, _f32_box), InputFormulas.as_event_float(release_at, _f32_box))
	if now_down == was_down:
		return
	_analog_down[key] = now_down
	if now_down and switches:
		_switch_to(kind, pad)
	_change(code, now_down, kind, pad, stamp)


func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	_frame_travel += event.relative.length()
	if _pointer_state == PointerState.Mode.FREE:
		_pointer_position = event.position
	if not _bindings.fires_in(&"look", _context):
		return
	_bindings.bound(&"look", InputCode.DeviceKind.KEYS_MOUSE, _scratch)
	if _scratch.has(InputCode.mouse_motion()):
		_mouse_moved += event.relative


func _handle_mouse_button(event: InputEventMouseButton, stamp: float) -> void:
	var index: int = event.button_index
	if event.pressed and index != MOUSE_BUTTON_WHEEL_LEFT and index != MOUSE_BUTTON_WHEEL_RIGHT:
		_switch_to(InputCode.DeviceKind.KEYS_MOUSE, -1)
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
	if event.pressed and _click_guard > 0:
		_click_guard = 0
		_waiting[InputCode.mouse_button(event.button_index)] = true  # the click that brought focus back
	elif _wanted_pointer() == PointerState.Mode.FREE:
		_list_button(event, stamp)  # the kit's click (story 035); a held-back press is not listed
	if event.pressed and _context == &"exploring" and _wanted_pointer() == PointerState.Mode.FREE:
		return  # a click on the interface, not an `attack` or `quick_spell` (rule 10)
	_change(InputCode.mouse_button(event.button_index), event.pressed, InputCode.DeviceKind.KEYS_MOUSE, -1, stamp)


# Lists one button press or release of the free pointer in this frame's reused records, its
# `order` counted with the frame's ActionEvents (input story 035).
func _list_button(event: InputEventMouseButton, stamp: float) -> void:
	if _button_count == _buttons.size():
		_buttons.append(PointerButton.new())
	var record: PointerButton = _buttons[_button_count]
	record.button = event.button_index
	record.kind = PointerButton.Kind.PRESSED if event.pressed else PointerButton.Kind.RELEASED
	record.position = event.position
	record.stamp = stamp
	record.order = _arrivals
	_arrivals += 1
	_button_count += 1


# One input goes down or up. A second input pressed while the action is held is no second press.
# An input that fires nothing here (Blocked, Watching, bound to nothing) is still noted as down,
# so rule 17 can make it wait when the context changes.
# `fires` false: the input is tracked (held, Waiting, the active device) but drives no action.
func _change(code: int, down: bool, device: InputCode.DeviceKind, pad: int, stamp: float, fires: bool = true) -> void:
	if not _focused:
		if down:
			_pad_down_out[code] = true  # only pad inputs get here: noted, fires nothing
		else:
			_pad_down_out.erase(code)
		return
	if down:
		if not _held.has(code):
			_press_count += 1
			_held[code] = _press_count
			if _capture_waiting():
				_capture_take(code, device, stamp)
	else:
		_held.erase(code)
	if down:
		if fires and not _waiting.has(code) and _bindings.fires_in(&"navigate", _context):
			var tapped: ActionEvent.Dir = _nav_dir_of(code)
			if tapped != ActionEvent.Dir.NONE:
				_nav_tap = tapped
		if _down_by.has(code) or _waiting.has(code):
			return
		var action: StringName = _bindings.action_for(_context, code) if fires else &""
		if action == &"" or not _is_button(action):
			_down_by[code] = &""
			return
		_down_by[code] = action
		var held: int = _holders.get(action, 0)
		_holders[action] = held + 1
		if held == 0:
			if _options.toggles.has(action) or _latched.has(action):
				_toggle_mode[action] = true
				if _latched.erase(action):
					_pressed_at.erase(action)
					_emit(action, ActionEvent.Kind.RELEASED, device, pad, stamp)
					return
				_latched[action] = true
			_pressed_at[action] = stamp
			_press_device[action] = device
			_press_pad[action] = pad
			_emit(action, ActionEvent.Kind.PRESSED, device, pad, stamp)
	else:
		_blind.erase(code)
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
			if _toggle_mode.erase(released):
				return  # a toggle's release changes nothing; the next press flips it
			_pressed_at.erase(released)
			_emit(released, ActionEvent.Kind.RELEASED, device, pad, stamp)


# Rule 17: on a change of live context every Down action gives CANCELLED first, and every input
# that was down waits until it is let go. Only `move`, `look` and `scroll` (later stories) read
# held inputs at once, from their own state.
func _apply_context(stamp: float, wanted: StringName) -> void:
	_cancel_every_down_action(stamp)
	for code: int in _down_by:
		_waiting[code] = true
	_down_by.clear()
	_context = wanted
	_context_changed = true
	_nav_dir = ActionEvent.Dir.NONE
	_nav_stick_waiting = _nav_stick_down


# Every Down action gives CANCELLED, a toggled one too, and its state is forgotten. The inputs
# that held them are the caller's to forget or make wait.
func _cancel_every_down_action(stamp: float) -> void:
	for action: StringName in _holders:
		if int(_holders[action]) > 0 and not _toggle_mode.has(action):
			_emit(action, ActionEvent.Kind.CANCELLED, _press_device[action] as InputCode.DeviceKind, _press_pad[action], stamp)
	for action: StringName in _latched:
		_emit(action, ActionEvent.Kind.CANCELLED, _press_device[action] as InputCode.DeviceKind, _press_pad[action], stamp)
	_latched.clear()
	_toggle_mode.clear()
	_holders.clear()
	_pressed_at.clear()


func _is_button(action: StringName) -> bool:
	return _bindings.is_button(action)


func _emit(action: StringName, kind: ActionEvent.Kind, device: InputCode.DeviceKind, pad: int, stamp: float) -> void:
	if _count == _events.size():
		_events.append(ActionEvent.new())
	var event: ActionEvent = _events[_count]
	event.action = action
	event.kind = kind
	event.stamp = stamp
	event.order = _arrivals
	_arrivals += 1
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
	if not _focused:
		return  # nothing moves or looks while the window is out of focus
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
	var seqs: Array[int] = _seqs
	seqs.fill(0)
	for device: int in 2:
		for slot_index: int in SLOTS:
			_bindings.slot(action, device as InputCode.DeviceKind, slot_index, _scratch)
			if _scratch.size() != 4:
				continue
			for index: int in 4:
				if not _blind.has(_scratch[index]):
					seqs[index] = maxi(seqs[index], int(_held.get(_scratch[index], 0)))
	var x: int = InputFormulas.key_axis(seqs[2], seqs[3])
	var y: int = InputFormulas.key_axis(seqs[0], seqs[1])
	return Vector2(x, y).normalized()


# The direction of the longest stick bound to `action`, times formula 2's result.
func _stick_shaped(action: StringName, curve_exp: float) -> Vector2:
	var best: Vector2 = Vector2.ZERO
	if _tuning == null:
		return best
	for slot_index: int in SLOTS:
		_bindings.slot(action, InputCode.DeviceKind.PAD, slot_index, _scratch)
		if _scratch.size() != 1 or InputCode.kind_of(_scratch[0]) != InputCode.Kind.PAD_STICK:
			continue
		var scaled: Vector2 = _longest_scaled(_scratch[0] & 1)
		var shaped: Vector2 = scaled.normalized() * InputFormulas.stick_shaped(scaled.length(), curve_exp)
		if shaped.length() > best.length():
			best = shaped
	return best


# The raw readings of `pad`, made on first sight (only here is anything allocated for a pad).
func _axes_of(pad: int) -> Array[float]:
	if not _pad_axes.has(pad):
		var fresh: Array[float] = []
		fresh.resize(PAD_AXES)
		fresh.fill(0.0)
		_pad_axes[pad] = fresh
	return _pad_axes[pad]


# Formula 1 for `stick` (0 left, 1 right) of one pad's readings: its direction times its scaled length.
func _scaled_of(axes: Array[float], stick: int) -> Vector2:
	var raw: Vector2 = Vector2(axes[stick * 2], axes[stick * 2 + 1])
	var inner: float = _options.dz_inner_right if stick == 1 else _options.dz_inner_left
	return raw.normalized() * InputFormulas.stick_scaled(raw.length(), inner, _tuning.dz_outer)


# The longest scaled `stick` across every pad seen (ADR-0009 Decision 5: the longest stick wins).
func _longest_scaled(stick: int) -> Vector2:
	var best: Vector2 = Vector2.ZERO
	for pad: int in _pad_axes:
		var axes: Array[float] = _pad_axes[pad]
		var scaled: Vector2 = _scaled_of(axes, stick)
		if scaled.length() > best.length():
			best = scaled
	return best


# ---- the active device (rule 9, formula 7) ----

# Meaningful input from `kind` (and `pad`): the active device follows it, except during Capture.
func _switch_to(kind: InputCode.DeviceKind, pad: int) -> void:
	if not _focused:
		return
	if _arrival_owed:  # after a controller loss the first meaningful input, from any device, ends it
		_arrival_owed = false
		_arrival_now = true
	if _capture_live:
		return
	_device = kind
	if kind == InputCode.DeviceKind.PAD:
		_pad = pad


# Formula 7's mouse half: this step's travel joins the ring, entries older than `switch_window`
# leave it, and the sum inside the window is compared with `switch_mouse_min`.
func _note_mouse_travel(stamp: float) -> void:
	if _tuning == null:
		return
	if _frame_travel > 0.0:
		if _travel_size == _travel_times.size():
			_travel_head = (_travel_head + 1) % _travel_times.size()
			_travel_size -= 1
		var at: int = (_travel_head + _travel_size) % _travel_times.size()
		_travel_times[at] = stamp
		_travel_dists[at] = _frame_travel
		_travel_size += 1
	while _travel_size > 0 and stamp - _travel_times[_travel_head] > _tuning.switch_window:
		_travel_head = (_travel_head + 1) % _travel_times.size()
		_travel_size -= 1
	var travel: float = 0.0
	for offset: int in _travel_size:
		travel += _travel_dists[(_travel_head + offset) % _travel_times.size()]
	if _capture_waiting():
		_capture_mouse(stamp)
	if InputFormulas.mouse_switches(travel, _tuning.switch_mouse_min):
		_switch_to(InputCode.DeviceKind.KEYS_MOUSE, -1)


# ---- the pointer (rule 10, States and Transitions 3, ADR-0009 Decision 12) ----

# The state the pointer should be in now, from the device, the context and `free_pointer`.
func _wanted_pointer() -> PointerState.Mode:
	if not _focused:
		return PointerState.Mode.LET_GO
	if _device == InputCode.DeviceKind.PAD or _context == &"watching" or _context == &"blocked":
		return PointerState.Mode.HIDDEN
	if _context == &"exploring":
		return PointerState.Mode.FREE if is_down(&"free_pointer") else PointerState.Mode.LOOKING
	return PointerState.Mode.FREE


# Once a step, after the events: moves the pointer state, gives the host its mouse mode on a change
# (a warp to the centre going from Looking to Free), and drops the mouse motion of a step that is
# not Looking or that enters Looking, so a warp or a capture jump never turns the view.
func _resolve_pointer() -> void:
	var wanted: PointerState.Mode = _wanted_pointer()
	var before: PointerState.Mode = _pointer_state
	_pointer_state = wanted
	if _host != null:
		var mode: Input.MouseMode = _mouse_mode_for(wanted)
		if mode != _mouse_mode_set:
			_mouse_mode_set = mode
			_host.set_pointer_mode(mode)
		if before == PointerState.Mode.LOOKING and wanted == PointerState.Mode.FREE:
			_pointer_position = _host.window_centre()
			_host.warp_pointer(_pointer_position)
	if wanted != PointerState.Mode.LOOKING or before != PointerState.Mode.LOOKING:
		_mouse_moved = Vector2.ZERO


func _mouse_mode_for(state: PointerState.Mode) -> Input.MouseMode:
	match state:
		PointerState.Mode.LOOKING:
			return Input.MOUSE_MODE_CAPTURED
		PointerState.Mode.LET_GO:
			return Input.MOUSE_MODE_VISIBLE
		_:
			return Input.MOUSE_MODE_CONFINED_HIDDEN if _host.window_fills_screen() else Input.MOUSE_MODE_HIDDEN


# ---- navigate (rule 12, formula 8) ----

# The direction of `code` among `navigate`'s four-button slots (up, down, left, right), else NONE.
func _nav_dir_of(code: int) -> ActionEvent.Dir:
	for device: int in 2:
		for slot_index: int in SLOTS:
			_bindings.slot(&"navigate", device as InputCode.DeviceKind, slot_index, _scratch)
			if _scratch.size() == 4:
				var at: int = _scratch.find(code)
				if at >= 0:
					return NAV_DIRS[at]
	return ActionEvent.Dir.NONE


# The stick `navigate` is bound to (0 left, 1 right), or -1.
func _nav_stick_index() -> int:
	for slot_index: int in SLOTS:
		_bindings.slot(&"navigate", InputCode.DeviceKind.PAD, slot_index, _scratch)
		if _scratch.size() == 1 and InputCode.kind_of(_scratch[0]) == InputCode.Kind.PAD_STICK:
			return _scratch[0] & 1
	return -1


# One of four directions from a push: the larger absolute axis, vertical on a tie.
func _dir_of_vector(push: Vector2) -> ActionEvent.Dir:
	if absf(push.x) > absf(push.y):
		return ActionEvent.Dir.RIGHT if push.x > 0.0 else ActionEvent.Dir.LEFT
	return ActionEvent.Dir.DOWN if push.y > 0.0 else ActionEvent.Dir.UP


# The direction held now: keys, D-pad (Waiting inputs left out) and the stick compared, the
# strongest first, keys before D-pad before stick on a tie. Fills `_nav_device` and `_nav_pad`.
func _held_nav_direction() -> ActionEvent.Dir:
	var best: ActionEvent.Dir = ActionEvent.Dir.NONE
	var best_strength: float = 0.0
	for device: int in 2:
		for slot_index: int in SLOTS:
			_bindings.slot(&"navigate", device as InputCode.DeviceKind, slot_index, _scratch)
			if _scratch.size() != 4:
				continue
			var seqs: Array[int] = _seqs
			seqs.fill(0)
			for index: int in 4:
				if not _waiting.has(_scratch[index]):
					seqs[index] = int(_held.get(_scratch[index], 0))
			var push: Vector2 = Vector2(InputFormulas.key_axis(seqs[2], seqs[3]), InputFormulas.key_axis(seqs[0], seqs[1]))
			if push != Vector2.ZERO and best_strength < 1.0:
				best = _dir_of_vector(push)
				best_strength = 1.0
				_nav_device = device as InputCode.DeviceKind
				_nav_pad = _pad if device == InputCode.DeviceKind.PAD else -1
	var stick: int = _nav_stick_index()
	if stick >= 0 and _nav_stick_down and not _nav_stick_waiting:
		var scaled: Vector2 = _longest_scaled(stick)
		var strength: float = maxf(absf(scaled.x), absf(scaled.y))
		if strength > best_strength:
			best = _dir_of_vector(scaled)
			_nav_device = InputCode.DeviceKind.PAD
			_nav_pad = _pad
	return best


# `navigate` from the state at the end of the batch: a new direction fires at once with `repeat`
# false, a hold repeats by formula 8 at most once a step, and a tap that came and went inside one
# step still fires once.
func _work_out_navigate(stamp: float) -> void:
	if _tuning == null:
		return
	var stick: int = _nav_stick_index()
	if stick >= 0:
		_nav_stick_down = InputFormulas.analog_down(_longest_scaled(stick).length(), _nav_stick_down,
				InputFormulas.as_event_float(_tuning.stick_press, _f32_box), InputFormulas.as_event_float(_tuning.stick_release, _f32_box))
	else:
		_nav_stick_down = false
	if _nav_stick_waiting and not _nav_stick_down:
		_nav_stick_waiting = false
	if not _focused or not _bindings.fires_in(&"navigate", _context):
		_nav_dir = ActionEvent.Dir.NONE
		return
	_nav_device = InputCode.DeviceKind.KEYS_MOUSE
	_nav_pad = -1
	var dir: ActionEvent.Dir = _held_nav_direction()
	if dir == ActionEvent.Dir.NONE:
		_nav_dir = ActionEvent.Dir.NONE
		if _nav_tap != ActionEvent.Dir.NONE:
			_emit_navigate(_nav_tap, false, _device, _pad if _device == InputCode.DeviceKind.PAD else -1, stamp)
		return
	if dir != _nav_dir:
		_nav_dir = dir
		_nav_start = stamp
		_nav_seen = 1
		_emit_navigate(dir, false, _nav_device, _nav_pad, stamp)
		return
	var due: int = InputFormulas.nav_fires(stamp - _nav_start, _tuning.nav_repeat_delay, _tuning.nav_repeat_interval)
	if due > _nav_seen:
		_nav_seen = due  # fires that fell due in the same step are dropped, never saved up
		_emit_navigate(dir, true, _nav_device, _nav_pad, stamp)


func _emit_navigate(dir: ActionEvent.Dir, repeat: bool, device: InputCode.DeviceKind, pad: int, stamp: float) -> void:
	_emit(&"navigate", ActionEvent.Kind.PRESSED, device, pad, stamp)
	var event: ActionEvent = _events[_count - 1]
	event.dir = dir
	event.repeat = repeat


# ---- focus and pads (rule 18, ADR-0009 Decisions 7 and 8) ----

# Focus out: every Down action gives CANCELLED, every key and mouse input is forgotten, and pad
# inputs still down are kept to wait on the return. Events after this note are dropped.
func _focus_out(stamp: float) -> void:
	if not _focused:
		return
	_cancel_every_down_action(stamp)
	_pad_down_out.clear()
	for code: int in _held:
		if InputCode.device_kind_of(code) == InputCode.DeviceKind.PAD:
			_pad_down_out[code] = true
	_held.clear()
	_down_by.clear()
	_waiting.clear()
	_blind.clear()
	_nav_dir = ActionEvent.Dir.NONE
	_click_guard = 0
	_focused = false


# Focus in: pad inputs down wait until let go; sticks count at once (their readings were kept);
# the first mouse press of this step or the next waits too.
func _focus_in() -> void:
	if _focused:
		return
	_focused = true
	for code: int in _pad_down_out:
		_hold_waiting(code)
	_pad_down_out.clear()
	_click_guard = 2


# `code` is down and fires nothing until it is let go; `move`, `look` and `navigate` ignore it.
func _hold_waiting(code: int) -> void:
	if not _held.has(code):
		_press_count += 1
		_held[code] = _press_count
	_waiting[code] = true
	_blind[code] = true


# An echo press of a key not known to be down means the press was missed (a key held through a
# focus return): it is down and Waiting.
func _note_echo(event: InputEventKey) -> void:
	if not event.pressed:
		return
	var code: int = InputCode.key(event.physical_keycode, event.location)
	if not _held.has(code):
		_hold_waiting(code)


# Polls the pads once a step. The active pad gone (while a pad is the active device) cancels every
# Down action, makes every held input wait, and announces `controller_lost` once; the device stays
# the controller. Another pad gone is forgotten without a word. A pad that comes while a loss is
# outstanding announces `controller_returned`; a new pad's buttons that read down wait.
func _poll_pads(stamp: float) -> void:
	if _host == null:
		return
	_host.connected_pads(_poll_scratch)
	if _poll_scratch == _known_pads:
		return  # nothing changed: nothing made
	var lost_pads: Array[int] = []
	for pad: int in _known_pads:
		if not _poll_scratch.has(pad):
			lost_pads.append(pad)
	var came_pads: Array[int] = []
	for pad: int in _poll_scratch:
		if not _known_pads.has(pad):
			came_pads.append(pad)
	if lost_pads.is_empty() and came_pads.is_empty():
		return
	for pad: int in lost_pads:
		_forget_pad(pad)
		if pad == _pad and _device == InputCode.DeviceKind.PAD:
			_cancel_every_down_action(stamp)
			_down_by.clear()
			for code: int in _held:
				_waiting[code] = true
				_blind[code] = true
			_nav_dir = ActionEvent.Dir.NONE
			_pad_loss_outstanding = true
			_arrival_owed = true
			_pad_signals.append(false)
	for pad: int in came_pads:
		_meet_pad(pad)
	_known_pads.assign(_poll_scratch)


# Drops a lost pad's stick readings and pulls.
func _forget_pad(pad: int) -> void:
	_pad_axes.erase(pad)
	for key: int in _analog_down.keys():
		if (key >> PULL_PAD_SHIFT) == pad + 1:
			_analog_down.erase(key)


# A pad is new to us: its buttons that read down wait, and after a loss the pad is the active one
# again (its index may differ, Validation 24).
func _meet_pad(pad: int) -> void:
	if _pad_loss_outstanding:
		_pad_loss_outstanding = false
		_pad_signals.append(true)
		if _device == InputCode.DeviceKind.PAD:
			_pad = pad
		for code: int in _held.keys():  # a button let go while the pad was away sent no release
			if InputCode.kind_of(code) == InputCode.Kind.PAD_BUTTON and not _host.pad_button_down(pad, (code & 0xFFFFFF) as JoyButton):
				_held.erase(code)
				_waiting.erase(code)
				_blind.erase(code)
	for button: int in JOY_BUTTON_SDL_MAX:
		if _host.pad_button_down(pad, button as JoyButton):
			_hold_waiting(InputCode.pad_button(button as JoyButton))


# ---- overlays and Capture (ADR-0009 Decisions 6 and 9; GDD rule 8, States and Transitions 1) ----

# Step 1 of `read_input`: a granted overlay goes live; a base change ends the overlay first, as
# cancelled; an asked-for cancel ends Capture.
func _step_overlays(stamp: float) -> void:
	_board_open = _pending_board
	if _pending_overlay != &"":
		_start_overlay(stamp)
	if _text_end_owed:
		_text_end_owed = false
		if _overlay == TEXT_ENTRY:
			_end_overlay(CaptureState.Phase.CANCELLED)
	if _pending_context != _base:
		if _overlay != &"":
			_end_overlay(CaptureState.Phase.CANCELLED)
		_base = _pending_context
	if _overlay_cancel_owed:
		_overlay_cancel_owed = false
		if _overlay == CAPTURE:
			_end_overlay(CaptureState.Phase.CANCELLED)


func _start_overlay(stamp: float) -> void:
	_overlay = _pending_overlay
	_pending_overlay = &""
	if _overlay == CAPTURE:
		_capture.phase = CaptureState.Phase.WAITING
		_capture.action = _pending_capture_action
		_capture.device = _pending_capture_device
		_capture.slot = _pending_capture_slot
		_capture.direction = 0 if _bindings.buttons_per_slot(_capture.action) == 1 else 1
		_capture.seconds_left = _tuning.capture_timeout
		_capture.wrong_device = false
		_capture.refusal = null
		_capture.result = null
		_capture_parts.clear()
		_capture_started = stamp
		_capture_still_at = -1.0
		set_capture_live(true)


# Ends the live overlay; for Capture, with `phase`, and `capture_ended` is owed to this step.
func _end_overlay(phase: CaptureState.Phase) -> void:
	if _overlay == CAPTURE:
		_capture.phase = phase
		if phase == CaptureState.Phase.TIMED_OUT:
			_capture.seconds_left = 0.0
		_capture_ended_owed = true
		set_capture_live(false)
	elif _overlay == TEXT_ENTRY and _reader != null:
		_reader.set_key_passthrough(false, _taken_keys)
	_overlay = &""


# The live context: the overlay, else Menu while a letter board is open, else the base.
func _live_wanted() -> StringName:
	if _overlay != &"":
		return _overlay
	return MENU if _board_open else _base


# Decision 2's taken set: set 1, the keys bound on the keyboard (slots and reserved) to the actions
# that fire in Text entry, less those whose keyboard slots are fixed (`delete`), that type nothing;
# then set 2, the focus-walk keys.
func _rebuild_taken() -> void:
	_taken_revision = _bindings.revision()
	_text_fire_keys.clear()
	_bindings.actions_in(TEXT_ENTRY, _scratch_actions)
	for action: StringName in _scratch_actions:
		if Bindings.FIXED_KEYS_ACTIONS.has(action):
			continue
		_bindings.bound(action, InputCode.DeviceKind.KEYS_MOUSE, _scratch)
		for code: int in _scratch:
			if InputCode.kind_of(code) == InputCode.Kind.KEY and not _host.types_character((code & 0xFFFFFF) as Key) \
					and not _text_fire_keys.has(code):
				_text_fire_keys.append(code)
	_taken_keys.assign(_text_fire_keys)
	for walk: Key in TEXT_ENTRY_WALK_KEYS:
		_taken_keys.append(InputCode.key(walk))


# Applies rule 17 when the live context is not what it should be.
func _follow_live_context(stamp: float) -> void:
	var wanted: StringName = _live_wanted()
	if wanted != _context:
		_apply_context(stamp, wanted)


func _capture_waiting() -> bool:
	return _overlay == CAPTURE and _capture.phase == CaptureState.Phase.WAITING


# A button-like input went down during Capture (rule 8): a reserved input cancels; the other device
# is noted and ignored; an input the action may not hold, or one given to an earlier direction, is
# refused and Capture goes on; otherwise it is the slot, or one direction of it.
func _capture_take(code: int, device: InputCode.DeviceKind, stamp: float) -> void:
	if _bindings.is_reserved(code):
		_end_overlay(CaptureState.Phase.CANCELLED)
		return
	if device != _capture.device:
		_capture.wrong_device = true
		return
	var needed: int = _bindings.buttons_per_slot(_capture.action)
	if needed > 1 and _is_stick_pull(code):
		return  # a stick on an axis action is taken whole, past capture_stick_min
	var why: RebindResult.Why = _bindings.input_fault(_capture.action, code)
	if why != RebindResult.Why.NONE:
		_capture_refuse(why, code)
		return
	if needed == 1:
		_capture_apply([code] as Array[int])
		return
	if needed == 2 and InputCode.kind_of(code) == InputCode.Kind.WHEEL:
		_capture_apply([InputCode.wheel(-1), InputCode.wheel(1)] as Array[int])
		return
	if _capture_parts.has(code):
		_capture_refuse(RebindResult.Why.REPEATED_DIRECTION, code)
		return
	_capture_parts.append(code)
	_capture_started = stamp  # the count starts again from each direction taken
	if _capture_parts.size() == needed:
		_capture_apply(_capture_parts.duplicate())
	else:
		_capture.direction = _capture_parts.size() + 1


# A stick pushed past `capture_stick_min` on an axis action: the whole stick.
func _capture_stick(stick: int, device: InputCode.DeviceKind) -> void:
	if device != _capture.device:
		_capture.wrong_device = true
		return
	_capture_apply([InputCode.pad_stick(stick)] as Array[int])


# Mouse travel during Capture counts from the first still step (the start step included), and
# past formula 7's threshold it is the mouse's movement: taken for `look`, refused otherwise.
func _capture_mouse(stamp: float) -> void:
	if _frame_travel == 0.0:
		if _capture_still_at < 0.0:
			_capture_still_at = stamp
		return
	if _capture_still_at < 0.0:
		return
	var travel: float = 0.0
	for offset: int in _travel_size:
		var at: int = (_travel_head + offset) % _travel_times.size()
		if _travel_times[at] > _capture_still_at:
			travel += _travel_dists[at]
	if not InputFormulas.mouse_switches(travel, _tuning.switch_mouse_min):
		return
	_capture_still_at = -1.0  # a refusal is said once; the mouse must be still again
	if _capture.device != InputCode.DeviceKind.KEYS_MOUSE:
		_capture.wrong_device = true
		return
	var code: int = InputCode.mouse_motion()
	var why: RebindResult.Why = _bindings.input_fault(_capture.action, code)
	if why == RebindResult.Why.NONE and (_bindings.buttons_per_slot(_capture.action) != 4 or not _capture_parts.is_empty()):
		why = RebindResult.Why.NOT_FOR_ACTION
	if why != RebindResult.Why.NONE:
		_capture_refuse(why, code)
		return
	_capture_apply([code] as Array[int])


# Capture's end by time: `capture_timeout` after its start or its last direction taken.
func _check_capture_timeout(stamp: float) -> void:
	if not _capture_waiting():
		return
	var left: float = _tuning.capture_timeout - (stamp - _capture_started)
	if left <= 0.0:
		_end_overlay(CaptureState.Phase.TIMED_OUT)
	else:
		_capture.seconds_left = left


# Every captured input together, through rule 7 whole or not at all.
func _capture_apply(codes: Array[int]) -> void:
	set_slot(_capture.action, _capture.device, _capture.slot, codes, _capture_result)
	_capture.result = _capture_result
	_end_overlay(CaptureState.Phase.DONE)


func _capture_refuse(why: RebindResult.Why, code: int) -> void:
	_capture_refusal.outcome = RebindResult.Outcome.REFUSED
	_capture_refusal.why = why
	_capture_refusal.other_action = &""
	_capture.refusal = _capture_refusal
	_logger.info(&"input", "capture of %s refused %s (%s)" % [_capture.action, InputCode.to_text(code), RebindResult.Why.keys()[why]])


# True when `code` is a stick direction's pull (formula 5), not a trigger's.
func _is_stick_pull(code: int) -> bool:
	if InputCode.kind_of(code) != InputCode.Kind.PAD_PULL:
		return false
	for axis: int in JOY_AXIS_TRIGGER_LEFT:
		if code == InputCode.pad_pull(axis as JoyAxis, -1) or code == InputCode.pad_pull(axis as JoyAxis, 1):
			return true
	return false


# `begin_capture` (the adapter's): over Menu only, no overlay live or granted, a real slot, and not
# a keyboard slot of an action whose keyboard slots are fixed. False and a log line otherwise.
func _ask_capture(action: StringName, device: InputCode.DeviceKind, slot_index: int) -> bool:
	var why: String = ""
	if _context != MENU:
		why = "the live context is %s, not menu" % _context
	elif _overlay != &"" or _pending_overlay != &"":
		why = "an overlay is live"
	elif not _bindings.has_action(action) or slot_index < 1 or slot_index > 2:
		why = "no such action or slot"
	elif not capturable(action, device, slot_index):
		why = "its keyboard slots are fixed"
	if why != "":
		_logger.info(&"input", "capture of %s refused: %s" % [action, why])
		return false
	_pending_overlay = CAPTURE
	_pending_capture_action = action
	_pending_capture_device = device
	_pending_capture_slot = slot_index
	return true


# `cancel_capture` (the adapter's): Capture ends as cancelled at the next step.
func _ask_cancel_capture() -> void:
	if _overlay == CAPTURE or _pending_overlay == CAPTURE:
		_overlay_cancel_owed = true


# `begin_text_entry` (the adapter's): over Menu or Conversation, no overlay live or granted. The
# reader passes the field's keys from now on, before the next flush (Decision 2).
func _ask_text_entry() -> bool:
	var why: String = ""
	if not TEXT_ENTRY_FROM.has(_context):
		why = "the live context is %s" % _context
	elif _overlay != &"" or _pending_overlay != &"":
		why = "an overlay is live"
	if why != "":
		_logger.info(&"input", "text entry refused: %s" % why)
		return false
	_pending_overlay = TEXT_ENTRY
	_text_end_owed = false
	_rebuild_taken()
	if _reader != null:
		_reader.set_key_passthrough(true, _taken_keys)
	return true


# `end_text_entry` (the adapter's): the reader takes every key again at once; the context returns at
# the next step.
func _ask_end_text_entry() -> void:
	if _overlay != TEXT_ENTRY and _pending_overlay != TEXT_ENTRY:
		return
	_text_end_owed = true
	if _reader != null:
		_reader.set_key_passthrough(false, _taken_keys)


# `letter_board_opened` and `_closed` (the adapter's): applied at the next step.
func _ask_letter_board(open: bool) -> void:
	_pending_board = open


# The adapter `requests()` gives: forwards each request to the system.
class _Requests extends InputRequests:
	var _system: InputSystem

	func _init(system: InputSystem) -> void:
		_system = system

	func begin_text_entry() -> bool:
		return _system._ask_text_entry()

	func end_text_entry() -> void:
		_system._ask_end_text_entry()

	func letter_board_opened() -> void:
		_system._ask_letter_board(true)

	func letter_board_closed() -> void:
		_system._ask_letter_board(false)

	func begin_capture(action: StringName, device: InputCode.DeviceKind, slot_index: int) -> bool:
		return _system._ask_capture(action, device, slot_index)

	func cancel_capture() -> void:
		_system._ask_cancel_capture()
