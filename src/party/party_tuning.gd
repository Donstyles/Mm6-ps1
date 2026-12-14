## Heroes and party's knobs (`assets/data/party/party_knobs.json`), each whole and held to the
## GDD's safe range at load, sealed after Boot (GDD Tuning Knobs; ADR-0007 Decisions 5 and 7;
## ADR-0018 Key Interfaces). A rule takes this record as an argument, never a constant
## (ADR-0018 Decision 1).
##
## Example:
## [codeblock]
## var tuning: PartyTuning = catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning
## var edge: int = PartyFormulas.edge(19, tuning.attr_baseline, tuning.attr_step)
## [/codeblock]
class_name PartyTuning
extends RefCounted

## The knob names, in the file's order.
const KNOB_NAMES: Array[StringName] = [
	&"attr_baseline", &"attr_step", &"attr_natural_max", &"attr_final_max", &"attr_min",
	&"start_attr_total", &"pool_limit_cap", &"hurt_pct", &"grave_pct", &"flat_limit_low",
	&"flat_limit_high", &"pct_limit_low", &"pct_limit_high", &"max_modifiers_per_bearer", &"hero_name_max",
]

## The value of an ordinary person; edge 0 starts here (formula 2; safe 8 to 12).
var attr_baseline: int:
	set(value):
		if _write_ok(&"attr_baseline"):
			attr_baseline = value
## Points of attribute per point of edge (formula 2; safe 2 to 6, never below 1).
var attr_step: int:
	set(value):
		if _write_ok(&"attr_step"):
			attr_step = value
## Highest natural value of an attribute (rule 4; safe 30 to 70); never above attr_final_max.
var attr_natural_max: int:
	set(value):
		if _write_ok(&"attr_natural_max"):
			attr_natural_max = value
## Highest final value of an attribute (rule 4; safe 60 to 99).
var attr_final_max: int:
	set(value):
		if _write_ok(&"attr_final_max"):
			attr_final_max = value
## Lowest value of an attribute (rule 4). Not a knob: fixed at 1, kept as data.
var attr_min: int:
	set(value):
		if _write_ok(&"attr_min"):
			attr_min = value
## What every calling's starting spread adds up to (rule 3; safe 70 to 98).
var start_attr_total: int:
	set(value):
		if _write_ok(&"start_attr_total"):
			start_attr_total = value
## Highest health or mana limit (formulas 3 and 4; safe 500 to 999).
var pool_limit_cap: int:
	set(value):
		if _write_ok(&"pool_limit_cap"):
			pool_limit_cap = value
## At or below this share of the limit a hero is Hurt (formula 5; safe 40 to 75); above grave_pct.
var hurt_pct: int:
	set(value):
		if _write_ok(&"hurt_pct"):
			hurt_pct = value
## At or below this share of the limit a hero is Grave (formula 5; safe 10 to 40).
var grave_pct: int:
	set(value):
		if _write_ok(&"grave_pct"):
			grave_pct = value
## Lowest value of a flat modifier (rule 13); catches faulty data.
var flat_limit_low: int:
	set(value):
		if _write_ok(&"flat_limit_low"):
			flat_limit_low = value
## Highest value of a flat modifier (rule 13); catches faulty data.
var flat_limit_high: int:
	set(value):
		if _write_ok(&"flat_limit_high"):
			flat_limit_high = value
## Lowest value of a percent modifier (rule 13); fixed at -100.
var pct_limit_low: int:
	set(value):
		if _write_ok(&"pct_limit_low"):
			pct_limit_low = value
## Highest value of a percent modifier (rule 13; safe 200 to 500).
var pct_limit_high: int:
	set(value):
		if _write_ok(&"pct_limit_high"):
			pct_limit_high = value
## Most modifiers one bearer holds (rule 13; safe 64 to 256).
var max_modifiers_per_bearer: int:
	set(value):
		if _write_ok(&"max_modifiers_per_bearer"):
			max_modifiers_per_bearer = value
## Most characters in a hero's name (rule 2; safe 8 to 16).
var hero_name_max: int:
	set(value):
		if _write_ok(&"hero_name_max"):
			hero_name_max = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("PartyTuning: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from the checked knobs (ADR-0007 Decision 7); checks nothing.
static func from_row(row: Dictionary) -> PartyTuning:
	var record: PartyTuning = PartyTuning.new()
	for knob: StringName in KNOB_NAMES:
		record.set(knob, row[knob])
	record._sealed = true
	return record


## Returns true once the record is sealed.
func is_sealed() -> bool:
	return _sealed


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("PartyTuning is read-only: %s" % field)
	return not _sealed
