## World structure story 001: `CellStates` holds each cell's query state and its navigation
## readiness per size class, answers `NOT_LOADED` outside every cell, and is refilled, never
## replaced (ADR-0008 Decision 5 and Key Interfaces `CellStates`; ADR-0010 Decision 2).
extends "res://tests/support/test_case.gd"

## The side of every cell's square in these tests, in metres (ADR-0001 Decision 6 starts at 64).
const CELL_SIZE: float = 64.0
## Size classes in these tests (four, as `world_nav_classes.json` is planned to hold).
const CLASS_COUNT: int = 4
## Calls of each read made after the first in the allocation test (criterion 3).
const READS: int = 1000
## The class marked ready in criterion 2.
const READY_CLASS: int = 2

const INSIDE_0_0: Vector3 = Vector3(10.0, 3.0, 20.0)
const INSIDE_1_0: Vector3 = Vector3(70.0, -2.0, 40.0)
const OUTSIDE_BOTH: Vector3 = Vector3(10.0, 0.0, 200.0)
## On the edge `0_0` and `1_0` share: `Rect2.has_point` puts it in `1_0` (left edge in).
const SHARED_EDGE: Vector3 = Vector3(64.0, 0.0, 5.0)


func _two_cells() -> CellStates:
	var cells: CellStates = CellStates.new(CELL_SIZE, CLASS_COUNT)
	cells.set_state("0_0", Rect2(0.0, 0.0, CELL_SIZE, CELL_SIZE), WorldQuery.CellState.QUERYABLE)
	cells.set_state("1_0", Rect2(CELL_SIZE, 0.0, CELL_SIZE, CELL_SIZE), WorldQuery.CellState.LOADING)
	return cells


func test_two_cells_set_answer_their_state_inside_and_not_loaded_outside() -> void:
	# Arrange
	var cells: CellStates = _two_cells()
	# Act and assert
	assert_eq(cells.state_at(INSIDE_0_0), WorldQuery.CellState.QUERYABLE, "inside 0_0")
	assert_eq(cells.state_at(INSIDE_1_0), WorldQuery.CellState.LOADING, "inside 1_0")
	assert_eq(cells.state_at(OUTSIDE_BOTH), WorldQuery.CellState.NOT_LOADED, "outside both")
	assert_eq(cells.state_at(SHARED_EDGE), WorldQuery.CellState.LOADING, "shared edge is 1_0's")
	assert_eq(cells.cell_size, CELL_SIZE, "cell_size")
	assert_eq(cells.class_count(), CLASS_COUNT, "class_count")


func test_no_cell_set_answers_not_loaded_everywhere() -> void:
	var cells: CellStates = CellStates.new(CELL_SIZE, CLASS_COUNT)
	assert_eq(cells.state_at(Vector3.ZERO), WorldQuery.CellState.NOT_LOADED)
	assert_eq(cells.state_at(INSIDE_1_0), WorldQuery.CellState.NOT_LOADED)
	assert_false(cells.nav_ready_at(Vector3.ZERO, 0))


func test_set_state_again_moves_the_same_cell() -> void:
	var cells: CellStates = _two_cells()
	cells.set_state("1_0", Rect2(CELL_SIZE, 0.0, CELL_SIZE, CELL_SIZE), WorldQuery.CellState.QUERYABLE)
	assert_eq(cells.state_at(INSIDE_1_0), WorldQuery.CellState.QUERYABLE)
	assert_eq(cells.cell_count(), 2, "set twice is still one cell")


func test_nav_ready_only_for_the_marked_class_in_the_marked_cell() -> void:
	# Arrange
	var cells: CellStates = _two_cells()
	# Act
	cells.set_nav_ready("0_0", READY_CLASS, true)
	# Assert
	for size_class: int in CLASS_COUNT:
		assert_false(cells.nav_ready_at(INSIDE_1_0, size_class), "1_0 class %d" % size_class)
		assert_false(cells.nav_ready_at(OUTSIDE_BOTH, size_class), "outside class %d" % size_class)
		assert_eq(cells.nav_ready_at(INSIDE_0_0, size_class), size_class == READY_CLASS,
				"0_0 class %d" % size_class)


func test_nav_ready_on_a_cell_that_is_loading_reads_false() -> void:
	# A flag set on a cell that is not QUERYABLE does not answer: navigation needs the cell's bodies.
	var cells: CellStates = _two_cells()
	cells.set_nav_ready("1_0", READY_CLASS, true)
	assert_false(cells.nav_ready_at(INSIDE_1_0, READY_CLASS))


func test_nav_ready_set_false_clears_it_and_bad_class_or_cell_reads_false() -> void:
	var cells: CellStates = _two_cells()
	cells.set_nav_ready("0_0", READY_CLASS, true)
	cells.set_nav_ready("0_0", READY_CLASS, false)
	cells.set_nav_ready("9_9", 0, true)
	cells.set_nav_ready("0_0", CLASS_COUNT, true)
	assert_false(cells.nav_ready_at(INSIDE_0_0, READY_CLASS), "cleared")
	assert_false(cells.nav_ready_at(INSIDE_0_0, CLASS_COUNT), "class past the count")
	assert_false(cells.nav_ready_at(INSIDE_0_0, -1), "negative class")


func test_clear_all_keeps_the_object_and_forgets_every_cell() -> void:
	# Arrange
	var cells: CellStates = _two_cells()
	cells.set_nav_ready("0_0", READY_CLASS, true)
	var reader: CellStates = cells
	# Act
	cells.clear_all()
	# Assert
	assert_true(is_same(reader, cells), "the reader holds the same object")
	assert_eq(reader.cell_count(), 0)
	for point: Vector3 in [INSIDE_0_0, INSIDE_1_0, OUTSIDE_BOTH]:
		assert_eq(reader.state_at(point), WorldQuery.CellState.NOT_LOADED, "at %s" % point)
		for size_class: int in CLASS_COUNT:
			assert_false(reader.nav_ready_at(point, size_class), "class %d at %s" % [size_class, point])
	assert_eq(reader.cell_size, CELL_SIZE, "cell_size kept")


func test_clear_all_then_refill_answers_the_new_cells() -> void:
	var cells: CellStates = _two_cells()
	cells.clear_all()
	cells.set_state("0_1", Rect2(0.0, CELL_SIZE, CELL_SIZE, CELL_SIZE), WorldQuery.CellState.QUERYABLE)
	cells.set_nav_ready("0_1", 0, true)
	assert_eq(cells.state_at(INSIDE_0_0), WorldQuery.CellState.NOT_LOADED)
	assert_eq(cells.state_at(Vector3(5.0, 0.0, 70.0)), WorldQuery.CellState.QUERYABLE)
	assert_true(cells.nav_ready_at(Vector3(5.0, 0.0, 70.0), 0))
	assert_false(cells.nav_ready_at(Vector3(5.0, 0.0, 70.0), 1))


func test_reads_after_the_first_allocate_nothing() -> void:
	# Arrange
	var cells: CellStates = _two_cells()
	cells.set_nav_ready("0_0", READY_CLASS, true)
	var sink: int = 0
	sink += _read_round(cells)
	var memory_before: int = OS.get_static_memory_usage()
	var objects_before: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	# Act
	for i: int in READS:
		sink += _read_round(cells)
	# Assert
	assert_eq(Performance.get_monitor(Performance.OBJECT_COUNT) - objects_before, 0.0, "objects made")
	assert_eq(OS.get_static_memory_usage() - memory_before, 0, "bytes allocated")
	assert_eq(sink, (READS + 1) * 4, "every read answered")


func _read_round(cells: CellStates) -> int:
	var hits: int = 0
	if cells.state_at(INSIDE_0_0) == WorldQuery.CellState.QUERYABLE:
		hits += 1
	if cells.state_at(OUTSIDE_BOTH) == WorldQuery.CellState.NOT_LOADED:
		hits += 1
	if cells.nav_ready_at(INSIDE_0_0, READY_CLASS):
		hits += 1
	if not cells.nav_ready_at(INSIDE_1_0, READY_CLASS):
		hits += 1
	return hits
