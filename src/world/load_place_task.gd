## `LoadPlaceTask` (`&"load_place"`; ADR-0008 Decision 4, Key Interfaces): builds a whole place
## behind Loading, a bounded slice a frame (ADR-0004's `LoadingTask`). Re-run by "try again".
##
## - `begin()`: polls each stray once (Decision 7); frees a place this run built
##   (`free_held(SILENT)`: it was never played, so no `area_left`, no `cell_unloaded` and no store
##   call); resolves the name (`&""`: the place the store's `game/world.place` names, read at each
##   `begin()`) and finds its manifest (none: the first slice fails `sys.loading.place_unknown`);
##   makes the `Place` node with `Sun` (from World structure's sun maker), `Cells` and `Parts`
##   (not yet in the tree), one `CellJob` a
##   cell and one `PartJob` a part (the bake refuses a part with no files, place-pipeline story
##   014, so a part with an empty path fails `sys.loading.file_failed`), and the scratch space
##   (`space_create()`, never active, in the ledger); requests every file, every cell's chunks
##   first; sets every cell `LOADING`. A manifest with a `sky_path` (place pipeline story 037) has
##   that scene requested too and one more step, run after the last part: the scene is taken, its
##   picture and softness read (`PlaceSky.read`) and handed to the ledger (`set_sky`); the dome
##   itself joins no tree, since the far picture's dome draws the picture. A sky file that does not
##   load fails `sys.loading.file_failed`, one that is not a sky `sys.loading.wrong_type`.
## - Each slice: polls each stray once, then each open request once (`FAILED` fails `sys.loading.file_failed`; `LOADED`
##   is a unit of progress, and a rise of a file's fraction is progress); runs at most
##   `load_steps_per_slice` steps whose files are in, cells in manifest order then parts; after
##   the last part puts `Place` under `PlaceRoot`; then waits until every class map with a region of
##   this place has moved past its largest recorded iteration id (a class with none counts as
##   synced at once). Then `DONE`: the scratch space freed, every cell navigation-ready for every
##   class, the ledger `done`, then the store is told (World structure's `announce_loaded`): per
##   cell `WorldState.cell_loaded` and `cell_loaded` announced, `game/world.place` written, then
##   `place_loaded` announced. The store hears of a cell only here (Guideline 10).
## - `PROGRESSED` when a unit was done or a fraction rose, `WORKING` when not. A failure is
##   `FAILED` with the first failure's key: `sys.loading.place_unknown`, `sys.loading.file_failed`,
##   `sys.loading.wrong_type` or `sys.loading.cell_probe_failed` (Text's `sys` group).
## - `abandon()` (once a run): every request not yet taken is taken when finished, else left to
##   World structure's stray list; bodies still in the scratch space are freed, then their shapes
##   dropped, then the scratch space. Cells already `QUERYABLE` stay in the held place (finished
##   work, freed by the next leave or `begin()`); every other cell is freed and set `NOT_LOADED`.
##   After `DONE` it has nothing in hand.
##
## It never reads machine time and never waits.
##
## Usage:
## [codeblock]
## var task: LoadingTask = world.load_place_task(&"gate_court")
## flow.request_loading([], [task], &"exploring", asker)
## (task as LoadPlaceTask).units_done()   # logs and the harness
## [/codeblock]
class_name LoadPlaceTask
extends LoadingTask

## The failure keys this task gives besides the jobs' (Text's `sys` group, ADR-0007).
const KEY_PLACE_UNKNOWN: StringName = &"sys.loading.place_unknown"
## `LOG_TAG`, copied so this file names no class that names it back (the class-name
## loop trap in tests/README.md); `world_task_copies_test.gd` holds the two equal.
const LOG_TAG: StringName = &"world"
## `WorldStructure.FreeMode.SILENT`, copied for the same reason and held equal by the same test.
const FREE_SILENT: int = 0

# World structure, held as `Object`: typed `WorldStructure`, this file and `world_structure.gd`
# (which makes this task) name each other's classes, and that loop left 31 instances and 23
# resources in use at exit in `bash tests/run.sh place_` (the class-name loop trap in
# tests/README.md, place-pipeline story 084).
var _world: Object
# The name asked for; `&""` is resolved from the store at each begin().
var _asked_name: StringName
# The name this run loads.
var _place_name: StringName
var _manifest: PlaceManifest = null
var _place: Node3D = null
var _cell_jobs: Array[CellJob] = []
var _part_jobs: Array[PartJob] = []
var _part_bodies: Array[RID] = []
var _scratch: RID = RID()
# Paths requested and not yet seen LOADED, with the last fraction read for each.
var _pending: Dictionary[String, float] = {}
# Paths seen LOADED (their step may run).
var _arrived: Dictionary[String, bool] = {}
var _progress: Array[float] = [0.0]
var _fail_key: StringName = &""
var _units_done: int = 0
var _units_total: int = 0
var _steps_done: int = 0
var _steps_total: int = 0
var _in_tree: bool = false
var _done: bool = false
var _abandoned: bool = false
var _cell_job_maker: Callable = Callable()
# Story 037: the manifest's sky scene, `""` for a place with none, and whether its step took it.
var _sky_path: String = ""
var _sky_taken: bool = false
## The root's name in a far scene (a copy of the bake's `PlaceKitFarLayer.NODE_NAME`: src does not
## name tools; `place_far_in_game_test.gd` holds them equal).
const FAR_ROOT: StringName = &"FarForms"
# Story 038: the manifest's far scene (the far layers), `""` for a place with none, and whether its
# step took it.
var _far_path: String = ""
var _far_taken: bool = false


## A task that loads `place_name` into `world` (a `WorldStructure`, held as `Object`). `&""` is the place the store's `game/world.place`
## names, read at each `begin()`.
func _init(world: Object, place_name: StringName) -> void:
	_world = world
	_asked_name = place_name
	_place_name = place_name


## The task's name.
func task_id() -> StringName:
	return &"load_place"


## Starts the load from its start (see the class comment); safe to call again after a failure.
func begin() -> void:
	_world.poll_strays()
	if _world.held_place_name() != &"" or _world.live_rid_count() > 0:
		_world.free_held(FREE_SILENT)
	_reset()
	_place_name = _asked_name if _asked_name != &"" else _world.stored_place()
	_manifest = _world.place_catalog().manifest_of(_place_name) if _place_name != &"" else null
	if _manifest == null:
		_fail_key = KEY_PLACE_UNKNOWN
		_world.log_to().warn(LOG_TAG, "load_place: no manifest for place '%s'" % _place_name)
		return
	_place = _make_place_node()
	var ledger: LoadedPlace = _world.ledger()
	ledger.hold(_place_name, _manifest, _place)
	_scratch = PhysicsServer3D.space_create()
	ledger.add_space(_scratch)
	for cell: PlaceCell in _manifest.cells:
		var job: CellJob = _make_cell_job(cell)
		_cell_jobs.append(job)
		_steps_total += job.step_count()
	for part: PlacePart in _manifest.parts:
		var part_job: PartJob = PartJob.new(part)
		_part_jobs.append(part_job)
		_steps_total += part_job.step_count()
	var files: PlaceFiles = _world.place_files()
	for cell: PlaceCell in _manifest.cells:
		for chunk: CellChunk in cell.chunks:
			_request(files, chunk.path)
	for job: CellJob in _cell_jobs:
		for path: String in job.paths():
			if not _pending.has(path):
				_request(files, path)
	for part_job: PartJob in _part_jobs:
		for path: String in part_job.paths():
			_request(files, path)
	_sky_path = _manifest.sky_path
	if _sky_path != "":
		_request(files, _sky_path)
		_steps_total += 1
	_far_path = _manifest.far_path
	if _far_path != "":
		_request(files, _far_path)
		_steps_total += 1
	_units_total = _pending.size() + _steps_total
	for cell: PlaceCell in _manifest.cells:
		_world.cell_states().set_state(cell.cell_id, cell.square, WorldQuery.CellState.LOADING)


## One bounded slice (see the class comment).
func run_slice(_clocks: ClockView) -> LoadingTask.Status:
	_world.poll_strays()
	if _fail_key != &"":
		return LoadingTask.Status.FAILED
	if _done:
		return LoadingTask.Status.DONE
	var progressed: bool = _poll()
	if _fail_key != &"":
		return LoadingTask.Status.FAILED
	var budget: int = _world.tuning().load_steps_per_slice
	while budget > 0:
		var ran: int = _run_one_step()
		if ran < 0:
			return LoadingTask.Status.FAILED
		if ran == 0:
			break
		budget -= 1
		progressed = true
	if _all_steps_done() and not _in_tree:
		_world.put_place_in_tree(_place)
		_in_tree = true
	if _in_tree and _all_steps_done() and _maps_synced():
		_finish()
		return LoadingTask.Status.DONE
	return LoadingTask.Status.PROGRESSED if progressed else LoadingTask.Status.WORKING


## Lets go of what the task holds (see the class comment); acts once a run, nothing after `DONE`.
func abandon() -> void:
	if _abandoned or _manifest == null:
		return
	_abandoned = true
	_let_go_of_requests()
	var ledger: LoadedPlace = _world.ledger()
	var cells: CellStates = _world.cell_states()
	for job: CellJob in _cell_jobs:
		if not job.is_queryable():
			ledger.free_cell(job.cell_id())
			cells.set_state(job.cell_id(), job.square(), WorldQuery.CellState.NOT_LOADED)
	for part_job: PartJob in _part_jobs:
		if part_job.body_not_in_world():
			_part_bodies.erase(ledger.part_body(part_job.part_id()))
			ledger.free_part(part_job.part_id(), null)
	ledger.free_space(_scratch)
	_scratch = RID()


## Tests only: cells' jobs are made by `maker`, `func(cell: PlaceCell) -> CellJob`, from the next
## `begin()` on (a job whose move leaves a body out, to see the check fail through the task).
func use_cell_job_maker(maker: Callable) -> void:
	_cell_job_maker = maker


## The first failure's key; `&""` when none.
func failure_text_key() -> StringName:
	return _fail_key


## Units of progress done: files in, then steps run.
func units_done() -> int:
	return _units_done


## Units of progress in all: one a file, one a step.
func units_total() -> int:
	return _units_total


## Main-thread steps run so far (at most `load_steps_per_slice` a slice).
func steps_done() -> int:
	return _steps_done


## Main-thread steps in all.
func steps_total() -> int:
	return _steps_total


func _reset() -> void:
	_manifest = null
	_place = null
	_cell_jobs.clear()
	_part_jobs.clear()
	_part_bodies.clear()
	_scratch = RID()
	_pending.clear()
	_arrived.clear()
	_fail_key = &""
	_units_done = 0
	_units_total = 0
	_steps_done = 0
	_steps_total = 0
	_in_tree = false
	_done = false
	_abandoned = false
	_sky_path = ""
	_sky_taken = false
	_far_path = ""
	_far_taken = false


func _make_cell_job(cell: PlaceCell) -> CellJob:
	if _cell_job_maker.is_valid():
		return _cell_job_maker.call(cell) as CellJob
	return CellJob.new(cell, Transform3D.IDENTITY)


# Every request not yet taken by a step: taken when finished (seen LOADED, or no longer in
# flight), else one stray each (Decision 7). Every request is taken exactly once.
func _let_go_of_requests() -> void:
	var files: PlaceFiles = _world.place_files()
	var untaken: PackedStringArray = PackedStringArray()
	for job: CellJob in _cell_jobs:
		untaken.append_array(job.untaken_paths())
	for part_job: PartJob in _part_jobs:
		untaken.append_array(part_job.untaken_paths())
	if _sky_path != "" and not _sky_taken:
		untaken.append(_sky_path)
	if _far_path != "" and not _far_taken:
		untaken.append(_far_path)
	for path: String in untaken:
		if _arrived.has(path) or files.status(path, _progress) != PlaceFiles.Status.IN_FLIGHT:
			files.take(path)
		else:
			_world.add_stray(path)
	_pending.clear()
	_arrived.clear()


func _make_place_node() -> Node3D:
	var place: Node3D = Node3D.new()
	place.name = "Place"
	var sun: DirectionalLight3D = _world.make_sun()
	if sun != null:
		sun.name = "Sun"
		place.add_child(sun)
	for child_name: String in ["Cells", "Parts"]:
		var child: Node3D = Node3D.new()
		child.name = child_name
		place.add_child(child)
	return place


func _request(files: PlaceFiles, path: String) -> void:
	files.request(path)
	_pending[path] = 0.0


# Polls each open request once; true when a file came in or a fraction rose.
func _poll() -> bool:
	var progressed: bool = false
	var files: PlaceFiles = _world.place_files()
	for path: String in _pending.keys():
		match files.status(path, _progress):
			PlaceFiles.Status.LOADED:
				_pending.erase(path)
				_arrived[path] = true
				_units_done += 1
				progressed = true
			PlaceFiles.Status.FAILED:
				_fail_key = CellJob.KEY_FILE_FAILED
				_world.log_to().warn(LOG_TAG, "load_place: '%s' failed to load" % path)
				return progressed
			_:
				if _progress[0] > _pending[path]:
					_pending[path] = _progress[0]
					progressed = true
	return progressed


# Runs the next step whose file is in: 1 when one ran, 0 when none is ready, -1 on a failure.
func _run_one_step() -> int:
	for job: CellJob in _cell_jobs:
		if job.next_step() == CellJob.Step.DONE:
			continue
		if not _ready(job.next_step_path()):
			return 0
		if not job.run_step(_world.place_files(), _world.ledger(), _world.world_space(), _scratch,
				_world.class_maps(), _world.cell_states(), _part_bodies):
			return _failed(job.fail_key(), "cell %s" % job.cell_id())
		_count_step()
		return 1
	for job: PartJob in _part_jobs:
		if job.next_step() == CellJob.Step.DONE:
			continue
		if not _ready(job.next_step_path()):
			return 0
		if not job.run_step(_world.place_files(), _world.ledger(), _world.world_space(), _scratch,
				_world.part_registrar(), _part_bodies):
			return _failed(job.fail_key(), "part %s" % job.part_id())
		_count_step()
		return 1
	if _sky_path != "" and not _sky_taken:
		return _run_sky_step()
	if _far_path != "" and not _far_taken:
		return _run_far_step()
	return 0


# Story 038 (lead ruling 15): the far layers' one step, after the sky's. Takes the scene `far_path`
# names (once) and hands it to the ledger as it is; the render bridge stands it under the far
# picture. A scene whose root is not the bake's `FarForms` node fails `sys.loading.wrong_type`.
func _run_far_step() -> int:
	if not _ready(_far_path):
		return 0
	_far_taken = true
	var res: Resource = _world.place_files().take(_far_path)
	if res == null:
		return _failed(CellJob.KEY_FILE_FAILED, "the far forms")
	var scene: PackedScene = res as PackedScene
	if scene == null or not scene.can_instantiate() or scene.get_state().get_node_name(0) != FAR_ROOT \
			or scene.get_state().get_node_type(0) != &"Node3D":
		return _failed(CellJob.KEY_WRONG_TYPE, "the far forms")
	var ledger: LoadedPlace = _world.ledger()
	ledger.set_far_forms(scene)
	_count_step()
	return 1


# Story 037: the sky's one step, after the last part. Takes the scene `sky_path` names (once), reads
# its picture and softness and hands them to the ledger; the dome is not added to the place.
func _run_sky_step() -> int:
	if not _ready(_sky_path):
		return 0
	_sky_taken = true
	var res: Resource = _world.place_files().take(_sky_path)
	if res == null:
		return _failed(CellJob.KEY_FILE_FAILED, "the sky")
	var sky: PlaceSky = PlaceSky.read(res as PackedScene)
	if sky == null:
		return _failed(CellJob.KEY_WRONG_TYPE, "the sky")
	var ledger: LoadedPlace = _world.ledger()
	ledger.set_sky(sky)
	_count_step()
	return 1


func _ready(path: String) -> bool:
	return path == "" or _arrived.has(path)


func _count_step() -> void:
	_steps_done += 1
	_units_done += 1


func _failed(key: StringName, what: String) -> int:
	_fail_key = key
	_world.log_to().warn(LOG_TAG, "load_place: %s of '%s' failed: %s" % [what, _place_name, key])
	return -1


func _all_steps_done() -> bool:
	return _steps_done >= _steps_total


# Decision 4 step 3: every class map with a region of this place has moved past the largest id
# recorded for it; a class with none counts as synced at once.
func _maps_synced() -> bool:
	var maps: NavMaps = _world.class_maps()
	var ledger: LoadedPlace = _world.ledger()
	for size_class: int in maps.class_count():
		var largest: int = ledger.largest_iteration_id(size_class)
		if largest < 0:
			continue
		if NavigationServer3D.map_get_iteration_id(maps.map_of(size_class)) <= largest:
			return false
	return true


func _finish() -> void:
	var ledger: LoadedPlace = _world.ledger()
	ledger.free_space(_scratch)
	_scratch = RID()
	var cells: CellStates = _world.cell_states()
	for cell: PlaceCell in _manifest.cells:
		for size_class: int in cells.class_count():
			cells.set_nav_ready(cell.cell_id, size_class, true)
	ledger.done = true
	_done = true
	_world.announce_loaded(_place_name, _manifest)
