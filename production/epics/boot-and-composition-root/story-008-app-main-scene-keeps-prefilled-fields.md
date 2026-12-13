# Story 008: App is the only node of the main scene and keeps a pre-filled field

> **Epic**: Boot, state and the composition root
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

This story stands up the composition root itself: `src/app/app.tscn` holding only `App`, set as the main scene, the typed `Services` record, and the stage runner whose one rule is that a stage builds a field only if it is still null. That rule is what lets a whole-game test hand App a fake log sink, clock source or data source and have Boot build the rest around it. The first stage line built here is the log (stage 1's first two fields); story 009 adds the rest of stage 1.

**GDD**: `design/gdd/game-flow.md` (Boot mode: "by itself" at launch, rule 11a)
**Requirement**: `TR-boot-008`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0005 Decisions 1 and 9.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection
**ADR Decision Summary**: Decision 1: `project.godot` has no `[autoload]` section; the main scene `src/app/app.tscn` holds only `App` (`extends Node`). Decision 9: `App._ready()` runs `BootStages` into one `Services` record; a stage builds a field only if it is still null; every module with `teardown()` is appended to `Services.built` as it is built; a test may pre-fill only the fields typed on a narrow base (`log_sink`, `app_exit`, `clock_source`, `data_source`, World structure's file source, `world_query`, `nav_query`) through the optional `App.setup(prefilled)` before `add_child`.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Its Depends On names ADR-0003 (Proposed); the fields resting on it (`world_state`, `save_file`, `save_and_load`) are not declared by this story. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Probe P2: a `Node` with `_init(p)` dropped from a packed scene loses its script, so App takes `setup(prefilled)` before `add_child`, never `_init` parameters. Probes P7, P8 used a main scene and `--fixed-fps 60`.

**Control Manifest Rules (Foundation)**:
- Required: the main scene `src/app/app.tscn` holds only App; App builds everything in Boot stages 1 to 13 into one `Services` record. (ADR-0005 D1, D9)
- Required: a Node takes its dependencies in `setup(...)` before `add_child`, sets `_set_up` and checks it in `_ready`. (ADR-0005 D2)
- Required: adding a module means a `Services` field, its stage line and its append to `built`. (ADR-0005 G13)
- Forbidden: an `[autoload]` section; a Node declaring `_init` with parameters. (ADR-0005 D1, D2)
- Guardrail: start-up budgets cover App's work (ADR-0013 D4 row 14, D6: start-up 3 s target, 10 s ceiling).

---

## Acceptance Criteria

*From ADR-0005 Decision 9 ("a stage builds a field only if it is still null"; "what a test may pre-fill") and Decision 1:*

- [x] **GIVEN** `App` set up with a `Services` whose `log_sink` is a `RecordingLogSink` and added to the tree, **WHEN** its Boot stages run, **THEN** `services().log_sink` is that same sink, `services().logger` is set and writes to it, and a second App launched with no pre-filled record builds a `ConsoleLogSink` of its own; and `project.godot` names `res://src/app/app.tscn` as `run/main_scene` and has no `[autoload]` section.

---

## Implementation Notes

*Derived from ADR-0005 Decisions 1, 2, 9 and Key Interfaces:*

- `src/app/services.gd`: `class_name Services extends RefCounted`, typed fields, all null until a stage builds them, and `var built: Array[Object] = []`. **Declare only the fields whose classes exist**: a field typed by a class not yet written is a parse error. Each later story adds its own field (Guideline 13). The full list is in ADR-0005 Key Interfaces; the fields of ADR-0003 and ADR-0014 parts are never added while those records are Proposed (ADR-0002's parts were unblocked when it was accepted on 2026-12-13; their fields come with their own stories).
- `src/app/app.gd`: `class_name App extends Node`; `setup(prefilled: Services)` (optional, before `add_child`); `_ready()` runs the stages; `services() -> Services` ("for the wiring test").
- `src/app/boot_stages.gd`: one method per stage; each line builds a field only if it is still null. This story writes stage 1's first line: `log_sink` (a `ConsoleLogSink` if null), then `logger = Log.new(log_sink)`.
- `src/app/app.tscn`: one node, `App`. Every service Node is made in code by App, never placed in the scene (architecture § 5.1).
- `project.godot`: set `run/main_scene` and remove the comment that says it is deliberately unset (App is the scene that comment waits for).
- App is exempt from the layer rule; nothing depends on it (Decision 1).

---

## Out of Scope

- Story 009: the rest of stage 1 (`AppExit` adapter, clocks, Deferrer, chance streams, `auto_accept_quit`).
- Stories 010, 011, 014: stages 2 to 6, 11 to 13, and stage 10's Sound and kit parts.
- Stage 7, stage 10 (a), (b), (d), (e): no story is written for them yet. The parts resting on ADR-0003 and ADR-0014 are Blocked until those records are accepted (control manifest); the parts resting on ADR-0002 (stage 10 (b), and its parts of (d) and (e)) were unblocked on 2026-12-13, when ADR-0002 was accepted.

---

## Files

- `src/app/app.tscn`
- `src/app/app.gd`
- `src/app/services.gd`
- `src/app/boot_stages.gd`
- `project.godot` (`run/main_scene`)
- `tests/integration/app/app_prefilled_services_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_prefilled_services_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-001-log-records-levels-and-counts-faults.md`
- Unlocks: `production/epics/boot-and-composition-root/story-009-boot-stage-1-builds-the-core.md`

---

## Implementation Notes (as built, 2026-12-13)

- `Services` declares only `log_sink`, `logger` and `built` here; later stories add their fields. `BootStages.stage_1` builds a field only if null. `run/main_scene` set; `app.tscn` is one `App` node with no uid line (the editor assigns it).
