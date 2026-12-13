# PROTOTYPE - NOT FOR PRODUCTION
## input_knobs.json (Tuning Knobs), sealed. Player options start from these values.
class_name InputTuning extends RefCounted
var dz_inner: float
var dz_outer: float
var curve_exp_move: float
var curve_exp_look: float
var look_sens_stick: float
var look_sens_mouse: float
var trig_press: float
var trig_release: float
var stick_press: float
var stick_release: float
var switch_stick_min: float
var switch_mouse_min: float
var switch_window: float
var nav_repeat_delay: float
var nav_repeat_interval: float
var capture_stick_min: float
var capture_timeout: float
var vibration_strength: float
static func from_row(row: Dictionary) -> InputTuning: return InputTuning.new()
