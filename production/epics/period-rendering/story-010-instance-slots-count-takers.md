# Story 010: `InstanceSlots` lets each taker hold instance uniforms only within its share and the total, and says no once, in the log, past either

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`src/render/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3 (first takers: figures and fight cards)
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** `InstanceSlots` built from `instance_uniform_max` 200 and shares figures 24, parts 16, cards 96, **WHEN** `&"cards"` takes 97 times, **THEN** the first 96 answer true and the 97th false with one log line naming `&"cards"`; after one `give_back(&"cards")` the next take answers true; a taker with no share answers false with one log line.
- [ ] **GIVEN** `instance_uniform_max` 40 with shares figures 24 and parts 16 (ADR-0013's case of a cap below 64), **WHEN** figures and parts take their whole shares, **THEN** each take answers true and the 41st take of any taker answers false; `give_back` by a taker holding none logs one fault and changes no count.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-003-render-knobs-checked-at-load.md`
- Unlocks: `production/epics/period-rendering/story-011-app-builds-instance-slots-at-stage-9.md`, `story-024-card-fade-and-the-cap.md`
