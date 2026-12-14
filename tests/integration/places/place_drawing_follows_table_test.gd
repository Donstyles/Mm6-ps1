## Place pipeline story 022: `PieceCuller` hides, when the eye changes piece, every cell mesh and part
## picture the eye piece's row rules out (ADR-0020 Decision 3). Loaded through the place harness from
## `StackedTestPlace.make_layered()`: a hall, a loft over it, a grating between them, a crowd of
## stand-in movers' pictures on the hall's floor and a lift. Every show and hide is counted through
## the culler's server seam (`CountingPieceServer`, passing each call on to the engine). A headless
## run draws nothing, so the engine's draw counters read 0 here: per lead ruling 3 the seam stands in
## for them and the counter half waits for story 077's picture run. Criterion 6 is in
## `tests/integration/render/render_ban_check_test.gd`.
extends "res://tests/support/test_case.gd"

const PLACE: StringName = &"test_place"
## Frames a load may take before the test gives up.
const FRAME_LIMIT: int = 600
## Load steps a slice: the layered place has 26 parts.
const STEPS_PER_SLICE: int = 8
## Same-piece frames the allocation probe steps (criterion 2).
const STILL_FRAMES: int = 1000
## Crossings the step time is averaged over (criterion 3).
const TIMED_CROSSINGS: int = 200
## ADR-0020 Decision 8, row 14's proposed budget for the step, ms (advisory until the benchmark).
const STEP_BUDGET_MS: float = 0.3
## The lift's centre over its box's bottom.
const LIFT_RISE: Vector3 = Vector3(0.0, 0.75, 0.0)
## The lift's way down, a frame each: from the loft's floor into the hall.
const LIFT_DROP: Array[float] = [0.0, -0.5, -1.0, -1.5, -5.0, -10.0, -20.0]

var _harness: PlaceHarness


func before_each() -> void:
	frame_limit = 2400


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null


# Loads the layered place and steps until Exploring; true when reached.
func _load() -> bool:
	_harness = PlaceHarness.new(scene_root, StackedTestPlace.make_layered(), STEPS_PER_SLICE)
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	for i: int in FRAME_LIMIT:
		await _harness.step(1)
		if _harness.flow.top().mode_id == &"exploring":
			return true
	return false


func _culler(server: PieceCuller.Server, pieces: PieceView = null) -> PieceCuller:
	var view: PieceView = pieces if pieces != null else _harness.ledger.piece_view()
	return PieceCuller.new(view, _harness.ledger.render_view(), server)


func _in_row(from_piece: int, piece: int) -> bool:
	return ((StackedTestPlace.LAYERED_ROWS[from_piece] >> piece) & 1) == 1


# Every part's piece by its rest centre: the crate and the crowd in the hall, the lift in the loft.
func _part_piece(part: int) -> int:
	return StackedTestPlace.LOFT if part == StackedTestPlace.LIFT_PART else StackedTestPlace.HALL


# Asserts every piece's meshes and every part's picture are drawn exactly as `from_piece`'s row says.
func _assert_drawn_as_row(server: CountingPieceServer, from_piece: int, label: String) -> void:
	var view: PlaceRenderView = _harness.ledger.render_view()
	for piece: int in StackedTestPlace.LAYERED_PIECE_MESHES.size():
		var rids: Array[RID] = view.piece_mesh_rids(piece)
		assert_eq(rids.size(), StackedTestPlace.LAYERED_PIECE_MESHES[piece], "%s: piece %d's meshes" % [label, piece])
		for rid: RID in rids:
			assert_eq(server.is_shown(rid), _in_row(from_piece, piece), "%s: piece %d drawn as the row says" % [label, piece])
	for part: int in StackedTestPlace.LIFT_PART + 1:
		var rids: Array[RID] = view.part_picture_rids(part)
		assert_false(rids.is_empty(), "%s: part %d has a picture" % [label, part])
		for rid: RID in rids:
			assert_eq(server.is_shown(rid), _in_row(from_piece, _part_piece(part)), "%s: part %d drawn as its piece" % [label, part])


# Criterion 1 ---------------------------------------------------------------------------------

func test_from_the_loft_the_hall_and_its_crowd_are_hidden_and_over_the_grating_they_are_drawn() -> void:
	# Arrange
	assert_true(await _load(), "the layered place loads")
	var server: CountingPieceServer = CountingPieceServer.new(true)
	var culler: PieceCuller = _culler(server)
	# Act
	culler.cull_step(StackedTestPlace.LOFT_EYE)
	await _harness.step(1)
	var loft_draws: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	# Assert
	assert_eq(culler.eye_piece(), StackedTestPlace.LOFT, "the eye is in the loft")
	_assert_drawn_as_row(server, StackedTestPlace.LOFT, "from the loft")
	culler.cull_step(StackedTestPlace.GRATING_EYE)
	await _harness.step(1)
	var grating_draws: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	assert_eq(culler.eye_piece(), StackedTestPlace.GRATING, "the eye is over the grating")
	_assert_drawn_as_row(server, StackedTestPlace.GRATING, "over the grating")
	print("[story 022] draw calls a frame: loft %d, grating %d (0 headless: counted through the seam; the counter half waits for story 077)"
			% [loft_draws, grating_draws])


# Criterion 2 ---------------------------------------------------------------------------------

func test_a_frame_in_the_same_piece_makes_one_piece_at_no_server_call_and_allocates_nothing() -> void:
	# Arrange
	assert_true(await _load(), "the layered place loads")
	var server: CountingPieceServer = CountingPieceServer.new(true)
	var pieces: CountingPieceView = CountingPieceView.new(_harness.ledger.piece_view())
	var culler: PieceCuller = _culler(server, pieces)
	var near: Vector3 = StackedTestPlace.LOFT_EYE + Vector3(1.0, 0.0, 1.0)
	culler.cull_step(StackedTestPlace.LOFT_EYE)
	culler.cull_step(near)
	server.clear_record()
	pieces.piece_at_calls = 0
	var serial: int = culler.row_serial()
	var memory_before: int = OS.get_static_memory_usage()
	var objects_before: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	# Act
	for i: int in STILL_FRAMES:
		culler.cull_step(StackedTestPlace.LOFT_EYE if i % 2 == 0 else near)
	# Assert
	assert_eq(Performance.get_monitor(Performance.OBJECT_COUNT) - objects_before, 0.0, "objects made")
	assert_eq(OS.get_static_memory_usage() - memory_before, 0, "bytes allocated")
	assert_eq(pieces.piece_at_calls, STILL_FRAMES, "one piece_at a frame")
	assert_eq(server.calls, 0, "no server call")
	assert_eq(culler.row_serial(), serial, "the row did not change")


# Criterion 3 ---------------------------------------------------------------------------------

func test_crossing_into_another_piece_calls_exactly_the_instances_entering_and_leaving() -> void:
	# Arrange
	assert_true(await _load(), "the layered place loads")
	var view: PlaceRenderView = _harness.ledger.render_view()
	var server: CountingPieceServer = CountingPieceServer.new(true)
	var culler: PieceCuller = _culler(server)
	culler.cull_step(StackedTestPlace.LOFT_EYE)
	server.clear_record()
	# The loft's row and the grating's differ by the hall alone: it enters, with its parts.
	var entering: Array[RID] = []
	entering.append_array(view.piece_mesh_rids(StackedTestPlace.HALL))
	for part: int in StackedTestPlace.LIFT_PART:
		entering.append_array(view.part_picture_rids(part))
	# Act
	culler.cull_step(StackedTestPlace.GRATING_EYE)
	# Assert
	assert_eq(_sorted_ids(server.named), _sorted_ids(entering), "exactly the hall's meshes and its parts' pictures")
	assert_false(server.shown_named.has(false), "every one shown")
	server.clear_record()
	culler.cull_step(StackedTestPlace.LOFT_EYE)
	assert_eq(_sorted_ids(server.named), _sorted_ids(entering), "the same ones leave going back")
	assert_false(server.shown_named.has(true), "every one hidden")
	# The step's time, through the engine's own server call (advisory, ADR-0020 row 14).
	var timed: PieceCuller = _culler(null)
	timed.cull_step(StackedTestPlace.LOFT_EYE)
	var started: int = Time.get_ticks_usec()
	for i: int in TIMED_CROSSINGS:
		timed.cull_step(StackedTestPlace.GRATING_EYE if i % 2 == 0 else StackedTestPlace.LOFT_EYE)
	var per_step_ms: float = float(Time.get_ticks_usec() - started) / 1000.0 / TIMED_CROSSINGS
	timed.cull_step(StackedTestPlace.GRATING_EYE)
	print("[advisory] story 022 cull_step crossing: %.4f ms (%d instances) against row 14's proposed %.1f ms"
			% [per_step_ms, entering.size(), STEP_BUDGET_MS])


func _sorted_ids(rids: Array[RID]) -> Array[int]:
	var ids: Array[int] = []
	for rid: RID in rids:
		ids.append(rid.get_id())
	ids.sort()
	return ids


# Criterion 4 ---------------------------------------------------------------------------------

func test_at_a_point_in_no_piece_the_last_piece_is_kept_and_nothing_changes() -> void:
	# Arrange
	assert_true(await _load(), "the layered place loads")
	var server: CountingPieceServer = CountingPieceServer.new(true)
	var culler: PieceCuller = _culler(server)
	culler.cull_step(StackedTestPlace.LOFT_EYE)
	server.clear_record()
	var serial: int = culler.row_serial()
	assert_eq(_harness.ledger.piece_view().piece_at(StackedTestPlace.NO_PIECE_EYE), -1, "the point is in no piece")
	# Act
	culler.cull_step(StackedTestPlace.NO_PIECE_EYE)
	# Assert
	assert_eq(culler.eye_piece(), StackedTestPlace.LOFT, "the last piece kept")
	assert_eq(server.calls, 0, "nothing shown or hidden")
	assert_eq(culler.row_serial(), serial, "the row unchanged")
	_assert_drawn_as_row(server, StackedTestPlace.LOFT, "after a point in no piece")


# Criterion 5 ---------------------------------------------------------------------------------

func test_a_lift_travelling_from_a_hidden_piece_into_a_drawn_one_is_shown_in_the_frame_its_centre_enters() -> void:
	# Arrange
	assert_true(await _load(), "the layered place loads")
	var pieces: PieceView = _harness.ledger.piece_view()
	var server: CountingPieceServer = CountingPieceServer.new(true)
	var culler: PieceCuller = _culler(server)
	var centres: FakePartCentres = FakePartCentres.new()
	centres.move(StackedTestPlace.LIFT_PART, StackedTestPlace.LIFT_AT + LIFT_RISE)
	culler.hand_part_centres(centres)
	var lift_id: StringName = _harness.place.manifest.parts[StackedTestPlace.LIFT_PART].id
	var body: RID = _harness.ledger.part_body(lift_id)
	assert_true(body.is_valid(), "the lift has a body")
	var body_at: Transform3D = PhysicsServer3D.body_get_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM)
	var shapes: int = PhysicsServer3D.body_get_shape_count(body)
	var layer: int = PhysicsServer3D.body_get_collision_layer(body)
	var picture: Array[RID] = _harness.ledger.render_view().part_picture_rids(StackedTestPlace.LIFT_PART)
	culler.cull_step(StackedTestPlace.HALL_EYE)
	assert_false(server.is_shown(picture[0]), "in the loft, out of the hall's row: hidden")
	# Act and Assert, a frame a step
	var entered: bool = false
	for drop: float in LIFT_DROP:
		var centre: Vector3 = StackedTestPlace.LIFT_AT + LIFT_RISE + Vector3(0.0, drop, 0.0)
		centres.move(StackedTestPlace.LIFT_PART, centre)
		culler.cull_step(StackedTestPlace.HALL_EYE)
		var in_hall: bool = pieces.piece_at(centre) == StackedTestPlace.HALL
		entered = entered or in_hall
		assert_eq(server.is_shown(picture[0]), in_hall, "drop %.1f: drawn in the frame its centre is in the hall" % drop)
	assert_true(entered, "the lift reached the hall")
	assert_false(server.named.has(body), "the body was never named")
	assert_eq(PhysicsServer3D.body_get_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM), body_at, "the body never moved")
	assert_eq(PhysicsServer3D.body_get_shape_count(body), shapes, "its shapes untouched")
	assert_eq(PhysicsServer3D.body_get_collision_layer(body), layer, "its collision untouched")


func test_a_lift_moved_by_the_real_part_mover_is_shown_in_the_frame_its_centre_enters() -> void:
	# Arrange (lead ruling 5: the real mover, through App's adapter)
	assert_true(await _load(), "the layered place loads")
	var pieces: PieceView = _harness.ledger.piece_view()
	var server: CountingPieceServer = CountingPieceServer.new(true)
	var culler: PieceCuller = _culler(server)
	var mover: PartMover = _harness.registry.take_part_mover()
	culler.hand_part_centres(PartMoverCentres.new(mover, _harness.ledger.render_view()))
	var lift: PlacePart = _harness.place.manifest.parts[StackedTestPlace.LIFT_PART]
	var body: RID = _harness.ledger.part_body(lift.id)
	var picture: Array[RID] = _harness.ledger.render_view().part_picture_rids(StackedTestPlace.LIFT_PART)
	culler.cull_step(StackedTestPlace.HALL_EYE)
	assert_false(server.is_shown(picture[0]), "in the loft, out of the hall's row: hidden")
	# Act and Assert, a frame a step
	var entered: bool = false
	for drop: float in LIFT_DROP:
		var xform: Transform3D = lift.rest_transform.translated(Vector3(0.0, drop, 0.0))
		mover.move_part(lift.id, xform)
		culler.cull_step(StackedTestPlace.HALL_EYE)
		var in_hall: bool = pieces.piece_at(xform * lift.local_box.get_center()) == StackedTestPlace.HALL
		entered = entered or in_hall
		assert_eq(server.is_shown(picture[0]), in_hall, "drop %.1f: drawn in the frame its centre is in the hall" % drop)
	assert_true(entered, "the lift reached the hall")
	assert_false(server.named.has(body), "the culler never named the body")
	assert_eq(_harness.sink.fault_count(), 0, str(_harness.sink.entries))


# The culler's own reads (`DrawnPieces` and `FarRowSource`) ---------------------------------------

func test_row_serial_rises_once_for_each_new_eye_piece_and_not_otherwise() -> void:
	# Arrange
	assert_true(await _load(), "the layered place loads")
	var culler: PieceCuller = _culler(CountingPieceServer.new(true))
	var before: int = culler.row_serial()
	# Act and Assert
	culler.cull_step(StackedTestPlace.LOFT_EYE)
	assert_true(culler.row_serial() > before, "the place taken and the loft's row applied")
	var loft: int = culler.row_serial()
	culler.cull_step(StackedTestPlace.LOFT_EYE)
	assert_eq(culler.row_serial(), loft, "same piece: unchanged")
	culler.cull_step(StackedTestPlace.GRATING_EYE)
	assert_eq(culler.row_serial(), loft + 1, "a new eye piece: one more")
	culler.cull_step(StackedTestPlace.NO_PIECE_EYE)
	assert_eq(culler.row_serial(), loft + 1, "no piece: unchanged")
	culler.cull_step(StackedTestPlace.HALL_EYE)
	assert_eq(culler.row_serial(), loft + 2, "the hall: one more")


func test_far_picture_wanted_follows_the_rows_open_air_and_is_true_before_any_eye_piece() -> void:
	# Arrange
	var empty: LoadedPlace = LoadedPlace.new()
	var none: PieceCuller = PieceCuller.new(empty.piece_view(), empty.render_view(), CountingPieceServer.new())
	none.cull_step(StackedTestPlace.LOFT_EYE)
	assert_true(none.far_picture_wanted(), "no place held: nothing known hidden")
	assert_true(await _load(), "the layered place loads")
	var culler: PieceCuller = _culler(CountingPieceServer.new(true))
	assert_true(culler.far_picture_wanted(), "before the first step")
	# Act and Assert (the yard, piece 1, is the open air; the layered place has no far form)
	culler.cull_step(StackedTestPlace.LOFT_EYE)
	assert_false(culler.far_picture_wanted(), "the loft's row holds no open air")
	culler.cull_step(StackedTestPlace.HALL_EYE)
	assert_true(culler.far_picture_wanted(), "the hall's row holds the yard")
	culler.cull_step(StackedTestPlace.GRATING_EYE)
	assert_false(culler.far_picture_wanted(), "the grating's row holds no open air")
	culler.cull_step(StackedTestPlace.NO_PIECE_EYE)
	assert_false(culler.far_picture_wanted(), "no piece: the grating's row kept")


func test_drawn_boxes_are_the_room_boxes_of_exactly_the_drawn_pieces() -> void:
	# Arrange
	assert_true(await _load(), "the layered place loads")
	var pieces: PieceView = _harness.ledger.piece_view()
	var culler: PieceCuller = _culler(CountingPieceServer.new(true))
	# Act and Assert
	for eye: int in [StackedTestPlace.LOFT, StackedTestPlace.HALL, StackedTestPlace.GRATING]:
		var at: Vector3 = StackedTestPlace.LOFT_EYE
		if eye == StackedTestPlace.HALL:
			at = StackedTestPlace.HALL_EYE
		elif eye == StackedTestPlace.GRATING:
			at = StackedTestPlace.GRATING_EYE
		culler.cull_step(at)
		var covered: Array[int] = []
		assert_true(culler.drawn_box_count() > 0, "eye %d: some boxes" % eye)
		for b: int in culler.drawn_box_count():
			var box: AABB = culler.drawn_box(b)
			assert_true(box.has_volume(), "eye %d: box %d has volume" % [eye, b])
			var piece: int = pieces.piece_at(box.get_center())
			assert_true(piece >= 0 and _in_row(eye, piece), "eye %d: box %d is in drawn piece %d" % [eye, b, piece])
			if not covered.has(piece):
				covered.append(piece)
		covered.sort()
		var drawn: Array[int] = []
		for piece: int in StackedTestPlace.LAYERED_PIECE_MESHES.size():
			if _in_row(eye, piece):
				drawn.append(piece)
		assert_eq(covered, drawn, "eye %d: every drawn piece has a box, no other" % eye)
		assert_eq(culler.drawn_box(-1), AABB(), "eye %d: before the range" % eye)
		assert_eq(culler.drawn_box(culler.drawn_box_count()), AABB(), "eye %d: past the range" % eye)


# Criterion 7 ---------------------------------------------------------------------------------

func test_is_drawn_answers_from_the_current_row_and_is_false_with_no_place_held() -> void:
	# Arrange
	var empty: LoadedPlace = LoadedPlace.new()
	var none: PieceCuller = PieceCuller.new(empty.piece_view(), empty.render_view(), CountingPieceServer.new())
	none.cull_step(StackedTestPlace.LOFT_EYE)
	for piece: int in range(-1, StackedTestPlace.LAYERED_PIECE_MESHES.size() + 1):
		assert_false(none.is_drawn(piece), "no place: piece %d not drawn" % piece)
	assert_true(await _load(), "the layered place loads")
	var culler: PieceCuller = _culler(CountingPieceServer.new(true))
	# Act and Assert
	for eye: int in [StackedTestPlace.LOFT, StackedTestPlace.GRATING]:
		culler.cull_step(StackedTestPlace.LOFT_EYE if eye == StackedTestPlace.LOFT else StackedTestPlace.GRATING_EYE)
		for piece: int in StackedTestPlace.LAYERED_PIECE_MESHES.size():
			assert_eq(culler.is_drawn(piece), _in_row(eye, piece), "eye %d: piece %d" % [eye, piece])
		assert_false(culler.is_drawn(-1), "eye %d: no piece -1" % eye)
		assert_false(culler.is_drawn(StackedTestPlace.LAYERED_PIECE_MESHES.size()), "eye %d: none past the count" % eye)
