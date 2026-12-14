# Story 035: App wires World structure's `area_left` to Sound, so leaving a place ends its world and stage sounds in that frame while interface sounds play on

> **Epic**: Sound playback and mix
> **Status**: Ready
> **Layer**: Core (`src/audio/`; the wiring lines in `src/app/` by the lead)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (set by /dev-story)

## Context

Rule 26 ("Sources that go away") and ADR-0012 Decision 14 are built: `Sound._on_area_left(place_name)` only records (`area_left_recorded()` true), and the next `Sound.present` runs `_leave_place()`, which halts and ends every world and stage voice at once (held, fading and pending ones too, so a halt from silence is never heard), forgets sleeping world and stage loops, and clears `min_gap`'s per-name starts and the one-loop-per-`source_key` table. Interface voices play on. Story 026 proved this by calling the handler directly, because `area_left` was not built then. Its Out of Scope left the wiring to World structure's epic.

World structure now emits it: `WorldStructure.area_left(place_name: StringName)`, in `f0_modes`, from `LeavePlaceTask`'s last slice for a played place only (after the collect step's `collect()`, before `free_held(TOLD)`; ADR-0008 Decision 8). The catalogue row in `src/app/wiring_catalogue.gd` lists its listeners in wiring order: Creature behaviour D, Conditions D, Hits D, the roster D, HUD R, Figures R, Combat presentation R, Sound R (`wire_sound`). None is connected yet: every listener is on `NOT_YET_WIRED`, Sound's pair as `[&"area_left", "Sound"]`. `Wiring.wire_sound`'s comment says "`area_left` waits for World structure's wire row". World-structure story 013 landed World structure's own wire (`wire_world_structure`) but not this row, and its lead ruling 5 sends Sound's `area_left` row to this epic's next story. This is that story.

What is wired, exactly: at Boot stage 11, `wire_sound` connects `services.world.area_left` to `services.sound._on_area_left` (code R: records only), in Sound's place in the wiring order. ADR-0012 Decision 15's table already names the row (`WorldStructure.area_left(place_name)`: "leave the place", Decision 14). The other seven listeners stay on `NOT_YET_WIRED` until their modules are built.

**GDD**: `design/gdd/sound-playback-and-mix.md` (rule 26; AC-28)
**Requirement**: `TR-sound-017`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0012: Sound (Decisions 14 and 15); ADR-0006: Event architecture (Decisions 4 and 5; the wire check); ADR-0008: Scene management and area loading (Decision 8); ADR-0005: State and dependency injection (stage 11; teardown order)
**ADR Decision Summary**: ADR-0012 D15: App wires Sound to `top_changed`, `focus_lost`, `focus_regained` and `WorldStructure.area_left`; every handler only records. D14: on `area_left` Sound's next step ends every world and stage sound at once and clears the per-name and per-source tables. ADR-0006 D4 and D5: only App connects, in the one wiring order; an R handler only records. ADR-0008 D8: `area_left` is emitted in F0 for a played place, after the collect and before the place is freed.
**ADR Version**: ADR-0012 2026-12-12; ADR-0006 2026-12-12; ADR-0008 2026-12-13 (amended 2026-12-14); ADR-0005 2026-12-12 (amended 2026-12-13)
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM (epic)
**Engine Notes**: Headless, on the Dummy audio driver, with Sound's handle states as the observation (story 007, story 033's "with or without a device"). No new engine member.

**Control Manifest Rules (Core, ADR-0012; Foundation, events)**:
- Required: a handler only records. (ADR-0006 D5)
- Required: only App connects, in the wiring order; `NOT_YET_WIRED` only shrinks. (ADR-0006 D4; Events story 008)
- Forbidden: a module connecting its own listener. (ADR-0006 D4)

---

## Acceptance Criteria

*From Sound AC-28's wiring half, ADR-0012 Decision 15 and world-structure story 013's lead ruling 5:*

- [ ] **AC-1 The row is wired and checked.** **GIVEN** App booted headless through the real stages on the shipped data, **THEN** `services.world.area_left` has exactly one connection, to `services.sound._on_area_left`; `[&"area_left", "Sound"]` is no longer in `WiringCatalogue.NOT_YET_WIRED` (the other seven `area_left` pairs still are); and the wire check (`tests/integration/app/app_wiring_test.gd`, events story 008) passes, so the connection matches the catalogue row in wiring order and nothing else is connected to `area_left`.
- [ ] **AC-2 Leaving the place ends its sounds in that frame.** **GIVEN** the whole-game boot to Exploring in `gate_court` (the launch path of world-structure story 013's test), with one world-clock loop and one stage-clock single from a test sound fixture playing and one interface single playing, **WHEN** Pause is opened over Exploring and a Loading is asked from it with `world.leave_place_task(&"gate_court")` in its leave tasks and `world.load_place_task(&"gate_court")` in its tasks, **THEN** `area_left(&"gate_court")` is emitted once; in that frame's `f6_present` `Sound.present` ends the world loop and the stage single (their handles `ENDED`, their voices halted, none faded in after); the interface single plays on; `area_left_recorded()` is true between the emit and that `present` and false after it; and after the Loading ends in Exploring a new loop asked for the old `source_key` gets a new handle.
- [ ] **AC-3 No world, no row; teardown leaves none.** **GIVEN** a Boot in which World structure is not built (its knobs record missing, as world-structure story 013's tests run it), **THEN** `wire_sound` connects its other three rows and logs no fault for `area_left`; **AND GIVEN** the booted game closed through `close_if_asked`, **THEN** after World structure's `teardown()` `area_left` has no connection left (its teardown drops its own signals' connections, story 013 decision 6) and Sound's teardown, which runs after it, logs nothing.

---

## Implementation Notes

- The lead's `src/app/` lines, last: `Wiring.wire_sound(sound, modes, input, world)` gains `world: WorldStructure` (null when not built: no connection, no fault) and connects `world.area_left.connect(sound._on_area_left)` after its existing three; its comment drops "`area_left` waits for World structure's wire row". `BootStages.stage_11` passes `services.world`. `WiringCatalogue.NOT_YET_WIRED` loses `[&"area_left", "Sound"]`. `app_wiring_test.gd` and `app_wiring_catalogue_test.gd` follow.
- Sound's side: `_on_area_left`'s doc comment drops "its wire row waits for the world structure epic". No behaviour change: story 026's `_leave_place` is the answer, unchanged.
- The shipped sound data has no world-clock or stage-clock definition yet (five interface stand-ins only). The test adds a world loop and a stage single to the definitions in memory from `tests/fixtures/sound/` (a new fixture file), the way world-structure story 013's test takes the Title row out of `flow_modes.json` in memory. No shipped data changes.
- Loading's `entered_from` does not include Exploring, so the test reaches Loading from Pause over Exploring (Game flow's "load a game from the pause menu" row); `GameFlow.request_loading(leave_tasks, tasks, &"exploring", asker)` is the seam.
- World sounds are Held while Pause and Loading hold the world (rule 10, story 010); `_leave_place` ends held ones too, which is what AC-2 checks.

---

## Out of Scope

- The other `area_left` listeners (Creature behaviour, Conditions, Hits, the roster, HUD, Figures, Combat presentation): each with its module's App story.
- Room sound through `LoadedPlace.room_sound_view` (Blocked part of this epic until its view lands).
- Crossings that make the leave happen in play (system 3's Crossing mode; not built).

---

## Files

- `src/app/wiring.gd`, `src/app/boot_stages.gd`, `src/app/wiring_catalogue.gd` (the lead's lines)
- `src/audio/sound.gd` (doc comment only)
- `tests/integration/app/app_wiring_test.gd`, `tests/integration/app/app_wiring_catalogue_test.gd` (updated)
- `tests/integration/sound/sound_area_left_wired_test.gd` (new: AC-2, AC-3)
- `tests/fixtures/sound/world_and_stage_test_defs.json` (new)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; the connection list, the catalogue, handle states and `area_left_recorded()` are each observable headless. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/sound/sound_area_left_wired_test.gd` passing and `tests/integration/app/app_wiring_test.gd` passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-007-sound-built-at-stage-ten-wired-and-torn-down.md`, `story-010-holds-and-resumes-on-three-clocks.md`, `story-026-sources-that-go-away.md` (all Complete)
- Depends on (other epics): `production/epics/world-structure-and-loading/story-008-leave-place-task-and-free-held.md` (`area_left` emitted) and `story-013-app-builds-world-structure-and-loads-gate-court.md` (World structure built and wired at Boot; Complete)
- Unlocks: Sound AC-28 closed end to end; the next `area_left` listener's wiring follows this row's pattern
