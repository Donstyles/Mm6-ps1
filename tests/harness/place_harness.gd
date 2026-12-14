## The place harness (ADR-0008 Decision 12): under the test's `scene_root`, a `SubViewport` with its
## own `World3D` and in it a set-up `WorldStructure`, with a `PlaceCatalog` given the test place by
## `add_manifest`, `MemoryPlaceFiles`, `NavMaps`, `CellStates`, the `LoadedPlace` ledger, a real
## `MoverRegistry` (its `registrar()` handed to World structure), `PhysicsWorldQuery` over the
## ledger's ground view, and the real `GameFlow` in a `FrameLoop` not driven by the engine.
##
## `step(n)` runs, per frame, `run_frames(1, 1.0 / 60.0)` then awaits one physics tick: hand-stepped
## frames never sync navigation and one engine tick does (P5). Game flow's `level_changed` is
## connected to World structure's handler, as App's wiring will (story 013).
##
## The store (story 014, ADR-0003): a real `WorldState` and a `RecordingCollectStep` sharing
## `journal` with the test, handed to `setup`; `register_fields(store)` is called after `setup` and
## before `add_child`, as App does at stage 10 (e).
##
## Usage:
## [codeblock]
## var harness: PlaceHarness = PlaceHarness.new(scene_root, TestPlaceMaker.make())
## harness.launch([harness.world().load_place_task(&"test_place")], &"exploring")
## await harness.step(1)                       # a coroutine: always awaited
## harness.cells().state_at(point)
## harness.teardown()                          # in after_each
## [/codeblock]
class_name PlaceHarness
extends RefCounted

## One frame's length, in seconds.
const FRAME_TIME: float = 1.0 / 60.0
## The registry's grid side, in metres (the shipped knob's value).
const REGISTRY_GRID: float = 4.0
## Deferred calls the harness's `Deferrer` holds at most.
const DEFERRED_MAX: int = 1000

## Frames stepped so far.
var frames: int = 0
## The log sink every service writes to.
var sink: RecordingLogSink
var logger: Log
var flow: GameFlow
var loop: FrameLoop
var deferrer: Deferrer
var view: ClockView
var catalog: PlaceCatalog
var files: MemoryPlaceFiles
## The `PlaceFiles` World structure loads through: `files`, or the one handed to `_init`.
var place_files: PlaceFiles
var nav_maps: NavMaps
var ledger: LoadedPlace
var registry: MoverRegistry
var query: PhysicsWorldQuery
var viewport: SubViewport
var world_3d: World3D
var tuning: WorldTuning
var place: TestPlace
var asker: ModeAsker = ModeAsker.new(&"harness")
## The real store World structure tells (story 014).
var store: WorldState
## The collect step World structure is set up with; it appends `&"collect"` to `journal`.
var collect_step: RecordingCollectStep
## Shared with the collect step: a test may append its own entries to check order.
var journal: Array[StringName] = []
## Standing nodes handed to `setup`.
var figures: Node3D
var party_view: Node3D
var effects: Node3D

var _scene_root: Node
var _world: WorldStructure
var _cells: CellStates
var _load_task: LoadPlaceTask
var _torn_down: bool = false


## Builds everything under `scene_root` for `test_place`; `steps_per_slice` is
## `load_steps_per_slice` (1 to start, as shipped). `given_files` (a `ThreadedPlaceFiles`, story
## 012) replaces `files` as World structure's; `given_catalog` (one read by `load_all`) replaces the
## catalog given the test place by `add_manifest`.
func _init(scene_root: Node, test_place: TestPlace, steps_per_slice: int = 1,
		given_files: PlaceFiles = null, given_catalog: PlaceCatalog = null) -> void:
	_scene_root = scene_root
	place = test_place
	sink = RecordingLogSink.new()
	logger = Log.new(sink)
	view = ClockView.new()
	deferrer = Deferrer.new(DEFERRED_MAX, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"boot"), FlowFactory.row(&"exploring"),
			FlowFactory.row(&"notice"),
			FlowFactory.row(&"loading", {"entered_from": [&"boot", &"exploring"] as Array[StringName]})]
	flow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), deferrer, logger)
	loop = FrameLoop.new()
	loop.setup(deferrer, flow.clock_source(), view, logger, false)
	loop.add_step(&"f0_modes", flow.apply_pending)
	loop.add_step(&"f0_modes", flow.step_loading)

	if given_catalog != null:
		catalog = given_catalog
	else:
		catalog = PlaceCatalog.new(place.nav_classes, logger)
		catalog.add_manifest(place.manifest, ValidationReport.new(), place.place_name)
	files = place.files()
	place_files = given_files if given_files != null else files
	nav_maps = NavMaps.new(place.nav_classes, place.nav_cell_size, place.nav_cell_height)
	_cells = CellStates.new(place.cell_size, nav_maps.class_count())
	ledger = LoadedPlace.new()
	registry = MoverRegistry.new(view, REGISTRY_GRID, logger)
	tuning = WorldTuning.from_row({"load_steps_per_slice": steps_per_slice})
	store = WorldState.new(logger)
	collect_step = RecordingCollectStep.new(journal)

	viewport = SubViewport.new()
	viewport.name = "WorldViewport"
	world_3d = World3D.new()
	viewport.world_3d = world_3d
	scene_root.add_child(viewport)
	query = PhysicsWorldQuery.new()
	query.setup(world_3d, registry, _cells, ledger.ground_view(),
			CollisionKnobs.from_row(CollisionData.knobs()), logger)

	figures = _standing("Figures")
	party_view = _standing("PartyView")
	effects = _standing("Effects")
	_world = WorldStructure.new()
	_world.name = "PlaceRoot"
	_world.setup(catalog, place_files, world_3d.space, nav_maps, _cells, ledger, registry.registrar(),
			store, collect_step, flow, asker, deferrer, tuning, figures, party_view, effects, logger,
			_make_sun)
	_world.register_fields(store)
	viewport.add_child(_world)
	flow.level_changed.connect(_world._on_level_changed)


## The World structure under test.
func world() -> WorldStructure:
	return _world


## The cell states World structure writes.
func cells() -> CellStates:
	return _cells


## How many times World structure called the collect step (ADR-0008 Key Interfaces).
func collect_calls() -> int:
	return collect_step.collect_calls()


## The concrete load task last made by `load_task_for`, for `units_done()`.
func load_task() -> LoadPlaceTask:
	return _load_task


## Makes World structure's load task for `place_name` and keeps it for `load_task()`.
func load_task_for(place_name: StringName) -> LoadPlaceTask:
	_load_task = _world.load_place_task(place_name) as LoadPlaceTask
	return _load_task


## Starts Game flow from Boot with `tasks` as the launch's Loading, ending into `then_mode`
## (ADR-0004 Decision 4's launch). Call once, before the first `step`.
func launch(tasks: Array[LoadingTask], then_mode: StringName) -> void:
	flow.start(&"boot", tasks, then_mode)


## Asks Game flow for a Loading of `leave_tasks` then `tasks`, ending into `then_mode`.
func request_loading(leave_tasks: Array[LoadingTask], tasks: Array[LoadingTask],
		then_mode: StringName) -> RequestAnswer:
	return flow.request_loading(leave_tasks, tasks, then_mode, asker)


## Per frame: `run_frames(1, 1.0 / 60.0)`, then one awaited physics tick. A coroutine: callers
## must `await harness.step(n)`.
func step(n: int) -> void:
	for i: int in n:
		loop.run_frames(1, FRAME_TIME)
		frames += 1
		await _scene_root.get_tree().physics_frame


## Steps until the top's mode is `mode_id` (after at least one frame), at most `limit` frames;
## true when it got there.
func step_until_top(mode_id: StringName, limit: int) -> bool:
	for i: int in limit:
		await step(1)
		if flow.top().mode_id == mode_id:
			return true
	return false


## Tears World structure, Game flow and the loop down; frees the viewport. Safe twice, and safe
## after a test freed the viewport with World structure in it (its `_exit_tree` tore it down).
func teardown() -> void:
	if _torn_down:
		return
	_torn_down = true
	if is_instance_valid(_world):
		_world.teardown()
	flow.teardown()
	loop.free()
	if is_instance_valid(viewport):
		viewport.get_parent().remove_child(viewport)
		viewport.free()


# The sun maker App will hand from the render code (the one maker of a DirectionalLight3D).
func _make_sun() -> DirectionalLight3D:
	return DirectionalLight3D.new()


func _standing(node_name: String) -> Node3D:
	var node: Node3D = Node3D.new()
	node.name = node_name
	return node
