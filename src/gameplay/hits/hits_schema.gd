## Hits' data (ADR-0018 Decision 7; ADR-0007): `hits_tuning.json` (every knob of the GDD's Tuning
## Knobs, held to its safe range) and `hits_kinds.json` (rule 18's kinds of harm), which other
## owners add to with `extra_rows_file(..., &"hits_kinds")`. Ids share one space, so a kind a
## second owner names again is refused and reported (ADR-0007 Decision 2).
class_name HitsSchema
extends Schema

const _OWNER: StringName = &"hits-damage-and-defence"


## Declares Hits' files.
func _init() -> void:
	super(&"hits")
	var knobs: RowSpec = RowSpec.new()
	_whole(knobs, &"glance_line", 0, 40, "Quality roll at or below this glances; below telling_line (formula 4).")
	_whole(knobs, &"telling_line", 80, 100, "Quality roll above this is telling (formula 4).")
	_number(knobs, &"glance_mult", 0.25, 0.75, "Harm multiplier of a glancing blow (formula 5).")
	_number(knobs, &"telling_mult", 1.25, 2.0, "Harm multiplier of a telling blow (formula 5).")
	_whole(knobs, &"lean_per_edge", 2, 6, "Keenness and slip per point of Aim or Quickness edge (formula 10).")
	_whole(knobs, &"fortune_lean", 0, 4, "Lean per point of Fortune edge difference (formula 3).")
	_whole(knobs, &"lean_limit", 20, 60, "The lean is held to plus or minus this (formula 3).")
	_whole(knobs, &"might_per_edge", 1, 4, "Might per point of Brawn edge (formula 10).")
	_number(knobs, &"armour_leak", 0.1, 0.5, "Share of armour's cut a light blow still takes (formula 5).")
	_whole(knobs, &"ward_min", -100, -50, "Lowest ward, in per cent (rule 18).")
	_whole(knobs, &"ward_max", 75, 95, "Highest ward, in per cent (rule 18).")
	_number(knobs, &"turned_share", 0.3, 0.7, "Share of harm armour must take for a turned blow (rule 26).")
	_number(knobs, &"bearing_dead_zone", 0.05, 0.4, "Metres from a burst's centre with no push (rule 22).", &"m")
	_whole(knobs, &"hero_footing", 10, 40, "A hero's base footing (rule 24).")
	_number(knobs, &"stagger_rest", 0.5, 3.0, "World seconds before a receiver can stagger again (formula 6).", &"s")
	_whole(knobs, &"max_targets_limit", 4, 16, "Most receivers one strike may take (rule 5).")
	_number(knobs, &"safe_fall", 1.0, 6.0, "Metres a fall may be before it costs (formula 7).", &"m")
	_whole(knobs, &"fall_pct_start", 2, 10, "Per cent of the health limit a fall past safe_fall costs (formula 7).")
	_number(knobs, &"fall_double_m", 1.5, 5.0, "Metres over which a fall's cost doubles (formula 7).", &"m")
	_whole(knobs, &"fall_pct_max", 50, 100, "Most per cent of the health limit one fall costs (formula 7).")
	_whole(knobs, &"return_pct", 0, 40, "Per cent of the health limit a return to safe ground costs (formula 8).")
	_number(knobs, &"fall_merge_time", 0.5, 2.0, "World seconds a landing and a return merge within (rule 23).", &"s")
	_whole(knobs, &"max_shots", 16, 256, "Most shots in flight; more are refused (rule 8).")
	_whole(knobs, &"account_keep", 8, 128, "Hit accounts kept to read back (rule 25).")
	knobs.check_row(hold_glance_below_telling)
	knobs_file(&"hits_tuning", 1, true, knobs, HitsTuning.from_row)

	var kinds: RowSpec = RowSpec.new()
	kinds.ident(&"id").means("The kind's id; one id space across owners (rule 18).").owned_by(_OWNER)
	kinds.flag(&"armour_meets").means("True when armour meets this kind (rule 18).").owned_by(_OWNER)
	kinds.text_keys_from_id(PackedStringArray([HarmKind.NAME_KEY_PATTERN]))
	table_file(&"hits_kinds", 1, true, kinds, HarmKind.from_row)


## Tuning Knobs: `glance_line` must stay below `telling_line`. A pair that breaks it holds
## `glance_line` to `telling_line` - 1 and is reported. With both knobs held to their safe ranges
## it cannot happen; it guards a range widened later.
static func hold_glance_below_telling(values: Dictionary, out: CheckSink) -> void:
	var limit: int = int(values["telling_line"]) - 1
	if int(values["glance_line"]) > limit:
		out.hold("knobs.glance_line", "below telling_line (%d)" % values["telling_line"], values["glance_line"], limit)
		values["glance_line"] = limit


func _number(knobs: RowSpec, key: StringName, lo: float, hi: float, meaning: String, unit: StringName = &"") -> void:
	knobs.number(key, lo, hi, unit).on_bad(Bad.CLAMP).means(meaning).owned_by(_OWNER)


func _whole(knobs: RowSpec, key: StringName, lo: int, hi: int, meaning: String) -> void:
	knobs.whole(key, lo, hi).on_bad(Bad.CLAMP).means(meaning).owned_by(_OWNER)
