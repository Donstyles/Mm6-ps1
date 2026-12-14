## Heroes-and-party story 022, AC-33 (GDD rule 20 and 21, ruling R69; Game flow rule 11b; ADR-0005
## Decision 5; ADR-0008 Decision 4's combat-room "Try again"). The combat room booted headless in the
## run's throwaway `user://`, the Title row taken out so Boot goes straight to the launch Loading
## (story 013's whole-game form). The launch made the first party; the party is then marked by a
## test modifier on each hero and slot 4 at 10 of 66 mana, and put Down, so Game flow's stand-in
## Defeat comes up. "Try again" from Defeat's Menu re-runs the launch list Game flow was given: the
## party goes Live, No party, Building, Live; every hero Standing with full pools and no test
## modifier; `party_ready` once; no `hero_raised`; `restore_party` never called (nothing raises a
## Down hero, and no source file of App or Game flow names it). Twice in a row gives the same party.
##
## Heroes and party is read through `services.get(&"heroes")` and held as `Object` (the typed
## `Services` field read is a known leak trap, tests/README.md). The threaded loads finish on engine
## frames: the frame counts here are hang guards, never counts.
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
const _TITLE_REFUSED: String = "screen 'title' refused: mode unknown to Game flow ('title')"
## A hang guard on a Loading or on Defeat's Watching hold, never a count.
const _GUARD_FRAMES: int = 900
## The first party's pools (GDD rule 22; AC-33).
const _FIRST_HEALTH: Array[int] = [108, 92, 63, 36]
const _FIRST_MANA: Array[int] = [0, 0, 0, 66]
## Slot 4 (code slot 3) is left with 10 of its 66 mana.
const _TOBIN: int = 3
const _TOBIN_SPENT: int = 56
const _TOBIN_LEFT: int = 10
## More than any hero's health, so one change puts each Down.
const _FELL: int = -100000
const _LIVE: int = PartyStats.PartyState.LIVE
const _NO_PARTY: int = PartyStats.PartyState.NO_PARTY
const _BUILDING: int = PartyStats.PartyState.BUILDING
## The source folders of the two owners that run "Try again".
const _CALLER_DIRS: Array[String] = ["res://src/app", "res://src/flow"]

var _app: App = null
var _heroes: Object = null
var _ready_count: int = 0
var _raised_count: int = 0


func before_each() -> void:
	frame_limit = 4800


func after_each() -> void:
	if _heroes != null:
		for name: StringName in [&"party_ready", &"hero_raised"]:
			var announced: Signal = Signal(_heroes, name)
			for connection: Dictionary in announced.get_connections():
				if is_same((connection["callable"] as Callable).get_object(), self):
					announced.disconnect(connection["callable"])
	_heroes = null
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


func _on_party_ready() -> void:
	_ready_count += 1


func _on_hero_raised(_slot: int, _reason: StringName) -> void:
	_raised_count += 1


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


func _boot() -> Services:
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.data_source = _memory()
	_app = App.new()
	_app.setup(prefilled)
	scene_root.add_child(_app)
	var services: Services = _app.services()
	_heroes = services.get(&"heroes")
	return services


func _faults(services: Services) -> Array[String]:
	var out: Array[String] = []
	for entry: Array in (services.log_sink as RecordingLogSink).entries:
		if entry[0] == Log.Level.FAULT and entry[2] != _TITLE_REFUSED:
			out.append(entry[2] as String)
	return out


# Runs frames until Exploring is on top or the guard runs out. Each frame's party state is appended
# to `states` when it differs from the last one there.
func _run_to_exploring(services: Services, states: Array[int]) -> bool:
	for frame: int in _GUARD_FRAMES:
		await frames(1)
		var state: int = _heroes.call(&"party_state")
		if states.is_empty() or states[states.size() - 1] != state:
			states.append(state)
		if services.game_flow.top().mode_id == &"exploring":
			return true
	return false


# Runs frames until Defeat is on top in its Menu phase (where its choices are offered) or the guard
# runs out.
func _run_to_defeat_menu(services: Services) -> bool:
	for frame: int in _GUARD_FRAMES:
		await frames(1)
		var top: TopState = services.game_flow.top()
		if top.mode_id == &"defeat" and top.phase == &"menu":
			return true
	return false


# A flat +5 Brawn on each hero, the test's own source.
func _test_modifiers() -> Array[ModifierChange]:
	var changes: Array[ModifierChange] = []
	for slot: int in BearerId.HERO_SLOTS:
		var change: ModifierChange = ModifierChange.new()
		change.op = ModifierChange.Op.ADD
		change.bearer = BearerId.hero(slot)
		change.stat_name = &"brawn"
		change.kind = ModifierChange.Kind.FLAT
		change.value = 5.0
		change.source_system = &"test"
		change.source_item = &"ring"
		change.label = &"party.test.ring"
		changes.append(change)
	return changes


# The story's marks: a test modifier on each hero, slot 4 at 10 of 66 mana, then every hero Down.
func _mark_and_fell() -> void:
	var answer: ChangeAnswer = ChangeAnswer.new()
	_heroes.call(&"apply", _test_modifiers(), answer)
	assert_true(answer.accepted, "the test modifiers are put on: %s" % answer.reason)
	var pools: PartyPools = _heroes.call(&"party_pools")
	assert_true(pools.spend_mana(_TOBIN, _TOBIN_SPENT, &"test"))
	assert_eq(_heroes.call(&"mana_of", _TOBIN), _TOBIN_LEFT, "slot 4 at 10 of 66")
	var pool: PoolAnswer = PoolAnswer.new()
	for slot: int in BearerId.HERO_SLOTS:
		pools.change_health(slot, _FELL, &"test", pool)


# Booted, launched, marked, felled and in Defeat's Menu; the party-state record starts at Live.
func _to_defeat_menu(services: Services) -> bool:
	var launched: Array[int] = []
	var reached: bool = await _run_to_exploring(services, launched)
	assert_true(reached, "the launch reaches Exploring")
	_mark_and_fell()
	var in_menu: bool = await _run_to_defeat_menu(services)
	assert_true(in_menu, "Defeat's Menu within the guard")
	return reached and in_menu


func _pools_and_modifiers() -> Array:
	var health: Array[int] = []
	var mana: Array[int] = []
	var modifiers: Array[int] = []
	for slot: int in BearerId.HERO_SLOTS:
		health.append(_heroes.call(&"health_of", slot))
		mana.append(_heroes.call(&"mana_of", slot))
		modifiers.append(_heroes.call(&"modifier_count", BearerId.hero(slot)))
	return [health, mana, modifiers]


# Each `.gd` file under `dir` (recursive) whose text names `restore_party`.
func _files_naming_restore_party(dir: String) -> Array[String]:
	var found: Array[String] = []
	for file: String in DirAccess.get_files_at(dir):
		if file.ends_with(".gd") and FileAccess.get_file_as_string(dir.path_join(file)).contains("restore_party"):
			found.append(dir.path_join(file))
	for sub: String in DirAccess.get_directories_at(dir):
		found.append_array(_files_naming_restore_party(dir.path_join(sub)))
	return found


# ---- AC-33: "Try again" drops the party and builds the first party again ----------------------

func test_try_again_goes_live_no_party_building_live_and_gives_the_first_party_with_full_pools() -> void:
	# Arrange
	var services: Services = _boot()
	var ready: bool = await _to_defeat_menu(services)
	if not ready:
		return
	_heroes.connect(&"party_ready", _on_party_ready)
	_heroes.connect(&"hero_raised", _on_hero_raised)
	var states: Array[int] = [_heroes.call(&"party_state")]
	# Act
	var answer: RequestAnswer = services.game_flow.mode_choices().choose(&"defeat", &"try_again")
	var reached: bool = await _run_to_exploring(services, states)
	# Assert
	assert_eq(answer.answer, RequestAnswer.Answer.YES)
	assert_true(reached, "Loading ends in Exploring")
	assert_eq(states, [_LIVE, _NO_PARTY, _BUILDING, _LIVE] as Array[int], "Live, No party, Building, Live")
	var now: Array = _pools_and_modifiers()
	assert_eq(now[0], _FIRST_HEALTH, "health 108, 92, 63, 36: every hero Standing")
	assert_eq(now[1], _FIRST_MANA, "mana 0, 0, 0, 66")
	assert_eq(now[2], [0, 0, 0, 0] as Array[int], "no test modifier remains")
	assert_eq(_ready_count, 1, "party_ready once")
	assert_eq(_raised_count, 0, "no hero_raised: nobody is raised, the party is built again")
	assert_false(_heroes.call(&"is_party_down"), "the party-down mark is Up")
	assert_eq(_faults(services), [] as Array[String])


func test_try_again_twice_in_a_row_gives_the_same_party_both_times() -> void:
	# Arrange: one Try again, then marked and felled again
	var services: Services = _boot()
	var ready: bool = await _to_defeat_menu(services)
	if not ready:
		return
	services.game_flow.mode_choices().choose(&"defeat", &"try_again")
	var states: Array[int] = []
	assert_true(await _run_to_exploring(services, states), "the first Try again reaches Exploring")
	var first: Array = _pools_and_modifiers()
	var edge: int = _heroes.call(&"edge_of", 0, &"brawn")
	_mark_and_fell()
	assert_true(await _run_to_defeat_menu(services), "Defeat's Menu again")
	_heroes.connect(&"party_ready", _on_party_ready)
	# Act
	services.game_flow.mode_choices().choose(&"defeat", &"try_again")
	var reached: bool = await _run_to_exploring(services, states)
	# Assert
	assert_true(reached, "the second Try again reaches Exploring")
	assert_eq(_pools_and_modifiers(), first)
	assert_eq(_heroes.call(&"edge_of", 0, &"brawn"), edge, "the same final Brawn: no modifier carried over")
	assert_eq(_ready_count, 1, "party_ready once for the second Try again")
	assert_eq(_faults(services), [] as Array[String])


func test_no_source_file_of_app_or_game_flow_names_restore_party() -> void:
	# Arrange
	var found: Array[String] = []
	# Act
	for dir: String in _CALLER_DIRS:
		found.append_array(_files_naming_restore_party(dir))
	# Assert
	assert_eq(found, [] as Array[String], "Try again builds; it never calls restore_party (R69)")
