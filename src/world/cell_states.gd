## Per cell of the held place: its query state (`WorldQuery.CellState`) and one navigation-ready
## flag per size class (ADR-0008 Decision 5, Key Interfaces `CellStates`). Written by World
## structure only; read by `PhysicsWorldQuery` (ADR-0010 Decision 2: a cell not `QUERYABLE` is a
## wall) and `ServerNavQuery`. Made once at Boot and refilled for every place, never replaced, so a
## reader's reference stays good across visits.
##
## A cell is a square in plan (x and z). A point belongs to the cell whose square holds it by
## `Rect2.has_point` (left and top edges in, right and bottom out), so a point on a shared edge is
## the right or lower cell's. `state_at` is `NOT_LOADED` outside every cell.
##
## Not thread-safe: main thread only, like every World structure call (ADR-0008 Guidelines).
## No read allocates.
##
## Usage:
## [codeblock]
## var cells: CellStates = CellStates.new(64.0, classes.size())   # Boot stage 7
## cells.set_state("0_0", Rect2(0.0, 0.0, 64.0, 64.0), WorldQuery.CellState.LOADING)
## cells.set_state("0_0", Rect2(0.0, 0.0, 64.0, 64.0), WorldQuery.CellState.QUERYABLE)
## cells.set_nav_ready("0_0", 0, true)
## cells.state_at(Vector3(10.0, 0.0, 10.0))     # QUERYABLE
## cells.nav_ready_at(Vector3(10.0, 0.0, 10.0), 0)   # true
## cells.clear_all()                            # when the place is freed; same object kept
## [/codeblock]
class_name CellStates
extends RefCounted

## The side of every cell's square, in metres. Read-only: set once by `_init`. A property, not a
## call, because `PhysicsWorldQuery.setup` reads `cells.cell_size` (world queries story 012).
var cell_size: float:
	get:
		return _cell_size

var _cell_size: float = 0.0
var _class_count: int = 0
var _ids: PackedStringArray = PackedStringArray()
var _squares: Array[Rect2] = []
var _states: Array[WorldQuery.CellState] = []
# One byte per cell per class, cell-major: cell i's class c is at i * _class_count + c.
var _nav_ready: PackedByteArray = PackedByteArray()


## A record with no cell set: every point reads `NOT_LOADED` and no class is ready.
## `class_count` is the number of size classes (`NavMaps.class_count()`).
func _init(size: float, class_count_value: int) -> void:
	_cell_size = size
	_class_count = maxi(class_count_value, 0)


## The number of size classes each cell keeps a navigation flag for.
func class_count() -> int:
	return _class_count


## How many cells are set. For World structure's checks and for tests.
func cell_count() -> int:
	return _ids.size()


## The state of the cell whose square holds `point` in plan; `NOT_LOADED` outside every cell.
## Makes no engine query (ADR-0010 Decision 2).
func state_at(point: Vector3) -> WorldQuery.CellState:
	var index: int = _index_at(point)
	if index < 0:
		return WorldQuery.CellState.NOT_LOADED
	return _states[index]


## True only when the cell holding `point` is `QUERYABLE` and `size_class` was marked ready on
## it; false outside every cell and for a class outside 0 to `class_count() - 1`.
func nav_ready_at(point: Vector3, size_class: int) -> bool:
	if size_class < 0 or size_class >= _class_count:
		return false
	var index: int = _index_at(point)
	if index < 0 or _states[index] != WorldQuery.CellState.QUERYABLE:
		return false
	return _nav_ready[index * _class_count + size_class] != 0


## World structure only. Sets cell `cell_id`, covering `square` in plan, to `state`, adding it
## (with no class ready) on first use. Setting a known cell again replaces its square and state
## and keeps its navigation flags.
func set_state(cell_id: String, square: Rect2, state: WorldQuery.CellState) -> void:
	var index: int = _ids.find(cell_id)
	if index >= 0:
		_squares[index] = square
		_states[index] = state
		return
	_ids.append(cell_id)
	_squares.append(square)
	_states.append(state)
	_nav_ready.resize(_ids.size() * _class_count)
	for size_class: int in _class_count:
		_nav_ready[(_ids.size() - 1) * _class_count + size_class] = 0


## World structure only. Marks `size_class`'s navigation on cell `cell_id` ready or not. Does
## nothing for a cell never set or a class outside 0 to `class_count() - 1`.
func set_nav_ready(cell_id: String, size_class: int, nav_ready: bool) -> void:
	if size_class < 0 or size_class >= _class_count:
		return
	var index: int = _ids.find(cell_id)
	if index < 0:
		return
	_nav_ready[index * _class_count + size_class] = 1 if nav_ready else 0


## Forgets every cell and flag; the object is kept (refilled, never replaced), and `cell_size`
## and `class_count` stay.
func clear_all() -> void:
	_ids.clear()
	_squares.clear()
	_states.clear()
	_nav_ready.clear()


func _index_at(point: Vector3) -> int:
	var plan: Vector2 = Vector2(point.x, point.z)
	for index: int in _squares.size():
		if _squares[index].has_point(plan):
			return index
	return -1
