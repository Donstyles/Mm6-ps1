## The stand-in owner of a place's parts at run time (place pipeline story 054 lead rulings 1 to 4):
## it moves each part with poses toward the pose it is sent to, at the part's own `move_seconds`,
## through the one `PartMover` (ADR-0010 Decision 6), and lets each puzzle's `PuzzleEval` say where
## its parts go. System 14 (Shortcuts and mechanisms) has no design yet and is the parts' provisional
## owner; its design replaces this. A plain object handed what it needs: no node, no singleton.
##
## **Frame order** (ADR-0004 Decision 2, `w4_bodies`): `step_parts(delta, loads)` is step 1, before
## the bodies walk: each moving part goes along `PlacePart.pose_between` by `delta / move_seconds`
## and is moved by `PartMover.move_part`. `settle()` is step 4, after them: a part whose
## `take_blocked` answers true is put back to its `frame_start_xform` (its progress with it) and its
## id is added to `blocks`; a part that reached its pose unblocked has arrived, and a trigger's
## arrival fires its puzzle (`PuzzleEval.arrive`), which may send other parts on their way.
##
## **Triggers**: a lever is thrown by `use(trigger_id)` (interaction input is out of scope: a test
## or, later, the Interaction system calls it), toggling between `rest` and `on` (a `latch` only
## goes `on`). A plate is loaded while a body stands on its part (`loads`, the part ids the bodies
## stood on at the last step, read as riding reads them: `WalkerState.part_under` while
## `ON_MOVER`); it goes `down` while loaded, and a plate not in `latch` mode starts back to `rest` in
## the first `step_parts` that finds it unloaded, the frame after the load left. Each use or load is
## kept in `steps` in the bake's words (`PlacePuzzleSolve`'s "use <kind> '<id>' to '<pose>'"), so a
## test compares the run with the bake's solution.
##
## A frame with no change allocates nothing (story 054 criterion 4): every figure is kept in packed
## arrays made at `_init`.
##
## Example:
## [codeblock]
## var runner := PuzzleRunner.new(mover, manifest.parts, manifest.puzzles, manifest.placements)
## runner.use(&"gate_court/lever/gate")
## runner.step_parts(delta, loads)    # step 1 of w4_bodies
## # ... the bodies walk (steps 2 and 3)
## runner.settle()                    # step 4
## [/codeblock]
class_name PuzzleRunner
extends RefCounted

## A plate's pose under weight and a lever's thrown pose, as the kit names them.
const PLATE_DOWN: StringName = &"down"
const LEVER_ON: StringName = &"on"
## The trigger mode that never goes back by itself.
const LATCH: String = "latch"
## The shortest move a part is given when its `move_seconds` is not above 0 (a part baked before
## story 054): it then reaches its pose in one frame. Not a tuning value.
const MOVE_SECONDS_MIN: float = 1e-6

## Each block reported, the part's id, in the order `settle` met them. The reader clears it.
var blocks: Array[StringName] = []
## Each use and load in the bake's words, in order: "use lever '<id>' to 'on'".
var steps: PackedStringArray = PackedStringArray()

var _mover: PartMover = null
var _ids: Array[StringName] = []
var _parts: Array[PlacePart] = []
var _poses: Array[Array] = []
var _pose_xforms: Array[Array] = []
var _from: PackedInt32Array = PackedInt32Array()
var _to: PackedInt32Array = PackedInt32Array()
var _t: PackedFloat64Array = PackedFloat64Array()
var _t_start: PackedFloat64Array = PackedFloat64Array()
var _moved: PackedByteArray = PackedByteArray()
var _kind: Array[StringName] = []
var _mode: PackedStringArray = PackedStringArray()
# Per part: its puzzle and element there (-1 when in none); per puzzle, each element's part.
var _puzzle_of: PackedInt32Array = PackedInt32Array()
var _element_of: PackedInt32Array = PackedInt32Array()
var _evals: Array[PuzzleEval] = []
var _element_parts: Array[PackedInt32Array] = []
var _plates: PackedInt32Array = PackedInt32Array()


## Owns every part of `parts` that has a pose but rest, moving it with `mover`; `puzzles` are the
## place's puzzles (an evaluator each) and `triggers` its placements (the triggers among them give
## each trigger part its kind and mode). Every part starts at rest.
func _init(mover: PartMover, parts: Array[PlacePart], puzzles: Array[PuzzleInfo],
		triggers: Array[PlacementInfo]) -> void:
	_mover = mover
	var trigger_of: Dictionary[String, PlacementInfo] = {}
	for info: PlacementInfo in triggers:
		if info.kind == PuzzleEval.LEVER or info.kind == PuzzleEval.PLATE or info.kind == PuzzleEval.COUNTERWEIGHT:
			trigger_of[info.id] = info
	for part: PlacePart in parts:
		if part.poses.is_empty():
			continue
		var names: Array[StringName] = PuzzleEval.pose_list(part)
		var xforms: Array[Transform3D] = []
		for pose: StringName in names:
			xforms.append(part.poses.get(pose, Transform3D.IDENTITY))
		var info: PlacementInfo = trigger_of.get(String(part.id))
		_ids.append(part.id)
		_parts.append(part)
		_poses.append(names)
		_pose_xforms.append(xforms)
		var rest: int = names.find(PlacePart.REST)
		_from.append(rest)
		_to.append(rest)
		_t.append(0.0)
		_t_start.append(0.0)
		_moved.append(0)
		_kind.append(info.kind if info != null else &"")
		_mode.append(str(info.data.get("mode", "")) if info != null else "")
		_puzzle_of.append(-1)
		_element_of.append(-1)
		if info != null and info.kind == PuzzleEval.PLATE:
			_plates.append(_ids.size() - 1)
	for puzzle: PuzzleInfo in puzzles:
		var eval: PuzzleEval = PuzzleEval.new(puzzle, parts, triggers)
		var element_parts: PackedInt32Array = PackedInt32Array()
		for e: int in eval.element_ids.size():
			var i: int = _ids.find(StringName(eval.element_ids[e]))
			element_parts.append(i)
			if i >= 0 and _puzzle_of[i] < 0:
				_puzzle_of[i] = _evals.size()
				_element_of[i] = e
		_evals.append(eval)
		_element_parts.append(element_parts)


## Throws lever `trigger_id`: from `rest` toward `on`, or from `on` back to `rest` unless it latches.
## Refused (false) for no lever this runner owns, or one still moving.
func use(trigger_id: StringName) -> bool:
	var i: int = _ids.find(trigger_id)
	if i < 0 or _kind[i] != PuzzleEval.LEVER or _from[i] != _to[i]:
		return false
	var on: int = _poses[i].find(LEVER_ON)
	var rest: int = _poses[i].find(PlacePart.REST)
	var target: int = on if _from[i] == rest else rest
	if on < 0 or (target == rest and _mode[i] == LATCH):
		return false
	_send(i, target)
	steps.append("use %s '%s' to '%s'" % [_kind[i], trigger_id, _poses[i][target]])
	return true


## Sends part `part_id` toward its pose `pose` (system 14's stand-in for a part no puzzle drives).
## False for a part or pose it does not own.
func drive(part_id: StringName, pose: StringName) -> bool:
	var i: int = _ids.find(part_id)
	var p: int = _poses[i].find(pose) if i >= 0 else -1
	if p < 0:
		return false
	_send(i, p)
	return true


## Step 1 of `w4_bodies`: loads and lets up the plates by `loads` (the part ids the bodies stand on),
## then moves every part on its way by `delta` seconds through the `PartMover`.
func step_parts(delta: float, loads: Array[StringName]) -> void:
	for i: int in _plates:
		var down: int = _poses[i].find(PLATE_DOWN)
		var rest: int = _poses[i].find(PlacePart.REST)
		var loaded: bool = loads.has(_ids[i])
		if loaded and _to[i] != down and down >= 0:
			_send(i, down)
			steps.append("use %s '%s' to '%s'" % [_kind[i], _ids[i], PLATE_DOWN])
		elif not loaded and _to[i] == down and _mode[i] != LATCH:
			_send(i, rest)
	for i: int in _ids.size():
		_t_start[i] = _t[i]
		_moved[i] = 0
		if _from[i] == _to[i]:
			continue
		var seconds: float = maxf(_parts[i].move_seconds, MOVE_SECONDS_MIN)
		_t[i] = minf(1.0, _t[i] + delta / seconds)
		_moved[i] = 1
		_mover.move_part(_ids[i], _xform(i))


## Step 4 of `w4_bodies`: each part moved this frame that a body blocked goes back to its frame-start
## transform and progress, its id added to `blocks`; each that reached its pose unblocked arrives,
## and a trigger's arrival fires its puzzle.
func settle() -> void:
	for i: int in _ids.size():
		if _moved[i] == 0:
			continue
		_moved[i] = 0
		if _mover.take_blocked(_ids[i]):
			_mover.move_part(_ids[i], _mover.frame_start_xform(_ids[i]))
			_t[i] = _t_start[i]
			blocks.append(_ids[i])
			continue
		if _t[i] < 1.0:
			continue
		_from[i] = _to[i]
		_t[i] = 0.0
		if _puzzle_of[i] >= 0 and _kind[i] != &"" and _kind[i] != PuzzleEval.COUNTERWEIGHT:
			var k: int = _puzzle_of[i]
			_evals[k].arrive(_element_of[i], _from[i])
			_follow(k)


## The pose part `part_id` is at or on its way to; `&""` for a part it does not own.
func pose_of(part_id: StringName) -> StringName:
	var i: int = _ids.find(part_id)
	return _poses[i][_to[i]] if i >= 0 else &""


## True while part `part_id` is on its way between two poses.
func is_moving(part_id: StringName) -> bool:
	var i: int = _ids.find(part_id)
	return i >= 0 and _from[i] != _to[i]


## How far part `part_id` is on its way, 0 to 1 (0 when it stands at a pose).
func progress_of(part_id: StringName) -> float:
	var i: int = _ids.find(part_id)
	return _t[i] if i >= 0 else 0.0


## The evaluator of puzzle `puzzle_id`, or null.
func eval_of(puzzle_id: String) -> PuzzleEval:
	for eval: PuzzleEval in _evals:
		if eval.id == puzzle_id:
			return eval
	return null


# Sends part `i` toward pose `p`: back the way it came when `p` is where it came from, else from
# where it stands. A part sent to a third pose mid-way starts from the pose it was heading to, a
# jump; no kit part has three poses today, and system 14's owner replaces this stand-in.
func _send(i: int, p: int) -> void:
	if p == _to[i]:
		return
	if p == _from[i]:
		_from[i] = _to[i]
		_to[i] = p
		_t[i] = 1.0 - _t[i]
		return
	if _from[i] != _to[i]:
		_from[i] = _to[i]
	_to[i] = p
	_t[i] = 0.0


# Sends each part puzzle `k` drives toward the pose its evaluator now gives it.
func _follow(k: int) -> void:
	var eval: PuzzleEval = _evals[k]
	var element_parts: PackedInt32Array = _element_parts[k]
	for e: int in element_parts.size():
		var i: int = element_parts[e]
		if i < 0 or _puzzle_of[i] != k:
			continue
		if _kind[i] == PuzzleEval.LEVER or _kind[i] == PuzzleEval.PLATE:
			continue
		_send(i, eval.pose_of(e))


# Part `i`'s transform in the place's space at its progress.
func _xform(i: int) -> Transform3D:
	var xforms: Array = _pose_xforms[i]
	return _parts[i].rest_transform * PlacePart.pose_between(xforms[_from[i]], xforms[_to[i]], _t[i])
