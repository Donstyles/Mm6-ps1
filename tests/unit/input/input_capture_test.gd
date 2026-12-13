## Input story 024 (TR-input-005; GDD rule 8, AC-12, AC-25, AC-52, AC-60, AC-61; ADR-0009
## Decisions 6 and 9, Validation 6): Capture takes the next input of the slot's device, ignores the
## other device without restarting the count, times out on the interface clock, cancels on a
## reserved input or a base change, and applies four directions whole through `set_slot`.
extends "res://tests/support/test_case.gd"

const KEYS: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE
const PAD: InputCode.DeviceKind = InputCode.DeviceKind.PAD

var _rig: InputRig
var _asks: InputRequests
var _ended: Array = []  # the phase of each capture_ended, in order
var _changed: int = 0
var _state: CaptureState


func before_each() -> void:
	var options: InputOptions = InputOptions.new()
	options.look_sens_stick = 1.0
	_rig = InputRig.new(scene_root, InputDefs.shipped(), InputDefs.tuning(), options)
	_rig.system.capture_ended.connect(_on_capture_ended)
	_rig.system.bindings_changed.connect(_on_bindings_changed)
	_asks = _rig.system.requests()
	_ended = []
	_changed = 0
	_state = CaptureState.new()


func _on_capture_ended(state: CaptureState) -> void:
	_ended.append(state.phase)


func _on_bindings_changed() -> void:
	_changed += 1


func _slot(action: StringName, device: InputCode.DeviceKind, index: int) -> Array:
	var codes: Array[int] = []
	_rig.system.bound_slot(action, device, index, codes)
	var texts: Array = []
	for code: int in codes:
		texts.append(InputCode.to_text(code))
	return texts


func _read() -> CaptureState:
	_rig.system.capture_state(_state)
	return _state


# Menu, then Capture asked for and made live by one step. True when it was granted.
func _begin(action: StringName, device: InputCode.DeviceKind, index: int) -> bool:
	_rig.top(&"menu")
	_rig.frame()
	var granted: bool = _asks.begin_capture(action, device, index)
	_rig.frame()
	return granted


func _tap(key: Key) -> void:
	_rig.key(key, true)
	_rig.frame()
	_rig.key(key, false)
	_rig.frame()


func test_ac12_other_device_ignored_and_timeout_counts_from_the_start() -> void:
	assert_true(_begin(&"secondary", KEYS, 1))
	var started: float = _rig.now()
	assert_eq(_read().phase, CaptureState.Phase.WAITING)
	while _rig.now() - started < 2.0:
		_rig.frame()
	_rig.button(JOY_BUTTON_A, true)
	_rig.frame()
	assert_true(_read().wrong_device, "the pad button is noted as the other device")
	assert_eq(_read().phase, CaptureState.Phase.WAITING, "and ignored")
	_rig.button(JOY_BUTTON_A, false)
	while _rig.now() - started < 4.75:
		_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.WAITING, "still waiting at 4.75 s")
	assert_almost_eq(_read().seconds_left, 0.25, 0.0001, "the button did not restart the count")
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.TIMED_OUT, "ended 5 s after it started")
	assert_eq(_ended, [CaptureState.Phase.TIMED_OUT])
	assert_eq(_slot(&"secondary", KEYS, 1), ["key:F"], "nothing bound")
	assert_eq(_rig.system.live_context(), &"menu")
	assert_eq(_rig.system.active_device(), KEYS, "the device held still during Capture")


func test_ac12_escape_ends_another_capture_at_once_with_nothing_bound() -> void:
	assert_true(_begin(&"secondary", KEYS, 1))
	_rig.key(KEY_ESCAPE, true)
	var names: Array = _rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.CANCELLED)
	assert_eq(_ended, [CaptureState.Phase.CANCELLED])
	assert_eq(names, [], "Esc fires no back while it ends Capture")
	_rig.key(KEY_ESCAPE, false)
	assert_eq(_rig.frame(), [], "its release fires nothing in Menu")
	assert_eq(_slot(&"secondary", KEYS, 1), ["key:F"])
	assert_eq(_changed, 0)


func test_ac25_capture_asked_in_exploring_is_refused_with_a_log_line() -> void:
	_rig.top(&"exploring")
	_rig.frame()
	assert_false(_asks.begin_capture(&"use", KEYS, 1))
	assert_true(_rig.logged("capture"), "a line is logged")
	_rig.frame()
	assert_eq(_rig.system.live_context(), &"exploring")
	assert_eq(_read().phase, CaptureState.Phase.NONE)


func test_ac52_a_base_change_ends_capture_as_cancelled_in_that_frame() -> void:
	assert_true(_begin(&"secondary", KEYS, 1))
	assert_eq(_rig.system.live_context(), &"capture")
	_rig.top(&"exploring")
	_rig.key(KEY_G, true)
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.CANCELLED)
	assert_eq(_ended, [CaptureState.Phase.CANCELLED])
	assert_eq(_rig.system.live_context(), &"exploring", "in that frame")
	assert_eq(_slot(&"secondary", KEYS, 1), ["key:F"], "nothing bound")


func test_ac60_four_keys_into_moves_second_slot_are_applied_whole() -> void:
	assert_true(_begin(&"move", KEYS, 2))
	var directions: Array = [_read().direction]
	for key: Key in [KEY_I, KEY_K, KEY_J]:
		_tap(key)
		directions.append(_read().direction)
		assert_eq(_slot(&"move", KEYS, 2), ["key:Up", "key:Down", "key:Left", "key:Right"], "nothing applied part way")
	_rig.key(KEY_L, true)
	_rig.frame()
	assert_eq(directions, [1, 2, 3, 4], "up, down, left, right in turn")
	assert_eq(_read().phase, CaptureState.Phase.DONE)
	assert_eq(_read().result.outcome, RebindResult.Outcome.APPLIED)
	assert_eq(_slot(&"move", KEYS, 2), ["key:I", "key:K", "key:J", "key:L"])
	assert_eq(_slot(&"move", KEYS, 1), ["key:W", "key:S", "key:A", "key:D"])
	assert_eq(_ended, [CaptureState.Phase.DONE])
	assert_eq(_changed, 1, "one change")
	assert_eq(_rig.system.live_context(), &"menu")


func test_ac60_given_up_after_two_directions_leaves_the_slot_whole() -> void:
	assert_true(_begin(&"move", KEYS, 2))
	for key: Key in [KEY_I, KEY_K, KEY_J, KEY_L]:
		_tap(key)
	assert_true(_begin(&"move", KEYS, 2))
	_tap(KEY_U)
	_tap(KEY_O)
	_rig.key(KEY_ESCAPE, true)
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.CANCELLED)
	assert_eq(_slot(&"move", KEYS, 2), ["key:I", "key:K", "key:J", "key:L"])
	assert_eq(_changed, 1, "only the first capture changed anything")


func test_ac60_a_key_given_to_an_earlier_direction_is_refused_and_that_direction_waits() -> void:
	assert_true(_begin(&"move", KEYS, 2))
	_tap(KEY_I)
	_tap(KEY_I)
	assert_not_null(_read().refusal)
	assert_eq(_read().refusal.why, RebindResult.Why.REPEATED_DIRECTION)
	assert_eq(_read().direction, 2, "down still waits")
	assert_eq(_read().phase, CaptureState.Phase.WAITING)


func test_ac60_mouse_travel_on_move_is_refused_and_capture_goes_on() -> void:
	assert_true(_begin(&"move", KEYS, 2))
	_rig.interface_step = 0.05
	_rig.frame()
	_rig.mouse_move(Vector2(100.0, 0.0))
	_rig.frame()
	_rig.mouse_move(Vector2(100.0, 0.0))
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.WAITING, "Capture goes on")
	assert_not_null(_read().refusal)
	assert_eq(_read().refusal.why, RebindResult.Why.NOT_FOR_ACTION)
	assert_true(_rig.logged("move"), "the message names move")
	assert_eq(_slot(&"move", KEYS, 2), ["key:Up", "key:Down", "key:Left", "key:Right"])


func test_ac60_four_keys_on_look_give_rates() -> void:
	assert_true(_begin(&"look", KEYS, 2))
	for key: Key in [KEY_I, KEY_K, KEY_J, KEY_L]:
		_tap(key)
	assert_eq(_slot(&"look", KEYS, 2), ["key:I", "key:K", "key:J", "key:L"])
	_rig.top(&"exploring")
	_rig.frame()
	_rig.key(KEY_L, true)
	_rig.frame()
	var value: LookValue = LookValue.new()
	_rig.system.look(value)
	assert_almost_eq(value.rate.x, 1.0, 0.001)
	assert_almost_eq(value.rate.y, 0.0, 0.001)
	_rig.key(KEY_I, true)
	_rig.frame()
	_rig.system.look(value)
	assert_almost_eq(value.rate.x, 0.707, 0.001)
	assert_almost_eq(value.rate.y, -0.707, 0.001)


func test_ac61_navigate_takes_four_keys_and_refuses_the_mouse() -> void:
	assert_true(_begin(&"navigate", KEYS, 2))
	for key: Key in [KEY_I, KEY_K, KEY_J, KEY_L]:
		_tap(key)
	assert_eq(_slot(&"navigate", KEYS, 2), ["key:I", "key:K", "key:J", "key:L"])
	assert_true(_begin(&"navigate", KEYS, 2))
	_rig.interface_step = 0.05
	_rig.frame()
	_rig.mouse_move(Vector2(100.0, 0.0))
	_rig.frame()
	_rig.mouse_move(Vector2(100.0, 0.0))
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.WAITING)
	assert_eq(_read().refusal.why, RebindResult.Why.NOT_FOR_ACTION)
	assert_true(_rig.logged("navigate"))
	assert_eq(_slot(&"navigate", KEYS, 2), ["key:I", "key:K", "key:J", "key:L"])


func test_ac61_deletes_keyboard_slots_are_not_offered_and_a_direct_change_is_refused() -> void:
	_rig.top(&"menu")
	_rig.frame()
	assert_false(_asks.begin_capture(&"delete", KEYS, 1), "not offered for Capture")
	assert_false(_asks.begin_capture(&"delete", KEYS, 2))
	var result: RebindResult = RebindResult.new()
	_rig.system.set_slot(&"delete", KEYS, 1, [InputCode.from_text("key:X")] as Array[int], result)
	assert_eq(result.outcome, RebindResult.Outcome.REFUSED, "X refused (TYPING_KEY first, lead ruling 1)")
	assert_eq(_slot(&"delete", KEYS, 1), ["key:Backspace"])
	assert_true(_asks.begin_capture(&"delete", PAD, 1), "the pad slot is offered")


func test_ac61_look_captures_the_mouse_only_after_one_still_frame() -> void:
	_rig.top(&"menu")
	_rig.frame()
	assert_true(_asks.begin_capture(&"look", KEYS, 1))
	_rig.interface_step = 0.05
	_rig.mouse_move(Vector2(100.0, 0.0))
	_rig.frame()
	_rig.mouse_move(Vector2(100.0, 0.0))
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.WAITING, "no still frame yet: nothing captured")
	_rig.frame()
	_rig.mouse_move(Vector2(100.0, 0.0))
	_rig.frame()
	_rig.mouse_move(Vector2(100.0, 0.0))
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.DONE, "captured after one still frame")
	assert_eq(_slot(&"look", KEYS, 1), ["mouse:motion"])


func test_a_stick_push_past_capture_stick_min_captures_the_whole_stick() -> void:
	assert_true(_begin(&"navigate", PAD, 2))
	_rig.axis(JOY_AXIS_LEFT_X, 0.5)
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.WAITING, "under capture_stick_min")
	_rig.axis(JOY_AXIS_LEFT_X, 0.0)
	_rig.frame()
	_asks.cancel_capture()
	_rig.frame()
	assert_true(_begin(&"navigate", PAD, 1))
	_rig.axis(JOY_AXIS_LEFT_X, 0.9)
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.DONE)
	assert_eq(_read().result.outcome, RebindResult.Outcome.REFUSED, "the left stick is in the other slot")
	assert_eq(_read().result.why, RebindResult.Why.OTHER_SLOT)
	assert_eq(_slot(&"navigate", PAD, 1), ["pad:dpad_up", "pad:dpad_down", "pad:dpad_left", "pad:dpad_right"])


func test_cancel_capture_ends_it_at_the_next_step() -> void:
	assert_true(_begin(&"secondary", KEYS, 1))
	_asks.cancel_capture()
	assert_eq(_read().phase, CaptureState.Phase.WAITING, "a request takes effect at the next step")
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.CANCELLED)
	assert_eq(_ended, [CaptureState.Phase.CANCELLED])


func test_a_second_capture_while_one_is_live_is_refused() -> void:
	assert_true(_begin(&"secondary", KEYS, 1))
	assert_false(_asks.begin_capture(&"confirm", KEYS, 1))


func test_one_key_captured_into_a_button_slot_and_held_key_waits_in_menu() -> void:
	assert_true(_begin(&"secondary", KEYS, 1))
	_rig.key(KEY_G, true)
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.DONE)
	assert_eq(_read().direction, 0)
	assert_eq(_slot(&"secondary", KEYS, 1), ["key:G"])
	_rig.key(KEY_G, false)
	assert_eq(_rig.frame(), [], "the captured key is Waiting: its release fires nothing")
	_rig.key(KEY_G, true)
	assert_eq(_rig.frame(), ["secondary:0"], "pressed again it fires")


# ---- carried in from story 024 (input story 027's notes) ----

func test_capturable_answers_what_begin_capture_grants_for_every_shipped_slot() -> void:
	_rig.top(&"menu")
	_rig.frame()
	for def: ActionDef in InputDefs.shipped():
		for device: InputCode.DeviceKind in [KEYS, PAD]:
			for slot_index: int in [1, 2]:
				var offered: bool = _rig.system.capturable(def.id, device, slot_index)
				var granted: bool = _asks.begin_capture(def.id, device, slot_index)
				assert_eq(offered, granted, "%s %d slot %d" % [def.id, device, slot_index])
				if granted:
					_asks.cancel_capture()
					_rig.frame()
					_rig.frame()


func test_capturable_refuses_deletes_keyboard_slots_and_slots_that_do_not_exist() -> void:
	assert_false(_rig.system.capturable(&"delete", KEYS, 1), "delete's keyboard slots are fixed")
	assert_false(_rig.system.capturable(&"delete", KEYS, 2))
	assert_true(_rig.system.capturable(&"delete", PAD, 1), "its pad slot is offered")
	assert_true(_rig.system.capturable(&"confirm", KEYS, 2))
	assert_false(_rig.system.capturable(&"confirm", KEYS, 0), "no slot 0")
	assert_false(_rig.system.capturable(&"confirm", KEYS, 3), "no slot 3")
	assert_false(_rig.system.capturable(&"no_such_action", KEYS, 1))
	assert_true(_rig.system.capturable(&"secondary", KEYS, 1), "asked outside Menu: the slot, not the moment")


func test_a_button_action_takes_a_stick_direction_at_stick_press() -> void:
	var tuning: InputTuning = InputDefs.tuning()
	var inner: float = InputOptions.new().dz_inner_left
	var below: float = inner + (tuning.stick_press - 0.05) * (tuning.dz_outer - inner)
	var past: float = inner + (tuning.stick_press + 0.05) * (tuning.dz_outer - inner)
	assert_true(InputFormulas.stick_scaled(past, inner, tuning.dz_outer) < tuning.capture_stick_min,
			"the push is under capture_stick_min, so only stick_press can take it")
	assert_true(_begin(&"secondary", PAD, 2))
	_rig.axis(JOY_AXIS_LEFT_X, below)
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.WAITING, "under stick_press: nothing taken")
	_rig.axis(JOY_AXIS_LEFT_X, past)
	_rig.frame()
	assert_eq(_read().phase, CaptureState.Phase.DONE, "past stick_press: the direction is taken")
	assert_eq(_slot(&"secondary", PAD, 2), [InputCode.to_text(InputCode.pad_pull(JOY_AXIS_LEFT_X, 1))])
