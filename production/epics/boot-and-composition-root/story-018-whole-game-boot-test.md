# Story 018: The whole-game Boot test reaches Title headless with every Milestone 1 service built and held for teardown

> **Epic**: Boot, state and the composition root
> **Status**: Done
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

Adding a module means five things at once: a `Services` field, its stage line, its append to `built`, its wiring, and its asker if it asks (ADR-0005 Guideline 13). Missing one is silent until play. ADR-0005's wiring test (Validation 13) catches each miss by walking the record. Its full form needs every field set, which cannot hold while stages 7 and 10 (a), (b), (d), (e) are Blocked, so this story writes the Milestone 1 form: the real Boot, headless, with the narrow-base fields pre-filled, walked field by field, ending on Title. Each later epic's story extends the expected set as it adds a field; the full Validation 13 becomes possible once ADR-0003 and ADR-0014 are accepted (ADR-0002 was accepted on 2026-12-13).

**GDD**: `design/gdd/game-flow.md` (Boot mode; Title entered from Boot)
**Requirement**: `TR-boot-015`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0005 Validation 13, cut to the Milestone 1 stages, with the epic's Definition of Done ("the game launches headless ... to the Title mode through the real Boot").*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0005 Validation 13: App with pre-filled `FakeWorldQuery`, `FakeNavQuery`, `ManualClockSource`, `MemoryDataSource` and World structure's synchronous file source builds the rest; the test walks `Services.get_property_list()`: every object field is set; every object with `teardown` is in `built`; every module whose `register_fields` registered a collected kind has its writer in Save and load's array, in order; every `ModeAsker` is distinct; after a closing frame through the real adapter, teardown ran with every node still in the tree, every `WeakRef` is empty, and the orphan count and `AudioServer.bus_count` are as before. Decision 9: only the narrow-base fields may be pre-filled.
**ADR Version**: ADR-0005 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: both Accepted. The Save and load writer clause rests on ADR-0003 and the fields of stage 7 and 10 (a), (b), (d), (e) on ADR-0002 (Accepted 2026-12-13), ADR-0003 and ADR-0014 (both Proposed): they are left out of this story's form of the test, by name; the ADR-0002 fields come back with their own stories, the rest when those records are accepted. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Whole-game tests run `EngineVoiceOutput` headless on the Dummy audio driver (ADR-0005 D9; ADR-0012 measures on it). `tests/run.sh` uses `--fixed-fps 60` and exits 3 on a leak.

**Control Manifest Rules (Foundation)**:
- Required: adding a module: a `Services` field, its stage line, append to `built`, `wire_<module>`, and its writer and ModeAsker where it has them. (ADR-0005 G13)
- Required: `ModeAsker` tokens are compared with `is_same`. (ADR-0004 D9)
- Required: blocking suites assert work done, never time taken. (ADR-0013 D10)
- Forbidden: reading `res://assets/` outside `tests/integration/data/`; use `MemoryDataSource` and factories. (ADR-0007 D12)
- Guardrail: start-up 3 s target, 10 s ceiling (advisory, `tests/perf/`, never in `tests/run.sh`). (ADR-0013 D6, D10)

---

## Acceptance Criteria

*From ADR-0005 Validation 13 (Milestone 1 form) and the epic's Definition of Done:*

- [x] **GIVEN** `App` set up with a pre-filled `ManualClockSource` and a `MemoryDataSource` holding every Milestone 1 module's data from the factories, **WHEN** it boots headless and frames run, **THEN** Title is on top from the frame after frame 1; walking `Services.get_property_list()`, every object field a Milestone 1 stage builds is set and every other field is one of the named Blocked or not-yet-built fields; its not-yet-built list equals `BootStages.NOT_YET_BUILT` and no field holds a stand-in; every object with `teardown()` is in `built`; every `ModeAsker` handed out is distinct by `is_same`; and no fault is logged.

---

## Implementation Notes

*Derived from ADR-0005 Validation 13, Decision 9 and Guideline 13:*

- Keep two named lists in the test: the Milestone 1 fields that must be set, and the fields left null with the reason for each (Blocked on ADR-0003 or ADR-0014; or "its epic not built yet: Milestone 2 or 3", which now covers the ADR-0002 fields, unblocked 2026-12-13). A field in neither list fails the test, so a new field forces a decision.
- **Ruled 2026-12-13 (technical director; ADR-0005 review record, ruling 3)**: this is Validation 13's staged form, not a waiver of it. The null list only shrinks: an entry whose field is set fails the test, and so does a not-yet-built entry absent from `BootStages.NOT_YET_BUILT` or the reverse. With both lists empty the test is Validation 13 as written (every object field set). A stand-in (story 014) counts as null: no `Services` field may hold one.
- `world_query`, `nav_query` and World structure's file source are pre-fillable but have no stage that uses them in Milestone 1; leave them null and listed.
- The closing-frame clauses of Validation 13 are stories 012 and 013; this test may call into the same helpers but does not repeat their assertions.
- The static wire check (`app_wiring_test.gd`) is the events-and-wiring epic's (ADR-0006 D10); do not duplicate it.
- Name the suite for the whole-game Boot to keep it apart from ADR-0006's `app_wiring_test.gd`.

---

## Out of Scope

- Save and load's writer order (Validation 9, 13): Blocked until ADR-0003 is accepted.
- The render bridge, Figures, Combat presentation and the world fields: the parts resting on ADR-0014 are Blocked until it is accepted; those resting on ADR-0002 were unblocked on 2026-12-13 and come with their own stories.
- The windowed run and screenshot: story 014.

---

## Files

- `tests/integration/app/app_whole_game_boot_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_whole_game_boot_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] `tests/integration/app/app_whole_game_boot_test.gd`, 8 tests, passing under `bash tests/run.sh` (2026-12-14; see Builder notes)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-013-clean-end-after-teardown.md`, `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md`, `production/epics/boot-and-composition-root/story-017-physics-behaviour-check.md`
- Unlocks: `production/epics/boot-and-composition-root/story-019-export-build-starts-to-title.md`

---

## Builder notes (2026-12-14, builder, under the owner's standing leave)

**Built.** New suite `tests/integration/app/app_whole_game_boot_test.gd` (8 tests). It boots the real `App` headless with a pre-filled `RecordingLogSink`, a `MemoryDataSource` holding every shipped data and text file, and a `ManualClockSource` set to Title's clocks (level stopped, world not running), then walks `Services.get_property_list()`. Four named lists: `_MILESTONE_1_SET` (36 fields that must be set), `_BLOCKED` (`figures`, ADR-0014), `_NOT_YET_BUILT` (asserted equal to `BootStages.NOT_YET_BUILT`, owner and epic), and `_FAILURE_PATH_ONLY` (`start_up_failure`). A declared object field on no list fails; a listed null field that is set fails; a set-list name `Services` does not declare fails; the lists may not overlap. Other checks: Title on top on each of the five frames after frame 1 (Boot on frame 1); no field holds a script from `src/app/stand_ins/`; every field object with `teardown()` is in `built`; every `ModeAsker` Boot handed out is distinct by `is_same`, the labels are `world`, `title`, `loading` in that order, and the kit's title and Loading handles hold the very tokens Boot recorded; no fault logged; the run is headless with `user://` inside `TEST_USER_ROOT` (ruling 4). Every service is read untyped through `get` (tests/README.md leak traps).

`src/app/boot_stages.gd`: new test seam `askers_handed: Array[ModeAsker]`, filled by a private `_hand_asker(label)` that makes, records and returns each token; the three `ModeAsker.new(...)` handouts (World structure, title owner, Loading owner) now go through it. `src/app/app.gd`: `askers_handed()` returns a copy, beside `stand_ins_handed()`. No behaviour change.

**Seen to fail first.** Before the seam, the asker test stopped on a script error (`Nonexistent function 'askers_handed'`, exit 3). The field walk passed on the first run, so each check was then planted against in a throwaway copy of the suite (deleted after): `kit` taken off the set list failed "kit is on no list"; `sound` moved to `_BLOCKED` failed "sound is set: take it off the Blocked list"; a `roster` entry added to `_NOT_YET_BUILT` failed the equality with `BootStages.NOT_YET_BUILT`; `kit` erased from a copy of `built` failed "kit has teardown() but is not in built"; one asker handed twice failed both the label list and "title and title were handed one asker"; the stand-in folder widened to `res://src/app/` failed on `wiring` and `options_handout`. No `src/` file was mutated for these (a verify run was in progress).

**Results.** `bash tests/run.sh app_whole_game_boot` 8 passed, exit 0 alone (no leak at exit). `bash tests/run.sh integration/app` 177 passed, 28 suites, exit 0. `bash tests/run.sh boot` 34 passed, 5 suites, exit 0. `bash tools/ci/spine_check.sh .` exit 0. `bash tools/ci/render_check.sh .` exit 0.

**Decisions.**
1. **`world_query` is on the set list, not the null list.** The Implementation Notes say to leave `world_query`, `nav_query` and World structure's file source null and listed, but world queries story 014 now builds `PhysicsWorldQuery` at stage 9, so it is set. `nav_query` and the file source have no `Services` field yet (`ThreadedPlaceFiles` is made inline at stage 10 (e)), so the walk never meets them; they are not listed.
2. **A third list, `_FAILURE_PATH_ONLY` (`start_up_failure`).** It is null on every Boot that goes on and set only when the data report stops Boot, so it is neither Blocked nor not yet built. Without a list of its own the walk would fail it, and with it on the Blocked or not-yet-built list the "lists only shrink" rule would never empty them. See question 1.
3. **`_BLOCKED` names only `figures` (ADR-0014, Proposed).** `combat_presentation` also rests on ADR-0014 but is on `BootStages.NOT_YET_BUILT` with its epic, and the criterion makes the not-yet-built list equal that constant, so it stays there alone. ADR-0003 was Accepted on 2026-12-14, so `save_file` is no longer Blocked; it has no `Services` field yet and is not listed (see question 2).
4. **The asker seam records at the handout.** The token is recorded where Boot makes it, and the test cross-checks the kit's screen handles against the record, so the record is shown to be what the holders hold. World structure keeps its token private; its entry is checked only through the record.
5. **Data from the shipped files, not the factories.** Every whole-game Boot test in `tests/integration/app/` fills its `MemoryDataSource` from the shipped JSON (the baked places are read from `assets/baked/` by the place catalog regardless), and the factories under `tests/support/factories/` build per-module minimal files under their own root, not a whole game under `res://assets/data`. This suite follows the existing tests. See question 3.
6. **`clock_view` and `clock_writer` are pre-filled with the clock source.** A `ManualClockSource` writes through a `ClockWriter` given at `_init`, and the frame loop reads `services.clock_view`, so the test makes the pair and hands them in, as `app_closing_probe.gd` and `app_boot_stages_two_to_six_test.gd` do. ADR-0005 Decision 9's pre-fill list does not name them. See question 4.

**Questions for the lead.**
1. Is `_FAILURE_PATH_ONLY` acceptable as a third list, or should Validation 13's text (and ruling 3) name `start_up_failure` as the one field null by design on a Boot that goes on?
2. With ADR-0003 Accepted, the Save and load writer-order clause of Validation 13 is no longer Blocked. It stays out of this story by its Out of Scope line; should a follow-up story add it once `save_file` and the collecting modules have fields?
3. Should a whole-game data factory (every module's files under `res://assets/data` in memory, built from the factories) be written, so whole-game tests stop reading `res://assets/` outside `tests/integration/data/` (ADR-0007 D12)? That touches every app test, so it was not done here.
4. Should ADR-0005 Decision 9 name `clock_view` and `clock_writer` as pre-fillable alongside `clock_source` (they are the only way a `ManualClockSource` drives the real frame loop), or should `ManualClockSource` take its writer later?
5. Dependencies 012 and 013 are In Review and 014 In Progress in `EPIC.md`; this suite does not rely on their unfinished parts (it reuses no closing helper), but the lead may want 018 to stay In Review until they close.


## Lead rulings (2026-12-14, at close)

1. **The third list stands.** `start_up_failure` is null on every Boot that goes on and is set only on the failure path, so it is neither Blocked nor not yet built. `_FAILURE_PATH_ONLY` is the right home. Validation 13 and ruling 3 need no change; the test's own list names it.
2. **`world_query` on the set list is right.** Stage 9 builds it now; the story's "leave it null" predates that.
3. **Save and load's writer-order clause gets its own story** now that ADR-0003 is Accepted. It is not part of 018.
4. **No whole-game data factory now.** Reading the shipped JSON is how every whole-game Boot test works, and it is what the game itself loads. ADR-0007 D12's factories serve unit tests. Revisit if the shipped data starts making these tests flaky.
5. **Pre-filling `clock_view` and `clock_writer` with the `ManualClockSource` is accepted.** The source writes through the record's writer, so the three travel together. ADR-0005 Decision 9 should say so at its next amendment; until then this ruling is the record.
6. **Done stands.** Every criterion is met by this suite. Stories 012 and 013 (In Review) and 014 (In Progress) are judged on their own criteria; if one of them changes what Boot builds, this suite's lists fail loudly and are updated there.
