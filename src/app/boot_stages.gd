## One method per Boot stage (ADR-0005 Decision 9). Each line builds a field only if it is still
## null, so a test that pre-filled a field keeps it.
class_name BootStages
extends RefCounted

## Where the shipped data files live (ADR-0007 Decision 8).
const DATA_ROOT: String = "res://assets/data"


## Stage 1: log sink (a `ConsoleLogSink` if null), logger, `app_exit` (from `make_app_exit`),
## the engine's own quit turned off, `clock_view`, `clock_writer`, `chance`. The physics
## behaviour check is story 017; the Deferrer is built at the end of stage 2.
func stage_1(services: Services, tree: SceneTree, make_app_exit: Callable) -> void:
	if services.log_sink == null:
		services.log_sink = ConsoleLogSink.new()
	if services.logger == null:
		services.logger = Log.new(services.log_sink)
	if services.app_exit == null:
		services.app_exit = make_app_exit.call(services.logger)
	tree.auto_accept_quit = false
	if services.clock_view == null:
		services.clock_view = ClockView.new()
	if services.clock_writer == null:
		services.clock_writer = ClockWriter.new(services.clock_view)
	if services.chance == null:
		services.chance = ChanceStreams.new(services.logger)
	_append_built(services, [services.log_sink, services.logger, services.app_exit,
			services.clock_view, services.clock_writer, services.chance])


## Stage 2: the data source, then the catalogue loaded with every Milestone 1 module's `Schema`
## (each made with no arguments). Only when the report does not stop Boot (ruling 2026-12-13) the
## Deferrer, its cap from the core knobs record. Returns the report; the caller gives it to
## `stage_3` and stops there when `report.stops_boot()`.
func stage_2(services: Services, ship_build: bool) -> ValidationReport:
	if services.data_source == null:
		services.data_source = ResDataSource.new()
	if services.data == null:
		services.data = DataCatalog.new(services.data_source, services.logger, ship_build)
	var schemas: Array[Schema] = [CoreSchema.new(), FlowSchema.new(), SettingsSchema.new(),
			InputSchema.new(), KitLookSchema.new(), SoundSchema.new()]
	var report: ValidationReport = services.data.load_all(DATA_ROOT, schemas)
	if report.stops_boot():
		return report
	if services.deferrer == null:
		var core: CoreKnobs = services.data.knobs(&"core_knobs") as CoreKnobs
		if core == null:
			services.logger.fault(&"app", "stage 2: the core knobs record is missing")
		else:
			services.deferrer = Deferrer.new(core.deferred_calls_max, services.logger)
	_append_built(services, [services.data, services.deferrer])
	return report


## End of stage 2 (ADR-0011 amendment B, ADR-0005 second amendment of 2026-12-13): the window's
## floor, `UiFormulas.window_floor` of `KitKnobs.min_window` and `usable` (the screen's usable
## rect). App calls it right after `stage_2` returns a report that does not stop Boot. A missing
## record is one fault (the catalogue's) and no floor.
func stage_2_window(services: Services, window: Window, usable: Rect2i) -> void:
	var record: RefCounted = services.data.knobs(&"ui_knobs")
	if record == null:
		return
	var knobs: KitKnobs = record as KitKnobs
	if knobs == null:
		services.logger.fault(&"app", "stage 2: the ui knobs record is not a KitKnobs; no floor")
		return
	window.min_size = UiFormulas.window_floor(knobs.min_window, usable)


## Stage 3: the text tables, English then the player's language (English until Settings is built).
## Words problems go to `report`; none stops Boot.
func stage_3(services: Services, report: ValidationReport) -> void:
	if services.text == null:
		services.text = Text.new(services.data_source, services.logger)
		services.text.load_language(Text.FALLBACK_LANGUAGE, report)
	_append_built(services, [services.text])


## Stage 4: Settings over the option rows, its knobs, the catalogue, the real disk (the user
## folder) and window host, the shipped migrations and Input's bindings spec, then both files are
## read. Needs `stage_2` to have let Boot go on. Nothing is written.
func stage_4(services: Services) -> void:
	if services.settings != null:
		return
	var knobs: SettingsKnobs = services.data.knobs(&"settings_knobs") as SettingsKnobs
	if knobs == null:
		services.logger.fault(&"app", "stage 4: the settings knobs record is missing")
		return
	var defs: Array[OptionDef] = []
	defs.assign(services.data.records(&"settings_options"))
	var actions: Array[ActionDef] = []
	actions.assign(services.data.records(&"input_actions"))
	var migrations: SettingsMigrations = SettingsMigrations.shipped()
	var spec: FileSpec = InputSchema.saved_bindings_spec(actions, migrations.bindings_version())
	services.settings = Settings.new(defs, knobs, services.data, UserSettingsDisk.new("user://", services.logger),
			EngineDisplayHost.new(), migrations, spec, services.logger)
	services.settings.load_files()


## Stage 5: Game flow over its sealed records, and its clock adapter unless one was pre-filled.
## Needs `stage_2` to have let Boot go on.
func stage_5(services: Services) -> void:
	if services.game_flow == null:
		var tuning: FlowTuning = services.data.knobs(&"flow_tuning") as FlowTuning
		var modes: Array[ModeRow] = []
		modes.assign(services.data.records(&"flow_modes"))
		if tuning == null:
			services.logger.fault(&"app", "stage 5: the flow tuning record is missing")
			return
		services.game_flow = GameFlow.new(modes, tuning, services.clock_writer, services.clock_view,
				services.app_exit, services.deferrer, services.logger)
	if services.clock_source == null:
		services.clock_source = services.game_flow.clock_source()
	_append_built(services, [services.game_flow])


## Stage 6: the input reader (set up, then added under `parent`), then Input over the saved rows
## and Input's options (the one owner given its options in `_init`), then Settings is bound to
## `make_source`'s adapter over Input. Needs stages 2 and 4.
func stage_6(services: Services, parent: Node, make_source: Callable) -> void:
	if services.settings == null:
		return
	if services.input_reader == null:
		services.input_reader = InputReader.new()
		services.input_reader.setup(services.logger)
		parent.add_child(services.input_reader)
	if services.input == null:
		var tuning: InputTuning = services.data.knobs(&"input_knobs") as InputTuning
		var defs: Array[ActionDef] = []
		defs.assign(services.data.records(&"input_actions"))
		if tuning == null:
			services.logger.fault(&"app", "stage 6: the input knobs record is missing")
			return
		services.input = InputSystem.new(defs, tuning, InputOptions.from_options(services.settings),
				services.settings.saved_binding_rows(), services.input_reader, EngineInputHost.new(),
				services.logger)
		services.settings.bind_bindings(make_source.call(services.input))
	_append_built(services, [services.input])


## Stage 11: every connection in the game, one `wire_<module>` per listening module in the wiring
## order (ADR-0006 Decision 4). Needs stages 5 and 6; with either missing nothing is wired.
func stage_11(services: Services) -> void:
	if services.wiring != null:
		return
	if services.game_flow == null or services.input == null:
		services.logger.fault(&"app", "stage 11: Game flow or Input was not built, nothing is wired")
		return
	var wiring: Wiring = Wiring.new()
	wiring.wire_game_flow(services.game_flow, services.input)
	services.wiring = wiring


## Stage 12: the frame loop, set up with the parts it needs, then every step of a built module in
## ADR-0004 Decision 2's order, then `close_if_asked` (App's) as the last `f7_between` step. The
## caller adds the node to the tree afterwards (`add_child`). Only Game flow's steps exist at
## present; Settings' and Input's are added with their owners, and Save and load's would come before
## `close_if_asked`. Never `timer`: it is null in play.
func stage_12(services: Services, close_if_asked: Callable) -> void:
	if services.frame_loop != null:
		return
	var loop: FrameLoop = FrameLoop.new()
	loop.setup(services.deferrer, services.clock_source, services.clock_view, services.logger,
			true, null)
	loop.add_step(&"f0_modes", services.game_flow.begin_closing_if_asked)
	loop.add_step(&"f0_modes", services.game_flow.apply_pending)
	loop.add_step(&"f0_modes", services.game_flow.step_loading)
	loop.add_step(&"f4_stage", services.game_flow.count_stage)
	loop.add_step(&"f7_between", close_if_asked)
	services.frame_loop = loop


## Stage 13: Game flow starts at Boot. The last statement of `App._ready`. No launch task is run
## here (the new-game task rests on ADR-0003), so the list is empty.
func stage_13(services: Services) -> void:
	var launch_tasks: Array[LoadingTask] = []
	services.game_flow.start(&"boot", launch_tasks, &"exploring")


# Appends each module that has `teardown()` and is not there yet, in the order given.
func _append_built(services: Services, modules: Array) -> void:
	for module: Object in modules:
		if module != null and module.has_method("teardown") and not services.built.has(module):
			services.built.append(module)
