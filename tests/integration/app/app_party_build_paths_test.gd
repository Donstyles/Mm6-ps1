## Heroes-and-party story 022, AC 3, 4 and 5 and the failed load (GDD rules 20, 21, 22; ADR-0005
## Decisions 5, 6, 9; ADR-0018 Decision 9 and Validation 12; ADR-0008 Decision 4; story 022's lead
## rulings 5 and 7). The combat room booted headless in the run's throwaway `user://` over the
## shipped data with the Title row taken out, so Boot goes straight to the launch Loading and the
## launch builds the first party.
##
## - AC 4: stage 9 registered kind `hero` once, through Heroes and party's writer; Save and load
##   holds that module's save writer last, and a collect writes four `game/party/hero/<n>` records.
## - AC 5: stage 9 took the build-parts binding (an empty list until Hits and Conditions are built
##   into App), so a later `bind_build_parts` is refused with one fault.
## - AC 3 through App's store (ruling 5: Save and load's `SaveFile.read` and load list are system
##   27's, not built): a party changed in play is collected, the records read, the store cleared,
##   the records put back through Heroes and party's own writer (a stand-in for the read), the
##   party dropped and built from the store: it equals the saved party. The same load made during
##   play through Pause, with ruling 7's lazy build (`LazyPartyBuildTask`, a stand-in for system
##   27's wrapper), goes Live, No party, Building, Live: the drop ran before the build.
## - The failed load (QA edge case; ADR-0003 Decision 12, ADR-0008's failed run): a saved calling
##   the data no longer has fails the build with `party.build.unknown_calling`; Game flow's failure
##   notice comes up, Exploring never does, and the party stays in No party.
##
## Every `Services` member is read through `get` and held as `Object` (the typed `Services` field
## read and suite vars typed `WorldState` or `FieldWriter` are known leak traps, tests/README.md).
## The threaded loads finish on engine frames: the frame counts here are hang guards, never counts.
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
const _TITLE_REFUSED: String = "screen 'title' refused: mode unknown to Game flow ('title')"
## A hang guard on a Loading or a mode change, never a count.
const _GUARD_FRAMES: int = 900
## Frames watched after the failure notice came up, to see that Exploring never follows.
const _WATCH_AFTER_NOTICE: int = 120
const _KIND: StringName = &"hero"
const _SAVED_IDS: Array[String] = ["game/party/hero/1", "game/party/hero/2", "game/party/hero/3",
		"game/party/hero/4"]
const _ALREADY_BOUND: String = "bind_build_parts refused: the build parts are already bound (0 kept)"
## A calling the shipped data does not have.
const _GONE_CALLING: StringName = &"test_calling_no_longer_shipped"
## Code slot 1 (slot 2 as the data numbers it) is given the gone calling.
const _GONE_SLOT: int = 1
## The play between the launch and the save: slot 1 harmed, slot 4 spends mana, slot 3's Grit
## raised; after the save, slot 4 spends more, so a load that changed nothing would be seen.
const _ALDITH: int = 0
const _CORM: int = 2
const _TOBIN: int = 3
const _HARM: int = -10
const _SPENT: int = 5
const _SPENT_AFTER_SAVE: int = 20
const _LIVE: int = PartyStats.PartyState.LIVE
const _NO_PARTY: int = PartyStats.PartyState.NO_PARTY
const _BUILDING: int = PartyStats.PartyState.BUILDING

var _app: App = null
var _sink: RecordingLogSink = null
var _heroes: Object = null
var _flow: Object = null
var _store: Object = null
var _save_and_load: Object = null
var _asker: ModeAsker = null
var _ready_count: int = 0


func before_each() -> void:
	frame_limit = 4800
	# A Boot test must never touch the real user folder (ruling 2026-12-13): the runner sets both.
	var throwaway: String = OS.get_environment("TEST_USER_ROOT")
	assert_false(throwaway.is_empty(), "TEST_USER_ROOT is not set: run through tests/run.sh")
	assert_true(OS.get_user_data_dir().begins_with(throwaway),
			"user dir %s is outside the throwaway %s" % [OS.get_user_data_dir(), throwaway])


func after_each() -> void:
	if _heroes != null:
		var announced: Signal = Signal(_heroes, &"party_ready")
		for connection: Dictionary in announced.get_connections():
			if is_same((connection["callable"] as Callable).get_object(), self):
				announced.disconnect(connection["callable"])
	_heroes = null
	_flow = null
	_store = null
	_save_and_load = null
	_asker = null
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null
	_sink = null
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


func _on_party_ready() -> void:
	_ready_count += 1


# ---- fixtures ---------------------------------------------------------------------------------

# The shipped data and text in memory, the Title row taken out.
func _memory() -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var modes: Dictionary = JSON.parse_string(memory.read_text(_MODES_FILE))
	var kept: Array = []
	for row: Dictionary in modes["rows"]:
		if row["mode_id"] != "title":
			kept.append(row)
	modes["rows"] = kept
	memory.put(_MODES_FILE, JSON.stringify(modes))
	return memory


# Boots App; each module the suite reads is taken through `get` and held as `Object`.
func _boot() -> void:
	var prefilled: Services = Services.new()
	_sink = RecordingLogSink.new()
	prefilled.log_sink = _sink
	prefilled.data_source = _memory()
	_app = App.new()
	_app.setup(prefilled)
	scene_root.add_child(_app)
	var services: Object = _app.services()
	_heroes = services.get(&"heroes")
	_flow = services.get(&"game_flow")
	_store = services.get(&"world_state")
	_save_and_load = services.get(&"save_and_load")
	_asker = ModeAsker.new(&"test_load")


func _faults() -> Array[String]:
	var out: Array[String] = []
	for entry: Array in _sink.entries:
		if entry[0] == Log.Level.FAULT and entry[2] != _TITLE_REFUSED:
			out.append(entry[2] as String)
	return out


func _top() -> TopState:
	return _flow.call(&"top") as TopState


func _state() -> int:
	return _heroes.call(&"party_state")


# Runs frames until `mode_id` is on top or the guard runs out. Each frame's party state is appended
# to `states` when it differs from the last one there, and each frame's top mode to `tops`.
func _run_until(mode_id: StringName, states: Array[int], tops: Array[StringName]) -> bool:
	for frame: int in _GUARD_FRAMES:
		await frames(1)
		var state: int = _state()
		if states.is_empty() or states[states.size() - 1] != state:
			states.append(state)
		var top: StringName = _top().mode_id
		if tops.is_empty() or tops[tops.size() - 1] != top:
			tops.append(top)
		if top == mode_id:
			return true
	return false


# Booted and launched: the first party is Live in Exploring.
func _boot_to_exploring() -> bool:
	_boot()
	var states: Array[int] = []
	var tops: Array[StringName] = []
	var reached: bool = await _run_until(&"exploring", states, tops)
	assert_true(reached, "the launch reaches Exploring")
	assert_eq(_state(), _LIVE, "the launch built the first party")
	return reached


# Play between the launch and the save: Aldith harmed, Tobin spends mana, Corm's Grit raised.
func _play() -> void:
	var pools: PartyPools = _heroes.call(&"party_pools")
	var pool: PoolAnswer = PoolAnswer.new()
	pools.change_health(_ALDITH, _HARM, &"test", pool)
	assert_true(pools.spend_mana(_TOBIN, _SPENT, &"test"), "Tobin spends mana")
	assert_eq(_heroes.call(&"raise_natural", _CORM, &"grit", 1, &"test"), 1, "Corm's Grit raised")


# Every record field, natural value, pool and down mark the module answers, per hero.
func _party() -> Array:
	var all: Array = []
	var record: HeroRecord = HeroRecord.new()
	for slot: int in BearerId.HERO_SLOTS:
		_heroes.call(&"hero_of", slot, record)
		var hero: Dictionary = {"slot": record.slot, "name_text": record.name_text,
				"calling": record.calling, "portrait_set": record.portrait_set,
				"voice_set": record.voice_set, "health": _heroes.call(&"health_of", slot),
				"mana": _heroes.call(&"mana_of", slot), "down": _heroes.call(&"is_down", slot),
				"modifiers": _heroes.call(&"modifier_count", BearerId.hero(slot))}
		for attribute: StringName in PartySchema.ATTRIBUTES:
			hero["natural " + attribute] = _heroes.call(&"natural_of", slot, attribute)
			hero["edge " + attribute] = _heroes.call(&"edge_of", slot, attribute)
		all.append(hero)
	return all


# Each saved hero's record, read from App's store.
func _saved_records() -> Dictionary:
	var records: Dictionary = {}
	for id: String in _SAVED_IDS:
		records[id] = _store.call(&"record", id)
	return records


# Puts each record's kept fields back through Heroes and party's own writer (a stand-in for
# `SaveFile.read`, system 27).
func _put_back(records: Dictionary) -> void:
	var writer: Object = _heroes.get("_writer")
	assert_true(writer != null, "Heroes and party kept its writer at stage 9")
	if writer == null:
		return
	for id: String in records:
		var kept: Dictionary = records[id]["kept"]
		for field: String in kept:
			assert_true(writer.call(&"set_field", id, _KIND, field, kept[field]),
					"%s of %s is put back" % [field, id])


# The load during play through Pause (ruling 7's lazy build). True when Loading was granted.
func _load_through_pause() -> bool:
	var paused: RequestAnswer = _flow.call(&"request", &"pause", _asker)
	assert_eq(paused.answer, RequestAnswer.Answer.YES, "Pause is granted from Exploring")
	var states: Array[int] = []
	var tops: Array[StringName] = []
	var in_pause: bool = await _run_until(&"pause", states, tops)
	assert_true(in_pause, "Pause within the guard")
	var tasks: Array[LoadingTask] = [_heroes.call(&"drop_task"),
			LazyPartyBuildTask.new(Callable(_heroes, &"build_task"), true)]
	var answer: RequestAnswer = _flow.call(&"request_loading", [] as Array[LoadingTask], tasks,
			&"exploring", _asker)
	assert_eq(answer.answer, RequestAnswer.Answer.YES, "Loading is granted from Pause")
	return in_pause and answer.answer == RequestAnswer.Answer.YES


# ---- AC 4: H&P's fields registered once at stage 9; its writer last; four records saved --------

func test_the_booted_store_holds_kind_hero_owned_by_heroes_writer_registered_once() -> void:
	# Arrange
	_boot()
	# Act
	var table: Dictionary = _store.call(&"field_table")
	var writer: Object = _heroes.get("_writer")
	# Assert
	assert_true(table.has(_KIND), "the store's field table holds kind hero")
	assert_true(writer != null, "Heroes and party kept a writer")
	assert_true(_store.call(&"is_owned_by", _KIND, writer), "kind hero is owned by Heroes and party's writer")
	assert_true(_heroes.get("_store") == _store, "Heroes and party kept App's one store")
	assert_eq(_faults(), [] as Array[String], "registered once: no 'register_fields called again'")


func test_save_and_load_holds_heroes_writer_last() -> void:
	# Arrange
	_boot()
	# Act
	var writers: Array = _save_and_load.get("_writers") as Array
	# Assert
	assert_false(writers.is_empty(), "Save and load holds writers")
	if not writers.is_empty():
		assert_true(writers[writers.size() - 1] == _heroes.call(&"save_writer"),
				"Heroes and party's writer is last")


func test_a_collect_after_the_launch_gives_four_hero_records() -> void:
	# Arrange
	if not await _boot_to_exploring():
		return
	# Act
	_save_and_load.call(&"collect")
	# Assert
	assert_eq(_store.call(&"ids_by_kind", _KIND), _SAVED_IDS, "four game/party/hero/<n> records")
	for id: String in _SAVED_IDS:
		var record: Dictionary = _store.call(&"record", id)
		assert_eq(record.get("kind", &""), _KIND, "%s is of kind hero" % id)
	assert_eq(_faults(), [] as Array[String])


# ---- AC 5: the binding was taken at stage 9 ----------------------------------------------------

func test_a_later_bind_build_parts_is_refused_with_one_fault() -> void:
	# Arrange
	_boot()
	var before: Array[String] = _faults()
	# Act
	_heroes.call(&"bind_build_parts", [] as Array[PartyBuildPart])
	# Assert
	assert_eq(before, [] as Array[String], "Boot bound and registered without a fault")
	assert_eq(_faults(), [_ALREADY_BOUND] as Array[String], "one fault: already bound (0 kept)")


# ---- AC 3 through App's store (ruling 5) -------------------------------------------------------

func test_a_party_saved_cleared_put_back_and_built_from_apps_store_equals_the_saved_one() -> void:
	# Arrange
	if not await _boot_to_exploring():
		return
	var first: Array = _party()
	_play()
	var saved_party: Array = _party()
	_save_and_load.call(&"collect")
	var saved: Dictionary = _saved_records()
	_store.call(&"clear")
	assert_eq(_store.call(&"ids_by_kind", _KIND), [] as Array[String], "the store is empty after clear")
	_put_back(saved)
	assert_true(_heroes.call(&"drop_party"), "the party is dropped")
	_heroes.connect(&"party_ready", _on_party_ready)
	var task: LoadingTask = _heroes.call(&"build_task", true)
	assert_true(task != null, "a build from the store is made in No party")
	if task == null:
		return
	# Act
	task.begin()
	var status: LoadingTask.Status = LoadingTask.Status.WORKING
	for slice: int in _GUARD_FRAMES:
		status = task.run_slice(null)
		if status == LoadingTask.Status.DONE or status == LoadingTask.Status.FAILED:
			break
	# Assert
	assert_eq(status, LoadingTask.Status.DONE, "the build from the store is done")
	assert_true(saved_party != first, "the saved party is not the first party")
	var now: Array = _party()
	for slot: int in BearerId.HERO_SLOTS:
		assert_eq(now[slot], saved_party[slot], "slot %d equals the saved one" % (slot + 1))
	assert_eq(_state(), _LIVE)
	assert_eq(_ready_count, 1, "party_ready once")
	assert_eq(_faults(), [] as Array[String])


func test_a_load_during_play_drops_before_it_builds_and_gives_the_saved_party() -> void:
	# Arrange: played, saved, then played on
	if not await _boot_to_exploring():
		return
	_play()
	var saved_party: Array = _party()
	_save_and_load.call(&"collect")
	var saved: Dictionary = _saved_records()
	var pools: PartyPools = _heroes.call(&"party_pools")
	assert_true(pools.spend_mana(_TOBIN, _SPENT_AFTER_SAVE, &"test"), "Tobin spends more after the save")
	assert_true(_party() != saved_party, "the party moved on after the save")
	_store.call(&"clear")
	_put_back(saved)
	if not await _load_through_pause():
		return
	_heroes.connect(&"party_ready", _on_party_ready)
	var states: Array[int] = [_state()]
	var tops: Array[StringName] = []
	# Act
	var reached: bool = await _run_until(&"exploring", states, tops)
	# Assert
	assert_true(reached, "the load ends in Exploring")
	assert_eq(states, [_LIVE, _NO_PARTY, _BUILDING, _LIVE] as Array[int],
			"Live, No party, Building, Live: drop_party ran before the build")
	var now: Array = _party()
	for slot: int in BearerId.HERO_SLOTS:
		assert_eq(now[slot], saved_party[slot], "slot %d equals the saved one" % (slot + 1))
	assert_eq(_ready_count, 1, "party_ready once")
	assert_eq(_faults(), [] as Array[String])


# ---- The failed load: a saved calling the data no longer has ----------------------------------

func test_a_load_naming_a_gone_calling_raises_the_failure_notice_never_exploring_and_no_party() -> void:
	# Arrange
	if not await _boot_to_exploring():
		return
	_save_and_load.call(&"collect")
	var writer: Object = _heroes.get("_writer")
	assert_true(writer != null, "Heroes and party kept its writer at stage 9")
	if writer == null:
		return
	assert_true(writer.call(&"set_field", _SAVED_IDS[_GONE_SLOT], _KIND, "calling", _GONE_CALLING),
			"the saved hero names a calling the data no longer has")
	if not await _load_through_pause():
		return
	var states: Array[int] = []
	var tops: Array[StringName] = []
	# Act
	var noticed: bool = await _run_until(&"notice", states, tops)
	for frame: int in _WATCH_AFTER_NOTICE:
		await frames(1)
		var top: StringName = _top().mode_id
		if tops[tops.size() - 1] != top:
			tops.append(top)
	# Assert
	assert_true(noticed, "a notice comes up within the guard")
	var top_state: TopState = _top()
	assert_eq(top_state.mode_id, &"notice", "the notice is still on top")
	assert_eq(top_state.notice_kind, &"failure", "Game flow's failure notice")
	assert_eq(top_state.message_key, &"party.build.unknown_calling", "the build's failure key")
	assert_false(tops.has(&"exploring"), "never Exploring: %s" % [tops])
	assert_eq(_state(), _NO_PARTY, "the party is in No party")
	var faults: Array[String] = _faults()
	assert_eq(faults.size(), 1, "one fault: the build refused the save: %s" % [faults])
	if faults.size() == 1:
		assert_true(faults[0].contains(String(_GONE_CALLING)), "the fault names the gone calling")
