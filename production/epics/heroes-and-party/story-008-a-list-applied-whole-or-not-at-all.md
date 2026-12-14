# Story 008: A list of changes applied whole or not at all: judged in order on a scratch copy, worked out once lower tiers first, pools cut once, one `stat_changed` per stat that ended different

> **Epic**: Heroes and party
> **Status**: Complete
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 16 with rulings R91 and R86: a source makes several changes as one by giving them as a list; the list is taken whole or refused whole; each change is judged against the state the earlier ones leave (a remove-then-add fits at `max_modifiers_per_bearer`); the refusal names the first failing change. When the list is in, finals are worked out once, lower tiers first, pools cut once, and one announcement made per stat that ended different (a stat changed and changed back is silent). A falling limit cuts the pool to the limit ("health changed" with reason `limit`); a rising limit leaves the pool where it is. ADR-0018 Decision 3 item 1 and Validation 2.

**GDD**: `design/gdd/heroes-and-party.md`, rule 16; Edge Cases (a limit falling below health, a limit changing while Down, gear taken off and put back); AC-18.
**Requirement**: `TR-party-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 3 item 1; Key Interfaces `apply`, `PartyRules.check_list`; Validation 2); ADR-0006: Event architecture (Decision 6, one burst)
**ADR Decision Summary**: `apply(changes, out) -> bool` judges the list change by change on a scratch copy of the bearers' entries; only on success is the book changed, finals worked out once lowest tier first, pools cut once, and one `stat_changed` per changed stat made in one burst.
**ADR Version**: ADR-0018 2026-12-13; ADR-0006 2026-12-12
**ADR status check**: Accepted, both. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the scratch copy copies `ModifierEntry` records (at most 128 per bearer; ADR-0018 Performance Implications guesses under 20 us). An untyped list handed to `apply` is a run-time error (P1): callers build `Array[ModifierChange]`.

**Control Manifest Rules (Core, Heroes and party; Events)**:
- Required: an `apply` is all or none. (ADR-0018 D3)
- Required: an owner makes its state final, sets `_announcing`, emits the burst, and refuses every command (one fault) while announcing. (ADR-0006 D6)

---

## Acceptance Criteria

- [x] **GIVEN** a Warden at health 108 of 108, **WHEN** a ring of +2 Grit is applied, **THEN** the limit is 116, health is 108, and `stat_changed` is announced for `grit` before `max_health`, and nothing else. (AC-18)
- [x] **GIVEN** the same hero healed to 116, **WHEN** the ring is removed, **THEN** the limit is 108, health is 108 and `health_changed` is announced with reason `limit` after both `stat_changed`s, then `band_changed` only if the band changed; **WHEN** the ring is added again, **THEN** health is still 108. (AC-18)
- [x] **GIVEN** the +2 ring worn, **WHEN** one list takes it away and adds a +3 Grit ring, **THEN** both are made, `stat_changed` is announced once for `grit` (18 to 19) and once for `max_health`, nothing for the +2 coming off alone, and no pool is cut; **GIVEN** the +3 ring worn, **WHEN** a list takes it away and adds a flat of 0 on Grit, **THEN** the list is refused whole, `out.failed_index` is 1, the +3 ring is still on, and nothing is announced. (AC-18, R86, R91)
- [x] **GIVEN** a hero at `max_modifiers_per_bearer`, **WHEN** a list REMOVEs one and ADDs one, **THEN** it is accepted; **GIVEN** a three-change list whose third is refused, **THEN** nothing changes and `out.failed_index` is 2; **GIVEN** a list that adds +2 and then removes it, **THEN** nothing is announced. (Validation 2)
- [x] **GIVEN** a Down hero, **WHEN** a list lowers its `max_health`, **THEN** health stays 0 and no `health_changed` is made; **GIVEN** modifiers that would take `max_health` to 0 or below, **THEN** it is 1 and a Standing hero keeps at least 1 health (a limit never puts a hero Down). (Edge Cases)

---

## Implementation Notes

*Derived from ADR-0018 Decision 3 and Validation 2:*

- `PartyRules.check_list(book, changes, stats, tuning, out)` copies only the entries of the bearers the list names, applies each change to the copy with `check_change` (story 006), and stops at the first refusal.
- On success: swap the copy's entries in, `mark_counted`, recompute each touched bearer once by tier, compare each stat's final with its value before the list, cut each pool whose limit fell below it, then one burst: `stat_changed` for every changed stat (lowest tier first, then by bearer order, then by catalogue order), then `health_changed`/`mana_changed` (reason `limit`) and `band_changed` for each cut pool, by slot. Lead ruling needed: the order across bearers in one list's burst (rule 19 gives the order for "one change"). Default: all `stat_changed`s first, lowest tier first and by bearer within a tier, then the pool announcements by slot.
- A single change is a list of one (story 006's path becomes this one).

---

## Out of Scope

- Raising natural values (story 010); Building and No-party refusals and the silent build (story 017).

---

## Files

- `src/party/party_rules.gd` (`check_list`), `src/party/heroes_and_party.gd` (`apply`, recompute once, cut, burst)
- `tests/unit/party/party_apply_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Unit tests through `PartyRig` with a signal recorder that logs (signal, args) in order. Edge cases: a list naming two bearers recomputes each once; a list given while announcing is refused with one fault (re-entry); an empty list is accepted and announces nothing.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_apply_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [x] `tests/unit/party/party_apply_test.gd`, 17 tests, passing (2026-12-14)

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-007-stack-keys-and-the-combining-rule.md`, `story-012-standing-down-and-bands.md` (the band of a cut pool)
- Unlocks: `story-010-natural-values-rise-and-edge.md`, `story-017-build-parts-and-the-building-state.md`, `story-023-bounded-work-and-the-half-millisecond.md`

## Lead note (2026-12-14, from stories 011 and 012)

- `apply` refused with `announcing` during a burst must log one fault (ADR-0006 D6); today it gives the answer alone.
- Add the band-after-a-limit-cut test once pools are cut here.
- Replace story 006's `not_built` stopgap for a list of more than one change, and make an accepted change announce (story 006 and 007 rulings).

## Builder notes (2026-12-14, gameplay-programmer)

Built: `PartyRules.check_list(book, changes, catalogue, heroes_open, tuning, out) -> Dictionary[String, Array]` (rule 16, R91; pure: judges each change against the state the earlier ones leave, on copies of only the named bearers' entries, and answers the scratch by `ModifierBook.key_of`, empty on refusal), `PartyRules.make_change` (one change on a plain entry list), `copy_entries`/`copy_entry`, `PartyRules.NO_PARTY`; `ModifierBook.replace_entries` (swap the scratch in, index rebuilt); `HeroesAndParty.apply` rewritten as the list path, and `_settle` (finals once, pools cut, one burst), `_finals_of`, `_bands_of`, `_own_id`, `REASON_LIMIT` (`&"limit"`). `_judge`, `_make`, `_named_in_catalogue` and the `NOT_BUILT` stopgap are gone. Story 006's two stopgap tests were rewritten (a list of two is made; an accepted change announces the stat it moved).

Lead note closed: `apply` refused while announcing now logs one fault (ADR-0006 D6); the band after a limit cut is tested (`test_a_limit_cut_from_hurt_to_whole_...`); the `not_built` stopgap is replaced and an accepted change announces.

Decisions made under the owner's standing approval (each may be struck):

1. **`check_list`'s signature differs from ADR-0018 Key Interfaces** (`stats: Dictionary[StringName, StatDef]`, `-> void`). One list may name a hero, the party and a creature, so it takes `catalogue: Array[Dictionary]` indexed by `BearerId.Kind`, plus `heroes_open` (false in No party: the `no_party` refusal is judged in list order, so it names the right index), and answers the scratch for the module to swap in. `out` is still filled as the ADR says. Lead ruling needed (small): accept the signature, or have the ADR's Key Interfaces amended to match.
2. **Burst order across bearers (the story's lead ruling needed)**: defaulted as the story offered: every `stat_changed` first, lowest tier first, then bearer order (`BearerId.before`: party, heroes by slot, creatures by number), then catalogue order; then per hero by slot `health_changed`, `mana_changed` (each reason `limit`, only for a cut) and `band_changed`. The order of the changes in the list does not matter (tested with the party and Tobin named first).
3. **`band_changed` on a limit change without a cut**: rule 11 says a change of band is announced, so a band moved by a limit alone (54 of 108 Hurt to 54 of 100 Whole; 30 of 92 Hurt to 30 of 125 Grave when a limit rises) is announced after that hero's pool announcements. Story 012's queries were already reading the current limit.
4. **Re-entry first**: `apply` checks `_announcing` before anything else (ADR-0006 D6: every command first checks), so an empty list is refused too while announcing, with one fault. Before, an empty list was accepted first.
5. **Silent while Building** (rule 20): a list in Building is made and marked counted, but no finals are compared, no pool is cut (`_end_building` holds pools to their limits) and nothing is announced. Story 017 tests the Building state whole; one test here pins the silence.
6. **Finals are still worked out when read** (story 007 decision 1); "recompute once" here is the one before/after comparison per touched bearer over every stat of its kind. Caching is story 023's to decide against the 0.5 ms budget.
7. The `stat_changed` bearer argument is the module's own cached id (a hero's or the party's), not the caller's instance; a creature's is the caller's until story 015.
8. The `bearer_full` fault now says "already holds N modifiers" and names the failing index; the old test's checks (bearer and word in the text) still pass.
9. A null change in the list is judged `unknown_bearer` at its index (a typed list can still hold null).

Deliberate breaks (each seen failing, then restored): tier order reversed in the burst sort (5 tests fail); each change judged against the book as it was instead of the scratch (3 fail: R91 remove-then-add, add-then-remove silent, double remove); unchanged stats announced (10 fail); no health cut (2 fail); no re-entry fault (1 fails); no `band_changed` (2 fail).

Test runs (2026-12-14): `bash tests/run.sh party` 269 passed, 0 failed, 13 suites; `movement` 251 passed; `hits` 359 passed; `app` 204 passed; `bash tools/ci/spine_check.sh .` exit 0.

Lead ruling needed: decision 1 (the `check_list` signature against ADR-0018 Key Interfaces). Decision 2 is the story's own ruling, taken as defaulted.

## Lead rulings (2026-12-14, after build)

1. The builder's decisions are accepted as recorded in Builder notes.
2. `PartyRules.check_list(book, changes, catalogue: Array[Dictionary], heroes_open: bool, tuning, out) -> Dictionary[String, Array]` is accepted. ADR-0018's Key Interfaces are amended to match at its next revision (a list can name heroes, the party and creatures, so the catalogue is indexed by bearer kind; `no_party` is judged in list order; the checked copy is returned for the swap).

Status: Complete.
