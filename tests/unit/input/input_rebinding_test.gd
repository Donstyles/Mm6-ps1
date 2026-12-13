## Input story 023 (TR-input-005; GDD rule 7, AC-07 to AC-11, AC-46, AC-59; ADR-0009 Decision 9,
## Validation 5): `set_slot` swaps a clash, refuses what rule 7 forbids, resets per device, and
## each applied change emits `bindings_changed` once, in the next `read_input`. Also closes input
## story 009's AC-46 clause (`confirm` fires on the right face button in Conversation).
extends "res://tests/support/test_case.gd"

const KEYS: InputCode.DeviceKind = InputCode.DeviceKind.KEYS_MOUSE
const PAD: InputCode.DeviceKind = InputCode.DeviceKind.PAD

var _rig: InputRig
var _changed: int = 0
var _result: RebindResult


func before_each() -> void:
	_rig = InputRig.new(scene_root, InputDefs.shipped(), InputDefs.tuning(), InputOptions.new())
	_rig.system.bindings_changed.connect(_on_bindings_changed)
	_changed = 0
	_result = RebindResult.new()


func _on_bindings_changed() -> void:
	_changed += 1


# The codes of `texts`, in order.
func _codes(texts: Array) -> Array[int]:
	var out: Array[int] = []
	for text: String in texts:
		out.append(InputCode.from_text(text))
	return out


# One slot of `action` as text forms, for readable failures.
func _slot(action: StringName, device: InputCode.DeviceKind, index: int) -> Array:
	var codes: Array[int] = []
	_rig.system.bound_slot(action, device, index, codes)
	var texts: Array = []
	for code: int in codes:
		texts.append(InputCode.to_text(code))
	return texts


func _saved() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	_rig.system.saved_bindings(rows)
	return rows


# Presses and lets go of pad `button` in `context`; the press frame's events.
func _pad_tap(context: StringName, button: JoyButton) -> Array:
	_rig.top(context)
	_rig.frame()
	_rig.button(button, true)
	var names: Array = _rig.frame()
	_rig.button(button, false)
	_rig.frame()
	return names


func _key_tap(context: StringName, key: Key) -> Array:
	_rig.top(context)
	_rig.frame()
	_rig.key(key, true)
	var names: Array = _rig.frame()
	_rig.key(key, false)
	_rig.frame()
	return names


func test_ac07_use_given_the_left_mouse_button_swaps_with_attack_and_names_it() -> void:
	_rig.system.set_slot(&"use", KEYS, 1, _codes(["mouse:left"]), _result)

	assert_eq(_result.outcome, RebindResult.Outcome.SWAPPED)
	assert_eq(_result.other_action, &"attack", "the result names the action that moved")
	assert_eq(_slot(&"use", KEYS, 1), ["mouse:left"])
	assert_eq(_slot(&"attack", KEYS, 1), ["key:E"])
	assert_eq(_changed, 0, "no signal from a request")
	assert_eq(_key_tap(&"exploring", KEY_E), ["attack:0"], "E now fires attack")
	assert_eq(_changed, 1, "once, in the next read_input")


func test_ac08_an_empty_open_map_slot_given_attacks_only_input_is_refused_naming_attack() -> void:
	var before: Array[Dictionary] = _saved()

	_rig.system.set_slot(&"open_map", KEYS, 2, _codes(["mouse:left"]), _result)
	_rig.frame()

	assert_eq(_result.outcome, RebindResult.Outcome.REFUSED)
	assert_eq(_result.why, RebindResult.Why.ESSENTIAL)
	assert_eq(_result.other_action, &"attack")
	assert_eq(_saved(), before, "no binding has changed")
	assert_eq(_slot(&"attack", KEYS, 1), ["mouse:left"])
	assert_eq(_changed, 0)


func test_ac09_esc_and_the_menu_button_are_refused_and_keep_their_meanings() -> void:
	_rig.system.set_slot(&"use", KEYS, 1, _codes(["key:Escape"]), _result)
	var esc_why: RebindResult.Why = _result.why
	var esc_outcome: RebindResult.Outcome = _result.outcome
	_rig.system.set_slot(&"confirm", PAD, 1, _codes(["pad:start"]), _result)
	var start_why: RebindResult.Why = _result.why
	_rig.system.set_slot(&"open_map", PAD, 2, _codes(["pad:start"]), _result)
	var empty_slot_why: RebindResult.Why = _result.why

	assert_eq(esc_outcome, RebindResult.Outcome.REFUSED)
	assert_eq(esc_why, RebindResult.Why.RESERVED)
	assert_eq(start_why, RebindResult.Why.RESERVED)
	assert_eq(empty_slot_why, RebindResult.Why.RESERVED)
	assert_eq(_key_tap(&"exploring", KEY_ESCAPE), ["open_system_menu:0"])
	assert_eq(_pad_tap(&"exploring", JOY_BUTTON_START), ["open_system_menu:0"])
	assert_eq(_key_tap(&"watching", KEY_ESCAPE), ["open_system_menu:0"])
	assert_eq(_pad_tap(&"watching", JOY_BUTTON_START), ["open_system_menu:0"])
	for context: StringName in [&"menu", &"conversation", &"text_entry"]:
		assert_eq(_key_tap(context, KEY_ESCAPE), ["back:0"], "Esc is back in %s" % context)
		assert_eq(_pad_tap(context, JOY_BUTTON_START), ["back:0"], "Menu button is back in %s" % context)
	assert_eq(_changed, 0)


func test_ac10_keyboard_use_given_f_leaves_the_pad_and_menus_secondary_alone() -> void:
	_rig.system.set_slot(&"use", KEYS, 1, _codes(["key:F"]), _result)

	assert_eq(_result.outcome, RebindResult.Outcome.APPLIED, "no clash: use and secondary share no context")
	assert_eq(_result.other_action, &"")
	assert_eq(_slot(&"use", KEYS, 1), ["key:F"])
	assert_eq(_slot(&"use", PAD, 1), ["pad:a"])
	assert_eq(_slot(&"secondary", KEYS, 1), ["key:F"])
	assert_eq(_key_tap(&"menu", KEY_F), ["secondary:0"])
	assert_eq(_key_tap(&"exploring", KEY_F), ["use:0"])


func test_ac11_reset_keyboard_and_mouse_keeps_the_three_pad_changes() -> void:
	_rig.system.set_slot(&"use", KEYS, 2, _codes(["key:R"]), _result)
	_rig.system.set_slot(&"open_map", KEYS, 1, _codes(["key:N"]), _result)
	_rig.system.set_slot(&"hero_pick_1", KEYS, 2, _codes(["key:5"]), _result)
	_rig.system.set_slot(&"open_map", PAD, 2, _codes(["pad:x"]), _result)
	_rig.system.set_slot(&"hero_pick_1", PAD, 1, _codes(["pad:dpad_up"]), _result)
	_rig.system.set_slot(&"walk_slowly", PAD, 2, _codes(["pad:right_stick_click"]), _result)
	assert_eq(_saved().size(), 6, "three changes on each device")

	_rig.system.reset_device_bindings(KEYS)
	_rig.frame()

	var rows: Array[Dictionary] = _saved()
	assert_eq(rows.size(), 3)
	for row: Dictionary in rows:
		assert_eq(row["device"], "pad", "only the pad changes remain")
	assert_eq(_slot(&"open_map", KEYS, 1), ["key:M"])
	assert_eq(_slot(&"open_map", PAD, 2), ["pad:x"])
	assert_eq(_changed, 7, "six changes and one reset")


func test_ac46_pad_confirm_given_the_right_face_button_moves_back_in_every_shared_context() -> void:
	_rig.system.set_slot(&"confirm", PAD, 1, _codes(["pad:b"]), _result)

	assert_eq(_result.outcome, RebindResult.Outcome.SWAPPED)
	assert_eq(_result.other_action, &"back")
	assert_eq(_slot(&"confirm", PAD, 1), ["pad:b"])
	assert_eq(_slot(&"back", PAD, 1), ["pad:a"])
	assert_eq(_slot(&"use", PAD, 1), ["pad:a"], "use in Exploring keeps the bottom face button")
	for context: StringName in [&"menu", &"conversation", &"text_entry"]:
		assert_eq(_pad_tap(context, JOY_BUTTON_B), ["confirm:0"], "right face is confirm in %s" % context)
		assert_eq(_pad_tap(context, JOY_BUTTON_A), ["back:0"], "bottom face is back in %s" % context)
	assert_eq(_pad_tap(&"exploring", JOY_BUTTON_A), ["use:0"])


func test_ac59_tab_next_takes_backspace_silently_then_enter_is_refused_naming_delete() -> void:
	_rig.system.set_slot(&"tab_next", KEYS, 1, _codes(["key:Backspace"]), _result)
	var first: RebindResult.Outcome = _result.outcome
	var first_other: StringName = _result.other_action

	_rig.system.set_slot(&"tab_next", KEYS, 1, _codes(["key:Enter"]), _result)

	assert_eq(first, RebindResult.Outcome.APPLIED, "tab_next (Menu) and delete (Text entry) share no context")
	assert_eq(first_other, &"")
	assert_eq(_result.outcome, RebindResult.Outcome.REFUSED)
	assert_eq(_result.why, RebindResult.Why.NEW_CLASH)
	assert_eq(_result.other_action, &"delete")
	assert_eq(_slot(&"tab_next", KEYS, 1), ["key:Backspace"])
	assert_eq(_slot(&"confirm", KEYS, 1), ["key:Enter"])
	assert_eq(_slot(&"confirm", KEYS, 2), ["key:Space"])
	assert_eq(_slot(&"delete", KEYS, 1), ["key:Backspace"])
	assert_eq(_slot(&"delete", KEYS, 2), ["key:Delete"])
	_rig.frame()
	assert_eq(_changed, 1, "the applied change only")


func test_semicolon_on_delete_is_refused_as_a_typing_key_by_the_engine_host_headless() -> void:
	var bindings: Bindings = Bindings.new(InputDefs.shipped(), EngineInputHost.new(), Log.new(RecordingLogSink.new()))

	bindings.set_slot(&"delete", KEYS, 1, _codes(["key:Semicolon"]), _result)

	assert_eq(_result.outcome, RebindResult.Outcome.REFUSED)
	assert_eq(_result.why, RebindResult.Why.TYPING_KEY)
	var kept: Array[int] = []
	bindings.slot(&"delete", KEYS, 1, kept)
	assert_eq(kept, _codes(["key:Backspace"]))


func test_semicolon_on_delete_is_refused_as_a_typing_key_by_the_fake_host() -> void:
	_rig.host.typing_keys = [KEY_SEMICOLON]

	_rig.system.set_slot(&"delete", KEYS, 1, _codes(["key:Semicolon"]), _result)

	assert_eq(_result.why, RebindResult.Why.TYPING_KEY)
	assert_eq(_slot(&"delete", KEYS, 1), ["key:Backspace"])


func test_a_key_that_types_nothing_on_deletes_keyboard_slots_is_refused_as_fixed() -> void:
	_rig.system.set_slot(&"delete", KEYS, 2, _codes(["key:F5"]), _result)

	assert_eq(_result.outcome, RebindResult.Outcome.REFUSED)
	assert_eq(_result.why, RebindResult.Why.FIXED)
	assert_eq(_slot(&"delete", KEYS, 2), ["key:Delete"])


func test_an_input_in_the_actions_other_slot_is_refused() -> void:
	_rig.system.set_slot(&"confirm", KEYS, 1, _codes(["key:Space"]), _result)

	assert_eq(_result.why, RebindResult.Why.OTHER_SLOT)
	assert_eq(_slot(&"confirm", KEYS, 1), ["key:Enter"])


func test_inputs_the_action_may_not_hold_are_refused() -> void:
	_rig.system.set_slot(&"move", KEYS, 2, _codes(["mouse:motion"]), _result)
	var motion_on_move: RebindResult.Why = _result.why
	_rig.system.set_slot(&"walk_slowly", KEYS, 1, _codes(["wheel:up"]), _result)
	var wheel_on_held: RebindResult.Why = _result.why
	_rig.system.set_slot(&"use", PAD, 1, _codes(["key:E"]), _result)
	var key_on_pad: RebindResult.Why = _result.why

	assert_eq(motion_on_move, RebindResult.Why.NOT_FOR_ACTION)
	assert_eq(wheel_on_held, RebindResult.Why.NOT_FOR_ACTION)
	assert_eq(key_on_pad, RebindResult.Why.NOT_FOR_ACTION)


func test_a_repeated_direction_is_refused() -> void:
	_rig.system.set_slot(&"move", KEYS, 2, _codes(["key:I", "key:I", "key:J", "key:L"]), _result)

	assert_eq(_result.why, RebindResult.Why.REPEATED_DIRECTION)
	assert_eq(_slot(&"move", KEYS, 2), ["key:Up", "key:Down", "key:Left", "key:Right"])


func test_an_empty_slot_given_a_non_essential_actions_input_takes_it() -> void:
	_rig.system.set_slot(&"open_map", KEYS, 2, _codes(["key:1"]), _result)

	assert_eq(_result.outcome, RebindResult.Outcome.TAKEN)
	assert_eq(_result.other_action, &"hero_pick_1")
	assert_eq(_slot(&"hero_pick_1", KEYS, 1), [])
	assert_eq(_slot(&"open_map", KEYS, 2), ["key:1"])


func test_reset_action_puts_back_the_defaults_through_rule_7() -> void:
	_rig.system.set_slot(&"use", KEYS, 1, _codes(["mouse:left"]), _result)

	_rig.system.reset_action_bindings(&"use")
	_rig.frame()

	assert_eq(_saved(), [] as Array[Dictionary], "use's reset swaps attack's input back too")
	assert_eq(_changed, 2)


func test_reset_all_puts_back_every_default_and_emits_once() -> void:
	_rig.system.set_slot(&"use", KEYS, 2, _codes(["key:R"]), _result)
	_rig.system.set_slot(&"open_map", PAD, 2, _codes(["pad:x"]), _result)
	_rig.frame()
	_changed = 0

	_rig.system.reset_all_bindings()
	_rig.frame()
	_rig.frame()

	assert_eq(_saved(), [] as Array[Dictionary])
	assert_eq(_changed, 1)


func test_a_reset_that_changes_nothing_emits_nothing() -> void:
	_rig.system.reset_all_bindings()
	_rig.system.reset_device_bindings(PAD)
	_rig.system.reset_action_bindings(&"use")
	_rig.frame()

	assert_eq(_changed, 0)


func test_bindings_changed_is_emitted_once_per_applied_change_in_the_next_read_input() -> void:
	_rig.system.set_slot(&"use", KEYS, 2, _codes(["key:R"]), _result)
	_rig.system.set_slot(&"use", KEYS, 1, _codes(["key:Escape"]), _result)
	_rig.system.set_slot(&"open_map", KEYS, 2, _codes(["key:N"]), _result)
	var before: int = _changed

	_rig.frame()
	var after_first: int = _changed
	_rig.frame()

	assert_eq(before, 0)
	assert_eq(after_first, 2, "two applied, one refused")
	assert_eq(_changed, 2, "nothing more in later frames")
