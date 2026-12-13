## Stands in for ADR-0008's `CellStates` (Key Interfaces, `src/world/cell_states.gd`) until World
## structure builds it: per cell of the held place a `WorldQuery.CellState`, filled by hand in the
## world-query tests (world queries story 012). Same calls as the record, query half only (no
## navigation flags), plus `cell_size`, the read `PhysicsWorldQuery` walks its grid by.
##
## Lead ruling needed: ADR-0008's `CellStates` takes `cell_size` in `_init` but names no read of
## it; `PhysicsWorldQuery` reads `cells.cell_size` once at `setup`, so the real class needs it too.
##
## Usage:
## [codeblock]
## var cells: StandInCellStates = StandInCellStates.new(64.0, 1)
## cells.set_state("0_0", Rect2(0.0, 0.0, 64.0, 64.0), WorldQuery.CellState.QUERYABLE)
## query.setup(space.world, registry, cells, null, knobs, logger)
## [/codeblock]
class_name StandInCellStates
extends RefCounted

## The side of every cell's square, in metres (ADR-0001 Decision 6: 64 m to start).
var cell_size: float = 64.0
## How many times `state_at` has been asked. For tests.
var state_reads: int = 0

var _ids: Array[String] = []
var _squares: Array[Rect2] = []
var _states: Array[WorldQuery.CellState] = []


## A stand-in with no cell set: every point answers `NOT_LOADED`. `class_count` is kept for the
## record's signature only.
func _init(size: float, _class_count: int) -> void:
	cell_size = size


## The state of the cell whose half-open square (x and z) holds `point`; `NOT_LOADED` outside
## every cell (ADR-0008 Key Interfaces).
func state_at(point: Vector3) -> WorldQuery.CellState:
	state_reads += 1
	var plan: Vector2 = Vector2(point.x, point.z)
	for index: int in _squares.size():
		if _squares[index].has_point(plan):
			return _states[index]
	return WorldQuery.CellState.NOT_LOADED


## Sets the cell `cell_id` covering `square` (x and z) to `state`, adding it on first use.
func set_state(cell_id: String, square: Rect2, state: WorldQuery.CellState) -> void:
	var index: int = _ids.find(cell_id)
	if index < 0:
		_ids.append(cell_id)
		_squares.append(square)
		_states.append(state)
		return
	_squares[index] = square
	_states[index] = state


## Forgets every cell; the object is kept (refilled, never replaced).
func clear_all() -> void:
	_ids.clear()
	_squares.clear()
	_states.clear()
