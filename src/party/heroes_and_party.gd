## Heroes and party, the concrete module (GDD `design/gdd/heroes-and-party.md`; ADR-0018 Decision
## 3 and Key Interfaces). Story 004 builds the stat catalogue (rule 12): at Boot stage 9 App hands
## each module's sealed `StatDef` rows to `register_stats` and then calls `close_catalogue()`; an
## entry is known by name and bearer kind; a repeat, a tier breach, a base the bearer kind cannot
## have, a `per_edge` base naming no attribute, and any stat after closing are refused, each with
## one fault naming the stat and the reason, the catalogue otherwise unchanged.
##
## `stat_value` works formula 1 from each stat's base. The party bearer exists in every party
## state (epic lead ruling 1: Movement reads `party_walk_speed` from Boot on); hero bearers exist
## only while a party does, so in No party every hero query answers the neutral value with one
## fault. A final value is formula 1 over the bearer's counted modifiers (story 006; rule 15's
## stack keys decide which count, story 007), held to its limits; a `calling` base is formula 3 or 4 on the hero's final Grit or casting attribute, a `per_edge`
## base `per_edge` times formula 2 on the named attribute's final value. Finals are worked out
## from the store when read, so a reader never sees a stale number (rule 16).
##
## Story 005 builds the party from new (rules 1, 2, 7, 20, 22; ADR-0018 Decision 9):
## `build_task(false)` makes a `PartyBuildTask` whose step 1 goes No party to Building and fills
## the four records, and whose step 3 fills each unset pool to its limit, goes Live and announces
## `party_ready`, the one announcement of the build. The task holds the module's steps as
## Callables (see `PartyBuildTask` for why).
## `drop_party()` and `drop_task()` go Live to No party (epic lead ruling 2), silent. A query or
## command naming a slot outside 0 to 3, or a hero in No party, answers the neutral value with one
## fault. Creature bearers come with story 015; until then `add_creature_bearer` and
## `remove_creature_bearer` are refused with a fault.
##
## Story 006 builds the single-change path of `apply` (rules 13 and 16; ADR-0018 Decision 3): a
## list of one change is judged by `PartyRules.check_change` and, when accepted, made on the book
## (ADD new or replace, REMOVE, REMOVE_ALL_OF_SOURCE); a refusal names index 0 and rule 13's word,
## nothing changed. Only `bearer_full` is also reported (Edge Cases: a leak). The list path, the one
## recompute and its announcements are story 008's: until then a list of more than one change is
## refused at index 1 (`not_built`) and an accepted change announces nothing.
##
## Story 011 builds the pools (rules 7 and 8, formula 6; ADR-0018 Decision 3 item 2): the private
## commands `_change_health`, `_change_mana` and `_spend_mana`, reached through `party_pools()`, the
## `PartyPools` adapter made once. A change applies formula 6 and answers the amount really applied
## (and, for health, `went_down`); a change that applies 0 announces nothing. Refusals, answered in
## `PoolAnswer.refused` (or false for a spend), change nothing: `announcing` (with one fault naming
## the command, ADR-0006 Decision 6), `bad_slot` (with one fault), `no_party`, `building`,
## `zero_amount`; a spend is also refused for a Down hero, a negative cost or too little mana.
##
## Story 012: Standing and Down are read from health (rule 9: `is_down` is health 0, no flag) and
## `band_of` is formula 5 on the current health and limit, never stored. A health change is one
## burst in rule 19's order: `health_changed`, `band_changed` if the band moved, then `hero_down`
## or `hero_raised`. While a burst is out (`is_announcing()`), every command refuses with one fault.
##
## Example (App, stage 9):
## [codeblock]
## var party: HeroesAndParty = HeroesAndParty.new(callings, first_party, tuning, deferrer, logger)
## party.register_stats(party_rows)     # Heroes and party's own nine first
## party.register_stats(movement_rows)
## party.close_catalogue()
## party.stat_value(BearerId.party(), &"party_walk_speed")   # 5.0
## # Loading, new game (story 022 places the tasks):
## var tasks: Array[LoadingTask] = [party.drop_task(), party.build_task(false)]
## [/codeblock]
class_name HeroesAndParty
extends PartyStats

## A stat registered after `close_catalogue()` (rule 12: closed after start-up).
const CATALOGUE_CLOSED: StringName = &"catalogue_closed"
## `apply`'s refusal while there is no party (story 017's word).
const NO_PARTY: StringName = &"no_party"
## `apply`'s refusal of a list of more than one change, at index 1, until the list path is built
## (story 008).
const NOT_BUILT: StringName = &"not_built"
## `apply`'s refusal while Heroes and party is announcing (ADR-0006 Decision 6).
const ANNOUNCING: StringName = &"announcing"
## A pool command's refusal while the party is Building (rules 8 and 20: a pool in the building
## step comes only from the record).
const BUILDING: StringName = &"building"
## The build's failure text key: a new hero's name is empty or longer than `hero_name_max` (rule 2).
const KEY_BAD_NAME: StringName = &"party.build.bad_name"
## The build's failure text key: a hero names a calling the data does not have (rule 20; ADR-0018
## Decision 9).
const KEY_UNKNOWN_CALLING: StringName = &"party.build.unknown_calling"
## The build's failure text key: not four heroes in slots 1 to 4, each once (rule 1).
const KEY_BAD_PARTY: StringName = &"party.build.bad_party"
## The build's failure text key: a task begun while a party exists (Edge Cases: it must be
## dropped first).
const KEY_PARTY_EXISTS: StringName = &"party.build.party_exists"

const _TAG: StringName = &"party"
const _HERO: StringName = &"hero"
const _PARTY: StringName = &"party"
const _CREATURE: StringName = &"creature"
const _CONSTANT: StringName = &"constant"
const _CALLING: StringName = &"calling"
const _PER_EDGE: StringName = &"per_edge"
# Rule 7: the two limits are these stats; formula 3 reads Grit. GDD structure, not tuning.
const _MAX_HEALTH: StringName = &"max_health"
const _MAX_MANA: StringName = &"max_mana"
const _GRIT: StringName = &"grit"

var _callings: Array[CallingDef] = []
var _callings_by_id: Dictionary[StringName, CallingDef] = {}
var _hero_ids: Array[BearerId] = []
var _announcing: bool = false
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
var _pools: PartyPoolsAdapter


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
	for calling: CallingDef in callings:
		_callings_by_id[calling.id] = calling
	for slot: int in BearerId.HERO_SLOTS:
		_hero_ids.append(BearerId.hero(slot))
	_pools = PartyPoolsAdapter.new(_change_health, _change_mana, _spend_mana, logger)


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


## True only during one burst of emits (ADR-0006 Decision 6): the build's `party_ready`, and a pool
## change's burst (stories 011, 012).
func is_announcing() -> bool:
	return _announcing


## Formula 1 from the stat's base and the bearer's counted modifiers, held to its limits, in its
## step. 0.0 and one fault naming the stat when `bearer` is not a bearer now or its kind has no such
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


## Formula 2 on the hero's final `attribute` (knobs `attr_baseline`, `attr_step`). A slot outside 0
## to 3, no hero, or no such hero stat: 0 and one fault.
func edge_of(slot: int, attribute: StringName) -> int:
	if not _hero_ok(&"edge_of", slot):
		return 0
	var def: StatDef = _entry_for(_hero_ids[slot], attribute, &"edge_of")
	if def == null:
		return 0
	return _edge(_hero_ids[slot], def)


## The hero's natural value of `attribute` (rule 5). A slot outside 0 to 3, no hero, or no such
## attribute: 0 and one fault.
func natural_of(slot: int, attribute: StringName) -> int:
	if not _hero_ok(&"natural_of", slot):
		return 0
	if not _book.has_base(_hero_ids[slot], attribute):
		_logger.fault(_TAG, "natural_of %s: no such attribute for hero %d" % [attribute, slot])
		return 0
	return _book.base_of(_hero_ids[slot], attribute)


## The hero's health (rule 8). A slot outside 0 to 3 or no hero: 0 and one fault.
func health_of(slot: int) -> int:
	if not _hero_ok(&"health_of", slot):
		return 0
	return _book.heroes().health(slot)


## The hero's mana (rule 8). A slot outside 0 to 3 or no hero: 0 and one fault.
func mana_of(slot: int) -> int:
	if not _hero_ok(&"mana_of", slot):
		return 0
	return _book.heroes().mana(slot)


## Formula 5 on the hero's health and `max_health` (knobs `grave_pct`, `hurt_pct`). A slot outside
## 0 to 3 or no hero: `WHOLE` and one fault.
func band_of(slot: int) -> PartyStats.Band:
	if not _hero_ok(&"band_of", slot):
		return PartyStats.Band.WHOLE
	var limit: int = _limit_of(slot, _MAX_HEALTH)
	return PartyFormulas.health_band(_book.heroes().health(slot), limit, _tuning.grave_pct, _tuning.hurt_pct)


## Health 0 (rule 9). A slot outside 0 to 3 or no hero: false and one fault.
func is_down(slot: int) -> bool:
	if not _hero_ok(&"is_down", slot):
		return false
	return _book.heroes().health(slot) == 0


## Rule 20: No party, Building or Live.
func party_state() -> PartyStats.PartyState:
	return _state


## Rule 2's record, cleared and filled into `out`. A slot outside 0 to 3 or no hero: false, `out`
## cleared, and one fault.
func hero_of(slot: int, out: HeroRecord) -> bool:
	out.clear()
	if not _hero_ok(&"hero_of", slot):
		return false
	return _book.heroes().copy_record(slot, out)


## ADR-0018 Decision 3: the `PartyPools` adapter over this module's three pool commands, made once
## at construction, so every caller holds the same one. It holds Callables only (ADR-0005 Decision 3).
func party_pools() -> PartyPools:
	return _pools


# Rule 8, "change health" (formula 6). `out` cleared, then filled: the amount really applied,
# `went_down` (Standing before, 0 after), or the refusal (`_pool_refusal`). A change that applies 0
# changes nothing and announces nothing (harm to a Down hero, a heal at full). Any other makes the
# state final and then one burst in rule 19's order (story 012; ADR-0006 Decisions 6 and 11):
# `health_changed`; `band_changed` when formula 5's band moved (the band before is read before
# the change, both on the current limit); then `hero_down` (Standing to 0) or `hero_raised` (0 to
# above 0: a Down hero stands with exactly the health applied, rule 9). Every command made from
# inside the burst is refused with one fault (`_pool_refusal`).
func _change_health(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void:
	out.clear()
	out.refused = _pool_refusal(&"change_health", slot, amount)
	if out.refused != &"":
		return
	var table: HeroesTable = _book.heroes()
	var old: int = table.health(slot)
	var limit: int = _limit_of(slot, _MAX_HEALTH)
	out.applied = PartyFormulas.applied(old, amount, limit)
	if out.applied == 0:
		return
	var new: int = old + out.applied
	out.went_down = old > 0 and new == 0
	var raised: bool = old == 0 and new > 0
	var band_before: PartyStats.Band = PartyFormulas.health_band(old, limit, _tuning.grave_pct, _tuning.hurt_pct)
	table.set_health(slot, new)
	var band_after: PartyStats.Band = PartyFormulas.health_band(new, limit, _tuning.grave_pct, _tuning.hurt_pct)
	_announcing = true
	health_changed.emit(slot, old, new, out.applied, reason)
	if band_after != band_before:
		band_changed.emit(slot, band_before, band_after)
	if out.went_down:
		hero_down.emit(slot, reason)
	elif raised:
		hero_raised.emit(slot, reason)
	_announcing = false


# Rule 8, "change mana" (formula 6), as `_change_health`; a Down hero's mana changes as a Standing
# hero's (rule 9). `went_down` stays false. The burst is `mana_changed` alone.
func _change_mana(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void:
	out.clear()
	out.refused = _pool_refusal(&"change_mana", slot, amount)
	if out.refused != &"":
		return
	var table: HeroesTable = _book.heroes()
	var old: int = table.mana(slot)
	out.applied = PartyFormulas.applied(old, amount, _limit_of(slot, _MAX_MANA))
	if out.applied == 0:
		return
	_set_mana_and_announce(slot, old, old + out.applied, out.applied, reason)


# Rule 8, "spend mana": true and `cost` taken whole, announced as `mana_changed` with `reason`
# (ADR-0018 Consequences), or false and nothing taken (`PartyRules.can_spend`; and every refusal
# of `_pool_refusal` but `zero_amount`: a cost of 0 is taken, silently).
func _spend_mana(slot: int, cost: int, reason: StringName) -> bool:
	var refusal: StringName = _pool_refusal(&"spend_mana", slot, 1)
	if refusal != &"":
		return false
	var table: HeroesTable = _book.heroes()
	var old: int = table.mana(slot)
	if not PartyRules.can_spend(table.health(slot), old, cost):
		return false
	if cost > 0:
		_set_mana_and_announce(slot, old, old - cost, -cost, reason)
	return true


func _set_mana_and_announce(slot: int, old: int, new: int, applied: int, reason: StringName) -> void:
	_book.heroes().set_mana(slot, new)
	_announcing = true
	mana_changed.emit(slot, old, new, applied, reason)
	_announcing = false


# A pool command's refusal word, or `&""`: `ANNOUNCING` (one fault naming the command; ADR-0006
# Decision 6), `PartyRules.BAD_SLOT` for a slot outside 0 to 3 (one fault), `NO_PARTY`, `BUILDING`
# (story 017 tests these two), `PartyRules.ZERO_AMOUNT` for an amount of 0.
func _pool_refusal(method: StringName, slot: int, amount: int) -> StringName:
	if _announcing:
		_logger.fault(_TAG, "%s refused: Heroes and party is announcing" % method)
		return ANNOUNCING
	if not HeroesTable.is_slot(slot):
		_logger.fault(_TAG, "%s: slot %d is not a hero slot (0 to 3)" % [method, slot])
		return PartyRules.BAD_SLOT
	if _state == PartyStats.PartyState.NO_PARTY:
		return NO_PARTY
	if _state == PartyStats.PartyState.BUILDING:
		return BUILDING
	if amount == 0:
		return PartyRules.ZERO_AMOUNT
	return &""


## ADR-0018 Decision 9: the building step, a `PartyBuildTask` (`&"build_party"`). Refused, null and
## one fault, while a party exists (Edge Cases: it must be dropped first), while announcing, and
## for a build from a save until story 020.
func build_task(from_save: bool) -> LoadingTask:
	if _announcing:
		_logger.fault(_TAG, "build_task refused: Heroes and party is announcing")
		return null
	if _state != PartyStats.PartyState.NO_PARTY:
		_logger.fault(_TAG, "build_task refused: a party exists; it must be dropped first")
		return null
	if from_save:
		_logger.fault(_TAG, "build_task refused: a build from a save is not built yet (story 020)")
		return null
	return PartyBuildTask.new(_begin_building, _end_building, _abandon_building, from_save)


## Epic lead ruling 2: a `PartyDropTask` (`&"drop_party"`) that drops a Live party in one slice.
func drop_task() -> LoadingTask:
	return PartyDropTask.new(_drop_if_live)


## States and Transitions, Live to No party: drops the four heroes, their records, pools and
## natural values, the party's and the heroes' modifiers; the party bearer
## and creature bearers stay (rule 12a). Announces nothing. Refused, false and one fault, in No
## party, while Building (the build owns it) and while announcing.
func drop_party() -> bool:
	if _announcing:
		_logger.fault(_TAG, "drop_party refused: Heroes and party is announcing")
		return false
	if _state != PartyStats.PartyState.LIVE:
		_logger.fault(_TAG, "drop_party refused: the party is not Live (state %d)" % _state)
		return false
	_drop_heroes()
	return true


# `PartyBuildTask`'s step 1 (rules 1, 2, 22; ADR-0018 Decision 9): checks every hero of the
# first party before anything is written (`PartyRules.check_new_hero`; four heroes, each slot
# once), then goes No party to Building and fills the four records and their natural values
# (the calling's spread), pools unset. Answers `&""`, or the failure text key with one fault
# naming the hero's slot (1 to 4, as the data numbers it) and the reason, the state left in No
# party; nothing is announced. A party that exists already is `KEY_PARTY_EXISTS`, unchanged.
func _begin_building(_from_save: bool) -> StringName:
	if _state != PartyStats.PartyState.NO_PARTY:
		_logger.fault(_TAG, "build refused: a party exists; it must be dropped first")
		return KEY_PARTY_EXISTS
	var refusal: StringName = _first_party_refusal()
	if refusal != &"":
		return refusal
	_state = PartyStats.PartyState.BUILDING
	var table: HeroesTable = _book.heroes()
	for hero: FirstHeroDef in _first_party:
		var slot: int = hero.slot - 1
		var id: BearerId = _hero_ids[slot]
		_book.add_bearer(id)
		table.put(slot, hero.name_text, hero.calling, hero.portrait_set, hero.voice_set)
		var spread: Dictionary[StringName, int] = _callings_by_id[hero.calling].spread
		for attribute: StringName in spread:
			_book.set_base(id, attribute, spread[attribute])
	return &""


# `PartyBuildTask`'s step 3 (rule 20; ADR-0018 Decision 9): each hero's limits worked out,
# each pool held to its limit once and an unset pool filled to it, Live, and `party_ready` in
# one burst. Nothing else is announced. Does nothing, with one fault, unless Building.
func _end_building() -> void:
	if _state != PartyStats.PartyState.BUILDING:
		_logger.fault(_TAG, "end_building: not Building (state %d)" % _state)
		return
	var table: HeroesTable = _book.heroes()
	for slot: int in BearerId.HERO_SLOTS:
		var health_limit: int = _limit_of(slot, _MAX_HEALTH)
		var mana_limit: int = _limit_of(slot, _MAX_MANA)
		table.set_health(slot, mini(table.health(slot), health_limit) if table.health_set(slot) else health_limit)
		table.set_mana(slot, mini(table.mana(slot), mana_limit) if table.mana_set(slot) else mana_limit)
	_state = PartyStats.PartyState.LIVE
	_announcing = true
	party_ready.emit()
	_announcing = false


# `PartyBuildTask`'s step when it is abandoned in Building: back to No party, the heroes dropped,
# nothing announced. Does nothing unless Building.
func _abandon_building() -> void:
	if _state == PartyStats.PartyState.BUILDING:
		_drop_heroes()


# `PartyDropTask`'s step: a Live party is dropped, silent; otherwise nothing.
func _drop_if_live() -> void:
	if _state == PartyStats.PartyState.LIVE and not _announcing:
		_drop_heroes()


## Rules 13 and 16, one change (story 006). `out` is cleared and filled; returns `out.accepted`.
## An empty list is accepted and changes nothing. While announcing, every list is refused at index
## 0 (`ANNOUNCING`). The first change is judged: a null bearer or one that is not a bearer now is
## `unknown_bearer`; a hero or the party in No party is `NO_PARTY` (epic lead ruling 1; Building is
## accepted, Edge Cases); then `PartyRules.check_change`. A list of more than one change whose first
## passes is refused at index 1 with `NOT_BUILT` until story 008. A refusal changes nothing and
## announces nothing; `bearer_full` is also one fault naming the bearer (a leak). An accepted change
## is made on the book and the bearer's entries marked counted; finals are worked out when read.
func apply(changes: Array[ModifierChange], out: ChangeAnswer) -> bool:
	out.clear()
	if changes.is_empty():
		out.accepted = true
		return true
	if _announcing:
		return _refused(out, 0, ANNOUNCING)
	var change: ModifierChange = changes[0]
	var reason: StringName = _judge(change)
	if reason != &"":
		return _refused(out, 0, reason)
	if changes.size() > 1:
		return _refused(out, 1, NOT_BUILT)
	_make(change)
	out.accepted = true
	return true


## How many modifiers `bearer` holds (rule 13's `max_modifiers_per_bearer` counts these). 0 and one
## fault when `bearer` is not a bearer now.
func modifier_count(bearer: BearerId) -> int:
	if bearer == null or not _book.has_bearer(bearer):
		_logger.fault(_TAG, "modifier_count: %s is not a bearer now" % (bearer.describe() if bearer != null else "null"))
		return 0
	return _book.entry_count(bearer)


## Rule 12a (story 015). Not built yet: false and one fault.
func add_creature_bearer(id: BearerId, _bases: Dictionary[StringName, float]) -> bool:
	_logger.fault(_TAG, "add_creature_bearer %s refused: creature bearers are not built yet" % id.describe())
	return false


## Rule 12a (story 015). Not built yet: false and one fault.
func remove_creature_bearer(id: BearerId) -> bool:
	_logger.fault(_TAG, "remove_creature_bearer %s refused: creature bearers are not built yet" % id.describe())
	return false


# Rule 13's judgement of one change against the book as it is now; `&""` when it may be made.
func _judge(change: ModifierChange) -> StringName:
	var bearer: BearerId = change.bearer
	if bearer == null:
		return PartyRules.UNKNOWN_BEARER
	if _state == PartyStats.PartyState.NO_PARTY and bearer.kind != BearerId.Kind.CREATURE:
		return NO_PARTY
	if not _book.has_bearer(bearer):
		return PartyRules.UNKNOWN_BEARER
	var def: StatDef = catalogue_entry(bearer.kind, change.stat_name)
	var reason: StringName = PartyRules.check_change(_book.entries_of(bearer), change, def,
			_named_in_catalogue(change.stat_name), _tuning)
	if reason == PartyRules.BEARER_FULL:
		_logger.fault(_TAG, "apply refused: %s holds %d modifiers, the most a bearer holds (%s; a leak)"
				% [bearer.describe(), _book.entry_count(bearer), reason])
	return reason


# Makes one judged change on the book: an ADD replaces the value, stack key and label of the
# source's modifier of that kind on that stat, keeping its place in the order added, or adds a new
# one last; a REMOVE takes that one away; a REMOVE_ALL_OF_SOURCE every one of the source. Then the
# bearer's entries are marked counted.
func _make(change: ModifierChange) -> void:
	var bearer: BearerId = change.bearer
	match change.op:
		ModifierChange.Op.ADD:
			var held: ModifierEntry = _book.find_entry(bearer, change.stat_name, change.kind,
					change.source_system, change.source_item)
			if held == null:
				held = ModifierEntry.new()
				held.stat_name = change.stat_name
				held.kind = change.kind
				held.source_system = change.source_system
				held.source_item = change.source_item
				_book.add_entry(bearer, held)
			held.value = change.value
			held.stack_key = change.stack_key
			held.label = change.label
		ModifierChange.Op.REMOVE:
			_book.remove_entry(bearer, _book.find_entry(bearer, change.stat_name, change.kind,
					change.source_system, change.source_item))
		ModifierChange.Op.REMOVE_ALL_OF_SOURCE:
			_book.remove_source(bearer, change.source_system, change.source_item)
	_mark_counted(bearer)


# Rule 15 over `bearer`'s entries, after every change to them (story 007). A final value reads only
# counted entries, and finals are worked out when read, lower tiers first (a limit reads the final
# attribute it rests on; rule 16), so no reader sees a stale number.
func _mark_counted(bearer: BearerId) -> void:
	PartyRules.mark_counted(_book.entries_of(bearer))


# True when some kind of bearer has a stat named `stat_name` (rule 13: `not_on_bearer`, not
# `unknown_stat`).
func _named_in_catalogue(stat_name: StringName) -> bool:
	return _hero_stats.has(stat_name) or _party_stats.has(stat_name) or _creature_stats.has(stat_name)


func _refused(out: ChangeAnswer, index: int, reason: StringName) -> bool:
	out.accepted = false
	out.failed_index = index
	out.reason = reason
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


# A `constant` base is the catalogue's; `per_edge` is `per_edge` times formula 2 on the named
# attribute's final value; `calling` is formula 3 or 4 on the hero's calling; every other is the
# book's for that bearer. A base reads only lower tiers (rule 12), so this ends.
func _base_steps(bearer: BearerId, def: StatDef) -> int:
	match def.base:
		_CONSTANT:
			return def.base_steps
		_PER_EDGE:
			var attribute: StatDef = catalogue_entry(bearer.kind, def.attribute)
			if attribute == null:
				return 0
			return def.per_edge_steps * _edge(bearer, attribute)
		_CALLING:
			return _calling_base(bearer, def.stat_name)
	return _book.base_of(bearer, def.stat_name)


# Formula 1 over the bearer's counted flats (in the stat's steps) and percents, held to the stat's
# limits; a limit (base `calling`) is also held to `pool_limit_cap` (formulas 3 and 4).
func _final_steps(bearer: BearerId, def: StatDef) -> int:
	var entries: Array[ModifierEntry] = _book.entries_of(bearer)
	var flat: int = PartyRules.counted_total(entries, def.stat_name, ModifierChange.Kind.FLAT, def.steps_per_unit())
	var pct: int = PartyRules.counted_total(entries, def.stat_name, ModifierChange.Kind.PERCENT, 1)
	var steps: int = PartyFormulas.final_in_steps(_base_steps(bearer, def), flat, pct)
	var highest: int = def.highest_steps
	if def.base == _CALLING:
		highest = mini(highest, _tuning.pool_limit_cap)
	return clampi(steps, def.lowest_steps, highest)


# Formula 2 on `attribute`'s final value for `bearer`.
func _edge(bearer: BearerId, attribute: StatDef) -> int:
	var final_value: int = _final_steps(bearer, attribute) / attribute.steps_per_unit()
	return PartyFormulas.edge(final_value, _tuning.attr_baseline, _tuning.attr_step)


# Formula 3 for `max_health`, formula 4 for `max_mana`, on the hero's calling and final Grit or
# casting attribute; 0 for any other stat or a hero with no calling.
func _calling_base(bearer: BearerId, stat_name: StringName) -> int:
	var calling: CallingDef = _callings_by_id.get(_book.heroes().calling_of(bearer.slot), null)
	if calling == null:
		return 0
	if stat_name == _MAX_HEALTH:
		return PartyFormulas.max_health_base(calling.base_health, _attribute_final(bearer, _GRIT),
				calling.health_per_grit)
	if stat_name == _MAX_MANA:
		var casting: int = _attribute_final(bearer, calling.casting) if calling.casts() else 0
		return PartyFormulas.max_mana_base(calling.base_mana, casting, calling.mana_per_point, calling.casts())
	return 0


# The final value of a hero attribute, whole; 0 when the catalogue has no such stat.
func _attribute_final(bearer: BearerId, attribute: StringName) -> int:
	var def: StatDef = catalogue_entry(bearer.kind, attribute)
	if def == null:
		return 0
	return _final_steps(bearer, def) / def.steps_per_unit()


# The final value of the hero's `max_health` or `max_mana`, whole; 0 without the catalogue row.
func _limit_of(slot: int, stat_name: StringName) -> int:
	var def: StatDef = catalogue_entry(BearerId.Kind.HERO, stat_name)
	if def == null:
		return 0
	return _final_steps(_hero_ids[slot], def) / def.steps_per_unit()


# True when `slot` holds a hero now; else one fault naming the call and the slot.
func _hero_ok(method: StringName, slot: int) -> bool:
	if not HeroesTable.is_slot(slot):
		_logger.fault(_TAG, "%s: slot %d is not a hero slot (0 to 3)" % [method, slot])
		return false
	if not _book.heroes().has_hero(slot):
		_logger.fault(_TAG, "%s: no hero in slot %d while there is no party" % [method, slot])
		return false
	return true


# Step 1's check of the whole first party, before anything is written: the failure text key with
# one fault naming the slot (1 to 4) and the reason, or `&""`.
func _first_party_refusal() -> StringName:
	if _first_party.size() != BearerId.HERO_SLOTS:
		_logger.fault(_TAG, "build refused: the first party has %d heroes, not %d"
				% [_first_party.size(), BearerId.HERO_SLOTS])
		return KEY_BAD_PARTY
	var taken: Array[int] = []
	for hero: FirstHeroDef in _first_party:
		var reason: StringName = PartyRules.check_new_hero(hero, _callings_by_id, _tuning)
		if reason == &"" and taken.has(hero.slot):
			reason = PartyRules.BAD_SLOT
		if reason != &"":
			_logger.fault(_TAG, "build refused: the hero in slot %d (%s): %s"
					% [hero.slot, hero.name_text, reason])
			return _key_of(reason)
		taken.append(hero.slot)
	return &""


func _key_of(reason: StringName) -> StringName:
	match reason:
		PartyRules.NAME_EMPTY, PartyRules.NAME_TOO_LONG:
			return KEY_BAD_NAME
		PartyRules.UNKNOWN_CALLING:
			return KEY_UNKNOWN_CALLING
	return KEY_BAD_PARTY


# Live or Building to No party: the four hero bearers, their records, pools and modifiers go, and
# the party's modifiers; the party bearer and creature bearers stay. Silent.
func _drop_heroes() -> void:
	for id: BearerId in _hero_ids:
		_book.remove_bearer(id)
	_book.clear_entries(_party_id)
	_book.heroes().clear()
	_state = PartyStats.PartyState.NO_PARTY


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
