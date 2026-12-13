## Hits' Design knobs (`assets/data/hits/hits_tuning.json`), each held to the GDD's safe range
## at load and sealed after Boot (GDD Tuning Knobs; ADR-0007; ADR-0018 Decision 7).
class_name HitsTuning
extends RefCounted

## The most harm one hit can do: equal to Heroes and party's `pool_limit_cap`, a constant and not a
## knob (GDD Tuning Knobs, last paragraph).
const HARM_CAP: int = 999

## Quality roll at or below this glances (formula 4).
var glance_line: int:
	set(value):
		if _write_ok(&"glance_line"):
			glance_line = value
## Quality roll above this is telling; held above glance_line (formula 4).
var telling_line: int:
	set(value):
		if _write_ok(&"telling_line"):
			telling_line = value
## Harm multiplier of a glancing blow (formula 5).
var glance_mult: float:
	set(value):
		if _write_ok(&"glance_mult"):
			glance_mult = value
## Harm multiplier of a telling blow (formula 5).
var telling_mult: float:
	set(value):
		if _write_ok(&"telling_mult"):
			telling_mult = value
## Keenness and slip per point of Aim or Quickness edge (rule 24, formula 10).
var lean_per_edge: int:
	set(value):
		if _write_ok(&"lean_per_edge"):
			lean_per_edge = value
## Lean per point of Fortune edge difference (formula 3).
var fortune_lean: int:
	set(value):
		if _write_ok(&"fortune_lean"):
			fortune_lean = value
## The lean is held to plus or minus this (formula 3).
var lean_limit: int:
	set(value):
		if _write_ok(&"lean_limit"):
			lean_limit = value
## Might per point of Brawn edge (rule 24, formula 10).
var might_per_edge: int:
	set(value):
		if _write_ok(&"might_per_edge"):
			might_per_edge = value
## Share of armour's cut that a light blow still takes (formula 5).
var armour_leak: float:
	set(value):
		if _write_ok(&"armour_leak"):
			armour_leak = value
## Lowest ward, in per cent (rule 18).
var ward_min: int:
	set(value):
		if _write_ok(&"ward_min"):
			ward_min = value
## Highest ward, in per cent; no ward stops a kind entirely (rule 18).
var ward_max: int:
	set(value):
		if _write_ok(&"ward_max"):
			ward_max = value
## Share of harm armour must take for a blow to be told as turned (rule 26).
var turned_share: float:
	set(value):
		if _write_ok(&"turned_share"):
			turned_share = value
## Metres from a burst's centre inside which it does not push (rule 22).
var bearing_dead_zone: float:
	set(value):
		if _write_ok(&"bearing_dead_zone"):
			bearing_dead_zone = value
## A hero's base footing (rule 24).
var hero_footing: int:
	set(value):
		if _write_ok(&"hero_footing"):
			hero_footing = value
## World seconds after a stagger before the receiver can stagger again (formula 6).
var stagger_rest: float:
	set(value):
		if _write_ok(&"stagger_rest"):
			stagger_rest = value
## Most receivers one strike may take (rule 5).
var max_targets_limit: int:
	set(value):
		if _write_ok(&"max_targets_limit"):
			max_targets_limit = value
## Metres a fall may be before it costs (formula 7).
var safe_fall: float:
	set(value):
		if _write_ok(&"safe_fall"):
			safe_fall = value
## Per cent of the health limit a fall just past safe_fall costs (formula 7).
var fall_pct_start: int:
	set(value):
		if _write_ok(&"fall_pct_start"):
			fall_pct_start = value
## Metres over which a fall's cost doubles (formula 7).
var fall_double_m: float:
	set(value):
		if _write_ok(&"fall_double_m"):
			fall_double_m = value
## Most per cent of the health limit one fall costs (formula 7).
var fall_pct_max: int:
	set(value):
		if _write_ok(&"fall_pct_max"):
			fall_pct_max = value
## Per cent of the health limit a return to safe ground costs (formula 8).
var return_pct: int:
	set(value):
		if _write_ok(&"return_pct"):
			return_pct = value
## World seconds within which a landing and a return are charged as one (rule 23).
var fall_merge_time: float:
	set(value):
		if _write_ok(&"fall_merge_time"):
			fall_merge_time = value
## Most shots in flight; more are refused (rule 8).
var max_shots: int:
	set(value):
		if _write_ok(&"max_shots"):
			max_shots = value
## How many hit accounts are kept to read back (rule 25).
var account_keep: int:
	set(value):
		if _write_ok(&"account_keep"):
			account_keep = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("HitsTuning: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from the checked knobs (ADR-0007 Decision 7).
static func from_row(row: Dictionary) -> HitsTuning:
	var record: HitsTuning = HitsTuning.new()
	record.glance_line = row["glance_line"]
	record.telling_line = row["telling_line"]
	record.glance_mult = row["glance_mult"]
	record.telling_mult = row["telling_mult"]
	record.lean_per_edge = row["lean_per_edge"]
	record.fortune_lean = row["fortune_lean"]
	record.lean_limit = row["lean_limit"]
	record.might_per_edge = row["might_per_edge"]
	record.armour_leak = row["armour_leak"]
	record.ward_min = row["ward_min"]
	record.ward_max = row["ward_max"]
	record.turned_share = row["turned_share"]
	record.bearing_dead_zone = row["bearing_dead_zone"]
	record.hero_footing = row["hero_footing"]
	record.stagger_rest = row["stagger_rest"]
	record.max_targets_limit = row["max_targets_limit"]
	record.safe_fall = row["safe_fall"]
	record.fall_pct_start = row["fall_pct_start"]
	record.fall_double_m = row["fall_double_m"]
	record.fall_pct_max = row["fall_pct_max"]
	record.return_pct = row["return_pct"]
	record.fall_merge_time = row["fall_merge_time"]
	record.max_shots = row["max_shots"]
	record.account_keep = row["account_keep"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("HitsTuning is read-only: %s" % field)
	return not _sealed
