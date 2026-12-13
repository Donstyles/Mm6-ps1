## A small set of `ActionDef`s with the shipped defaults of the actions the input tests use, built
## in memory (no file read), and a `ClockView` with a writer.
class_name InputDefs
extends RefCounted


## One sealed def from the named parts.
static func def(id: String, shape: String, contexts: Array, keys: Array, pad: Array, essential: bool = false,
		reserved_keys: Array = [], reserved_pad: Array = []) -> ActionDef:
	return ActionDef.from_row({
		"id": id, "shape": shape, "contexts": contexts, "name_key": "input.%s.name" % id,
		"essential_keys": essential, "essential_pad": essential,
		"reserved_keys": reserved_keys, "reserved_pad": reserved_pad,
		"keys_1": keys[0] if keys.size() > 0 else [], "keys_2": keys[1] if keys.size() > 1 else [],
		"pad_1": pad[0] if pad.size() > 0 else [], "pad_2": pad[1] if pad.size() > 1 else [],
	})


## The shipped defaults of attack, quick_spell, the hero steps and picks, use, open_map, walk_slowly,
## confirm, back and open_system_menu.
static func defaults() -> Array[ActionDef]:
	var defs: Array[ActionDef] = [
		def("attack", "button", ["exploring"], [["mouse:left"]], [["pad:trigger_right"]], true),
		def("quick_spell", "button", ["exploring"], [["mouse:right"]], [["pad:trigger_left"]], true),
		def("hero_previous", "button", ["exploring"], [["wheel:up"]], [["pad:left_shoulder"]]),
		def("hero_next", "button", ["exploring"], [["wheel:down"]], [["pad:right_shoulder"]]),
		def("hero_pick_1", "button", ["exploring"], [["key:1"]], []),
		def("use", "button", ["exploring"], [["key:E"]], [["pad:a"]], true),
		def("open_map", "button", ["exploring"], [["key:M"]], [["pad:back"]]),
		def("walk_slowly", "held", ["exploring"], [["key:Shift@left"]], [["pad:left_stick_click"]]),
		def("confirm", "button", ["menu"], [["key:Enter"], ["key:Space"]], [["pad:a"]], true),
		def("back", "button", ["menu"], [["mouse:right"]], [["pad:b"]], true, ["key:Escape"]),
		def("open_system_menu", "button", ["exploring", "watching"], [], [], true, ["key:Escape"], ["pad:start"]),
	]
	return defs


## The shipped knob values, with `overrides` on top.
static func knobs_row(overrides: Dictionary = {}) -> Dictionary:
	var row: Dictionary = {
		"dz_outer": 0.95, "curve_exp_move": 1.0, "curve_exp_look": 1.5, "trig_press": 0.25,
		"trig_release": 0.15, "stick_press": 0.5, "stick_release": 0.3, "switch_stick_min": 0.5,
		"switch_mouse_min": 80, "switch_window": 0.25, "nav_repeat_delay": 0.4,
		"nav_repeat_interval": 0.1, "capture_stick_min": 0.7, "capture_timeout": 5.0,
	}
	row.merge(overrides, true)
	return row


## A sealed `InputTuning` of the shipped knobs, with `overrides` on top.
static func tuning(overrides: Dictionary = {}) -> InputTuning:
	return InputTuning.from_row(knobs_row(overrides))


## move and look as the shipped file has them, for the analog stories.
static func move_and_look() -> Array[ActionDef]:
	return [
		def("move", "pair", ["exploring"], [["key:W", "key:S", "key:A", "key:D"], ["key:Up", "key:Down", "key:Left", "key:Right"]], [["pad:left_stick"]], true),
		def("look", "pair", ["exploring"], [["mouse:motion"]], [["pad:right_stick"]], true),
	]


## `navigate` as the shipped file has it (Menu and Conversation).
static func navigate() -> ActionDef:
	return def("navigate", "directions", ["menu", "conversation"],
			[["key:Up", "key:Down", "key:Left", "key:Right"], ["key:W", "key:S", "key:A", "key:D"]],
			[["pad:dpad_up", "pad:dpad_down", "pad:dpad_left", "pad:dpad_right"], ["pad:left_stick"]], true)


## `free_pointer` as the shipped file has it: held, Exploring, Left Alt.
static func free_pointer() -> ActionDef:
	return def("free_pointer", "held", ["exploring"], [["key:Alt@left"]], [])


## A `ClockView` and its writer.
static func clocks() -> Array:
	var view: ClockView = ClockView.new()
	return [view, ClockWriter.new(view)]
