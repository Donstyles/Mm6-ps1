## Place pipeline story 022, lead ruling 4: each `present` steps the handed `PieceCuller` once, at the
## shown pose's eye position (not the eye pose's), before the light pool and the far switch read its
## row; with none handed nothing is stepped, and `teardown` lets it go. The culler is a recording
## subclass over an empty ledger, so no place is needed.
extends "res://tests/support/test_case.gd"

const EYE_AT: Vector3 = Vector3(1.0, 2.0, 3.0)
const SHOWN_AT: Vector3 = Vector3(4.0, 5.0, 6.0)
const SHOWN_NEXT: Vector3 = Vector3(7.0, 5.0, 9.0)

var _rig: RenderRig
var _view: SplitView
var _clocks: ClockView


## A view whose shown pose differs from its eye pose.
class SplitView extends FixedPartyView:
	var shown: ViewPose = ViewPose.new()

	func shown_pose(out: ViewPose) -> void:
		out.copy_from(shown)


## A culler that records each step's eye point, and each step and row read in `order`.
class RecordingCuller extends PieceCuller:
	var eyes: Array[Vector3] = []
	var order: Array[String] = []

	func cull_step(eye_point: Vector3) -> void:
		eyes.append(eye_point)
		order.append("cull")

	func row_serial() -> int:
		order.append("row")
		return 0

	func far_picture_wanted() -> bool:
		order.append("far")
		return true


func before_each() -> void:
	_rig = RenderRig.new({}, RecordingShaderGlobalWriter.new())
	_view = SplitView.new(EYE_AT)
	_view.shown.origin = SHOWN_AT
	_rig.view = _view
	_rig.set_up()
	_clocks = ClockView.new()


func after_each() -> void:
	super()
	_rig.free_all()


func _culler() -> RecordingCuller:
	var empty: LoadedPlace = LoadedPlace.new()
	return RecordingCuller.new(empty.piece_view(), empty.render_view(), CountingPieceServer.new())


func test_each_present_steps_the_culler_once_at_the_shown_eye_position() -> void:
	# Arrange
	var culler: RecordingCuller = _culler()
	_rig.bridge.hand_piece_culler(culler)
	# Act
	_rig.bridge.present(_clocks)
	_view.shown.origin = SHOWN_NEXT
	_rig.bridge.present(_clocks)
	# Assert
	assert_eq(culler.eyes, [SHOWN_AT, SHOWN_NEXT] as Array[Vector3], "once a frame, on the shown pose")
	assert_true(is_same(_rig.bridge.piece_culler(), culler), "the handed culler")
	assert_eq(_rig.sink.fault_count(), 0, str(_rig.sink.entries))


func test_the_step_comes_before_the_light_pool_and_far_switch_read_the_row() -> void:
	# Arrange
	var culler: RecordingCuller = _culler()
	_rig.bridge.hand_piece_culler(culler)
	_rig.bridge.hand_far_row_source(culler)
	_rig.bridge.light_pool().hand_drawn_pieces(culler)
	culler.order.clear()
	# Act
	_rig.bridge.present(_clocks)
	# Assert
	assert_eq(culler.order, ["cull", "row", "far"] as Array[String],
			"one step, then the light pool reads the row, then the far switch")


func test_with_no_culler_present_steps_nothing_and_teardown_lets_the_culler_go() -> void:
	# Arrange
	var culler: RecordingCuller = _culler()
	# Act
	_rig.bridge.present(_clocks)
	_rig.bridge.hand_piece_culler(culler)
	_rig.bridge.hand_piece_culler(null)
	_rig.bridge.present(_clocks)
	# Assert
	assert_eq(culler.eyes.size(), 0, "never stepped")
	_rig.bridge.hand_piece_culler(culler)
	_rig.bridge.teardown()
	_rig.set(&"_set_up", false)  # torn down here, so `free_all` only frees
	assert_null(_rig.bridge.piece_culler(), "let go at teardown")
