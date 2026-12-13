## The pure numbers of Input (GDD formulas 1 to 6), with no state. Every value they use arrives as
## an argument, from `InputTuning` or `InputOptions`; the one literal is formula 6's tie width.
class_name InputFormulas
extends RefCounted

## Two lengths this close are a tie (formula 6).
const TIE_WIDTH: float = 0.001
## How far past its dead zone a stick must be pushed before it can switch the active device (formula 7).
const STICK_SWITCH_MARGIN: float = 0.10


## Formula 1: the stick's length with its dead zone taken off, 0 to 1.
static func stick_scaled(stick_raw: float, dz_inner: float, dz_outer: float) -> float:
	return clampf((stick_raw - dz_inner) / (dz_outer - dz_inner), 0.0, 1.0)


## Formula 2: the response curve, `stick_scaled ^ curve_exp`.
static func stick_shaped(scaled: float, curve_exp: float) -> float:
	return pow(scaled, curve_exp)


## Formula 5: true at or above `press_at`, false at or below `release_at`, else `was_down`.
static func analog_down(analog_raw: float, was_down: bool, press_at: float, release_at: float) -> bool:
	if analog_raw >= press_at:
		return true
	if analog_raw <= release_at:
		return false
	return was_down


## `value` as a pad event holds it (a 32-bit float), so a stored 0.15 and a pulled 0.15 are equal.
## `box` is a one-element `PackedFloat32Array` the caller keeps, so nothing is allocated here.
static func as_event_float(value: float, box: PackedFloat32Array) -> float:
	box[0] = value
	return box[0]


## One axis of the keys (rule 15): -1, 0 or 1 from the press numbers of its two keys (0 for not
## held); when both are held, the one pressed last (the larger number) counts.
static func key_axis(negative_seq: int, positive_seq: int) -> int:
	if negative_seq > 0 and positive_seq > 0:
		return -1 if negative_seq > positive_seq else 1
	if positive_seq > 0:
		return 1
	return -1 if negative_seq > 0 else 0


## Formula 6: the longer of the two, never their sum; a tie (within `TIE_WIDTH`) goes to the stick
## when the active device is a pad, otherwise to the keys.
static func combine(key_dir: Vector2, stick_out: Vector2, pad_active: bool) -> Vector2:
	var key_length: float = key_dir.length()
	var stick_length: float = stick_out.length()
	if absf(key_length - stick_length) <= TIE_WIDTH:
		return stick_out if pad_active else key_dir
	return key_dir if key_length > stick_length else stick_out


## Formula 3: the stick's look rate; `shaped` is direction times formula 2's result.
static func look_rate(shaped: Vector2, sensitivity: float, invert_x: bool, invert_y: bool) -> Vector2:
	return Vector2(shaped.x * sensitivity * _sign(invert_x), shaped.y * sensitivity * _sign(invert_y))


## Formula 4: the mouse's look distance; nothing smoothed, nothing limited.
static func look_distance(moved: Vector2, sensitivity: float, invert_x: bool, invert_y: bool) -> Vector2:
	return Vector2(moved.x * sensitivity * _sign(invert_x), moved.y * sensitivity * _sign(invert_y))


static func _sign(inverted: bool) -> float:
	return -1.0 if inverted else 1.0


## Formula 7, stick half: true when the stick's raw length reaches `max(switch_stick_min, dz_inner + 0.10)`.
static func stick_switches(stick_raw: float, switch_stick_min: float, dz_inner: float) -> bool:
	return stick_raw >= maxf(switch_stick_min, dz_inner + STICK_SWITCH_MARGIN)


## Formula 7, mouse half: true when the travel inside the window reaches `switch_mouse_min`.
static func mouse_switches(mouse_travel: float, switch_mouse_min: float) -> bool:
	return mouse_travel >= switch_mouse_min


## Formula 8: how many fires have fallen due `hold_time` seconds into a hold, the first included.
static func nav_fires(hold_time: float, delay: float, interval: float) -> int:
	return 1 + maxi(0, floori((hold_time - delay) / interval) + 1)
