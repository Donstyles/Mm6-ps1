# Story 007: The ban check finds every planted line and passes a clean tree

> **Epic**: Boot, state and the composition root
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The whole composition-root design (no autoloads, no lookup, no global state, chance only from handed streams) holds only if something stops the first shortcut. ADR-0005 makes that a text check run in CI, `tools/ci/spine_check.sh`, grown from the probe's `spine_grep.sh`. Its Migration Plan puts it in the first stories, beside `Log` and `ChanceStreams`, so it is written into this epic (a scope choice noted in EPIC.md: no other epic owns it). It is typed Integration because its test runs the script over fixture trees on disk, which a unit test may not touch.

**GDD**: `design/gdd/game-flow.md` (no criterion for code checks)
**Requirement**: `TR-boot-007`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0005 Validation 6.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection
**ADR Decision Summary**: Decision 1 and Guideline 1: CI must run `tools/ci/spine_check.sh` and fail on autoloads, singleton and root lookups, group lookups, root reach outside `src/app/` and `src/settings/`, `static var`, `set_meta`, run-time `ProjectSettings.set_setting`, loading a `.gd` by path, static `Log.` calls, `print` outside `src/core/log/`, global random calls outside `src/core/chance/`, `ClockWriter.new(` outside `src/app/`, the Settings names outside their folders, `PartyViewSource` outside its four folders, and a `project.godot` without `debug/gdscript/warnings/untyped_declaration=2`. A bare `get_viewport()` call stays allowed.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted; the ADR-0003 part is not touched here. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Probe P5: the check found all 26 planted lines and nothing in a clean tree where App and Settings reach the root and an input reader calls `get_viewport().set_input_as_handled()` and `gui_get_focus_owner()` (re-run 2026-12-13 after narrowing). ADR-0018's probe (`prototypes/adr-probes/adr-0018/p2/`): `untyped_declaration=2` makes `var a = []` a parse error; `exclude_addons` stays on.

**Control Manifest Rules (Foundation)**:
- Required: `project.godot` sets `debug/gdscript/warnings/untyped_declaration=2`. (ADR-0005 G1)
- Forbidden: every pattern in the ADR Decision Summary above (ADR-0005 D1, D7, D8; ADR-0015 G6; ruling 26).
- Required: CI runs the test suite on every push and PR; never disable a failing check to pass CI (coding standards, CI/CD Rules).
- Guardrail: none.

---

## Acceptance Criteria

*From ADR-0005 Validation Criteria item 6:*

- [x] **GIVEN** `tools/ci/spine_check.sh`, **WHEN** it is run over a fixture tree holding one planted line for each banned pattern of Guideline 1, and over a clean fixture tree that holds App and Settings reaching the root and ADR-0009's `get_viewport().set_input_as_handled()`, **THEN** it reports every planted line and exits non-zero on the first tree, and reports nothing and exits 0 on the clean tree.

---

## Implementation Notes

*Derived from ADR-0005 Guideline 1 (the pattern list is there in full; copy it, do not paraphrase it):*

- Start from `prototypes/adr-probes/adr-0005/spine_grep.sh` (P5); the probe's planted and clean trees are the model for the fixtures.
- It is a text check: a match in a string or a comment fails too, and the line is rewritten. What it cannot see (a script held in a variable and constructed, global state reached another way) is code review's.
- It also fails when `project.godot` lacks `debug/gdscript/warnings/untyped_declaration=2`. Add that line to `project.godot` in this story, with `exclude_addons` left on, and check `src/` and `tests/` still parse (`tests/run.sh` passes).
- Add a CI step to `.github/workflows/tests.yml` that runs the script on the real tree and fails the job on a non-zero exit.
- Fixture trees go under `tests/fixtures/spine/` (not `*_test.gd`, so the runner never runs them, as `tests/support/fixtures/` already does for the runner's own selfcheck).
- The suite runs the script with `OS.execute("bash", [...])` and reads its exit code and output.

---

## Out of Scope

- ADR-0006's own CI greps (`emit_signal(`, `CONNECT_`, `.drain(`): the events-and-wiring epic.
- ADR-0007's CI greps (`JSON.parse_string`, `tr(`, `_sealed`): the data-and-text epic.

---

## Files

- `tools/ci/spine_check.sh`
- `.github/workflows/tests.yml` (one CI step)
- `project.godot` (`debug/gdscript/warnings/untyped_declaration=2`)
- `tests/fixtures/spine/planted/` and `tests/fixtures/spine/clean/`
- `tests/integration/spine/spine_check_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/spine/spine_check_test.gd`, must exist and pass under `bash tests/run.sh`; the CI step must run on the real tree.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: None
- Unlocks: None (every later story's code must pass it)

---

## Implementation Notes (as built, 2026-12-13)

- `tools/ci/spine_check.sh [root]` grown from the P5 probe; adds the `[untyped_declaration]` check, the Settings-names and `PartyViewSource` folder rules. The options screens' owner's factory file (ADR-0015) has no path yet, so it is not exempted: add it when that file exists.
- Probe bug found and fixed: `get_tree().get_root()` was never matched (a `\b` after `)`). Planted line P28 caught it; watched fail with the old pattern, then pass.
- Fixtures: `tests/fixtures/spine/{planted,clean,no_untyped}` each with `.gdignore` (so the editor never parses the deliberate violations). 46 planted lines marked `# P01`..`# P46`; exempt-folder lines marked `# OK` must not be reported.
- `project.godot` now has `[debug] gdscript/warnings/untyped_declaration=2`. Existing untyped `for` loops in `src/` and `tests/` were typed to satisfy it.
- CI step "Check the spine bans" added to `.github/workflows/tests.yml` before the suite.
