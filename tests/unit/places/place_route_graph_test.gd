## Place pipeline story 069: the route graph per size class (ADR-0020 Decisions 6 and 7; ADR-0010
## Decision 12). Pieces joined where a class's navigation polygons share an edge (within a cell and
## across a cell border), costed by the walk between the pieces' anchors, gated by the parts whose
## swept volume crosses the way; five CSR graphs and their reversed reads; `RouteGates` and
## `FakeRouteGates`.
##
## The corridor and the step are baked by the engine (`PlaceNavBake.bake_cell`); the gates, the
## border rise, the ladder and the 1,000-piece grid use hand-made meshes, corners shared as the
## engine's are.
extends "res://tests/support/test_case.gd"

## The bake's navigation voxel, as `place_nav_knobs.json` ships it.
const VOXEL: float = 0.125
## The corridor fixture's cell side: four cells along x, -1 to 2, so pieces 1 and 2 are whole cells.
const CORRIDOR_CELL: float = 12.0
## The corridor's width: under a large body's 2.0 m, over a medium body's 1.25 m.
const CORRIDOR_WIDTH: float = 1.8
## The walk between the two whole pieces' middles, measured on the fixture: 6 m to 18 m along x.
const CORRIDOR_WALK: float = 12.0
## Criterion 1's tolerance on the cost.
const COST_TOLERANCE: float = 0.1
## The class names in graph order: ADR-0010 Decision 12's four, then the party's rule-25 class.
const NAMES: PackedStringArray = ["small", "medium", "large", "huge", "rule_25"]
## A class's climb (`agent_max_climb`, 0.375 m for every class and for rule 25).
const CLIMB: float = 0.375
## A riser deeper than rule 25's `step_height` (0.4 m) and one a class climbs.
const DEEP_RISER: float = 0.45
const LOW_RISER: float = 0.25
## The gate row: six pieces of 4 m along x in one 64 m cell, shared edges at x 4, 8, 12, 16, 20.
const ROW_CELL: float = 64.0
const ROW_PIECE: float = 4.0
const ROW_PIECES: int = 6
## The grid for the budget: 25 by 40 pieces of 12 m, one polygon a piece.
const GRID_ROWS: int = 25
const GRID_COLUMNS: int = 40
const GRID_SIDE: float = 12.0
## Criterion 6's budget, in bytes.
const BUDGET: int = 200 * 1024
## The calls whose allocations are counted.
const CALLS: int = 10000


# --- criterion 1: a corridor, each class that fits ---------------------------------------------

func test_a_12_m_corridor_joins_its_pieces_both_ways_for_each_class_that_fits() -> void:
	# Arrange
	var routes: PlaceClassRoutes = _corridor_routes(0.0)

	# Act
	var fits: Array[bool] = []
	var costs: Array[float] = []
	for k: int in NAMES.size():
		var there: float = _cost(routes.graphs[k], 1, 2)
		var back: float = _cost(routes.graphs[k], 2, 1)
		fits.append(not is_nan(there) and not is_nan(back))
		costs.append(there)
		if fits[k]:
			assert_almost_eq(back, there, 0.0001, "%s: the same walk back" % NAMES[k])

	# Assert
	assert_eq(fits, [true, true, false, false, true] as Array[bool], "small, medium and rule 25 fit 1.8 m; large and huge do not")
	for k: int in [0, 1, 4]:
		assert_almost_eq(costs[k], CORRIDOR_WALK, COST_TOLERANCE, "%s: the walk from piece 1's middle to piece 2's" % NAMES[k])


func test_a_class_too_large_for_the_corridor_has_no_edge_at_all() -> void:
	var routes: PlaceClassRoutes = _corridor_routes(0.0)

	var large: int = routes.graphs[2].edge_count()
	var huge: int = routes.graphs[3].edge_count()

	assert_eq(large, 0, "large: no edge")
	assert_eq(huge, 0, "huge: no edge")


# --- criterion 2: across a cell border -----------------------------------------------------------

func test_a_corridor_across_three_cell_borders_joins_each_pair_of_neighbours_only() -> void:
	var routes: PlaceClassRoutes = _corridor_routes(0.0)

	var joined: Array[Vector2i] = _pairs(routes.graphs[0])

	assert_eq(joined, [Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 2), Vector2i(2, 1), Vector2i(2, 3), Vector2i(3, 2)] as Array[Vector2i],
			"each border joins the cells either side, as the joined maps do, and nothing else")


func test_border_edges_join_within_the_climb_and_not_past_it() -> void:
	var low: PlaceClassRoutes = _border_routes(LOW_RISER)
	var deep: PlaceClassRoutes = _border_routes(DEEP_RISER)

	var low_pairs: Array[Vector2i] = _pairs(low.graphs[0])
	var deep_pairs: Array[Vector2i] = _pairs(deep.graphs[0])

	assert_eq(low_pairs, [Vector2i(0, 1), Vector2i(1, 0)] as Array[Vector2i], "0.25 m at the border: joined")
	assert_eq(deep_pairs, [] as Array[Vector2i], "0.45 m at the border: a riser no class climbs, not joined")


# --- criterion 3: gates -----------------------------------------------------------------------------

func test_a_door_portcullis_lift_and_drawbridge_gate_the_edges_their_swept_volumes_touch() -> void:
	# Arrange
	var parts: Array[PlacePart] = _gate_parts()

	# Act
	var routes: PlaceClassRoutes = _row_routes(parts, [], false)
	var gates: Array[StringName] = []
	for a: int in ROW_PIECES - 1:
		var gate: int = _gate(routes.graphs[0], a, a + 1)
		gates.append(routes.gate_parts[gate] if gate >= 0 else &"")
		assert_eq(_gate(routes.graphs[0], a + 1, a), gate, "edge %d back carries the same gate" % a)

	# Assert
	assert_eq(gates, [&"row/door", &"row/portcullis", &"row/lift", &"row/drawbridge", &""] as Array[StringName],
			"each swept volume gates its edge; the edge at x 20 has none")
	assert_eq(routes.gate_parts, [&"row/door", &"row/portcullis", &"row/lift", &"row/drawbridge"] as Array[StringName],
			"the decoy far from every edge gates nothing")


func test_a_portcullis_raised_clear_of_the_edge_gates_it_by_its_travel_alone() -> void:
	var parts: Array[PlacePart] = _gate_parts()
	parts[1].travel = Vector3.ZERO

	var routes: PlaceClassRoutes = _row_routes(parts, [], false)

	assert_eq(_gate(routes.graphs[0], 1, 2), RouteGraph.NO_GATE, "its rest box alone is 2.6 m above the edge")


func test_gate_part_id_names_the_part_through_the_piece_table() -> void:
	var routes: PlaceClassRoutes = _row_routes(_gate_parts(), [], false)
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.route_classes = routes.graphs
	manifest.gate_parts = routes.gate_parts
	var table: PieceTable = PieceTable.new()
	table.refill(manifest)
	var to_out: PackedInt32Array = PackedInt32Array()
	var cost_out: PackedFloat32Array = PackedFloat32Array()
	var gate_out: PackedInt32Array = PackedInt32Array()

	var count: int = table.edges_from(0, 2, to_out, cost_out, gate_out)

	assert_eq(table.route_class_count(), NAMES.size(), "five classes held")
	assert_eq(count, 2, "piece 2 has two edges")
	if count == 2:
		assert_eq([to_out[0], to_out[1]], [1, 3], "to pieces 1 and 3")
		assert_eq(table.gate_part_id(gate_out[0]), &"row/portcullis", "its edge to 1")
		assert_eq(table.gate_part_id(gate_out[1]), &"row/lift", "its edge to 3")
	assert_eq(table.gate_part_id(-1), &"", "no gate names no part")
	assert_eq(table.gate_part_id(99), &"", "past the gates names no part")


func test_swept_box_is_the_rest_box_joined_with_it_moved_by_the_travel() -> void:
	var part: PlacePart = PlacePart.new()
	part.rest_transform = Transform3D(Basis.IDENTITY, Vector3(10, 2, 0))
	part.local_box = AABB(Vector3(-1, 0, -0.1), Vector3(2, 3, 0.2))
	part.travel = Vector3(0, -2, 0)

	var swept: AABB = part.swept_box()

	assert_eq(swept, AABB(Vector3(9, 0, -0.1), Vector3(2, 5, 0.2)), "from the floor to the raised top")


func test_the_builder_s_travel_sets_the_open_part_s_and_is_refused_outside_one() -> void:
	var builder: PlaceBuilder = PlaceBuilder.new(1, Color(0.5, 0.5, 0.5, 1.0), [&"stone"] as Array[StringName], null)
	builder.part("row/gate", &"gate")
	builder.travel(Vector3(0, 3, 0))
	builder.end_part()
	builder.travel(Vector3.ONE)

	var parts: Array[PlacePart] = builder.parts()
	var errors: PackedStringArray = builder.errors()

	assert_eq(parts[0].travel, Vector3(0, 3, 0), "the part's travel")
	assert_eq(errors, PackedStringArray(["travel #2: no part is open"]), "the second call refused")


# --- criterion 4: drops and ladders -------------------------------------------------------------

func test_a_riser_deeper_than_step_height_inside_a_cell_is_no_edge_for_any_class() -> void:
	var deep: PlaceClassRoutes = _step_routes(DEEP_RISER)
	var low: PlaceClassRoutes = _step_routes(LOW_RISER)

	var deep_edges: int = 0
	for graph: RouteGraph in deep.graphs:
		deep_edges += graph.edge_count()
	var low_pairs: Array[Vector2i] = _pairs(low.graphs[0])

	assert_eq(deep_edges, 0, "a 0.45 m riser joins nothing in any class")
	assert_eq(low_pairs, [Vector2i(0, 1), Vector2i(1, 0)] as Array[Vector2i], "a 0.25 m step joins the floors")


func test_a_ladder_join_is_an_edge_only_while_ladders_are_traversable() -> void:
	var ladder: JoinInfo = _join(&"ladder", Vector3(2, 0, 1), Vector3(22, 0, 1))
	var drop: JoinInfo = _join(&"drop", Vector3(6, 0, 1), Vector3(18, 0, 1))

	var on: PlaceClassRoutes = _row_routes([], [ladder, drop], true, true)
	var off: PlaceClassRoutes = _row_routes([], [ladder, drop], false, true)

	assert_almost_eq(_cost(on.graphs[0], 0, 5), 20.0, 0.0001, "the ladder there")
	assert_almost_eq(_cost(on.graphs[0], 5, 0), 20.0, 0.0001, "and back")
	assert_true(is_nan(_cost(off.graphs[0], 0, 5)), "no ladder edge while ladders_traversable is false")
	assert_true(is_nan(_cost(on.graphs[0], 1, 4)), "a drop is never a creature edge")


func test_a_lift_join_is_an_edge_each_way_gated_by_its_part() -> void:
	var lift: PlacePart = _part("row/lift_far", AABB(Vector3(40, 0, 40), Vector3(2, 2, 2)), Vector3.ZERO)
	var join: JoinInfo = _join(&"lift", Vector3(2, 0, 1), Vector3(22, 0, 1))
	join.part = &"row/lift_far"

	var routes: PlaceClassRoutes = _row_routes([lift], [join], false, true)

	assert_eq(routes.gate_parts, [&"row/lift_far"] as Array[StringName], "the lift's part is a gate")
	assert_eq(_gate(routes.graphs[0], 0, 5), 0, "there, gated")
	assert_eq(_gate(routes.graphs[0], 5, 0), 0, "and back, gated")


# --- criterion 5: five CSR graphs, allocation-free reads ---------------------------------------

func test_five_classes_give_five_csr_graphs_in_class_order() -> void:
	var routes: PlaceClassRoutes = _row_routes([], [], false)

	var names: PackedStringArray = PackedStringArray()
	for graph: RouteGraph in routes.graphs:
		names.append(String(graph.nav_class))
		assert_eq(graph.offsets.size(), ROW_PIECES + 1, "%s: one offset a piece and one more" % graph.nav_class)
		assert_eq(graph.cost.size(), graph.to.size(), "%s: a cost an edge" % graph.nav_class)
		assert_eq(graph.gate.size(), graph.to.size(), "%s: a gate an edge" % graph.nav_class)

	assert_eq(names, NAMES, "the four classes, then rule 25")


func test_edges_from_and_edges_into_fill_their_arrays_and_grow_them_only_when_short() -> void:
	# Arrange: one-way edges 0 to 1, 0 to 3 (gate 0), 1 to 3 and 2 to 0, handed in out of order.
	var graph: RouteGraph = RouteGraph.make(&"one_way", 4, PackedInt32Array([2, 1, 0, 0]), PackedInt32Array([0, 3, 3, 1]),
			PackedFloat32Array([4.0, 3.0, 9.0, 5.0]), PackedInt32Array([-1, -1, 0, -1]))
	var a: PackedInt32Array = PackedInt32Array([7, 7, 7, 7])
	var b: PackedFloat32Array = PackedFloat32Array([7, 7, 7, 7])
	var c: PackedInt32Array = PackedInt32Array([7, 7, 7, 7])

	# Act
	var out_count: int = graph.edges_from(0, a, b, c)
	var out: Array = [a.slice(0, 2), b.slice(0, 2), c.slice(0, 2)]
	var in_count: int = graph.edges_into(3, a, b, c)
	var into: Array = [a.slice(0, 2), b.slice(0, 2), c.slice(0, 2)]
	var into_zero: int = graph.edges_into(0, a, b, c)
	var zero: Array = [a[0], b[0], c[0]]
	var none: int = graph.edges_into(2, a, b, c)

	# Assert
	assert_eq(out_count, 2, "two edges leave piece 0")
	assert_eq(out, [PackedInt32Array([1, 3]), PackedFloat32Array([5, 9]), PackedInt32Array([-1, 0])], "to 1, and to 3 gated")
	assert_eq(in_count, 2, "two edges arrive at piece 3")
	assert_eq(into, [PackedInt32Array([0, 1]), PackedFloat32Array([9, 3]), PackedInt32Array([0, -1])], "from 0 gated, and from 1")
	assert_eq(into_zero, 1, "one edge arrives at piece 0")
	assert_eq(zero, [2, 4.0, -1], "from 2")
	assert_eq(none, 0, "one-way: nothing arrives at piece 2")
	assert_eq([a.size(), b.size(), c.size()], [4, 4, 4], "long enough arrays are not resized")


func test_10000_edge_reads_through_the_piece_table_allocate_nothing() -> void:
	# Arrange
	var routes: PlaceClassRoutes = _row_routes(_gate_parts(), [], false)
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.route_classes = routes.graphs
	manifest.gate_parts = routes.gate_parts
	var table: PieceTable = PieceTable.new()
	table.refill(manifest)
	var to_out: PackedInt32Array = PackedInt32Array()
	var cost_out: PackedFloat32Array = PackedFloat32Array()
	var gate_out: PackedInt32Array = PackedInt32Array()
	table.edges_from(4, 2, to_out, cost_out, gate_out)
	var objects: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var memory: int = int(Performance.get_monitor(Performance.MEMORY_STATIC))

	# Act
	var total: int = 0
	for i: int in CALLS:
		total += table.edges_from(i % NAMES.size(), i % ROW_PIECES, to_out, cost_out, gate_out)
		total += table.edges_into(i % NAMES.size(), i % ROW_PIECES, to_out, cost_out, gate_out)

	# Assert
	assert_true(total > 0, "edges were read")
	assert_eq(int(Performance.get_monitor(Performance.OBJECT_COUNT)), objects, "no object made")
	assert_eq(int(Performance.get_monitor(Performance.MEMORY_STATIC)), memory, "no memory taken")


# --- criterion 6: the same bytes, the report, the budget ---------------------------------------

func test_the_same_meshes_baked_twice_give_the_same_graph_bytes() -> void:
	var first: PlaceClassRoutes = _corridor_routes(0.0)
	var second: PlaceClassRoutes = _corridor_routes(0.0)

	var a: PackedByteArray = _bytes(first)
	var b: PackedByteArray = _bytes(second)

	assert_true(a.size() > 0, "the graphs have bytes")
	assert_eq(a, b, "identical bytes")


func test_the_report_gives_edges_a_class_and_the_bytes() -> void:
	var routes: PlaceClassRoutes = _row_routes(_gate_parts(), [], false)

	var text: String = "\n".join(routes.lines)

	for k: int in NAMES.size():
		assert_true(text.contains("%s 10 edges" % NAMES[k]), "%s's edges: %s" % [NAMES[k], text])
	assert_true(text.contains("%d bytes in all" % routes.byte_count()), text)
	assert_true(text.contains("gates: row/door, row/portcullis, row/lift, row/drawbridge"), text)


func test_a_1000_piece_grid_stays_under_200_kb_and_its_reach_is_timed() -> void:
	# Arrange
	var pieces: FakePieceTable = FakePieceTable.new()
	var polygons: Array = []
	pieces.hold(GRID_ROWS * GRID_COLUMNS, 0)
	for r: int in GRID_ROWS:
		for c: int in GRID_COLUMNS:
			var x: float = float(c) * GRID_SIDE
			var z: float = float(r) * GRID_SIDE
			polygons.append(_rect(x, z, x + GRID_SIDE, z + GRID_SIDE, 0.0))
			pieces.add_box(AABB(Vector3(x, -1, z), Vector3(GRID_SIDE, 4, GRID_SIDE)), r * GRID_COLUMNS + c)
	var mesh: NavigationMesh = _mesh(polygons)
	var started: int = Time.get_ticks_usec()

	# Act
	var routes: PlaceClassRoutes = _routes_over({Vector2i(0, 0): mesh}, 1024.0, pieces, [], [], false)
	var built: float = float(Time.get_ticks_usec() - started) / 1e6
	var reach_seconds: float = _reach_seconds(routes.graphs[0], GRID_ROWS * GRID_COLUMNS)

	# Assert
	var edges: int = 2 * (GRID_ROWS * (GRID_COLUMNS - 1) + GRID_COLUMNS * (GRID_ROWS - 1))
	assert_eq(routes.graphs[0].edge_count(), edges, "four neighbours a piece")
	assert_true(routes.forward_byte_count() < BUDGET, "the five graphs: %d bytes" % routes.forward_byte_count())
	print("story 069 figures: 1,000-piece grid: %d edges a class; %d bytes forward, %d with the reversed reads; built in %.2f s; one class's reach from every piece %.2f s"
			% [edges, routes.forward_byte_count(), routes.byte_count(), built, reach_seconds])


# --- criterion 8: FakeRouteGates ------------------------------------------------------------------

func test_fake_route_gates_answer_per_part_and_count_each_open_and_close_once() -> void:
	# Arrange
	var gates: FakeRouteGates = FakeRouteGates.new()
	var serials: Array[int] = [gates.serial()]

	# Act
	gates.set_open(&"row/door", true)
	serials.append(gates.serial())
	gates.set_open(&"row/door", true)
	serials.append(gates.serial())
	gates.set_open(&"row/lift", false)
	serials.append(gates.serial())
	gates.set_open(&"row/lift", true)
	serials.append(gates.serial())
	gates.set_open(&"row/door", false)
	serials.append(gates.serial())
	var reads: Array[int] = [gates.serial(), gates.serial()]

	# Assert
	assert_eq(serials, [0, 1, 1, 1, 2, 3] as Array[int], "one a change, none for a repeat or a shut part shut again")
	assert_eq(reads, [3, 3] as Array[int], "reading changes nothing")
	assert_eq([gates.is_open(&"row/door"), gates.is_open(&"row/lift"), gates.is_open(&"row/never")], [false, true, false],
			"per part; a part never set is shut")


# --- helpers ---------------------------------------------------------------------------------------

# The corridor x -6 to 30, z 0 to 1.8, at 0, the second half raised by `rise` from x 12, baked per
# class in cells -1 to 2 of 12 m; piece n is cell n - 1.
func _corridor_routes(rise: float) -> PlaceClassRoutes:
	var faces: PackedVector3Array = PackedVector3Array()
	faces.append_array(_floor(-6.0, 0.0, 12.0, CORRIDOR_WIDTH, 0.0))
	faces.append_array(_floor(12.0, 0.0, 30.0, CORRIDOR_WIDTH, rise))
	var pieces: FakePieceTable = FakePieceTable.new()
	pieces.hold(4, 0)
	for n: int in 4:
		pieces.add_box(AABB(Vector3(float(n - 1) * CORRIDOR_CELL, -1, -1), Vector3(CORRIDOR_CELL, 4, 4)), n)
	var cells: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)]
	return _routes_over_baked(faces, cells, CORRIDOR_CELL, pieces)


# A floor x 0 to 20, z 0 to 6, its half from x 10 raised by `rise`, one 64 m cell; the low half is
# piece 0, the high half piece 1.
func _step_routes(rise: float) -> PlaceClassRoutes:
	var faces: PackedVector3Array = PackedVector3Array()
	faces.append_array(_floor(0.0, 0.0, 10.0, 6.0, 0.0))
	faces.append_array(_floor(10.0, 0.0, 20.0, 6.0, rise))
	faces.append_array(PackedVector3Array([Vector3(10, 0, 0), Vector3(10, rise, 0), Vector3(10, rise, 6),
			Vector3(10, 0, 0), Vector3(10, rise, 6), Vector3(10, 0, 6)]))
	var pieces: FakePieceTable = FakePieceTable.new()
	pieces.hold(2, 0)
	pieces.add_box(AABB(Vector3(0, -1, -1), Vector3(10, 4, 8)), 0)
	pieces.add_box(AABB(Vector3(10, -1, -1), Vector3(10, 4, 8)), 1)
	return _routes_over_baked(faces, [Vector2i(0, 0)] as Array[Vector2i], ROW_CELL, pieces)


# Two hand-made polygons either side of the border x 10 between 10 m cells, the east one `rise` up.
func _border_routes(rise: float) -> PlaceClassRoutes:
	var meshes: Dictionary = {
		Vector2i(0, 0): _mesh([_rect(6, 0, 10, 2, 0.0)]),
		Vector2i(1, 0): _mesh([_rect(10, 0, 14, 2, rise)]),
	}
	var pieces: FakePieceTable = FakePieceTable.new()
	pieces.hold(2, 0)
	pieces.add_box(AABB(Vector3(0, -1, -1), Vector3(10, 4, 4)), 0)
	pieces.add_box(AABB(Vector3(10, -1, -1), Vector3(10, 4, 4)), 1)
	return _routes_over(meshes, 10.0, pieces, [], [], false)


# The gate row: six 4 m pieces along x in one cell, one polygon each (`apart`: 2 m gaps between
# them, so nothing is shared), with `parts` and `joins`.
func _row_routes(parts: Array, joins: Array, ladders: bool, apart: bool = false) -> PlaceClassRoutes:
	var polygons: Array = []
	var pieces: FakePieceTable = FakePieceTable.new()
	pieces.hold(ROW_PIECES, 0)
	for n: int in ROW_PIECES:
		var x: float = float(n) * ROW_PIECE
		polygons.append(_rect(x + (0.5 if apart else 0.0), 0, x + ROW_PIECE - (0.5 if apart else 0.0), 2, 0.0))
		pieces.add_box(AABB(Vector3(x, -1, -1), Vector3(ROW_PIECE, 4, 4)), n)
	return _routes_over({Vector2i(0, 0): _mesh(polygons)}, ROW_CELL, pieces, parts, joins, ladders)


# Door at x 4 (in the way), portcullis at x 8 (raised 2.6 m, falling 2.6), lift at x 12 (below,
# rising 3), drawbridge at x 16 (upright 0.2 m off, falling 0.5 toward it and down), and a decoy far
# from every edge, in that order.
func _gate_parts() -> Array[PlacePart]:
	return [
		_part("row/door", AABB(Vector3(3.95, 0, 0), Vector3(0.1, 2, 2)), Vector3(0, 0, 1)),
		_part("row/portcullis", AABB(Vector3(7.9, 2.6, 0), Vector3(0.2, 2, 2)), Vector3(0, -2.6, 0)),
		_part("row/lift", AABB(Vector3(11, -3.5, 0), Vector3(2, 0.5, 2)), Vector3(0, 3, 0)),
		_part("row/drawbridge", AABB(Vector3(16.2, 0.5, 0), Vector3(0.3, 4, 2)), Vector3(-0.5, -0.5, 0)),
		_part("row/decoy", AABB(Vector3(30, 0, 30), Vector3(1, 1, 1)), Vector3(0, 1, 0)),
	] as Array[PlacePart]


func _part(id: String, box: AABB, travel: Vector3) -> PlacePart:
	var part: PlacePart = PlacePart.new()
	part.id = StringName(id)
	part.rest_transform = Transform3D(Basis.IDENTITY, box.position)
	part.local_box = AABB(Vector3.ZERO, box.size)
	part.travel = travel
	return part


func _join(kind: StringName, a: Vector3, b: Vector3) -> JoinInfo:
	var join: JoinInfo = JoinInfo.new()
	join.kind = kind
	join.a = a
	join.b = b
	return join


# Every class over the same hand-made meshes.
func _routes_over(meshes: Dictionary, cell: float, pieces: PieceView, parts: Array, joins: Array, ladders: bool) -> PlaceClassRoutes:
	var typed_parts: Array[PlacePart] = []
	typed_parts.assign(parts)
	var typed_joins: Array[JoinInfo] = []
	typed_joins.assign(joins)
	var routes: PlaceClassRoutes = PlaceClassRoutes.new(typed_parts, typed_joins, ladders)
	var all: Array[Dictionary] = []
	var climbs: PackedFloat64Array = PackedFloat64Array()
	for k: int in NAMES.size():
		all.append(meshes)
		climbs.append(CLIMB)
	routes.build(NAMES, climbs, all, cell, pieces)
	return routes


# Every class baked by the engine from `faces` in `cells`.
func _routes_over_baked(faces: PackedVector3Array, cells: Array[Vector2i], cell: float, pieces: PieceView) -> PlaceClassRoutes:
	var nav: PlaceNavBake = PlaceNavBake.new()
	nav.cell_size = VOXEL
	nav.cell_height = VOXEL
	var bodies: Array[NavClass] = [_body(&"small", 0.375, 2.0), _body(&"medium", 0.625, 2.5), _body(&"large", 1.0, 3.5),
			_body(&"huge", 1.5, 4.5), PlaceRule25Report.body()]
	var all: Array[Dictionary] = []
	var climbs: PackedFloat64Array = PackedFloat64Array()
	for body: NavClass in bodies:
		var by_cell: Dictionary[Vector2i, NavigationMesh] = {}
		for key: Vector2i in cells:
			var mesh: NavigationMesh = nav.bake_cell(faces, key, cell, body)
			by_cell[key] = mesh if mesh.get_polygon_count() > 0 else null
		all.append(by_cell)
		climbs.append(body.agent_max_climb)
	var routes: PlaceClassRoutes = PlaceClassRoutes.new([] as Array[PlacePart], [] as Array[JoinInfo], false)
	routes.build(NAMES, climbs, all, cell, pieces, faces)
	return routes


func _body(name_value: StringName, radius: float, height: float) -> NavClass:
	var body: NavClass = NavClass.new()
	body.name = name_value
	body.agent_radius = radius
	body.agent_height = height
	body.agent_max_climb = CLIMB
	body.agent_max_slope = 40.0
	return body


# Two up-facing triangles of the floor x0 to x1, z0 to z1 at height y, as `add_faces` takes them.
func _floor(x0: float, z0: float, x1: float, z1: float, y: float) -> PackedVector3Array:
	var a: Vector3 = Vector3(x0, y, z0)
	var b: Vector3 = Vector3(x1, y, z0)
	var c: Vector3 = Vector3(x1, y, z1)
	var d: Vector3 = Vector3(x0, y, z1)
	return PackedVector3Array([a, b, c, a, c, d])


func _rect(x0: float, z0: float, x1: float, z1: float, y: float) -> PackedVector3Array:
	return PackedVector3Array([Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)])


# A navigation mesh of `polygons`, corners at one place shared, as the engine's are.
func _mesh(polygons: Array) -> NavigationMesh:
	var mesh: NavigationMesh = NavigationMesh.new()
	var vertices: PackedVector3Array = PackedVector3Array()
	var index: Dictionary[Vector3, int] = {}
	var rows: Array[PackedInt32Array] = []
	for polygon: PackedVector3Array in polygons:
		var row: PackedInt32Array = PackedInt32Array()
		for p: Vector3 in polygon:
			if not index.has(p):
				index[p] = vertices.size()
				vertices.append(p)
			row.append(index[p])
		rows.append(row)
	mesh.set_vertices(vertices)
	for row: PackedInt32Array in rows:
		mesh.add_polygon(row)
	return mesh


# The cost of the ungated or first edge from `a` to `b`, or NAN when there is none.
func _cost(graph: RouteGraph, a: int, b: int) -> float:
	var e: int = _edge(graph, a, b)
	return graph.cost[e] if e >= 0 else NAN


# The gate of the first edge from `a` to `b`; -2 when there is no edge.
func _gate(graph: RouteGraph, a: int, b: int) -> int:
	var e: int = _edge(graph, a, b)
	return graph.gate[e] - 1 if e >= 0 else -2


func _edge(graph: RouteGraph, a: int, b: int) -> int:
	if a < 0 or a >= graph.piece_count():
		return -1
	for e: int in range(graph.offsets[a], graph.offsets[a + 1]):
		if graph.to[e] == b:
			return e
	return -1


func _pairs(graph: RouteGraph) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for a: int in graph.piece_count():
		for e: int in range(graph.offsets[a], graph.offsets[a + 1]):
			out.append(Vector2i(a, graph.to[e]))
	return out


func _bytes(routes: PlaceClassRoutes) -> PackedByteArray:
	var out: PackedByteArray = PackedByteArray()
	for graph: RouteGraph in routes.graphs:
		for field: Variant in [graph.nav_class, graph.offsets, graph.to, graph.cost, graph.gate, graph.into_offsets, graph.into_edge]:
			out.append_array(var_to_bytes(field))
	out.append_array(var_to_bytes(routes.gate_parts))
	return out


# The seconds `PlaceRouteReach.measure` takes over `graph` from every one of `pieces` pieces.
func _reach_seconds(graph: RouteGraph, pieces: int) -> float:
	var knobs: PlaceReportKnobs = PlaceReportKnobs.new()
	knobs.route_reach_max = 150.0
	knobs.activity_settle_max = 32
	knobs.activity_job_frames_warn = 6
	var started: int = Time.get_ticks_usec()
	PlaceRouteReach.measure("grid", PackedStringArray([String(graph.nav_class)]), pieces,
			[graph.offsets] as Array[PackedInt32Array], [graph.to] as Array[PackedInt32Array],
			[graph.cost] as Array[PackedFloat32Array], knobs)
	return float(Time.get_ticks_usec() - started) / 1e6
