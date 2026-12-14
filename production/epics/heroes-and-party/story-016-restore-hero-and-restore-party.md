# Story 016: `restore_hero` and `restore_party` fill pools to their limits, raising a Down hero, announce only what changed, and take away no modifier

> **Epic**: Heroes and party
> **Status**: Complete
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 21: "Restore hero" fills one hero's health and mana to their limits, which also raises a Down hero; "restore party" does it for all four. They exist for system 15 (rest and return); they take away no modifier. Game flow's "Try again" does not call them (ruling R69; it rebuilds the party, story 022). ADR-0018 Decision 3: both stay on the concrete `HeroesAndParty` until 15 is designed.

**GDD**: `design/gdd/heroes-and-party.md`, rule 21; Edge Cases ("restore hero" on a full Standing hero); AC-24.
**Requirement**: `TR-party-005` (pools written only here)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 3; Key Interfaces `restore_hero`, `restore_party`)
**ADR Decision Summary**: Two concrete commands for system 15, each a pool change per pool, announced in rule 19's order.
**ADR Version**: ADR-0018 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: none.

**Control Manifest Rules (Core, Heroes and party)**:
- Required: an owner makes its state final, sets `_announcing`, emits the burst. (ADR-0006 D6)

---

## Acceptance Criteria

- [x] **GIVEN** the first party with slot 1 Down, slot 2 at 46 of 92 health (Hurt), slot 3 full, slot 4 full health with 10 of 66 mana, and three modifiers on each, **WHEN** `restore_party(&"rest")` is called, **THEN** every pool is at its limit and the announcements are exactly: slot 1 `health_changed` (0 to 108), `band_changed` (Down to Whole), `hero_raised`; slot 2 `health_changed` (46 to 92), `band_changed` (Hurt to Whole); slot 4 `mana_changed` (10 to 66); nothing for slot 3; every modifier remains. (AC-24)
- [x] **GIVEN** a Standing hero with full pools, **WHEN** `restore_hero` is called, **THEN** nothing changes and nothing is announced. (Edge Cases)
- [x] **GIVEN** No party or Building, **WHEN** either is called, **THEN** it is refused with one fault (States table); **GIVEN** slot 4 or a creature id's slot, **THEN** refused.
- [x] **GIVEN** the party down (story 013's mark Down), **WHEN** `restore_party` raises heroes, **THEN** the mark is Up and no `party_down` follows at F5.

---

## Implementation Notes

- One burst per hero, in slot order, each in rule 19's order (health, mana, band, raised). Lead ruling needed: rule 19 orders "health or mana changed"; when one restore changes both, the order between them. Default: health then mana, then band, then raised.

---

## Out of Scope

- System 15's rest and return (not designed); "Try again" (story 022).

---

## Files

- `src/party/heroes_and_party.gd` (`restore_hero`, `restore_party`)
- `tests/unit/party/party_restore_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: a hero with a mana limit of 0 announces no mana change; restore during an announcement is refused (re-entry).

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_restore_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [x] Created and passing (11 tests)

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-012-standing-down-and-bands.md`, `story-013-party-down-at-the-end-of-the-frame.md`
- Unlocks: None in this epic (system 15 when designed)

## Lead note (2026-12-14, from stories 013 and 015)

- Send every bearer through `PartyRules.hero_call_refusal` (story 015 ruling 2).
- A restore that raises a hero clears the party-down mark by going through the same raise path as `_change_health`.

## Builder notes (2026-12-14, gameplay-programmer)

Built: `HeroesAndParty.restore_hero(slot, reason)` and `restore_party(reason)` on the concrete class (ADR-0018 Key Interfaces, `-> void`), with `_restore_refusal`, `_restore_one`, and `_health_moved(old, new)`: the one raise path (sets the "fell this frame" flag on a fall, puts the party-down mark Up on a raise) that `_change_health` now calls too, so a restore that raises a hero clears the mark exactly as a heal does (lead note closed). New suite `tests/unit/party/party_restore_test.gd` (11 tests).

Decisions made under the owner's standing approval (each may be struck):

1. **Order inside one hero's burst (the story's lead ruling needed)**: taken as defaulted: `health_changed`, `mana_changed`, `band_changed`, `hero_raised`; each only when it moved. One burst per hero, in slot order; `_announcing` is set for each hero's burst and cleared between them.
2. **The creature routing (lead note, story 015 ruling 2)**: `restore_hero` takes a slot, as ADR-0018 Key Interfaces writes it, so no `BearerId` reaches it and `PartyRules.hero_call_refusal` has nothing to judge. A creature's slot is -1 and is refused `bad_slot` with one fault, as story 015 did for the three pool calls (tested with `BearerId.for_creature(5).slot`). The routing through `hero_call_refusal` is built where a bearer arrives: story 018's hero receiver. If system 15 is designed with a bearer-taking restore, it routes there.
3. **Refusals**: each logs one fault naming the call, the slot and the word (`announcing`, `bad_slot`, `no_party`, `building`), changes nothing and announces nothing. Unlike the pool commands (story 011 decision 1), `no_party` and `building` are faults here because the story asks "refused with one fault" and the call returns nothing a caller could read. `restore_party` is judged once as a whole (slot 0 is named in its fault).
4. **A full hero** (Edge Cases): nothing changed, nothing announced, no fault. A hero with a mana limit of 0 (Aldith) announces no mana change.
5. **Filling** is `max(old, limit)`: a pool is never lowered by a restore (a pool above its limit cannot exist after story 008's cuts, but a restore would not be the place to cut it).
6. No text rows (faults only).

Deliberate breaks (each seen failing, then restored from a copy): `restore_party` in reverse slot order (AC-24 test fails); the full-hero guard removed and `health_changed` announced unconditionally (the full-hero test and AC-24 fail; the unconditional announcement alone was caught only by AC-24, since the early return shields it); Building accepted (the Building test fails); the restore skipping `_health_moved` (both party-down mark tests fail).

Test runs (2026-12-14): `bash tests/run.sh party` 362 passed, 0 failed, 21 suites; `movement` 251 passed; `hits` 359 passed; `bash tools/ci/spine_check.sh .` exit 0. `app`: 207 to 209 of 211 passed, failing tests differing between runs (`app_stage_9_world_query_test`, `world_structure_boot_test`: `NOT_LOADED touched`, a leak at exit), all in World structure and render code other builders are changing in this working tree; no file under `src/app/` or `tests/integration/app/` names `HeroesAndParty`, so the party change cannot reach them. `godot --headless --path . --import --quit` run for the suite's `.uid` (no new `class_name`).

Lead ruling needed: none blocking. Decision 2 (a slot-taking `restore_hero` cannot route through `hero_call_refusal`) is offered for confirmation.

## Lead rulings (2026-12-14, after build)

1. The builder's decisions are accepted as recorded in Builder notes. (016) `restore_hero` takes a slot, so a creature is refused `bad_slot` and the `hero_call_refusal` routing lives in story 018's receiver. (018) A negative `take_harm` amount is refused in the adapter with one fault.
2. (017) Story 019 or 020 changes the build-parts test's null-store assertion once `register_fields` sets the store.

Status: Complete.
