# Story 009: Nothing hidden: `list_stat` gives the base, every modifier with its label, value, source and stack key, whether each counts, and the final value

> **Epic**: Heroes and party
> **Status**: Complete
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

- [x] **GIVEN** the hero of story 007's first criterion (natural Brawn 18, flat +3, percents +10 and +15 on one key, percent -25), **WHEN** `list_stat` is asked for `brawn`, **THEN** it answers true and the listing holds base 18, stat_min 1, stat_max 99, step 1, four entries in the order added, each with its label, value, source system, source item and stack key, three marked counted and the +10 marked ignored, and final 19. (AC-19; Validation 3)
- [x] **GIVEN** a listing already filled for another stat, **WHEN** it is reused for `grit`, **THEN** it holds only `grit`'s entries; **GIVEN** an unknown stat or a removed creature bearer, **THEN** `list_stat` answers false, logs one fault and leaves the listing cleared.
- [x] **GIVEN** a hundredths stat (`party_walk_speed` with a percent +30 from `actions`), **THEN** the listing gives base 5.0, the entry 30, and final 6.5, each as the stat's shown value (not in hundredths).
- [x] **GIVEN** a change list whose ADD has an empty label, **THEN** it is refused (`no_label`, story 006) and no listing ever shows an entry without a label. (AC-19 second half)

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
**Status**: [x] `tests/unit/party/party_listing_test.gd`, 11 tests, passing (2026-12-14)

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-007-stack-keys-and-the-combining-rule.md`
- Unlocks: None in this epic (the hero sheet, system 32, when designed)

## Builder notes (2026-12-14, gameplay-programmer)

Built: `HeroesAndParty.list_stat` now fills `StatListing.entries` with a copy (`PartyRules.copy_entry`, story 008) of every modifier on the stat in the order added, `counted` as rule 15 last marked it. The rest of the listing (bearer, stat, base, limits, step, final, the cleared `out` and the one fault) was built with story 004 and is now tested.

Decisions made under the owner's standing approval (each may be struck):

1. **Copies, both ways**: the listing never holds the book's entries, so a caller keeping or writing a listing never changes the book, and the book changing never changes a kept listing (tested both ways; story 008's swap-in also makes new entries on every accepted list).
2. **Values as shown**: base, limits, step and final are the stat's shown values (`StatDef.value_of`); an entry's value is as the source gave it (a percent whole, a flat in the stat's step), which is already the shown value. `step` is `StatDef.step_size()` (1.0 or 0.01).
3. **Base by kind** (the story's note): natural value, formula 3 or 4's base on the final attribute (so a Grit ring moves `max_health`'s base, and the ring is listed under Grit, not under the limit), `per_edge` times the edge of the final attribute, the constant. A creature's base comes with story 015.
4. **"A removed creature bearer"** is tested as a creature never made (`for_creature(7)`): the book does not tell the two apart, and `add_creature_bearer` is story 015's. Story 015 should add the made-then-removed case.
5. In No party a hero is refused (false, one fault) and the party bearer is listed (epic lead ruling 1).
6. No text rows: the listing carries label keys; the hero sheet (system 32) turns them into words.

Deliberate breaks (each seen failing, then restored): the book's own entries handed out (1 fails, after the copy test was reordered to write the listing before the book changed: the first version did not catch it, because story 008's swap-in already replaced the book's entries); entries of every stat listed (2 fail); `counted` not copied (1 fails); `out` not cleared before the checks (3 fail); base given in steps (2 fail).

Test runs (2026-12-14): `bash tests/run.sh party` 280 passed, 0 failed, 14 suites; `movement` 251 passed; `hits` 359 passed; `app` 204 passed; `bash tools/ci/spine_check.sh .` exit 0.

Lead ruling needed: none.

## Lead rulings (2026-12-14, after build)

1. The builder's decisions are accepted as recorded in Builder notes.
2. `PartyRules.check_list(book, changes, catalogue: Array[Dictionary], heroes_open: bool, tuning, out) -> Dictionary[String, Array]` is accepted. ADR-0018's Key Interfaces are amended to match at its next revision (a list can name heroes, the party and creatures, so the catalogue is indexed by bearer kind; `no_party` is judged in list order; the checked copy is returned for the swap).

Status: Complete.
