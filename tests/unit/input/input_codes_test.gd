## Input story 001 (TR-input-001): every input has one code and one text form, and its device
## kind comes from the event's class (ADR-0009 Decision 4).
extends "res://tests/support/test_case.gd"


func test_every_listed_text_round_trips_through_its_code() -> void:
	for text: StringName in InputCode.all_texts():
		var code: int = InputCode.from_text(String(text))
		assert_ne(code, InputCode.NONE, "from_text " + text)
		assert_eq(InputCode.to_text(code), String(text))
		assert_eq(InputCode.from_text(InputCode.to_text(code)), code)


func test_all_texts_lists_each_text_once_and_each_code_once() -> void:
	var seen: Dictionary = {}
	var codes: Dictionary = {}
	for text: StringName in InputCode.all_texts():
		assert_false(seen.has(text), "repeated " + text)
		seen[text] = true
		codes[InputCode.from_text(String(text))] = true

	assert_eq(codes.size(), seen.size())
	assert_ge(seen.size(), 100.0)


func test_constructed_codes_have_their_text_and_come_back() -> void:
	var cases: Array = [
		[InputCode.key(KEY_W), "key:W"],
		[InputCode.key(KEY_SEMICOLON), "key:Semicolon"],
		[InputCode.key(KEY_SHIFT, KEY_LOCATION_LEFT), "key:Shift@left"],
		[InputCode.key(KEY_CTRL, KEY_LOCATION_RIGHT), "key:Ctrl@right"],
		[InputCode.key(KEY_SHIFT), "key:Shift"],
		[InputCode.mouse_button(MOUSE_BUTTON_LEFT), "mouse:left"],
		[InputCode.wheel(-1), "wheel:up"],
		[InputCode.wheel(1), "wheel:down"],
		[InputCode.mouse_motion(), "mouse:motion"],
		[InputCode.pad_button(JOY_BUTTON_A), "pad:a"],
		[InputCode.pad_pull(JOY_AXIS_TRIGGER_RIGHT, 1), "pad:trigger_right"],
		[InputCode.pad_pull(JOY_AXIS_LEFT_Y, -1), "pad:left_stick_up"],
		[InputCode.pad_stick(0), "pad:left_stick"],
		[InputCode.pad_stick(1), "pad:right_stick"],
	]
	for pair: Array in cases:
		assert_eq(InputCode.to_text(pair[0]), pair[1])
		assert_eq(InputCode.from_text(pair[1]), pair[0], pair[1])


func test_a_location_is_kept_only_for_a_modifier() -> void:
	assert_eq(InputCode.key(KEY_W, KEY_LOCATION_LEFT), InputCode.key(KEY_W))
	assert_ne(InputCode.key(KEY_SHIFT, KEY_LOCATION_LEFT), InputCode.key(KEY_SHIFT, KEY_LOCATION_RIGHT))


func test_an_unknown_or_malformed_text_gives_none() -> void:
	for text: String in ["", "key:", "key:ZZ", "key:w", "kb:W", "key:Shift@middle", "key:W@left", "wheel:sideways",
			"pad:", "pad:nothing", "mouse:", "W", "key:W ", ":", "pad:left_stick_"]:
		assert_eq(InputCode.from_text(text), InputCode.NONE, text)
	assert_eq(InputCode.to_text(InputCode.NONE), "")


func test_kind_of_names_the_kind_of_each_code() -> void:
	assert_eq(InputCode.kind_of(InputCode.key(KEY_A)), InputCode.Kind.KEY)
	assert_eq(InputCode.kind_of(InputCode.mouse_button(MOUSE_BUTTON_RIGHT)), InputCode.Kind.MOUSE_BUTTON)
	assert_eq(InputCode.kind_of(InputCode.wheel(1)), InputCode.Kind.WHEEL)
	assert_eq(InputCode.kind_of(InputCode.mouse_motion()), InputCode.Kind.MOUSE_MOTION)
	assert_eq(InputCode.kind_of(InputCode.pad_button(JOY_BUTTON_B)), InputCode.Kind.PAD_BUTTON)
	assert_eq(InputCode.kind_of(InputCode.pad_pull(JOY_AXIS_TRIGGER_LEFT, 1)), InputCode.Kind.PAD_PULL)
	assert_eq(InputCode.kind_of(InputCode.pad_stick(0)), InputCode.Kind.PAD_STICK)
	assert_eq(InputCode.kind_of(InputCode.NONE), InputCode.Kind.NONE)


func test_device_kind_of_a_code_follows_its_kind() -> void:
	assert_eq(InputCode.device_kind_of(InputCode.key(KEY_A)), InputCode.DeviceKind.KEYS_MOUSE)
	assert_eq(InputCode.device_kind_of(InputCode.wheel(1)), InputCode.DeviceKind.KEYS_MOUSE)
	assert_eq(InputCode.device_kind_of(InputCode.pad_button(JOY_BUTTON_A)), InputCode.DeviceKind.PAD)
	assert_eq(InputCode.device_kind_of(InputCode.pad_stick(1)), InputCode.DeviceKind.PAD)


func test_the_device_comes_from_the_event_class_whatever_device_holds() -> void:
	var key: InputEventKey = InputEventKey.new()
	key.device = 0
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.device = 3
	var pad: InputEventJoypadButton = InputEventJoypadButton.new()
	pad.device = 0
	var pad_two: InputEventJoypadButton = InputEventJoypadButton.new()
	pad_two.device = InputEvent.DEVICE_ID_KEYBOARD

	assert_eq(InputCode.device_kind_of_event(key), InputCode.DeviceKind.KEYS_MOUSE)
	assert_eq(InputCode.device_kind_of_event(click), InputCode.DeviceKind.KEYS_MOUSE)
	assert_eq(InputCode.device_kind_of_event(InputEventMouseMotion.new()), InputCode.DeviceKind.KEYS_MOUSE)
	assert_eq(InputCode.device_kind_of_event(pad), InputCode.DeviceKind.PAD)
	assert_eq(InputCode.device_kind_of_event(pad_two), InputCode.DeviceKind.PAD)
	assert_eq(InputCode.device_kind_of_event(InputEventJoypadMotion.new()), InputCode.DeviceKind.PAD)


func test_other_events_and_emulated_ones_have_no_device() -> void:
	var emulated: InputEventKey = InputEventKey.new()
	emulated.device = InputEvent.DEVICE_ID_EMULATION

	assert_eq(InputCode.device_kind_of_event(InputEventScreenTouch.new()), InputCode.NO_DEVICE)
	assert_eq(InputCode.device_kind_of_event(emulated), InputCode.NO_DEVICE)
