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
## fault.
##
## Story 006 built one change of `apply` (rules 13 and 16; ADR-0018 Decision 3): ADD new or
## replace, REMOVE, REMOVE_ALL_OF_SOURCE, judged by `PartyRules.check_change`; a refusal names its
## index and rule 13's word, nothing changed; only `bearer_full` is also reported (a leak). Story
## 008 makes the list (rule 16, R86, R91): `PartyRules.check_list` judges every change in order on
## a scratch copy; on success the copy is swapped in, counting marked, the finals worked out once,
## each pool above its fallen limit cut (reason `limit`), and one burst: `stat_changed` per stat
## that ended different (lowest tier, then bearer order, then catalogue order), then per hero by
## slot `health_changed`, `mana_changed` and `band_changed` where they moved. Silent while Building
## (rule 20). A single change is a list of one.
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
## Story 010: `raise_natural` (rule 5) raises a natural value, never lowers one, up to
## `attr_natural_max`, and answers the amount really added; a raise that adds something is one
## change in rule 19's order (`attribute_raised`, then story 008's `stat_changed`s and any pool
## announcements). Only the build and this raise write the natural table (tested by a search).
##
## Story 013: "party down" (rule 10; States and Transitions, the party-down mark). `end_frame` is
## the module's step in `f5_end_frame` (ADR-0004 Decision 2). A hero going Down, and building
## ending, set a "fell this frame" flag; `end_frame` clears it and, when nobody is Standing and the
## mark is Up, puts the mark Down and announces `party_down` in its own burst. A hero raised puts
## the mark Up, silently. It reads no time from its `ClockView` (rule 18).
##
## Story 016: `restore_hero` and `restore_party` (rule 21) fill a hero's pools to their limits, one
## burst per hero, raising a Down hero through the same raise path as a heal.
##
## Story 017: `bind_build_parts` (once, by App) and the building step's step 2: each part's
## `rebuild_party` runs once a slice, in bind order, while Building; what parts add is silent and
## takes effect at the end. In No party every call about heroes or the party is refused; while
## Building the pool calls and the restores are refused and `raise_natural` is silent.
##
## Story 018: `hero_receivers()`, the heroes' `HarmReceivers` adapter (`HeroReceiversAdapter`), made
## once beside `party_pools()`; both hold Callables, never the module.
##
## Story 019: the saved records (rules 2 and 20; ADR-0003 Decisions 1, 2, 11; ADR-0005 Decision 6).
## `register_fields(store)` (stage 9, once) declares kind `hero` with rule 2's fields, kept, the
## ranges from the knobs, and keeps the `FieldWriter` and the store (epic lead ruling 3: read back by
## the build from a save). `save_writer()` is the `PartySaveWriter` made once; at the collect step it
## writes each hero's record `game/party/hero/<slot + 1>` through the kept writer: slot, name,
## calling, portrait and voice sets, the seven natural values and the two pools. Never a final
## value, a modifier, a band or a `BearerId`. In No party and while Building it writes nothing.
##
## Story 020: the build from a save (rule 20; Edge Cases "The party and its records"; ADR-0018
## Decision 9; ADR-0003 Decision 9). `build_task(true)` reads the four hero records back from the
## store kept at `register_fields`, in step 1, before any part runs: not exactly the four records
## fails the task with `party.build.hero_count`, a calling the data no longer has with
## `party.build.unknown_calling`, the party left in No party and nothing announced. Any other
## number out of range is brought into range by `PartyRules.correct_saved_hero` and reported (one
## warning each), and the build goes on: parts, then the finals rebuilt, the pools held once,
## `party_ready`. Final values and modifiers are never read from the store; they are rebuilt.
##
## Story 015: creature bearers (rules 12a and 19; ruling R68; ADR-0018 Decision 3 item 3).
## `add_creature_bearer` makes one from the caller's bases (a `creature` stat not given takes its
## row's lowest, reported), `remove_creature_bearer` drops it with its modifiers; both silent and
## accepted in every party state. The drop and the build never touch them. For a creature only
## `stat_changed` is announced, in every state, Building included (where the heroes' and the
## party's changes stay silent, rule 20).
##
## Story 022: App's building step (rule 20, ruling R69; ADR-0005 Decisions 5, 6, 9, 10). App
## appends the module to `built` at stage 8, binds the build parts and calls `register_fields` at
## stage 9, hands `save_writer()` to Save and load last at stage 10, and puts `drop_task()` then
## `build_task(false)` at the front of the launch list, which Game flow re-runs on "Try again":
## Live, No party, Building, Live, never `restore_party`. `teardown()` lets go of the parts, the
## store and the writer.
##
## Example (App, stage 9):
## [codeblock]
## var party: HeroesAndParty = HeroesAndParty.new(callings, first_party, tuning, deferrer, logger)
## party.register_stats(party_rows)     # Heroes and party's own nine first
## party.register_stats(movement_rows)
## party.close_catalogue()
## party.stat_value(BearerId.party(), &"party_walk_speed")   # 5.0
## party.bind_build_parts(parts)       # modifier sources, then Conditions, then granting systems
## party.register_fields(store)
## # The launch Loading, re-run by "Try again" (App's `launch_tasks`, story 022):
## var tasks: Array[LoadingTask] = [party.drop_task(), party.build_task(false)]
## [/codeblock]
class_name HeroesAndParty
extends PartyStats

## A stat registered after `close_catalogue()` (rule 12: closed after start-up).
const CATALOGUE_CLOSED: StringName = &"catalogue_closed"
## `apply`'s refusal while there is no party (story 017's word).
const NO_PARTY: StringName = PartyRules.NO_PARTY
## The reason a pool cut to a fallen limit carries in `health_changed` and `mana_changed` (rule 16;
## Edge Cases "If a health limit falls below current health").
const REASON_LIMIT: StringName = &"limit"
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
## The failure text key of a build from a save that does not hold exactly the four hero records
## `game/party/hero/1` to `/4` (Edge Cases; story 020's lead ruling 5).
const KEY_HERO_COUNT: StringName = &"party.build.hero_count"

## The kind of a saved hero (ADR-0003 Decision 1; story 019). H&P saves no `game/party` record.
const SAVED_KIND: StringName = &"hero"
## A saved hero's id, numbered by the GDD's slot 1 to 4 (EPIC producer decision 4).
const SAVED_ID_PATTERN: String = "game/party/hero/%d"
## Rule 2's saved fields beside the seven natural values (`PartySchema.ATTRIBUTES`).
const FIELD_SLOT: String = SavedHero.FIELD_SLOT
const FIELD_NAME: String = SavedHero.FIELD_NAME
const FIELD_CALLING: String = SavedHero.FIELD_CALLING
const FIELD_PORTRAIT: String = SavedHero.FIELD_PORTRAIT
const FIELD_VOICE: String = SavedHero.FIELD_VOICE
const FIELD_HEALTH: String = SavedHero.FIELD_HEALTH
const FIELD_MANA: String = SavedHero.FIELD_MANA

const _TAG: StringName = &"party"
const _HERO: StringName = &"hero"
const _PARTY: StringName = &"party"
const _CREATURE: StringName = &"creature"
const _CONSTANT: StringName = &"constant"
const _CALLING: StringName = &"calling"
const _PER_EDGE: StringName = &"per_edge"
const _NATURAL: StringName = &"natural"
# Rule 7: the two limits are these stats; formula 3 reads Grit. GDD structure, not tuning.
const _MAX_HEALTH: StringName = &"max_health"
const _MAX_MANA: StringName = &"max_mana"
const _GRIT: StringName = &"grit"
# Story 023: a hero's four pool figures around a cut, in `_cuts`: health before and after, mana
# before and after.
const _CUT_FIELDS: int = 4
# Story 023: the told buffers' first size, grown by doubling.
const _TOLD_FIRST_SIZE: int = 32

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
# The three above, indexed by `BearerId.Kind` (PARTY, HERO, CREATURE), for `PartyRules.check_list`.
var _catalogue: Array[Dictionary] = [_party_stats, _hero_stats, _creature_stats]
var _closed: bool = false
var _book: ModifierBook = ModifierBook.new()
var _party_id: BearerId = BearerId.party()
var _state: PartyStats.PartyState = PartyStats.PartyState.NO_PARTY
var _pools: PartyPoolsAdapter
var _receivers: HeroReceiversAdapter
# Rule 10: a hero went Down (or building ended) since the last `end_frame`.
var _fell_this_frame: bool = false
# The party-down mark (States and Transitions): true is Down.
var _party_down_mark: bool = false
# Rule 12a: each creature bearer's id as the module keeps it (a sealed copy made at add), by its
# creature number (only creatures are kept here, each made by `BearerId.for_creature`);
# `stat_changed` carries this one.
var _creature_ids: Dictionary[int, BearerId] = {}
# ADR-0018 Decision 9, step 2: the parts App bound (story 017), and whether a binding was taken.
var _parts: Array[PartyBuildPart] = []
var _parts_bound: bool = false
# The store handed to each part for reads, and read back by a build from a save: the one App hands
# to `register_fields` (story 019; epic lead ruling 3); null until then.
var _store: WorldState = null
# Story 019: the store's write capability for kind `hero`, kept from `register_fields`.
var _writer: FieldWriter = null
var _save_writer: PartySaveWriter
# Story 022: set by `teardown()`; the save writer then writes nothing and logs nothing.
var _torn_down: bool = false
# Story 023: the catalogue by `BearerId.Kind`: its `StatDef`s in catalogue order, each stat's index
# there, and for each stat the indices of every stat that reads it, directly or through another
# (ascending); rebuilt by `register_stats`. `_top_tier` is the highest tier in it.
var _defs_by_kind: Array[Array] = [[], [], []]
var _index_by_kind: Array[Dictionary] = [{}, {}, {}]
var _readers_by_kind: Array[Array] = [[], [], []]
var _top_tier: int = 0
# Story 023: kept buffers, reused by every `apply` and raise (ADR-0013 Decision 8 (a)): the
# bearers a list names and those told, each told stat (bearer index, stat index, before, after),
# and per hero slot the band before and after and the pools before and after a cut.
var _named: Array[BearerId] = []
var _told: Array[BearerId] = []
# Story 023 (performance pass): each change's own bearer id in `apply`, by the change's index.
var _owns: Array[BearerId] = []
var _t_at: PackedInt32Array = PackedInt32Array()
var _t_stat: PackedInt32Array = PackedInt32Array()
var _t_before: PackedInt64Array = PackedInt64Array()
var _t_after: PackedInt64Array = PackedInt64Array()
var _t_tier: PackedInt32Array = PackedInt32Array()
var _t_count: int = 0
var _bands_before: PackedInt64Array = PackedInt64Array()
var _bands_after: PackedInt64Array = PackedInt64Array()
var _cuts: PackedInt64Array = PackedInt64Array()
# Story 023's test seam: every `ModifierEntry` the module has made, counted where the rules make it
# (`PartyRules.make_change` and `copy_entry` call `_count_entry_made`).
var _entries_made: int = 0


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
	_receivers = HeroReceiversAdapter.new(_change_health, _harmable, edge_of, logger)
	_save_writer = PartySaveWriter.new(_write_heroes, logger)
	_bands_before.resize(BearerId.HERO_SLOTS)
	_bands_after.resize(BearerId.HERO_SLOTS)
	_cuts.resize(BearerId.HERO_SLOTS * _CUT_FIELDS)


## Stage 9, once per module's `<slug>_stats.json` rows, Heroes and party's own first (a `per_edge`
## base reads an attribute already registered). Each row is taken or refused alone, in order
## (`PartyRules.stat_refusal`; `CATALOGUE_CLOSED` after closing); a refusal is one fault naming
## the stat, its bearer kind and the reason.
func register_stats(rows: Array[StatDef]) -> void:
	var taken: int = 0
	for def: StatDef in rows:
		var reason: StringName = CATALOGUE_CLOSED if _closed else PartyRules.stat_refusal(def, _stats_of(def.bearer))
		if reason != &"":
			_logger.fault(_TAG, "stat %s for %s bearers refused: %s" % [def.stat_name, def.bearer, reason])
			continue
		_stats_of(def.bearer)[def.stat_name] = def
		taken += 1
	if taken > 0:
		_build_tables()
		_book.stale_all()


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


## Rule 17's listing (story 009; ADR-0018 Decision 3 item 4): `out` cleared, then the bearer, the
## stat, its base before modifiers (the natural value, formula 3 or 4's base, `per_edge` times the
## edge, the constant), the catalogue's lowest, highest and step, every modifier on the stat in the
## order added as a copy (label, value, source, stack key, counted or ignored under rule 15), and
## the final value, each as the stat's shown value. A query: announces nothing, in any party state
## for a bearer that exists now. A bearer that is not one now (a hero in No party, a creature never
## made or removed) or a stat its kind lacks: false, one fault, `out` left cleared.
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
	for entry: ModifierEntry in _book.entries_of(bearer):
		if entry.stat_name == stat_name:
			out.entries.append(PartyRules.copy_entry(entry, _count_entry_made))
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


## ADR-0018 Decision 4 (story 018): the `HarmReceivers` adapter for heroes, made once at
## construction; App's `Receivers` router sends hero calls to it. It holds Callables only (ADR-0005
## Decision 3); its `take_harm` is this module's `change_health` with the amount negated.
func hero_receivers() -> HarmReceivers:
	return _receivers


## Story 019 (ADR-0005 Decision 6; ADR-0003 Decisions 1, 2, 12): stage 9, once, by App. Registers
## kind `hero` with rule 2's fields, each kept: `slot` (int, [1, 4]), `name_text` (String),
## `calling`, `portrait_set` and `voice_set` (StringName), the seven natural values (int,
## [`attr_min`, `attr_natural_max`]) and `health` and `mana` (int, [0, `pool_limit_cap`]), the
## ranges from the knobs this module was made with. Keeps the `FieldWriter` and the store (epic
## lead ruling 3: the build from a save reads its records through it; nothing else does). A second
## call, or null, is one fault and the first is kept; a registration the store refuses (kind `hero`
## taken) keeps nothing, and the store has logged its fault.
func register_fields(store: WorldState) -> void:
	if _writer != null:
		_logger.fault(_TAG, "register_fields called again; the first writer is kept")
		return
	if store == null:
		_logger.fault(_TAG, "register_fields was handed no store")
		return
	var writer: FieldWriter = store.register(SAVED_KIND, FIELD_SLOT, StateClass.KEPT, TYPE_INT,
			[1, BearerId.HERO_SLOTS])
	if writer == null:
		return
	writer.register(SAVED_KIND, FIELD_NAME, StateClass.KEPT, TYPE_STRING)
	for field: String in [FIELD_CALLING, FIELD_PORTRAIT, FIELD_VOICE]:
		writer.register(SAVED_KIND, field, StateClass.KEPT, TYPE_STRING_NAME)
	for attribute: StringName in PartySchema.ATTRIBUTES:
		writer.register(SAVED_KIND, String(attribute), StateClass.KEPT, TYPE_INT,
				[_tuning.attr_min, _tuning.attr_natural_max])
	for field: String in [FIELD_HEALTH, FIELD_MANA]:
		writer.register(SAVED_KIND, field, StateClass.KEPT, TYPE_INT, [0, _tuning.pool_limit_cap])
	_writer = writer
	_store = store


## Story 019: the `SaveWriter` adapter, made once at construction, for `SaveAndLoad` (last in the
## fixed order, ADR-0005 Decision 6). It holds a Callable to `_write_heroes`, never the module.
func save_writer() -> SaveWriter:
	return _save_writer


## The saved id of the hero in code slot `slot` (0 to 3): `game/party/hero/<slot + 1>`.
static func saved_id(slot: int) -> String:
	return SAVED_ID_PATTERN % (slot + 1)


# The collect step's write (story 019; rule 20): in a Live party each hero's rule-2 record and
# pools through the kept writer, `store` unread (the writer reaches its own store). In No party and
# while Building nothing is written and nothing logged (a save is not made then). Live with no
# `register_fields`: one fault, nothing written. Announces nothing, changes no state.
func _write_heroes(_store_for_reads: WorldState) -> void:
	if _state != PartyStats.PartyState.LIVE or _torn_down:
		return
	if _writer == null:
		_logger.fault(_TAG, "the heroes were not saved: register_fields was not called")
		return
	var table: HeroesTable = _book.heroes()
	var record: HeroRecord = HeroRecord.new()
	for slot: int in BearerId.HERO_SLOTS:
		var id: String = saved_id(slot)
		table.copy_record(slot, record)
		_writer.set_field(id, SAVED_KIND, FIELD_SLOT, slot + 1)
		_writer.set_field(id, SAVED_KIND, FIELD_NAME, record.name_text)
		_writer.set_field(id, SAVED_KIND, FIELD_CALLING, record.calling)
		_writer.set_field(id, SAVED_KIND, FIELD_PORTRAIT, record.portrait_set)
		_writer.set_field(id, SAVED_KIND, FIELD_VOICE, record.voice_set)
		for attribute: StringName in PartySchema.ATTRIBUTES:
			_writer.set_field(id, SAVED_KIND, String(attribute), _book.base_of(_hero_ids[slot], attribute))
		_writer.set_field(id, SAVED_KIND, FIELD_HEALTH, table.health(slot))
		_writer.set_field(id, SAVED_KIND, FIELD_MANA, table.mana(slot))


# The hero receiver's "can be harmed" (rule 9; Hits rule 2): Standing in a Live party. A slot
# outside 0 to 3, or no hero (No party): false and one fault (`_hero_ok`). Building: false.
func _harmable(slot: int) -> bool:
	if not _hero_ok(&"can_be_harmed", slot):
		return false
	return _state == PartyStats.PartyState.LIVE and _book.heroes().health(slot) > 0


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
	var raised: bool = _health_moved(old, new)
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


# Rule 10's bookkeeping for a health that moved from `old` to `new` (story 013): a hero going Down
# sets the "fell this frame" flag; a hero raised (0 to above 0) puts the party-down mark Up,
# silently. The one raise path of `_change_health` and the restores (story 016). True when raised.
func _health_moved(old: int, new: int) -> bool:
	if old > 0 and new == 0:
		_fell_this_frame = true
	var raised: bool = old == 0 and new > 0
	if raised:
		_party_down_mark = false
	return raised


## Rule 21 (story 016; ADR-0018 Decision 3, on the concrete class until system 15 is designed):
## fills the hero's health and mana to their limits, which raises a Down hero; takes away no
## modifier. The state made final, then one burst in rule 19's order: `health_changed`, then
## `mana_changed`, each only when it moved (applied amount, `reason`), then `band_changed` when
## formula 5's band moved, then `hero_raised` for a Down hero. A hero already full: nothing changed,
## nothing announced, no fault. Refused, one fault and nothing changed: while announcing (ADR-0006
## Decision 6), a slot outside 0 to 3 (`bad_slot`; a creature's slot is -1), in No party
## (`no_party`) and while Building (`building`; rules 8 and 20).
func restore_hero(slot: int, reason: StringName) -> void:
	if _restore_refusal(&"restore_hero", slot) != &"":
		return
	_restore_one(slot, reason)


## Rule 21 (story 016): `restore_hero` for the four heroes, one burst per hero in slot order. Refused
## as a whole, with one fault, while announcing, in No party and while Building.
func restore_party(reason: StringName) -> void:
	if _restore_refusal(&"restore_party", 0) != &"":
		return
	for slot: int in BearerId.HERO_SLOTS:
		_restore_one(slot, reason)


# The restores' refusal word with its one fault, or `&""` (story 016).
func _restore_refusal(method: StringName, slot: int) -> StringName:
	var word: StringName = &""
	if _announcing:
		word = ANNOUNCING
	elif not HeroesTable.is_slot(slot):
		word = PartyRules.BAD_SLOT
	elif _state == PartyStats.PartyState.NO_PARTY:
		word = NO_PARTY
	elif _state == PartyStats.PartyState.BUILDING:
		word = BUILDING
	if word != &"":
		_logger.fault(_TAG, "%s refused for slot %d: %s" % [method, slot, word])
	return word


# One hero filled to its limits and its one burst (story 016; rule 19's order, the story's ruling:
# health, mana, band, raised).
func _restore_one(slot: int, reason: StringName) -> void:
	var table: HeroesTable = _book.heroes()
	var health_limit: int = _limit_of(slot, _MAX_HEALTH)
	var old_health: int = table.health(slot)
	var old_mana: int = table.mana(slot)
	var new_health: int = maxi(old_health, health_limit)
	var new_mana: int = maxi(old_mana, _limit_of(slot, _MAX_MANA))
	if new_health == old_health and new_mana == old_mana:
		return
	var raised: bool = _health_moved(old_health, new_health)
	var band_before: PartyStats.Band = PartyFormulas.health_band(old_health, health_limit, _tuning.grave_pct, _tuning.hurt_pct)
	table.set_health(slot, new_health)
	table.set_mana(slot, new_mana)
	var band_after: PartyStats.Band = PartyFormulas.health_band(new_health, health_limit, _tuning.grave_pct, _tuning.hurt_pct)
	_announcing = true
	if new_health != old_health:
		health_changed.emit(slot, old_health, new_health, new_health - old_health, reason)
	if new_mana != old_mana:
		mana_changed.emit(slot, old_mana, new_mana, new_mana - old_mana, reason)
	if band_after != band_before:
		band_changed.emit(slot, band_before, band_after)
	if raised:
		hero_raised.emit(slot, reason)
	_announcing = false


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


## ADR-0018 Decision 9: the building step, a `PartyBuildTask` (`&"build_party"`), from the first
## party or (`from_save`, story 020) from the four hero records in the store kept at
## `register_fields`. Refused, null and one fault, while a party exists (Edge Cases: it must be
## dropped first), while announcing, and for a build from a save when `register_fields` kept no
## store (story 020's lead ruling 5).
func build_task(from_save: bool) -> LoadingTask:
	if _announcing:
		_logger.fault(_TAG, "build_task refused: Heroes and party is announcing")
		return null
	if _state != PartyStats.PartyState.NO_PARTY:
		_logger.fault(_TAG, "build_task refused: a party exists; it must be dropped first")
		return null
	if from_save and _store == null:
		_logger.fault(_TAG, "build_task refused: a build from a save needs the store of register_fields, and there is none")
		return null
	return PartyBuildTask.new(_begin_building, _end_building, _abandon_building, from_save, _parts, _store)


## ADR-0018 Decision 9 and Guideline 9 (story 017): stage 9, once, by App: the parts the building
## step runs in step 2, in this order: modifier sources, then Conditions, then granting systems.
## The module keeps its own copy, so a later change to `parts` changes nothing bound. Refused with
## one fault, nothing bound: a list holding a null part (a later good call may still bind), and
## any call after a binding was taken (the first binding is kept; ADR-0005 Decision 2).
func bind_build_parts(parts: Array[PartyBuildPart]) -> void:
	if _parts_bound:
		_logger.fault(_TAG, "bind_build_parts refused: the build parts are already bound (%d kept)" % _parts.size())
		return
	for at: int in parts.size():
		if parts[at] == null:
			_logger.fault(_TAG, "bind_build_parts refused: the part at %d is null; nothing bound" % at)
			return
	_parts = parts.duplicate()
	_parts_bound = true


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
# From a save, `_fill_from_save` does the same from the store (story 020).
func _begin_building(from_save: bool) -> StringName:
	if _state != PartyStats.PartyState.NO_PARTY:
		_logger.fault(_TAG, "build refused: a party exists; it must be dropped first")
		return KEY_PARTY_EXISTS
	if from_save:
		return _fill_from_save()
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


# Step 1 from a save (rule 20; Edge Cases "The party and its records"; ADR-0018 Decision 9;
# ADR-0003 Decision 9; story 020). Every saved record is checked before anything is written: the
# store must hold exactly the four records `game/party/hero/1` to `/4` of kind `hero` (a removal
# mark is no record), else `KEY_HERO_COUNT`; each is read field by field through
# `store.get_field` and judged by `PartyRules.correct_saved_hero`; an unknown calling is
# `KEY_UNKNOWN_CALLING`. A refusal is one fault naming the reason, the state left in No party,
# nothing written, reported or announced. Otherwise each correction is one warning, then No party
# to Building and the four records, natural values and pools written (a pool not saved is left
# unset, filled at step 3; one above its rebuilt limit is held there).
func _fill_from_save() -> StringName:
	if _store == null:
		_logger.fault(_TAG, "build refused: a build from a save has no store")
		return KEY_HERO_COUNT
	var wanted: Array[String] = []
	for slot: int in BearerId.HERO_SLOTS:
		wanted.append(saved_id(slot))
	var present: Array[String] = []
	for id: String in _store.ids_by_kind(SAVED_KIND):
		if not _store.is_removed(id):
			present.append(id)
	if present != wanted:
		_logger.fault(_TAG, "build refused: the save holds hero records %s, not the four %s" % [present, wanted])
		return KEY_HERO_COUNT
	var fields: Array[String] = SavedHero.record_fields()
	for attribute: StringName in PartySchema.ATTRIBUTES:
		fields.append(String(attribute))
	fields.append_array([FIELD_HEALTH, FIELD_MANA])
	var heroes: Array[SavedHero] = []
	for slot: int in BearerId.HERO_SLOTS:
		var saved: Dictionary = {}
		for field: String in fields:
			var value: Variant = _store.get_field(wanted[slot], field, null)
			if typeof(value) != TYPE_NIL:
				saved[field] = value
		var hero: SavedHero = SavedHero.new()
		var refusal: StringName = PartyRules.correct_saved_hero(slot, saved, _callings_by_id, _tuning, hero)
		if refusal != &"":
			_logger.fault(_TAG, "build refused: the saved hero in slot %d names the calling '%s': %s"
					% [slot + 1, hero.calling, refusal])
			return _key_of(refusal)
		heroes.append(hero)
	_state = PartyStats.PartyState.BUILDING
	var table: HeroesTable = _book.heroes()
	for hero: SavedHero in heroes:
		for line: String in hero.corrections:
			_logger.warn(_TAG, line)
		var id: BearerId = _hero_ids[hero.slot]
		_book.add_bearer(id)
		table.put(hero.slot, hero.name_text, hero.calling, hero.portrait_set, hero.voice_set)
		for attribute: StringName in hero.naturals:
			_book.set_base(id, attribute, hero.naturals[attribute])
		if hero.health_set:
			table.set_health(hero.slot, hero.health)
		if hero.mana_set:
			table.set_mana(hero.slot, hero.mana)
	return &""


# `PartyBuildTask`'s step 3 (rule 20; ADR-0018 Decision 9): each hero's limits worked out,
# each pool held to its limit once and an unset pool filled to it, Live, and `party_ready` in
# one burst. Nothing else is announced. Does nothing, with one fault, unless Building.
func _end_building() -> void:
	if _state != PartyStats.PartyState.BUILDING:
		_logger.fault(_TAG, "end_building: not Building (state %d)" % _state)
		return
	# Rule 16: when building ends every final value is worked out (story 023: so each is fresh).
	_work_out_all(_party_id)
	for id: BearerId in _hero_ids:
		_work_out_all(id)
	var table: HeroesTable = _book.heroes()
	for slot: int in BearerId.HERO_SLOTS:
		var health_limit: int = _limit_of(slot, _MAX_HEALTH)
		var mana_limit: int = _limit_of(slot, _MAX_MANA)
		table.set_health(slot, mini(table.health(slot), health_limit) if table.health_set(slot) else health_limit)
		table.set_mana(slot, mini(table.mana(slot), mana_limit) if table.mana_set(slot) else mana_limit)
	_state = PartyStats.PartyState.LIVE
	# States and Transitions: the mark is Up when building ends and is checked once, at this
	# frame's `end_frame` (Edge Cases: a save with all four at 0 gives `party_down` then).
	_party_down_mark = false
	_fell_this_frame = true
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


## Rules 13 and 16, rulings R86 and R91 (story 008; ADR-0018 Decision 3 item 1). `out` is cleared
## and filled; returns `out.accepted`. While announcing every list is refused at index 0
## (`ANNOUNCING`) with one fault (ADR-0006 Decision 6). Otherwise `PartyRules.check_list` judges the
## changes in order on a scratch copy; a refusal names the first failing index and its word and
## changes nothing (`bearer_full` is also one fault naming the bearer: a leak). Accepted: each
## named bearer's entries are swapped for the copy and marked counted; then, unless Building (rule
## 20: silent; the pools are held when building ends), `_settle` cuts the pools and announces. An
## empty list is accepted and announces nothing.
func apply(changes: Array[ModifierChange], out: ChangeAnswer) -> bool:
	out.clear()
	if _announcing:
		_logger.fault(_TAG, "apply refused: Heroes and party is announcing")
		return _refused(out, 0, ANNOUNCING)
	var scratch: Dictionary[int, Array] = PartyRules.check_list(_book, changes, _catalogue,
			_state != PartyStats.PartyState.NO_PARTY, _tuning, out, _count_entry_made)
	if not out.accepted:
		if out.reason == PartyRules.BEARER_FULL:
			_logger.fault(_TAG, "apply refused at %d: %s already holds %d modifiers, the most a bearer holds (%s; a leak)"
					% [out.failed_index, changes[out.failed_index].bearer.describe(),
					_book.entry_count(changes[out.failed_index].bearer), out.reason])
		return false
	_named.clear()
	_owns.clear()
	for change: ModifierChange in changes:
		var own: BearerId = _own_id(change.bearer)
		_owns.append(own)
		if not _holds(_named, own):
			_named.append(own)
	if _named.size() > 1:
		_named.sort_custom(BearerId.before)
	# Rule 20: while Building the heroes' and the party's changes are silent; a creature's is
	# announced in every state (rule 12a).
	_told.clear()
	for bearer: BearerId in _named:
		if _is_told(bearer):
			_told.append(bearer)
	# Story 023: only the stats the list names (and those that read them) are worked out again.
	# Each told one is made fresh first, so its kept value is the value before; then each is
	# marked (told, or stale while silent), all before the swap, which a REMOVE_ALL_OF_SOURCE reads.
	_take_bands(_told)
	for at: int in changes.size():
		_touch_change(changes[at], _owns[at], false)
	for at: int in changes.size():
		_touch_change(changes[at], _owns[at], true)
	for bearer: BearerId in _named:
		var key: int = ModifierBook.key_of(bearer)
		var entries: Array[ModifierEntry] = scratch[key]
		_book.replace_at(key, entries)
		# Rule 15 over the bearer's entries after every change to them (story 007): a final reads
		# only counted entries.
		PartyRules.mark_counted(entries)
	if not _told.is_empty():
		_settle(_told)
	return true


## Rule 5 (story 010; ADR-0018 Decision 3, on the concrete class until 18, 19 or 23 is designed):
## raises the hero's natural `attribute` by `amount`, stopping at `attr_natural_max`
## (`PartyRules.raise_natural`), and answers the amount really added, which may be 0 (at the cap:
## nothing announced, no fault, so the caller may offer the find to another hero). Refused, 0 and
## one fault, nothing changed: while announcing (ADR-0006 Decision 6), a slot outside 0 to 3, in No
## party, a stat that is not an attribute of heroes (base `natural`), and an amount of 0 or less.
## While Building it is made and announces nothing (rule 20). Live: the state made final, then one
## burst: `attribute_raised` (old and new natural, `reason`), then `stat_changed` for every stat
## that ended different, lowest tier first (story 008's `_settle`); a rising limit fills no pool.
func raise_natural(slot: int, attribute: StringName, amount: int, reason: StringName) -> int:
	if _announcing:
		_logger.fault(_TAG, "raise_natural refused: Heroes and party is announcing")
		return 0
	if not _hero_ok(&"raise_natural", slot):
		return 0
	var def: StatDef = catalogue_entry(BearerId.Kind.HERO, attribute)
	if def == null or def.base != _NATURAL:
		_logger.fault(_TAG, "raise_natural refused: %s is not an attribute of heroes" % attribute)
		return 0
	if amount <= 0:
		_logger.fault(_TAG, "raise_natural %s refused: the amount %d is not above 0" % [attribute, amount])
		return 0
	var id: BearerId = _hero_ids[slot]
	var old: int = _book.base_of(id, attribute)
	var added: int = PartyRules.raise_natural(old, amount, _tuning.attr_natural_max)
	if added == 0:
		return 0
	var at: int = _index_of(id.kind, attribute)
	if _state == PartyStats.PartyState.BUILDING:
		_mark_closure(id, at, BearerFinals.STALE)
		_book.set_base(id, attribute, old + added)
		return added
	_told.clear()
	_told.append(id)
	_take_bands(_told)
	_ready_closure(id, at)
	_mark_closure(id, at, BearerFinals.TOLD)
	_book.set_base(id, attribute, old + added)
	_settle(_told, slot, attribute, old, old + added, reason)
	return added


## Rule 10, the step of `f5_end_frame` (ADR-0004 Decision 2; ADR-0006 Decision 7's F5): when a hero
## went Down this frame (or building ended), the flag is cleared and the heroes still Standing are
## counted; if none and the mark is Up, the mark goes Down and `party_down` is announced in its own
## burst. Runs while the world is stopped too: `clocks` is not read (rule 18). In No party and
## Building it does nothing. Called from inside a burst: one fault, nothing done. A second call in
## one frame finds the flag clear and announces nothing.
func end_frame(_clocks: ClockView) -> void:
	if _announcing:
		_logger.fault(_TAG, "end_frame refused: Heroes and party is announcing")
		return
	if _state != PartyStats.PartyState.LIVE or not _fell_this_frame:
		return
	_fell_this_frame = false
	if _party_down_mark:
		return
	var table: HeroesTable = _book.heroes()
	for slot: int in BearerId.HERO_SLOTS:
		if table.health(slot) > 0:
			return
	_party_down_mark = true
	_announcing = true
	party_down.emit()
	_announcing = false


## ADR-0005 Decision 10 (heroes-and-party story 022): lets go of the bound build parts, the store
## kept at `register_fields` and its `FieldWriter`. Heroes and party connects no signal, so there is
## nothing to disconnect; a connection made to it is dropped all the same. A later `bind_build_parts`
## is still refused (the binding was taken), a build from a save is refused (no store) and the save
## writer writes nothing and logs nothing. The party's state is left as it is. Emits nothing, logs
## nothing; safe to call twice.
func teardown() -> void:
	for connection: Dictionary in get_incoming_connections():
		(connection["signal"] as Signal).disconnect(connection["callable"])
	_parts.clear()
	_store = null
	_writer = null
	_torn_down = true


## Test seam (story 023; GDD AC-27): how many final values the store has worked out since the
## module was made (`ModifierBook.recompute_count`). A reader takes the difference.
func recompute_count() -> int:
	return _book.recompute_count()


## Test seam (story 023): how many `ModifierEntry` objects the module has made since it was made,
## counted where each is made (`PartyRules.make_change`'s new entry and `PartyRules.copy_entry`,
## through `_count_entry_made`): one per ADD a list makes, one per entry `list_stat` hands out.
func entries_made() -> int:
	return _entries_made


## The party-down mark (States and Transitions): true when it is Down, from the `end_frame` that
## announced `party_down` until a hero is raised or the party is dropped. A query; any state.
func is_party_down() -> bool:
	return _party_down_mark


## How many modifiers `bearer` holds (rule 13's `max_modifiers_per_bearer` counts these). 0 and one
## fault when `bearer` is not a bearer now.
func modifier_count(bearer: BearerId) -> int:
	if bearer == null or not _book.has_bearer(bearer):
		_logger.fault(_TAG, "modifier_count: %s is not a bearer now" % (bearer.describe() if bearer != null else "null"))
		return 0
	return _book.entry_count(bearer)


## Rule 12a (story 015; ADR-0018 Decision 3 item 3, Decision 12): makes a creature bearer for `id`
## from `bases` (the kind's roster row plus Creature behaviour's own, in shown values), in every
## party state; its finals are worked out when read, so at once. Each creature stat whose base is
## `creature` takes the base given, in its step; one not given takes the row's lowest, and one
## report (a warning) names it. A `constant` stat always takes its row's value; a base given for one
## is not used, and one report names it. Announces nothing. Refused, false, one fault and nothing
## made: while announcing (ADR-0006 Decision 6), a null id or one that is not a creature's
## (`BearerId.for_creature`), an id in use, and a base naming a stat the creature catalogue lacks or
## that is not a finite number (`PartyRules.creature_base_refusal`). Creature behaviour is the only
## caller (Guideline 6; `tools/ci/party_call_check.sh`).
func add_creature_bearer(id: BearerId, bases: Dictionary[StringName, float]) -> bool:
	if _announcing:
		_logger.fault(_TAG, "add_creature_bearer refused: Heroes and party is announcing")
		return false
	if id == null or id.kind != BearerId.Kind.CREATURE or id.creature < 0:
		_logger.fault(_TAG, "add_creature_bearer refused: %s is not a creature id"
				% (id.describe() if id != null else "null"))
		return false
	if _book.has_bearer(id):
		_logger.fault(_TAG, "add_creature_bearer refused: %s is in use" % id.describe())
		return false
	var refusal: Array[StringName] = PartyRules.creature_base_refusal(bases, _creature_stats)
	if not refusal.is_empty():
		_logger.fault(_TAG, "add_creature_bearer %s refused: the base %s: %s" % [id.describe(), refusal[0], refusal[1]])
		return false
	var own: BearerId = BearerId.for_creature(id.creature)
	_book.add_bearer(own)
	_creature_ids[own.creature] = own
	for def: StatDef in _creature_stats.values():
		if def.base == _CONSTANT:
			if bases.has(def.stat_name):
				_logger.warn(_TAG, "add_creature_bearer %s: a base for %s is not used; its base is the constant %s"
						% [own.describe(), def.stat_name, def.base_value])
			continue
		if bases.has(def.stat_name):
			_book.set_base(own, def.stat_name, StatDef.to_steps(bases[def.stat_name], def.step))
		else:
			_logger.warn(_TAG, "add_creature_bearer %s: no base for %s; its row's lowest %s is used"
					% [own.describe(), def.stat_name, def.lowest])
			_book.set_base(own, def.stat_name, def.lowest_steps)
	_work_out_all(own)
	return true


## Rule 12a (story 015): drops the creature bearer `id` with every modifier on it, whichever source
## added them, in every party state; announces nothing. Any later call naming it is refused.
## Refused, false and one fault: while announcing, a null id, a hero or the party
## (`PartyRules.NOT_A_CREATURE_BEARER`), and a creature that is not a bearer now (removed twice, or
## never made).
func remove_creature_bearer(id: BearerId) -> bool:
	if _announcing:
		_logger.fault(_TAG, "remove_creature_bearer refused: Heroes and party is announcing")
		return false
	if id == null:
		_logger.fault(_TAG, "remove_creature_bearer refused: null: %s" % PartyRules.UNKNOWN_BEARER)
		return false
	if id.kind != BearerId.Kind.CREATURE:
		_logger.fault(_TAG, "remove_creature_bearer refused: %s: %s" % [id.describe(), PartyRules.NOT_A_CREATURE_BEARER])
		return false
	if not _book.remove_bearer(id):
		_logger.fault(_TAG, "remove_creature_bearer refused: %s is not a bearer now" % id.describe())
		return false
	_creature_ids.erase(id.creature)
	return true


# Story 023's test seam: one `ModifierEntry` made (handed to `PartyRules` as `made`).
func _count_entry_made() -> void:
	_entries_made += 1


# Story 008: the finals after a change, worked out once lower tiers first (a limit reads its
# attribute's final), then the state made final and one burst (ADR-0006 Decision 6; rule 19's
# order). `bearers` are in bearer order; each stat the change touched is marked `TOLD` on its
# bearer's finals, its kept value the value before (`_touch_change`, `_mark_closure`), and the
# heroes' bands before are in `_bands_before` (`_take_bands`). Story 023: only those stats are
# worked out, each once (TR-party-011; AC-27), into kept buffers, so the recompute makes no Array.
# Each hero's pool above its limit now is cut to it (a Down hero's 0 never is; a limit is never
# below 1, so a cut never puts a hero Down). `raised_slot` 0 or more: `attribute_raised` with the
# four after it is announced first (story 010). Then `stat_changed` for every stat whose final
# ended different (lowest tier first, then bearer order, then catalogue order), then per hero by
# slot: `health_changed` and `mana_changed` for a cut (reason `REASON_LIMIT`), `band_changed` when
# formula 5's band moved.
func _settle(bearers: Array[BearerId], raised_slot: int = -1, raised: StringName = &"", raised_old: int = 0,
		raised_new: int = 0, raised_reason: StringName = &"") -> void:
	_t_count = 0
	for at: int in bearers.size():
		var bearer: BearerId = bearers[at]
		var finals: BearerFinals = _book.finals_of(bearer)
		if finals == null:
			continue
		# Every told value before is taken first: working one out may work out another it reads.
		# A bearer's finals read only its own stats, so each bearer is settled in turn.
		var first: int = _t_count
		var defs: Array = _defs_by_kind[bearer.kind]
		var order: int = finals.next_told(0)
		while order >= 0:
			_push_told(at, order, finals.value(order), (defs[order] as StatDef).tier)
			order = finals.next_told(order + 1)
		for i: int in range(first, _t_count):
			_t_after[i] = _final_steps(bearer, defs[_t_stat[i]], _t_stat[i], finals)
	var table: HeroesTable = _book.heroes()
	for bearer: BearerId in bearers:
		if bearer.kind != BearerId.Kind.HERO:
			continue
		var slot: int = bearer.slot
		var cut: int = slot * _CUT_FIELDS
		var health: int = table.health(slot)
		var mana: int = table.mana(slot)
		var health_limit: int = _limit_of(slot, _MAX_HEALTH)
		var health_now: int = mini(health, health_limit)
		var mana_now: int = mini(mana, _limit_of(slot, _MAX_MANA))
		table.set_health(slot, health_now)
		table.set_mana(slot, mana_now)
		_cuts[cut] = health
		_cuts[cut + 1] = health_now
		_cuts[cut + 2] = mana
		_cuts[cut + 3] = mana_now
		_bands_after[slot] = PartyFormulas.health_band(health_now, health_limit, _tuning.grave_pct, _tuning.hurt_pct)
	_announcing = true
	if raised_slot >= 0:
		attribute_raised.emit(raised_slot, raised, raised_old, raised_new, raised_reason)
	for tier: int in _top_tier + 1:
		for i: int in _t_count:
			if _t_tier[i] != tier or _t_before[i] == _t_after[i]:
				continue
			var bearer: BearerId = bearers[_t_at[i]]
			var def: StatDef = _defs_by_kind[bearer.kind][_t_stat[i]]
			stat_changed.emit(bearer, def.stat_name, def.value_of(_t_before[i]), def.value_of(_t_after[i]))
	for bearer: BearerId in bearers:
		if bearer.kind != BearerId.Kind.HERO:
			continue
		var slot: int = bearer.slot
		var cut: int = slot * _CUT_FIELDS
		if _cuts[cut + 1] != _cuts[cut]:
			health_changed.emit(slot, _cuts[cut], _cuts[cut + 1], _cuts[cut + 1] - _cuts[cut], REASON_LIMIT)
		if _cuts[cut + 3] != _cuts[cut + 2]:
			mana_changed.emit(slot, _cuts[cut + 2], _cuts[cut + 3], _cuts[cut + 3] - _cuts[cut + 2], REASON_LIMIT)
		if _bands_after[slot] != _bands_before[slot]:
			band_changed.emit(slot, _bands_before[slot], _bands_after[slot])
	_announcing = false


# Appends one told stat to the kept buffers, growing them when full (rarely: a list that touches
# more stats than any before it).
func _push_told(at: int, order: int, before: int, tier: int) -> void:
	if _t_count >= _t_at.size():
		var grown: int = maxi(_TOLD_FIRST_SIZE, _t_at.size() * 2)
		_t_at.resize(grown)
		_t_stat.resize(grown)
		_t_before.resize(grown)
		_t_after.resize(grown)
		_t_tier.resize(grown)
	_t_at[_t_count] = at
	_t_stat[_t_count] = order
	_t_tier[_t_count] = tier
	_t_before[_t_count] = before
	_t_after[_t_count] = before
	_t_count += 1


# Each told hero's band now (formula 5 on health and limit), into `_bands_before` by slot.
func _take_bands(bearers: Array[BearerId]) -> void:
	for bearer: BearerId in bearers:
		if bearer.kind == BearerId.Kind.HERO:
			_bands_before[bearer.slot] = PartyFormulas.health_band(_book.heroes().health(bearer.slot),
					_limit_of(bearer.slot, _MAX_HEALTH), _tuning.grave_pct, _tuning.hurt_pct)


# Story 023: the stats `change` touches on its bearer: the stat it names, or for a
# REMOVE_ALL_OF_SOURCE the stat of each of the source's modifiers the book holds now (before the
# swap); a stack key groups only within one stat (rule 15), so counting moves nowhere else. With
# `mark` false, each touched stat and its readers are made fresh, so their kept values are the
# values before (only on a told bearer); with `mark` true they are marked `TOLD` on a told bearer,
# `STALE` on a silent one. `own` is the module's id for the change's bearer (`_own_id`).
func _touch_change(change: ModifierChange, own: BearerId, mark: bool) -> void:
	var told: bool = _is_told(own)
	if not mark and not told:
		return
	if change.op != ModifierChange.Op.REMOVE_ALL_OF_SOURCE:
		_touch_stat(own, _index_of(own.kind, change.stat_name), mark, told)
		return
	for entry: ModifierEntry in _book.entries_of(own):
		if entry.source_system == change.source_system and entry.source_item == change.source_item:
			_touch_stat(own, _index_of(own.kind, entry.stat_name), mark, told)


func _touch_stat(bearer: BearerId, at: int, mark: bool, told: bool) -> void:
	if not mark:
		_ready_closure(bearer, at)
	else:
		_mark_closure(bearer, at, BearerFinals.TOLD if told else BearerFinals.STALE)


# Story 023: makes the stat at `at` on `bearer`, and every stat that reads it, fresh (worked out
# only when stale), so each kept value is the value before a change.
func _ready_closure(bearer: BearerId, at: int) -> void:
	if at < 0:
		return
	var finals: BearerFinals = _book.finals_of(bearer)
	var defs: Array = _defs_by_kind[bearer.kind]
	_final_steps(bearer, defs[at], at, finals)
	for reader: int in _readers_by_kind[bearer.kind][at]:
		_final_steps(bearer, defs[reader], reader, finals)


# Story 023: marks the stat at `at` on `bearer`, and every stat that reads it, with `mark`
# (`BearerFinals.TOLD` or `STALE`); its kept value stays.
func _mark_closure(bearer: BearerId, at: int, mark: int) -> void:
	var finals: BearerFinals = _book.finals_of(bearer)
	if finals == null or at < 0:
		return
	finals.fit(_defs_by_kind[bearer.kind].size())
	finals.set_mark(at, mark)
	for reader: int in _readers_by_kind[bearer.kind][at]:
		finals.set_mark(reader, mark)


# Rule 20: while Building the heroes' and the party's changes are silent; a creature's are told in
# every state (rule 12a).
func _is_told(bearer: BearerId) -> bool:
	return _state != PartyStats.PartyState.BUILDING or bearer.kind == BearerId.Kind.CREATURE


# True when `list` holds a bearer equal to `id`.
static func _holds(list: Array[BearerId], id: BearerId) -> bool:
	for held: BearerId in list:
		if held.equals(id):
			return true
	return false


# The index of `stat_name` in the catalogue of bearers of `kind`; -1 when there is none.
func _index_of(kind: BearerId.Kind, stat_name: StringName) -> int:
	return _index_by_kind[kind].get(stat_name, -1)


# Story 023: rebuilds `_defs_by_kind`, `_index_by_kind`, `_readers_by_kind` and `_top_tier` from
# the catalogue. A stat reads (rule 12, a base reads only lower tiers): a `per_edge` base, its
# attribute; `max_health`'s calling base, Grit (formula 3); `max_mana`'s, every calling's casting
# attribute (formula 4; a hero of another calling reads none of them, so this may work out a limit
# that does not move, never miss one that does). Each stat's readers are taken through every step.
func _build_tables() -> void:
	_top_tier = 0
	for kind: int in _catalogue.size():
		var defs: Array[StatDef] = []
		defs.assign(_catalogue[kind].values())
		var index: Dictionary[StringName, int] = {}
		for at: int in defs.size():
			index[defs[at].stat_name] = at
			_top_tier = maxi(_top_tier, defs[at].tier)
		var direct: Array[PackedInt32Array] = []
		direct.resize(defs.size())
		for at: int in defs.size():
			for read: StringName in _reads_of(kind, defs[at]):
				if index.has(read):
					direct[index[read]].append(at)
		var readers: Array[PackedInt32Array] = []
		for at: int in defs.size():
			var found: Array[int] = []
			var waiting: Array[int] = [at]
			while not waiting.is_empty():
				for reader: int in direct[waiting.pop_back()]:
					if not found.has(reader):
						found.append(reader)
						waiting.append(reader)
			found.sort()
			readers.append(PackedInt32Array(found))
		_defs_by_kind[kind] = defs
		_index_by_kind[kind] = index
		_readers_by_kind[kind] = readers


# The stats of the same bearer kind whose finals `def`'s base reads.
func _reads_of(kind: int, def: StatDef) -> Array[StringName]:
	var reads: Array[StringName] = []
	if def.base == _PER_EDGE:
		reads.append(def.attribute)
	elif def.base == _CALLING and kind == BearerId.Kind.HERO:
		if def.stat_name == _MAX_HEALTH:
			reads.append(_GRIT)
		elif def.stat_name == _MAX_MANA:
			for calling: CallingDef in _callings:
				if calling.casts() and not reads.has(calling.casting):
					reads.append(calling.casting)
	return reads


# Story 023 and rule 16: works out every final of `bearer` now (when building ends, and when a
# creature bearer is made), so each is fresh.
func _work_out_all(bearer: BearerId) -> void:
	for def: StatDef in _defs_by_kind[bearer.kind]:
		_final_steps(bearer, def)


# The module's own id for `bearer` (a hero's or the party's, made once; a creature's, made at add).
func _own_id(bearer: BearerId) -> BearerId:
	match bearer.kind:
		BearerId.Kind.HERO:
			return _hero_ids[bearer.slot]
		BearerId.Kind.PARTY:
			return _party_id
	return _creature_ids.get(bearer.creature, bearer)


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
			var at: int = _index_of(bearer.kind, def.attribute)
			if at < 0:
				return 0
			return def.per_edge_steps * _edge(bearer, _defs_by_kind[bearer.kind][at])
		_CALLING:
			return _calling_base(bearer, def.stat_name)
	return _book.base_of(bearer, def.stat_name)


# The final of `def` on `bearer` in steps (rule 16; story 023): the store's kept value while it is
# fresh, else worked out (`_work_out_steps`) and kept. A bearer that is not one now, or a stat not in
# its kind's catalogue, is worked out and not kept. A caller that has them already passes `at`, the
# stat's index in its kind's catalogue (0 or more), and `finals`, the bearer's (`ModifierBook.
# finals_of`, null when it is not a bearer), so neither is looked up again.
func _final_steps(bearer: BearerId, def: StatDef, at: int = -1, finals: BearerFinals = null) -> int:
	if at < 0:
		finals = _book.finals_of(bearer)
		at = _index_of(bearer.kind, def.stat_name)
	if finals == null or at < 0:
		return _work_out_steps(bearer, def)
	finals.fit(_defs_by_kind[bearer.kind].size())
	if not finals.is_fresh(at):
		finals.keep(at, _work_out_steps(bearer, def))
	return finals.value(at)


# Formula 1 over the bearer's counted flats (in the stat's steps) and percents, held to the stat's
# limits; a limit (base `calling`) is also held to `pool_limit_cap` (formulas 3 and 4). Each call is
# one final worked out (`ModifierBook.count_recompute`, story 023). Story 024: the flat and percent
# totals are taken in one pass over the entries, each as `PartyRules.counted_total` takes it (the
# stat first, then counted; a flat in the stat's steps, a percent whole).
func _work_out_steps(bearer: BearerId, def: StatDef) -> int:
	_book.count_recompute()
	var stat_name: StringName = def.stat_name
	var steps_per_unit: int = def.steps_per_unit()
	var flat: int = 0
	var pct: int = 0
	for entry: ModifierEntry in _book.entries_of(bearer):
		if entry.stat_name == stat_name and entry.counted:
			if entry.kind == ModifierChange.Kind.FLAT:
				flat += roundi(entry.value * steps_per_unit)
			elif entry.kind == ModifierChange.Kind.PERCENT:
				pct += roundi(entry.value)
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
	var at: int = _index_of(bearer.kind, attribute)
	if at < 0:
		return 0
	var def: StatDef = _defs_by_kind[bearer.kind][at]
	return _final_steps(bearer, def, at, _book.finals_of(bearer)) / def.steps_per_unit()


# The final value of the hero's `max_health` or `max_mana`, whole; 0 without the catalogue row.
func _limit_of(slot: int, stat_name: StringName) -> int:
	return _attribute_final(_hero_ids[slot], stat_name)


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
	_book.finals_of(_party_id).stale_all()
	_book.heroes().clear()
	_state = PartyStats.PartyState.NO_PARTY
	_fell_this_frame = false
	_party_down_mark = false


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
