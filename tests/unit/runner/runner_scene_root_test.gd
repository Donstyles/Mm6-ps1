## Checks that `scene_root` is in the tree for one test and that it, and what a test adds under
## it, is freed before the next. Both first tests check the same things, so either order
## proves it.
extends "res://tests/support/test_case.gd"

# The scene_root of the test that ran before, across the suite's per-test instances.
static var _previous_root: WeakRef = null


func test_scene_root_first_of_two_starts_empty_and_in_tree() -> void:
	_check_fresh_root_then_leave_a_node()


func test_scene_root_second_of_two_starts_empty_and_in_tree() -> void:
	_check_fresh_root_then_leave_a_node()


func test_scene_root_survives_an_await_inside_the_tree() -> void:
	# Arrange
	var child: Node = Node.new()
	scene_root.add_child(child)
	# Act
	await frames(2)
	# Assert
	assert_true(child.is_inside_tree())
	assert_eq(scene_root.get_child_count(), 1)
	_previous_root = weakref(scene_root)


func _check_fresh_root_then_leave_a_node() -> void:
	# Assert the start
	if _previous_root != null:
		assert_null(_previous_root.get_ref(), "the scene_root of the last test was not freed")
	assert_true(scene_root.is_inside_tree(), "scene_root must be in the tree")
	assert_eq(scene_root.get_child_count(), 0, "a node left by another test survived it")
	# Act: leave a node behind for the runner to free
	scene_root.add_child(Node.new())
	assert_eq(scene_root.get_child_count(), 1)
	_previous_root = weakref(scene_root)
