## Place pipeline story 021: the visibility table (`PlaceVisibilityBake`). For every piece, the
## pieces and far forms seen from any eye in it, found by rays from the walkable eye samples
## (ADR-0020 Decision 2), and reused while its inputs hash is unchanged.
##
## Every fixture lies in one 1,024 m cell at the origin, all coordinates positive, baked with the
## shipped knobs and `room_box_slack` 0.5. One cell means piece p is room p. The ground is one
## opaque plate at height 0 owned by no piece. A wall is two faces `FACE_GAP` apart, each owned by
## its own room's piece. A floor is a 1 m square of the rule-25 mesh, which gives one eye sample at
## its middle. Rays run in a scratch physics space made before each test and freed after it.
extends "res://tests/support/test_case.gd"

## The cell's side; the fixture's one cell is at the origin.
const CELL: float = 1024.0
## `room_box_slack` as the light knobs ship it.
const SLACK: float = 0.5
## The place's seed.
const SEED: int = 21021
## Where fixtures start in x and z, so every face's spread stays at positive coordinates.
const BASE: float = 64.0
## A room's side in plan, and its height.
const SIDE: float = 20.0
const ROOM_HEIGHT: float = 8.0
## How high a wall face rises and how far it reaches past the boxes it parts: past every grown box,
## so no ray goes round or over a wall into the room behind it.
const WALL_TOP: float = 40.0
const SPREAD: float = 30.0
## The space between a wall's two faces: more than the slack, so the second face stands outside
## the first room's grown box and no ray from behind it crosses that box.
const FACE_GAP: float = 1.0
## Two rooms' boxes this far apart lie beyond the 4 m `pvs_guard`.
const APART: float = 6.0
## A floor polygon's half side: one eye sample at its middle.
const FLOOR_HALF: float = 0.5
## The opaque shader every wall and floor is drawn with.
const OPAQUE: StringName = &"spatial_env_baked"
## What does not occlude (ADR-0002's table): a name, the shader and the part (-1 for none).
const SEE_THROUGH: Array = [
	[&"cut-out foliage", &"spatial_env_cutout", -1],
	[&"water top", &"spatial_env_water", -1],
	[&"glow", &"spatial_fx_glow", -1],
	[&"glow card", &"spatial_fx_card_add", -1],
	[&"closed door part", &"spatial_env_baked", 0],
]
## Box gaps for the guard (lead ruling 4: unclipped boxes, no slack).
const GUARD_SEEN_GAP: float = 3.0
const GUARD_UNSEEN_GAP: float = 5.0
const GUARD_SLACK_GAP: float = 4.5
## The stacked fixture: the lower room's top, the upper floor 10 m above the lower floor, and the
## grating's side.
const LOWER_TOP: float = 4.0
const UPPER_FLOOR: float = 10.0
const GRATING: float = 2.0
## The slit fixture: the run from the eye sample to the wall, and the slit's width and height.
const SLIT_RUN: float = 120.0
const SLIT: Vector2 = Vector2(0.25, 1.0)
## The shaft fixture: its side and height, the ledge's height, the side room's floor and top, and
## the hole halfway down (its bottom and side).
const SHAFT_SIDE: float = 10.0
const SHAFT_TOP: float = 30.0
const LEDGE: float = 20.0
const SIDE_ROOM_LOW: float = 8.0
const SIDE_ROOM_HIGH: float = 14.0
const SHAFT_HOLE_LOW: float = 10.0
const SHAFT_HOLE: float = 2.0
## The hall fixture: how many rooms, and each door's width and height.
const HALL_ROOMS: int = 4
const DOOR: Vector2 = Vector2(2.0, 3.0)
## The far-form fixture: pieces, the far reach, and three sky-wide plates: within reach above, past
## reach above, and below the ground.
const FAR_PIECES: int = 6
const FAR_REACH: float = 2000.0
const FAR_PITCH: float = 100.0
const SKY_SPAN: float = 5000.0
const SKY_THICK: float = 100.0
const FAR_NEAR_HEIGHT: float = 500.0
const FAR_PAST_HEIGHT: float = 3000.0
const FAR_UNDER_DEPTH: float = 600.0
## How many processes the samples are split over.
const SPLITS: int = 4

var _space: RID = RID()
var _rooms: Array[RoomInfo] = []
var _points: PackedVector3Array = PackedVector3Array()
var _sources: Array[BuilderTriangle] = []
var _owners: PackedInt32Array = PackedInt32Array()
var _floors: PackedVector3Array = PackedVector3Array()
var _openings: Array[OpeningInfo] = []
var _far: Array[AABB] = []
var _made: Array[PlaceVisibilityBake] = []


func before_each() -> void:
	_space = PhysicsServer3D.space_create()
	PhysicsServer3D.space_set_active(_space, true)
	_clear_scene()


func after_each() -> void:
	for vis: PlaceVisibilityBake in _made:
		vis.free_bodies()
	_made.clear()
	if _space.is_valid():
		PhysicsServer3D.space_set_active(_space, false)
		PhysicsServer3D.free_rid(_space)
	_space = RID()
	_clear_scene()


# --- AC 1: stacked floors -----------------------------------------------------------------------

func test_a_lower_piece_under_opaque_stone_is_not_seen_from_the_upper_piece() -> void:
	# Arrange
	var pair: Vector2i = _stacked(false)
	# Act
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	# Assert
	assert_eq(vis.errors, PackedStringArray(), "no fault")
	assert_false(vis.sees(table, pair.x, pair.y), "the stone hides the lower piece")
	assert_true(vis.sees(table, pair.x, pair.x), "the upper piece sees itself")


func test_a_lower_piece_under_a_grating_cut_in_the_stone_is_seen_from_the_upper_piece() -> void:
	# Arrange
	var pair: Vector2i = _stacked(true)
	# Act
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	# Assert
	assert_eq(vis.errors, PackedStringArray(), "no fault")
	assert_true(vis.sees(table, pair.x, pair.y), "the lower piece is seen through the grating")


# --- AC 2: what does not occlude ----------------------------------------------------------------

func test_foliage_water_a_glow_card_and_a_closed_door_part_hide_nothing() -> void:
	for kind: Array in SEE_THROUGH:
		# Arrange
		_clear_scene()
		var pair: Vector2i = _two_rooms(APART)
		_parting(pair.x, pair.y, Rect2(), kind[1], kind[2])
		_floor_in(pair.x)
		# Act
		var vis: PlaceVisibilityBake = _vis()
		var table: PackedByteArray = vis.bake(_space)
		# Assert
		assert_eq(vis.errors, PackedStringArray(), "no fault behind %s" % kind[0])
		assert_true(vis.sees(table, pair.x, pair.y), "the piece behind %s is seen" % kind[0])


func test_a_grounded_opaque_wall_of_the_same_size_hides_the_piece_behind_it() -> void:
	# Arrange
	var pair: Vector2i = _two_rooms(APART)
	_parting(pair.x, pair.y, Rect2())
	_floor_in(pair.x)
	# Act
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	# Assert
	assert_eq(vis.errors, PackedStringArray(), "no fault")
	assert_false(vis.sees(table, pair.x, pair.y), "the opaque wall hides it")


func test_occludes_takes_only_drawn_opaque_triangles_of_no_part() -> void:
	assert_true(PlaceVisibilityBake.occludes(_source(OPAQUE, -1, -1)), "opaque stone occludes")
	assert_false(PlaceVisibilityBake.occludes(_source(OPAQUE, 0, -1)), "a part never occludes")
	var walked: BuilderTriangle = _source(OPAQUE, -1, -1)
	walked.walked_only = true
	assert_false(PlaceVisibilityBake.occludes(walked), "a walked-only triangle is not drawn")
	assert_false(PlaceVisibilityBake.occludes(null), "no triangle")


# --- AC 3: the opening grid ---------------------------------------------------------------------

func test_the_piece_beyond_a_quarter_metre_slit_120_m_from_the_eye_is_seen() -> void:
	# Arrange
	var pair: Vector2i = _slit()
	# Act
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	# Assert
	assert_eq(vis.errors, PackedStringArray(), "no fault")
	assert_eq(vis.samples.size(), 1, "one eye sample")
	if vis.samples.size() == 1:
		assert_almost_eq(vis.samples[0].distance_to(_openings[0].centre), SLIT_RUN, 0.01, "the slit is 120 m away")
	assert_true(vis.opening_rays > 0, "rays were cast through the opening's grid")
	assert_true(vis.sees(table, pair.x, pair.y), "the piece beyond the slit is seen")


# --- AC 4: the guard ----------------------------------------------------------------------------

func test_pieces_3_m_apart_behind_a_wall_see_each_other_by_the_guard() -> void:
	# Arrange
	var pair: Vector2i = _guarded(GUARD_SEEN_GAP)
	# Act
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	# Assert
	assert_eq(vis.errors, PackedStringArray(), "no fault")
	assert_true(vis.sees(table, pair.x, pair.y), "a sees b")
	assert_true(vis.sees(table, pair.y, pair.x), "b sees a")


func test_pieces_5_m_apart_behind_a_wall_do_not_see_each_other() -> void:
	var pair: Vector2i = _guarded(GUARD_UNSEEN_GAP)
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	assert_eq(vis.errors, PackedStringArray(), "no fault")
	assert_false(vis.sees(table, pair.x, pair.y), "a does not see b")
	assert_false(vis.sees(table, pair.y, pair.x), "b does not see a")


func test_the_guard_measures_the_boxes_without_slack() -> void:
	# Arrange: 4.5 m apart is beyond the guard, but within it once each box grows by the slack.
	var pair: Vector2i = _guarded(GUARD_SLACK_GAP)
	# Act
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	# Assert
	assert_false(vis.sees(table, pair.x, pair.y), "lead ruling 4: no slack in the guard")


# --- AC 5: drop columns -------------------------------------------------------------------------

func test_a_drop_column_down_a_shaft_marks_a_side_room_seen_only_through_a_hole_halfway_down() -> void:
	# Arrange
	var pair: Vector2i = _shaft()
	# Act
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	# Assert
	assert_eq(vis.errors, PackedStringArray(), "no fault")
	assert_eq(vis.drop_columns, 1, "the ledge's one open edge over the drop")
	assert_true(vis.figures()["drop"] > 0, "samples down the drop column")
	assert_true(vis.sees(table, pair.x, pair.y), "the side room is in the shaft's row")


func test_the_side_room_is_not_seen_from_the_ledge_eye_alone() -> void:
	# Arrange: the same shaft, its drop column made no drop by a floor under the ledge's edge.
	var pair: Vector2i = _shaft()
	_slab_y(LEDGE, -1, Rect2(BASE, BASE - SPREAD, SHAFT_SIDE, SHAFT_SIDE + SPREAD * 2.0), Rect2())
	# Act
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	# Assert
	assert_eq(vis.drop_columns, 0, "no drop")
	assert_false(vis.sees(table, pair.x, pair.y), "the hole halfway down is out of the ledge's sight")


# --- AC 6: a piece with no sample ---------------------------------------------------------------

func test_a_piece_with_no_sample_takes_the_rows_of_the_sampled_pieces_touching_it() -> void:
	# Arrange: a sampled hall, an unsampled room touching it, and an open court 10 m off the hall.
	var hall: int = _room(Vector3(BASE, 0.0, BASE), Vector3(SIDE, ROOM_HEIGHT, SIDE))
	var closet: int = _room(Vector3(BASE, 0.0, BASE + SIDE), Vector3(SIDE, ROOM_HEIGHT, SIDE))
	var court: int = _room(Vector3(BASE + SIDE + APART * 2.0, 0.0, BASE), Vector3(SIDE, ROOM_HEIGHT, SIDE))
	_floor_in(hall)
	# Act
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	# Assert
	assert_eq(vis.errors, PackedStringArray(), "no fault")
	assert_true(vis.sees(table, hall, court), "the hall sees the court")
	assert_true(vis.sees(table, closet, court), "the closet takes the hall's row")
	assert_eq(_row(vis, table, closet), _row(vis, table, hall), "the closet's row is the hall's")
	assert_eq(_row(vis, table, court), _bits([court], vis.row_bytes), "the court touches no sampled piece")


func test_no_row_of_any_fixture_is_empty() -> void:
	for fixture: int in 6:
		_clear_scene()
		match fixture:
			0: _stacked(false)
			1: _stacked(true)
			2: _slit()
			3: _guarded(GUARD_UNSEEN_GAP)
			4: _shaft()
			5: _hall()
		var vis: PlaceVisibilityBake = _vis()
		var table: PackedByteArray = vis.bake(_space)
		for p: int in vis.piece_count:
			assert_true(vis.sees(table, p, p), "fixture %d: piece %d sees at least itself" % [fixture, p])


# --- AC 7: determinism and reuse ----------------------------------------------------------------

func test_the_same_sources_baked_twice_give_byte_identical_tables_and_hashes() -> void:
	# Arrange
	_hall()
	var first: PlaceVisibilityBake = _vis()
	var second: PlaceVisibilityBake = _vis()
	# Act
	var a: PackedByteArray = first.bake(_space)
	var b: PackedByteArray = second.bake(_space)
	# Assert
	assert_eq(a, b, "the tables")
	assert_eq(first.inputs_hash(), second.inputs_hash(), "the hashes")
	assert_eq(first.inputs_hash().size(), 32, "a SHA-256")


func test_one_bake_baked_twice_gives_the_same_table_and_figures() -> void:
	# Arrange
	_hall()
	var vis: PlaceVisibilityBake = _vis()
	var a: PackedByteArray = vis.bake(_space)
	var held: Dictionary = vis.figures()
	# Act
	var b: PackedByteArray = vis.bake(_space)
	# Assert
	assert_eq(b, a, "the table")
	assert_eq(vis.figures(), held, "the figures are the second bake's, not the sum of both")


func test_a_bake_rebaked_after_an_occluder_moved_matches_a_fresh_bake() -> void:
	# Arrange: a hall and a court 6 m off it, open; then a wall put between them.
	var pair: Vector2i = _two_rooms(APART)
	_floor_in(pair.x)
	var vis: PlaceVisibilityBake = _vis()
	var open: PackedByteArray = vis.bake(_space)
	_parting(pair.x, pair.y, Rect2())
	vis.set_occluders(_points, _sources, _owners)
	# Act
	var walled: PackedByteArray = vis.bake(_space)
	# Assert
	assert_true(vis.sees(open, pair.x, pair.y), "seen while open")
	assert_eq(walled, _vis().bake(_space), "the rebake forgets the open bake's rows")


func test_moving_a_part_reuses_the_table_and_moving_an_occluder_reworks_it() -> void:
	# Arrange
	_hall()
	var part_at: int = _sources.size()
	_plate(Vector3(BASE + 2.0, 0.0, BASE + 2.0), Vector3.RIGHT, Vector3.UP, Rect2(0, 0, 1, 1), Rect2(), 0, OPAQUE, 0)
	var cache: PlaceLightCache = PlaceLightCache.new()
	var lines: PackedStringArray = PackedStringArray()
	var first: PackedByteArray = _vis().table_with(cache, _space, lines)
	# Act: move the part's two triangles.
	for k: int in 6:
		_points[part_at * 3 + k] += Vector3.FORWARD
	var moved_part: PackedStringArray = PackedStringArray()
	var second: PackedByteArray = _vis().table_with(cache, _space, moved_part)
	_points[0] += Vector3.UP
	var moved_wall: PackedStringArray = PackedStringArray()
	var third: PackedByteArray = _vis().table_with(cache, _space, moved_wall)
	# Assert
	assert_true(lines[0].begins_with("visibility: worked"), "the first is worked: %s" % lines[0])
	assert_true(moved_part[0].begins_with("visibility: reused from the light cache"), "a moved part reuses: %s" % moved_part[0])
	assert_eq(second, first, "the reused bytes")
	assert_true(moved_wall[0].begins_with("visibility: worked") and moved_wall[0].contains("its inputs changed"),
			"a moved occluder reworks: %s" % moved_wall[0])
	assert_eq(third.size(), first.size(), "a whole table")


func test_with_no_cache_the_table_is_worked_and_says_why() -> void:
	_hall()
	var lines: PackedStringArray = PackedStringArray()
	var table: PackedByteArray = _vis().table_with(null, _space, lines)
	assert_true(lines[0].contains("worked (no light cache for this bake)"), lines[0])
	assert_eq(table, _vis().bake(_space), "the same table as a bake")


# --- AC 8: row size, far forms, the report ------------------------------------------------------

func test_each_row_is_pieces_plus_far_forms_over_8_bytes_rounded_up() -> void:
	# Arrange
	_far_fixture()
	# Act
	var vis: PlaceVisibilityBake = _vis(FAR_REACH)
	var table: PackedByteArray = vis.bake(_space)
	# Assert
	assert_eq(vis.row_bytes, ceili(float(FAR_PIECES + _far.size()) / 8.0), "ceil((P + F) / 8)")
	assert_eq(vis.row_bytes, 2, "9 bits take 2 bytes")
	assert_eq(table.size(), FAR_PIECES * vis.row_bytes, "one row a piece")


func test_a_far_form_bit_is_set_exactly_when_a_ray_that_hits_nothing_reaches_its_box_within_far_reach() -> void:
	# Arrange
	_far_fixture()
	# Act
	var vis: PlaceVisibilityBake = _vis(FAR_REACH)
	var table: PackedByteArray = vis.bake(_space)
	# Assert
	assert_eq(vis.errors, PackedStringArray(), "no fault")
	assert_true(vis.sees(table, 0, FAR_PIECES), "the sky within reach is seen: bit P + 0")
	assert_false(vis.sees(table, 0, FAR_PIECES + 1), "the sky past far_reach is not")
	assert_false(vis.sees(table, 0, FAR_PIECES + 2), "under the ground, every ray hits the ground first")
	for p: int in range(1, FAR_PIECES):
		for f: int in _far.size():
			assert_false(vis.sees(table, p, FAR_PIECES + f), "unsampled piece %d sees no far form %d" % [p, f])


func test_with_far_reach_0_no_far_form_is_seen() -> void:
	_far_fixture()
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	for f: int in _far.size():
		assert_false(vis.sees(table, 0, FAR_PIECES + f), "far form %d" % f)


func test_the_report_gives_pieces_samples_rays_seen_per_piece_the_time_and_each_wide_piece() -> void:
	# Arrange: two pieces that see each other, each seeing 2 of 2, over pvs_wide_warn 0.25.
	var pair: Vector2i = _guarded(GUARD_SEEN_GAP)
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	# Act
	var lines: PackedStringArray = vis.report_lines(table, vis.figures(), 0.25, "worked")
	# Assert
	assert_eq(lines.size(), 3, "the summary and one line a wide piece")
	if lines.size() == 3:
		for part: String in ["visibility: worked", "2 pieces", "0 far forms", "2 eye samples", "2048 spiral rays (1024 a sample)",
				"seen pieces per piece: median 2, largest 2", "0.250 s"]:
			assert_true(lines[0].contains(part), "the summary gives '%s': %s" % [part, lines[0]])
		assert_true(lines[1].contains("piece %d (cell 0, room %d) sees 2 of 2 pieces" % [pair.x, pair.x]), lines[1])
		assert_true(lines[2].contains("piece %d (cell 0, room %d) sees 2 of 2 pieces" % [pair.y, pair.y]), lines[2])


func test_the_report_names_no_piece_when_none_sees_more_than_pvs_wide_warn() -> void:
	# Arrange: six pieces, none sampled, so each sees itself alone: 1 of 6, under 0.25 of 6.
	_far_fixture()
	_floors.clear()
	var vis: PlaceVisibilityBake = _vis()
	var table: PackedByteArray = vis.bake(_space)
	# Act
	var lines: PackedStringArray = vis.report_lines(table, vis.figures(), 0.0, "worked")
	# Assert
	assert_eq(lines.size(), 1, "the summary alone")
	assert_true(lines[0].contains("median 1, largest 1"), lines[0])


# --- AC 9: any split ----------------------------------------------------------------------------

func test_samples_cast_over_4_processes_and_merged_equal_one_bake() -> void:
	# Arrange
	_hall()
	var whole: PackedByteArray = _vis().bake(_space)
	var parts: Array[PackedByteArray] = []
	var last: PlaceVisibilityBake = null
	var count: int = 0
	# Act: each process its own bake, bodies and slice of the samples.
	for k: int in SPLITS:
		last = _vis()
		last.add_bodies(_space)
		last.make_samples()
		count = last.samples.size()
		parts.append(last.cast(count * k / SPLITS, count * (k + 1) / SPLITS))
		last.free_bodies()
	var merged: PackedByteArray = last.finish(PlaceVisibilityBake.merge(parts))
	# Assert
	assert_true(count >= SPLITS * 2, "two samples a process at least (%d)" % count)
	assert_eq(merged, whole, "4 processes merged equal one bake")


func test_samples_cast_in_one_process_and_merged_equal_one_bake() -> void:
	_hall()
	var whole: PackedByteArray = _vis().bake(_space)
	var vis: PlaceVisibilityBake = _vis()
	vis.add_bodies(_space)
	vis.make_samples()
	var parts: Array[PackedByteArray] = [vis.cast(0, vis.samples.size())]
	vis.free_bodies()
	assert_eq(vis.finish(PlaceVisibilityBake.merge(parts)), whole, "1 process equals one bake")


func test_merge_is_the_bitwise_union_of_the_parts() -> void:
	var parts: Array[PackedByteArray] = [PackedByteArray([0b0001, 0b1000]), PackedByteArray([0b0110, 0b0000]), PackedByteArray([0b0001, 0b0001])]
	assert_eq(PlaceVisibilityBake.merge(parts), PackedByteArray([0b0111, 0b1001]))
	assert_eq(PlaceVisibilityBake.merge([] as Array[PackedByteArray]), PackedByteArray(), "no parts")


# --- story 068 ruling 1: a sample in no piece ---------------------------------------------------

func test_an_eye_sample_in_no_piece_fails_the_bake_naming_it_and_the_table_is_not_kept() -> void:
	# Arrange: a floor beyond every room box.
	_guarded(GUARD_UNSEEN_GAP)
	var astray: Vector3 = Vector3(BASE + SIDE * 4.0, 0.0, BASE + SIDE * 4.0)
	_floors.append(astray)
	var cache: PlaceLightCache = PlaceLightCache.new()
	var vis: PlaceVisibilityBake = _vis()
	# Act
	vis.table_with(cache, _space, PackedStringArray())
	# Assert
	assert_eq(vis.errors.size(), 1, "one fault line")
	if vis.errors.size() == 1:
		assert_true(vis.errors[0].contains("1 eye samples fall in no piece"), vis.errors[0])
		assert_true(vis.errors[0].contains("eye sample 2 at %s" % (astray + Vector3(0.0, _knobs().pvs_eye_height, 0.0))), vis.errors[0])
	var why: PackedStringArray = PackedStringArray()
	assert_true(cache.entry(PlaceVisibilityBake.STEP, vis.inputs_hash().hex_encode(), why).is_empty(), "a failed table is not kept")


# --- fixtures -----------------------------------------------------------------------------------

# Empties the scene and lays the ground.
func _clear_scene() -> void:
	_rooms.clear()
	_points = PackedVector3Array()
	_sources.clear()
	_owners = PackedInt32Array()
	_floors = PackedVector3Array()
	_openings.clear()
	_far.clear()
	_plate(Vector3.ZERO, Vector3.RIGHT, Vector3.BACK, Rect2(0.0, 0.0, CELL, CELL), Rect2(), -1)


# Adds a room of one box; returns its number, which is its piece's.
func _room(lo: Vector3, size: Vector3) -> int:
	var room: RoomInfo = RoomInfo.new()
	room.name = StringName("room_%d" % _rooms.size())
	room.boxes = [AABB(lo, size)] as Array[AABB]
	_rooms.append(room)
	return _rooms.size() - 1


# Two rooms side by side in x, `gap` apart; returns (a, b).
func _two_rooms(gap: float) -> Vector2i:
	var a: int = _room(Vector3(BASE, 0.0, BASE), Vector3(SIDE, ROOM_HEIGHT, SIDE))
	var b: int = _room(Vector3(BASE + SIDE + gap, 0.0, BASE), Vector3(SIDE, ROOM_HEIGHT, SIDE))
	return Vector2i(a, b)


# Two rooms `gap` apart with an opaque wall between and a floor in each.
func _guarded(gap: float) -> Vector2i:
	var pair: Vector2i = _two_rooms(gap)
	_parting(pair.x, pair.y, Rect2())
	_floor_in(pair.x)
	_floor_in(pair.y)
	return pair


# An upper floor piece over a lower one, opaque stone between, a grating cut in it when `grating`;
# the upper floor's eye stands on the grating. Returns (upper, lower).
func _stacked(grating: bool) -> Vector2i:
	var lower: int = _room(Vector3(BASE, 0.0, BASE), Vector3(SIDE, LOWER_TOP, SIDE))
	var upper: int = _room(Vector3(BASE, UPPER_FLOOR, BASE), Vector3(SIDE, ROOM_HEIGHT, SIDE))
	var middle: Vector2 = Vector2(BASE + SIDE * 0.5, BASE + SIDE * 0.5)
	var hole: Rect2 = Rect2(middle - Vector2(GRATING, GRATING) * 0.5, Vector2(GRATING, GRATING)) if grating else Rect2()
	var outer: Rect2 = Rect2(BASE - SPREAD, BASE - SPREAD, SIDE + SPREAD * 2.0, SIDE + SPREAD * 2.0)
	_slab_y(UPPER_FLOOR, upper, outer, hole)
	_slab_y(UPPER_FLOOR - FACE_GAP, lower, outer, hole)
	if grating:
		_slab_y(UPPER_FLOOR, upper, hole, Rect2(), &"spatial_env_cutout")
		_opening(upper, lower, Vector3(middle.x, UPPER_FLOOR, middle.y), Vector3.UP, Vector3.RIGHT, Vector3.BACK,
				Vector2(GRATING, GRATING) * 0.5)
	_floors.append(Vector3(middle.x, UPPER_FLOOR, middle.y))
	_floor_in(lower)
	return Vector2i(upper, lower)


# A long hall whose one eye sample stands `SLIT_RUN` from a slit in its end wall, and a room
# beyond. Returns (hall, beyond).
func _slit() -> Vector2i:
	var eye_x: float = BASE + 2.0
	var hall: int = _room(Vector3(BASE, 0.0, BASE), Vector3(eye_x - BASE + SLIT_RUN, ROOM_HEIGHT, SIDE))
	var beyond: int = _room(Vector3(eye_x + SLIT_RUN + APART, 0.0, BASE), Vector3(SIDE, ROOM_HEIGHT, SIDE))
	var eye: Vector3 = Vector3(eye_x, 0.0, BASE + SIDE * 0.5)
	var centre: Vector3 = Vector3(eye_x + SLIT_RUN, _knobs().pvs_eye_height, eye.z)
	var hole: Rect2 = Rect2(centre.z - SLIT.x * 0.5, centre.y - SLIT.y * 0.5, SLIT.x, SLIT.y)
	_parting(hall, beyond, hole)
	_opening(hall, beyond, centre, Vector3.RIGHT, Vector3.BACK, Vector3.UP, SLIT * 0.5)
	_floors.append(eye)
	return Vector2i(hall, beyond)


# A shaft with one ledge floor whose east edge drops to the ground, and a side room beside the
# shaft seen only through a hole halfway down. Returns (shaft, side room).
func _shaft() -> Vector2i:
	var shaft: int = _room(Vector3(BASE, 0.0, BASE), Vector3(SHAFT_SIDE, SHAFT_TOP, SHAFT_SIDE))
	var side: int = _room(Vector3(BASE + SHAFT_SIDE + APART, SIDE_ROOM_LOW, BASE),
			Vector3(SHAFT_SIDE, SIDE_ROOM_HIGH - SIDE_ROOM_LOW, SHAFT_SIDE))
	var ledge: Vector3 = Vector3(BASE + 2.0, LEDGE, BASE + SHAFT_SIDE * 0.5)
	var edge: float = ledge.x + FLOOR_HALF
	_slab_y(LEDGE, shaft, Rect2(BASE - SPREAD, BASE - SPREAD, edge - BASE + SPREAD, SHAFT_SIDE + SPREAD * 2.0), Rect2())
	var hole: Rect2 = Rect2(ledge.z - SHAFT_HOLE * 0.5, SHAFT_HOLE_LOW, SHAFT_HOLE, SHAFT_HOLE)
	_parting(shaft, side, hole)
	_opening(shaft, side, Vector3(BASE + SHAFT_SIDE, SHAFT_HOLE_LOW + SHAFT_HOLE * 0.5, ledge.z), Vector3.RIGHT,
			Vector3.BACK, Vector3.UP, Vector2(SHAFT_HOLE, SHAFT_HOLE) * 0.5)
	_floors.append(ledge)
	return Vector2i(shaft, side)


# `HALL_ROOMS` rooms in a row, each wall between with a door, two floors in each room.
func _hall() -> void:
	for k: int in HALL_ROOMS:
		var lo: Vector3 = Vector3(BASE + float(k) * (SIDE + APART), 0.0, BASE)
		var room: int = _room(lo, Vector3(SIDE, ROOM_HEIGHT, SIDE))
		_floors.append(lo + Vector3(SIDE * 0.25, 0.0, SIDE * 0.25))
		_floors.append(lo + Vector3(SIDE * 0.7, 0.0, SIDE * 0.65))
		if k == 0:
			continue
		var door_z: float = BASE + SIDE * (0.25 if k % 2 == 0 else 0.75)
		var hole: Rect2 = Rect2(door_z - DOOR.x * 0.5, 0.0, DOOR.x, DOOR.y)
		_parting(room - 1, room, hole)
		_opening(room - 1, room, Vector3(lo.x - APART, DOOR.y * 0.5, door_z), Vector3.RIGHT, Vector3.BACK, Vector3.UP, DOOR * 0.5)


# `FAR_PIECES` rooms in a row `FAR_PITCH` apart, a floor in the first only, and three far forms:
# sky within `FAR_REACH`, sky past it, and a plate under the ground.
func _far_fixture() -> void:
	for k: int in FAR_PIECES:
		_room(Vector3(BASE + float(k) * FAR_PITCH, 0.0, BASE), Vector3(SIDE, ROOM_HEIGHT, SIDE))
	_floor_in(0)
	var corner: float = -SKY_SPAN * 0.5
	_far.append(AABB(Vector3(corner, FAR_NEAR_HEIGHT, corner), Vector3(SKY_SPAN, SKY_THICK, SKY_SPAN)))
	_far.append(AABB(Vector3(corner, FAR_PAST_HEIGHT, corner), Vector3(SKY_SPAN, SKY_THICK, SKY_SPAN)))
	_far.append(AABB(Vector3(corner, -FAR_UNDER_DEPTH, corner), Vector3(SKY_SPAN, SKY_THICK, SKY_SPAN)))


# A wall between room `a` (east end) and room `b`: a's face at a's east side and b's `FACE_GAP`
# behind it, each with `hole` (z, y) cut, drawn with `shader` as part `part`.
func _parting(a: int, b: int, hole: Rect2, shader: StringName = OPAQUE, part: int = -1) -> void:
	var box: AABB = _rooms[a].boxes[0]
	var outer: Rect2 = Rect2(box.position.z - SPREAD, 0.0, box.size.z + SPREAD * 2.0, WALL_TOP)
	for side: int in 2:
		var x: float = box.end.x + FACE_GAP * float(side)
		_plate(Vector3(x, 0.0, 0.0), Vector3.BACK, Vector3.UP, outer, hole, a if side == 0 else b, shader, part)


# A level plate at height `y` over `outer` (x, z) with `hole` cut.
func _slab_y(y: float, owner: int, outer: Rect2, hole: Rect2, shader: StringName = OPAQUE) -> void:
	_plate(Vector3(0.0, y, 0.0), Vector3.RIGHT, Vector3.BACK, outer, hole, owner, shader)


# The plate `origin + u * axis_u + v * axis_v` over `outer` (u, v) less `hole`, as triangles.
func _plate(origin: Vector3, axis_u: Vector3, axis_v: Vector3, outer: Rect2, hole: Rect2, owner: int,
		shader: StringName = OPAQUE, part: int = -1) -> void:
	var rects: Array[Rect2] = [outer]
	if hole.has_area():
		rects = [Rect2(outer.position.x, outer.position.y, outer.size.x, hole.position.y - outer.position.y),
				Rect2(outer.position.x, hole.end.y, outer.size.x, outer.end.y - hole.end.y),
				Rect2(outer.position.x, hole.position.y, hole.position.x - outer.position.x, hole.size.y),
				Rect2(hole.end.x, hole.position.y, outer.end.x - hole.end.x, hole.size.y)] as Array[Rect2]
	for r: Rect2 in rects:
		if not r.has_area():
			continue
		var c: Array[Vector3] = []
		for corner: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			c.append(origin + axis_u * corner.x + axis_v * corner.y)
		_triangle(c[0], c[1], c[2], owner, shader, part)
		_triangle(c[0], c[2], c[3], owner, shader, part)


func _triangle(a: Vector3, b: Vector3, c: Vector3, owner: int, shader: StringName, part: int) -> void:
	_points.append_array(PackedVector3Array([a, b, c]))
	_sources.append(_source(shader, part, owner))
	_owners.append(owner)


func _source(shader: StringName, part: int, room: int) -> BuilderTriangle:
	var source: BuilderTriangle = BuilderTriangle.new()
	source.shader = shader
	source.part = part
	source.room = room
	return source


# A floor at the middle of room `room`'s box, on its bottom.
func _floor_in(room: int) -> void:
	var box: AABB = _rooms[room].boxes[0]
	_floors.append(Vector3(box.get_center().x, box.position.y, box.get_center().z))


func _opening(a: int, b: int, centre: Vector3, normal: Vector3, axis_u: Vector3, axis_v: Vector3, half: Vector2) -> void:
	var opening: OpeningInfo = OpeningInfo.new()
	opening.room_a = a
	opening.room_b = b
	opening.centre = centre
	opening.normal = normal
	opening.axis_u = axis_u
	opening.axis_v = axis_v
	opening.half_u = half.x
	opening.half_v = half.y
	_openings.append(opening)


# The rule-25 mesh: one square polygon a floor.
func _nav() -> Dictionary[Vector2i, NavigationMesh]:
	var mesh: NavigationMesh = NavigationMesh.new()
	var vertices: PackedVector3Array = PackedVector3Array()
	for centre: Vector3 in _floors:
		for corner: Vector2 in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1)]:
			vertices.append(centre + Vector3(corner.x, 0.0, corner.y) * FLOOR_HALF)
	mesh.set_vertices(vertices)
	for f: int in _floors.size():
		mesh.add_polygon(PackedInt32Array([f * 4, f * 4 + 1, f * 4 + 2, f * 4 + 3]))
	return {Vector2i.ZERO: mesh}


func _knobs() -> PlaceVisibilityKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceVisibilityKnobs = PlaceVisibilityKnobs.read_file(PlaceVisibilityKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped knobs read")
	return knobs


# A bake of the scene as it stands, with the far reach `reach`.
func _vis(reach: float = 0.0) -> PlaceVisibilityBake:
	var vis: PlaceVisibilityBake = PlaceVisibilityBake.new(_knobs(), SEED, reach)
	var cell: PlaceCell = PlaceCell.new()
	cell.cell_id = "0_0"
	cell.square = Rect2(0.0, 0.0, CELL, CELL)
	cell.rooms = PlaceRooms.cell_rooms(_rooms, cell.square)
	var pairs: PackedInt32Array = PackedInt32Array()
	for r: int in _rooms.size():
		pairs.append_array(PackedInt32Array([0, r]))
	vis.set_place([cell] as Array[PlaceCell], _rooms, pairs, PackedInt32Array([0]), SLACK)
	vis.set_occluders(_points, _sources, _owners)
	vis.set_openings(_openings)
	vis.set_far_boxes(_far)
	vis.set_nav(_nav())
	_made.append(vis)
	return vis


func _row(vis: PlaceVisibilityBake, table: PackedByteArray, piece: int) -> PackedByteArray:
	return table.slice(piece * vis.row_bytes, (piece + 1) * vis.row_bytes)


func _bits(set: Array[int], bytes: int) -> PackedByteArray:
	var out: PackedByteArray = PackedByteArray()
	out.resize(bytes)
	for bit: int in set:
		out[bit >> 3] = out[bit >> 3] | (1 << (bit & 7))
	return out
