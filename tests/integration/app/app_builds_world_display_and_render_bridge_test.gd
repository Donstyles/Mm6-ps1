## Boot story 020: App makes World structure's `LoadedPlace` ledger at stage 7, puts `WorldDisplay`
## in its tree at stage 9 (after `InputReader`, before Sound, the bridge and `InterfaceLayer`), makes
## the `RenderBridge` at stage 10 (b) over its handed pieces (the keeper as `PartyViewSource`, the
## ledger's render view, the display's viewport and picture, `NO_FX_LIGHTS`), adds it at (f) and
## runs its `present` last in `f6_present` (ADR-0005 Decision 9; ADR-0004 Decision 2; ADR-0002 Key
## Interfaces and Decision 8; ADR-0011 Decision 1). Booted headless in the run's throwaway `user://`
## on the shipped data. AC-1 to AC-4 and the two-Boot half of AC-5; the closing half is
## `app_clean_end_test.gd`, AC-6 is `world_display_shot.gd`.
extends "res://tests/support/test_case.gd"

const _DATA_ROOT: String = "res://assets/data"
const _RESIZED: Vector2i = Vector2i(1440, 1080)
const _RESIZED_PICTURE: Vector2i = Vector2i(720, 540)
const _FRAME_TIME: float = 1.0 / 60.0
const _BRIDGE_PRESENT: String = "RenderBridge.present"
## A bus prefix of this suite's own for the stage-by-stage case, so no game bus is touched.
const _BUS_PREFIX: StringName = &"t20_"

var _apps: Array[App] = []
var _saved_size: Vector2i = Vector2i.ZERO
var _saved_min: Vector2i = Vector2i.ZERO
var _staged: Services = null


func before_each() -> void:
	var window: Window = scene_root.get_window()
	_saved_size = window.size
	_saved_min = window.min_size


func after_each() -> void:
	for app: App in _apps:
		if is_instance_valid(app):
			app.teardown_modules()
	_apps.clear()
	if _staged != null:
		for index: int in range(_staged.built.size() - 1, -1, -1):
			var module: Object = _staged.built[index]
			if module != null and is_instance_valid(module) and module.has_method(&"teardown"):
				module.call(&"teardown")
		_staged = null
	if scene_root != null and scene_root.is_inside_tree():
		var window: Window = scene_root.get_window()
		window.min_size = _saved_min
		window.size = _saved_size
		scene_root.get_tree().auto_accept_quit = true


# The shipped data and text in memory.
func _memory() -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	return memory


func _boot(prefilled: Services = null) -> App:
	var services: Services = prefilled if prefilled != null else Services.new()
	services.log_sink = RecordingLogSink.new()
	services.data_source = _memory()
	var app: App = App.new()
	app.setup(services)
	scene_root.add_child(app)
	_apps.append(app)
	return app


func _sink(services: Services) -> RecordingLogSink:
	return services.log_sink as RecordingLogSink


func _fault_lines(sink: RecordingLogSink) -> Array[String]:
	var out: Array[String] = []
	for entry: Array in sink.entries:
		if entry[0] == Log.Level.FAULT:
			out.append(entry[2] as String)
	return out


func _faults_with(sink: RecordingLogSink, words: String) -> int:
	var count: int = 0
	for line: String in _fault_lines(sink):
		if line.contains(words):
			count += 1
	return count


func _child_index(app: App, child_name: StringName) -> int:
	var child: Node = app.get_node_or_null(NodePath(String(child_name)))
	return -1 if child == null else child.get_index()


# Services through stage 2 on the shipped data, loaded with `schemas`, and the Deferrer.
func _services_through_stage_2(sink: RecordingLogSink, schemas: Array[Schema]) -> Services:
	var services: Services = Services.new()
	services.log_sink = sink
	services.logger = Log.new(sink)
	services.clock_view = ClockView.new()
	services.clock_writer = ClockWriter.new(services.clock_view)
	services.chance = ChanceStreams.new(services.logger)
	services.data_source = ResDataSource.new()
	services.data = DataCatalog.new(services.data_source, services.logger, false)
	services.data.load_all(BootStages.DATA_ROOT, schemas)
	var core: CoreKnobs = services.data.knobs(&"core_knobs") as CoreKnobs
	services.deferrer = Deferrer.new(core.deferred_calls_max, services.logger)
	return services


func _schemas_without(kind: Script) -> Array[Schema]:
	var out: Array[Schema] = []
	for schema: Schema in BootStages.shipped_schemas():
		if schema.get_script() != kind:
			out.append(schema)
	return out


# ---- AC-1: stage 7's ledger and stage 9's display ---------------------------------------------

func test_boot_makes_the_ledger_once_at_stage_7_and_keeps_it_out_of_built() -> void:
	var services: Services = _boot().services()

	assert_true(services.loaded_place is LoadedPlace, "stage 7 made the ledger")
	assert_false(services.built.has(services.loaded_place), "no teardown(), so not in built")
	assert_eq(_fault_lines(_sink(services)), [] as Array[String])


func test_stage_7_makes_a_ledger_also_when_the_store_was_prefilled() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = Services.new()
	services.log_sink = sink
	services.logger = Log.new(sink)
	var store: WorldState = WorldState.new(services.logger)
	services.world_state = store

	var writer: FieldWriter = BootStages.new().stage_7(services)

	assert_null(writer, "a prefilled store is kept and nothing registered")
	assert_true(services.world_state == store)
	assert_true(services.loaded_place is LoadedPlace, "the ledger line runs before the early return")
	var first: LoadedPlace = services.loaded_place
	BootStages.new().stage_7(services)
	assert_true(services.loaded_place == first, "made once, never replaced")


func test_boot_puts_the_world_display_after_input_reader_and_before_sound_bridge_and_interface() -> void:
	var app: App = _boot()
	var services: Services = app.services()
	var display: WorldDisplay = services.world_display
	var knobs: RenderKnobs = services.data.knobs(&"render_knobs") as RenderKnobs

	assert_true(display is WorldDisplay)
	if display == null:
		return
	assert_true(display.get_parent() == app, "a child of App")
	assert_eq(display.layer, WorldDisplay.LAYER)
	assert_eq(display.layer, 0)
	assert_eq(display.world_viewport().msaa_3d, WorldDisplay.msaa_mode(knobs.msaa))
	assert_not_null(display.world_viewport().find_world_3d(), "the viewport finds a World3D in the tree")
	var at: int = display.get_index()
	assert_true(services.input_reader.get_parent() == app and services.input_reader.get_index() < at,
			"after InputReader")
	assert_true(at < services.sound.get_index(), "before Sound")
	assert_true(at < services.render_bridge.get_index(), "before the bridge")
	assert_true(at < _child_index(app, &"InterfaceLayer"), "before InterfaceLayer")
	assert_false(services.built.has(display), "no teardown(), freed with App")


func test_stage_9_with_no_parent_builds_no_display_and_logs_nothing_for_it() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _services_through_stage_2(sink, BootStages.shipped_schemas())
	var before: int = sink.fault_count()

	BootStages.new().stage_9(services)

	assert_null(services.world_display)
	assert_true(services.instance_slots is InstanceSlots, "the rest of stage 9 still runs")
	assert_eq(sink.fault_count(), before)


func test_stage_9_with_a_parent_and_no_render_knobs_builds_no_display_nor_slots_and_one_fault() -> void:
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _services_through_stage_2(sink, _schemas_without(RenderSchema))
	var before: int = sink.fault_count()

	BootStages.new().stage_9(services, scene_root)

	assert_null(services.world_display)
	assert_null(services.instance_slots)
	assert_eq(scene_root.get_child_count(), 0, "nothing added under the parent")
	assert_eq(_faults_with(sink, "render knobs record is missing"), 1, "one fault names the record")
	assert_eq(sink.fault_count() - before, 2,
			"the catalog's own 'no such knobs file' and stage 9's one fault, nothing more")


# ---- AC-2: stage 10 (b) and (f) ---------------------------------------------------------------

func test_the_bridge_is_handed_its_pieces_and_set_up_once_before_it_entered_the_tree() -> void:
	var app: App = _boot()
	var services: Services = app.services()
	var bridge: RenderBridge = services.render_bridge

	assert_true(bridge is RenderBridge)
	if bridge == null:
		return
	assert_true(bridge.get(&"_set_up"), "set up")
	assert_true(bridge.get(&"_knobs") == services.data.knobs(&"render_knobs"), "the render knobs")
	assert_true(is_same(bridge.get(&"_view"), services.movement.view_keeper()), "the keeper as PartyViewSource")
	assert_true(bridge.get(&"_view_knobs") == services.data.knobs(MovementSchema.VIEW_FILE_ID), "the view knobs")
	assert_true(is_same(bridge.get(&"_place"), services.loaded_place.render_view()), "the ledger's render view")
	assert_true(bridge.get(&"_world_viewport") == services.world_display.world_viewport())
	assert_true(bridge.get(&"_world_picture") == services.world_display.world_picture())
	assert_true(bridge.get(&"_logger") == services.logger, "App's logger")
	assert_true(bridge.get(&"_window") is App.RootWindowSize, "made with App's RootWindowSize")
	assert_eq(bridge.light_pool().look_max(), BootStages.NO_FX_LIGHTS)
	assert_eq(BootStages.NO_FX_LIGHTS, 0)
	# A second setup is one fault, so no fault at all proves one setup; App's source sets it up
	# before (f) adds it (ADR-0005 D2).
	var source: String = FileAccess.get_file_as_string("res://src/app/boot_stages.gd")
	var set_up_at: int = source.find("bridge.setup(")
	var added_at: int = source.find("parent.add_child(services.render_bridge)")
	assert_true(set_up_at >= 0 and added_at > set_up_at, "setup before add_child in the source")
	assert_eq(_fault_lines(_sink(services)), [] as Array[String])


func test_stage_10_b_hands_one_culler_to_the_bridge_far_switch_and_light_pool_over_the_part_mover() -> void:
	# Arrange and Act
	var app: App = _boot()
	var services: Services = app.services()
	var bridge: RenderBridge = services.render_bridge
	# Assert
	assert_true(bridge is RenderBridge)
	if bridge == null:
		return
	var culler: PieceCuller = bridge.piece_culler()
	assert_true(culler is PieceCuller, "the bridge steps a culler")
	if culler == null:
		return
	assert_true(is_same(bridge.get(&"_far_row"), culler), "the far switch's row source")
	assert_true(is_same(bridge.light_pool().get(&"_drawn"), culler), "the light pool's drawn pieces")
	assert_true(is_same(culler.get(&"_pieces"), services.loaded_place.piece_view()), "the ledger's piece view")
	assert_true(is_same(culler.get(&"_place"), services.loaded_place.render_view()), "the ledger's render view")
	var centres: Variant = culler.get(&"_centres")
	assert_true(centres is PartMoverCentres, "its PartCentres: %s" % [centres])
	if centres is PartMoverCentres:
		var count: Callable = (centres as PartMoverCentres).get(&"_move_count")
		var mover: PartMover = app.get(&"_part_mover")
		assert_not_null(mover, "stage 9 took the mover")
		assert_true(is_same(count.get_object(), mover), "over App's one PartMover")
		assert_true(is_same((centres as PartMoverCentres).get(&"_place"), services.loaded_place.render_view()))
	assert_eq(_fault_lines(_sink(services)), [] as Array[String])


func test_the_bridge_sits_after_sound_and_before_interface_and_after_save_and_load_in_built() -> void:
	var app: App = _boot()
	var services: Services = app.services()
	var bridge: RenderBridge = services.render_bridge
	if bridge == null:
		fail("no bridge built")
		return

	assert_true(bridge.get_parent() == app)
	assert_true(services.sound.get_index() < bridge.get_index(), "after Sound")
	assert_true(bridge.get_index() < _child_index(app, &"InterfaceLayer"), "before InterfaceLayer")
	var at: int = services.built.find(bridge)
	assert_eq(at, services.built.find(services.save_and_load) + 1, "straight after save_and_load")
	assert_true(services.built[at + 1] == services.world, "then World structure, stage 10 (e) (world story 013)")
	assert_true(services.built[at + 2] is VoiceBusPool, "before Sound's pieces")
	assert_eq(services.built.count(bridge), 1)


func test_the_lights_sit_under_the_viewport_sized_by_the_formula_with_nothing_stood_in() -> void:
	var app: App = _boot()
	var services: Services = app.services()
	var bridge: RenderBridge = services.render_bridge
	if bridge == null:
		fail("no bridge built")
		return
	var knobs: RenderKnobs = services.data.knobs(&"render_knobs") as RenderKnobs
	var viewport: SubViewport = services.world_display.world_viewport()

	assert_true(bridge.light_pool().lights_node().get_parent() == viewport)
	assert_eq(viewport.size, RenderBridge.world_picture_size(app.get_window().size, knobs.world_lines))
	assert_eq(BootStages.NOT_YET_BUILT.size(), 3)
	assert_eq(app.stand_ins_handed(), [] as Array[StringName],
			"nothing is stood in for the bridge (nor, since world queries story 014, the world query)")
	assert_eq(_fault_lines(_sink(services)), [] as Array[String])


func test_without_movement_stage_10_b_builds_no_bridge_with_one_fault_and_stage_12_adds_no_step() -> void:
	# The view knobs record is required, so dropping it stops Boot at stage 2: the stages are run
	# one by one with every schema but Movement's, which leaves the view knobs and Movement missing.
	var sink: RecordingLogSink = RecordingLogSink.new()
	var services: Services = _services_through_stage_2(sink, _schemas_without(MovementSchema))
	_staged = services
	var stages: BootStages = BootStages.new()
	stages.stage_3(services, ValidationReport.new())
	stages.stage_4(services)
	stages.stage_5(services)
	stages.stage_6(services, scene_root, App.make_bindings_source)
	stages.stage_7(services)
	stages.stage_9(services, scene_root)
	var before: int = sink.fault_count()

	stages.stage_10(services, scene_root, FixedWindowSize.new(Vector2i(1280, 720)), _BUS_PREFIX)
	stages.stage_12(services, func(_clocks: ClockView) -> void: pass)

	assert_not_null(services.world_display, "the display does not wait on Movement")
	assert_null(services.movement)
	assert_null(services.render_bridge)
	assert_eq(_faults_with(sink, "stage 10 (b)"), 1, "\n".join(_fault_lines(sink)))
	assert_true(_faults_with(sink, "Movement") >= 1, "the fault names the missing piece")
	assert_false(services.frame_loop.step_labels().has(_BRIDGE_PRESENT), "no bridge step")
	assert_eq(sink.fault_count() - before, 2,
			"the catalog's own 'no such knobs file' and stage 10 (b)'s one fault")
	services.frame_loop.free()


# ---- AC-3: the frame-loop step and the resize -------------------------------------------------

func test_the_bridges_present_is_the_last_f6_present_step_once_after_sound() -> void:
	var services: Services = _boot().services()
	var labels: PackedStringArray = services.frame_loop.step_labels()

	assert_eq(labels.count(_BRIDGE_PRESENT), 1, str(labels))
	var at: int = labels.find(_BRIDGE_PRESENT)
	assert_true(labels.find("Sound.present") < at, "after Sound.present")
	assert_true(at + 1 < labels.size() and labels[at + 1].ends_with("close_if_asked"),
			"straight before close_if_asked: %s" % str(labels))


func test_a_resize_sizes_the_viewport_in_that_frame_and_later_frames_leave_it() -> void:
	var app: App = _boot()
	var services: Services = app.services()
	var viewport: SubViewport = services.world_display.world_viewport()
	var window: Window = app.get_window()

	window.size = _RESIZED
	services.frame_loop.run_frames(1, _FRAME_TIME)

	assert_eq(viewport.size, _RESIZED_PICTURE, "sized in the frame that found the resize")
	assert_eq(Vector2i(services.world_display.world_picture().get_global_rect().size), _RESIZED,
			"WorldPicture covers the window")
	services.frame_loop.run_frames(3, _FRAME_TIME)
	assert_eq(viewport.size, _RESIZED_PICTURE)
	assert_eq(_fault_lines(_sink(services)), [] as Array[String])


# Period-rendering story 007: the bridge's PartyView goes under PlaceRoot at stage 10 (e), and each
# frame's last step writes its camera from the keeper's shown pose and the handed `view_fov`.
func test_each_frame_writes_the_party_views_camera_from_the_keepers_shown_pose_and_fov() -> void:
	var services: Services = _boot().services()
	var bridge: RenderBridge = services.render_bridge
	assert_not_null(bridge)
	if bridge == null:
		return
	var party_view: Node3D = bridge.party_view_node()
	var camera: Camera3D = party_view.get_child(0) as Camera3D

	services.frame_loop.run_frames(2, _FRAME_TIME)

	var keeper: PartyViewKeeper = services.movement.view_keeper()
	var shown: ViewPose = ViewPose.new()
	keeper.shown_pose(shown)
	assert_true(party_view.get_parent() == services.world, "under PlaceRoot")
	assert_true(services.world_display.world_viewport().get_camera_3d() == camera, "WorldViewport's camera")
	assert_eq(camera.transform, shown.to_transform(), "the shown pose")
	assert_eq(camera.fov, keeper.fov_deg(), "the handed view_fov")
	assert_true(keeper.fov_deg() > 0.0, "options were handed before frame one")
	assert_eq(party_view.transform, Transform3D.IDENTITY, "PartyView stays at identity")
	assert_eq(_fault_lines(_sink(services)), [] as Array[String])


# ---- AC-4: the wiring rows --------------------------------------------------------------------

func test_the_bridge_hears_only_world_structures_place_loaded_wired_last() -> void:
	# World structure story 013 wires 19: `place_loaded` to `_on_place_loaded`, the bridge's one row.
	var services: Services = _boot().services()
	var bridge: RenderBridge = services.render_bridge

	assert_false(WiringCatalogue.NOT_YET_WIRED.has([&"place_loaded", "render bridge"]),
			"wiring 19 is wired (world-structure story 013)")
	assert_true(WireCheck.wire_methods(Wiring).has(&"wire_render_bridge"))
	assert_not_null(bridge)
	if bridge == null:
		return
	var incoming: Array[Dictionary] = bridge.get_incoming_connections()
	assert_eq(incoming.size(), 1, "one signal is connected to the bridge")
	if incoming.size() == 1:
		assert_true((incoming[0]["signal"] as Signal).get_object() == services.world)
		assert_eq((incoming[0]["signal"] as Signal).get_name(), &"place_loaded")
		assert_eq((incoming[0]["callable"] as Callable).get_method(), &"_on_place_loaded")


# ---- AC-5, in process: two Boots, each torn down ----------------------------------------------

func test_teardown_lets_go_of_the_lights_and_shaders_and_a_second_boot_sets_up_with_no_fault() -> void:
	var first: App = _boot()
	var services: Services = first.services()
	var bridge: RenderBridge = services.render_bridge
	var viewport: SubViewport = services.world_display.world_viewport()
	var lights: Node3D = bridge.light_pool().lights_node()
	assert_true(RenderingServer.global_shader_parameter_get_list().has(RenderBridge.HAZE_REACH))

	first.teardown_modules()

	assert_null(bridge.light_pool())
	assert_eq(bridge.held_shaders().size(), 0)
	assert_false(is_instance_valid(lights) and lights.get_parent() == viewport, "Lights left WorldViewport")
	assert_false(RenderingServer.global_shader_parameter_get_list().has(RenderBridge.HAZE_REACH),
			"the globals were removed")
	scene_root.remove_child(first)
	first.free()
	_apps.clear()

	var second: Services = _boot().services()

	assert_true(second.render_bridge is RenderBridge)
	assert_true(second.render_bridge != bridge)
	assert_true(RenderingServer.global_shader_parameter_get_list().has(RenderBridge.HAZE_REACH),
			"added again with no engine error (an ERROR: line fails the run)")
	assert_eq(_fault_lines(_sink(second)), [] as Array[String])
