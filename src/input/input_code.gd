## Inputs as plain ints and their text form in data files (ADR-0009 Decision 4). Static only.
## A code holds its kind (bits 28 to 30), a key's location (bits 24 and 25) and a value (bits 0 to
## 23). `NONE` is 0. Keys are physical keys; a location is kept only for Shift, Ctrl, Alt and Meta.
class_name InputCode
extends RefCounted

## Which devices an input belongs to.
enum DeviceKind { KEYS_MOUSE = 0, PAD = 1 }
## What an input is.
enum Kind { NONE = 0, KEY = 1, MOUSE_BUTTON = 2, WHEEL = 3, MOUSE_MOTION = 4, PAD_BUTTON = 5, PAD_PULL = 6, PAD_STICK = 7 }

## No input.
const NONE: int = 0
## `device_kind_of_event`'s answer for an event that is no input (rule 1: no touch).
const NO_DEVICE: int = -1

const _KIND_SHIFT: int = 28
const _LOCATION_SHIFT: int = 24
const _VALUE_MASK: int = 0xFFFFFF

# Text form of each named key; letters, digits and function keys are added in `_tables`.
const _NAMED_KEYS: Dictionary = {
	"Space": KEY_SPACE, "Enter": KEY_ENTER, "KpEnter": KEY_KP_ENTER, "Escape": KEY_ESCAPE, "Tab": KEY_TAB,
	"Backspace": KEY_BACKSPACE, "Delete": KEY_DELETE, "Insert": KEY_INSERT, "Home": KEY_HOME, "End": KEY_END,
	"PageUp": KEY_PAGEUP, "PageDown": KEY_PAGEDOWN, "Up": KEY_UP, "Down": KEY_DOWN, "Left": KEY_LEFT,
	"Right": KEY_RIGHT, "Shift": KEY_SHIFT, "Ctrl": KEY_CTRL, "Alt": KEY_ALT, "Meta": KEY_META,
	"CapsLock": KEY_CAPSLOCK, "Minus": KEY_MINUS, "Equal": KEY_EQUAL, "BracketLeft": KEY_BRACKETLEFT,
	"BracketRight": KEY_BRACKETRIGHT, "Backslash": KEY_BACKSLASH, "Semicolon": KEY_SEMICOLON,
	"Apostrophe": KEY_APOSTROPHE, "Comma": KEY_COMMA, "Period": KEY_PERIOD, "Slash": KEY_SLASH,
	"Grave": KEY_QUOTELEFT, "KpAdd": KEY_KP_ADD, "KpSubtract": KEY_KP_SUBTRACT,
	"KpMultiply": KEY_KP_MULTIPLY, "KpDivide": KEY_KP_DIVIDE, "KpPeriod": KEY_KP_PERIOD,
}
const _MODIFIERS: Array[int] = [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]
const _MOUSE_NAMES: Dictionary = {
	"left": MOUSE_BUTTON_LEFT, "right": MOUSE_BUTTON_RIGHT, "middle": MOUSE_BUTTON_MIDDLE,
	"x1": MOUSE_BUTTON_XBUTTON1, "x2": MOUSE_BUTTON_XBUTTON2,
}
const _PAD_BUTTON_NAMES: Dictionary = {
	"a": JOY_BUTTON_A, "b": JOY_BUTTON_B, "x": JOY_BUTTON_X, "y": JOY_BUTTON_Y, "back": JOY_BUTTON_BACK,
	"guide": JOY_BUTTON_GUIDE, "start": JOY_BUTTON_START, "left_stick_click": JOY_BUTTON_LEFT_STICK,
	"right_stick_click": JOY_BUTTON_RIGHT_STICK, "left_shoulder": JOY_BUTTON_LEFT_SHOULDER,
	"right_shoulder": JOY_BUTTON_RIGHT_SHOULDER, "dpad_up": JOY_BUTTON_DPAD_UP,
	"dpad_down": JOY_BUTTON_DPAD_DOWN, "dpad_left": JOY_BUTTON_DPAD_LEFT, "dpad_right": JOY_BUTTON_DPAD_RIGHT,
}
# Text of each pull: [axis, sign].
const _PAD_PULL_NAMES: Dictionary = {
	"trigger_left": [JOY_AXIS_TRIGGER_LEFT, 1], "trigger_right": [JOY_AXIS_TRIGGER_RIGHT, 1],
	"left_stick_left": [JOY_AXIS_LEFT_X, -1], "left_stick_right": [JOY_AXIS_LEFT_X, 1],
	"left_stick_up": [JOY_AXIS_LEFT_Y, -1], "left_stick_down": [JOY_AXIS_LEFT_Y, 1],
	"right_stick_left": [JOY_AXIS_RIGHT_X, -1], "right_stick_right": [JOY_AXIS_RIGHT_X, 1],
	"right_stick_up": [JOY_AXIS_RIGHT_Y, -1], "right_stick_down": [JOY_AXIS_RIGHT_Y, 1],
}


## The code of a physical key; `location` is kept only for a modifier.
static func key(physical: Key, location: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> int:
	var kept: int = int(location) if _MODIFIERS.has(int(physical)) else 0
	return (Kind.KEY << _KIND_SHIFT) | (kept << _LOCATION_SHIFT) | (int(physical) & _VALUE_MASK)


## The code of a mouse button.
static func mouse_button(button: MouseButton) -> int:
	return (Kind.MOUSE_BUTTON << _KIND_SHIFT) | int(button)


## The code of a wheel notch: -1 up, 1 down.
static func wheel(dir: int) -> int:
	return (Kind.WHEEL << _KIND_SHIFT) | (1 if dir > 0 else 0)


## The code of mouse movement.
static func mouse_motion() -> int:
	return Kind.MOUSE_MOTION << _KIND_SHIFT


## The code of a pad button.
static func pad_button(button: JoyButton) -> int:
	return (Kind.PAD_BUTTON << _KIND_SHIFT) | int(button)


## The code of a trigger, or of one direction of a stick axis (`sign` below 0 or above).
static func pad_pull(axis: JoyAxis, sign: int) -> int:
	return (Kind.PAD_PULL << _KIND_SHIFT) | (int(axis) * 2 + (1 if sign > 0 else 0))


## The code of a whole stick: 0 left, 1 right.
static func pad_stick(stick: int) -> int:
	return (Kind.PAD_STICK << _KIND_SHIFT) | (1 if stick > 0 else 0)


## What a code is.
static func kind_of(code: int) -> InputCode.Kind:
	return ((code >> _KIND_SHIFT) & 7) as InputCode.Kind


## The device kind a code belongs to; `NONE` counts as keys and mouse.
static func device_kind_of(code: int) -> InputCode.DeviceKind:
	match kind_of(code):
		Kind.PAD_BUTTON, Kind.PAD_PULL, Kind.PAD_STICK:
			return DeviceKind.PAD
		_:
			return DeviceKind.KEYS_MOUSE


## The device kind of an event, taken from its class, never from the device number; `NO_DEVICE` for
## anything that is not a key, mouse or pad event, and for an emulated one.
static func device_kind_of_event(event: InputEvent) -> int:
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return NO_DEVICE
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
		return DeviceKind.KEYS_MOUSE
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		return DeviceKind.PAD
	return NO_DEVICE


## The code for a text form such as `key:W`; `NONE` when unknown or malformed.
static func from_text(text: String) -> int:
	var colon: int = text.find(":")
	if colon < 0:
		return NONE
	var head: String = text.substr(0, colon)
	var tail: String = text.substr(colon + 1)
	match head:
		"key":
			return _key_from_text(tail)
		"mouse":
			if tail == "motion":
				return mouse_motion()
			return mouse_button(_MOUSE_NAMES[tail]) if _MOUSE_NAMES.has(tail) else NONE
		"wheel":
			if tail == "up":
				return wheel(-1)
			return wheel(1) if tail == "down" else NONE
		"pad":
			if _PAD_BUTTON_NAMES.has(tail):
				return pad_button(_PAD_BUTTON_NAMES[tail])
			if _PAD_PULL_NAMES.has(tail):
				var pull: Array = _PAD_PULL_NAMES[tail]
				return pad_pull(pull[0], pull[1])
			if tail == "left_stick":
				return pad_stick(0)
			return pad_stick(1) if tail == "right_stick" else NONE
	return NONE


## The text form of a code; empty for `NONE` and for a code with no name.
static func to_text(code: int) -> String:
	var value: int = code & _VALUE_MASK
	match kind_of(code):
		Kind.KEY:
			var key_name: String = _key_name(value)
			if key_name == "":
				return ""
			var location: int = (code >> _LOCATION_SHIFT) & 3
			var suffix: String = "" if location == 0 else ("@left" if location == KEY_LOCATION_LEFT else "@right")
			return "key:%s%s" % [key_name, suffix]
		Kind.MOUSE_BUTTON:
			return _name_of(_MOUSE_NAMES, value, "mouse:")
		Kind.WHEEL:
			return "wheel:down" if value == 1 else "wheel:up"
		Kind.MOUSE_MOTION:
			return "mouse:motion"
		Kind.PAD_BUTTON:
			return _name_of(_PAD_BUTTON_NAMES, value, "pad:")
		Kind.PAD_PULL:
			for pull_name: String in _PAD_PULL_NAMES:
				var pull: Array = _PAD_PULL_NAMES[pull_name]
				if int(pull[0]) * 2 + (1 if int(pull[1]) > 0 else 0) == value:
					return "pad:" + pull_name
			return ""
		Kind.PAD_STICK:
			return "pad:right_stick" if value == 1 else "pad:left_stick"
	return ""


## Every text form, each once, in a fixed order.
static func all_texts() -> Array[StringName]:
	var texts: Array[StringName] = []
	for keycode: int in _all_keycodes():
		var key_name: String = _key_name(keycode)
		texts.append(StringName("key:" + key_name))
		if _MODIFIERS.has(keycode):
			texts.append(StringName("key:%s@left" % key_name))
			texts.append(StringName("key:%s@right" % key_name))
	for mouse_name: String in _MOUSE_NAMES:
		texts.append(StringName("mouse:" + mouse_name))
	texts.append(&"mouse:motion")
	texts.append(&"wheel:up")
	texts.append(&"wheel:down")
	for pad_name: String in _PAD_BUTTON_NAMES:
		texts.append(StringName("pad:" + pad_name))
	for pull_name: String in _PAD_PULL_NAMES:
		texts.append(StringName("pad:" + pull_name))
	texts.append(&"pad:left_stick")
	texts.append(&"pad:right_stick")
	return texts


static func _key_from_text(tail: String) -> int:
	var at: int = tail.find("@")
	var key_text: String = tail if at < 0 else tail.substr(0, at)
	var keycode: int = _key_code(key_text)
	if keycode == 0:
		return NONE
	if at < 0:
		return key(keycode as Key)
	if not _MODIFIERS.has(keycode):
		return NONE
	match tail.substr(at + 1):
		"left":
			return key(keycode as Key, KEY_LOCATION_LEFT)
		"right":
			return key(keycode as Key, KEY_LOCATION_RIGHT)
	return NONE


static func _name_of(names: Dictionary, value: int, prefix: String) -> String:
	for entry_name: String in names:
		if int(names[entry_name]) == value:
			return prefix + entry_name
	return ""


# Every keycode that has a text, in a fixed order.
static func _all_keycodes() -> Array[int]:
	var codes: Array[int] = []
	for letter: int in range(KEY_A, KEY_Z + 1):
		codes.append(letter)
	for digit: int in range(0, 10):
		codes.append(KEY_0 + digit)
		codes.append(KEY_KP_0 + digit)
	for number: int in range(0, 24):
		codes.append(KEY_F1 + number)
	for key_name: String in _NAMED_KEYS:
		codes.append(_NAMED_KEYS[key_name])
	return codes


static func _key_name(keycode: int) -> String:
	for candidate: int in _all_keycodes():
		if candidate == keycode:
			return _key_name_of(keycode)
	return ""


static func _key_name_of(keycode: int) -> String:
	if keycode >= KEY_A and keycode <= KEY_Z:
		return char(keycode)
	if keycode >= KEY_0 and keycode <= KEY_9:
		return str(keycode - KEY_0)
	if keycode >= KEY_KP_0 and keycode <= KEY_KP_9:
		return "Kp%d" % (keycode - KEY_KP_0)
	if keycode >= KEY_F1 and keycode <= KEY_F24:
		return "F%d" % (keycode - KEY_F1 + 1)
	for key_name: String in _NAMED_KEYS:
		if int(_NAMED_KEYS[key_name]) == keycode:
			return key_name
	return ""


# The keycode of a key text, or 0.
static func _key_code(key_text: String) -> int:
	for keycode: int in _all_keycodes():
		if _key_name_of(keycode) == key_text:
			return keycode
	return 0
