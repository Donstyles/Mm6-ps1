## World queries story 014: Boot stage 9 builds `PhysicsWorldQuery` after the mover registry, over
## the `World3D` of `WorldViewport` (ADR-0010's amendment of 2026-12-13), the registry, stage 7's
## cell states and the ledger's `ground_view()`, the collision knobs and App's logger (ADR-0005
## Decision 9). Movement and Sound hold that same object; a pre-filled `world_query` is kept; the
## `NoWorldQuery` stand-in is gone. Booted headless in the run's throwaway `user://`.
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _STAND_IN_PATH: String = "res://src/app/stand_ins/no_world_query.gd"

var _app: App = null


func after_each() -> void:
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


func _boot(prefilled_world_query: WorldQuery = null) -> App:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.data_source = memory
	prefilled.world_query = prefilled_world_query
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	_app = app
	return app


func _faults(services: Services) -> int:
	return (services.log_sink as RecordingLogSink).fault_count()


func test_boot_builds_a_physics_world_query_and_movement_and_sound_hold_that_same_one() -> void:
	var app: App = _boot()
	var services: Services = app.services()

	assert_true(services.world_query is PhysicsWorldQuery, "stage 9 built the real query")
	assert_true(services.sound.get(&"_query") == services.world_query, "Sound holds the same object")
	assert_true(services.movement.get(&"_world") == services.world_query, "Movement holds the same object")
	assert_eq(_faults(services), 0)


func test_no_stand_in_is_handed_and_the_stand_in_file_is_gone() -> void:
	var app: App = _boot()

	assert_false(app.stand_ins_handed().has(&"world_query"), str(app.stand_ins_handed()))
	assert_false(BootStages.NOT_YET_BUILT.has(&"world_query"))
	assert_false(FileAccess.file_exists(_STAND_IN_PATH), "no_world_query.gd is deleted")
	assert_false(FileAccess.file_exists(_STAND_IN_PATH + ".uid"), "and its .uid")
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		assert_false(entry["class"] == &"NoWorldQuery", "no NoWorldQuery class is registered")


func test_the_query_reads_the_world_viewports_world_whose_space_world_structure_was_handed() -> void:
	var services: Services = _boot().services()
	var query: Object = services.world_query
	# Read through `call` and `get`, not typed members: this suite run alone otherwise leaves 32
	# scripts in use at exit (tests/README.md, known leak traps).
	var viewport: Object = (services.world_display as Object).call(&"world_viewport")
	var world: Object = viewport.call(&"find_world_3d")

	assert_true(query.get(&"_world") == world, "the WorldViewport's World3D")
	assert_eq(world.get(&"space"), services.get(&"world").get(&"_space"),
			"the space World structure enters chunks into")


func test_the_query_is_set_up_over_the_registry_the_cells_the_ground_view_and_the_collision_knobs() -> void:
	var services: Services = _boot().services()
	var query: Object = services.world_query

	assert_true(query.get(&"_registry") == services.mover_registry)
	assert_true(query.get(&"_cells") == services.cells)
	assert_true(query.get(&"_kinds") == services.loaded_place.ground_view())
	assert_true(query.get(&"_knobs") == services.data.knobs(&"world_collision_knobs"))
	assert_true(query.get(&"_logger") == services.logger)


func test_a_prefilled_fake_world_query_is_kept_and_handed_to_movement_and_sound() -> void:
	var fake: FakeWorldQuery = FakeWorldQuery.new()
	var app: App = _boot(fake)
	var services: Services = app.services()

	assert_true(services.world_query == fake, "stage 9 keeps the fake")
	assert_true(services.sound.get(&"_query") == fake)
	assert_true(services.movement.get(&"_world") == fake)
	assert_eq(app.stand_ins_handed(), [] as Array[StringName])


func test_stage_9_with_no_parent_has_no_world_and_builds_no_query_and_logs_nothing_for_it() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = Services.new()
	services.log_sink = sink
	services.logger = Log.new(sink)
	services.clock_view = ClockView.new()
	services.data = DataCatalog.new(ResDataSource.new(), services.logger, false)
	services.data.load_all(BootStages.DATA_ROOT, BootStages.shipped_schemas())
	var before: int = sink.fault_count()

	BootStages.new().stage_9(services)

	assert_not_null(services.mover_registry, "the registry is still built")
	assert_null(services.world_query, "no WorldViewport, so no World3D to ask")
	assert_eq(sink.fault_count(), before)
