# Story 004: ChanceStreams cache by name, reseed in place and refuse bad seeds

> **Epic**: Boot, state and the composition root
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

`ChanceStreams` is built at Boot stage 1 and hands each module its named stream. Play streams (`hits`) restart from the master seed on a new game, a load or "Try again"; presentation streams (`sound.takes`, `hud.idle.1` to `.4`, `fx`) are seeded once and never moved by `reseed`, so a sound or an idle animation never shifts what a hit rolls. Holders keep their stream across every reseed because it is refilled in place (ADR-0005 D5, probe P3).

**GDD**: `design/gdd/game-flow.md` (no criterion for chance)
**Requirement**: `TR-boot-004`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0005 Validation 2. It serves TR-hits-015, TR-sound-010 and TR-hud-007, whose stories are in their own epics.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection
**ADR Decision Summary**: Decision 7: `play_stream(stream_name)` makes a stream unseeded until `reseed`; `presentation_stream(stream_name, seed_value)` makes one seeded at once and never reseeded; both cache by name, and asking for a name already made as the other kind logs a fault and returns the existing stream. `reseed(master_seed)` sets every play stream's seed on the same objects; a seed outside [0, 2^53 - 1] logs a fault and changes nothing.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Its Depends On names ADR-0003 (Proposed); the part resting on it here is the master seed kept through a save (ADR-0005 D7, D9 stage 7), which this story does not build. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Probe P6: two generators do not disturb each other; `seed` resets state on the same object; a restored `state` repeats the sequence. `fresh_master_seed()` is the only call of `randomize()` in the game.

**Control Manifest Rules (Foundation)**:
- Required: play uses the play stream; presentation uses the presentation stream. (ADR-0005 D7)
- Required: one owner per piece of state; injected objects are refilled in place, never replaced. (ADR-0005 D5)
- Forbidden: `randomize`, `RandomNumberGenerator.new` outside `src/core/chance/`. (ADR-0005 D7)
- Forbidden: `static var`. (ADR-0005 D1)
- Guardrail: none.

---

## Acceptance Criteria

*From ADR-0005 Validation Criteria item 2:*

- [x] **GIVEN** a `ChanceStreams` over a `Log` with a `RecordingLogSink`, **WHEN** streams are asked for and reseeded, **THEN** the same name returns the same instance; a play stream drawn before `reseed` logs one fault; `reseed(7)` twice gives the same `hits` sequence; a presentation stream drawn before and after `reseed(7)` is unchanged by it; `reseed(-1)` and `reseed(2^53)` each log a fault and change nothing; a name asked for as both kinds logs a fault; and a reference to a stream taken before `reseed` is the stream that `reseed` refilled.

---

## Implementation Notes

*Derived from ADR-0005 Decision 7 and Key Interfaces:*

- `src/core/chance/chance_streams.gd`: `class_name ChanceStreams extends RefCounted`, `const MASTER_SEED_MAX: int = 9007199254740991`, `_init(logger: Log)`, `play_stream(stream_name: StringName) -> ChanceSource`, `presentation_stream(stream_name: StringName, seed_value: int) -> ChanceSource`, `reseed(master_seed: int) -> void`, `fresh_master_seed() -> int`, `static func master_seed_from(high: int, low: int) -> int` (story 003 may have made the last two lines already).
- A stream's seed is `StableHash.stream_seed(seed_value, stream_name)`; `reseed` calls `SeededChance.refill` on each play stream with `stream_seed(master_seed, its name)`.
- `fresh_master_seed()` draws from a generator that called `randomize()`: `master_seed_from(rng.randi(), rng.randi())`. Not unit-tested (the ADR says so); tests pass a fixed master seed.
- The streams known now (for later stories, not built here): `hits` (play), `sound.takes`, `hud.idle.1` to `hud.idle.4` (seed value the slot), `fx` (presentation). Creature behaviour and Conditions use none.
- "After a load every play stream restarts from the master seed" is the answer in force (Decision 7). Resuming a stream would need ADR-0003; not this story.

---

## Out of Scope

- Story 005: draws of one stream undisturbed by another (Validation 3).
- Story 009: building `ChanceStreams` at Boot stage 1.
- The master seed through a save, and the new-game task's `reseed`: Blocked until ADR-0003 is accepted (control manifest, Blocked Until Accepted).

---

## Files

- `src/core/chance/chance_streams.gd`
- `tests/unit/chance/chance_streams_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/chance/chance_streams_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-002-stable-hash-gives-published-values.md`, `production/epics/boot-and-composition-root/story-003-seeded-chance-draws-stay-in-range.md`
- Unlocks: `production/epics/boot-and-composition-root/story-005-streams-do-not-disturb-each-other.md`, `production/epics/boot-and-composition-root/story-009-boot-stage-1-builds-the-core.md`

---

## Implementation Notes (as built, 2026-12-13)

- Streams are kept in two typed dictionaries (play, presentation). A wrongly-kinded ask logs one fault and returns the existing stream, as the ADR says.
