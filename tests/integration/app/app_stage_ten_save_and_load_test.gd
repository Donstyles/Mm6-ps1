## Save-and-load story 001, criterion 5 (ADR-0005 Decision 9, stage 10 (a); Decision 6, the
## writers in the fixed order; Guideline 13): Boot builds `Services.save_and_load`, a `SaveAndLoad`
## over `Services.world_state` and the writers that exist (none at this milestone), at stage 10
## (a), before stage 10's Sound, and appends it to `built`. Stage 10 (e)'s `bind_places` is
## world-structure story 014's, so no partner is bound yet.
##
## `Services.save_and_load` is reached through `in` and `get`: the suite was written before the
## lead's change to `src/app/` and must load, and fail by its assertions, while the field is
## missing. Its store and writers are read through `get("_store")` and `get("_writers")`:
## `SaveAndLoad` has no read for either, and none is added for this test alone.
extends "res://tests/support/test_case.gd"

const WINDOW_PIXELS: Vector2i = Vector2i(960, 540)

var _app: App = null


func before_each() -> void:
	# A Boot test must never touch the real user folder (ruling 2026-12-13): the runner sets both.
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


# Boots App through the real stages over the shipped data, logging into `sink`.
func _boot(sink: RecordingLogSink) -> App:
	var services: Services = Services.new()
	services.log_sink = sink
	var app: App = App.new()
	app.setup(services)
	scene_root.add_child(app)
	_app = app
	return app


# `Services.save_and_load`, or null (and a failure) when `Services` has no such field.
func _save_and_load(services: Services) -> SaveAndLoad:
	if not "save_and_load" in services:
		fail("Services has no save_and_load field (the lead's change has not landed)")
		return null
	return services.get("save_and_load") as SaveAndLoad


# A `Services` with a logger over `sink` and, when `with_store`, a store: what stage 10 (a) reads.
func _stage_inputs(sink: RecordingLogSink, with_store: bool) -> Services:
	var services: Services = Services.new()
	services.log_sink = sink
	services.logger = Log.new(sink)
	if with_store:
		services.world_state = WorldState.new(services.logger)
	return services


# ---- Booted: built at stage 10 (a) over the one store, no writers yet, in `built` ------------

func test_boot_builds_save_and_load_over_the_one_store_with_heroes_writer_only() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _boot(sink).services()

	var save_and_load: SaveAndLoad = _save_and_load(services)

	assert_true(save_and_load != null, "Services.save_and_load is a SaveAndLoad after Boot")
	if save_and_load == null:
		return
	assert_true(save_and_load.get("_store") == services.world_state, "over Services.world_state")
	# Heroes-and-party story 022: Heroes and party's writer is the one saving module's writer built
	# yet, last in the fixed order (Game flow and Movement have none).
	var writers: Array = save_and_load.get("_writers") as Array
	assert_eq(writers.size(), 1, "Heroes and party's writer only at this milestone")
	if writers.size() == 1:
		assert_true(writers[0] == (services.get(&"heroes") as Object).call(&"save_writer"),
				"the writer is Heroes and party's")
	assert_true(save_and_load is CollectStep, "World structure's setup can take it")
	assert_true(save_and_load.places_bound(), "bound at stage 10 (e)")
	assert_eq(sink.fault_count(), 0, "Boot logged no fault")


func test_save_and_load_is_in_built_once_and_before_stage_ten_sound() -> void:
	var services: Services = _boot(RecordingLogSink.new()).services()
	var save_and_load: SaveAndLoad = _save_and_load(services)
	if save_and_load == null:
		return

	assert_eq(services.built.count(save_and_load), 1, "appended to built once")
	assert_true(services.sound != null, "stage 10 (c) built Sound")
	assert_true(services.built.find(save_and_load) < services.built.find(services.sound),
			"stage 10 (a) comes before (c)")


func test_a_booted_collect_calls_nothing_and_leaves_the_store_as_it_was() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _boot(sink).services()
	var save_and_load: SaveAndLoad = _save_and_load(services)
	if save_and_load == null:
		return
	var dump_before: String = services.world_state.dump()
	var entries_before: int = sink.entries.size()

	save_and_load.collect()

	assert_eq(services.world_state.dump(), dump_before)
	assert_eq(sink.entries.size(), entries_before, "nothing logged")


# ---- Stage 10 (a) alone: built only when null, and only over a store --------------------------

func test_stage_ten_builds_save_and_load_once_and_keeps_it_on_a_second_call() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _stage_inputs(sink, true)
	var stages: BootStages = BootStages.new()

	stages.stage_10(services, scene_root, FixedWindowSize.new(WINDOW_PIXELS))
	var first: SaveAndLoad = _save_and_load(services)
	stages.stage_10(services, scene_root, FixedWindowSize.new(WINDOW_PIXELS))

	assert_true(first != null, "built with Settings, Input and Game flow not built")
	assert_true(_save_and_load(services) == first, "a second call keeps it")
	assert_eq(services.built.count(first) if first != null else 0, 1)
	assert_eq(sink.fault_count(), 0)


func test_stage_ten_without_a_store_logs_one_fault_and_builds_no_save_and_load() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _stage_inputs(sink, false)
	var stages: BootStages = BootStages.new()

	stages.stage_10(services, scene_root, FixedWindowSize.new(WINDOW_PIXELS))

	assert_true(_save_and_load(services) == null, "nothing built without stage 7's store")
	assert_eq(sink.fault_count(), 1)
	assert_eq(services.built.size(), 0)
