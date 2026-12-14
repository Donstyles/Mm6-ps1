## Boot story 018 (TR-boot-015): the whole-game Boot, headless, reaches Title with every Milestone 1
## service built and held for teardown. ADR-0005 Validation 13 in its staged form (review record,
## ruling 3): App set up with a pre-filled `ManualClockSource` and a `MemoryDataSource` holding every
## module's data, then `Services.get_property_list()` walked field by field. Every object field is
## on exactly one list below; a field on none fails, so a new field forces a decision. The null lists
## only shrink: an entry whose field is set fails, and so does a not-yet-built list that differs from
## `BootStages.NOT_YET_BUILT`. With both null lists empty this is Validation 13 as written. The
## closing-frame clauses are stories 012 and 013's (`app_closing_test.gd`, `app_clean_end_test.gd`);
## the static wire check is ADR-0006's (`app_wiring_test.gd`). Kept apart from both by its name.
## Every service is read untyped through `get` (tests/README.md, the typed `services.world` trap).
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
## Where the Milestone stand-ins live (ruling 2 of 2026-12-13); none may sit in a `Services` field.
const _STAND_IN_DIR: String = "res://src/app/stand_ins/"
## Frames watched after Title is first on top, to see it stay there with no fault.
const _WATCH_FRAMES: int = 5

## The fields a Milestone 1 Boot sets, in stage order. Each later epic's story adds its field here
## as it adds it to `Services` (ADR-0005 Guideline 13). `log_sink`, `data_source`, `clock_view`,
## `clock_writer` and `clock_source` are this test's pre-fills and must be kept.
## `world_query` is built at stage 9 since world queries story 014, so it is no longer left null.
const _MILESTONE_1_SET: Array[StringName] = [
	&"log_sink", &"logger", &"app_exit", &"clock_view", &"clock_writer", &"chance",
	&"data_source", &"data", &"deferrer",
	&"text",
	&"settings",
	&"game_flow", &"clock_source",
	&"input_reader", &"input",
	&"world_state", &"loaded_place", &"place_catalog", &"cells", &"nav_maps",
	&"heroes",
	&"world_display", &"mover_registry", &"world_query", &"instance_slots", &"movement",
	&"save_and_load", &"render_bridge", &"world", &"sound", &"kit", &"title_owner",
	&"loading_owner", &"options_handout",
	&"wiring",
	&"frame_loop",
]

## Left null, Blocked on a record not yet accepted. A name here need not be declared in `Services`
## yet (a field whose class does not exist is not declared); declared and set, it fails.
## `combat_presentation` also rests on ADR-0014 but is on the not-yet-built list, as
## `BootStages.NOT_YET_BUILT` names it.
const _BLOCKED: Dictionary[StringName, String] = {
	&"figures": "Blocked on ADR-0014 (Proposed): stage 10 (d)",
}

## Left null, its epic not built yet: must equal `BootStages.NOT_YET_BUILT`, owner and epic alike.
const _NOT_YET_BUILT: Dictionary[StringName, String] = {
	&"hero_actions": "hero-actions",
	&"hud": "hud",
	&"combat_presentation": "combat-presentation",
}

## Set only when the data report stops Boot (ADR-0007 Decision 8); null on a Boot that goes on.
const _FAILURE_PATH_ONLY: Array[StringName] = [&"start_up_failure"]

## The `ModeAsker` labels handed at a Milestone 1 Boot, one per holder, in the order handed (ADR-0005
## Decision 4's table): World structure, then the title's and the Loading sheet's owners.
const _ASKERS: Array[StringName] = [&"world", &"title", &"loading"]
## The kit screens defined with an asker, as screen id to its asker's label.
const _SCREEN_ASKERS: Dictionary[StringName, StringName] = {&"title": &"title", &"loading": &"loading"}

var _app: App = null


func after_each() -> void:
	if _app != null and is_instance_valid(_app):
		_app.teardown_modules()
	_app = null
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# Every shipped data and text file in memory, the source each module's own tests read.
func _all_data() -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	return memory


# The real App, booted headless with the test's pre-fills. The clocks are Title's (level stopped,
# the world not running), as on Title in the game: Movement then holds and asks no ground.
func _boot() -> App:
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.data_source = _all_data()
	prefilled.clock_view = ClockView.new()
	prefilled.clock_writer = ClockWriter.new(prefilled.clock_view)
	var clocks: ManualClockSource = ManualClockSource.new(prefilled.clock_writer)
	clocks.set_next(0.0, 0.0, 1.0, ClockView.Level.STOPPED, false)
	prefilled.clock_source = clocks
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	_app = app
	return app


# Every object field `Services` declares, by name, in declaration order.
func _object_fields(services: Services) -> Array[StringName]:
	var names: Array[StringName] = []
	for property: Dictionary in services.get_property_list():
		if property["type"] == TYPE_OBJECT and property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			names.append(StringName(property["name"]))
	return names


func _faults(services: Services) -> Array[String]:
	var lines: Array[String] = []
	for entry: Array in (services.get(&"log_sink") as RecordingLogSink).entries:
		if entry[0] == Log.Level.FAULT:
			lines.append("%s: %s" % [entry[1], entry[2]])
	return lines


func test_the_run_is_headless_with_a_throwaway_user_folder() -> void:
	var throwaway: String = OS.get_environment("TEST_USER_ROOT")

	assert_false(throwaway.is_empty(), "TEST_USER_ROOT is not set: run through tests/run.sh")
	assert_true(OS.get_user_data_dir().begins_with(throwaway),
			"user dir %s is outside the throwaway %s" % [OS.get_user_data_dir(), throwaway])
	assert_eq(DisplayServer.get_name(), "headless")


func test_title_is_on_top_from_the_frame_after_frame_one_with_no_fault() -> void:
	var services: Services = _boot().services()

	await frames(1)
	var first: StringName = (services.get(&"game_flow") as Object).call(&"top").mode_id
	var tops: Array[StringName] = []
	for frame: int in _WATCH_FRAMES:
		await frames(1)
		tops.append((services.get(&"game_flow") as Object).call(&"top").mode_id)

	assert_eq(first, &"boot")
	var titles: Array[StringName] = []
	titles.resize(_WATCH_FRAMES)
	titles.fill(&"title")
	assert_eq(tops, titles)
	assert_eq(_faults(services), [] as Array[String])


func test_every_object_field_is_set_or_on_one_named_null_list() -> void:
	var services: Services = _boot().services()
	await frames(2)

	var fields: Array[StringName] = _object_fields(services)
	for field: StringName in fields:
		var value: Object = services.get(field)
		if _MILESTONE_1_SET.has(field):
			assert_true(value != null, "%s: a Milestone 1 stage builds it, but it is null" % field)
		elif _BLOCKED.has(field):
			assert_true(value == null, "%s is set: take it off the Blocked list (%s)" % [field, _BLOCKED[field]])
		elif _NOT_YET_BUILT.has(field):
			assert_true(value == null, "%s is set: take it off the not-yet-built list and NOT_YET_BUILT"
					% field)
		elif _FAILURE_PATH_ONLY.has(field):
			assert_true(value == null, "%s is set on a Boot that went on" % field)
		else:
			fail("%s is on no list: add it to the set list or name why it is null" % field)
	for field: StringName in _MILESTONE_1_SET:
		assert_true(fields.has(field), "%s is on the set list but Services does not declare it" % field)
	for field: StringName in _FAILURE_PATH_ONLY:
		assert_true(fields.has(field), "%s is on the failure-path list but not declared" % field)
	assert_eq(_faults(services), [] as Array[String])


func test_the_lists_do_not_overlap() -> void:
	var seen: Dictionary[StringName, String] = {}
	var lists: Dictionary[String, Array] = {"set": _MILESTONE_1_SET, "Blocked": _BLOCKED.keys(),
			"not yet built": _NOT_YET_BUILT.keys(), "failure path": _FAILURE_PATH_ONLY}

	for list_name: String in lists:
		for field: StringName in lists[list_name]:
			assert_false(seen.has(field), "%s is on both the %s and the %s list"
					% [field, seen.get(field, ""), list_name])
			seen[field] = list_name


func test_the_not_yet_built_list_equals_boot_stages_not_yet_built() -> void:
	assert_eq(_NOT_YET_BUILT, BootStages.NOT_YET_BUILT)


func test_no_field_holds_a_stand_in() -> void:
	var services: Services = _boot().services()

	for field: StringName in _object_fields(services):
		var value: Object = services.get(field)
		if value == null:
			continue
		var script: Script = value.get_script() as Script
		var path: String = script.resource_path if script != null else ""
		assert_false(path.begins_with(_STAND_IN_DIR), "%s holds the stand-in %s" % [field, path])


func test_every_object_with_teardown_is_in_built() -> void:
	var services: Services = _boot().services()
	await frames(2)

	var built: Array[Object] = services.built
	for field: StringName in _object_fields(services):
		var value: Object = services.get(field)
		if value != null and value.has_method(&"teardown"):
			assert_true(built.has(value), "%s has teardown() but is not in built" % field)


func test_every_mode_asker_handed_out_is_distinct() -> void:
	var services: Services = _boot().services()

	var handed: Array[ModeAsker] = _app.askers_handed()
	var labels: Array[StringName] = []
	for asker: ModeAsker in handed:
		labels.append(asker.label())
	assert_eq(labels, _ASKERS)
	for at: int in handed.size():
		for other: int in range(at + 1, handed.size()):
			assert_false(is_same(handed[at], handed[other]),
					"%s and %s were handed one asker" % [labels[at], labels[other]])
	# The kit's screens hold the very askers Boot recorded, so the record is what the holders hold.
	var screens: Object = (services.get(&"kit") as Object).call(&"screens")
	assert_eq(screens.call(&"count"), _SCREEN_ASKERS.size())
	for screen_id: StringName in _SCREEN_ASKERS:
		var handle: Object = screens.call(&"handle_of", screen_id)
		var at: int = labels.find(_SCREEN_ASKERS[screen_id])
		assert_true(handle != null, "screen %s is not defined" % screen_id)
		if handle != null and at >= 0:
			assert_true(is_same(handle.call(&"asker"), handed[at]),
					"screen %s holds an asker Boot did not record" % screen_id)
