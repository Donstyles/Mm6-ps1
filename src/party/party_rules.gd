## Heroes and party's rules that are not formulas (ADR-0018 Decision 1, Key Interfaces'
## `PartyRules`): pure static functions over sealed records and plain values. Story 004 adds the
## catalogue's refusal rule; story 005 the new hero's rule (`check_new_hero`); story 006 the one
## modifier change's judgement (`check_change`, rule 13) and the counted totals formula 1 reads;
## story 007 rule 15's `mark_counted`; story 011 the pool words and `can_spend` (rule 8); story
## 008 the list's judgement on a scratch copy (`check_list`, rule 16, R91) and one change made on a
## bearer's entries (`make_change`); story 010 rule 5's `raise_natural`; story 020 a saved hero
## checked and brought into range (`correct_saved_hero`).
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
## A change naming a hero or the party while there is no party (epic lead ruling 1; story 017).
const NO_PARTY: StringName = &"no_party"
## Rule 12a (story 015): a call about health, mana, Down, standing or restoring given a creature
## bearer.
const CREATURE_BEARER: StringName = &"creature_bearer"
## Rule 12a (story 015): `remove_creature_bearer` given a hero or the party.
const NOT_A_CREATURE_BEARER: StringName = &"not_a_creature_bearer"

## Story 024: the held index argument of `check_change` and `make_change` when the caller has not
## found it; the callee then finds it (`held_index`). Not an index (-1 means "not held").
const FIND_INDEX: int = -2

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
##
## Story 024: `held_at` is the held entry's index when the caller has found it already
## (`change_index`, which `check_list` hands to `make_change` too); `FIND_INDEX`, the default, and
## this finds it itself (`held_index`).
static func check_change(held: Array[ModifierEntry], change: ModifierChange, def: StatDef,
		named_elsewhere: bool, tuning: PartyTuning, held_at: int = FIND_INDEX) -> StringName:
	if change.source_system == &"":
		return NO_SOURCE
	if change.op == ModifierChange.Op.REMOVE_ALL_OF_SOURCE:
		return &""
	if def == null:
		return NOT_ON_BEARER if named_elsewhere else UNKNOWN_STAT
	var at: int = held_at
	if at == FIND_INDEX:
		at = held_index(held, change.stat_name, change.kind, change.source_system, change.source_item)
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


## Story 024: the index `change` works from in `held`, found once and handed to both
## `check_change` and `make_change`: for an ADD or a REMOVE, `held_index` of its stat, kind and
## source (-1 when not held: a new ADD, a REMOVE of nothing); -1 for a REMOVE_ALL_OF_SOURCE, which
## names a source, not one entry, and whose index neither reads. Example: the +2 ring held third,
## an ADD replacing it gives 2.
static func change_index(held: Array[ModifierEntry], change: ModifierChange) -> int:
	if change.op == ModifierChange.Op.REMOVE_ALL_OF_SOURCE:
		return -1
	return held_index(held, change.stat_name, change.kind, change.source_system, change.source_item)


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
		if entry.stat_name == stat_name and entry.kind == kind and entry.counted:
			total += roundi(entry.value * steps_per_unit)
	return total


## Rule 15, in place: a modifier with no stack key counts. Modifiers on one stat, of one kind,
## sharing a key, are a group (a key on a flat and on a percent, or on two stats, is two groups);
## in a group only the largest bonus and the largest penalty (most negative) count, the rest are
## ignored; on equal values the earlier in `entries` counts (the book keeps the order added).
## `entries` are one bearer's. Example: keyed +10% then +15%: the +15 counts, the +10 is ignored;
## keyed flats +5 and -3: both count; keyed +4 and +4: the first counts. Story 023: when no entry
## has a stack key every entry counts and no group is made (no dictionary).
static func mark_counted(entries: Array[ModifierEntry]) -> void:
	var keyed: bool = false
	for entry: ModifierEntry in entries:
		entry.counted = entry.stack_key == &""
		if not entry.counted:
			keyed = true
	if not keyed:
		return
	var best_bonus: Dictionary[String, int] = {}
	var best_penalty: Dictionary[String, int] = {}
	for at: int in entries.size():
		var entry: ModifierEntry = entries[at]
		if entry.stack_key == &"":
			continue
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


## Rule 12a (story 015): the refusal word for a call that is about heroes (change health, change
## mana, spend mana, restore hero, the Standing or Down question) given `bearer`: `&""` for a hero,
## `CREATURE_BEARER` for a creature, `UNKNOWN_BEARER` for the party or null. Story 018's hero
## receiver and story 016's restore calls route a bearer through it. Example: `for_creature(5)` is
## `creature_bearer`; `hero(0)` is `&""`.
static func hero_call_refusal(bearer: BearerId) -> StringName:
	if bearer == null:
		return UNKNOWN_BEARER
	match bearer.kind:
		BearerId.Kind.HERO:
			return &""
		BearerId.Kind.CREATURE:
			return CREATURE_BEARER
	return UNKNOWN_BEARER


## Rule 12a (story 015; ADR-0018 Decision 3 item 3): the first name in `bases` that `creature_stats`
## (the creature catalogue) lacks, or whose value is not a finite number, as `[name, reason]`
## (`UNKNOWN_STAT` or `NOT_A_NUMBER`); empty when every base is usable. Example: `{&"brawn": 3.0}`
## against a creature catalogue of `t` alone is `[&"brawn", &"unknown_stat"]`.
static func creature_base_refusal(bases: Dictionary[StringName, float],
		creature_stats: Dictionary[StringName, StatDef]) -> Array[StringName]:
	var refusal: Array[StringName] = []
	for stat_name: StringName in bases:
		if not creature_stats.has(stat_name):
			refusal.assign([stat_name, UNKNOWN_STAT])
			return refusal
		if not is_finite(bases[stat_name]):
			refusal.assign([stat_name, NOT_A_NUMBER])
			return refusal
	return refusal


## Rule 16 and ruling R91 (ADR-0018 Decision 3 item 1): judges `changes` in order, each against
## the state the earlier ones leave, on a scratch copy of the entries of only the bearers the list
## names; `book` is read, never written. `catalogue` holds each bearer kind's entries, indexed by
## `BearerId.Kind`; `heroes_open` is false in No party. Each change: a null one or a null bearer, or
## a bearer not in `book`, is `UNKNOWN_BEARER`; a hero or the party while not `heroes_open` is
## `NO_PARTY`; then `check_change` over the scratch entries. At the first refusal `out` names its
## index and word and the answer is empty. Accepted (`out.accepted`): the scratch, by
## `ModifierBook.key_of` (an integer, story 024), each value the bearer's whole
## `Array[ModifierEntry]` after the list, for the caller to swap in. The scratch is copied on write (story 023): a new list holding the book's
## own entries, and an entry a change writes is replaced by a copy (`make_change`), so the book's
## entries are untouched and a list makes one new `ModifierEntry` per ADD and no other. `made`, when
## valid, is called once for each `ModifierEntry` made (`make_change`, `copy_entry`; the caller's
## count, story 023's test seam). An empty list is accepted with an empty scratch. Example: at `max_modifiers_per_bearer`, REMOVE then ADD is accepted; ADD
## then REMOVE is `BEARER_FULL` at index 0.
static func check_list(book: ModifierBook, changes: Array[ModifierChange], catalogue: Array[Dictionary],
		heroes_open: bool, tuning: PartyTuning, out: ChangeAnswer, made: Callable = Callable()) -> Dictionary[int, Array]:
	out.clear()
	var scratch: Dictionary[int, Array] = {}
	for at: int in changes.size():
		var change: ModifierChange = changes[at]
		# The bearer's refusal (`UNKNOWN_BEARER`, `NO_PARTY`) with its key made once: a bearer the
		# scratch holds was found in the book earlier in this list, and the book is not written here.
		var reason: StringName = &""
		if change == null or change.bearer == null:
			reason = UNKNOWN_BEARER
		elif not heroes_open and change.bearer.kind != BearerId.Kind.CREATURE:
			reason = NO_PARTY
		else:
			var key: int = ModifierBook.key_of(change.bearer)
			if not scratch.has(key):
				if book.has_key(key):
					var held_now: Array[ModifierEntry] = []
					held_now.assign(book.entries_at(key))
					scratch[key] = held_now
				else:
					reason = UNKNOWN_BEARER
			if reason == &"":
				var held: Array[ModifierEntry] = scratch[key]
				var def: StatDef = catalogue[change.bearer.kind].get(change.stat_name, null)
				# Story 024: the held entry's index, found once for the judgement and the change.
				var held_at: int = change_index(held, change)
				# `named_elsewhere` is read only when the bearer's kind has no such stat.
				reason = check_change(held, change, def, def == null and _named_in(catalogue,
						change.stat_name), tuning, held_at)
				if reason == &"":
					make_change(held, change, made, held_at)
		if reason != &"":
			out.failed_index = at
			out.reason = reason
			scratch.clear()
			return scratch
	out.accepted = true
	return scratch


## Makes one change that `check_change` accepted on `entries` (one bearer's, in the order added),
## in place: an ADD puts a copy of the source's modifier of that kind on that stat in its place,
## with the new value, stack key and label (the held entry may be the book's own, which is never
## written; story 023), or appends a new one; either way one new `ModifierEntry`, reported to
## `made` when it is valid (story 023's count). A REMOVE takes that one away; a
## REMOVE_ALL_OF_SOURCE every one of the source. Counting is not marked (`mark_counted`).
##
## Story 024: `held_at` is the index `check_change` judged by (`change_index`), so it is not
## searched for again; `FIND_INDEX`, the default, and this finds it itself (`held_index`).
static func make_change(entries: Array[ModifierEntry], change: ModifierChange, made: Callable,
		held_at: int = FIND_INDEX) -> void:
	match change.op:
		ModifierChange.Op.ADD:
			var at: int = held_at
			if at == FIND_INDEX:
				at = held_index(entries, change.stat_name, change.kind, change.source_system, change.source_item)
			var held: ModifierEntry
			if at >= 0:
				held = copy_entry(entries[at], made)
				entries[at] = held
			else:
				held = ModifierEntry.new()
				if made.is_valid():
					made.call()
				held.stat_name = change.stat_name
				held.kind = change.kind
				held.source_system = change.source_system
				held.source_item = change.source_item
				entries.append(held)
			held.value = change.value
			held.stack_key = change.stack_key
			held.label = change.label
		ModifierChange.Op.REMOVE:
			var at: int = held_at
			if at == FIND_INDEX:
				at = held_index(entries, change.stat_name, change.kind, change.source_system, change.source_item)
			if at >= 0:
				entries.remove_at(at)
		ModifierChange.Op.REMOVE_ALL_OF_SOURCE:
			for at: int in range(entries.size() - 1, -1, -1):
				if entries[at].source_system == change.source_system and entries[at].source_item == change.source_item:
					entries.remove_at(at)


## A copy of `entries`, each a new `ModifierEntry` with the same fields (rule 17's listing never
## hands out the book's own), each reported to `made` (`copy_entry`).
static func copy_entries(entries: Array[ModifierEntry], made: Callable) -> Array[ModifierEntry]:
	var copies: Array[ModifierEntry] = []
	for entry: ModifierEntry in entries:
		copies.append(copy_entry(entry, made))
	return copies


## A new `ModifierEntry` with `entry`'s fields. `made`, when valid, is called once for it: story
## 023's test seam counts every `ModifierEntry` Heroes and party makes where it is made, so the
## parameter is required (pass `Callable()` only where nothing counts).
static func copy_entry(entry: ModifierEntry, made: Callable) -> ModifierEntry:
	var copy: ModifierEntry = ModifierEntry.new()
	if made.is_valid():
		made.call()
	copy.stat_name = entry.stat_name
	copy.kind = entry.kind
	copy.value = entry.value
	copy.source_system = entry.source_system
	copy.source_item = entry.source_item
	copy.stack_key = entry.stack_key
	copy.label = entry.label
	copy.counted = entry.counted
	return copy


## Rule 5: how much a natural value of `natural` really rises when raised by `amount`, stopping at
## `natural_max`; never below 0, so a natural value never falls. An amount of 0 or less adds 0
## (the caller refuses it). Example: 48 raised by 5 at a cap of 50 adds 2; 45 by 5 adds 5; 50 by 1
## adds 0; a value already past the cap (52) adds 0.
static func raise_natural(natural: int, amount: int, natural_max: int) -> int:
	if amount <= 0:
		return 0
	return clampi(natural_max - natural, 0, amount)


## Rule 20, Edge Cases "The party and its records", ADR-0018 Decision 9 step 1, ADR-0003 Decision 9
## (story 020): one hero's saved record, `saved` (field name to the value the store handed back;
## a field the record lacks is absent), checked and brought into range in `out` (cleared first).
## Answers `UNKNOWN_CALLING` when the calling is missing or not in `callings` (the build is refused;
## `out` holds only the slot and the calling then), else `&""`. Every other field is corrected,
## one line in `out.corrections` each, and the build goes on:
## - a natural value outside [`attr_min`, `attr_natural_max`] is held to the nearer end; a missing
##   one (or not a whole number) takes the calling's starting value;
## - health or mana below 0 becomes 0, above `pool_limit_cap` the cap; a missing one is left unset,
##   so the build fills it to the limit (a pool above the rebuilt limit is the build's to hold, not
##   a correction);
## - an empty or missing name becomes the calling's `default_hero_name` (cut to `hero_name_max`,
##   which data may set below it); a name longer than
##   `hero_name_max` is cut to its first `hero_name_max` characters;
## - a `slot` field that is not `slot + 1` is reported and the record's id decides the slot;
## - a missing portrait or voice set becomes `&""`.
## A text field may come back as a `String` or a `StringName` (a decoded save holds strings).
## Example: a Warden with brawn 60, aim 0, health -5 and a 20-character name at `hero_name_max`
## 14 gives brawn 50, aim 1, health 0, the name's first 14 characters and four lines.
static func correct_saved_hero(slot: int, saved: Dictionary, callings: Dictionary[StringName, CallingDef],
		tuning: PartyTuning, out: SavedHero) -> StringName:
	out.clear()
	out.slot = slot
	var number: int = slot + 1
	var calling_value: Variant = saved.get(SavedHero.FIELD_CALLING)
	out.calling = StringName(_text_of(calling_value))
	if not _is_text(calling_value) or not callings.has(out.calling):
		return UNKNOWN_CALLING
	var calling: CallingDef = callings[out.calling]
	var slot_value: Variant = saved.get(SavedHero.FIELD_SLOT)
	if typeof(slot_value) != TYPE_INT or int(slot_value) != number:
		_correct(out, number, SavedHero.FIELD_SLOT, slot_value, "the record's id gives %d" % number)
	var name_value: Variant = saved.get(SavedHero.FIELD_NAME)
	var name_text: String = _text_of(name_value)
	if name_text.is_empty():
		out.name_text = calling.default_hero_name.left(tuning.hero_name_max)
		_correct(out, number, SavedHero.FIELD_NAME, name_value, "the calling's name %s" % out.name_text)
	elif name_text.length() > tuning.hero_name_max:
		out.name_text = name_text.left(tuning.hero_name_max)
		_correct(out, number, SavedHero.FIELD_NAME, name_value,
				"its first %d characters, %s" % [tuning.hero_name_max, out.name_text])
	else:
		out.name_text = name_text
	out.portrait_set = _saved_id_field(out, number, SavedHero.FIELD_PORTRAIT, saved)
	out.voice_set = _saved_id_field(out, number, SavedHero.FIELD_VOICE, saved)
	for attribute: StringName in PartySchema.ATTRIBUTES:
		var value: Variant = saved.get(String(attribute))
		if typeof(value) != TYPE_INT:
			out.naturals[attribute] = calling.spread[attribute]
			_correct(out, number, String(attribute), value, "the calling's starting %d" % out.naturals[attribute])
			continue
		var natural: int = clampi(int(value), tuning.attr_min, tuning.attr_natural_max)
		out.naturals[attribute] = natural
		if natural != int(value):
			_correct(out, number, String(attribute), value, "%d (range %d to %d)"
					% [natural, tuning.attr_min, tuning.attr_natural_max])
	var health_value: Variant = saved.get(SavedHero.FIELD_HEALTH)
	out.health_set = typeof(health_value) == TYPE_INT
	out.health = _saved_pool(out, number, SavedHero.FIELD_HEALTH, health_value, tuning.pool_limit_cap)
	var mana_value: Variant = saved.get(SavedHero.FIELD_MANA)
	out.mana_set = typeof(mana_value) == TYPE_INT
	out.mana = _saved_pool(out, number, SavedHero.FIELD_MANA, mana_value, tuning.pool_limit_cap)
	return &""


# A saved pool held to [0, `cap`]; a missing one is 0 and reported (the build fills it).
static func _saved_pool(out: SavedHero, number: int, field: String, value: Variant, cap: int) -> int:
	if typeof(value) != TYPE_INT:
		_correct(out, number, field, value, "unset, filled to the limit when building ends")
		return 0
	var pool: int = clampi(int(value), 0, cap)
	if pool != int(value):
		_correct(out, number, field, value, "%d (range 0 to %d)" % [pool, cap])
	return pool


# A saved id field (portrait or voice set); a missing one is `&""` and reported.
static func _saved_id_field(out: SavedHero, number: int, field: String, saved: Dictionary) -> StringName:
	var value: Variant = saved.get(field)
	if not _is_text(value):
		_correct(out, number, field, value, "none")
		return &""
	return StringName(_text_of(value))


static func _is_text(value: Variant) -> bool:
	return typeof(value) == TYPE_STRING or typeof(value) == TYPE_STRING_NAME


# The words of a `String` or `StringName`; "" for anything else.
static func _text_of(value: Variant) -> String:
	return String(value) if _is_text(value) else ""


# One correction line: the slot as saved (1 to 4), the field, what was saved, what it became.
static func _correct(out: SavedHero, number: int, field: String, saved: Variant, made: String) -> void:
	var was: String = "nothing" if typeof(saved) == TYPE_NIL else "'%s'" % str(saved)
	out.corrections.append("saved hero %d: %s was %s; made %s" % [number, field, was, made])


# True when some kind of bearer has a stat named `stat_name` (`NOT_ON_BEARER`, not `UNKNOWN_STAT`).
static func _named_in(catalogue: Array[Dictionary], stat_name: StringName) -> bool:
	for stats: Dictionary in catalogue:
		if stats.has(stat_name):
			return true
	return false
