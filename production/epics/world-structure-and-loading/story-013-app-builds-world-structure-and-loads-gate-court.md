# Story 013: App builds World structure at Boot, the launch Loading builds `gate_court` behind the Loading screen with the warm-up last, Exploring shows the place, and the lead wires `place_loaded` to the render bridge (wiring 19)

> **Epic**: World structure and area loading
> **Status**: Complete
> **Layer**: Core (`src/world/`, with `src/app/` lines by the lead)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The epic's aim in one run of the game: the baked `gate_court` loads behind Loading, is swapped in under `PlaceRoot`, announces its signals, and the world picture shows it. ADR-0005 Decision 9: stage 7 builds World structure's `PlaceCatalog` (`load_all` over `assets/baked/`, after the data), `CellStates`, `NavMaps` and the `LoadedPlace` ledger (made once, refilled in place); stage 10 (e) `world.setup(...)` with the figures, party view and effects nodes, then `add_child(world)` under `WorldViewport`; stage 11 wires World structure's rows and, as wiring 19, `WorldStructure.place_loaded` to `render_bridge._on_place_loaded` (R; the bridge records only and points the sun in its own `present`, period-rendering story 029, already built). The combat-room launch row of Decision 4 is the list this milestone can run: `load_place_task(launch place)` then `RenderBridge.warm_up_task()` last; the new-game task (ADR-0003), the party build, the creature task, `place_at` and `figures_task` are added to the list by their owners' stories as they land. `src/app/` is the lead's: every `src/app/` line in this story is the lead's, written last.

**GDD**: none (system 3 has no GDD until Milestone 2); `docs/architecture/adr-0008-scene-management-and-area-loading.md` stands in (architecture § 3.2).
**Requirement**: none of this module's own. Serves TR-flow-012 and TR-flow-013 (the launch Loading).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0008: Scene management and area loading (Decisions 1, 4, 11; Validation 18 by hand later); ADR-0005: State and dependency injection (Decision 9, Boot stages 7, 10 (e), 11, 13; `services.built`); ADR-0006: Event architecture (only App connects, in the wiring order; wiring 19); ADR-0002 (the render bridge on `place_loaded`, `WarmUpTask` last); ADR-0004 (`GameFlow.start(boot_mode, launch_tasks, then_mode)`)
**ADR Decision Summary**: ADR-0005: App builds every service in Boot stages into one `Services` record; World structure is set up before `add_child`; teardown in reverse Boot order. ADR-0006: typed past-tense signals, no bus, App alone connects, in one wiring order; `place_loaded` goes to the parts' owner (D) then the render bridge (R, 19). ADR-0008: a refused launch place is a `STOP`; every loading list ends with the warm-up.
**ADR Version**: ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0005 2026-12-12; ADR-0006 2026-12-12; ADR-0002 accepted 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: Accepted, all. ADR-0005's stage 7 store lines (`world_state`, `save_file`) and stage 10 (a) `save_and_load` rest on ADR-0003 and are not built here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the frame is a real windowed run (`godot --path . --windowed --resolution 1280x720`), not a parse check (`.claude/docs/run-and-observe.md`). Threaded loads complete on engine frames.

**Control Manifest Rules (Core, Places and loading; Foundation, composition root and events)**:
- Required: every loading list runs `RenderBridge.warm_up_task()` (`&"render_warm_up"`) after the creature task and `figures_task`; the render bridge hears `place_loaded` and only records it. (ADR-0008 D4; ADR-0002 Key Interfaces)
- Required: App builds every service in Boot stages; only App connects, in the wiring order. (ADR-0005 D9; ADR-0006 D4)
- Forbidden: `change_scene_to_file`, `change_scene_to_packed`. (ADR-0008 D1)

---

## Acceptance Criteria

- [ ] **GIVEN** `world_knobs.json` naming `launch_place` `gate_court` and the baked `gate_court` in `assets/baked/`, **WHEN** a whole-game test boots App with stages 7, 10 (e) and 13 built, **THEN** `services.place_catalog`, `cells`, `nav_maps` and `loaded_place` are set, `WorldStructure` is in the tree under `WorldViewport` with the figures, party view and effects nodes as children, and it is in `services.built` after the render bridge; with `launch_place` refused or unknown in the catalog, Boot is a `STOP` naming it.
- [ ] **GIVEN** that boot, **WHEN** frames run, **THEN** Loading runs `load_place_task(&"gate_court")` then `render_warm_up` and Exploring follows; `cell_loaded` is heard once per cell, then `place_loaded(&"gate_court")` once; every cell is `QUERYABLE` and navigation-ready; `Place` was not in the tree in any frame before the load task's last slice.
- [ ] **GIVEN** the game run windowed at 1280 by 720 to its first Exploring frame, **THEN** a frame of the Loading screen and the first Exploring frame showing `gate_court` from the camera are retained in `production/qa/evidence/world-structure-story-013-gate-court-loaded/`, and no frame between them is black.
- [ ] **GIVEN** the game closed after that, **THEN** `WorldStructure.teardown()` ran from `close_if_asked`, `live_rid_count()` was 0 after it, and the output holds no `RID allocations of type` line.
- [ ] **GIVEN** the stages above, **WHEN** the lead adds `wire_world_structure` (`level_changed` R, `top_changed` D, `closing_began` R) and wiring 19 (`world_structure.place_loaded` to `render_bridge._on_place_loaded`, R) at stage 11 in the wiring order, and removes the stale `"render bridge": "ADR-0002 (Proposed)"` entry from `WiringCatalogue.BLOCKED`, **THEN** the wire check (events story 008) passes, `render_bridge.recorded_place()` is `&"gate_court"` after the `DONE` frame, and the next `present` points the place's sun (period-rendering story 029's stills can then be taken).

---

## Implementation Notes

- Order of work: World structure's own side first (the `launch_place` knob and its schema, any `setup` adjustment the Boot test shows), then the lead's `src/app/` lines (stage 7, 10 (e), 11, 13 in `boot_stages.gd`, the `Services` fields `place_catalog`, `nav_maps`, `cells`, `loaded_place`, `world`), wiring last.
- `top_changed` D: its answer does nothing until crossings are built (Decision 10, not in this set); it is wired now because the catalogue lists it and the wire check compares every row.
- The parts' owner (14) is not designed: its `place_loaded` D row stays bracketed and unwired; parts stay at their rest transforms.
- Stage 13: `launch_tasks` becomes `[world.load_place_task(launch_place), render_bridge.warm_up_task()]`; boot mode and then-mode stay as App passes them now (`&"boot"`, `&"exploring"`). With a Title row, Boot goes to Title first (boot story 011): the test uses the launch path straight to Loading, as the combat room does.
- The Loading screen is the interface's: if the kit has no Loading screen when this is built, criterion 3's first frame shows what Loading shows, and the gap is named in the story's notes for the kit's epic.
- Lead ruling needed: `launch_place` lives in `world_knobs.json` (data, not code). Default: there, checked against the catalog at stage 7.

---

## Out of Scope

- The store, `register_fields`, `bind_places`, the new-game task (story 014, Blocked); `place_at` and the party standing (party-movement-and-view epic, using story 011's `arrival`); the parts' owner.

---

## Files

- `assets/data/world/world_knobs.json` (`launch_place`), `src/world/world_tuning.gd`
- `src/app/boot_stages.gd`, `src/app/services.gd`, `src/app/wiring.gd`, `src/app/wiring_catalogue.gd` (the lead's lines)
- `tests/integration/app/world_structure_boot_test.gd`
- `production/qa/evidence/world-structure-story-013-gate-court-loaded/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; criterion 3 is a retained frame and needs the lead's look, the rest are automated. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/world_structure_boot_test.gd`, must exist and pass under `bash tests/run.sh`; the two retained frames in `production/qa/evidence/world-structure-story-013-gate-court-loaded/` (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-004-place-catalog.md`, `story-007-place-root-and-load-place-task.md`, `story-008-leave-place-task-and-free-held.md`, `story-010-teardown-frees-everything.md`, `story-011-arrival-placements.md`, `story-012-real-baked-place-through-threaded-files.md`
- Depends on (other epics): place-pipeline `story-017-gate-court-baked-and-walked.md` (its bake criterion: `gate_court` in `assets/baked/`); world queries story 029 (`world_nav_classes.json`, the data list `NavMaps` and the catalog take); period-rendering `story-025-warm-up-task.md` (Complete) and `story-029-place-loaded-points-the-sun.md`; App's stage 9 `WorldDisplay` and stage 10 (b) render-bridge lines (boot story 020, below)
- Depends on (boot epic): `production/epics/boot-and-composition-root/story-020-app-builds-world-display-and-render-bridge.md` (`WorldDisplay` and `WorldViewport` in the tree at stage 9, the render bridge set up at stage 10 (b) with the keeper as `PartyViewSource`, added at (f), `present` last in `f6_present`). It also lands the stage 7 `loaded_place` ledger line (its producer decision 1), so this story's stage 7 adds the catalog, `cells` and `nav_maps` only. Wiring 19 and the stale `BLOCKED` entry stay here.
- Unlocks: place-pipeline `story-018-gate-court-look-signed-off.md`; period-rendering story 029's no-black-frame stills; the party-movement epic's `place_at`

## Lead ruling (2026-12-14, carried from story 014)

This story also lands story 014's App lines at stage 10 (e):
- `services.world.setup(<catalog>, <files>, <space>, <nav_maps>, <cells>, <ledger>, <registrar>, services.world_state, services.save_and_load, <the remaining arguments unchanged>)`;
- `services.world.register_fields(services.world_state)` straight after `setup` and before `add_child(services.world)`;
- `services.save_and_load.bind_places(services.world.place_tasks())` straight after `add_child`;
- in `tests/integration/app/app_stage_ten_save_and_load_test.gd`, `assert_false(save_and_load.places_bound(), ...)` becomes `assert_true(save_and_load.places_bound(), "bound at stage 10 (e)")`;
- copy `production/epics/world-structure-and-loading/held/app_stage_ten_binds_places_test.gd.txt (drop the .txt)` into `tests/integration/app/` and run it.

---

## Builder notes (2026-12-14, engine-programmer, under the owner's standing leave)

**Built.**
- World structure's side: `assets/data/world/world_knobs.json` (`launch_place` `gate_court`, `cell_size` 64, `nav_cell_size` 0.125, `nav_cell_height` 0.125); `src/world/world_schema.gd` and `src/world/world_tuning.gd` (the four knobs; `from_row` still takes a row with only `load_steps_per_slice`, as the place harness builds one); `src/world/schema.md` (regenerated for `WorldSchema` only); `src/world/world_structure.gd` (`NODE_NAME` `PlaceRoot` set in `setup`; `_on_top_changed` D, which defers nothing until crossings exist; `_on_closing_began` R with `closing_heard()`; `teardown()` also drops every connection made from its own five signals).
- The lead's App lines: `src/app/services.gd` (`place_catalog`, `cells`, `nav_maps`, `world`); `src/app/boot_stages.gd` (`BAKED_ROOT`, `WORLD_ASKER`; `stage_7(services, report = null)` = store lines, then ledger, catalog `load_all`, launch-place check, `CellStates`, `NavMaps` appended to `built`; `_build_world` at 10 (e); `wire_world_structure` after the keeper and `wire_render_bridge` last at stage 11; `stage_13` over the new `launch_tasks(services)` seam); `src/app/app.gd` (stage 7 gets the report, and a `STOP` there shows the start-up failure screen; `_try_again` frees stage 6's `InputReader`; `_exit_tree` also tears down `NavMaps`); `src/app/wiring.gd` (`wire_world_structure`, `wire_render_bridge`); `src/app/wiring_catalogue.gd` (the stale `"render bridge"` `BLOCKED` entry removed; four `NOT_YET_WIRED` pairs removed: World structure's `level_changed`, `top_changed`, `closing_began`, and the bridge's `place_loaded`).
- Lead ruling block from story 014: `setup(..., services.world_state, services.save_and_load, ...)`, `register_fields` before `add_child`, `bind_places(world.place_tasks())` after it; `app_stage_ten_save_and_load_test.gd` assertion flipped; the held test copied to `tests/integration/app/app_stage_ten_binds_places_test.gd` (header comment updated, body unchanged). It passes.
- Tests: new `tests/integration/app/world_structure_boot_test.gd` (6 tests: criteria 1, 2, 4 in process, 5); new `tests/integration/world/world_knobs_match_bake_test.gd` (2); `tests/unit/world/world_knobs_test.gd` (the other knobs merged into each case, 2 new cases). Updated for the new `built` order and wiring: `app_boot_stage_one_test.gd`, `app_builds_world_display_and_render_bridge_test.gd` (the "no row yet" test now asserts the one wiring-19 connection), `app_clean_end_test.gd` (the bridge's next entry is now `WorldStructure`), `app_prefilled_services_test.gd` (Boot now logs the catalog's count line), `app_stage_seven_store_test.gd` (a prefilled store gets kind `world` from stage 10 (e) and nothing from stage 7), `app_wiring_test.gd` (`WorldStructure` as owner and `World structure` as listener), `app_wiring_catalogue_test.gd`. New run-and-observe scene `tests/integration/app/world_structure_shot.gd` / `.tscn`.

**Decisions.**
1. `launch_place` is in `world_knobs.json` (the story's default for its "Lead ruling needed"). It is checked at stage 7: a place the catalog refused or never saw is one `STOP` entry (`.../world_knobs.json: launch_place: expected a place the place catalog holds, found 'x', refused (see its REFUSED entry) | not in res://assets/baked`). App then shows the start-up failure screen and builds nothing after stage 7. Because the `InputReader` now exists when Boot stops, Try again frees it.
2. **The bake's cell figures became world knobs** (not named in the story). App needs `CellStates`' cell side and `NavMaps`' navigation cell size and height at stage 7. The game reads no `tools/` data, and the manifest does not carry these figures. `world_knobs_match_bake_test.gd` keeps them equal to `place_bake_knobs.json` and `place_nav_knobs.json`.
3. **The figures, party view and effects nodes are null** (criterion 1, partly open). Figures is blocked on ADR-0014 (Proposed), `RenderBridge.party_view_node()` is period-rendering story 007 (Ready, not built), and `Effects` belongs to Combat presentation. App makes no stand-in nodes. The test asserts World structure has no child before Loading. The criterion's "children" part closes when those stories land.
4. **10 (e) is placed before stage 10's Settings, Input and Game flow guard**, as (b) is (story 020 decision 5). With no world display it is silent (the stage-by-stage tests). Any other missing piece is one fault naming every missing piece. `ThreadedPlaceFiles` is made there and is held only by World structure: no `Services` field, because no test needs to prefill it yet.
5. `NavMaps` is in `built` (it has `teardown()`, ADR-0005 D9) and is torn down in `App._exit_tree` beside the bus pool and the bridge (the boot story 020 pattern). World structure's own teardown frees it first, and a second teardown is a no-op.
6. Wiring 19 has no listener-side teardown, because the bridge's `teardown()` is `src/render/`'s. Instead, World structure's `teardown()` disconnects its own signals' connections. It is torn down before the bridge (`built` order), so the "no catalogue signal still connected" test passes with `WorldStructure` as an owner.
7. **Test data.** The whole-game test and the shot take the Title row out of `flow_modes.json` in memory, so Boot goes straight to the launch Loading (Implementation Notes). The kit then logs one expected fault: `screen 'title' refused: mode unknown to Game flow ('title')`. The test filters that one line by its exact text.

**Seen failing.** Before the App lines, the new suite could not find `Services.world`. As a deliberate break, `wire_render_bridge` was taken out of stage 11, and criterion 5's test failed 4 ways: the wire record, `WireCheck` (`called with 0 arguments`), `recorded_place` and the sun not pointed (`(0, 0, 1) vs (-0.61, 0.5, 0.61)`). The line was restored and the diff is clean.

**Criterion 3 run** (`production/qa/evidence/world-structure-story-013-gate-court-loaded/`, `run-log.txt`; command `xvfb-run -a -s "-screen 0 1920x1200x24" godot --path . --windowed --resolution 1280x720 --audio-driver Dummy res://tests/integration/app/world_structure_shot.tscn -- --shot-dir=<dir>`, exit 0). The renderer is `gl_compatibility`. App's children are `InputReader, WorldDisplay, Sound, RenderBridge, InterfaceLayer, FrameLoop`. Loading ran frames 2 to 59 and Exploring started at frame 60. `black_frames=[]` (every Loading frame and the first Exploring frame were read back), `recorded_place=gate_court`, `held=gate_court`.
- `01-loading-first-frame-1280x720.png` (read back): the whole window is flat grey `4d4d4d`, the world viewport's clear colour. The kit has no Loading screen yet, so this is what Loading shows. **Gap for the interface kit's epic: a Loading screen.**
- `02-exploring-first-frame-gate-court-1280x720.png` (read back): `gate_court` from the arrival placement at a 1.6 m eye. A pale ground slopes gently away. The gate building with its arch stands at the centre on the horizon, with wall runs on both sides. The sky is the place's far haze colour (`d4d7c9`), which the bridge set when it made the camera current on `place_loaded`. The sun was pointed the manifest's way. Nothing is black. **The camera is the shot script's**, handed to the bridge through `hand_camera` (the seam story 029's tests use), because period-rendering story 007 is not built. In the game as it stands, Exploring shows only the grey clear colour until story 007 lands.

**Criterion 4.** The watcher torn down last in `close_if_asked` printed `live_rid_count=0`, and the output holds no `RID allocations of type` line. **It is not clean, though.** At quit the run printed `WARNING: 8 ObjectDB instances were leaked at exit` and `ERROR: 6 resources still in use at exit`: `log_sink.gd`, `log.gd`, `field_writer.gd`, `load_result.gd`, `world_state.gd`, `world_tuning.gd`. During the bridge's teardown it also printed many `Shader uses global parameter 'haze_*' ... removed` warnings, from `light_pool.gd:424` via `render_bridge.gd:402`. Story 020's shot (Title, no place loaded) still exits clean, so both come from the load. The headless in-process tests (`teardown_modules()`, then free) show neither. The scripts left are exactly what World structure holds in typed vars (`_store`, `_place_writer`, `_tuning`, `_logger`). They are also the set story 014's note 8 recorded as a leak trap. The mechanism is not found yet: no cycle was seen (`FieldWriter` holds its store by `WeakRef`). The likeliest holder to probe next is the `LoadPlaceTask` kept in `GameFlow._launch_tasks` for "try again", read with `--verbose` and bisected (drop the warm-up, drop the camera). The shader warnings suggest place materials outlive the removed globals (cached cell resources, or the task's jobs). The fix probably belongs to the bridge's teardown order or to letting go of the load task's resources.

**Remaining.** Criterion 4's clean exit (above); criterion 1's standing children (decision 3); criterion 3's camera (story 007) and Loading screen (kit). Period-rendering story 029's stills can be taken now, through this shot's `hand_camera` seam.

Lead ruling needed:
1. Accept decision 2 (cell figures in `world_knobs.json`, held equal to the bake by a test), or name another home.
2. Criterion 4's exit leak and the shader-global warnings after a place load: which story takes them (this one reopened, a render story for the bridge's teardown order, or a world story for `LoadPlaceTask` letting go after `DONE`)?
3. Accept closing criterion 1's standing-children part and criterion 3's "from the camera" against the stories that build them (007, the figures and combat-presentation epics), with this run's handed camera as the interim evidence.
4. For the interface epic: a Loading screen. Shot 01 shows bare grey.
5. Sound's `area_left` row (`wire_sound`'s comment, "waits for World structure's wire row") stays in `NOT_YET_WIRED`. This story did not name it. Say whether it now goes to the Sound epic.

## Lead rulings (2026-12-14, after build)

1. Decision 2 is accepted: `cell_size`, `nav_cell_size` and `nav_cell_height` live in `world_knobs.json`, held equal to the bake's files by `world_knobs_match_bake_test.gd`.
2. Criterion 4 as written holds (teardown from `close_if_asked`, `live_rid_count` 0, no `RID allocations of type` line). The windowed run after a place load also printed `8 ObjectDB instances were leaked at exit`, `6 resources still in use at exit` and `Shader uses global parameter 'haze_*' ... removed` warnings from the light pool's teardown. Story 013b takes both.
3. Criterion 1's "figures, party view and effects nodes as children" and criterion 3's "from the camera" close against the stories that build those pieces (ADR-0014's figures, period-rendering story 007's camera, combat presentation's effects). This run's handed-in camera (`hand_camera`) is interim evidence. Until story 007 lands, Exploring in the game shows grey.
4. The bare grey Loading frame (shot 01) and the title ground at 4:3 (boot story 020 ruling 3) go to the interface kit epic as stories.
5. Sound's `area_left` row stays unwired and goes to the Sound epic's next story.
6. The lead looked at shot 02: gate court from the arrival eye, pale ground, the gatehouse with its arch and the walls on both sides against the far haze. The wall feet still show the serrated dark line the art-director named; story 018's rework takes it.

Status: Complete.
