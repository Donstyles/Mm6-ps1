# Story 013: App builds World structure at Boot, the launch Loading builds `gate_court` behind the Loading screen with the warm-up last, Exploring shows the place, and the lead wires `place_loaded` to the render bridge (wiring 19)

> **Epic**: World structure and area loading
> **Status**: Ready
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
