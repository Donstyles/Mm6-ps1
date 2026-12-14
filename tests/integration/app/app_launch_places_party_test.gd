## World structure story 013c: the launch Loading places the party at the world knobs'
## `launch_arrival` (`gate_court/arrival/road`) through Movement's `place_at` over the real
## `PhysicsWorldQuery`, after the load task and before the warm-up, so the first Exploring frame's
## eye is the arrival point plus eye height, facing the placement's facing (ADR-0008 Decision 4;
## ADR-0010 `place_at`; ADR-0017). An arrival the manifest does not hold stops Boot at stage 7, as an
## unknown launch place does. Booted headless in the run's throwaway `user://`, the Title row taken
## out of the mode table so Boot goes straight to the launch Loading (story 013's whole-game form).
## The threaded loads finish on engine frames: `_LOADING_FRAMES` is a hang guard, never a count.
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
const _WORLD_KNOBS: String = "res://assets/data/world/world_knobs.json"
const _ARRIVAL: String = "gate_court/arrival/road"
const _LOADING_FRAMES: int = 900
## Criterion 2's tolerance on the eye's place, metres.
const _EYE_TOLERANCE: float = 0.01
const _YAW_TOLERANCE: float = 0.001
const _TITLE_REFUSED: String = "screen 'title' refused: mode unknown to Game flow ('title')"

var _apps: Array[App] = []


func before_each() -> void:
	frame_limit = 2400


func after_each() -> void:
	for app: App in _apps:
		if is_instance_valid(app):
			app.teardown_modules()
	_apps.clear()
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# The shipped data and text in memory, the Title row taken out, and the world knobs' launch arrival
# set to `arrival` when it is not empty.
func _memory(arrival: String = "") -> MemoryDataSource:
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
	if not arrival.is_empty():
		var knobs: Dictionary = JSON.parse_string(memory.read_text(_WORLD_KNOBS))
		knobs["knobs"]["launch_arrival"] = arrival
		memory.put(_WORLD_KNOBS, JSON.stringify(knobs))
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


func _fault_lines(services: Services) -> Array[String]:
	var out: Array[String] = []
	for entry: Array in (services.log_sink as RecordingLogSink).entries:
		if entry[0] == Log.Level.FAULT and entry[2] != _TITLE_REFUSED:
			out.append(entry[2] as String)
	return out


# Runs frames until Exploring is on top (the first Exploring frame has run) or the guard runs out.
func _run_to_exploring(services: Services) -> bool:
	for frame: int in _LOADING_FRAMES:
		await frames(1)
		if services.game_flow.top().mode_id == &"exploring":
			return true
	return false


# The shipped manifest's placement `id`, or null.
func _placement(services: Services, id: String) -> PlacementInfo:
	var manifest: PlaceManifest = services.place_catalog.manifest_of(&"gate_court")
	for placement: PlacementInfo in manifest.placements:
		if placement.id == id:
			return placement
	return null


# ---- Criterion 1: the placing step is in the launch list, after the load and before the warm-up --
# (Heroes-and-party story 022's lead ruling 3: the party's drop and build come first.)

func test_the_launch_list_is_load_then_placing_at_the_knobs_arrival_then_the_warm_up() -> void:
	var services: Services = _boot(_memory()).services()

	var ids: Array[StringName] = []
	var placing: ArrivalPlacingTask = null
	for task: LoadingTask in BootStages.new().launch_tasks(services):
		ids.append(task.task_id())
		if task is ArrivalPlacingTask:
			placing = task as ArrivalPlacingTask
	assert_eq(ids, [PartyDropTask.TASK_ID, PartyBuildTask.TASK_ID, &"load_place",
			ArrivalPlacingTask.TASK_ID, &"render_warm_up"] as Array[StringName],
			"the party's drop and build first (heroes-and-party story 022)")
	if placing != null:
		assert_eq(placing.arrival_id(), _ARRIVAL)
	assert_eq(ArrivalPlacingTask.KEY_ARRIVAL_UNKNOWN, WorldStructure.KEY_ARRIVAL_UNKNOWN)


func test_the_shipped_launch_arrival_is_the_first_arrival_of_the_manifest() -> void:
	var services: Services = _boot(_memory()).services()
	var tuning: WorldTuning = services.data.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning
	var first: String = ""
	for placement: PlacementInfo in services.place_catalog.manifest_of(&"gate_court").placements:
		if placement.arrival:
			first = placement.id
			break

	assert_eq(tuning.launch_arrival, first)
	assert_eq(first, _ARRIVAL)


# ---- Criterion 2: the first Exploring frame stands at the arrival, on ground, facing its way ----

func test_the_first_exploring_frame_has_the_eye_at_the_arrival_plus_eye_height_facing_its_way() -> void:
	var app: App = _boot(_memory())
	var services: Services = app.services()

	var reached: bool = await _run_to_exploring(services)

	assert_true(reached, "Exploring within the guard")
	var placement: PlacementInfo = _placement(services, _ARRIVAL)
	var view_knobs: ViewKnobs = services.data.knobs(MovementSchema.VIEW_FILE_ID) as ViewKnobs
	var shown: ViewPose = ViewPose.new()
	services.movement.view_keeper().shown_pose(shown)
	var expected: Vector3 = placement.transform.origin + Vector3.UP * view_knobs.eye_height
	assert_true(shown.origin.distance_to(expected) <= _EYE_TOLERANCE,
			"eye %s, expected %s" % [shown.origin, expected])
	var facing: float = placement.transform.basis.get_euler().y
	assert_true(absf(angle_difference(shown.yaw, facing)) <= _YAW_TOLERANCE,
			"yaw %f, expected %f" % [shown.yaw, facing])
	var body: WalkerState = (services.movement.get(&"_state") as MovementState).body
	assert_eq(body.where, CylinderWalker.Where.ON_GROUND, "stood on ground by the real query")
	assert_true(services.world_query is PhysicsWorldQuery)
	assert_eq(_fault_lines(services), [] as Array[String])


# ---- Criterion 3: an arrival the manifest does not hold stops Boot, naming it ------------------

func test_an_arrival_the_manifest_does_not_hold_stops_boot_naming_it() -> void:
	var app: App = _boot(_memory("gate_court/arrival/nowhere"))
	var services: Services = app.services()

	var report: ValidationReport = app.boot_report()
	assert_true(report.stops_boot(), "a STOP")
	var named: bool = false
	for line: String in report.as_lines():
		if line.contains("launch_arrival") and line.contains("gate_court/arrival/nowhere"):
			named = true
	assert_true(named, "\n".join(report.as_lines()))
	assert_not_null(services.start_up_failure, "the start-up failure screen")
	assert_true(services.world == null, "nothing after stage 7")
