## ADR-0004 Validation 1: `ClockWriter.write` sets steps, speed, level, `world_running`, adds to
## the times and raises `frame_index`; `ClockView` has no setter.
extends "res://tests/support/test_case.gd"


func test_write_sets_steps_speed_level_and_world_running() -> void:
	var view: ClockView = ClockView.new()
	var writer: ClockWriter = ClockWriter.new(view)

	writer.write(0.1, 0.2, 0.3, 0.5, ClockView.Level.STOPPED, true)

	assert_almost_eq(view.world_step(), 0.1, 0.0001)
	assert_almost_eq(view.stage_step(), 0.2, 0.0001)
	assert_almost_eq(view.interface_step(), 0.3, 0.0001)
	assert_almost_eq(view.world_speed(), 0.5, 0.0001)
	assert_eq(view.level_in_force(), ClockView.Level.STOPPED)
	assert_true(view.world_running())


func test_write_adds_each_step_to_its_time_and_counts_frames() -> void:
	var view: ClockView = ClockView.new()
	var writer: ClockWriter = ClockWriter.new(view)

	writer.write(0.1, 0.2, 0.3, 1.0, ClockView.Level.RUNNING, true)
	writer.write(0.1, 0.2, 0.3, 1.0, ClockView.Level.RUNNING, true)

	assert_almost_eq(view.world_time(), 0.2, 0.0001)
	assert_almost_eq(view.stage_time(), 0.4, 0.0001)
	assert_almost_eq(view.interface_time(), 0.6, 0.0001)
	assert_eq(view.frame_index(), 2)


func test_a_fresh_view_reads_zero_and_stopped_level_running_default() -> void:
	var view: ClockView = ClockView.new()

	assert_eq(view.frame_index(), 0)
	assert_almost_eq(view.world_time(), 0.0, 0.0001)
	assert_false(view.world_running())


func test_view_has_no_public_setter() -> void:
	var view: ClockView = ClockView.new()
	var script: Script = view.get_script() as Script

	for method: Dictionary in script.get_script_method_list():
		var method_name: String = method["name"]
		assert_false(method_name.begins_with("set_"), "setter %s" % method_name)
