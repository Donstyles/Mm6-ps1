# Story 026: A return to safe ground costs a share by formula 8 but never the last point, and a landing and a return within `fall_merge_time` are charged as one

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

Rule 23 and formula 8: a return to safe ground for `fell_out` or `cannot_stand` costs each Standing hero `return_pct` of the health limit, rounded up, leaving at least 1; `stuck` costs nothing; Down heroes are not called; the reason is `return`. A landing and a return within `fall_merge_time` (1.0 s) of each other cost the larger of the two in all, whichever comes first.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rule 23; formulas 7, 8; AC-35, AC-36, AC-48)
**Requirement**: `TR-hits-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0018 Decision 5: `HitsRules.return_cost` (formula 8, `fall_merge_time`). ADR-0004: charged in `w4_landings`, merge measured on the world clock.
**ADR Version**: ADR-0004 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: none.

**Control Manifest Rules (Feature, Hits)**:
- Required: steps: `charge_landings` in w4_landings. (ADR-0004 D2)

---

## Acceptance Criteria

*From Hits AC-35, AC-36 and AC-48 (rule 23, formula 8):*

- [x] **GIVEN** Aldith at 60 health, Tobin at 4, Corm at 1 and Wenna Down, **WHEN** the party is returned to safe ground with the cause `fell_out`, **THEN** Aldith is left with 43, Tobin with 1, each with the reason `return`, and Corm and Wenna are not called. **WHEN** the cause is `cannot_stand`, **THEN** the same. **WHEN** the cause is `stuck`, **THEN** nobody is called.
- [x] **GIVEN** a landing of 8 m and a return 0.5 s later, **THEN** Aldith loses 22 and then nothing more. **GIVEN** a landing of 5.5 m and a return 0.5 s later, **THEN** she loses 11 and then 6. **GIVEN** the same two 1.5 s apart, **THEN** she loses 11 and then 17.
- [x] **GIVEN** Aldith at full health (108), **WHEN** the party is returned with the cause `cannot_stand` and lands from 8 m 0.5 s later, **THEN** she loses 17 and then 5, leaving 86. **WHEN** instead it lands from 15.5 m 0.5 s after the return, **THEN** she loses 17 and then 91, and is Down. **GIVEN** the same return and an 8 m landing 1.5 s apart, **THEN** she loses 17 and then 22.

---

## Implementation Notes

- The merge window per hero (what was charged and when) lives in `hits_store.gd`. `return_cost` unit cases in `tests/unit/hits/hits_return_cost_test.gd`.

---

## Out of Scope

- Story 027: where in the frame a return is charged and what is announced.

---

## Files

- `src/gameplay/hits/hits.gd`, `src/gameplay/hits/hits_rules.gd`, `src/gameplay/hits/hits_store.gd`
- `tests/unit/hits/hits_return_cost_test.gd`, `tests/integration/hits/hits_return_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_return_test.gd` and `tests/unit/hits/hits_return_cost_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/hits/story-025-a-landing-is-charged-by-formula-7.md`
- Other epics: party-movement-and-view (no stories yet): the return announcement with its cause.
- Unlocks: `production/epics/hits/story-027-where-falls-are-charged-and-what-is-told.md`

---

## Completion Notes

- Built: `HitsRules.return_cost` (formula 8, before its hold), `return_harm` (the hold at `health - 1`), `merged_charge` (`max(0, second_cost - first_cost)`). `Hits._on_returned(cause)` (R, `w4_bodies`) records the return; `charge_landings` charges it in order with the frame's landings: `fell_out` and `cannot_stand` cost each Standing hero formula 8 on `max_health`, held by `PartyStats.health_of(slot)`, reason `return`; `stuck` costs nothing; Down heroes are not called; any other cause is one fault (`return not charged (unknown_return_cause): <cause>`) and nothing charged. The merge window per hero lives in `HitsStore` (`ground_last_kind`, `ground_last_cost`, `ground_last_time`, emptied by `clear()`), measured on the world clock. `return_pct` and `fall_merge_time` were already knobs with limits; no schema change.
- Tests: `tests/unit/hits/hits_return_cost_test.gd` (3), `tests/integration/hits/hits_return_test.gd` (13).
- Seen failing first (stubs): `hits_return_cost_test.gd line 20: ceil(16.2) expected 17, got 0`, `line 21`, `line 27: Aldith at 60: 17, leaving 43 expected 17, got 0`, `line 28`, `line 35/36/37`; `hits_return_test.gd line 89: fell_out: Aldith left with 43 expected 43, got 60`, `line 90: ... Tobin left with 1 expected 1, got 4`, `line 93`, the same three for `cannot_stand`, `line 115: one fault expected 1, got 0`, `line 121: 22 and then nothing more expected [22], got []`, `line 127: 11 and then 6`, `line 133: 11 and then 17`, `line 139/140: 17 and then 5, leaving 86`, `line 146/147: 17 and then 91, Down`, `line 153: 17 and then 22`, `line 161` (one frame), `line 170` (world clock). Passing on empty code and proved by break I: `line 109: stuck: nobody is called`. Added after green and seen failing under break J: `line 181: 9 and then 5 expected [9, 5], got [9, 13]`.
- Deliberate breaks, each caught and restored:
  - E, the window ignored (always merged): `line 133: ... expected [11, 17], got [11, 6]`, `line 153: ... expected [17, 22], got [17, 5]`.
  - F, no merge at all: `line 121: ... got [22, 17]`, `line 127`, `line 139/140: leaving 86 ... got 69`, `line 146: ... got [17, 108]`, `line 161`.
  - G, no last-point hold: `line 90: Tobin left with 1 expected 1, got 0`, `line 91: Corm not called expected 0, got 1`, `line 93`, for both causes.
  - I, `stuck` charged: `line 109: stuck: nobody is called expected 0, got 2`.
  - J, the merge compares amounts taken, not costs: `line 181: 9 and then 5 expected [9, 5], got [9, 13]`.
- Gates (2026-12-14): `bash tests/run.sh tests/unit/hits` 184 passed, exit 0; `tests/integration/hits` 82 passed, exit 0; `tests/unit` 1328 passed, exit 0; `tests/support/selfcheck.sh` exit 0. `tests/integration` 495 passed, 10 failed, exit 1, and `tools/ci/spine_check.sh .` exit 1: every failure is the spine's `[vertex_lighting]` ban tripping on `src/render/shaders/env_ground_light.gdshaderinc` line 9 (a comment naming `vertex_lighting`), an untracked file of the render agent's work in progress (`render_ban_check_test.gd` 6, `spine_check*_test.gd` 4). No Hits file is named. `src/render/` is outside this builder's brief, so it was not touched; the render builder owns the fix.
- Lead ruling needed:
  1. **"Within `fall_merge_time`"** is built as `now - then <= fall_merge_time` on the world clock (time the world is held never counts). The ACs use 0.5 s and 1.5 s, so the edge itself is untested.
  2. **A merge closes the window.** After a landing and a return are charged as one, a third event in the window is charged in full; two landings (or two returns) never merge, and the later one takes the window.
  3. **`stuck` takes part in a merge with cost 0,** as formula 8's merge text reads ("or 0 for the cause `stuck`"). It changes no amount, but it closes an open landing window: a landing, a `stuck` return and a `cannot_stand` return all within 1 s charge the last one in full (held). If `stuck` should leave the window alone, it is a one-line change.
  4. **The window is per hero and only for heroes charged:** a Down hero's window is left as it was. It is not emptied by `party_ready`; story 033's `HitsStore.clear()` empties it.
  5. **Health for the hold** is read through `PartyStats.health_of(slot)` (ADR-0018 Key Interfaces); the limit through `stat_value(hero, &"max_health")`. Both doubles are in `tests/support` (`FakePartyStats.health_of` answers the rig's `RecordingReceivers`).
  6. **A return is not a `Strike`:** the GDD calls it "a direct strike with the reason `return`"; it is charged by direct `take_harm` calls, nothing announced. Story 027 decides what is told.

## Lead rulings (2026-12-14)

1. **"Within" is `<= fall_merge_time`.** Accepted; a boundary test at exactly the knob is owed and is cheap, so story 027 adds it.
2. **A merge closes the window;** a third event is charged in full, and two landings or two returns never merge. Accepted.
3. **`stuck` takes part in a merge with cost 0** and closes an open landing window, as formula 8's merge text reads. Accepted.
4. **The window is per hero,** kept only for heroes charged, cleared by `HitsStore.clear()` (story 033), not by `party_ready`. Accepted.
5. **Health through `PartyStats.health_of`, the limit through `stat_value(max_health)`.** Accepted.
6. **A return is charged by direct `take_harm` calls,** not as a `Strike`. Story 027 decides what is told.
