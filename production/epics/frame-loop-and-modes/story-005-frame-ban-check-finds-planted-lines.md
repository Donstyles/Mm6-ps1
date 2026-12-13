# Story 005: The frame ban check finds a second _process, machine time and engine-timed objects

> **Epic**: Frame loop, clocks and modes
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation (Platform `core/frame`)
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

"When the world clock stops, the whole world holds still at once, without each system needing a pause rule of its own" (EPIC.md, from the GDD). That holds only if nothing in `src/` keeps its own time. This story extends the existing ban check, `tools/ci/spine_check.sh` (Boot story 007), with ADR-0004's list; it does not add a second script. EPIC.md's Definition of Done names it: "`FrameLoop` is the only `_process` in game code, proved by the static check the manifest names".

**GDD**: `design/gdd/game-flow.md` (rule 5; TR-flow-004: "reading machine time anywhere else is a fault")
**Requirement**: `TR-frame-005`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`. Serves TR-flow-004.*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0004 Guideline 1: `FrameLoop` is the only script in `src/` with `func _process`; none has `func _physics_process`. Guideline 4: CI grep in `src/` for `Time\.get_(ticks|unix|datetime|date|time)`, `get_process_delta_time`, `get_physics_process_delta_time`, `Engine\.(get_process_frames|get_physics_frames|get_frames_drawn)`, `\bpaused\s*=`, `time_scale`, `create_tween`, `AnimatedSprite`, `AnimatedTexture`, `call_deferred`, `set_deferred`, `CONNECT_DEFERRED`, `avoidance_enabled\s*=\s*true`, `doppler_tracking`; `\bTIME\b` in `*.gdshader`, `*.gdshaderinc`, `*.tres`, `*.tscn`; `input_name = "time"` in `*.tres`, `*.tscn`; exceptions only in `src/core/frame/` and `src/app/`, with a line saying why. ADR-0013 Decision 7: `Time.get_ticks` only in `src/core/frame/frame_timer.gd`, `Engine.get_physics_frames` there too.
**ADR Version**: ADR-0004 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: both Accepted. ADR-0013 names ADR-0002 (Accepted 2026-12-13), ADR-0003 and ADR-0014 (Proposed) for its rendering, save and figure rows only; this check uses none of them. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: A text check; it cannot see a name built at run time. The `TIME` and VisualShader time-input greps cover shader files that do not exist yet; they pass on an empty set.

**Control Manifest Rules (Foundation)**:
- Forbidden: `_process` outside FrameLoop; `_physics_process` anywhere in `src/`. (ADR-0004 D1)
- Forbidden: machine time in game code (`Time.get_ticks_*`, unix, datetime, `get_process_delta_time`, `Engine.get_*frames*`). (ADR-0004 G4; ADR-0013 D7)
- Forbidden: `create_tween`, `AnimatedSprite*`, `AnimatedTexture`, shader `TIME`, doppler, avoidance. (ADR-0004 D7, G4)
- Forbidden: `call_deferred`/`set_deferred` outside `src/core/frame/` and `src/app/`; `CONNECT_DEFERRED` never. (ADR-0004 D7; ADR-0006 D3)

---

## Acceptance Criteria

*From ADR-0004 Guidelines 1 and 4 and ADR-0013 Decision 7, in the form of Boot story 007's check:*

- [x] **GIVEN** `tools/ci/spine_check.sh` with the frame rules added, **WHEN** it runs on a new planted fixture tree holding one line of each banned form (a second `func _process`, a `func _physics_process`, each machine-time call, `paused =`, `time_scale`, `create_tween`, `AnimatedSprite3D`, `AnimatedTexture`, `call_deferred` outside the two exempt folders, `CONNECT_DEFERRED`, avoidance on, doppler, `TIME` in a `.gdshader`, `input_name = "time"` in a `.tres`, `Time.get_ticks_usec` outside `frame_timer.gd`), on the clean fixture and on the real `src/`, **THEN** each planted line is printed under its own label and the run exits 1, while the clean fixture and the real tree exit 0.

---

## Implementation Notes

*Derived from ADR-0004 Guideline 4:*

- Add the rules to `tools/ci/spine_check.sh` with its existing `check` and `gd_except` helpers; add file sets for `*.gdshader`, `*.gdshaderinc`, `*.tres`, `*.tscn` under `src/` and `assets/`.
- The `_process` rule: every `func _process` in `src/` except `src/core/frame/frame_loop.gd`.
- An exception line in `src/core/frame/` or `src/app/` carries a trailing comment saying why (Guideline 4). The check itself does not parse the reason.
- Extend `tests/integration/spine/spine_check_test.gd` with the new planted fixture (`tests/fixtures/spine/frame_planted/`), as Boot story 007 did for its rules.
- `tests/support/frame_clock.gd` has a `_process`; it is under `tests/`, outside the check.

---

## Out of Scope

- ADR-0006's greps (`.drain(`, `.enter_phase(`, `CONNECT_` flags, `emit_signal(`, `.connect(` outside `src/app/`, the `_on_` text check): `production/epics/events-and-wiring/story-011-event-ban-check-finds-planted-lines.md`.
- Reading `FrameTimer` results outside `src/benchmark/` and `src/debug/frame_overlay.gd`: the measuring-and-budgets epic.

---

## Files

- `tools/ci/spine_check.sh`
- `tests/fixtures/spine/frame_planted/` (planted files, `project.godot`, `.gdignore`)
- `tests/integration/spine/spine_check_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/spine/spine_check_test.gd` (the frame cases), must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-007-ban-check-finds-planted-lines.md` (done), `production/epics/frame-loop-and-modes/story-001-frame-loop-runs-every-phase-in-order.md`
- Unlocks: `production/epics/events-and-wiring/story-011-event-ban-check-finds-planted-lines.md`

---

## Implementation Notes (as built, 2026-12-13)

- Rules added to `tools/ci/spine_check.sh` (no new CI step: the spine step runs it). Labels: `_process outside FrameLoop`, `_physics_process`, `Time.get_ticks outside FrameTimer` (also `Engine.get_physics_frames`), `machine time`, `pause or time scale`, `tween or animated sprite`, `engine deferral`, `CONNECT_DEFERRED`, `avoidance or doppler`, `shader or resource time`. Exempt folders `src/core/frame/` and `src/app/` for all but `_process`, `_physics_process`, the ticks rule and `CONNECT_DEFERRED`. The planted fixture is `tests/fixtures/spine/frame_planted/` (markers F01 to F25).
