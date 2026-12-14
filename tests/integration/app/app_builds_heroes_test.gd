## Heroes-and-party story 021: App builds Heroes and party at Boot stage 8 (the stat catalogue
## opens), registers every module's `<slug>_stats` rows once at stage 9, H&P's own first, and closes
## the catalogue; hands it to Movement as its `PartyStats` in place of `MovementStatValues`;
## registers `end_frame` in `f5_end_frame`; and wires `party_down` to Game flow, which defers its
## Defeat request (Game flow rule 11b). ADR-0005 Decision 9 and G13; ADR-0004; ADR-0006 Decision 3;
## ADR-0018 Key Interfaces. Booted headless in the run's throwaway `user://`.
##
## Heroes and party is read through `services.get(&"heroes")` and held as `Object` (the typed
## `Services` field read is a known leak trap, tests/README.md).
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
const _WALK: StringName = &"party_walk_speed"
## `party_walk_speed`'s shipped base, and the same with +30% (the story's figures).
const _WALK_BASE: float = 5.0
const _WALK_PLUS_30: float = 6.5
const _PLUS_30: float = 30.0
const _TOLERANCE: float = 0.000001
## A hang guard on the launch Loading's threaded loads, never a count.
const _LOADING_FRAMES: int = 900
## A test build's slices: a hang guard, never a count.
const _BUILD_SLICES: int = 16
## More than any hero's health, so one change puts each Down.
const _FELL: int = -100000
const _TITLE_REFUSED: String = "screen 'title' refused: mode unknown to Game flow ('title')"

var _app: App = null


func before_each() -> void:
	frame_limit = 2400


func after_each() -> void:
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# The shipped data and text in memory; without the Title row when `no_title`, so Boot goes straight
# to the launch Loading.
func _memory(no_title: bool) -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	if no_title:
		var modes: Dictionary = JSON.parse_string(memory.read_text(_MODES_FILE))
		var kept: Array = []
		for row: Dictionary in modes["rows"]:
			if row["mode_id"] != "title":
				kept.append(row)
		modes["rows"] = kept
		memory.put(_MODES_FILE, JSON.stringify(modes))
	return memory


func _boot(no_title: bool = false) -> Services:
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.data_source = _memory(no_title)
	_app = App.new()
	_app.setup(prefilled)
	scene_root.add_child(_app)
	return _app.services()


func _faults(services: Services) -> Array[String]:
	var out: Array[String] = []
	for entry: Array in (services.log_sink as RecordingLogSink).entries:
		if entry[0] == Log.Level.FAULT and entry[2] != _TITLE_REFUSED:
			out.append(entry[2] as String)
	return out


# Runs a first-party build of `heroes` to its end, one slice at a time; the last status.
func _build_party(heroes: Object, clocks: ClockView) -> int:
	var task: LoadingTask = heroes.call(&"build_task", false)
	task.begin()
	var status: int = LoadingTask.Status.WORKING
	for slice: int in _BUILD_SLICES:
		status = task.run_slice(clocks)
		if status == LoadingTask.Status.DONE or status == LoadingTask.Status.FAILED:
			break
	return status


func _plus_30_on_walk() -> Array[ModifierChange]:
	var change: ModifierChange = ModifierChange.new()
	change.bearer = BearerId.party()
	change.stat_name = _WALK
	change.kind = ModifierChange.Kind.PERCENT
	change.value = _PLUS_30
	change.source_system = &"test"
	change.source_item = &"plus_30"
	change.label = &"test.plus_30"
	var changes: Array[ModifierChange] = [change]
	return changes


# Runs frames until Exploring is on top or the guard runs out.
func _run_to_exploring(services: Services) -> bool:
	for frame: int in _LOADING_FRAMES:
		await frames(1)
		if services.game_flow.top().mode_id == &"exploring":
			return true
	return false


# ---- Criterion 1: built at stage 8, every stats file registered once, then closed -------------

func test_heroes_is_built_in_no_party_with_its_schema_loaded() -> void:
	var services: Services = _boot()
	var heroes: Object = services.get(&"heroes")

	assert_true(heroes is HeroesAndParty)
	assert_eq(heroes.call(&"party_state"), PartyStats.PartyState.NO_PARTY)
	var schema_listed: bool = false
	for schema: Schema in BootStages.shipped_schemas():
		schema_listed = schema_listed or schema is PartySchema
	assert_true(schema_listed, "PartySchema is registered with the catalog")
	assert_not_null(services.data.knobs(PartySchema.KNOBS_FILE_ID))
	assert_false(BootStages.NOT_YET_BUILT.has(&"heroes"))
	assert_eq(_faults(services), [] as Array[String])


func test_every_stats_file_is_registered_once_party_first_and_the_catalogue_is_closed() -> void:
	var services: Services = _boot()
	var heroes: Object = services.get(&"heroes")
	var ids: Array[StringName] = BootStages.stats_file_ids()
	var rows: int = 0
	for file_id: StringName in ids:
		rows += services.data.records(file_id).size()

	assert_eq(ids[0], PartySchema.STATS_FILE_ID, "Heroes and party's own rows first")
	assert_true(ids.has(MovementSchema.STATS_FILE_ID))
	assert_eq(ids.size(), 2, "the shipped data holds party_stats and movement_stats: %s" % [ids])
	assert_true(heroes.call(&"is_catalogue_closed"))
	assert_eq(heroes.call(&"catalogue_size"), rows, "each file's rows taken once")
	assert_eq(_faults(services), [] as Array[String], "no row refused as a repeat")


func test_a_register_stats_after_boot_is_refused_with_one_fault() -> void:
	var services: Services = _boot()
	var heroes: Object = services.get(&"heroes")
	var size_before: int = heroes.call(&"catalogue_size")
	var row: StatDef = StatDef.from_row({"name": "party_swim_speed", "bearer": "party",
			"base": "constant", "base_value": 2.0, "lowest": 0.0, "highest": 4.0,
			"step": "hundredths", "tier": 3, "owner": "movement"})
	var late: Array[StatDef] = [row]

	heroes.call(&"register_stats", late)

	assert_eq(heroes.call(&"catalogue_size"), size_before)
	assert_eq(_faults(services).size(), 1, str(_faults(services)))


# ---- Criterion 2: Movement's PartyStats is Heroes and party ------------------------------------

func test_movement_is_handed_heroes_as_its_party_stats_and_no_movement_stat_values() -> void:
	var services: Services = _boot()
	var heroes: Object = services.get(&"heroes")
	var stats: Object = services.movement.get(&"_stats")

	assert_true(is_same(stats, heroes))
	assert_false(stats is MovementStatValues)
	assert_almost_eq(services.movement.get(&"_walk_speed_base"), _WALK_BASE, _TOLERANCE,
			"walk_speed_base is the row's base")
	assert_almost_eq(stats.call(&"stat_value", BearerId.party(), _WALK), _WALK_BASE, _TOLERANCE)


func test_with_a_party_a_plus_30_percent_on_the_walk_speed_reads_6_5_in_movement() -> void:
	var services: Services = _boot()
	var heroes: Object = services.get(&"heroes")
	var built: int = _build_party(heroes, services.clock_view)
	var answer: ChangeAnswer = ChangeAnswer.new()

	var accepted: bool = heroes.call(&"apply", _plus_30_on_walk(), answer)

	assert_eq(built, LoadingTask.Status.DONE)
	assert_true(accepted, String(answer.reason))
	var stats: Object = services.movement.get(&"_stats")
	assert_almost_eq(stats.call(&"stat_value", BearerId.party(), _WALK), _WALK_PLUS_30, _TOLERANCE)
	assert_eq(_faults(services), [] as Array[String])


# ---- Criterion 3: end_frame in f5_end_frame; party_down wired to Game flow --------------------

func test_end_frame_is_the_f5_end_frame_step_after_the_stage_steps_and_before_presenting() -> void:
	var services: Services = _boot()
	var labels: PackedStringArray = services.frame_loop.step_labels()

	var end_at: int = labels.find("HeroesAndParty.end_frame")
	assert_ge(end_at, 0, str(labels))
	assert_eq(labels.count("HeroesAndParty.end_frame"), 1)
	assert_true(labels.find("PartyViewKeeper.step_view") < end_at, "after f4_stage")
	assert_true(end_at < labels.find("Movement.present_sounds"), "before f6_present")


func test_party_down_is_wired_to_game_flow_and_off_the_not_yet_wired_list() -> void:
	var services: Services = _boot()
	var heroes: Object = services.get(&"heroes")
	var args: Array = services.wiring.wired_with(&"wire_game_flow")

	assert_eq(args.size(), 4)
	if args.size() == 4:
		assert_true(is_same(args[3], heroes), "wire_game_flow handed Heroes and party")
	var handlers: Array[String] = []
	for connection: Dictionary in Signal(heroes, &"party_down").get_connections():
		var callable: Callable = connection["callable"]
		handlers.append(callable.get_method())
		assert_true(is_same(callable.get_object(), services.game_flow))
	assert_eq(handlers, ["_on_party_down"] as Array[String])
	assert_false(WiringCatalogue.NOT_YET_WIRED.has([&"party_down", "Game flow"]))


# ---- Criterion 4: party down at F5 defers Defeat, entered at the next F0 -----------------------

func test_a_party_driven_down_enters_defeat_at_the_f0_after_the_f5_that_counted_it() -> void:
	var services: Services = _boot(true)
	var reached: bool = await _run_to_exploring(services)
	var heroes: Object = services.get(&"heroes")
	if heroes.call(&"party_state") != PartyStats.PartyState.LIVE:
		assert_eq(_build_party(heroes, services.clock_view), LoadingTask.Status.DONE)
	var pools: PartyPools = heroes.call(&"party_pools")
	var answer: PoolAnswer = PoolAnswer.new()
	for slot: int in BearerId.HERO_SLOTS:
		pools.change_health(slot, _FELL, &"test", answer)

	await frames(1)
	var down_after_f5: bool = heroes.call(&"is_party_down")
	var top_then: StringName = services.game_flow.top().mode_id
	await frames(1)

	assert_true(reached, "Exploring within the guard")
	assert_true(down_after_f5, "party_down announced at that frame's end_frame")
	assert_eq(top_then, &"exploring", "the Defeat request waits for the next F0")
	assert_eq(services.game_flow.top().mode_id, &"defeat")
	assert_eq(_faults(services), [] as Array[String])


# ---- Criterion 5: teardown leaves no PartyStats connection ------------------------------------

func test_after_teardown_party_down_keeps_no_connection() -> void:
	var services: Services = _boot()
	var heroes: Object = services.get(&"heroes")

	_app.teardown_modules()

	assert_eq(Signal(heroes, &"party_down").get_connections().size(), 0)
	for name: StringName in [&"party_ready", &"hero_down", &"health_changed", &"stat_changed"]:
		assert_eq(Signal(heroes, name).get_connections().size(), 0, String(name))
