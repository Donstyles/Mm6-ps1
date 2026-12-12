## Checks that a test may await, and that `frames()` and `physics_frames()` wait exactly as many
## process frames and physics ticks as asked.
extends "res://tests/support/test_case.gd"


# Counts the process frames and physics ticks it has been part of.
class FrameCounter:
	extends Node

	var processed: int = 0
	var physics_ticks: int = 0

	func _process(_delta: float) -> void:
		processed += 1

	func _physics_process(_delta: float) -> void:
		physics_ticks += 1


func test_synchronous_test_runs_without_a_frame_passes() -> void:
	# Arrange
	var frame_at_start: int = Engine.get_process_frames()
	# Act
	var sum: int = 2 + 2
	# Assert
	assert_eq(sum, 4)
	assert_eq(Engine.get_process_frames(), frame_at_start)


func test_frames_three_lets_exactly_three_process_frames_pass() -> void:
	# Arrange
	var counter: FrameCounter = FrameCounter.new()
	scene_root.add_child(counter)
	# Act
	await frames(3)
	# Assert
	assert_eq(counter.processed, 3)


func test_physics_frames_two_lets_exactly_two_physics_ticks_pass() -> void:
	# Arrange
	var counter: FrameCounter = FrameCounter.new()
	scene_root.add_child(counter)
	# Act
	await physics_frames(2)
	# Assert
	assert_eq(counter.physics_ticks, 2)


func test_frames_zero_returns_in_the_same_frame() -> void:
	# Arrange
	var frame_at_start: int = Engine.get_process_frames()
	# Act
	await frames(0)
	await physics_frames(0)
	# Assert
	assert_eq(Engine.get_process_frames(), frame_at_start)


func test_frames_one_advances_the_engine_one_frame() -> void:
	# Arrange
	var frame_at_start: int = Engine.get_process_frames()
	var counter: FrameCounter = FrameCounter.new()
	scene_root.add_child(counter)
	# Act
	await frames(1)
	# Assert
	assert_eq(counter.processed, 1)
	assert_le(Engine.get_process_frames() - frame_at_start, 1)
