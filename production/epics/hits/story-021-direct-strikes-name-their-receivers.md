# Story 021: A direct strike harms the receivers it names, skips one that is Down, and on the party falls on the hero supplied

> **Epic**: Hits, damage and defence
> **Status**: Complete
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

Rule 10: a direct strike names its receivers; distance, angle and sight are not tested, so a wall changes nothing. A named receiver that cannot be harmed (Down) is not called. A direct strike naming the party falls on `one` or `all` by rule 14.

**GDD**: `design/gdd/hits-damage-and-defence.md` (rules 10, 14; AC-17)
**Requirement**: `TR-hits-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0018: The play modules' contracts
**ADR Decision Summary**: ADR-0010 Decision 11: a direct strike's shape field is `receivers: Array[BearerId]`; no world question is asked. ADR-0018 Decision 4: `can_be_harmed` is false for a Down hero.
**ADR Version**: ADR-0010 2026-12-13; ADR-0018 2026-12-13
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `FakeWorldQuery` counts calls: a direct strike makes none.

**Control Manifest Rules (Feature, Hits)**:
- Required: harm reaches a bearer only through the `HarmReceivers` router. (ADR-0018 D4)

---

## Acceptance Criteria

*From Hits AC-17 (rule 10):*

- [ ] **GIVEN** Aldith Down and a wall between the party and everything else, **WHEN** a direct strike of harm 5 to 5 that ignores armour names Aldith and Tobin, **THEN** Tobin loses 5 and Aldith is not called. **WHEN** the same strike names the party and falls on `one`, with the test supplying Corm, **THEN** Corm alone loses 5.

---

## Implementation Notes

- Real Heroes and party for Down; the wall is in the test place only to show it is never asked about (zero rays counted).

---

## Out of Scope

- Story 030: a creature's fall issued as a direct strike. Story 032: poison ticks.

---

## Files

- `src/gameplay/hits/hits.gd`
- `tests/integration/hits/hits_direct_strike_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/hits/hits_direct_strike_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/integration/hits/hits_direct_strike_test.gd` (4 tests)

---

## Dependencies

- Depends on: `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`
- Other epics: heroes-and-party (no stories yet).
- Unlocks: none

## Completion Notes (2026-12-13, Complete)

- No code changed. Rule 10's direct strike, the Down skip (rule 2), rule 14's `one` on the party and the slot order of one strike's downs (`Hits._note_downs`) were all built by stories 007, 010 and 015. The test was written first and passed on its first run, so each case was proved by breaking `hits.gd` on purpose and watching it fail, then restoring the file from a copy (compared byte for byte afterwards).
- Seen failing (deliberate breaks, each caught, each restored):
  - **The Down skip removed** from `_gather_direct` (no `can_be_harmed` / `is_untouchable` check): `line 123: one take harm expected 1, got 2`, `line 124: Aldith, Down, is not called expected 0, got 1`, `line 130: Aldith is not touched (rule 2: Down in an earlier frame) expected 1, got 2`; and in the case naming Aldith alone `line 162: nothing taken expected 0, got 1`, `line 165: expected 0, got 1`. (`line 125: Tobin loses 5 expected 25, got 27` also fired: with Aldith in the list the supplied rolls shift by one.)
  - **A world ray added** at the top of `_gather_direct`: `line 121: no sight ray: a direct strike asks the world nothing expected 0, got 2`, `line 122: no engine query of any kind expected 0, got 2`, and `line 145`, `line 146` in the party case.
  - **The slot-order sort removed** from `_note_downs` (story 015 ruling 5): `line 219: the last Down is the highest slot, not the last named (Corm) expected "hero 3", got "hero 1"`.
  - **`falls_on` ignored** (the party always taking `all`): `line 147: Corm alone expected 1, got 3`, `line 151: slot 2 untouched expected 30, got 27`, `line 151: slot 3 untouched expected 30, got 27`.
- The test, in `HitsTestPlace` over a real `PhysicsWorldQuery`: the party stands at the wall station and the striking stand-in 2.4 m north, behind the wall. A control ray proves the wall cuts the line between them; the query's counts are then zeroed and the strike must make no engine query of any kind. Case 1: harm 5 to 5 ignoring armour, naming Aldith (Down) and Tobin; Tobin loses 5, Aldith has no "take harm" and is not in the hits. Case 2: the same strike naming the party on `one`, the pick supplied as Corm; Corm alone loses 5. Case 3: naming Aldith alone touches nobody, answers `touched = false` and announces no whiff (rule 26). Case 4 (story 015 ruling 5): the world's direct strike names Tobin, Aldith, Wenna, Corm, puts all four Down in the order named, and the shot meeting the party in that frame touches Tobin (the highest slot), not Corm (the last named).
- Lead ruling needed:
  1. **Real Heroes and party is not built** (its epic has no stories). Down here is `RecordingReceivers` health 0, so `can_be_harmed` answers false, which is ADR-0018 Decision 4's contract for a Down hero. The AC's "real Heroes and party" check moves to that epic's first receiver story, or is accepted as the contract test.
  2. **"Aldith is not called"** is read as no "take harm" call on her and no hit in the answer. Hits still asks the router `side_of`, `is_untouchable` and `can_be_harmed` about her; that asking is how she is skipped.
  3. **"The test supplying Corm"** is supplied through the chance stream's pick (index 0 of the Standing slots Corm, Wenna, Tobin), not through cover. Cover would also choose her, but cover is story 006's subject.
  4. **Quality**: the AC's strike rolls quality as the preamble's default strike does, with a solid roll supplied, so "loses 5" is formula 5 at multiplier 1.

## Lead rulings (2026-12-14)

1. **"Down" through `RecordingReceivers` health 0** is ADR-0018 Decision 4's contract for a Down hero, and this story's test is accepted as that contract test. Heroes and party's first receiver story re-proves it with the real party.
2. **"Aldith is not called"** means no "take harm" call and no hit in the answer. The router questions (`side_of`, `is_untouchable`, `can_be_harmed`) are how she is skipped. Accepted.
3. **Corm is supplied through the chance stream's pick**, not cover. Accepted.
4. **The AC-17 strike rolls quality** like the default strike, with a solid roll supplied. Accepted.
