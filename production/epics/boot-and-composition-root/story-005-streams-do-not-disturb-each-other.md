# Story 005: A stream's draws are not disturbed by another stream's draws

> **Epic**: Boot, state and the composition root
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

The reason the game has named streams at all is that a draw for a sound or an effect must never change what the next hit rolls. If streams shared one generator, adding a footstep variation would change combat outcomes from the same master seed. This story proves the separation with the two streams that sit closest: `hits` (play) and `fx` (presentation).

**GDD**: `design/gdd/game-flow.md` (no criterion for chance)
**Requirement**: `TR-boot-005`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0005 Validation 3. It serves TR-hits-015.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection
**ADR Decision Summary**: Decision 7: every random number comes from a `ChanceSource` handed to its user; each named stream is its own `SeededChance` over its own `RandomNumberGenerator`, seeded by `StableHash.stream_seed`; play and presentation streams are kept apart so a presentation draw cannot move a play draw.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted; the ADR-0003 part (the save) is not touched here. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Probe P6: two `RandomNumberGenerator`s do not disturb each other.

**Control Manifest Rules (Foundation)**:
- Required: play uses the play stream; presentation uses the presentation stream. (ADR-0005 D7)
- Required: tests are deterministic: no machine time, no unseeded chance. (Test Rules)
- Forbidden: global random functions anywhere in `src/` outside `src/core/chance/`. (ADR-0005 D7)
- Guardrail: none.

---

## Acceptance Criteria

*From ADR-0005 Validation Criteria item 3:*

- [x] **GIVEN** a `ChanceStreams` reseeded with a fixed master seed, with a `hits` play stream and an `fx` presentation stream, **WHEN** 10 draws are taken from `hits` with draws from `fx` taken between them, **THEN** the 10 `hits` draws equal the 10 draws taken from `hits` after the same reseed with no `fx` draws between.

---

## Implementation Notes

*Derived from ADR-0005 Decision 7:*

- No new production code is expected: this is a property of stories 003 and 004. If the test fails, the fix is in `ChanceStreams` or `SeededChance`, never in the test.
- Use `presentation_stream(&"fx", <fixed seed value>)` in the test; the real `fx` seed value is a knobs constant owned by Combat presentation, not this story.
- Reseed between the two runs (`reseed(m)`, draw, `reseed(m)`, draw) so both runs start from the same play state; the presentation stream is not reseeded, which is the point.

---

## Out of Scope

- Story 004: caching, `reseed` faults and kinds.
- The `fx`, `sound.takes` and `hud.idle.*` streams' real seed values: their owners' stories.

---

## Files

- `tests/unit/chance/chance_stream_independence_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/chance/chance_stream_independence_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-004-chance-streams-cache-and-reseed.md`
- Unlocks: None

---

## Implementation Notes (as built, 2026-12-13)

- Watched fail: with a generator shared by every stream (a temporary `static var`), both tests failed; restored.
