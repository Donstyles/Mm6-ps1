## Period rendering story 032 (ADR-0020 Decision 3, the play-light row; ADR-0002 amendment
## 2026-12-14 third): `LightPool` leaves a play light unlit for the frame when its piece is not drawn
## and no drawn piece's box lies within its `omni_range`; its handle stays valid, and the party's own
## light is never left unlit by this rule. The pieces are a `FakeDrawnPieces` handed to the pool, as
## `PieceCuller` will be. Two pieces 20 m apart along x: piece 0 at the eye, piece 1 beyond a wall.
extends "res://tests/support/test_case.gd"

const REACH_MAX: float = 12.0
const LOOKS: int = 3
## Piece 0: x -10 to 0. Piece 1: x 20 to 30. Piece 2: x 5 to 10, between them.
const BOX_0: AABB = AABB(Vector3(-10, 0, -5), Vector3(10, 4, 10))
const BOX_1: AABB = AABB(Vector3(20, 0, -5), Vector3(10, 4, 10))
const BOX_2: AABB = AABB(Vector3(5, 0, -5), Vector3(5, 4, 10))
## A light in piece 1, 3 m inside it: 23 m from piece 0's box, 13 m from piece 2's.
const IN_PIECE_1: Vector3 = Vector3(23, 2, 0)

var _rig: RenderRig
var _clocks: ClockView
var _pieces: FakeDrawnPieces
var _pool: LightPool


func before_each() -> void:
	_rig = RenderRig.new({"room_light_reach_max": REACH_MAX}, RecordingShaderGlobalWriter.new())
	_rig.fx_lights_max = LOOKS
	_rig.set_up()
	_clocks = ClockView.new()
	_pool = _rig.bridge.light_pool()
	_pieces = FakeDrawnPieces.new()
	_pieces.add_piece(0, BOX_0, true)
	_pieces.add_piece(1, BOX_1, false)
	_pieces.add_piece(2, BOX_2, false)
	_pool.hand_drawn_pieces(_pieces)


func after_each() -> void:
	super()
	_rig.free_all()


func _light(handle: int) -> OmniLight3D:
	return _pool.lights_node().get_child(handle & 7) as OmniLight3D


func test_a_light_in_a_hidden_piece_reaching_no_drawn_piece_is_unlit_and_its_handle_stays_valid() -> void:
	var handle: int = _pool.ask()
	_pool.set_look(handle, IN_PIECE_1, 0.8, 10.0, Color.ORANGE)
	_rig.bridge.present(_clocks)
	assert_false(_light(handle).visible, "a light in a hidden piece, 10 m reach, 13 m from the nearest drawn box, gives no light")
	assert_eq(_pool.lit_count(), 0, "the unlit light is not counted lit")
	assert_eq(_pool.looks_held(), 1, "its place is still held")
	_pool.set_look(handle, IN_PIECE_1, 0.8, 10.0, Color.ORANGE)
	assert_eq(_rig.sink.fault_count(), 0, "the handle is still valid: set_look raises no stale fault")
	_pool.give_back(handle)
	assert_eq(_rig.sink.fault_count(), 0, "and give_back takes it with no fault")


func test_a_light_in_a_hidden_piece_whose_reach_touches_a_drawn_box_is_lit() -> void:
	_pieces.set_drawn(2, true)
	var handle: int = _pool.ask()
	_pool.set_look(handle, IN_PIECE_1, 0.8, 10.0, Color.ORANGE)
	_rig.bridge.present(_clocks)
	assert_false(_light(handle).visible, "13 m from drawn piece 2 with a 10 m reach: still unlit")
	_pool.set_look(handle, IN_PIECE_1, 0.8, 12.0, Color.ORANGE)
	_rig.bridge.present(_clocks)
	assert_false(_light(handle).visible, "13 m from piece 2 with 12 m reach: unlit")
	_pool.set_look(handle, Vector3(21.5, 2, 0), 0.8, 12.0, Color.ORANGE)
	_rig.bridge.present(_clocks)
	assert_true(_light(handle).visible, "11.5 m from drawn piece 2 with 12 m reach: its reach touches a drawn box, so it is lit")
	assert_almost_eq(_light(handle).light_energy, 0.8, 0.0001, "lit at its own strength")


func test_the_eye_drawing_the_lights_piece_again_lights_it_that_frame_at_its_own_strength() -> void:
	var handles: Array[int] = []
	for i: int in LOOKS:
		var handle: int = _pool.ask()
		handles.append(handle)
		_pool.set_look(handle, IN_PIECE_1 + Vector3(0, 0, i), 0.5 + 0.1 * i, 6.0, Color.WHITE)
	_pool.set_party(Vector3(-5, 1.6, 0), 1.0, 8.0, Color.WHITE)
	_rig.bridge.present(_clocks)
	assert_eq(_pool.lit_count(), 1, "the eye in piece 0: only the party's light is lit")
	assert_true(_pool.ask() == LightPool.NO_LIGHT, "the unlit lights still hold their places: a fourth ask is refused")
	_pieces.set_drawn(1, true)
	_rig.bridge.present(_clocks)
	for i: int in LOOKS:
		assert_true(_light(handles[i]).visible, "light %d is lit in the frame its piece is drawn" % i)
		assert_almost_eq(_light(handles[i]).light_energy, 0.5 + 0.1 * i, 0.0001, "light %d keeps its own strength" % i)
	assert_eq(_pool.lit_count(), LOOKS + 1, "all lit: never more than fx_lights_max + 1")
	_pieces.set_drawn(1, false)
	_rig.bridge.present(_clocks)
	assert_eq(_pool.lit_count(), 1, "the piece hidden again: the look lights go unlit that frame")
	assert_le(_pool.lit_count(), LOOKS + 1, "the alive count never passes fx_lights_max + 1")


func test_the_partys_own_light_is_never_left_unlit_by_this_rule() -> void:
	_pieces.set_drawn(0, false)
	_pool.set_party(IN_PIECE_1, 1.0, 4.0, Color.WHITE)
	_rig.bridge.present(_clocks)
	var party: OmniLight3D = _pool.lights_node().get_child(0) as OmniLight3D
	assert_true(party.visible, "the party's light in a hidden piece reaching nothing drawn is still lit")
	assert_eq(_pool.lit_count(), 1)


func test_a_light_in_no_piece_keeps_its_last_piece() -> void:
	var handle: int = _pool.ask()
	_pool.set_look(handle, IN_PIECE_1, 0.8, 4.0, Color.WHITE)
	_rig.bridge.present(_clocks)
	assert_false(_light(handle).visible, "in hidden piece 1: unlit")
	_pool.set_look(handle, Vector3(40, 2, 0), 0.8, 4.0, Color.WHITE)
	_rig.bridge.present(_clocks)
	assert_false(_light(handle).visible, "moved into no piece: it keeps piece 1, still hidden, and reaches nothing drawn")
	_pieces.set_drawn(1, true)
	_rig.bridge.present(_clocks)
	assert_true(_light(handle).visible, "its last piece drawn: lit")


func test_a_light_that_has_stood_in_no_piece_is_lit() -> void:
	var handle: int = _pool.ask()
	_pool.set_look(handle, Vector3(40, 2, 0), 0.8, 4.0, Color.WHITE)
	_rig.bridge.present(_clocks)
	assert_true(_light(handle).visible, "a light never placed in a piece is never hidden by the table")


func test_the_box_test_runs_only_in_a_frame_the_row_or_the_light_changed() -> void:
	var handle: int = _pool.ask()
	_pool.set_look(handle, IN_PIECE_1, 0.8, 10.0, Color.WHITE)
	_rig.bridge.present(_clocks)
	var after_first: int = _pieces.box_reads
	assert_ge(after_first, 1, "the first frame tests the drawn boxes")
	_pool.set_look(handle, IN_PIECE_1, 0.6, 10.0, Color.RED)
	_rig.bridge.present(_clocks)
	_rig.bridge.present(_clocks)
	assert_eq(_pieces.box_reads, after_first, "the same place and reach, the same row: no box is read again")
	_pool.set_look(handle, IN_PIECE_1, 0.6, 11.0, Color.RED)
	_rig.bridge.present(_clocks)
	assert_true(_pieces.box_reads > after_first, "a new reach tests again")
	var after_reach: int = _pieces.box_reads
	_pieces.set_drawn(2, true)
	_rig.bridge.present(_clocks)
	assert_true(_pieces.box_reads > after_reach, "a new row tests again")


func test_with_no_pieces_handed_every_held_light_is_lit() -> void:
	_pool.hand_drawn_pieces(null)
	var handle: int = _pool.ask()
	_pool.set_look(handle, IN_PIECE_1, 0.8, 4.0, Color.WHITE)
	_rig.bridge.present(_clocks)
	assert_true(_light(handle).visible, "no culler handed: nothing is left unlit")
