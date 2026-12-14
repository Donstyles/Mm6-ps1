## One part's files and main-thread steps (ADR-0008 Decision 4 step 2, Key Interfaces `PartJob`:
## `CellJob`'s methods, for one `PlacePart`). Steps, named as `CellJob.Step`:
## - `CHUNK`: take the shape, check it is a `Shape3D` (else `sys.loading.wrong_type`), make the
##   static body at the part's rest transform on layer 2, shape first, in the scratch space;
##   enter it in the ledger (with the part's kind tables) and in `part_bodies` in the same call.
## - `MOVE_AND_PROBE`: the body to the world space, checked with `body_get_space` (else
##   `sys.loading.cell_probe_failed`), then `PartRegistrar.add_part` with `PlacePart.id` as a
##   `StringName` and `PlacePart.local_box` (place-pipeline story 014). No probe: a part has none.
## - `SCENE`: take the picture, check it is a `PackedScene`, instance it at the rest transform
##   under `Place/Parts`, entered in the ledger.
##
## Parts are made at rest; the parts' owner moves each to its saved transform with `move_part` on
## `place_loaded` (Decision 6). Every call on the main thread.
##
## Usage:
## [codeblock]
## var job: PartJob = PartJob.new(part)
## for path: String in job.paths():
##     files.request(path)
## while job.next_step() != CellJob.Step.DONE and job.next_step_ready(files):
##     if not job.run_step(files, ledger, space, scratch, registry.registrar(), part_bodies):
##         fail(job.fail_key())
## [/codeblock]
class_name PartJob
extends RefCounted

var _part: PlacePart
var _paths: PackedStringArray = PackedStringArray()
var _step: CellJob.Step = CellJob.Step.CHUNK
var _body: RID = RID()
var _fail_key: StringName = &""
# Files taken so far, in `paths()` order.
var _taken: int = 0
var _progress: Array[float] = [0.0]


## A job for `part`.
func _init(part: PlacePart) -> void:
	_part = part
	_paths.append(part.shape_path)
	_paths.append(part.scene_path)


## The part's id.
func part_id() -> StringName:
	return _part.id


## The part's file paths: the shape, then the picture (a new array).
func paths() -> PackedStringArray:
	return _paths.duplicate()


## The paths of `paths()` this job has not taken yet, in order (a new array).
func untaken_paths() -> PackedStringArray:
	return _paths.slice(_taken)


## True while the part's body is made and not yet moved to the world space (in the scratch space,
## or left out by a failed move): an abandoned load frees it (ADR-0008 Decision 4).
func body_not_in_world() -> bool:
	return _step == CellJob.Step.MOVE_AND_PROBE


## How many steps the job runs in all: three.
func step_count() -> int:
	return 3


## The next step (`CHUNK`, `MOVE_AND_PROBE`, `SCENE`), or `DONE`.
func next_step() -> CellJob.Step:
	return _step


## The file the next step takes; `""` for `MOVE_AND_PROBE` and `DONE`.
func next_step_path() -> String:
	match _step:
		CellJob.Step.CHUNK:
			return _part.shape_path
		CellJob.Step.SCENE:
			return _part.scene_path
	return ""


## True when the next step's file has left `IN_FLIGHT`, or it takes none.
func next_step_ready(files: PlaceFiles) -> bool:
	var path: String = next_step_path()
	if path == "":
		return true
	return files.status(path, _progress) != PlaceFiles.Status.IN_FLIGHT


## Runs the next step; false with `fail_key()` set on a failure, true at once when `DONE`.
## `registrar` enters the part in the `MoverRegistry`; `part_bodies` gains the part's body.
func run_step(files: PlaceFiles, ledger: LoadedPlace, space: RID, scratch: RID,
		registrar: PartRegistrar, part_bodies: Array[RID]) -> bool:
	match _step:
		CellJob.Step.CHUNK:
			var res: Resource = files.take(_part.shape_path)
			_taken += 1
			if res == null:
				return _fail(CellJob.KEY_FILE_FAILED)
			var shape: Shape3D = res as Shape3D
			if shape == null:
				return _fail(CellJob.KEY_WRONG_TYPE)
			_body = CellJob.make_static_body(shape.get_rid(), _part.rest_transform, CellJob.LAYER_PART, scratch)
			ledger.add_part(_part, _body, shape, null)
			part_bodies.append(_body)
			_step = CellJob.Step.MOVE_AND_PROBE
		CellJob.Step.MOVE_AND_PROBE:
			PhysicsServer3D.body_set_space(_body, space)
			if PhysicsServer3D.body_get_space(_body) != space:
				return _fail(CellJob.KEY_PROBE_FAILED)
			registrar.add_part(StringName(_part.id), _body, _part.rest_transform, _part.local_box)
			_step = CellJob.Step.SCENE
		CellJob.Step.SCENE:
			var res: Resource = files.take(_part.scene_path)
			_taken += 1
			if res == null:
				return _fail(CellJob.KEY_FILE_FAILED)
			var packed: PackedScene = res as PackedScene
			if packed == null:
				return _fail(CellJob.KEY_WRONG_TYPE)
			var picture: Node3D = packed.instantiate() as Node3D
			if picture == null:
				return _fail(CellJob.KEY_WRONG_TYPE)
			picture.name = "part_" + String(_part.id).validate_node_name()
			picture.transform = _part.rest_transform
			CellJob.add_under(ledger, CellJob.PARTS_NODE, picture)
			ledger.set_part_picture(_part.id, picture)
			_step = CellJob.Step.DONE
	return true


## The first failure's key (Text's `sys` group); `&""` when none.
func fail_key() -> StringName:
	return _fail_key


func _fail(key: StringName) -> bool:
	if _fail_key == &"":
		_fail_key = key
	return false
