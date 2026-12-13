## Settings story 012 (TR-settings-012): the OptionsHandout hands every owner its options once
## (`hand_all`) and each change only to its owner (ADR-0015 Decision 8, Validation 13).
extends "res://tests/support/test_case.gd"

## A record a test `from_options` stand-in builds: the owner and the value read when it was built.
class _Rec extends RefCounted:
	var owner: StringName
	var value: Variant

var _sink: RecordingLogSink
var _view: FixedOptions
var _handout: OptionsHandout
var _calls: Array = []  # each [slot name, args]


func _defs() -> Array[OptionDef]:
	var defs: Array[OptionDef] = []
	for n: StringName in [&"input.dz_inner_left", &"input.dz_inner_right", &"input.look_sens_stick",
			&"input.look_sens_mouse", &"input.vibration_strength"]:
		defs.append(OptionDefs.number(n, 0.0, 1.0, 0.5))
	for n: StringName in [&"input.invert_x_mouse", &"input.invert_y_mouse", &"input.invert_x_stick",
			&"input.invert_y_stick", &"input.vibration_enabled", &"sound.mute_in_background",
			&"ui.plain_lettering", &"ui.motion", &"flow.pause_on_focus_loss"]:
		defs.append(OptionDefs.flag(n, false))
	defs.append(OptionDefs.idents(&"input.toggles", 4))
	for n: StringName in [&"sound.master_volume", &"sound.music_volume", &"sound.effects_volume",
			&"sound.voices_volume", &"sound.interface_volume"]:
		defs.append(OptionDefs.whole(n, 0, 10, 5))
	defs.append(OptionDefs.word(&"sound.output_mode", [&"stereo", &"mono"] as Array[StringName], &"stereo"))
	defs.append(OptionDefs.word(&"ui.text_size", [&"standard", &"large", &"largest"] as Array[StringName], &"standard"))
	defs.append(OptionDefs.word(&"hud.aim_mark", [&"when_aiming", &"always"] as Array[StringName], &"when_aiming"))
	defs.append(OptionDefs.whole(&"feedback.shake", 0, 10, 5))
	defs.append(OptionDefs.whole(&"movement.bob", 0, 10, 5))
	return defs


func _record(slot: StringName, args: Array) -> void:
	_calls.append([slot, args])


func _on_input(options: InputOptions) -> void:
	_record(&"input", [options])


func _on_kit(text_size: UiUnits.TextSize, text_size_set: bool, plain: bool, motion_on: bool) -> void:
	_record(&"kit", [text_size, text_size_set, plain, motion_on])


func _on_hud(aim_mark: StringName) -> void:
	_record(&"hud", [aim_mark])


func _on_sound(options: SoundOptions) -> void:
	_record(&"sound", [options])


func _on_feedback(rec: _Rec) -> void:
	_record(&"feedback", [rec])


func _on_flow(on: bool) -> void:
	_record(&"flow", [on])


func _on_movement(rec: _Rec) -> void:
	_record(&"movement", [rec])


func _feedback_from(view: OptionsView) -> _Rec:
	var rec: _Rec = _Rec.new()
	rec.owner = &"feedback"
	rec.value = view.option_whole(&"feedback.shake") * 100 + (1 if view.option_flag(&"ui.motion") else 0)
	return rec


func _movement_from(view: OptionsView) -> _Rec:
	var rec: _Rec = _Rec.new()
	rec.owner = &"movement"
	rec.value = view.option_whole(&"movement.bob")
	return rec


func _build() -> void:
	_sink = RecordingLogSink.new()
	_view = FixedOptions.new(_defs())
	_calls = []
	_handout = OptionsHandout.new(_view, _on_input, _on_kit, _on_hud, _on_sound, _on_feedback,
			_on_flow, _on_movement, Log.new(_sink))
	_handout.feedback_from_options = _feedback_from
	_handout.movement_from_options = _movement_from
	_handout.listen()


func _slots() -> Array[StringName]:
	var found: Array[StringName] = []
	for call: Array in _calls:
		found.append(call[0])
	return found


func test_hand_all_calls_each_of_the_seven_exactly_once() -> void:
	_build()

	_handout.hand_all()

	var slots: Array[StringName] = _slots()
	slots.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	assert_eq(slots, [&"feedback", &"flow", &"hud", &"input", &"kit", &"movement", &"sound"] as Array[StringName])


func test_ui_calls_the_kit_and_combat_presentation_only() -> void:
	_build()
	_handout.hand_all()
	_calls.clear()

	_view.announce(&"ui")

	var slots: Array[StringName] = _slots()
	slots.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	assert_eq(slots, [&"feedback", &"kit"] as Array[StringName])


func test_movement_calls_movements_slot_only() -> void:
	_build()
	_handout.hand_all()
	_calls.clear()

	_view.announce(&"movement")

	assert_eq(_slots(), [&"movement"] as Array[StringName])


func test_each_other_slug_calls_its_own_slot_only() -> void:
	_build()
	for pair: Array in [[&"input", &"input"], [&"hud", &"hud"], [&"sound", &"sound"],
			[&"feedback", &"feedback"], [&"flow", &"flow"]]:
		_calls.clear()

		_view.announce(pair[0])

		assert_eq(_slots(), [pair[1]] as Array[StringName], str(pair[0]))


func test_an_unknown_slug_logs_one_fault_and_calls_nothing() -> void:
	_build()

	_view.announce(&"nonsense")

	assert_eq(_calls.size(), 0)
	assert_eq(_sink.fault_count(), 1)


func test_records_are_built_from_the_values_at_the_time_of_the_call() -> void:
	_build()
	_view.put(&"sound.master_volume", 2)
	_view.put(&"ui.text_size", &"large")
	_view.put(&"ui.motion", true)
	_view.put(&"feedback.shake", 3)
	_view.put(&"movement.bob", 4)
	_view.put(&"hud.aim_mark", &"always")
	_view.put(&"flow.pause_on_focus_loss", true)
	_handout.hand_all()
	var first_sound: SoundOptions = _calls[_slots().find(&"sound")][1][0]
	_calls.clear()

	_view.put(&"sound.master_volume", 9)
	_view.put(&"feedback.shake", 7)
	_view.announce(&"sound")
	_view.announce(&"ui")
	_view.announce(&"movement")

	assert_eq(first_sound.master_volume, 2)
	for call: Array in _calls:
		match call[0]:
			&"sound":
				assert_eq((call[1][0] as SoundOptions).master_volume, 9)
			&"kit":
				assert_eq(call[1], [UiUnits.TextSize.LARGE, true, false, true])
			&"feedback":
				assert_eq((call[1][0] as _Rec).value, 701)
			&"movement":
				assert_eq((call[1][0] as _Rec).value, 4)


func test_hand_all_gives_hud_flow_and_input_their_values() -> void:
	_build()
	_view.put(&"hud.aim_mark", &"always")
	_view.put(&"flow.pause_on_focus_loss", true)
	_view.put(&"input.look_sens_mouse", 0.25)

	_handout.hand_all()

	for call: Array in _calls:
		match call[0]:
			&"hud":
				assert_eq(call[1], [&"always"])
			&"flow":
				assert_eq(call[1], [true])
			&"input":
				assert_eq((call[1][0] as InputOptions).look_sens_mouse, 0.25)
			&"kit":
				assert_eq(call[1], [UiUnits.TextSize.STANDARD, false, false, false])


func test_an_empty_slot_is_skipped_without_a_fault() -> void:
	_sink = RecordingLogSink.new()
	_view = FixedOptions.new(_defs())
	_calls = []
	_handout = OptionsHandout.new(_view, _on_input, Callable(), Callable(), Callable(), Callable(),
			Callable(), Callable(), Log.new(_sink))
	_handout.listen()

	_handout.hand_all()
	_view.announce(&"ui")
	_view.announce(&"movement")

	assert_eq(_slots(), [&"input"] as Array[StringName])
	assert_eq(_sink.fault_count(), 0)


func test_a_slot_with_no_builder_yet_is_skipped_without_a_fault() -> void:
	_build()
	_handout.feedback_from_options = Callable()

	_handout.hand_all()

	assert_false(_slots().has(&"feedback"))
	assert_eq(_sink.fault_count(), 0)
