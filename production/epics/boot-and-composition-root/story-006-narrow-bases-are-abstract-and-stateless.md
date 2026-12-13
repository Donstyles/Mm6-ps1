# Story 006: Every narrow base is abstract, stateless and takes no _init parameters

> **Epic**: Boot, state and the composition root
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Everything a test fakes is held as a narrow `@abstract` base. Two traps make the rules load-bearing: a subclass inherits the base's `_init` parameters (so a base with parameters forces them on every fake), and state on a base leaks between fake and real. This story writes the check once, with this epic's bases (`LogSink`, `ChanceSource`), as a list later stories extend when they add a base.

**GDD**: `design/gdd/game-flow.md` (no criterion for code structure)
**Requirement**: `TR-boot-006`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0005 Validation 7.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection
**ADR Decision Summary**: Decision 3: what a test fakes is held everywhere as a narrow `@abstract` base. Rules: no state and no `_init` parameters (P1: a subclass inherits them); the base declares every signal its listeners connect to and every method a holder calls; a second role is an adapter holding `Callable`s of its owner, never the owner in a `var`.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted; the ADR-0003 part (the save, and its bases `SaveWriter`, `CollectStep`) is Blocked and left out of this story's list. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5). Probe P1: `Base.new()` in code is a parse error, but `load("base.gd").new()` makes an abstract instance with no error and its abstract method returns `null`: never load a script by path. Check `Script.is_abstract()` and `get_script_property_list()` against the 4.7.2 class reference before relying on them (VERSION.md: 4.5 to 4.7 are past the model's knowledge).

**Control Manifest Rules (Foundation)**:
- Required: a base is a narrow `@abstract` class: no state, no `_init` parameters, declares its signals and all its methods. (ADR-0005 D3)
- Required: every base a play module holds has a fake in `tests/support/fakes/`. (Test Rules)
- Forbidden: `load`/`preload` of a `.gd` by path. (ADR-0005 D1)
- Guardrail: none.

---

## Acceptance Criteria

*From ADR-0005 Validation Criteria item 7:*

- [x] **GIVEN** the list of narrow bases this epic declares (`LogSink`, `ChanceSource`), **WHEN** each base's script is inspected, **THEN** its `is_abstract()` is true, it declares no `_init` with parameters, and it declares no `var`.

---

## Implementation Notes

*Derived from ADR-0005 Decision 3 and Guideline 4:*

- Reach each script through its `class_name` (for example the script of a `RecordingLogSink` instance's base, or the global class list), never `load("...gd")` (Decision 1 and the ban check, story 007).
- Keep the bases under test in one typed list at the top of the suite, with a comment that every story adding a base (ADR-0005 D3's table: `AppExit`, `ClockSource`, `DataSource`, `WindowSize`, ...) appends it here. The bases of other epics are checked by their own stories' additions, not invented here.
- A base "declares no `var`": no script member variables; constants are allowed (ADR-0005 D1 allows `const`).

---

## Out of Scope

- Bases of other epics (`AppExit`, `ClockSource`, `LoadingTask`, `ModeRequests`, `DataSource`, ...): added to the list by the stories that declare them.
- `SaveWriter`, `CollectStep`, `PlaceTasks`: Blocked until ADR-0003 is accepted (control manifest).

---

## Files

- `tests/unit/app/app_narrow_bases_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/app/app_narrow_bases_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-001-log-records-levels-and-counts-faults.md`, `production/epics/boot-and-composition-root/story-003-seeded-chance-draws-stay-in-range.md`
- Unlocks: None

---

## Implementation Notes (as built, 2026-12-13)

- Bases are reached through a witness instance of a fake that extends each (`RecordingLogSink`, `FixedChance`) and `get_base_script()`, never `load`. `_declared_vars` filters `PROPERTY_USAGE_SCRIPT_VARIABLE`.
- Two self-tests prove the checks can fail (a concrete class with a var and an `_init` parameter). Watched fail: a base given a `var` and an `_init(x)` failed three tests; restored.
