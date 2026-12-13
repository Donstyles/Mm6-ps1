# Story 002: StableHash gives the published FNV-1a 64 values

> **Epic**: Boot, state and the composition root
> **Status**: In Review (implemented, pending review)
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Every chance stream's seed is derived from the master seed and the stream's name by a hash the project owns, because `String.hash()` is not promised stable across engine versions (architecture § 9). If the hash drifts, the same master seed stops giving the same draws, and a saved game would play out differently after an upgrade. This story builds that pure hash and pins it to published test vectors.

**GDD**: `design/gdd/game-flow.md` (the epic's GDD; it states no criterion for seeds)
**Requirement**: `TR-boot-002`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is ADR-0005 Validation 1. It serves TR-hits-015, TR-sound-010 and TR-hud-007, whose stories live in their own epics.*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection
**ADR Decision Summary**: Decision 7: a stream's seed is `StableHash.stream_seed(seed_value, stream_name)`: FNV-1a 64 over the 8 bytes of `seed_value` (`PackedByteArray.encode_s64`) then the name's UTF-8 bytes, a signed 64-bit `int`, so every bit of a 53-bit seed enters the hash and `RandomNumberGenerator.seed` takes the result exactly.
**ADR Version**: 2026-12-12
**ADR status check**: Accepted. Its Depends On names ADR-0003 (Proposed) for the save part only; this story builds none of it, so it is Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Probe P6: an `int` multiply wraps modulo 2^64 in GDScript, and FNV-1a 64 written that way gave the published values. `static func` is allowed here because it is pure arithmetic (ADR-0005 D1).

**Control Manifest Rules (Foundation)**:
- Required: `StableHash` is FNV-1a 64. (ADR-0005 D7)
- Forbidden: a `static func` that is not pure arithmetic; `static var`. (ADR-0005 D1)
- Forbidden: a parameter named `seed` or `name` (use `seed_value`, `stream_name`). (ADR-0005 D2)
- Guardrail: none.

---

## Acceptance Criteria

*From ADR-0005 Validation Criteria item 1:*

- [x] **GIVEN** `StableHash`, **WHEN** `fnv1a64` hashes the UTF-8 bytes of `""`, `"a"` and `"foobar"`, **THEN** it returns 0xcbf29ce484222325, 0xaf63dc4c8601ec8c and 0x85944171f73967e8 as signed `int`s; and `stream_seed` gives different results for seeds 2^53 - 1 and 2^53 - 2 with the same name, and for names `hits` and `hits2` with the same seed.

---

## Implementation Notes

*Derived from ADR-0005 Decision 7 and Key Interfaces:*

- `src/core/chance/stable_hash.gd`: `class_name StableHash extends RefCounted`, `static func fnv1a64(bytes: PackedByteArray) -> int`, `static func stream_seed(seed_value: int, stream_name: StringName) -> int`.
- `stream_seed`: 8 bytes of `seed_value` by `PackedByteArray.encode_s64`, then `String(stream_name).to_utf8_buffer()`, both fed to `fnv1a64`.
- FNV-1a 64: offset basis 0xcbf29ce484222325, prime 0x100000001b3; for each byte, xor then multiply. GDScript `int` is signed 64-bit and its multiply wraps (P6); write the constants so they parse as the signed value.
- The test compares against the three vectors as signed `int`s (the hex literals above, read as 64-bit two's complement).

---

## Out of Scope

- Story 003: `SeededChance` and `master_seed_from`.
- Story 004: `ChanceStreams`, which calls `stream_seed`.

---

## Files

- `src/core/chance/stable_hash.gd`
- `tests/unit/chance/chance_stable_hash_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/chance/chance_stable_hash_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing (`bash tests/run.sh`, 2026-12-13)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/boot-and-composition-root/story-004-chance-streams-cache-and-reseed.md`

---

## Implementation Notes (as built, 2026-12-13)

- The three published values are written as signed decimals in the test: a hex literal above 2^63 saturates to INT_MAX in GDScript and does not read as two's complement. `StableHash` uses the signed offset basis -3750763034362895579 for the same reason.
