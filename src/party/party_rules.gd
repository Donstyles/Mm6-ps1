## Heroes and party's rules that are not formulas (ADR-0018 Decision 1, Key Interfaces'
## `PartyRules`): pure static functions over sealed records and plain values. Story 004 adds the
## catalogue's refusal rule; story 005 the new hero's rule (`check_new_hero`); `mark_counted`, `check_list` and `raise_natural` come with their
## stories (007, 008, 010).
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
