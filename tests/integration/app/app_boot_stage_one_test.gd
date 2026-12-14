## Story 009: Boot stage 1 builds the log, the exit adapter, the clocks and the chance streams
## (ADR-0005 Decision 9, stage 1; ADR-0004 Decision 8).
extends "res://tests/support/test_case.gd"


func after_each() -> void:
	# Stage 1 turns the engine's own quit-on-close off; put it back for the runner.
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


func _launch() -> App:
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()  # App's own report at exit must not reach the console
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	return app


func test_stage_one_sets_every_field_it_owns() -> void:
	var services: Services = _launch().services()

	assert_not_null(services.log_sink)
	assert_not_null(services.logger)
	assert_not_null(services.app_exit)
	assert_not_null(services.clock_view)
	assert_not_null(services.clock_writer)
	assert_not_null(services.chance)
	# The Deferrer is built at the end of stage 2 (ruling 2026-12-13), after this stage.


func test_stage_one_turns_the_engines_own_quit_off() -> void:
	var app: App = _launch()

	assert_false(app.get_tree().auto_accept_quit)


func test_clock_writer_is_made_over_the_built_clock_view() -> void:
	var services: Services = _launch().services()

	services.clock_writer.write(0.1, 0.2, 0.3, 1.0, ClockView.Level.STAGED, false)

	assert_almost_eq(services.clock_view.interface_step(), 0.3, 0.0001)
	assert_eq(services.clock_view.level_in_force(), ClockView.Level.STAGED)


func test_every_built_module_with_teardown_is_in_built_in_order() -> void:
	var services: Services = _launch().services()
	var in_order: Array[Object] = [
		services.log_sink, services.logger, services.app_exit, services.clock_view,
		services.clock_writer, services.chance, services.deferrer, services.game_flow, services.input,
		services.nav_maps, services.get(&"heroes"), services.movement, services.save_and_load,
		services.render_bridge,
		services.world,
	]
	var expected: Array[Object] = []
	for module: Object in in_order:
		if module.has_method("teardown"):
			expected.append(module)

	var at: int = expected.size()
	assert_true(services.built[at] is VoiceBusPool, "stage 10 (c): the pool first")
	assert_true(services.built[at + 1] is EngineVoiceOutput, "then the output")
	expected.append(services.built[at])
	expected.append(services.built[at + 1])
	expected.append_array([services.sound, services.kit])
	assert_true(services.built[expected.size()] is TitleOwner, "stage 10 (f): the title's owner after the kit")
	expected.append(services.built[expected.size()])
	assert_true(services.built[expected.size()] is LoadingOwner,
			"stage 10 (f): the Loading sheet's owner after the title's (interface kit story 044)")
	expected.append(services.built[expected.size()])
	expected.append(services.options_handout)
	assert_eq(services.built, expected)


func test_close_request_is_recorded_without_quitting() -> void:
	var app: App = _launch()
	assert_false(app.app_exit().close_requested())

	app.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

	assert_true(app.app_exit().close_requested())
	assert_true(app.get_tree() != null and not app.get_tree().root.is_queued_for_deletion())
	assert_true(app.app_exit() == app.services().app_exit)


func test_exit_after_frame_records_the_wish_and_the_wish_is_readable() -> void:
	var app: App = _launch()
	assert_false(app.exit_wished())

	app.app_exit().exit_after_frame()

	assert_true(app.exit_wished())


func test_prefilled_app_exit_is_kept() -> void:
	var fake: RecordingAppExit = RecordingAppExit.new()
	var prefilled: Services = Services.new()
	prefilled.app_exit = fake
	prefilled.log_sink = RecordingLogSink.new()
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)

	assert_true(app.services().app_exit == fake)
