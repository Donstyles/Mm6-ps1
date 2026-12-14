## The kit's data (ADR-0011 Decisions 2, 3 and 9): `ui_knobs.json` (every Design knob, held to its
## safe range), `ui_look.json` (per piece kind and state, rule 7's lettering pairs checked),
## `ui_faces.json` (rule 35's voices), `ui_inks.json` (rule 7's inks), `ui_grounds.json` (ground
## tones and materials) and `ui_options.json` (the three `ui.*` options, rows into
## `settings_options`).
class_name KitLookSchema
extends Schema

## The kinds of rule 6's table, and the kit's own parts that have a look of their own (`title`: a
## screen's title in the title voice, rule 35; story 013; `empty_row`: a list's "nothing here" row,
## rule 15; story 020; `status_line`: a screen's one line saying what the game is doing, as Loading's,
## rule 11; story 044).
const KINDS: Array[StringName] = [
	&"plate", &"title", &"label", &"text_block", &"choice", &"key", &"toggle", &"stepper", &"slider", &"list",
	&"grid", &"tabs", &"bar", &"action_shape", &"picture", &"mark", &"prompt", &"text_field",
	&"working_mark", &"notice", &"message_line", &"pointer", &"table_top", &"reason_line", &"brass_hand",
	&"empty_row", &"status_line",
]
## Rule 7's five states; the index of each is its `KitPiece.Look` value.
const STATES: Array[StringName] = [&"rest", &"focused", &"pressed", &"unavailable", &"unavailable_focused"]
## Rule 35's voices, and the small capitals cut in brass.
const VOICES: Array[StringName] = [&"title", &"hand", &"reading", &"small_caps"]
## Rule 7's inks.
const INKS: Array[StringName] = [&"ink", &"note_ink", &"madder", &"faded_ink", &"dark_cut"]
## The grounds a piece is made of (art bible Section 7).
const GROUNDS: Array[StringName] = [&"vellum", &"oak", &"bright_brass", &"old_brass", &"iron", &"glass", &"leather"]
## Rule 7's stroke on a line of words: none, one stroke under the words, or one stroke through them.
const STROKES: Array[StringName] = [&"none", &"under", &"through"]
## Where rule 7's brass hand lies beside the piece: none, at the left of its words, or above it.
const HANDS: Array[StringName] = [&"none", &"left", &"above"]
## A row's art is the final art or a stand-in (lead ruling 2026-12-13).
const NOTES: Array[StringName] = [&"final", &"stand_in"]
## Rule 7's lettering table: each ink and the one ground it may be lettered on.
const INK_GROUNDS: Dictionary = {
	&"ink": [&"vellum"], &"note_ink": [&"vellum"], &"madder": [&"vellum"], &"faded_ink": [&"vellum"],
	&"dark_cut": [&"bright_brass"],
}
## Rule 7's states and the inks each may letter in: faded ink only for an unavailable line, madder
## for the line with focus (and at Rest for headings and first letters).
const STATE_INKS: Dictionary = {
	&"rest": [&"ink", &"note_ink", &"madder", &"dark_cut"],
	&"focused": [&"madder", &"dark_cut"],
	&"pressed": [&"madder", &"dark_cut"],
	&"unavailable": [&"faded_ink", &"dark_cut"],
	&"unavailable_focused": [&"faded_ink", &"dark_cut"],
}
## Rule 7's named exception (2026-12-14, story 044's art-director review; story 046): the kinds that
## take focus and cannot act, which have no Focused look. Their focused row letters in an ink rule 7
## allows at Rest, and no row of theirs carries a stroke or a hand. Only `status_line`: the
## exception does not reach `choice` or any other kind.
const DRAWN_AS_REST: Array[StringName] = [&"status_line"]
const _OWNER: StringName = &"interface-foundation"
# key, whole, lo, hi, meaning (GDD Tuning Knobs)
const _KNOBS: Array = [
	[&"min_window_w", true, 1280, 1920, "Narrowest window the player may drag to, in screen pixels (rule 5)."],
	[&"min_window_h", true, 720, 1080, "Shortest window the player may drag to, in screen pixels (rule 5)."],
	[&"edge_margin", false, 4, 16, "Units between the edge frame and the HUD pieces (formula 3)."],
	[&"min_target", false, 16, 24, "Smallest piece the pointer may be asked to hit, in units (rule 9)."],
	[&"nav_side_weight", false, 1, 4, "Weight of the sideways distance in formula 4."],
	[&"pointer_wake", false, 1, 8, "Units the pointer must move before it takes focus (rule 13)."],
	[&"scroll_lead", true, 0, 3, "Rows kept in view beyond the focus (formula 7)."],
	[&"wheel_rows", true, 1, 5, "Rows a wheel notch scrolls."],
	[&"scroll_rate", false, 6, 24, "Rows a second a held stick scrolls at a full push."],
	[&"settle_dist", false, 0, 12, "Units a screen comes into place over (formula 9)."],
	[&"arrive_time", false, 0, 0.15, "Seconds a screen takes to settle (formula 9); 0.15 is the art bible's limit."],
	[&"press_time", false, 0.03, 0.12, "Seconds the Pressed look shows (rule 7)."],
	[&"held_world_dim", false, 0, 0.5, "Share the held world behind a panel is darkened by (rule 10)."],
	[&"notice_queue_max", true, 2, 8, "Most notices that may wait (rule 24)."],
	[&"message_lines_max", true, 1, 5, "Most message lines shown at once (rule 25)."],
	[&"message_base", false, 1, 3, "Seconds every message shows before its length counts (formula 6)."],
	[&"message_per_char", false, 0.03, 0.1, "Seconds a message shows for each character (formula 6)."],
	[&"message_min", false, 1, 4, "Shortest a message shows, in seconds (formula 6)."],
	[&"message_max", false, 4, 15, "Longest a message shows, in seconds (formula 6)."],
	[&"focus_cue_gap", false, 0.03, 0.15, "Least seconds between two focus ticks (rule 41)."],
	[&"device_swap_time", false, 0.05, 0.25, "Seconds before pictures follow a change of device (rule 27)."],
	[&"flash_max", false, 1, 3, "Most flashes a second any mark may make."],
	[&"text_growth", false, 0.3, 0.6, "Room a one-line piece leaves for longer languages (rule 37)."],
	[&"block_w_min", false, 100, 400, "Narrowest text block in units, set by formula 8; held at or under block_w_max."],
	[&"block_w_max", false, 100, 400, "Widest text block in units, set by formula 8."],
	[&"body_floor_div", false, 30, 60, "Divisor of the window height in the text floor (formula 5)."],
	[&"body_px_min", false, 14, 24, "Least screen pixels of a reading body (formula 5)."],
	[&"small_caps_min", false, 5, 8, "Least height of small capitals, in units (rule 36)."],
	[&"pointer_size", false, 8, 16, "Height of the game's pointer, in units (rule 45)."],
	[&"drag_start", false, 2, 8, "Units the pointer moves with a button down before a drag starts."],
	[&"working_step", false, 0.08, 0.25, "Seconds between the working mark's ticks."],]


## Declares the kit's six files.
func _init() -> void:
	super(&"ui")
	var knobs: RowSpec = RowSpec.new()
	for knob: Array in _KNOBS:
		var field: FieldSpec = knobs.whole(knob[0], int(knob[2]), int(knob[3])) if knob[1] \
				else knobs.number(knob[0], float(knob[2]), float(knob[3]))
		field.on_bad(Bad.CLAMP).means(knob[4]).owned_by(_OWNER)
	knobs.list_of(&"picture_sizes", RowSpec.new().whole(&"size", 8, 128), 1, 8) \
		.means("The fixed picture box heights, in units (rule 6).").owned_by(_OWNER)
	knobs.check_row(_hold_block_widths)
	knobs_file(&"ui_knobs", 1, true, knobs, KitKnobs.from_row)

	var look: RowSpec = RowSpec.new().keyed_by([&"kind", &"state"])
	look.word(&"kind", KINDS)
	look.word(&"state", STATES)
	look.word(&"ground", GROUNDS).means("What the piece is made of (rule 7's \"On\").")
	look.ident(&"texture").nullable().means("Material under res://assets/ui/materials/<id>/; unset draws the ground's tone.")
	look.list_of(&"margins_u", RowSpec.new().number(&"m", 0.0, 64.0), 4, 4).optional([0.0, 0.0, 0.0, 0.0]) \
		.means("Nine-slice margins in units: left, top, right, bottom.")
	look.list_of(&"margins_px", RowSpec.new().whole(&"m", 0, 1024), 4, 4).optional([0, 0, 0, 0]) \
		.means("Nine-slice margins in source pixels: left, top, right, bottom.")
	look.flag(&"tile_middle").optional(false)
	look.flag(&"tile_edges").optional(false)
	look.ident(&"shadow").nullable().means("Shadow material, drawn as a second nine-slice.")
	look.list_of(&"shadow_offset_u", RowSpec.new().number(&"o", -8.0, 8.0), 2, 2).optional([0.0, 0.0])
	look.word(&"voice", VOICES).nullable().means("The face the piece letters in (rule 35).")
	look.word(&"ink", INKS).nullable().means("The ink the piece letters in (rule 7).")
	look.word(&"stroke", STROKES).optional(&"none").means("Rule 7's stroke: under the words (focus), through them (unavailable), or none.")
	look.number(&"stroke_u", 0.0, 8.0).optional(0.0) \
		.means("The stroke's width in units; on the brass hand, the width of its cut edge.")
	look.word(&"hand", HANDS).optional(&"none").means("Where rule 7's brass hand lies in this state, or none.")
	look.number(&"hand_gap_u", 0.0, 16.0).optional(0.0) \
		.means("Units between the hand's point and the words; small when Pressed drives it against them.")
	look.list_of(&"size_u", RowSpec.new().number(&"s", 0.0, 64.0), 2, 2).optional([0.0, 0.0]) \
		.means("A mark's own size in units, width then height (the brass hand).")
	look.word(&"note", NOTES)
	look.check_row(_check_look_row)
	table_file(&"ui_look", 1, true, look, KitLookEntry.from_row)

	var faces: RowSpec = RowSpec.new().keyed_by([&"voice"])
	faces.word(&"voice", VOICES)
	faces.ident(&"face").means("`fallback` for the engine's fallback face, else res://assets/ui/faces/<id>/<id>.ttf.")
	faces.word(&"note", NOTES)
	table_file(&"ui_faces", 1, true, faces, KitFace.from_row)

	var inks: RowSpec = RowSpec.new().keyed_by([&"ink"])
	inks.word(&"ink", INKS)
	_rgb(inks)
	table_file(&"ui_inks", 1, true, inks, KitTone.from_ink_row)

	var grounds: RowSpec = RowSpec.new().keyed_by([&"ground"])
	grounds.word(&"ground", GROUNDS)
	_rgb(grounds)
	grounds.word(&"note", NOTES)
	table_file(&"ui_grounds", 1, true, grounds, KitTone.from_ground_row)

	extra_rows_file(&"ui_options", 1, true, &"settings_options")
	# Rule 41's ten cues, rows of Sound's `sound_defs` (ADR-0012 Decision 13; story 015). Not
	# required: a load without Sound's schema (the kit's own test harness) has no `sound_defs`.
	extra_rows_file(&"ui_sounds", 1, false, &"sound_defs")


## True when rule 7 lets `state` letter in `ink` on `ground`; `kind`, when given, applies the
## `DRAWN_AS_REST` exception (a status line's focused row letters as at Rest).
static func pair_allowed(state: StringName, ink: StringName, ground: StringName, kind: StringName = &"") -> bool:
	return (INK_GROUNDS.get(ink, []) as Array).has(ground) and state_inks(state, kind).has(ink)


## The inks rule 7 allows `kind` to letter in at `state`: `STATE_INKS`, except that a kind in
## `DRAWN_AS_REST` letters at `focused` in the inks of `rest`.
static func state_inks(state: StringName, kind: StringName = &"") -> Array:
	if state == &"focused" and DRAWN_AS_REST.has(kind):
		return STATE_INKS[&"rest"] as Array
	return STATE_INKS.get(state, []) as Array


func _rgb(rows: RowSpec) -> void:
	rows.whole(&"r", 0, 255)
	rows.whole(&"g", 0, 255)
	rows.whole(&"b", 0, 255)


# Formula 8: block_w_min above block_w_max is held to block_w_max and reported.
func _hold_block_widths(values: Dictionary, out: CheckSink) -> void:
	if float(values["block_w_min"]) > float(values["block_w_max"]):
		out.hold("knobs.block_w_min", "at most block_w_max (%s)" % values["block_w_max"], values["block_w_min"], values["block_w_max"])
		values["block_w_min"] = values["block_w_max"]


# Rule 7: a stroke has a width; a piece that cannot act shows no stroke and no hand; then the
# lettering pairs.
func _check_look_row(row: Dictionary, out: CheckSink) -> void:
	var where: String = "%s.%s" % [row["kind"], row["state"]]
	if StringName(row["stroke"]) != &"none" and float(row["stroke_u"]) <= 0.0:
		out.refuse_row("%s.stroke_u" % where, "a width above 0 for a stroke", row["stroke_u"])
		return
	if DRAWN_AS_REST.has(StringName(row["kind"])):
		if StringName(row["stroke"]) != &"none":
			out.refuse_row("%s.stroke" % where, "no stroke on a piece that cannot act", row["stroke"])
			return
		if StringName(row["hand"]) != &"none":
			out.refuse_row("%s.hand" % where, "no hand on a piece that cannot act", row["hand"])
			return
	_check_lettering(row, out)


# Rule 7 (AC-09): lettering names its voice and ink together, and only in the table's pairs.
func _check_lettering(row: Dictionary, out: CheckSink) -> void:
	var where: String = "%s.%s" % [row["kind"], row["state"]]
	if row["voice_set"] != row["ink_set"]:
		out.refuse_row("%s.voice" % where, "a voice and an ink together, or neither", "only one")
		return
	if not row["ink_set"]:
		return
	if not (INK_GROUNDS[row["ink"]] as Array).has(row["ground"]):
		out.refuse_row("%s.ground" % where, "a ground rule 7 letters %s on" % row["ink"], row["ground"])
		return
	if not state_inks(StringName(row["state"]), StringName(row["kind"])).has(row["ink"]):
		out.refuse_row("%s.ink" % where, "an ink rule 7 allows at %s" % row["state"], row["ink"])
