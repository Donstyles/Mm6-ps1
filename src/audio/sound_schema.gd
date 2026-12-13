## Sound's data (ADR-0012 Decision 13): `sound_knobs.json` (every Design knob, held to its safe
## range), `sound_profiles.json` (rule 11), `sound_rooms.json` (rule 14), `sound_options.json` (the
## seven options, rows into `settings_options`) and `sound_defs.json` (rule 2), which other owners
## add to with `extra_rows_file(..., &"sound_defs")`.
class_name SoundSchema
extends Schema

## The five volume options whose `hi` must equal `volume_steps` (GDD rule 4).
const VOLUME_OPTIONS: Array[StringName] = [
	&"sound.master_volume", &"sound.music_volume", &"sound.effects_volume", &"sound.voices_volume",
	&"sound.interface_volume",
]
## The words a definition's `note` may hold: `stand_in` marks a stand-in take.
const NOTE_WORDS: Array[StringName] = [&"stand_in"]
const _OWNER: StringName = &"sound-playback-and-mix"


## Declares Sound's five files.
func _init() -> void:
	super(&"sound")
	var knobs: RowSpec = RowSpec.new()
	_number(knobs, &"slider_range_db", 20.0, 60.0, "How far below full level step 1 would be, in dB (formula 1).")
	_whole(knobs, &"volume_steps", 10, 10, "Steps above silence of each volume option; held to 10, not a knob (formula 1).")
	_whole(knobs, &"max_voices", 16, 64, "Most counted sounds heard at once (rule 18).")
	_whole(knobs, &"critical_reserve", 2, 64, "Counted voices only Critical sounds may use; held below max_voices (rule 18).")
	_whole(knobs, &"interface_voices", 2, 8, "Voices of the Interface group's own share (rule 18).")
	_whole(knobs, &"music_voices", 1, 4, "Voices of the Music group's own share; provisional (rule 3).")
	_whole(knobs, &"fade_spare_voices", 0, 16, "Voices kept for displaced sounds fading out (ADR-0012 Decision 8).")
	_number(knobs, &"hold_fade", 0.01, 0.1, "Seconds a held sound takes to fall silent or rise again (rule 6).")
	_number(knobs, &"steal_fade", 0.02, 0.2, "Seconds a stopped or replaced sound fades over (rules 16 to 18).")
	_number(knobs, &"wake_fade", 0.1, 1.0, "Seconds a waking loop rises over (States).")
	_number(knobs, &"unload_fade", 0.1, 2.0, "Seconds a removed source's loop fades over (rule 26).")
	_number(knobs, &"focus_fade", 0.05, 1.0, "Seconds the mix fades over when the window loses or regains focus (rule 23).")
	_number(knobs, &"held_music_cut", -18.0, 0.0, "Lowering of the Music group while the level is Stopped, in dB (rule 9).")
	_number(knobs, &"duck_depth_tell", -9.0, 0.0, "Lowering a Tell asks for, in dB (formula 5).")
	_number(knobs, &"duck_depth_signature", -15.0, 0.0, "Lowering a Signature sound asks for, in dB (formula 5).")
	_number(knobs, &"duck_depth_critical", -18.0, 0.0, "Lowering a Critical sound asks for, in dB (formula 5).")
	_number(knobs, &"duck_gain_floor", 0.02, 0.2, "Faintest ear gain that still lowers the rest (formula 5).")
	_number(knobs, &"duck_attack", 0.01, 0.2, "Seconds within which lowering arrives (rule 19).")
	_number(knobs, &"duck_release", 0.1, 2.0, "Seconds over which lowering lifts (rule 19).")
	_number(knobs, &"party_pan_width", 0.0, 1.0, "How far the outer heroes lean (formula 2).")
	_number(knobs, &"pan_width", 0.3, 1.0, "The furthest a placed sound may lean (formula 4).")
	_number(knobs, &"falloff_power", 1.0, 3.0, "The shape of the fade with distance (formula 3).")
	_number(knobs, &"blocked_cut", -18.0, 0.0, "Lowering of a sound behind a wall, in dB (rule 12).")
	_number(knobs, &"blocked_fade", 0.05, 0.5, "Seconds a change of blocked takes (rule 12).")
	_number(knobs, &"recheck_time", 0.1, 1.0, "Seconds between wall and sleeping-loop checks, interface clock (rules 12, 18).")
	_whole(knobs, &"wall_rays_max", 1, 32, "Most wall rechecks a frame (ADR-0012 Decision 10).")
	_number(knobs, &"room_change_time", 0.2, 3.0, "Seconds a change of room sound takes (rule 14).")
	_number(knobs, &"output_ceiling", -3.0, -0.1, "The limiter's ceiling on the whole mix, in dB (rule 24).")
	_number(knobs, &"limiter_release", 0.01, 1.0, "The limiter's release, in seconds (ADR-0012 Decision 12).")
	_whole(knobs, &"default_max_instances", 1, 8, "max_instances of a definition that states none (rule 16).")
	_number(knobs, &"default_min_gap", 0.0, 0.5, "min_gap of a definition that states none, in seconds (rule 16).")
	_whole(knobs, &"period_rate", 11025, 44100, "Most samples a second of an Ambience, Effects or Voices take (rule 25).")
	_number(knobs, &"decay_full_s", 1.0, 10.0, "Decay in seconds that maps to the reverb's full room_size (ADR-0012 Decision 11).")
	_whole(knobs, &"takes_seed", 0, 9007199254740991, "Seed of the `sound.takes` presentation stream (ADR-0012 Decision 8).")
	knobs.flag(&"keep_level_across_lean").means("Keep a leaning voice's level (ADR-0012 Decision 1).").owned_by(&"ADR-0012")
	knobs.list_of(&"no_world_modes", RowSpec.new().ident(&"mode"), 0, 16) \
		.means("Base modes with no world, where rule 9's music cut does not apply.").owned_by(_OWNER)
	knobs.check_row(_hold_reserve)
	knobs_file(&"sound_knobs", 1, true, knobs, SoundTuning.from_row)

	var profiles: RowSpec = RowSpec.new()
	profiles.ident(&"id")
	profiles.number(&"near", 0.5, 20.0, &"m").means("Full level within this distance (formula 3).")
	profiles.number(&"far", 1.5, 400.0, &"m").means("Gone at this distance (formula 3).")
	profiles.check_row(_check_profile)
	table_file(&"sound_profiles", 1, true, profiles, SoundProfile.from_row)

	var rooms: RowSpec = RowSpec.new()
	rooms.ident(&"id")
	rooms.number(&"wet_db", -30.0, -6.0, &"dB").nullable().means("Echo level; unset is no echo (rule 14).")
	rooms.number(&"decay_s", 0.2, 4.0, &"s").nullable().means("Echo decay by 60 dB (rule 14).")
	rooms.number(&"damping", 0.0, 1.0).nullable().means("Echo damping, 0 bright to 1 dull (rule 14).")
	rooms.number(&"reverb_wet", 0.0, 1.0).nullable().means("By-ear override of the reverb's wet.")
	rooms.number(&"reverb_room_size", 0.0, 1.0).nullable().means("By-ear override of the reverb's room size.")
	rooms.number(&"reverb_predelay_ms", 20.0, 500.0, &"ms").nullable().means("By-ear override of the pre-delay.")
	rooms.check_row(_check_room)
	table_file(&"sound_rooms", 1, true, rooms, SoundRoom.from_row)

	extra_rows_file(&"sound_options", 1, true, &"settings_options")

	var defs: RowSpec = RowSpec.new()
	defs.dotted_key(&"id")
	defs.word(&"group", SoundKinds.GROUP_WORDS)
	defs.word(&"importance", SoundKinds.IMPORTANCE_WORDS)
	defs.word(&"clock", SoundKinds.CLOCK_WORDS).nullable()
	defs.flag(&"follows_world_speed").optional(false)
	defs.word(&"placement", SoundKinds.PLACEMENT_WORDS)
	defs.flag(&"loop")
	defs.list_of(&"takes", RowSpec.new().dotted_key(&"take"), 1, 8) \
		.means("Takes under res://assets/audio/, dots for folders, .wav added (rule 15).")
	defs.number(&"level_db", -24.0, 6.0, &"dB")
	defs.number(&"pitch_spread", 0.0, 2.0, &"semitones").optional(0.0)
	defs.number(&"level_spread", 0.0, 3.0, &"dB").optional(0.0)
	defs.ref(&"profile", &"sound_profiles").nullable()
	defs.flag(&"through_walls")
	defs.whole(&"max_instances", 1, 8).optional_from_knob(&"sound_knobs", &"default_max_instances")
	defs.number(&"min_gap", 0.0, 2.0, &"s").optional_from_knob(&"sound_knobs", &"default_min_gap")
	defs.flag(&"takes_pitch").optional(false)
	defs.flag(&"takes_from").optional(false)
	defs.ident(&"visible_equivalent").nullable().means("What shows the same on screen (rule 21).")
	defs.text_key(&"caption_key").nullable()
	defs.word(&"note", NOTE_WORDS).nullable() \
		.means("stand_in: a stand-in take, for the sound designer to replace by ear (sound story 002).")
	defs.check_row(_check_def)
	table_file(&"sound_defs", 1, true, defs, SoundDef.from_row)

	check_across(_check_volume_rows)
	check_across(_report_quiet_tells)


func _number(knobs: RowSpec, key: StringName, lo: float, hi: float, meaning: String) -> void:
	knobs.number(key, lo, hi).on_bad(Bad.CLAMP).means(meaning).owned_by(_OWNER)


func _whole(knobs: RowSpec, key: StringName, lo: int, hi: int, meaning: String) -> void:
	knobs.whole(key, lo, hi).on_bad(Bad.CLAMP).means(meaning).owned_by(_OWNER)


# Decision 8: critical_reserve at or above max_voices is held to max_voices - 1 and reported.
func _hold_reserve(values: Dictionary, out: CheckSink) -> void:
	var limit: int = int(values["max_voices"]) - 1
	if int(values["critical_reserve"]) > limit:
		out.hold("knobs.critical_reserve", "below max_voices (%d)" % values["max_voices"], values["critical_reserve"], limit)
		values["critical_reserve"] = limit


# Rule 11: far at least near + 1 m.
func _check_profile(row: Dictionary, out: CheckSink) -> void:
	if float(row["far"]) < float(row["near"]) + 1.0:
		out.refuse_row("%s.far" % row["id"], "at least near + 1 (%s)" % (float(row["near"]) + 1.0), row["far"])


# Rule 14: a room with an echo states its decay and damping.
func _check_room(row: Dictionary, out: CheckSink) -> void:
	if row["wet_db_set"] and not (row["decay_s_set"] and row["damping_set"]):
		out.refuse_row("%s.decay_s" % row["id"], "decay_s and damping for a room with an echo", "missing")


# Rule 2: a Placed sound names its profile; rule 21: Tell and above names a visible equivalent;
# rule 20: a Tell-or-above loop outside Music and Ambience is reported and kept.
func _check_def(row: Dictionary, out: CheckSink) -> void:
	var id: String = String(row["id"])
	if row["placement"] == &"placed" and not row["profile_set"]:
		out.refuse_row("%s.profile" % id, "a profile for a Placed sound", "none")
		return
	var importance: SoundKinds.Importance = SoundKinds.importance_of(row["importance"])
	if importance >= SoundKinds.Importance.TELL and not row["visible_equivalent_set"]:
		out.refuse_row("%s.visible_equivalent" % id, "a visible equivalent at Tell and above", "none")
		return
	if importance >= SoundKinds.Importance.TELL and row["loop"] and row["group"] != &"music" and row["group"] != &"ambience":
		out.remark("%s.loop" % id, "no warning loop outside Music and Ambience (rule 20)", "a loop")


# ADR-0012 Decision 13: each volume row's hi equals volume_steps, or the options file is refused.
func _check_volume_rows(view: DataView, out: CheckSink) -> void:
	var steps: Variant = view.knob_value(&"sound_knobs", &"volume_steps")
	if steps == null:
		return
	for row: Dictionary in view.rows_of_table(&"settings_options"):
		if VOLUME_OPTIONS.has(row["id"]) and (not row["hi_set"] or float(row["hi"]) != float(steps)):
			out.refuse_file("sound_options.%s.hi" % row["id"], "volume_steps (%d)" % steps, row["hi"])


# Formula 5: a Tell or above whose loudest at the listener's feet is under duck_gain_floor can
# never lower the rest; reported and kept.
func _report_quiet_tells(view: DataView, out: CheckSink) -> void:
	var floor_gain: Variant = view.knob_value(&"sound_knobs", &"duck_gain_floor")
	if floor_gain == null:
		return
	for row: Dictionary in view.rows_of_table(&"sound_defs"):
		if SoundKinds.importance_of(row["importance"]) < SoundKinds.Importance.TELL:
			continue
		var lowest: float = pow(10.0, (float(row["level_db"]) - float(row["level_spread"])) / 20.0)
		if lowest < float(floor_gain):
			out.remark("sound_defs.%s.level_db" % row["id"], "a Tell or above at or over duck_gain_floor", lowest)
