## Boot story 014 (TR-boot-013): stage 10's Sound, kit and options handout are built by the real
## Boot, set in `Services` and in `built`, `hand_all()` ran once before frame 1, the unbuilt owners
## are exactly `BootStages.NOT_YET_BUILT`, no stand-in is in a `Services` field, stage 11 wires
## Sound and the handout, and no fault is logged (ADR-0005 Decision 9; ADR-0015 Decision 8).
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
## The slot slugs of `OptionsHandout` a Callable() leaves empty, as `NOT_YET_BUILT` names them.
## `flow` is filled: the `flow.pause_on_focus_loss` row ships and Game flow's setter is its slot.
const _SLOT_OWNER: Dictionary = {&"hud": &"hud", &"feedback": &"combat_presentation",
		&"flow": &""}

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


func test_sound_kit_and_options_handout_are_set_and_built() -> void:
	var services: Services = _boot().services()

	assert_not_null(services.sound)
	assert_not_null(services.kit)
	assert_not_null(services.options_handout)
	assert_true(services.built.has(services.sound), "sound in built")
	assert_true(services.built.has(services.kit), "kit in built")
	assert_true(services.built.has(services.options_handout), "options_handout in built")
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), 0)


func test_the_pool_and_the_output_are_in_built_before_sound() -> void:
	var services: Services = _boot().services()

	var at_sound: int = services.built.find(services.sound)
	var kinds: Array[String] = []
	for index: int in at_sound:
		kinds.append(String((services.built[index] as Object).get_script().get_global_name()))
	assert_true(kinds.has("VoiceBusPool"), str(kinds))
	assert_true(kinds.has("EngineVoiceOutput"), str(kinds))
	assert_ge(kinds.find("EngineVoiceOutput"), kinds.find("VoiceBusPool"))


func test_hand_all_ran_once_before_frame_one_and_called_every_filled_slot() -> void:
	var services: Services = _boot().services()

	var handout: OptionsHandout = services.options_handout
	assert_eq(handout.hand_all_count(), 1)
	assert_eq(handout.empty_slots(), [&"hud", &"feedback"] as Array[StringName])
	assert_true(services.kit._options_handed, "the kit holds its options")
	assert_true(services.sound.options_pending(), "Sound holds its options for its first step")


func test_the_flow_slot_is_filled_and_game_flow_holds_the_shipped_default() -> void:
	var services: Services = _boot().services()

	assert_false(services.options_handout.empty_slots().has(&"flow"))
	assert_true(services.game_flow._pause_on_focus_loss, "default on")
	services.settings.set_option(&"flow.pause_on_focus_loss", false)
	services.options_handout.hand_all()
	assert_false(services.game_flow._pause_on_focus_loss, "the chosen value is handed")


func test_the_null_slots_and_stand_ins_handed_are_exactly_the_not_yet_built_owners() -> void:
	var app: App = _boot()
	var services: Services = app.services()

	var named: Array[StringName] = []
	for slot: StringName in services.options_handout.empty_slots():
		if _SLOT_OWNER[slot] != &"":
			named.append(_SLOT_OWNER[slot])
	for stand_in: StringName in app.stand_ins_handed():
		named.append(stand_in)
	named.sort()
	var listed: Array[StringName] = []
	for owner: StringName in BootStages.NOT_YET_BUILT:
		listed.append(owner)
	listed.erase(&"hero_actions")  # its base HeroPicks does not exist: nothing to hand yet
	listed.sort()
	assert_eq(named, listed)
	assert_true(BootStages.NOT_YET_BUILT.has(&"hero_actions"))
	assert_eq(BootStages.NOT_YET_BUILT.size(), 3)


func test_a_prefilled_world_query_is_kept_and_no_stand_in_is_handed_for_it() -> void:
	var mine: FakeWorldQuery = FakeWorldQuery.new()
	var app: App = _boot(mine)

	assert_false(app.stand_ins_handed().has(&"world_query"))
	assert_true(app.services().world_query == mine)


func test_no_services_field_holds_a_stand_in() -> void:
	var services: Services = _boot().services()

	for entry: Dictionary in services.get_property_list():
		var value: Variant = services.get(entry["name"])
		if value is Object and (value as Object).get_script() != null:
			var script_name: String = String((value as Object).get_script().get_global_name())
			assert_false(script_name in ["StillListener", "NoHeroPicks"], entry["name"])
	assert_true(services.world_query is PhysicsWorldQuery, "stage 9's real query (world queries story 014)")


func test_stage_eleven_wires_sound_and_the_handout() -> void:
	var services: Services = _boot().services()

	assert_eq(services.wiring.wired_with(&"wire_sound").size(), 4, "sound, modes, input and world (sound story 035)")
	assert_eq(services.wiring.wired_with(&"wire_options_handout").size(), 2)
	assert_true(services.game_flow.top_changed.is_connected(services.sound._on_top_changed))
	assert_true(services.input.focus_lost.is_connected(services.sound._on_focus_lost))
	assert_true(services.input.focus_regained.is_connected(services.sound._on_focus_regained))
	assert_true(services.settings.options_changed.get_connections().size() >= 1)


func test_sound_hears_the_title_as_the_base_mode_after_the_first_frame() -> void:
	var services: Services = _boot().services()

	services.frame_loop.run_frames(2, 1.0 / 60.0)

	assert_eq(services.sound.base_mode_recorded(), &"title")


func test_the_sound_takes_stream_is_the_seeded_presentation_stream() -> void:
	var services: Services = _boot().services()

	assert_true(services.sound.chance_source() == services.chance.presentation_stream(&"sound.takes",
			(services.data.knobs(&"sound_knobs") as SoundTuning).takes_seed))
