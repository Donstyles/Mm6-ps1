# Story 004: project.godot pins the physics settings, and their cap equals MAX_FRAME_TIME

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/frame`)
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`frame_time` is the engine's delta, which the engine already caps at `max_physics_steps_per_frame / physics_ticks_per_second` (P4). Pinning both to 60 makes that cap 1.0 s, Game flow's `max_play_step` (formula 4), so the engine and `advance` cut a hitch at the same place. The pins are a file setting, so a unit test is the guard; there is no run-time check. `project.godot` has none of the three pins today.

**GDD**: `design/gdd/game-flow.md` (formula 4: `max_play_step` 1.0 s, "not a design value")
**Requirement**: `TR-frame-004`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`. Serves TR-flow-005's cap.*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: Decision 6 and Guideline 3: `project.godot` pins `physics/common/physics_ticks_per_second = 60`, `physics/common/max_physics_steps_per_frame = 60` and `physics/common/physics_jitter_fix = 0.0`, each with a comment citing ADR-0004; a unit test reads `project.godot` and checks the cap ratio equals `GameFlow.MAX_FRAME_TIME`. `Engine.time_scale` stays 1; physics interpolation stays off.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: P4 measured a 2 s hitch as delta 1.0002 with these pins; P9 measured up to 60 physics ticks after a hitch (0.22 ms median, 0.38 ms worst, nothing simulated). Check the setting names in the 4.7.2 class reference before writing them.

**Control Manifest Rules (Foundation)**:
- Required: `project.godot` pins `physics_ticks_per_second=60`, `max_physics_steps_per_frame=60`, `physics_jitter_fix=0`, and a unit test checks their ratio equals `MAX_FRAME_TIME`. (ADR-0004 D6)
- Forbidden: game code writing a physics setting or `Engine.time_scale`. (ADR-0004 G3, D7)
- Forbidden: runtime `ProjectSettings.set_setting`. (ADR-0005 D1)

---

## Acceptance Criteria

*From ADR-0004 Validation 18 and Guideline 3:*

- [x] **GIVEN** the repository's `project.godot`, **WHEN** the unit test parses it as a `ConfigFile`, **THEN** `physics/common/physics_ticks_per_second` is 60, `physics/common/max_physics_steps_per_frame` is 60, `physics/common/physics_jitter_fix` is 0.0, each with a comment line citing ADR-0004 above it, and `max_physics_steps_per_frame / physics_ticks_per_second` equals `MAX_FRAME_TIME` (1.0); and the same test run against a fixture copy with 8 steps per frame fails.

---

## Implementation Notes

*Derived from ADR-0004 Decision 6 and Guideline 3:*

- Reading `project.godot` is file I/O in a unit test; the manifest allows it here because the file is the thing under test (Decision 6 names this test). Read it with `ConfigFile.load("res://project.godot")`; the fixture copy sits under `tests/fixtures/frame/` with a `.gdignore`.
- `MAX_FRAME_TIME` is `GameFlow.MAX_FRAME_TIME` (story 007 declares it). If this story is built first, the test holds the 1.0 as its expected constant with a comment naming `GameFlow.MAX_FRAME_TIME`, and story 008 switches it to the const.
- Comments in `project.godot`: the editor rewrites the file and may drop `;` comments. If it does, keep the citation in `tests/README.md` beside this test and say so in the test's doc comment (a reading under the owner's standing leave; the record's intent is that the pins are explained where they live).

---

## Out of Scope

- Validation 21 and 22 (deltas on real machines at 60 and 144 Hz, a dragged window): the QA lead's, on real machines.

---

## Files

- `project.godot`
- `tests/unit/frame/frame_physics_pins_test.gd`
- `tests/fixtures/frame/project_eight_steps.godot` (and `.gdignore`)

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/frame/frame_physics_pins_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/frame-loop-and-modes/story-008-game-flow-writes-the-world-step.md` (the shared constant)

---

## Implementation Notes (as built, 2026-12-13)

- Pins added to `project.godot` `[physics]` with `;` comment lines citing ADR-0004. The test holds 1.0 as `EXPECTED_MAX_FRAME_TIME` until `GameFlow.MAX_FRAME_TIME` exists (game-flow story 007/008 switches it). If the editor drops the `;` comments, the citation moves to `tests/README.md` and the test's `_cited` changes. Fixture: `tests/fixtures/frame/project_eight_steps.godot`.
