## A small set of `ActionDef`s with the shipped defaults of the actions the input tests use, built
## in memory (no file read), and a `ClockView` with a writer.
class_name InputDefs
extends RefCounted


## One sealed def from the named parts.
static func def(id: String, shape: String, contexts: Array, keys: Array, pad: Array, essential: bool = false,
		reserved_keys: Array = []) -> ActionDef:
	return ActionDef.from_row({
		"id": id, "shape": shape, "contexts": contexts, "name_key": "input.%s.name" % id,
		"essential_keys": essential, "essential_pad": essential,
		"reserved_keys": reserved_keys, "reserved_pad": [],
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
		def("open_system_menu", "button", ["exploring"], [], [], true, ["key:Escape"]),
	]
	return defs


## A `ClockView` and its writer.
static func clocks() -> Array:
	var view: ClockView = ClockView.new()
	return [view, ClockWriter.new(view)]
