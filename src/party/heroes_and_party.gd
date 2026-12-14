## Heroes and party, the concrete module (GDD `design/gdd/heroes-and-party.md`; ADR-0018 Decision
## 3 and Key Interfaces). Story 004 builds the stat catalogue (rule 12): at Boot stage 9 App hands
## each module's sealed `StatDef` rows to `register_stats` and then calls `close_catalogue()`; an
## entry is known by name and bearer kind; a repeat, a tier breach, a base the bearer kind cannot
## have, a `per_edge` base naming no attribute, and any stat after closing are refused, each with
## one fault naming the stat and the reason, the catalogue otherwise unchanged.
##
## `stat_value` works formula 1 from each stat's base. The party bearer exists in every party
## state (epic lead ruling 1: Movement reads `party_walk_speed` from Boot on); hero bearers exist
## only while a party does (story 005), so in No party every hero query answers the neutral value
## with one fault. With no modifiers yet (story 006) a final value is its base held to its limits.
## Creature bearers come with story 015; until then `add_creature_bearer` and
## `remove_creature_bearer` are refused with a fault.
##
## Example (App, stage 9):
## [codeblock]
## var party: HeroesAndParty = HeroesAndParty.new(callings, first_party, tuning, deferrer, logger)
## party.register_stats(party_rows)     # Heroes and party's own nine first
## party.register_stats(movement_rows)
## party.close_catalogue()
## party.stat_value(BearerId.party(), &"party_walk_speed")   # 5.0
## [/codeblock]
class_name HeroesAndParty
extends PartyStats

## A stat registered after `close_catalogue()` (rule 12: closed after start-up).
const CATALOGUE_CLOSED: StringName = &"catalogue_closed"
## `apply`'s refusal while there is no party (story 017's word).
const NO_PARTY: StringName = &"no_party"

const _TAG: StringName = &"party"
const _HERO: StringName = &"hero"
const _PARTY: StringName = &"party"
const _CREATURE: StringName = &"creature"
const _CONSTANT: StringName = &"constant"

var _callings: Array[CallingDef] = []
var _first_party: Array[FirstHeroDef] = []
var _tuning: PartyTuning
var _deferrer: Deferrer
var _logger: Log
var _hero_stats: Dictionary[StringName, StatDef] = {}
var _party_stats: Dictionary[StringName, StatDef] = {}
var _creature_stats: Dictionary[StringName, StatDef] = {}
var _closed: bool = false
var _book: ModifierBook = ModifierBook.new()
var _party_id: BearerId = BearerId.party()
var _state: PartyStats.PartyState = PartyStats.PartyState.NO_PARTY


## Rule 3's callings, rule 22's first party, the Tuning Knobs, the one `Deferrer` and the logger
## (ADR-0018 Key Interfaces). The party bearer is made here and stays in every state.
func _init(callings: Array[CallingDef], first_party: Array[FirstHeroDef], tuning: PartyTuning,
		deferrer: Deferrer, logger: Log) -> void:
	_callings = callings
	_first_party = first_party
	_tuning = tuning
	_deferrer = deferrer
	_logger = logger
	_book.add_bearer(_party_id)


## Stage 9, once per module's `<slug>_stats.json` rows, Heroes and party's own first (a `per_edge`
## base reads an attribute already registered). Each row is taken or refused alone, in order
## (`PartyRules.stat_refusal`; `CATALOGUE_CLOSED` after closing); a refusal is one fault naming
## the stat, its bearer kind and the reason.
func register_stats(rows: Array[StatDef]) -> void:
	for def: StatDef in rows:
		var reason: StringName = CATALOGUE_CLOSED if _closed else PartyRules.stat_refusal(def, _stats_of(def.bearer))
		if reason != &"":
			_logger.fault(_TAG, "stat %s for %s bearers refused: %s" % [def.stat_name, def.bearer, reason])
			continue
		_stats_of(def.bearer)[def.stat_name] = def


## Stage 9, after the last `register_stats`: the catalogue is closed (rule 12). A second call is
## one fault and changes nothing.
func close_catalogue() -> void:
	if _closed:
		_logger.fault(_TAG, "close_catalogue called on a closed catalogue")
		return
	_closed = true


## True once `close_catalogue()` has run.
func is_catalogue_closed() -> bool:
	return _closed


## The entry for `stat_name` on bearers of `kind`, or null.
func catalogue_entry(kind: BearerId.Kind, stat_name: StringName) -> StatDef:
	return _stats_of(_word_of(kind)).get(stat_name, null)


## How many entries the catalogue holds, all bearer kinds together.
func catalogue_size() -> int:
	return _hero_stats.size() + _party_stats.size() + _creature_stats.size()


## Nothing is announced yet (the announcements come with stories 008 and 012).
func is_announcing() -> bool:
	return false


## Formula 1 from the stat's base, held to its limits, in its step; no modifiers yet (story 006).
## 0.0 and one fault naming the stat when `bearer` is not a bearer now or its kind has no such
## stat (ADR-0018 Decision 3: the fault is the telling, 0.0 the neutral value).
func stat_value(bearer: BearerId, stat_name: StringName) -> float:
	var def: StatDef = _entry_for(bearer, stat_name, &"stat_value")
	if def == null:
		return 0.0
	return def.value_of(_final_steps(bearer, def))


## Rule 17's listing: the base, limits, step and final value, and no entries yet (modifiers come
## with story 006, the full listing with story 009). False and one fault, `out` cleared, as
## `stat_value`.
func list_stat(bearer: BearerId, stat_name: StringName, out: StatListing) -> bool:
	out.clear()
	var def: StatDef = _entry_for(bearer, stat_name, &"list_stat")
	if def == null:
		return false
	out.bearer = bearer
	out.stat_name = stat_name
	out.base = def.value_of(_base_steps(bearer, def))
	out.stat_min = def.lowest
	out.stat_max = def.highest
	out.step = def.step_size()
	out.final_value = def.value_of(_final_steps(bearer, def))
	return true


## Formula 2 on the hero's final attribute (story 010). No hero yet: 0 and one fault.
func edge_of(slot: int, _attribute: StringName) -> int:
	_no_hero(&"edge_of", slot)
	return 0


## The hero's natural value (story 005). No hero yet: 0 and one fault.
func natural_of(slot: int, _attribute: StringName) -> int:
	_no_hero(&"natural_of", slot)
	return 0


## The hero's health (story 011). No hero yet: 0 and one fault.
func health_of(slot: int) -> int:
	_no_hero(&"health_of", slot)
	return 0


## The hero's mana (story 011). No hero yet: 0 and one fault.
func mana_of(slot: int) -> int:
	_no_hero(&"mana_of", slot)
	return 0


## The hero's band (story 012). No hero yet: `WHOLE` and one fault.
func band_of(slot: int) -> PartyStats.Band:
	_no_hero(&"band_of", slot)
	return PartyStats.Band.WHOLE


## Health 0 (rule 9). False in No party, with one fault.
func is_down(slot: int) -> bool:
	_no_hero(&"is_down", slot)
	return false


## No party until a build (story 005).
func party_state() -> PartyStats.PartyState:
	return _state


## Rule 2's record. False in No party, with one fault; `out` cleared.
func hero_of(slot: int, out: HeroRecord) -> bool:
	out.clear()
	_no_hero(&"hero_of", slot)
	return false


## Rule 16. In No party every call about the heroes or the party is refused (story 017's
## `no_party`), and the book takes no modifier before story 006: the list is refused whole at its
## first change. Nothing is made or announced.
func apply(_changes: Array[ModifierChange], out: ChangeAnswer) -> bool:
	out.clear()
	out.accepted = false
	out.failed_index = 0
	out.reason = NO_PARTY
	return false


## Rule 12a (story 015). Not built yet: false and one fault.
func add_creature_bearer(id: BearerId, _bases: Dictionary[StringName, float]) -> bool:
	_logger.fault(_TAG, "add_creature_bearer %s refused: creature bearers are not built yet" % id.describe())
	return false


## Rule 12a (story 015). Not built yet: false and one fault.
func remove_creature_bearer(id: BearerId) -> bool:
	_logger.fault(_TAG, "remove_creature_bearer %s refused: creature bearers are not built yet" % id.describe())
	return false


# The catalogue entry `stat_name` for `bearer`'s kind when `bearer` is a bearer now; else one
# fault naming the stat and null.
func _entry_for(bearer: BearerId, stat_name: StringName, method: StringName) -> StatDef:
	if not _book.has_bearer(bearer):
		_logger.fault(_TAG, "%s %s: %s is not a bearer now" % [method, stat_name, bearer.describe()])
		return null
	var def: StatDef = catalogue_entry(bearer.kind, stat_name)
	if def == null:
		_logger.fault(_TAG, "%s %s: no such stat for %s" % [method, stat_name, bearer.describe()])
	return def


# A `constant` base is the catalogue's; every other is the book's for that bearer.
func _base_steps(bearer: BearerId, def: StatDef) -> int:
	if def.base == _CONSTANT:
		return def.base_steps
	return _book.base_of(bearer, def.stat_name)


# Formula 1 with no modifiers, held to the stat's limits.
func _final_steps(bearer: BearerId, def: StatDef) -> int:
	var steps: int = PartyFormulas.final_in_steps(_base_steps(bearer, def), 0, 0)
	return clampi(steps, def.lowest_steps, def.highest_steps)


func _no_hero(method: StringName, slot: int) -> void:
	_logger.fault(_TAG, "%s: no hero in slot %d while there is no party" % [method, slot])


func _stats_of(bearer_word: StringName) -> Dictionary[StringName, StatDef]:
	match bearer_word:
		_HERO:
			return _hero_stats
		_PARTY:
			return _party_stats
		_CREATURE:
			return _creature_stats
	var none: Dictionary[StringName, StatDef] = {}
	return none


func _word_of(kind: BearerId.Kind) -> StringName:
	match kind:
		BearerId.Kind.HERO:
			return _HERO
		BearerId.Kind.CREATURE:
			return _CREATURE
	return _PARTY
