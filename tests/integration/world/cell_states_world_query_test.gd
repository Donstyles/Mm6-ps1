## World structure story 001: the real `CellStates` drops in where world queries story 012's
## `StandInCellStates` stood. `PhysicsWorldQuery.setup` reads its `cell_size` and its `state_at`,
## so a ray from a `QUERYABLE` cell into a `LOADING` one meets the border (ADR-0010 Decision 2).
## The stand-in can be retired once world queries retypes `PhysicsWorldQuery.cells`.
extends "res://tests/support/test_case.gd"

## ADR-0001 Decision 6: 64 m cells to start.
const CELL: float = 64.0
## Rays fly this high over the floors.
const EYE_Y: float = 1.0
## The row the ray runs along, in the middle of both cells.
const ROW_Z: float = 32.0
## Points are compared to within a millimetre.
const TOLERANCE: float = 0.001

var _space: ScratchSpace
var _query: PhysicsWorldQuery


func before_each() -> void:
	_space = ScratchSpace.new()
	_space.add_trimesh(ScratchSpace.floor_faces(0.0, 0.0, CELL * 2.0, CELL, 0.0, 8.0),
			ScratchSpace.LAYER_CHUNK)


func after_each() -> void:
	_query = null
	_space.free_all()


func test_physics_world_query_reads_cell_states_and_walls_the_loading_cell() -> void:
	# Arrange
	var logger: Log = Log.new(RecordingLogSink.new())
	var cells: CellStates = CellStates.new(CELL, 1)
	cells.set_state("0_0", Rect2(0.0, 0.0, CELL, CELL), WorldQuery.CellState.QUERYABLE)
	cells.set_state("1_0", Rect2(CELL, 0.0, CELL, CELL), WorldQuery.CellState.LOADING)
	_query = PhysicsWorldQuery.new()
	_query.setup(_space.world, MoverRegistry.new(ClockView.new(), 4.0, logger), cells, null,
			CollisionKnobs.from_row(CollisionData.knobs()), logger)
	var ray: RayHit = RayHit.new()
	# Act
	var hit: bool = _query.ray(Vector3(32.0, EYE_Y, ROW_Z), Vector3(96.0, EYE_Y, ROW_Z),
			WorldQuery.MASK_WORLD, ray)
	# Assert
	assert_eq(_query.cell_state(Vector3(10.0, 0.0, 10.0)), WorldQuery.CellState.QUERYABLE)
	assert_eq(_query.cell_state(Vector3(70.0, 0.0, 10.0)), WorldQuery.CellState.LOADING)
	assert_eq(_query.cell_state(Vector3(10.0, 0.0, 300.0)), WorldQuery.CellState.NOT_LOADED)
	assert_true(hit, "a blocking hit")
	assert_eq(ray.kind, WorldQuery.HitKind.NOT_LOADED, "the border of the loading cell")
	assert_almost_eq(ray.point.x, CELL, TOLERANCE, "at the border")
