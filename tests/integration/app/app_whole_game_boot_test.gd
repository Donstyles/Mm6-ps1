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
## Boot story 021 adds Validation 13's writer clause: Save and load's writers are the `save_writer()`
## of each owner on `BootStages.COLLECT_ORDER`, in that order and nothing else, and every kind the
## store holds is on `_KINDS` with its owner and its way into the store. Save and load's array is
## read through `get("_writers")`, as save-and-load story 001's suite reads it.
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

## ADR-0005 Decision 6's collect order as `Services` field names (Game flow, Movement, Hero actions,
## Conditions, Creature behaviour, Roster, Heroes and party): the test's own copy, held equal to
## `BootStages.COLLECT_ORDER`. Field names are ADR-0005 Key Interfaces'.
const _COLLECT_ORDER: Array[StringName] = [&"game_flow", &"movement", &"hero_actions",
		&"conditions", &"creatures", &"roster", &"heroes"]

## The ways a kind reaches the store (ADR-0005 Decision 6).
const _COLLECTED: String = "collected"
const _WRITTEN_THROUGH: String = "written through"
const _NEW_GAME_ONLY: String = "new game only"
## The owner of a kind that is no `Services` field: App itself.
const _APP: StringName = &"app"

## Every kind a Milestone 1 Boot registers, as kind to `[owner, way]`. It only grows by decision:
## a new registration fails until it is added here with its owner and how it reaches the store.
const _KINDS: Dictionary[StringName, Array] = {
	# App registers it at stage 7 and keeps its writer for the new-game task alone (Decision 7).
	&"chance": [_APP, _NEW_GAME_ONLY],
	# World structure writes the place on each crossing, at the moment (ADR-0008 Decision 9).
	&"world": [&"world", _WRITTEN_THROUGH],
	# Heroes and party's records, written at the collect step (heroes-and-party story 019).
	&"hero": [&"heroes", _COLLECTED],
}

## The `_COLLECT_ORDER` names with no writer at this milestone, and why. The list only shrinks: an
## entry that gains a writer fails until it is taken off.
const _EMPTY_SLOTS: Dictionary[StringName, String] = {
	&"game_flow": "built, no save_writer() until its play time saves (Decision 6, rule 21)",
	&"movement": "built, no save_writer() until its story adds one",
	&"hero_actions": "no Services field: on NOT_YET_BUILT, and saves nothing in this pass (rule 30)",
	&"conditions": "no Services field: the Conditions epic is not built",
	&"creatures": "no Services field: saves nothing in this pass (rule 40)",
	&"roster": "no Services field: saves nothing in this pass (rule 24)",
}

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


# Save and load's writers as App handed them, read through `get` (save-and-load story 001 ruled no
# read is added for a test alone).
func _held_writers(services: Services) -> Array:
	return (services.get(&"save_and_load") as Object).get(&"_writers") as Array


# The writers App should hand: the `save_writer()` of each owner on `BootStages.COLLECT_ORDER`
# whose field is set and has one, in that order. A name `Services` does not declare reads null.
func _expected_writers(services: Services) -> Array:
	var writers: Array = []
	for field: StringName in BootStages.COLLECT_ORDER:
		var owner: Object = services.get(field)
		if owner != null and owner.has_method(&"save_writer"):
			writers.append(owner.call(&"save_writer"))
	return writers


func _holds(objects: Array, wanted: Object) -> bool:
	for held: Object in objects:
		if is_same(held, wanted):
			return true
	return false


func test_collect_order_equals_decision_six() -> void:
	assert_eq(BootStages.COLLECT_ORDER, _COLLECT_ORDER)


func test_save_and_load_holds_each_collect_order_writer_in_order_and_nothing_else() -> void:
	var services: Services = _boot().services()
	await frames(2)

	var held: Array = _held_writers(services)
	var expected: Array = _expected_writers(services)

	assert_eq(held.size(), expected.size(), "Save and load holds %d writers, the collect order gives %d"
			% [held.size(), expected.size()])
	for at: int in mini(held.size(), expected.size()):
		assert_true(is_same(held[at], expected[at]), "writer %d is not the collect order's writer %d"
				% [at, at])
	for at: int in held.size():
		for other: int in range(at + 1, held.size()):
			assert_false(is_same(held[at], held[other]), "writers %d and %d are one writer" % [at, other])
	# At this milestone the array is Heroes and party's writer alone.
	var heroes_writer: Object = (services.get(&"heroes") as Object).call(&"save_writer")
	assert_eq(expected.size(), 1, "the collect order should give Heroes and party's writer alone")
	if expected.size() == 1:
		assert_true(is_same(expected[0], heroes_writer), "the one writer is not Heroes and party's")
	assert_eq(_faults(services), [] as Array[String])


func test_every_registered_kind_is_on_the_kind_map_with_its_way_into_the_store() -> void:
	var services: Services = _boot().services()
	await frames(2)

	var table: Dictionary = (services.get(&"world_state") as Object).call(&"field_table")
	var held_kinds: Array[StringName] = []
	for kind: Variant in table.keys():
		held_kinds.append(StringName(kind))
	var held: Array = _held_writers(services)

	for kind: StringName in held_kinds:
		assert_true(_KINDS.has(kind), "kind %s is on no map: name its owner and how it reaches the store"
				% kind)
	for kind: StringName in _KINDS:
		assert_true(held_kinds.has(kind), "kind %s is on the map but the store does not hold it" % kind)
		assert_true([_COLLECTED, _WRITTEN_THROUGH, _NEW_GAME_ONLY].has(_KINDS[kind][1]),
				"kind %s has no known way into the store" % kind)
		if _KINDS[kind][1] != _COLLECTED:
			continue
		var owner_field: StringName = _KINDS[kind][0]
		var owner: Object = services.get(owner_field)
		assert_true(owner != null, "kind %s is collected but its owner %s is not set" % [kind, owner_field])
		assert_true(BootStages.COLLECT_ORDER.has(owner_field),
				"kind %s is collected but its owner %s is not on COLLECT_ORDER" % [kind, owner_field])
		if owner == null or not owner.has_method(&"save_writer"):
			fail("kind %s is collected but its owner %s has no save_writer()" % [kind, owner_field])
			continue
		assert_true(_holds(held, owner.call(&"save_writer")),
				"kind %s is collected but the writer of %s is not in Save and load's array" % [kind, owner_field])
	assert_eq(_faults(services), [] as Array[String])


func test_every_field_that_saves_or_registers_is_named() -> void:
	var services: Services = _boot().services()
	await frames(2)

	var owners: Array[StringName] = []
	for kind: StringName in _KINDS:
		owners.append(_KINDS[kind][0])
	for field: StringName in _object_fields(services):
		var value: Object = services.get(field)
		if value == null:
			continue
		if value.has_method(&"save_writer"):
			assert_true(BootStages.COLLECT_ORDER.has(field),
					"%s has save_writer() but is not on COLLECT_ORDER" % field)
		if value.has_method(&"register_fields"):
			assert_true(owners.has(field), "%s has register_fields() but owns no kind on the kind map"
					% field)


func test_each_empty_slot_has_no_writer_and_the_rest_are_heroes_alone() -> void:
	var services: Services = _boot().services()
	await frames(2)

	for field: StringName in _EMPTY_SLOTS:
		assert_true(_COLLECT_ORDER.has(field), "empty slot %s is not on the collect order" % field)
		var value: Object = services.get(field)
		assert_true(value == null or not value.has_method(&"save_writer"),
				"%s has a writer now: take it off the empty slots (%s)" % [field, _EMPTY_SLOTS[field]])
	var filled: Array[StringName] = []
	for field: StringName in _COLLECT_ORDER:
		if not _EMPTY_SLOTS.has(field):
			filled.append(field)
	assert_eq(filled, [&"heroes"] as Array[StringName])
	for field: StringName in filled:
		var value: Object = services.get(field)
		assert_true(value != null and value.has_method(&"save_writer"),
				"%s is not an empty slot but has no writer" % field)
