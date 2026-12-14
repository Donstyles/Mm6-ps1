## Heroes and party's module rig (story 005): a real `HeroesAndParty` over the GDD's callings and
## knobs (loaded in memory through `PartySchema`, `PartyData`) and a first party (the GDD's, or
## one handed in unchecked), H&P's nine stat rows registered and the catalogue closed, a
## `RecordingLogSink`, a real `Deferrer`, and a record of every one of `PartyStats`' nine signals in
## the order heard. `build_live()` runs a new build to its end.
##
## Example:
## [codeblock]
## var rig: PartyRig = PartyRig.new()
## rig.build_live()
## rig.party.health_of(PartyRig.TOBIN)   # 36
## [/codeblock]
class_name PartyRig
extends RefCounted

## The first party's slots (rule 22; slots are 0 to 3 in code, EPIC producer decision 4).
const ALDITH: int = 0
## Corm's slot.
const CORM: int = 1
## Wenna's slot.
const WENNA: int = 2
## Tobin's slot.
const TOBIN: int = 3
## Most slices `run_task` runs before it gives up (a build with no parts takes three or fewer).
const SLICE_LIMIT: int = 16

## Every log entry.
var sink: RecordingLogSink = RecordingLogSink.new()
## The one deferrer the module was built with.
var deferrer: Deferrer
## The module under test.
var party: HeroesAndParty
## Every signal heard, in order, each `[name, arguments...]`.
var heard: Array = []
## `party_state()` before the first slice and after each slice of the last `run_task`.
var states: Array[int] = []
## Each status the last `run_task` saw, in order.
var statuses: Array[int] = []
## The clocks a slice is handed.
var clocks: ClockView = ClockView.new()


## Builds the module over `heroes` (empty: the GDD's first party). `extra_stats`, when given, are
## registered after H&P's nine, before the catalogue is closed. `parts` is handed to
## `PartyData.files` (story 006: `callings` with a test calling, `knobs` overrides).
func _init(heroes: Array[FirstHeroDef] = [], extra_stats: Array[StatDef] = [], parts: Dictionary = {}) -> void:
	var logger: Log = Log.new(sink)
	var harness: DataHarness = PartyData.load_files(PartyData.files(parts))
	var callings: Array[CallingDef] = []
	callings.assign(harness.catalog.records(PartySchema.CALLINGS_FILE_ID))
	var first: Array[FirstHeroDef] = []
	if heroes.is_empty():
		first.assign(harness.catalog.records(PartySchema.FIRST_PARTY_FILE_ID))
	else:
		first = heroes
	var tuning: PartyTuning = harness.catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning
	deferrer = Deferrer.new(PartyData.DEFERRED_CALLS_MAX, logger)
	party = HeroesAndParty.new(callings, first, tuning, deferrer, logger)
	party.register_stats(PartyData.party_stat_defs())
	if not extra_stats.is_empty():
		party.register_stats(extra_stats)
	party.close_catalogue()
	party.attribute_raised.connect(_on_attribute_raised)
	party.stat_changed.connect(_on_stat_changed)
	party.health_changed.connect(_on_health_changed)
	party.mana_changed.connect(_on_mana_changed)
	party.band_changed.connect(_on_band_changed)
	party.hero_down.connect(_on_hero_down)
	party.hero_raised.connect(_on_hero_raised)
	party.party_down.connect(_on_party_down)
	party.party_ready.connect(_on_party_ready)


## Runs a new build (`build_task(false)`) to its end; the last status.
func build_live() -> int:
	return run_task(party.build_task(false))


## Begins `task` and runs it a slice at a time until `DONE` or `FAILED` (at most `SLICE_LIMIT`),
## keeping `states` and `statuses`; the last status. A null task is `FAILED` with no slice run.
func run_task(task: LoadingTask) -> int:
	states.clear()
	statuses.clear()
	if task == null:
		return LoadingTask.Status.FAILED
	task.begin()
	states.append(party.party_state())
	for i: int in SLICE_LIMIT:
		var status: int = task.run_slice(clocks)
		statuses.append(status)
		states.append(party.party_state())
		if status == LoadingTask.Status.DONE or status == LoadingTask.Status.FAILED:
			return status
	return statuses[statuses.size() - 1]


## The text of every fault logged so far, in order.
func faults() -> Array[String]:
	var found: Array[String] = []
	for entry: Array in sink.entries:
		if entry[0] == Log.Level.FAULT:
			found.append(String(entry[2]))
	return found


## The names of every signal heard, in order.
func heard_names() -> Array[StringName]:
	var names: Array[StringName] = []
	for entry: Array in heard:
		names.append(entry[0])
	return names


## Forgets every log entry and every signal heard.
func forget() -> void:
	sink.entries.clear()
	heard.clear()


func _on_attribute_raised(slot: int, attribute: StringName, old: int, new: int, reason: StringName) -> void:
	heard.append([&"attribute_raised", slot, attribute, old, new, reason])


func _on_stat_changed(bearer: BearerId, stat_name: StringName, old: float, new: float) -> void:
	heard.append([&"stat_changed", bearer.describe(), stat_name, old, new])


func _on_health_changed(slot: int, old: int, new: int, applied: int, reason: StringName) -> void:
	heard.append([&"health_changed", slot, old, new, applied, reason])


func _on_mana_changed(slot: int, old: int, new: int, applied: int, reason: StringName) -> void:
	heard.append([&"mana_changed", slot, old, new, applied, reason])


func _on_band_changed(slot: int, old: int, new: int) -> void:
	heard.append([&"band_changed", slot, old, new])


func _on_hero_down(slot: int, reason: StringName) -> void:
	heard.append([&"hero_down", slot, reason])


func _on_hero_raised(slot: int, reason: StringName) -> void:
	heard.append([&"hero_raised", slot, reason])


func _on_party_down() -> void:
	heard.append([&"party_down"])


func _on_party_ready() -> void:
	heard.append([&"party_ready"])
