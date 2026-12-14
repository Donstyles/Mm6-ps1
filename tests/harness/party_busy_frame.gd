## Heroes and party's busy frame (GDD AC-27, rules 12 and 16; TR-party-011, TR-party-016;
## ADR-0013 Decision 4 row 3 and Decision 7), the one setup shared by story 023's counting and its
## advisory timing (`tests/integration/party/party_busy_frame_test.gd`).
##
## A Live first party with 40 modifiers on each hero and 32 creature bearers (story 015) with 8
## each. On every bearer one modifier, from source `CHANGING`, sits on `MARK`, a tier-2 test stat of
## that bearer kind which no other stat reads; the rest sit on stats that are read (the heroes'
## attributes, which `max_health`, `max_mana` and the `per_edge` stat `GUARD` read) or on a second
## creature stat. The frame is 36 `apply` calls, one list of one ADD each, every one changing the
## value of its bearer's `CHANGING` modifier; it runs in `w3_conditions` (Conditions is the main
## modifier source) of a real `FrameLoop` that is not in the tree, so `FrameTimer`, the one machine
## clock (ADR-0013 Decision 7), times the step that holds the 36 calls.
##
## The module is built as `PartyRig` builds it, but its signals go to quiet counters (no text, no
## record per call), so a timing measures Heroes and party and not a recording double.
##
## Usage:
## [codeblock]
## var frame: PartyBusyFrame = PartyBusyFrame.new()
## frame.build_loop(timer)     # timer may be null
## frame.prepare_sample()      # untimed: the 36 lists, each with the other of the two values
## frame.run_frame()           # the frame; recomputes(), announced() and entries_made() read it
## frame.free_all()
## [/codeblock]
class_name PartyBusyFrame
extends RefCounted

## AC-27: 40 modifiers on each hero.
const HERO_MODIFIERS: int = 40
## AC-27: 32 creature bearers.
const CREATURES: int = 32
## AC-27: 8 modifiers on each creature bearer.
const CREATURE_MODIFIERS: int = 8
## The bearers whose modifier changes in the frame: four heroes and 32 creatures.
const BEARERS: int = BearerId.HERO_SLOTS + CREATURES
## The tier-2 test stat, one per bearer kind, that no other stat reads (story 023's
## Implementation Notes: registered at the test's start-up).
const MARK: StringName = &"busy_mark"
## A hero stat that reads an attribute (`per_edge` on Quickness), so the heroes have a reader
## beside the two limits.
const GUARD: StringName = &"busy_guard"
## A second creature stat; a creature's seven modifiers that do not change sit on it.
const GROUND: StringName = &"busy_ground"
## The attribute `GUARD` reads.
const GUARD_READS: StringName = &"quickness"
## The source of every modifier here.
const SYSTEM: StringName = &"busy_test"
## The item of the one modifier on each bearer that changes in the frame.
const CHANGING: StringName = &"changing"
## The label of every modifier here (rule 17: never empty).
const LABEL: StringName = &"party.test.busy"
## The two values the changing modifier takes in turn, a flat in the stat's whole step; set up
## with the first, so every sample changes it.
const MARK_VALUES: Array[float] = [1.0, 2.0]
## Every other modifier: a flat of 1.
const OTHER_VALUE: float = 1.0
## `MARK`'s constant base on heroes and the base each creature is given, and its limits.
const MARK_BASE: float = 10.0
const MARK_HIGHEST: float = 1000.0
## `GUARD`'s limits.
const GUARD_LOWEST: float = -50.0
const GUARD_HIGHEST: float = 50.0
## Each creature's base for `GROUND`.
const GROUND_BASE: float = 20.0
## The phase the frame's calls run in.
const PHASE: StringName = &"w3_conditions"
## One frame's time, seconds (60 Hz).
const STEP: float = 1.0 / 60.0
## Most slices the build may take (a build with no parts takes three or fewer).
const SLICE_LIMIT: int = 16

## Every log entry.
var sink: RecordingLogSink = RecordingLogSink.new()
## The module.
var party: HeroesAndParty
## The 32 creature bearers, numbers 1 to 32.
var creatures: Array[BearerId] = []
## Every bearer whose modifier changes: the four heroes by slot, then the creatures.
var bearers: Array[BearerId] = []
## The frame's loop, after `build_loop`; freed by `free_all`.
var loop: FrameLoop
## Every `apply` in the last frame was accepted.
var all_accepted: bool = false

var _clocks: ClockView = ClockView.new()
var _source: ManualClockSource
var _deferrer: Deferrer
# One list of one ADD per bearer, in `bearers` order; refilled by `prepare_sample`.
var _lists: Array = []
var _answer: ChangeAnswer = ChangeAnswer.new()
var _sample: int = 0
var _stat_changed: int = 0
var _other_announcements: int = 0
var _recomputes_before: int = 0
var _recomputes_after: int = 0
var _announced_before: int = 0
var _announced_after: int = 0
var _others_before: int = 0
var _others_after: int = 0
var _entries_before: int = 0
var _entries_after: int = 0
var _objects_before: int = 0
var _objects_after: int = 0


## Builds the module over the GDD's callings, first party and knobs with the three test stats,
## runs the build to Live, adds the 32 creatures and puts the modifiers on every bearer, each
## bearer's whole set in one list. Faults, if any, are left in `sink` for the test to read.
func _init() -> void:
	var logger: Log = Log.new(sink)
	var harness: DataHarness = PartyData.load_files(PartyData.files())
	var callings: Array[CallingDef] = []
	callings.assign(harness.catalog.records(PartySchema.CALLINGS_FILE_ID))
	var first: Array[FirstHeroDef] = []
	first.assign(harness.catalog.records(PartySchema.FIRST_PARTY_FILE_ID))
	var tuning: PartyTuning = harness.catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning
	_deferrer = Deferrer.new(PartyData.DEFERRED_CALLS_MAX, logger)
	party = HeroesAndParty.new(callings, first, tuning, _deferrer, logger)
	party.register_stats(PartyData.party_stat_defs())
	party.register_stats(PartyData.stat_defs(test_stat_rows()))
	party.close_catalogue()
	party.stat_changed.connect(_on_stat_changed)
	party.health_changed.connect(_on_pool_changed)
	party.mana_changed.connect(_on_pool_changed)
	party.band_changed.connect(_on_band_changed)
	_build()
	for slot: int in BearerId.HERO_SLOTS:
		bearers.append(BearerId.hero(slot))
	for number: int in range(1, CREATURES + 1):
		var creature: BearerId = BearerId.for_creature(number)
		var bases: Dictionary[StringName, float] = {MARK: MARK_BASE, GROUND: GROUND_BASE}
		party.add_creature_bearer(creature, bases)
		creatures.append(creature)
		bearers.append(creature)
	for bearer: BearerId in bearers:
		party.apply(_setup_list(bearer), _answer)


## The three test stats (rule 12): `MARK` on heroes (base `constant`) and on creatures (base
## `creature`), `GUARD` on heroes (`per_edge` on Quickness), `GROUND` on creatures; all tier 2.
static func test_stat_rows() -> Array:
	return [
		PartyData.stat_row(String(MARK), "hero", "constant", 2,
				{"base_value": MARK_BASE, "highest": MARK_HIGHEST}),
		PartyData.stat_row(String(GUARD), "hero", "per_edge", 2,
				{"per_edge": 1, "attribute": String(GUARD_READS), "lowest": GUARD_LOWEST,
				"highest": GUARD_HIGHEST}),
		PartyData.stat_row(String(MARK), "creature", "creature", 2, {"highest": MARK_HIGHEST}),
		PartyData.stat_row(String(GROUND), "creature", "creature", 2, {"highest": MARK_HIGHEST}),
	]


## The hero stats the 39 modifiers that do not change are spread over, in turn: the seven
## attributes, the two limits and `GUARD`.
static func hero_spread() -> Array[StringName]:
	var spread: Array[StringName] = []
	spread.append_array(PartyData.ATTRIBUTES)
	spread.append_array([&"max_health", &"max_mana", GUARD])
	return spread


## The value the changing modifier holds after sample `sample` (sample -1: as set up).
static func mark_value(sample: int) -> float:
	return MARK_VALUES[(sample + 1) % MARK_VALUES.size()]


## Makes the frame's loop over its own clocks and deferrer, the 36 calls its one step in `PHASE`,
## with `timer` (null for none) told the step labels and switched on. Call once.
func build_loop(timer: FrameTimer) -> void:
	_source = ManualClockSource.new(ClockWriter.new(_clocks))
	loop = FrameLoop.new()
	loop.setup(_deferrer, _source, _clocks, Log.new(sink), false, timer)
	loop.add_step(PHASE, apply_changes)
	if timer != null:
		timer.set_step_labels(loop.step_labels())
		timer.set_enabled(true)


## Readies one sample, outside the frame: one list of one ADD per bearer, giving its changing
## modifier the other of the two values.
func prepare_sample() -> void:
	_lists.clear()
	for bearer: BearerId in bearers:
		var changes: Array[ModifierChange] = [_change(bearer, MARK, CHANGING, mark_value(_sample))]
		_lists.append(changes)


## Runs the frame on the loop (`build_loop` first, or it is built with no timer). Reads the
## module's recompute counter, the announcements, the `ModifierEntry` count made and the engine's
## object count just before and just after the step's calls.
func run_frame() -> void:
	if loop == null:
		build_loop(null)
	_source.set_next(STEP, STEP)
	loop.run_frames(1, STEP)
	_sample += 1


## The frame's step: the 36 `apply` calls, in `bearers` order. Public so its label is stable.
func apply_changes(_clocks_now: ClockView) -> void:
	_recomputes_before = party.recompute_count()
	_announced_before = _stat_changed
	_others_before = _other_announcements
	_entries_before = party.entries_made()
	_objects_before = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var accepted: bool = true
	for changes: Array[ModifierChange] in _lists:
		if not party.apply(changes, _answer):
			accepted = false
	_objects_after = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	_entries_after = party.entries_made()
	_recomputes_after = party.recompute_count()
	_announced_after = _stat_changed
	_others_after = _other_announcements
	all_accepted = accepted


## Final values worked out in the last frame (the store's `recompute_count`).
func recomputes() -> int:
	return _recomputes_after - _recomputes_before


## `stat_changed` announcements in the last frame.
func announced() -> int:
	return _announced_after - _announced_before


## `health_changed`, `mana_changed` and `band_changed` announcements in the last frame.
func other_announcements() -> int:
	return _others_after - _others_before


## `ModifierEntry` objects made for the last frame's lists (`HeroesAndParty.entries_made`).
func entries_made() -> int:
	return _entries_after - _entries_before


## The engine's object count after the last frame's calls less the count before.
func objects_left() -> int:
	return _objects_after - _objects_before


## Index into `loop.step_labels()` of the frame's step (the only step).
func step_slot() -> int:
	return 0


## The faults logged so far, as text.
func faults() -> Array[String]:
	var found: Array[String] = []
	for entry: Array in sink.entries:
		if entry[0] == Log.Level.FAULT:
			found.append(String(entry[2]))
	return found


## Frees the loop and cuts the module's connections.
func free_all() -> void:
	if loop != null:
		loop.free()
		loop = null
	party.teardown()


func _build() -> void:
	var task: LoadingTask = party.build_task(false)
	task.begin()
	for i: int in SLICE_LIMIT:
		var status: int = task.run_slice(_clocks)
		if status == LoadingTask.Status.DONE or status == LoadingTask.Status.FAILED:
			return


# The bearer's whole set: the changing modifier on `MARK` first, then the others, each from its
# own item.
func _setup_list(bearer: BearerId) -> Array[ModifierChange]:
	var changes: Array[ModifierChange] = [_change(bearer, MARK, CHANGING, mark_value(-1))]
	if bearer.kind == BearerId.Kind.HERO:
		var spread: Array[StringName] = hero_spread()
		for at: int in HERO_MODIFIERS - 1:
			changes.append(_change(bearer, spread[at % spread.size()], StringName("m%d" % at), OTHER_VALUE))
	else:
		for at: int in CREATURE_MODIFIERS - 1:
			changes.append(_change(bearer, GROUND, StringName("m%d" % at), OTHER_VALUE))
	return changes


func _change(bearer: BearerId, stat_name: StringName, item: StringName, value: float) -> ModifierChange:
	var change: ModifierChange = ModifierChange.new()
	change.op = ModifierChange.Op.ADD
	change.bearer = bearer
	change.stat_name = stat_name
	change.kind = ModifierChange.Kind.FLAT
	change.value = value
	change.source_system = SYSTEM
	change.source_item = item
	change.label = LABEL
	return change


func _on_stat_changed(_bearer: BearerId, _stat: StringName, _old: float, _new: float) -> void:
	_stat_changed += 1


func _on_pool_changed(_slot: int, _old: int, _new: int, _applied: int, _reason: StringName) -> void:
	_other_announcements += 1


func _on_band_changed(_slot: int, _old: int, _new: int) -> void:
	_other_announcements += 1
