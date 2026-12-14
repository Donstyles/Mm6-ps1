# Story 008: A list of changes applied whole or not at all: judged in order on a scratch copy, worked out once lower tiers first, pools cut once, one `stat_changed` per stat that ended different

> **Epic**: Heroes and party
> **Status**: Ready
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

- [ ] **GIVEN** a Warden at health 108 of 108, **WHEN** a ring of +2 Grit is applied, **THEN** the limit is 116, health is 108, and `stat_changed` is announced for `grit` before `max_health`, and nothing else. (AC-18)
- [ ] **GIVEN** the same hero healed to 116, **WHEN** the ring is removed, **THEN** the limit is 108, health is 108 and `health_changed` is announced with reason `limit` after both `stat_changed`s, then `band_changed` only if the band changed; **WHEN** the ring is added again, **THEN** health is still 108. (AC-18)
- [ ] **GIVEN** the +2 ring worn, **WHEN** one list takes it away and adds a +3 Grit ring, **THEN** both are made, `stat_changed` is announced once for `grit` (18 to 19) and once for `max_health`, nothing for the +2 coming off alone, and no pool is cut; **GIVEN** the +3 ring worn, **WHEN** a list takes it away and adds a flat of 0 on Grit, **THEN** the list is refused whole, `out.failed_index` is 1, the +3 ring is still on, and nothing is announced. (AC-18, R86, R91)
- [ ] **GIVEN** a hero at `max_modifiers_per_bearer`, **WHEN** a list REMOVEs one and ADDs one, **THEN** it is accepted; **GIVEN** a three-change list whose third is refused, **THEN** nothing changes and `out.failed_index` is 2; **GIVEN** a list that adds +2 and then removes it, **THEN** nothing is announced. (Validation 2)
- [ ] **GIVEN** a Down hero, **WHEN** a list lowers its `max_health`, **THEN** health stays 0 and no `health_changed` is made; **GIVEN** modifiers that would take `max_health` to 0 or below, **THEN** it is 1 and a Standing hero keeps at least 1 health (a limit never puts a hero Down). (Edge Cases)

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
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-007-stack-keys-and-the-combining-rule.md`, `story-012-standing-down-and-bands.md` (the band of a cut pool)
- Unlocks: `story-010-natural-values-rise-and-edge.md`, `story-017-build-parts-and-the-building-state.md`, `story-023-bounded-work-and-the-half-millisecond.md`

## Lead note (2026-12-14, from stories 011 and 012)

- `apply` refused with `announcing` during a burst must log one fault (ADR-0006 D6); today it gives the answer alone.
- Add the band-after-a-limit-cut test once pools are cut here.
- Replace story 006's `not_built` stopgap for a list of more than one change, and make an accepted change announce (story 006 and 007 rulings).
