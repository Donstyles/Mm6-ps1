## The GDD's rule 4 (actions and contexts) and rule 5 (default inputs) as one row per action,
## transcribed by hand so a change to the shipped data or to the GDD shows (Input story 003).
## Each row: id, contexts, keys_1, keys_2, pad_1, pad_2, reserved_keys, reserved_pad, [essential_keys, essential_pad].
class_name DefaultBindingsExpected
extends RefCounted

const ROWS: Array = [
	[&"move", ["exploring"], ["key:W", "key:S", "key:A", "key:D"], ["key:Up", "key:Down", "key:Left", "key:Right"], ["pad:left_stick"], [], [], [], [true, true]],
	[&"look", ["exploring"], ["mouse:motion"], [], ["pad:right_stick"], [], [], [], [true, true]],
	[&"walk_slowly", ["exploring"], ["key:Shift@left"], [], ["pad:left_stick_click"], [], [], [], [false, false]],
	[&"attack", ["exploring"], ["mouse:left"], [], ["pad:trigger_right"], [], [], [], [true, true]],
	[&"quick_spell", ["exploring"], ["mouse:right"], [], ["pad:trigger_left"], [], [], [], [true, true]],
	[&"hero_previous", ["exploring"], ["wheel:up"], [], ["pad:left_shoulder"], [], [], [], [false, false]],
	[&"hero_next", ["exploring"], ["wheel:down"], [], ["pad:right_shoulder"], [], [], [], [false, false]],
	[&"hero_pick_1", ["exploring"], ["key:1"], [], [], [], [], [], [false, false]],
	[&"hero_pick_2", ["exploring"], ["key:2"], [], [], [], [], [], [false, false]],
	[&"hero_pick_3", ["exploring"], ["key:3"], [], [], [], [], [], [false, false]],
	[&"hero_pick_4", ["exploring"], ["key:4"], [], [], [], [], [], [false, false]],
	[&"use", ["exploring"], ["key:E"], [], ["pad:a"], [], [], [], [true, true]],
	[&"free_pointer", ["exploring"], ["key:Alt@left"], [], [], [], [], [], [false, false]],
	[&"open_hero_menus", ["exploring"], ["key:Tab"], [], ["pad:y"], [], [], [], [false, false]],
	[&"open_map", ["exploring"], ["key:M"], [], ["pad:back"], [], [], [], [false, false]],
	[&"open_system_menu", ["exploring", "watching"], [], [], [], [], ["key:Escape"], ["pad:start"], [false, false]],
	[&"navigate", ["menu", "conversation"], ["key:Up", "key:Down", "key:Left", "key:Right"], ["key:W", "key:S", "key:A", "key:D"], ["pad:dpad_up", "pad:dpad_down", "pad:dpad_left", "pad:dpad_right"], ["pad:left_stick"], [], [], [true, true]],
	[&"confirm", ["menu", "conversation", "text_entry"], ["key:Enter"], ["key:Space"], ["pad:a"], [], [], [], [true, true]],
	[&"back", ["menu", "conversation", "text_entry"], ["mouse:right"], [], ["pad:b"], [], ["key:Escape"], ["pad:start"], [true, true]],
	[&"tab_previous", ["menu"], ["key:Q"], [], ["pad:left_shoulder"], [], [], [], [false, false]],
	[&"tab_next", ["menu"], ["key:E"], [], ["pad:right_shoulder"], [], [], [], [false, false]],
	[&"shown_hero_previous", ["menu"], ["key:Z"], [], ["pad:trigger_left"], [], [], [], [false, false]],
	[&"shown_hero_next", ["menu"], ["key:C"], [], ["pad:trigger_right"], [], [], [], [false, false]],
	[&"secondary", ["menu"], ["key:F"], [], ["pad:x"], [], [], [], [false, false]],
	[&"scroll", ["menu"], ["wheel:up", "wheel:down"], ["key:PageUp", "key:PageDown"], ["pad:right_stick"], [], [], [], [false, false]],
	[&"delete", ["text_entry"], ["key:Backspace"], ["key:Delete"], [], [], [], [], [true, false]],
]
