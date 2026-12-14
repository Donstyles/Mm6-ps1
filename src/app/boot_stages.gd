## One method per Boot stage (ADR-0005 Decision 9). Each line builds a field only if it is still
## null, so a test that pre-filled a field keeps it.
class_name BootStages
extends RefCounted

## Where the shipped data files live (ADR-0007 Decision 8).
const DATA_ROOT: String = "res://assets/data"
## Where the baked places live, one folder each holding `manifest.res` (ADR-0008 Decision 11).
const BAKED_ROOT: String = "res://assets/baked"
## The label of World structure's `ModeAsker` (ADR-0005 Decision 4), for its crossings (Decision 10).
const WORLD_ASKER: StringName = &"world"
## The prefix of every audio bus Sound makes (ADR-0012 Decision 2).
const SOUND_BUS_PREFIX: StringName = &"snd_"
## Four heroes, fixed for the run (ADR-0012 Decision 9).
const PARTY_SIZE: int = 4
## The `CanvasLayer` layer of the interface (ADR-0011 Decision 1).
const INTERFACE_LAYER: int = 10
## Owners absent at this milestone and the epic that builds each (ruling 2026-12-13). A stand-in
## is handed only for an owner named here, is never put in a `Services` field and is deleted by the
## story that builds its owner. `hero_actions` has no stand-in yet: its base `HeroPicks` is
## unbuilt, and the kit takes no such port until its story adds one.
const NOT_YET_BUILT: Dictionary[StringName, String] = {
	&"hero_actions": "hero-actions",
	&"hud": "hud",
	&"combat_presentation": "combat-presentation",
}
## The collect order of ADR-0005 Decision 6 (Game flow, Movement, Hero actions, Conditions, Creature
## behaviour, Roster, Heroes and party), as `Services` field names. `_save_writers` walks it,
## skipping a field that is null, not declared yet, or has no `save_writer()`. A saving module's
## story adds its `Services` field; it does not edit this list (boot story 021).
const COLLECT_ORDER: Array[StringName] = [&"game_flow", &"movement", &"hero_actions",
		&"conditions", &"creatures", &"roster", &"heroes"]
## Combat presentation's `fx_lights_max`, handed to the render bridge as a value while
## `combat_presentation` is on `NOT_YET_BUILT` and its knobs record does not exist (period-rendering
## story 012, ruling 9). Deleted by the story that builds Combat presentation, which hands its knob.
const NO_FX_LIGHTS: int = 0

## The owners a stand-in was handed for, set by `stage_10` (a test seam).
var stand_ins_handed: Array[StringName] = []
## Every `ModeAsker` Boot handed out, in the order handed (ADR-0005 Decision 4; a test seam for the
## whole-game Boot test, boot story 018). Each is made by `_hand_asker` and given to one holder.
var askers_handed: Array[ModeAsker] = []
## The physics behaviour check's line when it saw a difference, set by `stage_1`; "" when the engine
## behaved as measured (architecture § 6.6). App stops Boot on the failure screen when it is set.
var physics_difference: String = ""


## Stage 1: log sink (a `ConsoleLogSink` if null), logger, `app_exit` (from `make_app_exit`),
## the engine's own quit turned off, `clock_view`, `clock_writer`, `chance`, and last the physics
## behaviour check (architecture § 6.6; boot story 017), its difference kept in `physics_difference`
## and logged as a warning. The Deferrer is built at the end of stage 2.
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
	physics_difference = PhysicsBehaviourCheck.run()
	if not physics_difference.is_empty():
		services.logger.warn(&"app", "%s; boot stops" % physics_difference)


## Every schema the shipped data under `DATA_ROOT` is read with, one new each, in load order.
## Stage 2 loads with this list, and tests that load the shipped files use it too, so a module's
## new schema is added in this one place.
static func shipped_schemas() -> Array[Schema]:
	return [CoreSchema.new(), FlowSchema.new(), SettingsSchema.new(), InputSchema.new(),
			KitLookSchema.new(), SoundSchema.new(), HitsSchema.new(), CollisionSchema.new(),
			WorldSchema.new(),
			RenderSchema.new(), CreaturesSchema.new(), MovementSchema.new(), PartySchema.new()]


## Stage 2: the data source, then the catalogue loaded with every Milestone 1 module's `Schema`
## (each made with no arguments). Only when the report does not stop Boot (ruling 2026-12-13) the
## Deferrer, its cap from the core knobs record. Returns the report; the caller gives it to
## `stage_3` and stops there when `report.stops_boot()`.
func stage_2(services: Services, ship_build: bool) -> ValidationReport:
	if services.data_source == null:
		services.data_source = ResDataSource.new()
	if services.data == null:
		services.data = DataCatalog.new(services.data_source, services.logger, ship_build)
	var report: ValidationReport = services.data.load_all(DATA_ROOT, shipped_schemas())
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


## After stage 3 when `report.stops_boot()` or the physics check saw a difference (ADR-0007
## Decision 8; architecture § 6.6): the start-up failure screen, built in code with the words from
## `services.text`, `first_line` (the check's line) or else the report's first `STOP` entry, and the
## log's path, added under `parent` and kept in `services.start_up_failure`. Nothing after stage 3
## runs.
func stage_3_failure(services: Services, parent: Node, report: ValidationReport,
		first_line: String = "") -> void:
	if services.start_up_failure != null:
		return
	var first_stop: String = first_line
	for entry: ReportEntry in report.entries():
		if not first_stop.is_empty():
			break
		if entry.outcome == ValidationReport.Outcome.STOP:
			first_stop = entry.as_line()
			break
	var screen: StartUpFailureScreen = StartUpFailureScreen.new()
	screen.setup(services.text, first_stop, StartUpFailureScreen.log_path())
	parent.add_child(screen)
	services.start_up_failure = screen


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


## Stage 7 (ADR-0005 Decision 9), the store lines first (ADR-0003 Decision 12; world-state story
## 011): the one `WorldState` over App's logger, then `chance` registered before any other
## registration, `master_seed` KEPT `TYPE_INT` in [0, `ChanceStreams.MASTER_SEED_MAX`], and
## `require("game/chance", "master_seed")`. Returns the `chance` writer, which App alone holds for
## the new-game task (ADR-0005 Decision 4); a prefilled store is kept and nothing is registered
## into it (null). The store has no `teardown()`, so it is not appended to `built`. `save_file` and
## `game_flow.register_fields` follow here with their stories.
## Then World structure's lines (ADR-0008 Decisions 5, 6, 11; boot story 020; world story 013): the
## `LoadedPlace` ledger, made once whatever else is missing; then, with a data catalogue, the
## `PlaceCatalog` over the nav classes data list, `load_all(BAKED_ROOT, report)` (a refused place is a
## `REFUSED` entry); the world knobs' `launch_place` checked against it, refused or unknown being one
## `STOP` entry in `report` (App then stops Boot on the failure screen) and nothing more built; the
## world knobs' `launch_arrival` checked against that place's manifest the same way (world story
## 013c: not an arrival there is one `STOP`); then `CellStates` and `NavMaps` from the world knobs' cell figures, `NavMaps` appended to `built`. With
## no `report` (tests that call the stages one by one) the catalog's entries go nowhere and a launch
## place the catalog does not hold is one fault instead. With no data catalogue (tests) only the
## ledger is made, and nothing is logged.
##
## Example (App's `_boot`):
## [codeblock]
## _chance_writer = stages.stage_7(_services, report)
## if report.stops_boot():
##     ...   # the start-up failure screen, nothing after stage 7
## [/codeblock]
func stage_7(services: Services, report: ValidationReport = null) -> FieldWriter:
	var chance: FieldWriter = _build_store(services)
	_build_world_pieces(services, report)
	return chance


# Stage 7, the store lines (see `stage_7`).
func _build_store(services: Services) -> FieldWriter:
	if services.world_state != null:
		return null
	services.world_state = WorldState.new(services.logger)
	var chance: FieldWriter = services.world_state.register(&"chance", "master_seed",
			StateClass.KEPT, TYPE_INT, [0, ChanceStreams.MASTER_SEED_MAX])
	services.world_state.require("game/chance", "master_seed")
	return chance


# Stage 7, World structure's lines (see `stage_7`). Each field is built only if it is null.
func _build_world_pieces(services: Services, report: ValidationReport) -> void:
	if services.loaded_place == null:
		services.loaded_place = LoadedPlace.new()
	if services.data == null:
		return
	var tuning: WorldTuning = services.data.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning
	if tuning == null:
		services.logger.fault(&"app", "stage 7: the world knobs record is missing, so no place catalog, cells or nav maps are built")
		return
	var classes: Array[NavClass] = []
	classes.assign(services.data.records(CollisionSchema.NAV_CLASSES))
	if services.place_catalog == null:
		services.place_catalog = PlaceCatalog.new(classes, services.logger)
		services.place_catalog.load_all(BAKED_ROOT,
				report if report != null else ValidationReport.new())
	if not _launch_place_held(services, tuning.launch_place, report):
		return
	if not _launch_arrival_held(services, tuning, report):
		return
	if services.cells == null:
		services.cells = CellStates.new(tuning.cell_size, classes.size())
	if services.nav_maps == null:
		services.nav_maps = NavMaps.new(classes, tuning.nav_cell_size, tuning.nav_cell_height)
		_append_built(services, [services.nav_maps])


# ADR-0008 Decision 11: a refused launch place is a `STOP`, and so is one the catalog never saw
# (world story 013). True when the catalog holds `launch_place`; else one `STOP` entry naming it in
# `report`, or one fault with no report, and false.
func _launch_place_held(services: Services, launch_place: StringName, report: ValidationReport) -> bool:
	if services.place_catalog.has_place(launch_place):
		return true
	var found: String = "'%s', %s" % [launch_place,
			"refused (see its REFUSED entry)" if services.place_catalog.is_refused(launch_place)
			else "not in %s" % BAKED_ROOT]
	var file: String = "%s/world/%s.json" % [DATA_ROOT, WorldSchema.KNOBS_FILE_ID]
	if report == null:
		services.logger.fault(&"app", "stage 7: the launch place %s" % found)
		return false
	report.add_entry(ValidationReport.Outcome.STOP, file, "launch_place",
			"a place the place catalog holds", found, "Boot stops: the launch place cannot be loaded")
	return false


# World story 013c: the launch arrival is an arrival placement of the launch place's manifest, or
# Boot stops as for an unknown launch place (ADR-0008 Decision 4: never the origin). True when held;
# else one `STOP` entry naming it in `report`, or one fault with no report, and false.
func _launch_arrival_held(services: Services, tuning: WorldTuning, report: ValidationReport) -> bool:
	var manifest: PlaceManifest = services.place_catalog.manifest_of(tuning.launch_place)
	if manifest != null:
		for placement: PlacementInfo in manifest.placements:
			if placement != null and placement.arrival and placement.id == tuning.launch_arrival:
				return true
	var found: String = "'%s', not an arrival of '%s'" % [tuning.launch_arrival, tuning.launch_place]
	if report == null:
		services.logger.fault(&"app", "stage 7: the launch arrival %s" % found)
		return false
	var file: String = "%s/world/%s.json" % [DATA_ROOT, WorldSchema.KNOBS_FILE_ID]
	report.add_entry(ValidationReport.Outcome.STOP, file, "launch_arrival",
			"an arrival placement of the launch place's manifest", found,
			"Boot stops: the party cannot be placed at the launch")
	return false


## Stage 8 (ADR-0005 Decision 9; ADR-0018 Key Interfaces; heroes-and-party story 021): Heroes and
## party over its sealed callings, first party and knobs, the Deferrer and App's logger; its stat
## catalogue opens here and stage 9 fills and closes it. Built only if the field is null. A missing
## knobs record is one fault and nothing is built (a refused first party or callings file stopped
## Boot at stage 2, so this stage never runs then). Appended to `built` after the nav maps and
## before Movement (story 022's lead ruling 1).
func stage_8(services: Services) -> void:
	if services.heroes != null or services.data == null:
		return
	var tuning: PartyTuning = services.data.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning
	if tuning == null:
		services.logger.fault(&"app", "stage 8: the party knobs record is missing, so Heroes and party is not built")
		return
	var callings: Array[CallingDef] = []
	callings.assign(services.data.records(PartySchema.CALLINGS_FILE_ID))
	var first_party: Array[FirstHeroDef] = []
	first_party.assign(services.data.records(PartySchema.FIRST_PARTY_FILE_ID))
	services.heroes = HeroesAndParty.new(callings, first_party, tuning, services.deferrer,
			services.logger)
	_append_built(services, [services.heroes])


## The id of every `<slug>_stats` table the shipped schemas declare, Heroes and party's own first
## (a `per_edge` base reads an attribute already registered; ADR-0018 Key Interfaces), the rest in
## `shipped_schemas()` order. Stage 9 registers each once.
static func stats_file_ids() -> Array[StringName]:
	var ids: Array[StringName] = [PartySchema.STATS_FILE_ID]
	for schema: Schema in shipped_schemas():
		for spec: FileSpec in schema.files:
			if spec.shape == FileSpec.Shape.TABLE and String(spec.file_id).ends_with("_stats") \
					and not ids.has(spec.file_id):
				ids.append(spec.file_id)
	return ids


## Stage 9, the parts built at this milestone, in ADR-0005 Decision 9's order: first, when `parent`
## is given (App's case), the `WorldDisplay` set up from the render knobs and added under `parent`
## after `InputReader` (stage 6) and before Sound and the `InterfaceLayer` (stage 10; boot story 020);
## then the `MoverRegistry` on the collision knobs' grid, with App's logger (ADR-0010 Decision 8 and
## its 2026-12-13 second amendment); then the `PhysicsWorldQuery` (world queries story 014); then
## `InstanceSlots` from the render knobs (ADR-0002; period-rendering story 011); then Movement. The
## render knobs are read once for the display and the slots, so a missing record is one fault. Each
## field is built only if it is null, independently of the others. With no `parent` (tests that call
## `stage_9(services)`) no display is built, so there is no `World3D` and no world query either, and
## no fault is logged for them. Returns the registry's `PartMover`, which App alone holds; a
## prefilled registry is kept and its mover left to the test (null). After the slots and before
## the play modules, every module's stat rows go into Heroes and party's catalogue, which is then
## closed (`_close_stat_catalogue`; heroes-and-party story 021). Last, after Movement, Heroes and
## party's build parts are bound and its fields registered (`_bind_heroes`; story 022), in the
## same call that closed the catalogue, so a second `stage_9` binds and registers nothing.
##
## Example (App's `_boot`):
## [codeblock]
## _part_mover = stages.stage_9(_services, self)
## [/codeblock]
func stage_9(services: Services, parent: Node = null) -> PartMover:
	var render_knobs: RenderKnobs = services.data.knobs(&"render_knobs") as RenderKnobs
	if render_knobs == null:
		services.logger.fault(&"app", "stage 9: the render knobs record is missing")
	if parent != null and render_knobs != null:
		_build_world_display(services, parent, render_knobs)
	var mover: PartMover = _build_mover_registry(services)
	_build_world_query(services)
	_build_instance_slots(services, render_knobs)
	var closed_now: bool = _close_stat_catalogue(services)
	_build_movement(services)
	if closed_now:
		_bind_heroes(services)
	return mover


# Stage 9 (ADR-0005 Decision 9; ADR-0018 Key Interfaces `register_stats`, `close_catalogue`; H&P rule
# 12): `register_stats` once per `stats_file_ids()` file, H&P's own first, then `close_catalogue()`.
# A file whose rows were all refused registers nothing and Boot goes on (a stat no row names answers
# 0.0 with one fault when read). Once only: a closed catalogue is left alone. No Heroes and party
# (stage 8 not run or faulted) is nothing to fill. True when this call closed it.
func _close_stat_catalogue(services: Services) -> bool:
	if services.heroes == null or services.heroes.is_catalogue_closed():
		return false
	for file_id: StringName in stats_file_ids():
		var rows: Array[StatDef] = []
		rows.assign(services.data.records(file_id))
		services.heroes.register_stats(rows)
	services.heroes.close_catalogue()
	return true


# Stage 9, after Movement (ADR-0005 Decisions 6 and 9; ADR-0018 Decision 9 and Validation 12;
# heroes-and-party story 022): `heroes.bind_build_parts(parts)` once, then
# `heroes.register_fields(world_state)` once. The parts go in ADR-0018 Guideline 9's order, modifier
# sources (Hits' starting kit) then Conditions then granting systems; Hits and Conditions are not
# built into App yet, so the list is empty and each of their App stories adds its `build_part()`
# here. With no store (a test that skipped stage 7) nothing is registered and nothing is logged.
func _bind_heroes(services: Services) -> void:
	var parts: Array[PartyBuildPart] = []
	services.heroes.bind_build_parts(parts)
	if services.world_state != null:
		services.heroes.register_fields(services.world_state)


# Stage 9, first (ADR-0005 Decision 9; ADR-0011 Decision 1): the world picture's layer, set up before
# `add_child`. It has no `teardown()` and is freed with App, so it is in no `built` entry.
func _build_world_display(services: Services, parent: Node, knobs: RenderKnobs) -> void:
	if services.world_display != null:
		return
	var display: WorldDisplay = WorldDisplay.new()
	display.setup(knobs)
	parent.add_child(display)
	services.world_display = display


# Stage 9: the registry and its one `PartMover` (null when prefilled or the knobs are missing).
func _build_mover_registry(services: Services) -> PartMover:
	if services.mover_registry != null:
		return null
	var knobs: CollisionKnobs = services.data.knobs(&"world_collision_knobs") as CollisionKnobs
	if knobs == null:
		services.logger.fault(&"app", "stage 9: the collision knobs record is missing")
		return null
	services.mover_registry = MoverRegistry.new(services.clock_view, knobs.registry_grid, services.logger)
	return services.mover_registry.take_part_mover()


# Stage 9, after the registry (ADR-0005 Decision 9; ADR-0010 Key Interfaces and its amendment of
# 2026-12-13; world queries story 014): the `PhysicsWorldQuery` over the `World3D` of `WorldViewport`,
# read once here (its `space` is the one World structure is handed at stage 10 (e)), the registry,
# stage 7's cell states, the ledger's `ground_view()`, the collision knobs and App's logger. Built
# only if the field is null (a test's fake is kept). With no world display there is no world to ask:
# nothing is built and nothing is logged (as the display). With no registry (its knobs missing, which
# `_build_mover_registry` has faulted already) nothing is built either. Cells or a ledger missing (a
# test that skipped stage 7) are handed as null: every cell queryable, no ground kinds. It has no
# `teardown()`, so it is in no `built` entry.
func _build_world_query(services: Services) -> void:
	if services.world_query != null or services.world_display == null \
			or services.mover_registry == null:
		return
	var knobs: CollisionKnobs = services.data.knobs(&"world_collision_knobs") as CollisionKnobs
	var kinds: GroundKinds = null if services.loaded_place == null \
			else services.loaded_place.ground_view()
	var query: PhysicsWorldQuery = PhysicsWorldQuery.new()
	query.setup(services.world_display.world_viewport().find_world_3d(), services.mover_registry,
			services.cells, kinds, knobs, services.logger)
	services.world_query = query


# Stage 9, last of the play modules (ADR-0005 Decision 9; party movement story 015; heroes-and-party
# story 021): Movement over the `WorldQuery` (stage 9's, or a test's fake), the registry and its
# `BlockReporter`, Input, Heroes and party as its `PartyStats` (`party_walk_speed` read from the
# closed catalogue), its knobs, the view knobs, the collision knobs, the ground kinds, Game flow's
# `max_world_step`, `party_walk_speed`'s row base (`MovementStatValues.base_of`, formula 7's
# `walk_speed_base`), the Deferrer and App's logger. No roster yet, so no `BarringView`; Hits, Hero
# actions and Creature behaviour are not built, so `hits.bind_actors` and their `bind_view` lines
# wait for them. Needs the registry and the world query (stage 9), Input (stage 6) and Heroes and
# party (stage 8); with no world query (no world display, as above) Movement is not built and
# nothing is logged; with no Heroes and party one fault.
func _build_movement(services: Services) -> void:
	if services.movement != null or services.mover_registry == null or services.input == null \
			or services.world_query == null:
		return
	if services.heroes == null:
		services.logger.fault(&"app", "stage 9: Heroes and party was not built, so Movement is not built")
		return
	var knobs: MovementKnobs = services.data.knobs(MovementSchema.TUNING_FILE_ID) as MovementKnobs
	var view_knobs: ViewKnobs = services.data.knobs(MovementSchema.VIEW_FILE_ID) as ViewKnobs
	var collision: CollisionKnobs = services.data.knobs(&"world_collision_knobs") as CollisionKnobs
	var flow: FlowTuning = services.data.knobs(&"flow_tuning") as FlowTuning
	if knobs == null or view_knobs == null or collision == null or flow == null:
		services.logger.fault(&"app", "stage 9: a movement, view, collision or flow knobs record is missing, so Movement is not built")
		return
	var rows: MovementStatValues = MovementStatValues.new(
			services.data.records(MovementSchema.STATS_FILE_ID), services.logger)
	services.movement = Movement.new(services.clock_view, services.input, services.heroes,
			services.world_query, services.mover_registry,
			services.mover_registry.block_reporter(), knobs, view_knobs, collision,
			services.data.records(&"world_ground_kinds"), flow.max_world_step,
			rows.base_of(MovementSchema.WALK_SPEED), services.deferrer, services.logger)
	_append_built(services, [services.movement])


# Stage 9: `InstanceSlots` on the render knobs' total and shares, with App's logger. `knobs` is
# stage 9's one read of the record; when it is missing `stage_9` has logged the fault already.
func _build_instance_slots(services: Services, knobs: RenderKnobs) -> void:
	if services.instance_slots != null or knobs == null:
		return
	services.instance_slots = InstanceSlots.new(knobs.instance_uniform_max,
			knobs.instance_slot_shares, services.logger)


## Stage 10, the parts built at this milestone, in ruling 21's order: (a) Save and load over stage
## 7's store, then (b) the render bridge set up over its handed pieces (boot story 020), then (e)
## World structure set up, registered, added under `WorldViewport` and bound to Save and load (world
## story 013; (d) has nothing built yet, and (e) needs neither Settings, Input nor Sound, so it comes
## before them as (b) does), then (c) the
## voice pool, the engine output, Sound (set up, then added under `parent`), then (f) the bridge added
## under `parent` and the kit under its `InterfaceLayer`, then last the `OptionsHandout` and
## `hand_all()`. Connects nothing (stage 11 does). (a) needs only stage 7's store and (b) only its
## own pieces; the rest needs stages 2 to 6, and with Settings, Input or Game flow missing none of it
## is built. `window` is App's `WindowSize` adapter, read by the bridge and the kit alike;
## `bus_prefix` is the game's `SOUND_BUS_PREFIX`, a test's own otherwise. `part_mover` is stage 9's
## `PartMover`, read by (b)'s `PieceCuller` through a `PartMoverCentres` (place pipeline story 022);
## null hands the culler none, and every part stays at its rest centre's piece.
func stage_10(services: Services, parent: Node, window: WindowSize,
		bus_prefix: StringName = SOUND_BUS_PREFIX, part_mover: PartMover = null) -> void:
	_build_save_and_load(services)
	_build_render_bridge(services, window, part_mover)
	_build_world(services)
	if services.settings == null or services.input == null or services.game_flow == null \
			or services.sound != null:
		# Nothing more is built, so nothing would sit between Sound and the bridge: (f) adds it now,
		# so a set-up bridge is never left outside the tree (it is a Node, freed with App).
		_add_render_bridge(services, parent)
		return
	_build_sound(services, parent, bus_prefix)
	if services.movement != null and services.sound != null:
		services.movement.bind_sound(services.sound.requests())
	_add_render_bridge(services, parent)
	_build_kit(services, parent, window)
	_build_title(services)
	_build_loading(services)
	if services.sound == null or services.kit == null:
		return
	# Hud and feedback slots stay empty until their owners are built (`NOT_YET_BUILT`).
	var movement_set: Callable = Callable() if services.movement == null else services.movement.set_options
	services.options_handout = OptionsHandout.new(services.settings, services.input.set_options,
			services.kit.set_options, Callable(), services.sound.set_options, Callable(),
			services.game_flow.set_pause_on_focus_loss, movement_set, services.logger)
	services.options_handout.movement_from_options = ViewOptions.from_options
	_append_built(services, [services.options_handout])
	services.options_handout.hand_all()


## End of stage 10 (title story 003 ruling 4): `Text.check_keys` on each built screen owner's
## `text_keys()`, into Boot's `report` (a WARNING per key English has no words for; none stops
## Boot). The title's owner, then the Loading sheet's (interface kit story 044).
func stage_10_check_keys(services: Services, report: ValidationReport) -> void:
	if services.text == null or report == null:
		return
	if services.title_owner != null:
		services.text.check_keys(services.title_owner.text_keys(), report)
	if services.loading_owner != null:
		services.text.check_keys(services.loading_owner.text_keys(), report)


# Stage 10 (a): Save and load over the store and the writers in the fixed order (ADR-0005
# Decision 6; save-and-load story 001), appended to `built`. Built only if the field is null; with
# no store (stage 7 not run) one fault and nothing is built.
func _build_save_and_load(services: Services) -> void:
	if services.save_and_load != null:
		return
	if services.world_state == null:
		services.logger.fault(&"app", "stage 10: the store was not built, so Save and load is not")
		return
	services.save_and_load = SaveAndLoad.new(services.world_state, _save_writers(services),
			services.logger)
	_append_built(services, [services.save_and_load])


# Stage 10 (a): each saving module's `save_writer()` in `COLLECT_ORDER`, each owner read with
# `services.get(name)` (a name `Services` does not declare yet reads null with no error), skipping
# a null field and a module with no `save_writer()`.
func _save_writers(services: Services) -> Array[SaveWriter]:
	var writers: Array[SaveWriter] = []
	for field: StringName in COLLECT_ORDER:
		var owner: Object = services.get(field)
		if owner != null and owner.has_method(&"save_writer"):
			writers.append(owner.call(&"save_writer") as SaveWriter)
	return writers


# Stage 10 (b) (ADR-0005 Decision 9; ADR-0002 Key Interfaces and its 2026-12-14 amendment): the
# bridge over the render knobs, the keeper as `PartyViewSource`, the view knobs, the ledger's render
# view, the display's viewport and picture, `NO_FX_LIGHTS` and App's logger, made with App's
# `WindowSize` so it finds a resize the way the kit does; set up here, added at (f). It is handed a
# `PieceCuller` over the ledger's piece view and render view, as its culler, its far row source and
# its light pool's drawn pieces, with stage 9's `PartMover` (when handed) as its `PartCentres`
# through a `PartMoverCentres` (place pipeline story 022, lead ruling 5). Built only once
# and only with every piece; a missing piece is one fault naming it. With no world display (stage 9
# run with no parent, as the tests that call the stages one by one do, or its render knobs missing,
# which stage 9 has faulted already) there is no picture to draw into: nothing is built and nothing
# more is logged.
func _build_render_bridge(services: Services, window: WindowSize, part_mover: PartMover) -> void:
	if services.render_bridge != null or services.world_display == null:
		return
	var knobs: RenderKnobs = services.data.knobs(&"render_knobs") as RenderKnobs
	var view_knobs: ViewKnobs = services.data.knobs(MovementSchema.VIEW_FILE_ID) as ViewKnobs
	var missing: PackedStringArray = PackedStringArray()
	if knobs == null:
		missing.append("the render knobs")
	if view_knobs == null:
		missing.append("the view knobs")
	if services.movement == null:
		missing.append("Movement")
	if services.loaded_place == null:
		missing.append("the LoadedPlace ledger")
	if not missing.is_empty():
		services.logger.fault(&"app", "stage 10 (b): %s missing, so the render bridge is not built"
				% ", ".join(missing))
		return
	var keeper: PartyViewSource = services.movement.view_keeper()
	var bridge: RenderBridge = RenderBridge.new(null, window)
	bridge.setup(knobs, keeper, view_knobs, services.loaded_place.render_view(),
			services.world_display.world_viewport(), services.world_display.world_picture(),
			NO_FX_LIGHTS, services.logger)
	# Place pipeline story 022 (lead ruling 2): the ledger's pieces and render view, as one
	# `PieceCuller` the bridge steps in `present`, its far switch and its light pool both ask.
	var culler: PieceCuller = PieceCuller.new(services.loaded_place.piece_view(),
			services.loaded_place.render_view())
	if part_mover != null:
		culler.hand_part_centres(PartMoverCentres.new(part_mover, services.loaded_place.render_view()))
	bridge.hand_piece_culler(culler)
	bridge.hand_far_row_source(culler)
	if bridge.light_pool() != null:
		bridge.light_pool().hand_drawn_pieces(culler)
	services.render_bridge = bridge
	_append_built(services, [bridge])


# Stage 10 (e) (ADR-0005 Decision 9; ADR-0008 Key Interfaces `setup`; world stories 013 and 014's
# lead ruling): World structure over stage 7's catalog, cells, nav maps and ledger, the threaded file
# source, the world space of `WorldViewport`, the registry's `registrar()`, the store and Save and
# load (its collect step), Game flow, its own `ModeAsker`, the Deferrer, the world knobs, App's
# logger and the bridge's `make_sun`; then `register_fields(world_state)` before `add_child` under
# `WorldViewport`; then `bind_places(world.place_tasks())`. The bridge's `PartyView` (period-rendering
# story 007; ADR-0017 Guideline 6 (e)) is handed as the party view, so its camera enters the tree here
# under `PlaceRoot` and is `WorldViewport`'s camera; null when the bridge was not built. Figures and
# Combat presentation's `Effects` are not built yet (ADR-0014 Proposed; the combat-presentation
# epic), so `setup` is handed null for those two standing nodes. With no
# world display there is no world space: nothing is built and nothing is logged (as (b)); any other
# missing piece is one fault naming every missing one. Appended to `built` after the bridge.
func _build_world(services: Services) -> void:
	if services.world != null or services.world_display == null:
		return
	var tuning: WorldTuning = null
	if services.data != null:
		tuning = services.data.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning
	var missing: PackedStringArray = PackedStringArray()
	if tuning == null:
		missing.append("the world knobs")
	for piece: Array in [[services.place_catalog, "the place catalog"], [services.cells, "the cell states"],
			[services.nav_maps, "the nav maps"], [services.loaded_place, "the LoadedPlace ledger"],
			[services.mover_registry, "the mover registry"]]:
		if piece[0] == null:
			missing.append(piece[1])
	if not missing.is_empty():
		services.logger.fault(&"app", "stage 10 (e): %s missing, so World structure is not built"
				% ", ".join(missing))
		return
	var viewport: SubViewport = services.world_display.world_viewport()
	var sun_maker: Callable = Callable() if services.render_bridge == null else services.render_bridge.make_sun
	var party_view: Node3D = null if services.render_bridge == null else services.render_bridge.party_view_node()
	var world: WorldStructure = WorldStructure.new()
	world.setup(services.place_catalog, ThreadedPlaceFiles.new(), viewport.find_world_3d().space,
			services.nav_maps, services.cells, services.loaded_place,
			services.mover_registry.registrar(), services.world_state, services.save_and_load,
			services.game_flow, _hand_asker(WORLD_ASKER), services.deferrer, tuning, null, party_view, null,
			services.logger, sun_maker)
	if services.world_state != null:
		world.register_fields(services.world_state)
	viewport.add_child(world)
	services.world = world
	_append_built(services, [world])
	if services.save_and_load != null:
		services.save_and_load.bind_places(world.place_tasks())


# Stage 10 (f), first: the bridge enters the tree after Sound and before the kit's `InterfaceLayer`
# (ADR-0005 Decision 9); it was set up at (b), before this `add_child` (Decision 2). Once only.
func _add_render_bridge(services: Services, parent: Node) -> void:
	if services.render_bridge != null and services.render_bridge.get_parent() == null:
		parent.add_child(services.render_bridge)


# Stage 10 (c): the pool, the output, the take loader, the listener over the keeper, then `sound`.
func _build_sound(services: Services, parent: Node, bus_prefix: StringName) -> void:
	var knobs: SoundTuning = services.data.knobs(&"sound_knobs") as SoundTuning
	if knobs == null:
		services.logger.fault(&"app", "stage 10: the sound knobs record is missing")
		return
	var defs: Array[SoundDef] = []
	defs.assign(services.data.records(&"sound_defs"))
	var profiles: Array[SoundProfile] = []
	profiles.assign(services.data.records(&"sound_profiles"))
	var rooms: Array[SoundRoom] = []
	rooms.assign(services.data.records(&"sound_rooms"))
	var voices: int = knobs.max_voices + knobs.fade_spare_voices + knobs.interface_voices + knobs.music_voices
	var pool: VoiceBusPool = VoiceBusPool.new(bus_prefix, voices, knobs.output_ceiling,
			knobs.limiter_release, services.logger)
	var output: EngineVoiceOutput = EngineVoiceOutput.new(pool, services.logger)
	# Stage 9's `PhysicsWorldQuery` (world queries story 014), or a test's fake; null (no world
	# display) is no walls to Sound.
	var query: WorldQuery = services.world_query
	# ADR-0012 Decision 14: the listener reads the keeper's shown pose; the still stand-in only
	# while Movement is not built.
	var listener: ListenerView = StillListener.new() if services.movement == null \
			else PartyListener.new(services.movement.view_keeper())
	var takes: ChanceSource = services.chance.presentation_stream(&"sound.takes", knobs.takes_seed)
	var sound: Sound = Sound.new()
	sound.setup(services.clock_view, defs, profiles, rooms, knobs, PARTY_SIZE, output,
			ResTakeLoader.new(), listener, query, takes, services.logger)
	parent.add_child(sound)
	services.sound = sound
	_append_built(services, [pool, output, sound])


# Stage 10 (f): the units, the parts, the kit under an `InterfaceLayer` under `parent`.
func _build_kit(services: Services, parent: Node, window: WindowSize) -> void:
	var knobs: KitKnobs = services.data.knobs(&"ui_knobs") as KitKnobs
	if knobs == null:
		services.logger.fault(&"app", "stage 10: the ui knobs record is missing")
		return
	var entries: Array[KitLookEntry] = []
	entries.assign(services.data.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(services.data.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(services.data.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(services.data.records(&"ui_grounds"))
	var parts: KitParts = KitParts.new()
	parts.units = UiUnits.new(knobs)
	parts.text = services.text
	parts.look = KitLook.new(entries, faces, inks, grounds, knobs.pointer_size, services.logger)
	parts.input = services.input
	parts.logger = services.logger
	var mode_ids: Array[StringName] = []
	for row: ModeRow in services.data.records(&"flow_modes"):
		mode_ids.append(row.mode_id)
	var kit: Kit = Kit.new()
	var sounds: SoundRequests = services.sound.requests() if services.sound != null else null
	kit.setup(parts, window, services.game_flow, services.input, sounds, mode_ids)
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = &"InterfaceLayer"
	layer.layer = INTERFACE_LAYER
	layer.add_child(kit)
	parent.add_child(layer)
	services.kit = kit
	_append_built(services, [kit])


# Stage 10 (f): each screen owner, its screen defined with the owner's own `ModeAsker` (ADR-0005
# Decision 4's table). Only the title at this milestone: its owner is also handed Game flow's
# `GameQuit`, `game_flow` as `ModeRequests` (rule 18's message) and the kit's `Notices` (ADR-0005
# amendment 2026-12-13), kept in `services.title_owner` and appended to `built`.
func _build_title(services: Services) -> void:
	if services.kit == null:
		return
	var owner: TitleOwner = TitleOwner.new()
	if owner.build(services.kit.parts(), services.kit.screens(), _hand_asker(&"title"),
			services.game_flow.game_quit(), services.game_flow, services.kit.notices()):
		services.title_owner = owner
		_append_built(services, [owner])


# Stage 10 (f), straight after the title's owner: Game flow's stand-in Loading sheet (interface kit
# story 044; ADR-0011 Decision 6), defined with its own `ModeAsker`, kept in
# `services.loading_owner` and appended to `built`. It is handed nothing else and wired to nothing:
# Game flow enters Loading itself. With no kit nothing is built.
func _build_loading(services: Services) -> void:
	if services.kit == null:
		return
	var owner: LoadingOwner = LoadingOwner.new()
	if owner.build(services.kit.parts(), services.kit.screens(), _hand_asker(&"loading")):
		services.loading_owner = owner
		_append_built(services, [owner])


## Stage 11: every connection in the game, one `wire_<module>` per listening module in the wiring
## order (ADR-0006 Decision 4): Game flow (with Heroes and party's `party_down`), Input, the keeper, World structure, the options handout,
## the kit, Sound (with World structure's `area_left`), and last the render bridge (wiring 19, World structure's `place_loaded`). Needs
## stages 5 and 6; with either missing nothing is wired. A listener not built is not wired.
func stage_11(services: Services) -> void:
	if services.wiring != null:
		return
	if services.game_flow == null or services.input == null:
		services.logger.fault(&"app", "stage 11: Game flow or Input was not built, nothing is wired")
		return
	var wiring: Wiring = Wiring.new()
	wiring.wire_game_flow(services.game_flow, services.input, services.deferrer, services.heroes)
	wiring.wire_input(services.input, services.game_flow)
	if services.movement != null:
		wiring.wire_party_view_keeper(services.movement.view_keeper(), services.game_flow)
	if services.world != null:
		wiring.wire_world_structure(services.world, services.game_flow)
	if services.options_handout != null:
		wiring.wire_options_handout(services.options_handout, services.settings)
	if services.kit != null:
		wiring.wire_kit(services.kit, services.game_flow, services.input)
	if services.sound != null:
		wiring.wire_sound(services.sound, services.game_flow, services.input, services.world)
	if services.render_bridge != null and services.world != null:
		wiring.wire_render_bridge(services.render_bridge, services.world)
	services.wiring = wiring


## Stage 12: the frame loop, set up with the parts it needs, then every step of a built module in
## ADR-0004 Decision 2's order, then `close_if_asked` (App's) as the last `f7_between` step. The
## caller adds the node to the tree afterwards (`add_child`). Game flow's, Movement's, Heroes and
## party's `end_frame` (`f5_end_frame`) and the presentation steps exist at present; Settings'
## are added with their owner, and Save and load's would come before `close_if_asked`. Never
## `timer`: it is null in play.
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
	if services.heroes != null:
		# ADR-0004 Decision 2 (heroes-and-party story 013): "party down" is counted once a drawn
		# frame, in `f5_end_frame`.
		loop.add_step(&"f5_end_frame", services.heroes.end_frame)
	if services.movement != null:
		# ADR-0004 Decision 2: Movement's step in `w4_bodies` after the parts' owner (not built);
		# the keeper's `step_view` last in `f4_stage`.
		loop.add_step(&"w4_bodies", services.movement.step)
		loop.add_step(&"f4_stage", services.movement.view_keeper().step_view)
	# ADR-0004 Decision 2: Input's `read_input` first in `f2_input`, then the kit's step reads it.
	loop.add_step(&"f2_input", services.input.read_input)
	if services.kit != null:
		loop.add_step(&"f2_input", services.kit.step_interface)
		loop.add_step(&"f6_present", services.kit.present)
	if services.movement != null:
		# EPIC lead ruling 3: footfalls asked from Movement's `f6_present` step, before Sound's.
		loop.add_step(&"f6_present", services.movement.present_sounds)
	if services.sound != null:
		loop.add_step(&"f6_present", services.sound.present)
	if services.render_bridge != null:
		# ADR-0004 Decision 2: the render bridge is the last presentation step, after Sound. Its
		# `present` is also the resize hearing (period-rendering story 006, lead ruling 1).
		loop.add_step(&"f6_present", services.render_bridge.present)
	loop.add_step(&"f7_between", close_if_asked)
	services.frame_loop = loop


## Stage 13: Game flow starts at Boot, the last statement of `App._ready` (ADR-0004 Decision 4,
## Launch; ADR-0008 Decision 4's combat-room launch row as far as this milestone can run it; world
## story 013): the launch tasks are first Heroes and party's `drop_task()` then `build_task(false)`
## (rule 20, ruling R69; heroes-and-party story 022: the combat room's launch makes the first party,
## and "Try again", which re-runs this list, drops it and builds it again), then
## `world.load_place_task(launch_place)`, then the `ArrivalPlacingTask` that stands the party at the
## world knobs' `launch_arrival` through Movement's `place_at` (world story 013c), then the bridge's
## `warm_up_task()`, last. A missing Heroes and party, World structure, Movement or bridge leaves its
## task out. The new-game task, Game flow's `leave_place_task` on "Try again", the creature task and
## `figures_task` join the list with their owners' stories. With a Title row Game flow leaves Boot
## for Title and keeps the list for its Loadings; without one it leaves Boot for Loading with it.
func stage_13(services: Services) -> void:
	services.game_flow.start(&"boot", launch_tasks(services), &"exploring")


## The launch Loading's tasks, in ADR-0008 Decision 4's order (see `stage_13`). A test seam.
func launch_tasks(services: Services) -> Array[LoadingTask]:
	var tasks: Array[LoadingTask] = []
	if services.heroes != null:
		tasks.append(services.heroes.drop_task())
		var build: LoadingTask = services.heroes.build_task(false)
		if build != null:
			tasks.append(build)
	var tuning: WorldTuning = null
	if services.data != null:
		tuning = services.data.knobs(WorldSchema.KNOBS_FILE_ID) as WorldTuning
	if services.world != null and tuning != null:
		tasks.append(services.world.load_place_task(tuning.launch_place))
		if services.movement != null:
			tasks.append(ArrivalPlacingTask.new(tuning.launch_arrival, services.world.arrival,
					services.movement.place_at))
	if services.render_bridge != null:
		var warm_up: LoadingTask = services.render_bridge.warm_up_task()
		if warm_up != null:
			tasks.append(warm_up)
	return tasks


# A new `ModeAsker` labelled `label`, recorded in `askers_handed`; one call per holder (ADR-0005
# Decision 4: one token each, compared with `is_same`).
func _hand_asker(label: StringName) -> ModeAsker:
	var asker: ModeAsker = ModeAsker.new(label)
	askers_handed.append(asker)
	return asker


# Appends each module that has `teardown()` and is not there yet, in the order given.
func _append_built(services: Services, modules: Array) -> void:
	for module: Object in modules:
		if module != null and module.has_method("teardown") and not services.built.has(module):
			services.built.append(module)
