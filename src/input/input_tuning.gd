## The Design knobs of Input (`assets/data/input/input_knobs.json`), sealed after Boot (ADR-0009
## Decision 10). Each is held to the GDD's safe range at load.
class_name InputTuning
extends RefCounted

## Outer dead zone (formula 1).
var dz_outer: float:
	set(value):
		if _write_ok(&"dz_outer"):
			dz_outer = value

## Response curve exponent for move.
var curve_exp_move: float:
	set(value):
		if _write_ok(&"curve_exp_move"):
			curve_exp_move = value

## Response curve exponent for look.
var curve_exp_look: float:
	set(value):
		if _write_ok(&"curve_exp_look"):
			curve_exp_look = value

## Trigger pull that presses.
var trig_press: float:
	set(value):
		if _write_ok(&"trig_press"):
			trig_press = value

## Trigger pull that releases; at least 0.05 below trig_press.
var trig_release: float:
	set(value):
		if _write_ok(&"trig_release"):
			trig_release = value

## Stick push that presses a direction.
var stick_press: float:
	set(value):
		if _write_ok(&"stick_press"):
			stick_press = value

## Stick push that releases a direction; at least 0.05 below stick_press.
var stick_release: float:
	set(value):
		if _write_ok(&"stick_release"):
			stick_release = value

## Stick length that switches the active device.
var switch_stick_min: float:
	set(value):
		if _write_ok(&"switch_stick_min"):
			switch_stick_min = value

## Mouse travel that switches the active device.
var switch_mouse_min: float:
	set(value):
		if _write_ok(&"switch_mouse_min"):
			switch_mouse_min = value

## Seconds in which mouse travel adds up.
var switch_window: float:
	set(value):
		if _write_ok(&"switch_window"):
			switch_window = value

## Seconds before navigation repeats.
var nav_repeat_delay: float:
	set(value):
		if _write_ok(&"nav_repeat_delay"):
			nav_repeat_delay = value

## Seconds between repeats.
var nav_repeat_interval: float:
	set(value):
		if _write_ok(&"nav_repeat_interval"):
			nav_repeat_interval = value

## Stick push that Capture takes.
var capture_stick_min: float:
	set(value):
		if _write_ok(&"capture_stick_min"):
			capture_stick_min = value

## Seconds Capture waits, on the interface clock.
var capture_timeout: float:
	set(value):
		if _write_ok(&"capture_timeout"):
			capture_timeout = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("InputTuning: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row.
static func from_row(row: Dictionary) -> InputTuning:
	var tuning: InputTuning = InputTuning.new()
	tuning.dz_outer = row["dz_outer"]
	tuning.curve_exp_move = row["curve_exp_move"]
	tuning.curve_exp_look = row["curve_exp_look"]
	tuning.trig_press = row["trig_press"]
	tuning.trig_release = row["trig_release"]
	tuning.stick_press = row["stick_press"]
	tuning.stick_release = row["stick_release"]
	tuning.switch_stick_min = row["switch_stick_min"]
	tuning.switch_mouse_min = row["switch_mouse_min"]
	tuning.switch_window = row["switch_window"]
	tuning.nav_repeat_delay = row["nav_repeat_delay"]
	tuning.nav_repeat_interval = row["nav_repeat_interval"]
	tuning.capture_stick_min = row["capture_stick_min"]
	tuning.capture_timeout = row["capture_timeout"]
	tuning._sealed = true
	return tuning


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("InputTuning is read-only: %s" % field)
	return not _sealed
