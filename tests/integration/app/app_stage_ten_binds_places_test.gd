## World structure story 014, criterion 4's App half (ADR-0005 Decision 9, stage 10 (e); ADR-0008
## Key Interfaces `setup`, `register_fields`, `place_tasks`): Boot sets World structure up with the
## one store and Save and load as its collect step, registers kind `world` in the store, and hands
## `world.place_tasks()` to `save_and_load.bind_places`. Held at story 014 and copied here by
## world-structure story 013, which builds `Services.world`. `Services.world` is reached through `in`
## and `get`, as it was written before the field existed.
extends "res://tests/support/test_case.gd"

var _app: App = null


func before_each() -> void:
	var throwaway: String = OS.get_environment("TEST_USER_ROOT")
	assert_false(throwaway.is_empty(), "TEST_USER_ROOT is not set: run through tests/run.sh")
	assert_true(OS.get_user_data_dir().begins_with(throwaway),
			"user dir %s is outside the throwaway %s" % [OS.get_user_data_dir(), throwaway])
	assert_eq(DisplayServer.get_name(), "headless")


func after_each() -> void:
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


func test_boot_binds_world_structure_place_tasks_to_save_and_load_at_stage_ten_e() -> void:
	# Arrange
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = Services.new()
	services.log_sink = sink
	var app: App = App.new()
	app.setup(services)
	# Act
	scene_root.add_child(app)
	_app = app
	# Assert
	var built: Services = app.services()
	assert_true("world" in built, "Services has a world field (story 013)")
	if not "world" in built:
		return
	var world: Object = built.get("world")
	var save_and_load: Object = built.get("save_and_load")
	assert_true(world != null and save_and_load != null, "both built")
	if world == null or save_and_load == null:
		return
	assert_true(save_and_load.call("places_bound"), "bind_places was called")
	assert_true(save_and_load.get("_places") == world.call("place_tasks"),
			"the partner is world.place_tasks()")
	assert_true(world.get("_store") == built.world_state, "World structure holds the one store")
	assert_true(world.get("_collect_step") == save_and_load, "its collect step is Save and load")
	assert_true(built.world_state.field_table().has(&"world"), "register_fields registered kind world")
	assert_eq(sink.fault_count(), 0, "Boot logged no fault")
