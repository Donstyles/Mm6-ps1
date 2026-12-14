## Heroes and party's rules that are not formulas (ADR-0018 Decision 1, Key Interfaces'
## `PartyRules`): pure static functions over sealed records and plain values. Story 004 adds the
## catalogue's refusal rule; `mark_counted`, `check_list` and `raise_natural` come with their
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
