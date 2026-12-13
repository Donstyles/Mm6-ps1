# PROTOTYPE - NOT FOR PRODUCTION
## The player's input options (Tuning Knobs marked Player), handed over by Settings.
class_name InputOptions extends RefCounted
var dz_inner_left: float
var dz_inner_right: float
var look_sens_stick: float
var look_sens_mouse: float
var invert_mouse_x: bool
var invert_mouse_y: bool
var invert_stick_x: bool
var invert_stick_y: bool
var vibration_on: bool
var vibration_strength: float
## Action ids of held actions the player set to toggle (rule 13).
var toggles: Array[StringName] = []
