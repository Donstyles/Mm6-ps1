## Story 008: App is the only node of the main scene and keeps a pre-filled field
## (ADR-0005 Decisions 1 and 9).
extends "res://tests/support/test_case.gd"


func after_each() -> void:
	# App's stage 1 turns the engine's own quit-on-close off; put it back for the runner.
	if is_inside_tree_safe():
		scene_root.get_tree().auto_accept_quit = true


func is_inside_tree_safe() -> bool:
	return scene_root != null and scene_root.is_inside_tree()


func _launch(prefilled: Services) -> App:
	var app: App = App.new()
	if prefilled != null:
		app.setup(prefilled)
	scene_root.add_child(app)
	return app


func test_prefilled_log_sink_is_kept_and_the_logger_writes_to_it() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var prefilled: Services = Services.new()
	prefilled.log_sink = sink

	var app: App = _launch(prefilled)
	var before: int = sink.entries.size()  # Boot's own lines (the place catalog's count, world story 013)
	app.services().logger.info(&"test", "hello")

	assert_true(app.services().log_sink == sink, "the pre-filled sink was replaced")
	assert_not_null(app.services().logger)
	assert_eq(sink.entries.slice(before), [[Log.Level.INFO, &"test", "hello"]])


func test_app_with_nothing_prefilled_builds_a_console_sink() -> void:
	var app: App = _launch(null)

	assert_true(app.services().log_sink is ConsoleLogSink, "no ConsoleLogSink built")
	assert_not_null(app.services().logger)
	# App reports leaving the tree without a close as a fault; keep it off the console.
	app.services().logger = Log.new(RecordingLogSink.new())


func test_project_names_app_scene_as_main_scene_and_has_no_autoload() -> void:
	var text: String = FileAccess.get_file_as_string("res://project.godot")

	assert_true(text.contains('run/main_scene="res://src/app/app.tscn"'), "main scene not set")
	assert_false(text.contains("[autoload]"), "project.godot has an [autoload] section")


func test_main_scene_holds_only_app() -> void:
	var packed: PackedScene = load("res://src/app/app.tscn") as PackedScene
	var root: Node = packed.instantiate()

	assert_true(root is App, "the scene root is not App")
	assert_eq(root.get_child_count(), 0)
	root.free()
