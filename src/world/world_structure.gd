## System 3, World structure (ADR-0008 Decision 1, Key Interfaces `WorldStructure`): the `PlaceRoot`
## node under `WorldViewport`, and its loader. It holds one `Place` (with `Sun`, `Cells`, `Parts`)
## at a time and swaps it; it never changes the scene. Cell and part collision are server bodies,
## regions are server regions, all in the `LoadedPlace` ledger (Decision 6). Its two Loading tasks
## are made by `load_place_task` and `leave_place_task`, and handed to Save and load as the
## `PlaceTasks` adapter `place_tasks()` (a `WorldPlaceTasks`).
##
## The store (ADR-0003; ADR-0008 Decisions 4, 8, 9): World structure registers kind `world` (field
## `place`, kept) and writes `game/world.place` at each load's `DONE`; tells the store each cell
## loaded at `DONE` and each cell unloaded when a played place is freed, after the collect and
## `area_left`. An unplayed place, a retry and teardown reach no store call. Every other record's
## `place` is its owner's to move.
##
## Not thread-safe: main thread only (every server call, ADR-0008 Guidelines).
##
## Usage:
## [codeblock]
## world.setup(catalog, files, space, nav_maps, cells, ledger, registry.registrar(), world_state,
##         save_and_load, flow, asker, deferrer, tuning, figures, party_view, effects, logger,
##         sun_maker)                                                     # Boot stage 10 (e)
## world.register_fields(world_state)
## parent.add_child(world)
## save_and_load.bind_places(world.place_tasks())
## # App's wiring hands Game flow's level_changed to world._on_level_changed (an R row)
## flow.request_loading([], [world.load_place_task(&"gate_court")],
##         &"exploring", asker)
## world.teardown()                                                      # App, reverse Boot order
## [/codeblock]
class_name WorldStructure
extends Node3D

## How `free_held` frees: `SILENT` announces nothing (an unplayed place, a retry, teardown);
## `TOLD` announces `cell_unloaded` per cell of a place whose load reached `DONE`.
enum FreeMode { SILENT, TOLD }

## F0, `LeavePlaceTask` slice 1, played places only. Listeners: (none) today; Creature population
## 47 later.
signal place_change_began(from_place: StringName, to_place: StringName)
## F0, `LeavePlaceTask` slice 2, played places only. D: Hits 29, Conditions 27, Behaviour 40,
## Roster; R: Sound, Figures, HUD, Combat presentation. No answer announces anything (Decision 8).
signal area_left(place_name: StringName)
## F0, `LoadPlaceTask`'s last slice (`DONE`), per cell. Listeners: (none) today.
signal cell_loaded(place_name: StringName, cell_id: String)
## F0, `LeavePlaceTask` slice 2, per cell, after the free; played places only. Listeners: (none)
## today.
signal cell_unloaded(place_name: StringName, cell_id: String)
## F0, `LoadPlaceTask`'s last slice (`DONE`), after `cell_loaded`. D: the parts' owner 14; R: the
## render bridge.
signal place_loaded(place_name: StringName)

## The node's name in the tree (ADR-0008 Decision 1: `WorldViewport` / `PlaceRoot`), set by `setup`.
const NODE_NAME: StringName = &"PlaceRoot"
## The log tag of every line World structure writes.
const LOG_TAG: StringName = &"world"
## The `sys` text key Movement's `place_at` fails with when `arrival` is false (ADR-0008 Decision 4;
## the failure itself is Movement's).
const KEY_ARRIVAL_UNKNOWN: StringName = &"sys.loading.arrival_unknown"
## World structure's game-wide record: where the party is (ADR-0008 Decision 9).
const WORLD_RECORD: String = "game/world"
## The kind of `WORLD_RECORD`, registered by `register_fields`.
const WORLD_KIND: StringName = &"world"
## The kept `StringName` field of `WORLD_RECORD` naming the place of the last load's `DONE`.
const PLACE_FIELD: String = "place"

var _catalog: PlaceCatalog
var _files: PlaceFiles
var _space: RID
var _nav_maps: NavMaps
var _cells: CellStates
var _ledger: LoadedPlace
var _parts: PartRegistrar
var _store: WorldState
var _collect_step: CollectStep
var _place_writer: FieldWriter = null
var _place_tasks: WorldPlaceTasks = null
var _modes: ModeRequests
var _asker: ModeAsker
var _deferrer: Deferrer
var _tuning: WorldTuning
var _logger: Log
var _sun_maker: Callable
var _torn_down: bool = false
# Decision 10: closing began, so a pending crossing is dropped (recorded by `_on_closing_began`).
var _closing: bool = false
# Decision 7's stray list: path to how many requests of it an abandoned task left in flight.
var _strays: Dictionary[String, int] = {}
# Reused by `poll_strays`.
var _stray_progress: Array[float] = [0.0]


## Before `add_child`; names the node `PlaceRoot`, stores references only (ADR-0005) and adds the three standing nodes
## (`figures`, `party_view`, `effects`, built and not in the tree) under `PlaceRoot`. `space` is
## the world space (`WorldViewport.find_world_3d().space`); `ledger` comes from Boot stage 7;
## `parts` is the `MoverRegistry`'s `registrar()`. `store` is the one `WorldState` (stage 7) and
## `collect_step` is Save and load (stage 10 (a)); both are soft: with a null `store` no store
## call is made and `load_place_task(&"")` names no place; with a null `collect_step` a played
## place is left with no collect. Makes the `place_tasks()` adapter. `modes`, `asker` and `deferrer` are kept for
## the crossings in play (Decision 10, not built yet). `sun_maker`, `func() -> DirectionalLight3D`,
## makes each `Place`'s `Sun`: the render code is the one maker of a `DirectionalLight3D`
## (`tools/ci/render_check.sh`), so it is handed in; with none a `Place` has no `Sun`.
func setup(catalog: PlaceCatalog, files: PlaceFiles, space: RID, nav_maps: NavMaps,
		cells: CellStates, ledger: LoadedPlace, parts: PartRegistrar, store: WorldState,
		collect_step: CollectStep, modes: ModeRequests, asker: ModeAsker, deferrer: Deferrer, tuning: WorldTuning,
		figures: Node3D, party_view: Node3D, effects: Node3D, logger: Log,
		sun_maker: Callable = Callable()) -> void:
	_catalog = catalog
	_files = files
	_space = space
	_nav_maps = nav_maps
	_cells = cells
	_ledger = ledger
	_parts = parts
	_store = store
	_collect_step = collect_step
	_modes = modes
	_asker = asker
	_deferrer = deferrer
	_tuning = tuning
	_logger = logger if logger != null else NullLog.new()
	_sun_maker = sun_maker
	_place_tasks = WorldPlaceTasks.new(leave_place_task, load_place_task)
	name = NODE_NAME
	for node: Node3D in [figures, party_view, effects]:
		if node != null:
			add_child(node)


## Registers kind `world` (field `place`: `StringName`, kept; ADR-0008 Decision 9) in `store` and
## keeps the `FieldWriter`, World structure's only way to write `game/world.place`. App calls it
## right after `setup`, before `add_child`, at stage 10 (e). A second call logs one fault and keeps
## the first writer; a refused registration (the kind already registered elsewhere) leaves no
## writer, and the store has logged its fault.
##
## Usage:
## [codeblock]
## world.setup(...)
## world.register_fields(world_state)
## [/codeblock]
func register_fields(store: WorldState) -> void:
	if _place_writer != null:
		_logger.fault(LOG_TAG, "register_fields called again; the first writer is kept")
		return
	if store == null:
		_logger.fault(LOG_TAG, "register_fields was handed no store")
		return
	_place_writer = store.register(WORLD_KIND, PLACE_FIELD, StateClass.KEPT, TYPE_STRING_NAME)


## The `PlaceTasks` adapter made once in `setup` (null before it), for
## `SaveAndLoad.bind_places`, Title's owner and App's launch. It holds only Callables of this
## node's `leave_place_task` and `load_place_task`.
##
## Usage:
## [codeblock]
## save_and_load.bind_places(world.place_tasks())   # App, stage 10 (e)
## [/codeblock]
func place_tasks() -> PlaceTasks:
	return _place_tasks


## A new `LoadPlaceTask` (`&"load_place"`) for `place_name`, for a Loading's `tasks`. `&""` is the
## place the store's `game/world.place` names, read at the task's every `begin()`; when the store
## names none the task fails `sys.loading.place_unknown`.
func load_place_task(place_name: StringName) -> LoadingTask:
	return LoadPlaceTask.new(self, place_name)


## A new `LeavePlaceTask` (`&"leave_place"`) leaving the held place for `to_place`, for a
## Loading's `leave_tasks`; `DONE` at once when no place is held. `&""` when the destination is
## not known (a load).
func leave_place_task(to_place: StringName) -> LoadingTask:
	return LeavePlaceTask.new(self, to_place)


## The held place's name; `&""` when none is held.
func held_place_name() -> StringName:
	return _ledger.place_name if _ledger != null else &""


## The held place's arrival placement `arrival_id` (ADR-0008 Decision 4, ADR-0001
## `Placement.arrival`): clears `out`, then, when a place is held, its load is `DONE` and its
## manifest has a placement of that id with `arrival` true, appends that placement's transform
## and returns true. Otherwise false with `out` left empty: an unknown id, a placement that is not
## an arrival, no place held, or a load not yet `DONE` (lead ruling 2026-12-14; `place_at` runs
## after `LoadPlaceTask`). Reads the manifest only; allocates nothing beyond `out`.
##
## Usage (Movement's `place_at`, at its `begin()`):
## [codeblock]
## var at: Array[Transform3D] = []
## if not world.arrival("gate_court/arrival/road", at):
##     _fail_key = WorldStructure.KEY_ARRIVAL_UNKNOWN
## else:
##     stand_party(at[0])
## [/codeblock]
func arrival(arrival_id: String, out: Array[Transform3D]) -> bool:
	out.clear()
	if _ledger == null or not _ledger.done:
		return false
	var manifest: PlaceManifest = _ledger.held_manifest()
	if manifest == null:
		return false
	for placement: PlacementInfo in manifest.placements:
		if placement != null and placement.arrival and placement.id == arrival_id:
			out.append(placement.transform)
			return true
	return false


## The ledger's live RIDs: bodies, regions and scratch spaces (for tests; Guideline 12).
func live_rid_count() -> int:
	return _ledger.rid_count() if _ledger != null else 0


## Frees the held place, if any (Decision 6): every cell `NOT_LOADED`, every body then its shape,
## every region, parts out through `PartRegistrar.remove_part`, scratch spaces, `Place` removed
## and `free()`d, the record cleared, the class maps' regions forgotten. With `TOLD`, and only for a
## place whose load reached `DONE`, then per cell tells the store `cell_unloaded` (the last cell
## unloads the place, ADR-0003 Decision 3) and announces `cell_unloaded`. `SILENT` makes no store
## call (Guideline 10). Never queries.
func free_held(mode: FreeMode) -> void:
	if _ledger == null:
		return
	var place_name: StringName = _ledger.place_name
	var told: bool = mode == FreeMode.TOLD and _ledger.done
	var cell_ids: PackedStringArray = PackedStringArray()
	var manifest: PlaceManifest = _ledger.held_manifest()
	if manifest != null:
		for cell: PlaceCell in manifest.cells:
			cell_ids.append(cell.cell_id)
	_ledger.free_all(_cells, _parts)
	if _nav_maps != null:
		_nav_maps.clear_regions()
	if told:
		for cell_id: String in cell_ids:
			if _store != null:
				_store.cell_unloaded(place_name, cell_id)
			cell_unloaded.emit(place_name, cell_id)


## True when the held place was played: the level in force became Running with it held and its
## load `DONE` (Decision 4). False when none is held.
func held_played() -> bool:
	return _ledger != null and _ledger.played


## `LeavePlaceTask` slice 2, in one call with no query between (Decision 8; Guideline 9): the
## collect step's `collect()` first, then `area_left` for the held place, then `free_held(TOLD)`
## (every RID freed, then per cell the store's `cell_unloaded` and the announcement).
func leave_held() -> void:
	var place_name: StringName = held_place_name()
	if _collect_step != null:
		_collect_step.collect()
	area_left.emit(place_name)
	free_held(FreeMode.TOLD)


## Frees everything World structure holds (Decision 6): the held place silently (every body, then
## its shape, every region, the parts, any scratch space, `Place` freed), then the class maps, then
## polls each stray once and takes the finished (one still in flight is left: at exit it leaves only
## an engine warning, P6); last, drops every connection App made to its handlers (Game flow's
## `level_changed`, `top_changed` and `closing_began`) and every connection App made from its own
## signals (wiring 19, `place_loaded` to the render bridge), since a torn-down World structure
## announces nothing again (world story 013). Announces nothing; leaves `live_rid_count()` at 0 (Guideline 12). Safe twice:
## the second call does nothing. App calls it in reverse Boot order after the last frame;
## `_exit_tree` is the net (ADR-0005). A freed map leaves `NavigationServer3D.get_maps()` at the
## server's next sync.
##
## Usage:
## [codeblock]
## world.teardown()          # App's close_if_asked, reverse Boot order
## world.teardown()          # does nothing
## [/codeblock]
func teardown() -> void:
	if _torn_down:
		return
	_torn_down = true
	free_held(FreeMode.SILENT)
	if _nav_maps != null:
		_nav_maps.teardown()
	poll_strays()
	for incoming: Dictionary in get_incoming_connections():
		var heard: Signal = incoming["signal"]
		heard.disconnect(incoming["callable"])
	for announced: Signal in [place_change_began, area_left, cell_loaded, cell_unloaded, place_loaded]:
		for outgoing: Dictionary in announced.get_connections():
			announced.disconnect(outgoing["callable"])


## Requests an abandoned task left in flight and not yet taken (Decision 7; for tests and logs).
func stray_count() -> int:
	var count: int = 0
	for path: String in _strays:
		count += _strays[path]
	return count


## Game flow's `level_changed` (R): records the played flag when the level in force becomes
## Running with a place held whose load is `DONE` (Decision 4). Only records.
func _on_level_changed(level: ClockView.Level) -> void:
	if level == ClockView.Level.RUNNING and _ledger != null and _ledger.done:
		_ledger.played = true


## Game flow's `top_changed` (D; Decision 10): a displaced crossing is asked again by a deferred
## call the next time the top shows its own Crossing. Crossings are not built yet (Decision 10's
## story), so no crossing is ever pending and the answer defers nothing. Wired now because the
## catalogue lists the row and the wire check compares every row (world story 013).
func _on_top_changed(_top: TopState) -> void:
	pass


## Game flow's `closing_began` (R; Decision 10): records that closing began, so a pending crossing
## is dropped. Only records.
func _on_closing_began() -> void:
	_closing = true


## True once `closing_began` was heard (Decision 10; for tests until crossings read it).
func closing_heard() -> bool:
	return _closing


func _exit_tree() -> void:
	teardown()


# For the place tasks only (Decision 6 lets them hold World structure) -------------------------

## The catalog of manifests.
func place_catalog() -> PlaceCatalog:
	return _catalog


## Where the loader gets baked files.
func place_files() -> PlaceFiles:
	return _files


## The world space bodies move into.
func world_space() -> RID:
	return _space


## The class maps.
func class_maps() -> NavMaps:
	return _nav_maps


## The cell states World structure writes.
func cell_states() -> CellStates:
	return _cells


## The ledger.
func ledger() -> LoadedPlace:
	return _ledger


## Where parts are entered.
func part_registrar() -> PartRegistrar:
	return _parts


## The knobs.
func tuning() -> WorldTuning:
	return _tuning


## The log.
func log_to() -> Log:
	return _logger


## Adds one request of `path`, left in flight by an abandoned task, to the stray list (Decision 7:
## there is no cancel). Polled by `poll_strays` until it is finished, then taken exactly once.
##
## Usage:
## [codeblock]
## if files.status(path, progress) == PlaceFiles.Status.IN_FLIGHT:
##     world.add_stray(path)          # LoadPlaceTask.abandon()
## [/codeblock]
func add_stray(path: String) -> void:
	_strays[path] = _strays.get(path, 0) + 1


## Polls each stray path once; one no longer in flight has every stray request of it taken and
## leaves the list. Called in every `LoadPlaceTask.begin()` and slice and at teardown. Allocates
## nothing when the list is empty.
func poll_strays() -> void:
	if _strays.is_empty() or _files == null:
		return
	for path: String in _strays.keys():
		if _files.status(path, _stray_progress) == PlaceFiles.Status.IN_FLIGHT:
			continue
		for i: int in _strays[path]:
			_files.take(path)
		_strays.erase(path)


## A new `Sun` for a `Place` from the handed `sun_maker`; null when none was handed or it made
## nothing (the render bridge then faults on `place_loaded`: a place holds one sun).
func make_sun() -> DirectionalLight3D:
	if not _sun_maker.is_valid():
		_logger.warn(LOG_TAG, "make_sun: no sun maker handed; the Place has no Sun")
		return null
	return _sun_maker.call() as DirectionalLight3D


## Puts the held `Place` node under `PlaceRoot` (the last step of a load: nothing is drawn until
## every cell is in).
func put_place_in_tree(place: Node3D) -> void:
	if place != null and place.get_parent() == null:
		add_child(place)


## `LeavePlaceTask` slice 1 of a played place: announces `place_change_began(from, to)`.
func announce_change_began(from_place: StringName, to_place: StringName) -> void:
	place_change_began.emit(from_place, to_place)


## `LoadPlaceTask`'s `DONE` (Decision 4 step 4; Guideline 10: the store hears of a cell only
## here): per cell of `manifest`, in its order, tells the store `cell_loaded` (a cell already
## counted is a no-op there) and announces `cell_loaded`; then writes `game/world.place` through
## World structure's writer; then announces `place_loaded(place_name)`. With a store and no writer
## (`register_fields` not called) the write is skipped with one fault.
func announce_loaded(place_name: StringName, manifest: PlaceManifest) -> void:
	for cell: PlaceCell in manifest.cells:
		if _store != null:
			_store.cell_loaded(place_name, cell.cell_id)
		cell_loaded.emit(place_name, cell.cell_id)
	if _store != null:
		if _place_writer == null:
			_logger.fault(LOG_TAG, "game/world.place not written: register_fields was not called")
		else:
			_place_writer.set_field(WORLD_RECORD, WORLD_KIND, PLACE_FIELD, place_name)
	place_loaded.emit(place_name)


## The place the store's `game/world.place` names; `&""` with no store or no such record.
func stored_place() -> StringName:
	if _store == null:
		return &""
	var value: Variant = _store.get_field(WORLD_RECORD, PLACE_FIELD, &"")
	return value if value is StringName else &""
