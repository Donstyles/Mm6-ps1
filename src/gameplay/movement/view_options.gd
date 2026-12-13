## Movement's two player options (ADR-0017 Decision 9; ADR-0015 Decision 8), rows of
## `movement_options.json`. Reaches Movement only through App's `OptionsHandout`, which calls
## `Movement.set_options` with the record `from_options` builds. No default is coded: the rows are
## the defaults' one home (ruling 25). The two ids are spelled only in this file.
##
## Example:
## [codeblock]
## var options: ViewOptions = ViewOptions.from_options(options_view)
## keeper.set_options(options)
## [/codeblock]
class_name ViewOptions
extends RefCounted

## The id of the picture's height option, whole degrees 50 to 75.
const FOV_ID: StringName = &"movement.view_fov"
## The id of the step bob option; off also turns off the landing dip.
const BOB_ID: StringName = &"movement.view_bob"

## The picture's height, whole degrees (the options store holds it in the row's range).
var view_fov: int
## True when the step bob and the landing dip are shown.
var view_bob: bool


## Reads both options (set or default) from `view`; queries only.
static func from_options(view: OptionsView) -> ViewOptions:
	var options: ViewOptions = ViewOptions.new()
	options.view_fov = view.option_whole(FOV_ID)
	options.view_bob = view.option_flag(BOB_ID)
	return options
