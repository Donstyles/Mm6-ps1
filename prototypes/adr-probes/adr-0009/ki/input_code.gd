# PROTOTYPE - NOT FOR PRODUCTION
## Inputs as plain ints, and their text form in data files. Static only.
class_name InputCode extends RefCounted
enum DeviceKind { KEYS_MOUSE = 0, PAD = 1 }
enum Kind { NONE = 0, KEY = 1, MOUSE_BUTTON = 2, WHEEL = 3, MOUSE_MOTION = 4, PAD_BUTTON = 5, PAD_PULL = 6, PAD_STICK = 7 }
const NONE := 0
## A physical key; location only for keys that have a left and a right (Shift, Ctrl, Alt, Meta).
static func key(physical: Key, location: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> int: return 0
static func mouse_button(button: MouseButton) -> int: return 0
## dir: -1 up, 1 down.
static func wheel(dir: int) -> int: return 0
static func mouse_motion() -> int: return 0
static func pad_button(button: JoyButton) -> int: return 0
## A trigger (sign 1) or one direction of a stick axis (sign -1 or 1) read as a button.
static func pad_pull(axis: JoyAxis, sign: int) -> int: return 0
## A whole stick: 0 left, 1 right.
static func pad_stick(stick: int) -> int: return 0
static func kind_of(code: int) -> InputCode.Kind: return Kind.NONE
static func device_kind_of(code: int) -> InputCode.DeviceKind: return DeviceKind.KEYS_MOUSE
## "key:W", "key:Shift@left", "mouse:left", "wheel:up", "mouse:motion", "pad:face_bottom",
## "pad:trigger_right", "pad:left_stick_up", "pad:left_stick". NONE when unknown.
static func from_text(text: String) -> int: return 0
static func to_text(code: int) -> String: return ""
## Every text form the game knows, for the schemas' word lists.
static func all_texts() -> Array[StringName]: return []
