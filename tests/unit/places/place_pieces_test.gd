## Place pipeline story 068: the bake numbers every piece, one room's share of one cell, in cell
## order then room order (`PlacePieces`), and writes `pieces` and `piece_lookup`; `PieceTable.piece_at`
## gives a point's piece, or -1, without allocating, and is refilled, never replaced (ADR-0020
## Decision 1 and Key Interfaces; Decision 8's `place_pieces_max`).
##
## The fixture is two 64 m cells side by side, (0, 0) and (1, 0), with three rooms: the hall
## (room 0, z 0 to 24) and the yard (room 1, z 32 to 64) drawn in both cells, and the court (room 2,
## x 56 to 72, z 24 to 32) across the border with no triangles. Between them lies no box.
extends "res://tests/support/test_case.gd"

## The bake's cell side, as `place_bake_knobs.json` ships it.
const CELL: float = 64.0
## ADR-0020 Decision 8's `place_pieces_max`.
const PIECES_MAX: int = 4096
## The hall, yard and court as room numbers.
const HALL: int = 0
const YARD: int = 1
const COURT: int = 2
## A sample on walkable ground in the court's share of cell (0, 0), one in cell (1, 0), and one in
## no box.
const COURT_SAMPLE_0: Vector3 = Vector3(58.0, 0.05, 28.0)
const COURT_SAMPLE_1: Vector3 = Vector3(70.0, 0.05, 28.0)
const NO_BOX_SAMPLE: Vector3 = Vector3(40.0, 0.05, 28.0)
## The seeded points: how many, and the plan and heights they cover (a margin outside every cell).
const POINTS: int = 1000
const POINT_LOW: Vector3 = Vector3(-8.0, -1.0, -8.0)
const POINT_HIGH: Vector3 = Vector3(136.0, 9.0, 72.0)
## The calls whose allocations are counted.
const CALLS: int = 10000
## The visibility rows of the five-piece fixture (story 021), one byte a piece: piece 0 sees 0 and 2,
## piece 1 sees 1, piece 2 sees 0, 2 and 4, piece 3 sees 3, piece 4 sees 2 and 4.
const SEEN_ROWS: PackedByteArray = [0b00101, 0b00010, 0b10101, 0b01000, 0b10100]
## Every piece of the five-piece fixture's bit set: the row of a place with no table (lead ruling 8).
const ALL_FIVE: int = 0b11111


# --- numbering ----------------------------------------------------------------------------------

func test_two_cells_by_two_rooms_number_pieces_0_to_3_in_cell_then_room_order() -> void:
	# Arrange
	var numbered: PlacePieces = PlacePieces.new()
	# Act: the drawn rooms are listed out of order on purpose.
	numbered.number(_cells(), _cell_rooms(), _drawn(), PackedVector3Array(), CELL, PIECES_MAX)
	# Assert
	assert_eq(numbered.errors, PackedStringArray(), "no fault")
	assert_eq(numbered.count(), 4, "two rooms in two cells")
	assert_eq(numbered.pieces, PackedInt32Array([0, HALL, 0, YARD, 1, HALL, 1, YARD]), "cell index, room index")
	assert_eq(numbered.piece_lookup, PackedInt32Array([0, 2]), "each cell's first piece")


func test_a_room_with_boxes_but_no_triangles_gets_a_piece_where_walkable_ground_lies_in_its_share() -> void:
	# Arrange
	var numbered: PlacePieces = PlacePieces.new()
	# Act
	numbered.number(_cells(), _cell_rooms(), _drawn(), PackedVector3Array([COURT_SAMPLE_0, NO_BOX_SAMPLE]), CELL, PIECES_MAX)
	# Assert
	assert_eq(numbered.pieces, PackedInt32Array([0, HALL, 0, YARD, 0, COURT, 1, HALL, 1, YARD]),
			"the court has a piece in cell (0, 0) only, after the drawn rooms by room number")
	assert_eq(numbered.piece_lookup, PackedInt32Array([0, 3]), "cell (1, 0) starts after the court")
	assert_eq(numbered.sampled_only, 1, "one piece from a sample alone")


func test_a_room_with_boxes_but_no_triangles_and_no_walkable_ground_gets_no_piece() -> void:
	var numbered: PlacePieces = PlacePieces.new()
	numbered.number(_cells(), _cell_rooms(), _drawn(), PackedVector3Array([NO_BOX_SAMPLE]), CELL, PIECES_MAX)
	assert_eq(numbered.count(), 4, "no court piece")
	assert_eq(numbered.sampled_only, 0)


func test_the_walkable_samples_are_each_polygons_middle_and_corners_pulled_in_and_lifted() -> void:
	# Arrange: one square polygon, 0 to 4 m, at height 1.
	var mesh: NavigationMesh = NavigationMesh.new()
	mesh.set_vertices(PackedVector3Array([Vector3(0, 1, 0), Vector3(4, 1, 0), Vector3(4, 1, 4), Vector3(0, 1, 4)]))
	mesh.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	var meshes: Dictionary[Vector2i, NavigationMesh] = {Vector2i.ZERO: mesh}
	# Act
	var samples: PackedVector3Array = PlacePieces.walkable_samples(meshes, 0.05)
	# Assert
	assert_eq(samples.size(), 5, "the middle and four corners")
	if samples.size() == 5:
		assert_true(samples[0].is_equal_approx(Vector3(2, 1.05, 2)), "the middle: %s" % samples[0])
		assert_true(samples[1].is_equal_approx(Vector3(0.2, 1.05, 0.2)), "a corner pulled a tenth in: %s" % samples[1])


func test_4097_pieces_fail_naming_the_count_and_place_pieces_max_and_4096_pass() -> void:
	# Arrange
	var over: PlacePieces = PlacePieces.new()
	var at: PlacePieces = PlacePieces.new()
	# Act
	over.number(_row_of_cells(PIECES_MAX + 1), [] as Array[CellRooms], _one_room_each(PIECES_MAX + 1),
			PackedVector3Array(), CELL, PIECES_MAX)
	at.number(_row_of_cells(PIECES_MAX), [] as Array[CellRooms], _one_room_each(PIECES_MAX),
			PackedVector3Array(), CELL, PIECES_MAX)
	# Assert
	assert_eq(over.errors.size(), 1, str(over.errors))
	if over.errors.size() == 1:
		assert_true(over.errors[0].contains("4097") and over.errors[0].contains("place_pieces_max 4096"), over.errors[0])
	assert_eq(at.errors, PackedStringArray(), "4,096 pass")
	assert_eq(at.count(), PIECES_MAX)


func test_place_pieces_max_is_4096_in_the_shipped_bake_data_and_0_is_refused() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceBakeKnobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped file reads")
	if knobs != null:
		assert_eq(knobs.place_pieces_max, PIECES_MAX)
	var refused: PackedStringArray = PackedStringArray()
	assert_null(PlaceBakeKnobs.from_dict({"cell_size": 64, "collision_chunk_max": 2500, "place_collision_triangles_max": 1000000,
			"cold_bake_budget_seconds": 60, "cold_bake_warn_percent": 80, "ladders_traversable": false,
			"place_pieces_max": 0, "puzzle_states_max": 1000000, "blend_width": 1.5,
			"water_alpha_shallow": 0.35, "water_alpha_deep": 0.85, "water_alpha_depth": 1.0, "water_tile_metres": 2.5, "water_alpha_shore_depth": 0.08,
			"sky_haze_gap_max": 12, "sky_dome_margin": 200.0}, refused))
	assert_eq(refused.size(), 1, str(refused))


func test_the_pieces_step_runs_after_the_cells_and_before_the_route_graphs_and_the_visibility_table() -> void:
	var at: int = PlaceBake.ORDER.find(&"pieces")
	assert_eq(PlaceBake.ORDER[at - 1], &"cells", "after cells")
	assert_eq(PlaceBake.ORDER.slice(at + 1, at + 5), [&"route_classes", &"puzzle_solve", &"route_reach", &"visibility"] as Array[StringName],
			"before the route graphs (story 069), the puzzle search (story 053), their reach (story 081) and the visibility table (story 021)")
	assert_eq(PlaceBake.check_order(PlaceBake.steps()), PackedStringArray(), "every key it reads is written earlier")


func test_the_manifest_holds_pieces_and_piece_lookup_as_packed_ints() -> void:
	var manifest: PlaceManifest = PlaceManifest.new()
	assert_eq(typeof(manifest.pieces), TYPE_PACKED_INT32_ARRAY)
	assert_eq(typeof(manifest.piece_lookup), TYPE_PACKED_INT32_ARRAY)


func test_drawn_rooms_of_skips_a_parts_triangles_walked_only_triangles_and_no_room() -> void:
	# Arrange: five triangles of one cell; only the first two draw in a room mesh.
	var triangles: Array[BuilderTriangle] = []
	for spec: Array in [[HALL, -1, false], [HALL, -1, false], [YARD, 0, false], [COURT, -1, true], [-1, -1, false]]:
		var source: BuilderTriangle = BuilderTriangle.new()
		source.room = spec[0]
		source.part = spec[1]
		source.walked_only = spec[2]
		triangles.append(source)
	var mesh: BakeMesh = BakeMesh.new()
	mesh.sources = PackedInt32Array([0, 1, 2, 3, 4])
	# Act
	var drawn: PackedInt32Array = PlacePieces.drawn_rooms_of(mesh, triangles, PackedInt32Array([0, 1, 2, 3, 4]))
	# Assert
	assert_eq(drawn, PackedInt32Array([HALL]), "the hall once; the part's yard, the walked-only court and no room give none")


func test_the_pieces_step_fails_the_bake_past_place_pieces_max_and_writes_the_manifest_at_it() -> void:
	# Act
	var over: BakeContext = _step_run(PIECES_MAX + 1)
	var at: BakeContext = _step_run(PIECES_MAX)
	# Assert
	assert_true(over.report.failed(), "4,097 fail the bake (its exit is nonzero)")
	assert_true(over.report.text().contains("4097") and over.report.text().contains("place_pieces_max 4096"), over.report.text())
	assert_false(at.report.failed(), at.report.text())
	var manifest: PlaceManifest = PlaceManifestWriter.manifest_of(at)
	assert_eq(manifest.pieces.size(), PIECES_MAX * 2, "two ints a piece in the manifest")
	assert_eq(manifest.piece_lookup.size(), PIECES_MAX, "one first piece a cell")


# --- piece_at -----------------------------------------------------------------------------------

func test_piece_at_agrees_with_the_cell_and_room_at_over_1000_seeded_points() -> void:
	# Arrange
	var manifest: PlaceManifest = _manifest(PackedVector3Array([COURT_SAMPLE_0]))
	var table: PieceTable = PieceTable.new()
	table.refill(manifest)
	var points: PackedVector3Array = _seeded_points()
	var found: int = 0
	var none: int = 0
	# Act and assert
	for point: Vector3 in points:
		var expected: int = _expected_piece(manifest, point)
		assert_eq(table.piece_at(point), expected, "at %s" % point)
		if expected >= 0:
			found += 1
		else:
			none += 1
	assert_true(found > 0 and none > 0, "both kinds of answer are covered: %d pieces, %d none" % [found, none])


func test_piece_at_is_minus_1_in_no_box_outside_every_cell_in_a_room_with_no_piece_there_or_with_no_place() -> void:
	var table: PieceTable = PieceTable.new()
	assert_eq(table.piece_at(Vector3(10, 1, 10)), -1, "no place held")
	table.refill(_manifest(PackedVector3Array([COURT_SAMPLE_0])))
	assert_eq(table.piece_at(Vector3(10, 1, 10)), 0, "the hall in cell (0, 0)")
	assert_eq(table.piece_at(Vector3(100, 1, 40)), 4, "the yard in cell (1, 0)")
	assert_eq(table.piece_at(COURT_SAMPLE_0), 2, "the court in cell (0, 0)")
	assert_eq(table.piece_at(NO_BOX_SAMPLE), -1, "no box")
	assert_eq(table.piece_at(COURT_SAMPLE_1), -1, "the court in cell (1, 0), which has no court piece")
	assert_eq(table.piece_at(Vector3(-0.01, 1, 10)), -1, "just outside the first cell")
	assert_eq(table.piece_at(Vector3(128.0, 1, 10)), -1, "on the far edge of the last cell, outside it")
	assert_eq(table.piece_at(Vector3(64.0, 1, 10)), 3, "on the shared edge: the second cell's left edge is in")


func test_10000_piece_at_calls_allocate_nothing() -> void:
	# Arrange
	var table: PieceTable = PieceTable.new()
	table.refill(_manifest(PackedVector3Array([COURT_SAMPLE_0])))
	var points: PackedVector3Array = _seeded_points()
	var sink: int = 0
	for i: int in points.size():
		sink += table.piece_at(points[i])
	var once: int = sink
	sink = 0
	var memory_before: int = OS.get_static_memory_usage()
	var objects_before: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	# Act
	for i: int in CALLS:
		sink += table.piece_at(points[i % POINTS])
	# Assert
	assert_eq(Performance.get_monitor(Performance.OBJECT_COUNT) - objects_before, 0.0, "objects made")
	assert_eq(OS.get_static_memory_usage() - memory_before, 0, "bytes allocated")
	assert_eq(sink, once * (CALLS / POINTS), "the same answers every round")


# --- refill -------------------------------------------------------------------------------------

func test_a_table_refilled_with_a_second_place_is_the_same_object_with_its_figures_and_no_first_place_pieces() -> void:
	# Arrange
	var table: PieceTable = PieceTable.new()
	var held: PieceTable = table
	table.refill(_manifest(PackedVector3Array([COURT_SAMPLE_0])))
	assert_eq(table.piece_count(), 5, "first place")
	# Act: a second place of one cell and one room.
	table.refill(_one_room_manifest())
	# Assert
	assert_true(is_same(held, table), "the same object")
	assert_eq(table.piece_count(), 1, "the second place's pieces")
	assert_eq(table.far_form_count(), 0, "the second place's far forms (none until story 070)")
	for piece: int in range(1, 5):
		assert_eq(table.cell_of_piece(piece), -1, "piece %d has no cell" % piece)
		assert_eq(table.room_of_piece(piece), -1, "piece %d has no room" % piece)
		assert_false(table.has_piece(piece), "piece %d is gone" % piece)
	assert_eq(table.piece_at(Vector3(100, 1, 40)), -1, "the first place's second cell is no cell now")
	assert_eq(table.piece_at(Vector3(10, 1, 10)), 0, "the second place's one piece")
	table.refill(null)
	assert_eq(table.piece_count(), 0, "nothing held")
	assert_eq(table.piece_at(Vector3(10, 1, 10)), -1, "nothing held")


func test_the_fake_table_answers_its_boxes_and_is_refilled_not_replaced() -> void:
	var table: FakePieceTable = FakePieceTable.new()
	table.hold(3, 2)
	table.add_box(AABB(Vector3.ZERO, Vector3(4, 4, 4)), 2)
	assert_eq(table.piece_at(Vector3(1, 1, 1)), 2)
	assert_eq(table.piece_at(Vector3(5, 1, 1)), -1)
	assert_eq(table.piece_count(), 3)
	assert_eq(table.far_form_count(), 2)
	var held: PieceTable = table
	table.refill(null)
	assert_true(is_same(held, table))
	assert_eq(table.piece_count(), 0)
	assert_eq(table.piece_at(Vector3(1, 1, 1)), -1)


# --- visibility (story 021) ---------------------------------------------------------------------

func test_sees_reads_bit_b_and_7_of_byte_b_shr_3_of_row_a() -> void:
	# Arrange
	var table: PieceTable = PieceTable.new()
	var manifest: PlaceManifest = _manifest(PackedVector3Array([COURT_SAMPLE_0]))
	manifest.seen_bits = SEEN_ROWS.duplicate()
	# Act
	table.refill(manifest)
	# Assert
	assert_eq(table.row_byte_count(), 1, "five pieces, no far forms: one byte a row")
	for a: int in 5:
		for b: int in 5:
			assert_eq(table.sees(a, b), (SEEN_ROWS[a] & (1 << b)) != 0, "piece %d sees piece %d" % [a, b])
	assert_false(table.sees(0, 5), "no piece 5")
	assert_false(table.sees(-1, 0), "no piece -1")
	assert_false(table.sees_far(0, 0), "no far forms until story 070")


func test_with_no_table_or_a_wrong_sized_one_valid_pieces_see_each_other_and_invalid_ones_do_not() -> void:
	# Arrange: lead ruling 8; an older manifest has no table, a damaged one the wrong size.
	var table: PieceTable = PieceTable.new()
	var manifest: PlaceManifest = _manifest(PackedVector3Array([COURT_SAMPLE_0]))
	for bits: PackedByteArray in [PackedByteArray(), PackedByteArray([0, 0, 0])]:
		manifest.seen_bits = bits
		# Act
		table.refill(manifest)
		# Assert
		for a: int in 5:
			for b: int in 5:
				assert_true(table.sees(a, b), "%d bytes: piece %d sees piece %d" % [bits.size(), a, b])
		assert_false(table.sees(0, 5), "%d bytes: no piece 5" % bits.size())
		assert_false(table.sees(5, 0), "%d bytes: no piece 5" % bits.size())
		assert_false(table.sees(-1, 0), "%d bytes: no piece -1" % bits.size())
		assert_false(table.sees_far(0, 0), "%d bytes: no far form 0" % bits.size())
	table.refill(null)
	assert_false(table.sees(0, 0), "no place held: no piece 0")
	assert_eq(table.row_byte_count(), 0, "no place held: no row")


func test_row_of_copies_the_row_into_the_given_bytes_or_every_bit_with_no_table_and_refuses_a_bad_piece_or_size() -> void:
	# Arrange
	var table: PieceTable = PieceTable.new()
	var manifest: PlaceManifest = _manifest(PackedVector3Array([COURT_SAMPLE_0]))
	manifest.seen_bits = SEEN_ROWS.duplicate()
	table.refill(manifest)
	var into: PackedByteArray = PackedByteArray([0xFF])
	# Act and assert
	assert_true(table.row_of(2, into), "piece 2's row")
	assert_eq(into, PackedByteArray([SEEN_ROWS[2]]), "piece 2's row")
	assert_false(table.row_of(5, into), "no piece 5")
	assert_false(table.row_of(-1, into), "no piece -1")
	assert_false(table.row_of(0, PackedByteArray([0, 0])), "the bytes are not one row")
	manifest.seen_bits = PackedByteArray()
	table.refill(manifest)
	assert_true(table.row_of(3, into), "no table: piece 3's row")
	assert_eq(into, PackedByteArray([ALL_FIVE]), "no table: every piece and no bit past them")


func test_row_byte_count_is_pieces_plus_far_forms_over_8_rounded_up() -> void:
	var table: FakePieceTable = FakePieceTable.new()
	for spec: Array in [[0, 0, 0], [1, 0, 1], [8, 0, 1], [9, 0, 2], [7, 1, 1], [7, 2, 2], [16, 1, 3]]:
		table.hold(spec[0], spec[1])
		assert_eq(table.row_byte_count(), spec[2], "%d pieces and %d far forms" % [spec[0], spec[1]])


func test_10000_calls_each_of_sees_sees_far_row_of_and_row_byte_count_allocate_nothing() -> void:
	# Arrange
	var table: FakePieceTable = FakePieceTable.new()
	table.hold(12, 3)
	table.mark_seen(1, 7)
	table.mark_seen_far(4, 2)
	var into: PackedByteArray = PackedByteArray()
	into.resize(table.row_byte_count())
	var sink: int = 0
	for i: int in 15:
		sink += int(table.sees(i % 12, i)) + int(table.sees_far(i % 12, i % 3)) + int(table.row_of(i % 12, into))
	sink = 0
	var memory_before: int = OS.get_static_memory_usage()
	var objects_before: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	# Act
	for i: int in CALLS:
		sink += int(table.sees(i % 13, i % 12)) + int(table.sees_far(i % 12, i % 4)) + int(table.row_of(i % 12, into)) \
				+ table.row_byte_count()
	# Assert
	assert_eq(Performance.get_monitor(Performance.OBJECT_COUNT) - objects_before, 0.0, "objects made")
	assert_eq(OS.get_static_memory_usage() - memory_before, 0, "bytes allocated")
	assert_true(sink > 0, "the calls ran")


func test_the_fake_table_sees_everything_until_marked_then_only_its_marks_and_hold_clears_them() -> void:
	# Arrange
	var table: FakePieceTable = FakePieceTable.new()
	table.hold(3, 2)
	assert_true(table.sees(0, 2), "no marks: no table, so seen (lead ruling 8)")
	assert_true(table.sees_far(0, 1), "no marks: no table, so seen (lead ruling 8)")
	# Act
	table.mark_seen(0, 1)
	table.mark_seen_far(0, 1)
	# Assert
	assert_true(table.sees(0, 1), "marked")
	assert_false(table.sees(1, 0), "not marked")
	assert_false(table.sees(0, 2), "not marked")
	assert_true(table.sees_far(0, 1), "marked")
	assert_false(table.sees_far(0, 0), "not marked")
	assert_false(table.sees_far(0, 2), "no far form 2")
	table.hold(3, 2)
	assert_true(table.sees(1, 0), "held again: no table")


# --- fixtures -----------------------------------------------------------------------------------

func _rooms() -> Array[RoomInfo]:
	var out: Array[RoomInfo] = []
	for spec: Array in [[&"hall", AABB(Vector3(0, 0, 0), Vector3(128, 8, 24))],
			[&"yard", AABB(Vector3(0, 0, 32), Vector3(128, 8, 32))],
			[&"court", AABB(Vector3(56, 0, 24), Vector3(16, 8, 8))]]:
		var room: RoomInfo = RoomInfo.new()
		room.name = spec[0]
		room.boxes = [spec[1]] as Array[AABB]
		out.append(room)
	return out


func _cells() -> Array[Vector2i]:
	return [Vector2i(0, 0), Vector2i(1, 0)] as Array[Vector2i]


func _cell_rooms() -> Array[CellRooms]:
	var out: Array[CellRooms] = []
	for cell: Vector2i in _cells():
		out.append(PlaceRooms.cell_rooms(_rooms(), Rect2(cell.x * CELL, cell.y * CELL, CELL, CELL)))
	return out


func _drawn() -> Array[PackedInt32Array]:
	return [PackedInt32Array([YARD, HALL]), PackedInt32Array([HALL, YARD, HALL])] as Array[PackedInt32Array]


func _manifest(samples: PackedVector3Array) -> PlaceManifest:
	var numbered: PlacePieces = PlacePieces.new()
	var rooms: Array[CellRooms] = _cell_rooms()
	numbered.number(_cells(), rooms, _drawn(), samples, CELL, PIECES_MAX)
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.rooms = _rooms()
	for c: int in _cells().size():
		var cell: PlaceCell = PlaceCell.new()
		cell.cell_id = "%d_%d" % [_cells()[c].x, _cells()[c].y]
		cell.square = Rect2(_cells()[c].x * CELL, _cells()[c].y * CELL, CELL, CELL)
		cell.rooms = rooms[c]
		manifest.cells.append(cell)
	manifest.pieces = numbered.pieces
	manifest.piece_lookup = numbered.piece_lookup
	return manifest


func _one_room_manifest() -> PlaceManifest:
	var room: RoomInfo = RoomInfo.new()
	room.name = &"cellar"
	room.boxes = [AABB(Vector3(0, 0, 0), Vector3(64, 8, 64))] as Array[AABB]
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.rooms = [room] as Array[RoomInfo]
	var cell: PlaceCell = PlaceCell.new()
	cell.cell_id = "0_0"
	cell.square = Rect2(0, 0, CELL, CELL)
	cell.rooms = PlaceRooms.cell_rooms(manifest.rooms, cell.square)
	manifest.cells.append(cell)
	manifest.pieces = PackedInt32Array([0, 0])
	manifest.piece_lookup = PackedInt32Array([0])
	return manifest


func _row_of_cells(count: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i: int in count:
		out.append(Vector2i(i, 0))
	return out


func _one_room_each(count: int) -> Array[PackedInt32Array]:
	var out: Array[PackedInt32Array] = []
	for i: int in count:
		out.append(PackedInt32Array([0]))
	return out


# Points from a stream seeded as `PlaceBuilder.seed_for` seeds one (`StableHash.stream_seed`).
func _seeded_points() -> PackedVector3Array:
	var chance: SeededChance = SeededChance.new(NullLog.new())
	chance.refill(StableHash.stream_seed(68, &"piece_at_points"))
	var out: PackedVector3Array = PackedVector3Array()
	var span: Vector3 = POINT_HIGH - POINT_LOW
	for i: int in POINTS:
		out.append(POINT_LOW + Vector3(chance.next_float() * span.x, chance.next_float() * span.y, chance.next_float() * span.z))
	return out


# The reference answer: the cell whose square holds the point, `RoomAt.in_cell` there, and the piece
# of that cell and room found by a plain search of `pieces`.
func _expected_piece(manifest: PlaceManifest, point: Vector3) -> int:
	for c: int in manifest.cells.size():
		if not manifest.cells[c].square.has_point(Vector2(point.x, point.z)):
			continue
		var room: int = RoomAt.in_cell(manifest.cells[c].rooms, point)
		for piece: int in manifest.pieces.size() / 2:
			if manifest.pieces[piece * 2] == c and manifest.pieces[piece * 2 + 1] == room:
				return piece
		return -1
	return -1


# The pieces step over `count` one-metre cells in a row, each wholly in room 0 with no triangles
# and one rule-25 triangle of walkable ground, so each cell has one piece from its sample alone.
func _step_run(count: int) -> BakeContext:
	var context: BakeContext = BakeContext.new()
	context.bake_knobs = PlaceBakeKnobs.from_dict({"cell_size": 1, "collision_chunk_max": 2500,
			"place_collision_triangles_max": 1000000, "cold_bake_budget_seconds": 60, "cold_bake_warn_percent": 80,
			"ladders_traversable": false, "place_pieces_max": PIECES_MAX, "puzzle_states_max": 1000000, "blend_width": 1.5,
			"water_alpha_shallow": 0.35, "water_alpha_deep": 0.85, "water_alpha_depth": 1.0, "water_tile_metres": 2.5, "water_alpha_shore_depth": 0.08,
			"sky_haze_gap_max": 12, "sky_dome_margin": 200.0}, PackedStringArray())
	var records: Array[PlaceCell] = []
	var vertices: PackedVector3Array = PackedVector3Array()
	var nav: NavigationMesh = NavigationMesh.new()
	for i: int in count:
		var cell: PlaceCell = PlaceCell.new()
		cell.square = Rect2(i, 0, 1, 1)
		cell.rooms = CellRooms.new()
		cell.rooms.single_room = 0
		records.append(cell)
		vertices.append_array(PackedVector3Array([Vector3(i + 0.25, 0, 0.25), Vector3(i + 0.75, 0, 0.25), Vector3(i + 0.5, 0, 0.75)]))
	nav.set_vertices(vertices)
	for i: int in count:
		nav.add_polygon(PackedInt32Array([i * 3, i * 3 + 1, i * 3 + 2]))
	var rule25: PlaceRule25Report = PlaceRule25Report.new(null)
	rule25.meshes = {Vector2i.ZERO: nav} as Dictionary[Vector2i, NavigationMesh]
	context.begin(_Writes.new())
	context.write(&"builder", PlaceBuilderFixtures.builder())
	context.write(&"mesh", BakeMesh.new())
	context.write(&"place_cells", records)
	context.write(&"rule25", rule25)
	var step: PlaceBakeSteps.StepPieces = PlaceBakeSteps.StepPieces.new()
	context.begin(step)
	step.run(context)
	return context


## A step that may write what the pieces step reads.
class _Writes:
	extends BakeStep

	func step_name() -> StringName:
		return &"test_writes"

	func outputs() -> Array[StringName]:
		return [&"builder", &"mesh", &"place_cells", &"rule25"] as Array[StringName]
