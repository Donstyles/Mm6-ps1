## Heroes and party's rules that are not formulas (ADR-0018 Decision 1, Key Interfaces'
## `PartyRules`): pure static functions over sealed records and plain values. Story 004 adds the
## catalogue's refusal rule; story 005 the new hero's rule (`check_new_hero`); story 006 the one
## modifier change's judgement (`check_change`, rule 13) and the counted totals formula 1 reads;
## story 007 rule 15's `mark_counted`; story 011 the pool words and `can_spend` (rule 8);
## `check_list` and `raise_natural` come with their stories (008, 010).
##
## Example:
## [codeblock]
## var reason: StringName = PartyRules.stat_refusal(def, hero_stats)
## if reason != &"":
## 	logger.fault(&"party", "stat %s refused: %s" % [def.stat_name, reason])
## [/codeblock]
class_name PartyRules
extends RefCounted

## A second entry with the same name for the same bearer kind (rule 12).
const REPEAT: StringName = &"repeat"
## A tier other than rule 12 gives the stat's bearer and base, or a base reading a stat of the
## same or a higher tier.
const TIER_BREACH: StringName = &"tier_breach"
## A base the stat's bearer kind cannot have (rule 12: the party has no attributes or calling; a
## creature's base is `creature` or `constant`).
const BAD_BASE: StringName = &"bad_base"
## A `per_edge` base naming no attribute of its bearer kind.
const UNKNOWN_ATTRIBUTE: StringName = &"unknown_attribute"

# Rule 12's tiers by bearer kind and base: tier 0 the attributes (natural), tier 1 the two limits
# (calling), tier 2 every other hero or creature stat, tier 3 the party's stats. A pair not listed
# is a base that bearer kind cannot have. GDD structure, not tuning.
const _TIERS: Dictionary = {
	&"hero": {&"natural": 0, &"calling": 1, &"per_edge": 2, &"constant": 2},
	&"creature": {&"creature": 2, &"constant": 2},
	&"party": {&"constant": 3},
}
## A new hero's slot outside 1 to 4 as the data numbers it, or a slot held twice (rule 1).
const BAD_SLOT: StringName = &"bad_slot"
## A new hero's name of no characters (rule 2; Edge Cases: a new party is refused).
const NAME_EMPTY: StringName = &"name_empty"
## A new hero's name longer than `hero_name_max` (rule 2; Edge Cases).
const NAME_TOO_LONG: StringName = &"name_too_long"
## A new hero's calling the data does not have (rule 3; rule 20).
const UNKNOWN_CALLING: StringName = &"unknown_calling"

## Rule 13's refusal words for one modifier change (story 006; ADR-0018 Decision 3), snake_case
## ids answered in `ChangeAnswer.reason`.
## The change names no bearer, or one that is not a bearer now.
const UNKNOWN_BEARER: StringName = &"unknown_bearer"
## The stat is in no kind of bearer's catalogue.
const UNKNOWN_STAT: StringName = &"unknown_stat"
## The stat is in the catalogue for another kind of bearer, not this one.
const NOT_ON_BEARER: StringName = &"not_on_bearer"
## The change names no source system (rule 13: every modifier has a source; rule 17 names it).
const NO_SOURCE: StringName = &"no_source"
## The value is NaN or an infinity.
const NOT_A_NUMBER: StringName = &"not_a_number"
## The value of an ADD is 0.
const ZERO_VALUE: StringName = &"zero_value"
## A flat outside `flat_limit_low` to `flat_limit_high`, or a percent outside `pct_limit_low` to
## `pct_limit_high`.
const OUT_OF_LIMITS: StringName = &"out_of_limits"
## A flat not in the stat's step, or a percent that is not whole.
const NOT_IN_STEP: StringName = &"not_in_step"
## An ADD with no label (rule 17; ADR-0018 Guideline 7).
const NO_LABEL: StringName = &"no_label"
## A new modifier on a bearer already holding `max_modifiers_per_bearer` (a leak, Edge Cases).
const BEARER_FULL: StringName = &"bearer_full"
## A REMOVE of a modifier the bearer does not hold from that source.
const NOT_HELD: StringName = &"not_held"

## Rule 8's refusal words for a pool command (story 011; ADR-0018 Decision 3), answered in
## `PoolAnswer.refused`. A slot outside 0 to 3 is `BAD_SLOT`.
## A change of health or mana by 0 (rule 8: the amount is not zero).
const ZERO_AMOUNT: StringName = &"zero_amount"

# A flat value read from a float lies a few units in the last place off the written decimal (0.29 x
# 100 is 28.999999999999996). This allowance, far below a hundredth and far above that error over
# the limits' range, decides "in the step". Arithmetic, not a tuning value.
const _STEP_SLACK: float = 0.000001
const _NATURAL: StringName = &"natural"
const _PER_EDGE: StringName = &"per_edge"


## Rule 12 and ADR-0018 Decision 3: why `def` may not join the catalogue whose entries for its
## bearer kind are `same_kind`, or `&""` when it may. In order: `REPEAT` when the name is there;
## `BAD_BASE` when its bearer kind cannot have its base; `TIER_BREACH` when its tier is not the one
## rule 12 gives that bearer and base; for a `per_edge` base, `UNKNOWN_ATTRIBUTE` when `attribute`
## names no entry of the kind, `TIER_BREACH` when that entry's tier is the same or higher, and
## `UNKNOWN_ATTRIBUTE` when it is lower but not an attribute (base `natural`; formula 2 reads
## attributes). Example: hero `t` of tier 2, `per_edge` of `aim` (tier 0), is accepted; of a
## tier-2 stat, `TIER_BREACH`.
static func stat_refusal(def: StatDef, same_kind: Dictionary[StringName, StatDef]) -> StringName:
	if same_kind.has(def.stat_name):
		return REPEAT
	var tiers: Dictionary = _TIERS.get(def.bearer, {})
	if not tiers.has(def.base):
		return BAD_BASE
	if def.tier != int(tiers[def.base]):
		return TIER_BREACH
	if def.base == _PER_EDGE:
		var read: StatDef = same_kind.get(def.attribute, null)
		if read == null:
			return UNKNOWN_ATTRIBUTE
		if read.tier >= def.tier:
			return TIER_BREACH
		if read.base != _NATURAL:
			return UNKNOWN_ATTRIBUTE
	return &""


## Rules 1, 2 and 3 and Edge Cases "The party and its records": why `hero` may not join a new party,
## or `&""` when it may. In order: `BAD_SLOT` when its slot (1 to 4 as the data numbers it) is
## outside 1 to `BearerId.HERO_SLOTS`; `NAME_EMPTY` for an empty name; `NAME_TOO_LONG` for a name
## of more than `tuning.hero_name_max` characters; `UNKNOWN_CALLING` when `callings` has no row for
## its calling. A slot held twice is the caller's to find (it reads the whole party). Two heroes
## with one name, or four of one calling, are accepted. Example: "Cormwellington" (14) passes at
## `hero_name_max` 14; "Cormwellington1" (15) is `NAME_TOO_LONG`.
static func check_new_hero(hero: FirstHeroDef, callings: Dictionary[StringName, CallingDef],
		tuning: PartyTuning) -> StringName:
	if hero.slot < 1 or hero.slot > BearerId.HERO_SLOTS:
		return BAD_SLOT
	if hero.name_text.is_empty():
		return NAME_EMPTY
	if hero.name_text.length() > tuning.hero_name_max:
		return NAME_TOO_LONG
	if not callings.has(hero.calling):
		return UNKNOWN_CALLING
	return &""


## Rule 13 and ADR-0018 Decision 3: why the one `change` may not be made on a bearer holding
## `held` (in the order added), or `&""` when it may. `def` is the catalogue entry of the change's
## stat for the bearer's kind (null when there is none); `named_elsewhere` is true when another kind
## of bearer has a stat of that name. The bearer itself is the caller's to check. In order:
## `NO_SOURCE`; a `REMOVE_ALL_OF_SOURCE` is then accepted (holding nothing of the source is no
## fault); `UNKNOWN_STAT` or `NOT_ON_BEARER`; a `REMOVE` is `NOT_HELD` unless that source holds that
## kind on that stat (its value, key and label are not read); an ADD's value by `value_refusal`;
## `NO_LABEL`; `BEARER_FULL` when the ADD is new (not a replace) and `held` is at
## `tuning.max_modifiers_per_bearer`. Example: a flat +0.5 on Brawn is `NOT_IN_STEP`; adding the
## same source's flat again on a full bearer replaces it and is accepted.
static func check_change(held: Array[ModifierEntry], change: ModifierChange, def: StatDef,
		named_elsewhere: bool, tuning: PartyTuning) -> StringName:
	if change.source_system == &"":
		return NO_SOURCE
	if change.op == ModifierChange.Op.REMOVE_ALL_OF_SOURCE:
		return &""
	if def == null:
		return NOT_ON_BEARER if named_elsewhere else UNKNOWN_STAT
	var at: int = held_index(held, change.stat_name, change.kind, change.source_system, change.source_item)
	if change.op == ModifierChange.Op.REMOVE:
		return &"" if at >= 0 else NOT_HELD
	var reason: StringName = value_refusal(change.kind, change.value, def, tuning)
	if reason != &"":
		return reason
	if change.label == &"":
		return NO_LABEL
	if at < 0 and held.size() >= tuning.max_modifiers_per_bearer:
		return BEARER_FULL
	return &""


## Rule 13's value domain for an ADD on the stat `def`, or `&""`: `NOT_A_NUMBER` for NaN or an
## infinity; `ZERO_VALUE`; `OUT_OF_LIMITS` against the flat or percent knobs (the float is range
## checked before it is converted, ADR-0007 Decision 4); `NOT_IN_STEP` for a flat not a whole
## number of the stat's steps or a percent not whole. Example: on a hundredths stat +0.25 passes and
## +0.255 is `NOT_IN_STEP`; a percent of 500 passes and 501 is `OUT_OF_LIMITS`.
static func value_refusal(kind: ModifierChange.Kind, value: float, def: StatDef, tuning: PartyTuning) -> StringName:
	if is_nan(value) or is_inf(value):
		return NOT_A_NUMBER
	if value == 0.0:
		return ZERO_VALUE
	if kind == ModifierChange.Kind.PERCENT:
		if value < tuning.pct_limit_low or value > tuning.pct_limit_high:
			return OUT_OF_LIMITS
		return &"" if value == roundf(value) else NOT_IN_STEP
	if value < tuning.flat_limit_low or value > tuning.flat_limit_high:
		return OUT_OF_LIMITS
	var scaled: float = value * def.steps_per_unit()
	return &"" if absf(scaled - roundf(scaled)) <= _STEP_SLACK else NOT_IN_STEP


## The index in `held` of the modifier on `stat_name` of `kind` from that source, or -1 (rule 13:
## a source holds one of each kind on each stat of a bearer).
static func held_index(held: Array[ModifierEntry], stat_name: StringName, kind: ModifierChange.Kind,
		source_system: StringName, source_item: StringName) -> int:
	for at: int in held.size():
		var entry: ModifierEntry = held[at]
		if entry.stat_name == stat_name and entry.kind == kind and entry.source_system == source_system \
				and entry.source_item == source_item:
			return at
	return -1


## Formula 1's `flat_total` (in steps, `steps_per_unit` 100 for a hundredths stat) or `pct_total`
## (whole, `steps_per_unit` 1): the sum of the counted entries on `stat_name` of `kind`. Entries are
## in the step already (`value_refusal`), so the rounding only removes float error. Example: counted
## flats +0.25 and +0.29 on a hundredths stat total 54.
static func counted_total(entries: Array[ModifierEntry], stat_name: StringName, kind: ModifierChange.Kind,
		steps_per_unit: int) -> int:
	var total: int = 0
	for entry: ModifierEntry in entries:
		if entry.counted and entry.kind == kind and entry.stat_name == stat_name:
			total += roundi(entry.value * steps_per_unit)
	return total


## Rule 15, in place: a modifier with no stack key counts. Modifiers on one stat, of one kind,
## sharing a key, are a group (a key on a flat and on a percent, or on two stats, is two groups);
## in a group only the largest bonus and the largest penalty (most negative) count, the rest are
## ignored; on equal values the earlier in `entries` counts (the book keeps the order added).
## `entries` are one bearer's. Example: keyed +10% then +15%: the +15 counts, the +10 is ignored;
## keyed flats +5 and -3: both count; keyed +4 and +4: the first counts.
static func mark_counted(entries: Array[ModifierEntry]) -> void:
	var best_bonus: Dictionary[String, int] = {}
	var best_penalty: Dictionary[String, int] = {}
	for at: int in entries.size():
		var entry: ModifierEntry = entries[at]
		if entry.stack_key == &"":
			entry.counted = true
			continue
		entry.counted = false
		var group: String = "%s|%d|%s" % [entry.stat_name, entry.kind, entry.stack_key]
		var side: Dictionary[String, int] = best_bonus if entry.value > 0.0 else best_penalty
		if not side.has(group) or absf(entry.value) > absf(entries[side[group]].value):
			side[group] = at
	for at: int in best_bonus.values():
		entries[at].counted = true
	for at: int in best_penalty.values():
		entries[at].counted = true


## Rule 8, "spend mana": true when a hero with `health` and `mana` may pay `cost` whole. The hero
## must be Standing (health above 0; rule 9: a Down hero's spend is refused, a cost of 0 too), the
## cost 0 or more (a negative cost can never add mana, Edge Cases) and no more than `mana` (no part
## payment). Example: health 1, mana 66, cost 66: true; health 0, cost 0: false; cost -1: false.
static func can_spend(health: int, mana: int, cost: int) -> bool:
	return health > 0 and cost >= 0 and cost <= mana
