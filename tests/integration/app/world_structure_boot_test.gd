## World structure story 013: App builds World structure at Boot (stage 7's catalog, cells and nav
## maps; stage 10 (e)'s `WorldStructure` under `WorldViewport`; stage 11's `wire_world_structure`
## and wiring 19; stage 13's launch tasks), and the launch Loading builds the baked `gate_court`
## behind Loading, the warm-up last, before Exploring (ADR-0005 Decision 9; ADR-0008 Decisions 1, 4,
## 11; ADR-0006 Decision 4; ADR-0002's `place_loaded` hearing). Booted headless in the run's
## throwaway `user://` on the shipped data with the Title row taken out, so Boot goes straight to
## the launch Loading as the combat room does (story 013 Implementation Notes). The threaded loads
## finish on engine frames: `_LOADING_FRAMES` is a hang guard, never a count. Criterion 3 and the
## `close_if_asked` half of criterion 4 are `world_structure_shot.gd` (a windowed run).
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
const _WORLD_KNOBS: String = "res://assets/data/world/world_knobs.json"
const _NAV_CLASSES: String = "res://assets/data/world/world_nav_classes.json"
const _LAUNCH: StringName = &"gate_court"
## A hang guard for the launch Loading (threaded files finish on engine frames).
const _LOADING_FRAMES: int = 900

var _apps: Array[App] = []
var _cells_heard: Array[String] = []
var _places_heard: Array[StringName] = []


func before_each() -> void:
	frame_limit = 2400
	_cells_heard.clear()
	_places_heard.clear()


func after_each() -> void:
	for app: App in _apps:
		if is_instance_valid(app):
			app.teardown_modules()
	_apps.clear()
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# The shipped data and text in memory, the Title row taken out of the mode table, and `edit` run
# over the parsed file at its path (`{path: Callable(Dictionary) -> void}`).
func _memory(edits: Dictionary = {}) -> MemoryDataSource:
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
	for path: String in edits:
		var table: Dictionary = JSON.parse_string(memory.read_text(path))
		(edits[path] as Callable).call(table)
		memory.put(path, JSON.stringify(table))
	return memory


func _boot(source: DataSource) -> App:
	var services: Services = Services.new()
	services.log_sink = RecordingLogSink.new()
	services.data_source = source
	var app: App = App.new()
	app.setup(services)
	scene_root.add_child(app)
	_apps.append(app)
	return app


func _sink(services: Services) -> RecordingLogSink:
	return services.log_sink as RecordingLogSink


## The one fault this suite's data makes on purpose: with the Title row taken out, the kit refuses
## the title owner's screen (title-screen epic). Every other fault is the story's.
const _TITLE_REFUSED: String = "screen 'title' refused: mode unknown to Game flow ('title')"


func _fault_lines(services: Services) -> Array[String]:
	var out: Array[String] = []
	for entry: Array in _sink(services).entries:
		if entry[0] == Log.Level.FAULT and entry[2] != _TITLE_REFUSED:
			out.append(entry[2] as String)
	return out


func _on_cell_loaded(place_name: StringName, cell_id: String) -> void:
	_cells_heard.append("%s/%s" % [place_name, cell_id])


func _on_place_loaded(place_name: StringName) -> void:
	_places_heard.append(place_name)


# Runs frames until Exploring is on top or the guard runs out; per frame calls `watch`.
func _run_to_exploring(services: Services, watch: Callable = Callable()) -> bool:
	for frame: int in _LOADING_FRAMES:
		await frames(1)
		if watch.is_valid():
			watch.call()
		if services.game_flow.top().mode_id == &"exploring":
			return true
	return false


# ---- Criterion 1: stages 7, 10 (e) and 13 built; a refused or unknown launch place stops Boot ---

func test_boot_sets_the_world_fields_and_puts_world_structure_under_world_viewport_after_the_bridge() -> void:
	# Act
	var app: App = _boot(_memory())
	var services: Services = app.services()
	# Assert
	assert_not_null(services.place_catalog, "stage 7: the catalog")
	assert_not_null(services.cells, "stage 7: the cell states")
	assert_not_null(services.nav_maps, "stage 7: the nav maps")
	assert_not_null(services.loaded_place, "stage 7: the ledger")
	assert_not_null(services.world, "stage 10 (e): World structure")
	if services.world == null:
		return
	assert_true(services.place_catalog.has_place(_LAUNCH), "the baked gate_court is held")
	assert_true(services.world.get_parent() == services.world_display.world_viewport(),
			"under WorldViewport")
	assert_eq(services.world.name, WorldStructure.NODE_NAME)
	assert_true(services.world.ledger() == services.loaded_place, "stage 7's one ledger")
	assert_true(services.world.cell_states() == services.cells)
	assert_true(services.world.class_maps() == services.nav_maps)
	assert_true(services.world.place_catalog() == services.place_catalog)
	assert_true(services.world.place_files() is ThreadedPlaceFiles, "the game's file source")
	var at_bridge: int = services.built.find(services.render_bridge)
	var at_world: int = services.built.find(services.world)
	assert_true(at_bridge >= 0 and at_world == at_bridge + 1, "in built straight after the bridge")
	assert_eq(services.built.count(services.world), 1)
	assert_true(services.built.find(services.nav_maps) < at_bridge, "the nav maps at stage 7")
	# The bridge's PartyView is World structure's one standing child (period-rendering story 007);
	# Figures (ADR-0014 Proposed) and Combat presentation's Effects are not built yet.
	assert_eq(services.world.get_children(), [services.render_bridge.party_view_node()] as Array[Node],
			"no Place before Loading; the party view is the one standing node")
	assert_true(services.world_display.world_viewport().get_camera_3d()
			== services.render_bridge.party_view_node().get_child(0), "the party view's camera is WorldViewport's")
	var ids: Array[StringName] = []
	for task: LoadingTask in BootStages.new().launch_tasks(services):
		ids.append(task.task_id())
	assert_eq(ids, [PartyDropTask.TASK_ID, PartyBuildTask.TASK_ID, &"load_place",
			ArrivalPlacingTask.TASK_ID, &"render_warm_up"] as Array[StringName],
			"stage 13's launch list (the placing step: world story 013c; the party: heroes-and-party story 022)")
	assert_eq(_fault_lines(services), [] as Array[String])


func test_an_unknown_launch_place_is_a_stop_naming_it_and_nothing_after_stage_7() -> void:
	# Arrange
	var source: MemoryDataSource = _memory({_WORLD_KNOBS: func(table: Dictionary) -> void:
		table["knobs"]["launch_place"] = "nowhere_court"})
	# Act
	var services: Services = _boot(source).services()
	# Assert
	var report: ValidationReport = _apps[0].boot_report()
	assert_true(report.stops_boot(), "a STOP")
	assert_true(_stop_line(report).contains("nowhere_court"), _stop_line(report))
	assert_true(_stop_line(report).contains("launch_place"), _stop_line(report))
	assert_not_null(services.start_up_failure, "the start-up failure screen")
	assert_null(services.world, "no World structure")
	assert_null(services.nav_maps, "no maps made for a place that cannot load")
	assert_null(services.frame_loop, "Game flow never started")


func test_a_refused_launch_place_is_a_stop_naming_it() -> void:
	# Arrange: a class figure the bake did not use, so the court's manifest is refused as stale
	var source: MemoryDataSource = _memory({_NAV_CLASSES: func(table: Dictionary) -> void:
		table["rows"][3]["agent_radius"] = 1.75})
	# Act
	var services: Services = _boot(source).services()
	# Assert
	var report: ValidationReport = _apps[0].boot_report()
	assert_true(report.stops_boot(), "a STOP")
	assert_true(_stop_line(report).contains("gate_court") and _stop_line(report).contains("refused"),
			_stop_line(report))
	# Every baked place is refused under the changed class (story 090 bakes proving_stack beside the
	# court), so the court's own entry is counted by name.
	assert_eq(_refused_naming(report, "gate_court"), 1, "the catalog's own entry")
	assert_not_null(services.start_up_failure)
	assert_null(services.world)


# How many REFUSED entries of `report` name `place_name`.
func _refused_naming(report: ValidationReport, place_name: String) -> int:
	var n: int = 0
	for entry: ReportEntry in report.entries():
		if entry.outcome == ValidationReport.Outcome.REFUSED and entry.as_line().contains(place_name):
			n += 1
	return n


func _stop_line(report: ValidationReport) -> String:
	for entry: ReportEntry in report.entries():
		if entry.outcome == ValidationReport.Outcome.STOP:
			return entry.as_line()
	return ""


# ---- Criterion 2: Loading builds the place behind Loading, then the warm-up, then Exploring ------

func test_the_launch_loading_builds_gate_court_once_and_exploring_follows() -> void:
	# Arrange
	var app: App = _boot(_memory())
	var services: Services = app.services()
	var world: WorldStructure = services.world
	if world == null:
		fail("no World structure")
		return
	world.cell_loaded.connect(_on_cell_loaded)
	world.place_loaded.connect(_on_place_loaded)
	var launch: Array = services.game_flow.get(&"_launch_tasks")
	var load_task: LoadPlaceTask = null
	for task: LoadingTask in launch:
		if task is LoadPlaceTask:
			load_task = task as LoadPlaceTask
	var seen_in_tree_early: Array[int] = []
	var modes_seen: Array[StringName] = []
	var frame_at: Array[int] = [0]
	var watch: Callable = func() -> void:
		frame_at[0] += 1
		var top: StringName = services.game_flow.top().mode_id
		if modes_seen.is_empty() or modes_seen[-1] != top:
			modes_seen.append(top)
		var place: Node3D = services.loaded_place.place_node
		if place != null and is_instance_valid(place) and place.is_inside_tree() \
				and load_task.steps_done() < load_task.steps_total():
			seen_in_tree_early.append(frame_at[0])
	# Act
	var reached: bool = await _run_to_exploring(services, watch)
	# Assert
	assert_true(reached, "Exploring within the guard; modes %s" % [modes_seen])
	assert_eq(modes_seen, [&"boot", &"loading", &"exploring"] as Array[StringName])
	var manifest: PlaceManifest = services.place_catalog.manifest_of(_LAUNCH)
	var expected_cells: Array[String] = []
	for cell: PlaceCell in manifest.cells:
		expected_cells.append("%s/%s" % [_LAUNCH, cell.cell_id])
	assert_eq(_cells_heard, expected_cells, "cell_loaded once per cell, in the manifest's order")
	assert_eq(_places_heard, [_LAUNCH] as Array[StringName], "place_loaded once")
	for cell: PlaceCell in manifest.cells:
		var middle: Vector3 = Vector3(cell.square.get_center().x, 0.0, cell.square.get_center().y)
		assert_eq(services.cells.state_at(middle), WorldQuery.CellState.QUERYABLE, cell.cell_id)
		for size_class: int in services.nav_maps.class_count():
			assert_true(services.cells.nav_ready_at(middle, size_class), "%s nav %d" % [cell.cell_id, size_class])
	assert_eq(seen_in_tree_early, [] as Array[int], "Place out of the tree until the last step's slice")
	assert_true(services.loaded_place.place_node.get_parent() == world, "Place under PlaceRoot")
	assert_eq(world.held_place_name(), _LAUNCH)
	assert_true(services.world_state.get_field(WorldStructure.WORLD_RECORD, WorldStructure.PLACE_FIELD, &"") == _LAUNCH,
			"game/world.place written at DONE")
	var warm_up: LoadingTask = launch[launch.size() - 1] as LoadingTask
	assert_eq(warm_up.task_id(), &"render_warm_up", "the warm-up is last")
	assert_eq(_fault_lines(services), [] as Array[String])


# ---- Criterion 4 (in process): teardown leaves no RID -------------------------------------------

func test_teardown_after_the_load_leaves_no_rid_and_drops_every_world_connection() -> void:
	# Arrange
	var app: App = _boot(_memory())
	var services: Services = app.services()
	if not await _run_to_exploring(services):
		fail("no Exploring")
		return
	var world: WorldStructure = services.world
	assert_true(world.live_rid_count() > 0, "the place holds bodies and regions")
	# Act
	app.teardown_modules()
	# Assert
	assert_eq(world.live_rid_count(), 0)
	assert_eq(world.place_loaded.get_connections().size(), 0, "wiring 19 dropped")
	assert_eq(world.get_incoming_connections().size(), 0, "Game flow's three dropped")
	assert_eq(_fault_lines(services), [] as Array[String])


# ---- Criterion 5: wiring 19 and the next present points the sun ---------------------------------

func test_the_bridge_records_gate_court_at_done_and_its_next_present_points_the_sun() -> void:
	# Arrange
	var app: App = _boot(_memory())
	var services: Services = app.services()
	var wiring: Wiring = services.wiring
	# Assert the wires
	assert_eq(wiring.wired_with(&"wire_world_structure"), [services.world, services.game_flow])
	assert_eq(wiring.wired_with(&"wire_render_bridge"), [services.render_bridge, services.world])
	assert_eq(WireCheck.check(wiring, &"wire_world_structure"), [])
	assert_eq(WireCheck.check(wiring, &"wire_render_bridge"), [])
	# Act
	var heard_at: Array[int] = [-1]
	var frame_at: Array[int] = [0]
	var watch: Callable = func() -> void:
		frame_at[0] += 1
		if heard_at[0] < 0 and services.render_bridge.recorded_place() == _LAUNCH:
			heard_at[0] = frame_at[0]
	assert_true(await _run_to_exploring(services, watch), "Exploring")
	# Assert
	assert_true(heard_at[0] > 0, "recorded_place is gate_court after the DONE frame")
	var suns: Array[DirectionalLight3D] = services.loaded_place.render_view().suns()
	assert_eq(suns.size(), 1, "the place holds one sun")
	if suns.size() == 1:
		var toward: Vector3 = services.place_catalog.manifest_of(_LAUNCH).sun_direction.normalized()
		assert_true(suns[0].global_basis.z.normalized().is_equal_approx(toward),
				"pointed the manifest's way: %s vs %s" % [suns[0].global_basis.z, toward])
	assert_eq(_fault_lines(services), [] as Array[String])
