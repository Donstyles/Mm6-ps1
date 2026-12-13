# Story 003: SeededChance draws stay in range and master seeds are built from two words

> **Epic**: Boot, state and the composition root
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Every random number in the game comes from a `ChanceSource` handed to its user. `SeededChance` is the real one: one `RandomNumberGenerator` per stream. Its `next_float` must never reach 1.0, which `randf()` does not promise in the way the game needs, and a master seed must fit the 53 bits a JSON number can carry exactly. This story builds the base, the real source, its test double and the pure master-seed builder.

**GDD**: `design/gdd/game-flow.md` (no criterion for chance)
**Requirement**: `TR-boot-003`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0005 Validation 4. It serves TR-hits-015 (injectable chance), whose story is in the hits epic.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection
**ADR Decision Summary**: Decision 7: `next_float()` is `float(rng.randi()) / 4294967296.0`, never `randf()`; `next_int(lo, hi)` is `rng.randi_range(lo, hi)`, inclusive; `master_seed_from(high, low)` takes 21 high bits and 32 low bits, in [0, 2^53 - 1]. Only `src/core/chance/` uses `RandomNumberGenerator`.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Its Depends On names ADR-0003 (Proposed) for the save part only (the master seed kept through a save is Blocked; this story does not touch it), so it is Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: The review's probe: `float(2^32 - 1) / 4294967296.0` is 0.99999999976716936, below 1, while `randi() / 4294967296` with an `int` divisor is always 0. Probe P6: `seed` reads back exactly for 0, 1, 2^53 - 1, -1 and -2^63, and setting it resets the state on the same object. `@abstract` (4.5) for `ChanceSource`.

**Control Manifest Rules (Foundation)**:
- Required: randomness comes only from a handed `ChanceSource`; `next_float` is `float(randi()) / 4294967296.0`, not `randf`. (ADR-0005 D7)
- Required: a base is a narrow `@abstract` class: no state, no `_init` parameters. (ADR-0005 D3)
- Forbidden: `randf`, `randi`, `randomize`, `seed(`, `RandomNumberGenerator.new` outside `src/core/chance/`. (ADR-0005 D7)
- Guardrail: none.

---

## Acceptance Criteria

*From ADR-0005 Validation Criteria item 4:*

- [x] **GIVEN** a `SeededChance` refilled with 12345, **WHEN** it is drawn from, **THEN** `next_float()` over 1,000,000 draws stays in [0, 1), `next_int(1, 3)` returns both 1 and 3 among its draws; and `ChanceStreams.master_seed_from(0xFFFFFFFF, 0xFFFFFFFF)` is 2^53 - 1, `master_seed_from(0x100000, 0)` is 2^52 and `master_seed_from(0, 0)` is 0.

---

## Implementation Notes

*Derived from ADR-0005 Decision 7 and Key Interfaces:*

- `src/core/chance/chance_source.gd`: `@abstract class_name ChanceSource extends RefCounted`, `@abstract func next_float() -> float` ([0, 1)), `@abstract func next_int(lo: int, hi: int) -> int` (inclusive). Unchanged from architecture § 13.3.
- `src/core/chance/seeded_chance.gd`: `class_name SeededChance extends ChanceSource`, `_init(logger: Log)`, `refill(stream_seed: int)` ("ChanceStreams only: sets the seed in place"), `is_seeded() -> bool`. A draw while unseeded logs one fault and returns `0.0` (or `lo`).
- `master_seed_from` is `static func master_seed_from(high: int, low: int) -> int` on `ChanceStreams`: `((high & 0x1FFFFF) << 32) | (low & 0xFFFFFFFF)`. If story 004 is not yet built, create `src/core/chance/chance_streams.gd` with this one static function and `MASTER_SEED_MAX: int = 9007199254740991`; story 004 fills in the rest.
- `tests/support/fakes/fixed_chance.gd`: `FixedChance extends ChanceSource`, the double listed in ADR-0005 D3's table; returns values a test sets.
- The 1,000,000-draw loop asserts work done, never time taken (manifest Test Rules).

---

## Out of Scope

- Story 004: `ChanceStreams` caching, `reseed`, `fresh_master_seed`.
- Story 006: the abstract-base check for `ChanceSource`.

---

## Files

- `src/core/chance/chance_source.gd`
- `src/core/chance/seeded_chance.gd`
- `src/core/chance/chance_streams.gd` (`master_seed_from` and `MASTER_SEED_MAX` only, if story 004 has not made it)
- `tests/support/fakes/fixed_chance.gd`
- `tests/unit/chance/chance_seeded_chance_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/chance/chance_seeded_chance_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-001-log-records-levels-and-counts-faults.md`
- Unlocks: `production/epics/boot-and-composition-root/story-004-chance-streams-cache-and-reseed.md`, `production/epics/boot-and-composition-root/story-006-narrow-bases-are-abstract-and-stateless.md`

---

## Implementation Notes (as built, 2026-12-13)

- `SeededChance` has a private `_logger`; `ChanceStreams` with only `master_seed_from` was created here, and story 004 filled it in.
- `FixedChance` has `floats` and `ints` arrays; it repeats the last value when they run out, and returns 0.0 / `lo` when empty.
- The test needs the global class cache: run `godot --headless --path . --import --quit` after adding a `class_name` file (CI already does).
