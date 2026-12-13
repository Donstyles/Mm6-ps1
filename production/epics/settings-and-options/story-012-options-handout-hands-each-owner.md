# Story 012: The OptionsHandout hands every owner its options once at the end of Boot, and each change only to its owner

> **Epic**: Settings and the options file
> **Status**: Complete
> **Layer**: Foundation (App's `OptionsHandout`, `src/app/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Owners never hold Settings, and Settings names no owner class. App's `OptionsHandout` is the one listener of `options_changed`: it builds the owner's typed record with the owner's static `from_options(view)` and hands it through `set_options`, which only stores (ruling 24). `hand_all()` at the end of Boot stage 10 is what makes "every owner holds its values before frame 1" true (boot story 014 calls it).

**GDD**: `docs/architecture/adr-0015-settings-and-the-options-file.md` (serves TR-hud-021, TR-movement-014, TR-feedback-019)
**Requirement**: `TR-settings-012`
*Registered 2026-12-13 by /create-stories; text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0015 Validation 13.*

**ADR Governing Implementation**: ADR-0015: Settings and the options file; ADR-0005: State and dependency injection (Decision 3 rule 4: Callables of methods only)
**ADR Decision Summary**: `OptionsHandout._init(view, input_set, kit_set, hud_set, sound_set, feedback_set, flow_set, movement_set, logger)`; `hand_all()` calls each owner once; `_on_options_changed(owner)` reads the view and hands only that owner (`ui` goes to the kit and to Combat presentation for `interface_motion`) (Decision 8).
**ADR Version**: ADR-0015 2026-12-13; ADR-0005 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (Foundation)**:
- Required: options reach an owner only through App's `OptionsHandout` calling its `set_options`, which only stores. (ADR-0015 D8)
- Forbidden: no owner holds Settings or `OptionsView`. (ADR-0015 D8, G6)

---

## Acceptance Criteria

*From ADR-0015 Validation 13:*

- [ ] **GIVEN** an `OptionsHandout` over `FixedOptions` with seven recording `Callable`s, **WHEN** `hand_all()` runs, then `options_changed(&"ui")`, then `options_changed(&"movement")` are emitted, **THEN** `hand_all` calls each of the seven exactly once; `ui` calls the kit's and Combat presentation's slots only; `movement` calls Movement's slot only; an unknown owner slug logs one fault and calls nothing; and every record handed was built from the view's values at the time of the call.

---

## Implementation Notes

- `src/app/options_handout.gd`. Owners whose classes do not exist yet (Hud, Sound, CombatPresentation, Movement) are `Callable()` slots at Milestone 1, listed in `BootStages.NOT_YET_BUILT` (boot story 014's ruling); a call on an empty slot is skipped, not a fault.
- `FeedbackOptions` and `ViewOptions` are their owners' (Key Interfaces); this test builds records through test `from_options` stand-ins.

---

## Out of Scope

- Boot story 014: calling `hand_all` at the end of stage 10.
- Each owner's `from_options` and `set_options`: their epics (input story 006 has `InputOptions.from_options`).

---

## Files

- `src/app/options_handout.gd`
- `tests/unit/app/app_options_handout_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Completion Notes

**Seen failing first**: `BROKEN res://tests/unit/app/app_options_handout_test.gd: the suite does not load` (no `OptionsHandout`); after the first build `FAIL test_hand_all_calls_each_of_the_seven_exactly_once` with `got ... [&"feedback", &"feedback", &"flow", ...]` (feedback was handed twice), fixed.
**Built**: `src/app/options_handout.gd`. Built owners' records come from their own `from_options` (`InputOptions`, `SoundOptions`); the kit gets its four values and Combat presentation its record on `ui`; Hud gets `aim_mark`, Flow the bool. `FeedbackOptions` and `ViewOptions` do not exist, so the handout has two public builder `Callable`s, `feedback_from_options` and `movement_from_options`, empty until those owners land (App sets them to `FeedbackOptions.from_options` / `ViewOptions.from_options`); a slot with an empty builder is skipped. `listen()` connects `options_changed`.
**Owed**: nothing in `src/app/` was edited. Boot has no stage 10 yet (boot story 014): it must build the handout over Settings, call `hand_all()` at the end of stage 10, and stage 11's `wire_options_handout` (named in `wiring_catalogue.gd`, absent from `wiring.gd`) must call `listen()`. Hud, Sound, CombatPresentation and Movement slots are `Callable()` until built and belong in `BootStages.NOT_YET_BUILT` (not present in `boot_stages.gd` today).

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/app/app_options_handout_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: tests/unit/app/app_options_handout_test.gd (9 tests)

---

## Dependencies

- Depends on: `production/epics/settings-and-options/story-010-options-changed-only-from-the-step.md`
- Unlocks: `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md`

### Lead rulings (2026-12-13)

- The two public builder Callables (`feedback_from_options`, `movement_from_options`) stand until `FeedbackOptions` and `ViewOptions` exist; an empty builder skips its slot without a fault.
- Owed to boot story 014: build the handout over Settings, call `hand_all()` at the end of stage 10, add `wire_options_handout` to `wiring.gd` calling `listen()`, and list the unbuilt slots in a `BootStages.NOT_YET_BUILT` list.
- The trailing-NUL check (story 006) is owed as a real-disk test through `UserSettingsDisk`.
