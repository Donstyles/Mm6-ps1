## World-state story 011 (ADR-0005 Decision 9, stage 7; Decision 4, the `chance` writer row;
## ADR-0003 Decision 12, "The master seed"): Boot builds the one `WorldState` at stage 7 and
## registers `chance` first, `master_seed` KEPT `TYPE_INT` in [0, `ChanceStreams.MASTER_SEED_MAX`]
## and required, and App alone keeps that writer for the new-game task.
##
## `Services.world_state`, `BootStages.stage_7` and `App.chance_writer_for_test` are reached
## through `get`, `has_method` and `call`: the suite was written before the lead's change to
## `src/app/` and must load, and fail by its assertions, while those members are missing.
extends "res://tests/support/test_case.gd"

const APP_SOURCE: String = "res://src/app/app.gd"
const SEED_ID: String = "game/chance"
const SEED_FIELD: String = "master_seed"


func before_each() -> void:
	# A Boot test must never touch the real user folder (ruling 2026-12-13): the runner sets both.
	var throwaway: String = OS.get_environment("TEST_USER_ROOT")
	assert_false(throwaway.is_empty(), "TEST_USER_ROOT is not set: run through tests/run.sh")
	assert_true(OS.get_user_data_dir().begins_with(throwaway),
			"user dir %s is outside the throwaway %s" % [OS.get_user_data_dir(), throwaway])
	assert_eq(DisplayServer.get_name(), "headless")


func after_each() -> void:
	if scene_root != null and scene_root.is_inside_tree():
		scene_root.get_tree().auto_accept_quit = true


# Boots App through the real stages over the shipped data, logging into `sink`; `prefilled` may
# carry fields set by the test.
func _boot(sink: RecordingLogSink, prefilled: Services = null) -> App:
	var services: Services = prefilled if prefilled != null else Services.new()
	services.log_sink = sink
	var app: App = App.new()
	app.setup(services)
	scene_root.add_child(app)
	return app


# The store in `services`, or null (and a failure) when `Services` has no `world_state` field.
func _store(services: Services) -> WorldState:
	if not "world_state" in services:
		fail("Services has no world_state field (the lead's change has not landed)")
		return null
	return services.get("world_state") as WorldState


# App's `chance` writer through the test seam, or null (and a failure) when there is no seam.
func _chance_writer(app: App) -> FieldWriter:
	if not app.has_method("chance_writer_for_test"):
		fail("App has no chance_writer_for_test (the lead's change has not landed)")
		return null
	return app.call("chance_writer_for_test") as FieldWriter


# The text of App's Boot body, `func _boot` (run by `_ready` and again by the failure screen's Try
# again, boot story 016), up to the next top-level `func`.
func _ready_body() -> String:
	var text: String = FileAccess.get_file_as_string(APP_SOURCE)
	var start: int = text.find("func _boot()")
	if start == -1:
		return ""
	var end: int = text.find("\nfunc ", start + 1)
	return text.substr(start, end - start if end != -1 else -1)


# ---- AC 1: one store, built at stage 7, kept to the end of Boot; a prefilled one is kept --------

func test_boot_builds_one_world_state_and_it_is_the_store_stage_seven_registered_into() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var app: App = _boot(sink)
	var store: WorldState = _store(app.services())
	var writer: FieldWriter = _chance_writer(app)

	assert_true(store != null, "Services.world_state is a WorldState after Boot")
	assert_true(writer != null, "stage 7 made the chance writer")
	if store != null and writer != null:
		assert_true(store.is_owned_by(&"chance", writer),
				"the store at the end of Boot is the one stage 7 registered chance into")


func test_app_calls_stage_seven_after_stage_six_and_before_stage_nine() -> void:
	var body: String = _ready_body()
	var six: int = body.find("stage_6(")
	var seven: int = body.find("stage_7(")
	var nine: int = body.find("stage_9(")

	assert_true(six != -1 and nine != -1, "App._ready calls stages 6 and 9")
	assert_true(seven != -1, "App._ready calls stage_7")
	assert_true(six < seven and seven < nine, "stage 7 runs after stage 6 and before stage 9")
	assert_eq(body.count("stage_7("), 1, "stage 7 runs once")


func test_stage_seven_builds_a_store_when_the_field_is_null() -> void:
	var stages: BootStages = BootStages.new()
	if not stages.has_method("stage_7"):
		fail("BootStages has no stage_7 (the lead's change has not landed)")
		return
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = Services.new()
	services.log_sink = sink
	services.logger = Log.new(sink)

	var writer: FieldWriter = stages.call("stage_7", services) as FieldWriter

	var store: WorldState = _store(services)
	assert_true(store != null, "stage 7 built the store")
	assert_true(writer != null, "and handed back the chance writer")
	if store != null and writer != null:
		assert_true(store.is_owned_by(&"chance", writer))
	assert_eq(sink.fault_count(), 0)


func test_a_prefilled_store_is_kept_and_no_chance_writer_is_made_for_it() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var kept: WorldState = WorldState.new(Log.new(sink))
	var prefilled: Services = Services.new()
	if not "world_state" in prefilled:
		fail("Services has no world_state field (the lead's change has not landed)")
		return
	prefilled.set("world_state", kept)

	var app: App = _boot(sink, prefilled)

	assert_true(_store(app.services()) == kept, "the prefilled store is kept")
	assert_true(_chance_writer(app) == null, "a prefilled store's registrations are the test's")
	# Stage 7 registers nothing into a prefilled store; Heroes and party's `register_fields` at stage 9
	# (heroes-and-party story 022) and World structure's at stage 10 (e) (world story 013) register
	# their own kinds `hero` and `world` into whichever store Boot holds.
	assert_eq(kept.field_table().keys(), [&"hero", &"world"], "stage 9's hero and stage 10 (e)'s world, no chance")


# ---- AC 2: `chance` is the first registration, its seed field ranged and required -------------

func test_the_booted_store_registers_chance_master_seed_first_ranged_and_required() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var app: App = _boot(sink)
	var store: WorldState = _store(app.services())
	if store == null:
		return
	var table: Dictionary = store.field_table()

	assert_false(table.is_empty(), "the table has an entry")
	if table.is_empty():
		return
	assert_eq(table.keys()[0], &"chance", "chance is the first kind registered")
	assert_eq((table[&"chance"] as Dictionary).keys(), [SEED_FIELD], "its one field")
	assert_eq(table[&"chance"][SEED_FIELD],
			{"state_class": StateClass.KEPT, "type": TYPE_INT,
			"range": [0, ChanceStreams.MASTER_SEED_MAX]})
	assert_eq(ChanceStreams.MASTER_SEED_MAX, 9007199254740991, "2^53 - 1")
	assert_eq(store.required_fields(), [[SEED_ID, SEED_FIELD]], "(game/chance, master_seed)")
	assert_eq(sink.fault_count(), 0, "Boot logged no fault")


func test_the_seed_field_takes_its_ends_and_refuses_beyond_them() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var app: App = _boot(sink)
	var store: WorldState = _store(app.services())
	var writer: FieldWriter = _chance_writer(app)
	if store == null or writer == null:
		return

	assert_true(writer.set_field(SEED_ID, &"chance", SEED_FIELD, 0))
	assert_true(writer.set_field(SEED_ID, &"chance", SEED_FIELD, ChanceStreams.MASTER_SEED_MAX))
	assert_false(writer.set_field(SEED_ID, &"chance", SEED_FIELD, -1))
	assert_false(writer.set_field(SEED_ID, &"chance", SEED_FIELD,
			ChanceStreams.MASTER_SEED_MAX + 1))
	assert_eq(store.get_field(SEED_ID, SEED_FIELD, -1), ChanceStreams.MASTER_SEED_MAX)
	assert_eq(sink.fault_count(), 2, "the two refusals, nothing more")


# ---- AC 3: the `chance` writer is App's alone ------------------------------------------------

func test_the_chance_writer_is_in_no_services_field_and_not_in_built() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var app: App = _boot(sink)
	var services: Services = app.services()
	var writer: FieldWriter = _chance_writer(app)
	if writer == null:
		return

	for property: Dictionary in services.get_property_list():
		if property["type"] != TYPE_OBJECT:
			continue
		var held: Variant = services.get(property["name"])
		assert_false(held is FieldWriter, "Services.%s holds a FieldWriter" % property["name"])
	for module: Object in services.built:
		assert_false(module is FieldWriter, "built holds a FieldWriter")
	assert_false(services.built.has(_store(services)), "the store has no teardown, so not built")


func test_app_exposes_a_field_writer_only_through_the_test_seam() -> void:
	var returning: Array[String] = []
	for method: Dictionary in (load(APP_SOURCE) as Script).get_script_method_list():
		if method["return"]["class_name"] == &"FieldWriter":
			returning.append(method["name"])

	assert_eq(returning, ["chance_writer_for_test"] as Array[String])
