# Story 018: The whole-game Boot test reaches Title headless with every Milestone 1 service built and held for teardown

> **Epic**: Boot, state and the composition root
> **Status**: Ready
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** `App` set up with a pre-filled `ManualClockSource` and a `MemoryDataSource` holding every Milestone 1 module's data from the factories, **WHEN** it boots headless and frames run, **THEN** Title is on top from the frame after frame 1; walking `Services.get_property_list()`, every object field a Milestone 1 stage builds is set and every other field is one of the named Blocked or not-yet-built fields; its not-yet-built list equals `BootStages.NOT_YET_BUILT` and no field holds a stand-in; every object with `teardown()` is in `built`; every `ModeAsker` handed out is distinct by `is_same`; and no fault is logged.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-013-clean-end-after-teardown.md`, `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md`, `production/epics/boot-and-composition-root/story-017-physics-behaviour-check.md`
- Unlocks: `production/epics/boot-and-composition-root/story-019-export-build-starts-to-title.md`
