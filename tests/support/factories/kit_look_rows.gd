## The kit's test data, built in memory: the GDD's starting knobs, look rows, the four faces, the
## five inks, the ground tones and the three `ui.*` option rows (ADR-0011 Decisions 2 and 3), and a
## loader over a `MemoryDataSource`. No file is read.
class_name KitLookRows
extends RefCounted

## Where the kit's files live under the data root.
const ROOT: String = "res://assets/data/ui/"
## The settings files every options test needs beside the kit's.
const SETTINGS_ROOT: String = "res://assets/data/settings/"


## The knobs at the GDD's starting values (Tuning Knobs), with `overrides` merged over them.
static func knobs(overrides: Dictionary = {}) -> Dictionary:
	var values: Dictionary = {
		"min_window_w": 1280, "min_window_h": 720, "edge_margin": 8.0, "min_target": 16.0,
		"nav_side_weight": 2.0, "pointer_wake": 2.0, "scroll_lead": 1, "wheel_rows": 3,
		"scroll_rate": 12.0, "settle_dist": 6.0, "arrive_time": 0.12, "press_time": 0.06,
		"held_world_dim": 0.0, "notice_queue_max": 4, "message_lines_max": 3, "message_base": 1.5,
		"message_per_char": 0.06, "message_min": 2.0, "message_max": 8.0, "focus_cue_gap": 0.05,
		"device_swap_time": 0.1, "flash_max": 3.0, "text_growth": 0.4, "block_w_min": 190.0,
		"block_w_max": 288.0, "body_floor_div": 45.0, "body_px_min": 18.0, "small_caps_min": 6.0,
		"pointer_size": 12.0, "drag_start": 3.0, "working_step": 0.125,
		"picture_sizes": [16, 24, 32, 48, 64, 96],
	}
	values.merge(overrides, true)
	return values


## One look row: a choice at Rest, ink on vellum in the hand voice, with `overrides` merged over
## it (a key set to null is removed).
static func look_row(kind: String, state: String, overrides: Dictionary = {}) -> Dictionary:
	var row: Dictionary = {
		"kind": kind, "state": state, "ground": "vellum", "voice": "hand", "ink": "ink",
		"margins_u": [2.0, 2.0, 2.0, 2.0], "margins_px": [24, 24, 24, 24], "note": "stand_in",
	}
	for key: Variant in overrides:
		if overrides[key] == null:
			row.erase(key)
		else:
			row[key] = overrides[key]
	return row


## A choice in its five states with rule 7's shape signs, lettered as rule 7 allows, a label,
## the brass hand, a plain oak plate and a key.
static func look_rows() -> Array:
	return [
		look_row("choice", "rest"),
		look_row("choice", "focused", {"ink": "madder", "stroke": "under", "stroke_u": 1.0, "hand": "left", "hand_gap_u": 3.0}),
		look_row("choice", "pressed", {"ink": "madder", "stroke": "under", "stroke_u": 2.0, "hand": "left", "hand_gap_u": 0.5}),
		look_row("choice", "unavailable", {"ink": "faded_ink", "stroke": "through", "stroke_u": 1.0}),
		look_row("choice", "unavailable_focused", {"ink": "faded_ink", "stroke": "through", "stroke_u": 1.0, "hand": "left", "hand_gap_u": 3.0}),
		look_row("empty_row", "unavailable", {"ink": "faded_ink"}),
		look_row("empty_row", "unavailable_focused", {"ink": "faded_ink", "hand": "left", "hand_gap_u": 3.0}),
		look_row("label", "rest"),
		look_row("brass_hand", "rest", {"ground": "bright_brass", "voice": "small_caps", "ink": "dark_cut", "size_u": [12.0, 9.0]}),
		look_row("plate", "rest", {"ground": "oak", "voice": null, "ink": null, "texture": "oak_board"}),
		look_row("key", "rest", {"ground": "bright_brass", "voice": "small_caps", "ink": "dark_cut"}),
	]


## Rule 35's voices, each on the engine's fallback face (lead ruling 2026-12-13).
static func face_rows() -> Array:
	return [
		{"voice": "title", "face": "fallback", "note": "stand_in"},
		{"voice": "hand", "face": "fallback", "note": "stand_in"},
		{"voice": "reading", "face": "fallback", "note": "stand_in"},
		{"voice": "small_caps", "face": "fallback", "note": "stand_in"},
	]


## Rule 7's five inks.
static func ink_rows() -> Array:
	return [
		{"ink": "ink", "r": 34, "g": 26, "b": 18},
		{"ink": "note_ink", "r": 70, "g": 58, "b": 44},
		{"ink": "madder", "r": 128, "g": 30, "b": 24},
		{"ink": "faded_ink", "r": 104, "g": 92, "b": 78},
		{"ink": "dark_cut", "r": 40, "g": 28, "b": 12},
	]


## Ground tones, used flat while a ground has no texture.
static func ground_rows() -> Array:
	return [
		{"ground": "vellum", "r": 226, "g": 212, "b": 178, "note": "stand_in"},
		{"ground": "oak", "r": 92, "g": 62, "b": 36, "note": "stand_in"},
		{"ground": "bright_brass", "r": 196, "g": 160, "b": 82, "note": "stand_in"},
	]


## The three `ui.*` option rows (ADR-0011 Decision 2 rule 4; lead ruling: `auto` until chosen).
static func option_rows() -> Array:
	return [
		{"id": "ui.text_size", "kind": "word", "words": ["auto", "standard", "large", "largest"], "default_word": "auto"},
		{"id": "ui.plain_lettering", "kind": "flag", "default_flag": false},
		{"id": "ui.motion", "kind": "flag", "default_flag": true},
	]


## The files of a load: Settings' two, and the kit's six from the given parts.
static func files(look: Array = look_rows(), knob_overrides: Dictionary = {}) -> Dictionary:
	return {
		SETTINGS_ROOT + "settings_options.json": DataHarness.rows_text([]),
		SETTINGS_ROOT + "settings_knobs.json": DataHarness.knobs_text({"write_delay": 0.5, "retry_delay": 5.0}),
		ROOT + "ui_knobs.json": DataHarness.knobs_text(knobs(knob_overrides)),
		ROOT + "ui_look.json": DataHarness.rows_text(look),
		ROOT + "ui_faces.json": DataHarness.rows_text(face_rows()),
		ROOT + "ui_inks.json": DataHarness.rows_text(ink_rows()),
		ROOT + "ui_grounds.json": DataHarness.rows_text(ground_rows()),
		ROOT + "ui_options.json": DataHarness.rows_text(option_rows()),
		ROOT + "ui_sounds.json": DataHarness.rows_text([]),
	}


## Loads `files` with the Settings, kit and Sound schemas. Sound's own files (no definitions) are
## added under any not given, because the kit's `ui_sounds` rows go into Sound's `sound_defs`
## (interface-kit story 015).
static func load_files(loaded: Dictionary) -> DataHarness:
	var all: Dictionary = SoundDefs.files([])
	all.merge(loaded, true)
	var schemas: Array[Schema] = [SettingsSchema.new(), KitLookSchema.new(), SoundSchema.new()]
	return DataHarness.run(all, schemas)
