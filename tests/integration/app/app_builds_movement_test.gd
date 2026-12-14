## Party movement story 015: App builds Movement at Boot stage 9 (last of the play modules built),
## hands its keeper to Sound through `PartyListener` in place of `StillListener` (ADR-0012 Decision
## 14), binds Sound's requests to Movement's `f6_present` step (EPIC lead ruling 3), hands Movement
## its options before frame 1 (ADR-0015 Decision 8), wires the keeper's `_on_mode_changed` (ADR-0006,
## 6a) and registers `step` in `w4_bodies`, `step_view` last in `f4_stage` and `present_sounds`
## before Sound's (ADR-0004 Decision 2). Booted headless in the run's throwaway `user://`. The render
## bridge, Hits, Hero actions, the roster and Creature behaviour are not built by App at this
## milestone, so their hand-overs are not checked here (story 015's lead ruling lines).
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _GAMEPLAY_ROOT: String = "res://src/gameplay"
const _MOVEMENT_ROOT: String = "res://src/gameplay/movement"
## Frames run after Boot so Exploring is in force (Loading's launch then the mode change).
const _SETTLE_FRAMES: int = 10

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


# Every `.gd` under `root`, recursively.
func _scripts(root: String, out: Array[String]) -> void:
	for dir_name: String in DirAccess.get_directories_at(root):
		_scripts(root.path_join(dir_name), out)
	for file_name: String in DirAccess.get_files_at(root):
		if file_name.ends_with(".gd"):
			out.append(root.path_join(file_name))


func test_services_holds_movement_built_and_its_schema_loaded_with_no_fault() -> void:
	var services: Services = _boot().services()

	assert_not_null(services.movement)
	assert_true(services.built.has(services.movement), "movement in built")
	assert_true(services.built.find(services.movement) < services.built.find(services.save_and_load),
			"stage 9 before stage 10 (a)")
	assert_not_null(services.data.knobs(MovementSchema.TUNING_FILE_ID), "Movement's schema loaded its knobs")
	assert_false(BootStages.NOT_YET_BUILT.has(&"movement"))
	assert_eq(_faults(services), 0)


func test_sound_hears_from_the_keepers_shown_pose_and_no_still_listener_is_used() -> void:
	var services: Services = _boot().services()
	var listener: Object = services.sound.get(&"_listener")
	var shown: ViewPose = ViewPose.new()
	services.movement.view_keeper().shown_pose(shown)

	assert_true(listener is PartyListener, "Sound's listener reads the keeper")
	assert_false(listener is StillListener)
	assert_true((listener as PartyListener).listener_transform().is_equal_approx(shown.to_transform()))


func test_options_are_handed_before_frame_one_so_the_view_reads_its_fov_with_no_fault() -> void:
	var services: Services = _boot().services()

	assert_false(services.options_handout.empty_slots().has(&"movement"))
	assert_eq(services.movement.view_keeper().fov_deg(),
			float(services.settings.option_whole(ViewOptions.FOV_ID)))
	assert_eq(_faults(services), 0, "no fov_deg fault")


func test_the_loop_runs_movement_in_w4_bodies_step_view_last_in_f4_stage_and_its_sounds_before_sounds() -> void:
	var services: Services = _boot().services()
	var labels: PackedStringArray = services.frame_loop.step_labels()

	var step_at: int = labels.find("Movement.step")
	var view_at: int = labels.find("PartyViewKeeper.step_view")
	var count_at: int = labels.find("GameFlow.count_stage")
	var sounds_at: int = labels.find("Movement.present_sounds")
	var sound_at: int = labels.find("Sound.present")
	assert_true(step_at >= 0 and view_at >= 0 and sounds_at >= 0 and sound_at >= 0, str(labels))
	assert_true(count_at < view_at and step_at < count_at, "w4 then f4, step_view after count_stage")
	assert_true(sounds_at < sound_at, "Movement asks before Sound's step")


func test_the_keeper_hears_mode_changed_and_teardown_leaves_no_connection() -> void:
	var app: App = _boot()
	var services: Services = app.services()
	var keeper: PartyViewKeeper = services.movement.view_keeper()

	assert_eq(services.wiring.wired_with(&"wire_party_view_keeper"), [keeper, services.game_flow])
	assert_eq(keeper.get_incoming_connections().size(), 1)
	app.teardown_modules()
	assert_eq(keeper.get_incoming_connections().size(), 0, "Movement's teardown frees its keeper's wire")
	assert_eq(services.movement.get_incoming_connections().size(), 0)


func test_a_party_placed_on_a_prefilled_floor_stands_and_the_listener_is_at_its_eyes() -> void:
	var services: Services = _boot(MovementTestPlace.flat()).services()

	assert_true(services.movement.place_at(Vector3.ZERO, 0.0))
	await frames(_SETTLE_FRAMES)

	var eye: ViewPose = ViewPose.new()
	services.movement.view_keeper().eye_pose(eye)
	var heard: Transform3D = (services.sound.get(&"_listener") as ListenerView).listener_transform()
	assert_eq(services.movement.where(), CylinderWalker.Where.ON_GROUND)
	assert_true(services.movement.feet().is_equal_approx(Vector3.ZERO), str(services.movement.feet()))
	assert_true(heard.origin.is_equal_approx(eye.origin), "heard from the eyes: %s" % heard.origin)
	assert_almost_eq(eye.origin.y, services.data.knobs(MovementSchema.VIEW_FILE_ID).get(&"eye_height"), 0.0001)
	assert_eq(_faults(services), 0)


func test_party_view_source_under_src_gameplay_appears_only_in_movement() -> void:
	var scripts: Array[String] = []
	_scripts(_GAMEPLAY_ROOT, scripts)
	var outside: Array[String] = []
	for path: String in scripts:
		if path.begins_with(_MOVEMENT_ROOT + "/"):
			continue
		if FileAccess.get_file_as_string(path).contains("PartyViewSource"):
			outside.append(path)

	assert_ge(scripts.size(), 1)
	assert_eq(outside, [] as Array[String])
