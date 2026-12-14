# Story 009: Nothing hidden: `list_stat` gives the base, every modifier with its label, value, source and stack key, whether each counts, and the final value

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 17: for any stat of any bearer, this system can list the base, every modifier with its label, value and source, whether each counts or is ignored under rule 15, and the final value; the hero sheet (32) shows it; no modifier may be added without a label. ADR-0018 Decision 3 item 4: `list_stat(bearer, stat_name, out: StatListing) -> bool`, false for an unknown bearer or stat; entries in the order added.

**GDD**: `design/gdd/heroes-and-party.md`, rule 17; AC-19.
**Requirement**: `TR-party-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 3 item 4; Key Interfaces `StatListing`, `ModifierEntry`; Validation 3)
**ADR Decision Summary**: The caller owns the `StatListing`; H&P clears and fills it; each entry is a `ModifierEntry` with `counted`.
**ADR Version**: ADR-0018 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: `StatListing.entries` is `Array[ModifierEntry]`; filling it must not hand out the book's own entries (copies, so a caller keeping the listing never sees the book change under it; Decision 2's "a callee never keeps an `out` record").

**Control Manifest Rules (Core, Play module contracts)**:
- Required: the caller owns `out` records and reuses them; the callee clears before filling and never keeps one. (ADR-0018 D2, G4)

---

## Acceptance Criteria

- [ ] **GIVEN** the hero of story 007's first criterion (natural Brawn 18, flat +3, percents +10 and +15 on one key, percent -25), **WHEN** `list_stat` is asked for `brawn`, **THEN** it answers true and the listing holds base 18, stat_min 1, stat_max 99, step 1, four entries in the order added, each with its label, value, source system, source item and stack key, three marked counted and the +10 marked ignored, and final 19. (AC-19; Validation 3)
- [ ] **GIVEN** a listing already filled for another stat, **WHEN** it is reused for `grit`, **THEN** it holds only `grit`'s entries; **GIVEN** an unknown stat or a removed creature bearer, **THEN** `list_stat` answers false, logs one fault and leaves the listing cleared.
- [ ] **GIVEN** a hundredths stat (`party_walk_speed` with a percent +30 from `actions`), **THEN** the listing gives base 5.0, the entry 30, and final 6.5, each as the stat's shown value (not in hundredths).
- [ ] **GIVEN** a change list whose ADD has an empty label, **THEN** it is refused (`no_label`, story 006) and no listing ever shows an entry without a label. (AC-19 second half)

---

## Implementation Notes

- `list_stat` is a query: no announcement, accepted in every party state for the party and creature bearers; for a hero bearer in No party it answers false with one fault.
- `base` is the stat's base before modifiers (the natural value for an attribute; formula 3 or 4's base for a limit; `per_edge` times edge; the constant; the creature's given base).

---

## Out of Scope

- The hero sheet that shows it (system 32, not designed); the HUD.

---

## Files

- `src/party/heroes_and_party.gd` (`list_stat`)
- `tests/unit/party/party_listing_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: a listing kept by the test and the book then changed: the kept listing is unchanged; a stat with no modifiers lists base, no entries and the final.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_listing_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-007-stack-keys-and-the-combining-rule.md`
- Unlocks: None in this epic (the hero sheet, system 32, when designed)
