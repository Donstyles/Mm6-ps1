## The player's input options, one var per option named as its id less `input.` (ADR-0009
## Decision 10). Built by `from_options`, which reads and lets go of the view.
class_name InputOptions
extends RefCounted

## Left stick inner dead zone.
var dz_inner_left: float = 0.0
## Right stick inner dead zone.
var dz_inner_right: float = 0.0
## Stick look sensitivity.
var look_sens_stick: float = 1.0
## Mouse look sensitivity.
var look_sens_mouse: float = 1.0
## Vibration strength, 0 to 1.
var vibration_strength: float = 1.0
## Mouse look inverted on x.
var invert_x_mouse: bool = false
## Mouse look inverted on y.
var invert_y_mouse: bool = false
## Stick look inverted on x.
var invert_x_stick: bool = false
## Stick look inverted on y.
var invert_y_stick: bool = false
## Vibration on.
var vibration_enabled: bool = true
## Held actions set to toggle (rule 13).
var toggles: Array[StringName] = []


## Reads every `input.*` option (set or default) from `view`; queries only.
static func from_options(view: OptionsView) -> InputOptions:
	var options: InputOptions = InputOptions.new()
	options.dz_inner_left = view.option_number(&"input.dz_inner_left")
	options.dz_inner_right = view.option_number(&"input.dz_inner_right")
	options.look_sens_stick = view.option_number(&"input.look_sens_stick")
	options.look_sens_mouse = view.option_number(&"input.look_sens_mouse")
	options.vibration_strength = view.option_number(&"input.vibration_strength")
	options.invert_x_mouse = view.option_flag(&"input.invert_x_mouse")
	options.invert_y_mouse = view.option_flag(&"input.invert_y_mouse")
	options.invert_x_stick = view.option_flag(&"input.invert_x_stick")
	options.invert_y_stick = view.option_flag(&"input.invert_y_stick")
	options.vibration_enabled = view.option_flag(&"input.vibration_enabled")
	view.option_idents(&"input.toggles", options.toggles)
	return options
