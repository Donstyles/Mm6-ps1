## Party movement story 004 (GDD rule 15; formula 6; AC-17's arithmetic, AC-33): a push is a flat
## direction and a speed held to `push_speed_max`, fading at a steady rate to nothing over
## `push_decay_time`; its motion over a step is the exact integral of that fade. A new push
## replaces what is left only when at least as fast; in one step the faster stands, and of two
## equal the later (ruling R52). `PartyPushSink` records the party's push for the next step and
## does nothing else (ADR-0010 Decision 11).
extends "res://tests/support/test_case.gd"

const Fixtures: GDScript = preload("res://tests/unit/movement/movement_fixtures.gd")
const DISTANCE_TOLERANCE: float = 0.05
const FRAME_60: float = 1.0 / 60.0
const SPEED_MAX: float = 8.0
const DECAY: float = 0.3
const EAST: Vector3 = Vector3(1.0, 0.0, 0.0)
const NORTH: Vector3 = Vector3(0.0, 0.0, -1.0)


# Steps the push for `seconds` at 60 a second; returns the motion summed.
func _run(push: PartyPush, seconds: float) -> Vector3:
	var moved: Vector3 = Vector3.ZERO
	var steps: int = roundi(seconds / FRAME_60)
	for step: int in steps:
		moved += MovementFormulas.push_step(push, FRAME_60, DECAY)
	return moved


func _offer(push: PartyPush, direction: Vector3, speed: float) -> bool:
	return MovementFormulas.push_offer(push, direction, speed, SPEED_MAX)


func _warns(sink: RecordingLogSink) -> int:
	var count: int = 0
	for entry: Array in sink.entries:
		if entry[0] == Log.Level.WARN:
			count += 1
	return count


# ---- AC-17 ------------------------------------------------------------------------------------

func test_a_six_metre_push_moves_point_nine_and_is_gone_in_point_three() -> void:
	# Arrange
	var push: PartyPush = PartyPush.new()
	_offer(push, EAST, 6.0)
	# Act
	var moved: Vector3 = _run(push, 0.3)
	# Assert
	assert_almost_eq(moved.length(), 0.9, DISTANCE_TOLERANCE)
	assert_almost_eq(moved.normalized().dot(EAST), 1.0, 0.0001)
	assert_le(push.left, 0.000001)
	assert_eq(MovementFormulas.push_step(push, FRAME_60, DECAY), Vector3.ZERO)


func test_a_twenty_metre_push_is_held_to_eight_and_moves_one_point_two() -> void:
	# Arrange
	var push: PartyPush = PartyPush.new()
	_offer(push, EAST, 20.0)
	# Act
	var moved: Vector3 = _run(push, 0.5)
	# Assert
	assert_almost_eq(push.start, 8.0, 0.0001)
	assert_almost_eq(moved.length(), 1.2, DISTANCE_TOLERANCE)


func test_an_equal_push_later_takes_over_whole() -> void:
	# Arrange: 6 east, then 0.1 s later 6 north (4 left of the first).
	var push: PartyPush = PartyPush.new()
	_offer(push, EAST, 6.0)
	_run(push, 0.1)
	_offer(push, NORTH, 6.0)
	# Act
	var after: Vector3 = _run(push, 0.5)
	# Assert: from then on the second's alone.
	assert_almost_eq(after.length(), 0.9, DISTANCE_TOLERANCE)
	assert_almost_eq(after.x, 0.0, 0.000001)


func test_a_weaker_push_is_ignored_and_the_first_fades_as_alone() -> void:
	# Arrange
	var push: PartyPush = PartyPush.new()
	_offer(push, EAST, 6.0)
	var before: Vector3 = _run(push, 0.1)
	_offer(push, NORTH, 2.0)
	# Act
	var after: Vector3 = _run(push, 0.5)
	# Assert
	assert_almost_eq((before + after).length(), 0.9, DISTANCE_TOLERANCE)
	assert_almost_eq(after.z, 0.0, 0.000001)


func test_a_push_of_exactly_what_is_left_replaces_it() -> void:
	# Arrange: 4 m/s is left 0.1 s into a 6 m/s push.
	var push: PartyPush = PartyPush.new()
	_offer(push, EAST, 6.0)
	_run(push, 0.1)
	_offer(push, NORTH, push.left)
	# Act
	var after: Vector3 = _run(push, 0.5)
	# Assert: 4 x 0.3 / 2 = 0.6 north.
	assert_almost_eq(after.length(), 0.6, DISTANCE_TOLERANCE)
	assert_almost_eq(after.x, 0.0, 0.000001)


func test_an_upward_part_never_lifts_the_push() -> void:
	# Arrange
	var push: PartyPush = PartyPush.new()
	_offer(push, Vector3(1.0, 1.0, 0.0).normalized(), 6.0)
	# Act
	var moved: Vector3 = _run(push, 0.3)
	# Assert
	assert_eq(moved.y, 0.0)
	assert_eq(push.direction.y, 0.0)
	assert_almost_eq(moved.length(), 0.9, DISTANCE_TOLERANCE)


func test_a_step_longer_than_the_fade_moves_the_whole_push() -> void:
	# Arrange
	var push: PartyPush = PartyPush.new()
	_offer(push, EAST, 6.0)
	# Act
	var moved: Vector3 = MovementFormulas.push_step(push, 0.5, DECAY)
	# Assert: the exact integral, the same as at 60 steps a second (rule 24).
	assert_almost_eq(moved.length(), 0.9, 0.0001)
	assert_eq(push.left, 0.0)


func test_a_zero_length_direction_or_no_speed_is_not_taken() -> void:
	# Arrange
	var push: PartyPush = PartyPush.new()
	# Act / Assert
	assert_false(_offer(push, Vector3.ZERO, 6.0))
	assert_false(_offer(push, Vector3.UP, 6.0), "straight up flattens to nothing")
	assert_false(_offer(push, EAST, 0.0))
	assert_false(push.has_pending)


# ---- AC-33 ------------------------------------------------------------------------------------

func test_two_in_one_step_keep_the_faster_in_either_order() -> void:
	for order: Array in [[3.0, 6.0], [6.0, 3.0]]:
		# Arrange
		var push: PartyPush = PartyPush.new()
		var slow_dir: Vector3 = EAST if order[0] == 3.0 else NORTH
		var fast_dir: Vector3 = NORTH if order[0] == 3.0 else EAST
		_offer(push, slow_dir if order[0] == 3.0 else fast_dir, order[0])
		_offer(push, fast_dir if order[0] == 3.0 else slow_dir, order[1])
		# Act
		var moved: Vector3 = _run(push, 0.5)
		# Assert
		assert_almost_eq(moved.length(), 0.9, DISTANCE_TOLERANCE, str(order))
		assert_almost_eq(moved.normalized().dot(fast_dir), 1.0, 0.0001, str(order))


func test_two_equal_in_one_step_take_the_later() -> void:
	# Arrange
	var push: PartyPush = PartyPush.new()
	_offer(push, EAST, 6.0)
	_offer(push, NORTH, 6.0)
	# Act
	var moved: Vector3 = _run(push, 0.5)
	# Assert
	assert_almost_eq(moved.length(), 0.9, DISTANCE_TOLERANCE)
	assert_almost_eq(moved.normalized().dot(NORTH), 1.0, 0.0001)


# ---- the sink ---------------------------------------------------------------------------------

func test_the_sink_records_the_partys_push_and_warns_once_for_another_bearer() -> void:
	# Arrange
	var log_sink: RecordingLogSink = RecordingLogSink.new()
	var push: PartyPush = PartyPush.new()
	var sink: PushSink = PartyPushSink.new(push, Fixtures.knobs(), Log.new(log_sink))
	# Act
	sink.push(BearerId.hero(1), EAST, 6.0)
	var after_other: bool = push.has_pending
	sink.push(BearerId.party(), NORTH, 20.0)
	# Assert
	assert_false(after_other, "another bearer's push is not recorded")
	assert_true(push.has_pending)
	assert_almost_eq(push.pending_speed, 8.0, 0.0001)
	assert_eq(push.pending_direction, NORTH)
	assert_eq(push.left, 0.0, "recorded for the next step, not applied")
	assert_eq(_warns(log_sink), 1)
	assert_eq(log_sink.entries.size(), 1)


func test_the_sink_warns_once_for_a_zero_direction_and_has_no_signal() -> void:
	# Arrange
	var log_sink: RecordingLogSink = RecordingLogSink.new()
	var push: PartyPush = PartyPush.new()
	var sink: PartyPushSink = PartyPushSink.new(push, Fixtures.knobs(), Log.new(log_sink))
	# Act
	sink.push(BearerId.party(), Vector3.ZERO, 6.0)
	# Assert: it emits nothing because it declares nothing to emit.
	assert_false(push.has_pending)
	assert_eq(_warns(log_sink), 1)
	assert_eq(sink.get_script().get_script_signal_list().size(), 0)
