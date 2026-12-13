# Story 010: `InstanceSlots` lets each taker hold instance uniforms only within its share and the total, and says no once, in the log, past either

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3 (first takers: figures and fight cards)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

Under Compatibility only so many instances in a scene hold their instance uniforms (255 on llvmpipe and on the owner's card; the others silently draw the default). So the game counts them: at most `instance_uniform_max` (200) at once, shared out as figures 24, travelling parts 16, cards 96 (ADR-0002 Decision 7, Key Interfaces; ADR-0013 Decision 5). A taker refused a slot uses a duplicated material instead (story 024 proves the cards' one draws the same).

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own. Serves `TR-feedback-004` (soft cards hold a slot for their life).
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0002 Key Interfaces: `InstanceSlots` (`src/render/instance_slots.gd`, a `RefCounted` built by App at Boot stage 9 and handed to Figures, the parts' owner and Combat presentation): `take(taker: StringName) -> bool`, false and one log line past the taker's share or the total (the taker then uses the duplicated material); `give_back(taker: StringName) -> void`. Shares are data (`instance_slot_shares`). Guidelines: past the cap a duplicated material, and a debug build warns, naming the caller. ADR-0013 Decision 5: the shares; counts block.
**ADR Version**: ADR-0002 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (no engine call)
**Engine Notes**: none.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: instance uniforms are taken through `InstanceSlots.take` and returned with `give_back`, within `instance_uniform_max` (200) and `instance_slot_shares` (figures 24, parts 16, cards 96); past it, a duplicated material, and a debug build warns naming the caller. (ADR-0002 Key Interfaces, Guidelines)
- Global, Performance Budgets: instance uniforms 200: figures 24, parts 16, cards 96. (ADR-0013 D5)

---

## Acceptance Criteria

*From ADR-0002 Key Interfaces (`InstanceSlots`) and Implementation Guidelines (the cap):*

- [x] **GIVEN** `InstanceSlots` built from `instance_uniform_max` 200 and shares figures 24, parts 16, cards 96, **WHEN** `&"cards"` takes 97 times, **THEN** the first 96 answer true and the 97th false with one log line naming `&"cards"`; after one `give_back(&"cards")` the next take answers true; a taker with no share answers false with one log line.
- [x] **GIVEN** `instance_uniform_max` 40 with shares figures 24 and parts 16 (ADR-0013's case of a cap below 64), **WHEN** figures and parts take their whole shares, **THEN** each take answers true and the 41st take of any taker answers false; `give_back` by a taker holding none logs one fault and changes no count.

---

## Implementation Notes

- The schema (story 003) already refuses shares whose sum is above the total; the total check here guards a hand-built object in tests and any later share.
- The "debug build warns" line is the same log line, at warning level in a debug build; `OS.is_debug_build()` read once in `_init`, not per call.
- No allocation per call; counts held in a small fixed table keyed by the three taker names from the shares.

---

## Out of Scope

- Story 011: App building it at stage 9. Story 024: the cards' duplicated material. Who takes and gives back: Figures (ADR-0014, Blocked), the parts' owner, Combat presentation.

---

## Files

- `src/render/instance_slots.gd`
- `tests/unit/render/render_instance_slots_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/render/render_instance_slots_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/render/render_instance_slots_test.gd`, 7 tests

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-003-render-knobs-checked-at-load.md`
- Unlocks: `production/epics/period-rendering/story-011-app-builds-instance-slots-at-stage-9.md`, `story-024-card-fade-and-the-cap.md`

---

## Completion Notes (2026-12-13)

Complete: both criteria met. App building it at stage 9 is story 011's (lead's, `src/app/`).

- **Built**: `src/render/instance_slots.gd`, `InstanceSlots extends RefCounted`: `InstanceSlots.new(total: int, shares: InstanceSlotShares, logger: Log)`; taker names `FIGURES`, `PARTS`, `CARDS` (`&"figures"`, `&"parts"`, `&"cards"`, the shares' field names); `take(taker) -> bool`, `give_back(taker)`, `held(taker) -> int`, `held_total() -> int`. Counts and shares in two 3-entry `PackedInt32Array`s indexed by a `StringName` compare, so a granted take and a good give back allocate nothing (only a refusal's or a fault's text does). A take is refused (one line naming the taker, `logger.warn` in a debug build, `logger.info` otherwise; `OS.is_debug_build()` read once in `_init`) when the taker holds its share, when `held_total` has reached `total`, or when the name has no share. A give back by a taker holding none, or by a name with no share, is one fault and changes no count.
- **Test**: 7 tests: cards take 96 true, the 97th false with one warning naming `cards`; after one give back the next take is true and nothing is logged; `&"lanterns"` (no share) refused with one line naming it; cap 40 with shares 24, 16, 0: every share granted, then the 41st take by each of the three refused with one line naming it, `held_total` 40; a hand-built record (40 with shares 24, 16, 96, which the schema would refuse) refuses the first card by the total; parts giving back while holding none is one fault, counts unchanged; a no-share name giving back is one fault.
- **Seen failing first**: `Parse Error: Could not find type "InstanceSlots" in the current scope`; then against a stub (`take` always true, `give_back` empty): 0 passed, 7 failed (`line 57: the 97th answers false`, `line 42: one log line expected 1, got 0`, `line 114: cards hold none of their 96, but the total is full`, `line 126: one fault expected 1, got 0`, `line 72: expected 96, got 0`). Broken on purpose after green, each caught then restored: no total check (`line 114`, `line 116: expected 0, got 1`); share check off by one (`line 72: expected 96, got 97`); give back below zero (`line 128: parts still hold none expected 0, got -1`); refusals at note level (`line 45: a warning in a debug build expected 1, got 0`); the line not naming the taker (`line 46: the line names figures: ...`).
- **Deviations, Lead ruling needed**: (1) A take by a name with no share is the same refusal line (warning in debug), not a fault; a give back by one is a fault, as the criterion says for a taker holding none. A typo'd taker name therefore shows as a warning, not a fault. (2) In a release build the refusal is an info line (the story's "the same log line, at warning level in a debug build"); only the debug level is tested (the test run is a debug build). (3) `held` and `held_total` are additions for tests and a later debug view.
- **App line for story 011 (lead)**: at Boot stage 9, `services.instance_slots = InstanceSlots.new(knobs.instance_uniform_max, knobs.instance_slot_shares, logger)` where `knobs` is the `RenderKnobs` read at stage 2.
- **Run result: N/A**: no taker exists yet (Figures Blocked; cards are story 024).


## Lead rulings (2026-12-13)

1. **A take by a name with no share** gets the ordinary refusal line, not a fault: a refused take is already reported, and the share table is data.
2. **A give back by an unknown name, or by a taker holding none,** is a fault: it is a bookkeeping bug in the taker.
3. **Log level:** testing the debug-build level only is accepted; the release level is one `if` on `OS.is_debug_build()` and is read in review.
4. **App line** (`services.instance_slots = InstanceSlots.new(knobs.instance_uniform_max, knobs.instance_slot_shares, logger)`) lands with story 011, which owns the Boot stage 9 render placements.
