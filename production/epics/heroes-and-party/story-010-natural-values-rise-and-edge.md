# Story 010: Natural values only rise: `raise_natural` adds a whole amount up to the cap and answers what it really added, announcing `attribute_raised` before the stats it moved; `edge_of` reads formula 2 on the final attribute

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 5: a natural value changes one way: "raise natural" with a hero, an attribute, a whole amount above zero and a reason; it rises by that amount, stopping at `attr_natural_max`, and answers the amount really added (which may be 0). Nothing lowers a natural value. Rule 6: systems turn an attribute into a bonus through its edge (formula 2) on the final value. Rule 19's order for one change: `attribute_raised`, then `stat_changed` lowest tier first. ADR-0018 Decision 3: `raise_natural` and `edge_of`; `PartyRules.raise_natural(natural, amount, natural_max) -> int`.

**GDD**: `design/gdd/heroes-and-party.md`, rules 4, 5, 6, 19; Edge Cases "Attributes"; AC-05, AC-06 (read half).
**Requirement**: `TR-party-003`, `TR-party-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decision 3; Key Interfaces `raise_natural`, `edge_of`, `natural_of`, `PartyRules.raise_natural`; GDD Requirements Addressed rows TR-party-003, TR-party-004)
**ADR Decision Summary**: `HeroesAndParty.raise_natural` over the pure `PartyRules.raise_natural`, held to `attr_natural_max` from `party_knobs.json`; `PartyStats.edge_of` reads `PartyFormulas.edge` on the final attribute.
**ADR Version**: ADR-0018 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: `raise_natural` takes `amount: int`; the GDD's "1.5 is refused" is a typed-call matter in GDScript (a float cannot reach an `int` parameter without truncation). The test calls it with `int(1.5)` = 1 only to document that; the refusal case is covered by a caller passing 0 or a negative.

**Control Manifest Rules (Core, Play module contracts)**:
- Required: rule code in `party_rules.gd`, knobs passed in. (ADR-0018 D1)

---

## Acceptance Criteria

- [ ] **GIVEN** a hero with natural Grit 48, **WHEN** `raise_natural(slot, &"grit", 5, &"find")` is called, **THEN** natural Grit is 50, the answer is 2, and the announcements are `attribute_raised` (48 to 50), then `stat_changed` for `grit`, then `stat_changed` for `max_health`, in that order; health is unchanged (a rising limit never heals). (AC-05)
- [ ] **WHEN** it is called again with 1, **THEN** the answer is 0 and nothing is announced; **WHEN** it is called with 0 or -1, **THEN** each is refused (answer 0, one fault, nothing changed); **WHEN** it names an unknown attribute or slot 4, **THEN** refused the same way. (AC-05; Edge Cases)
- [ ] **GIVEN** a hero whose final Brawn is made 1, 9, 10, 13, 14, 19 and 99 by modifiers, **WHEN** `edge_of(slot, &"brawn")` is read, **THEN** it is -3, -1, 0, 0, 1, 2 and 22. (AC-06)
- [ ] **GIVEN** a Live party, **THEN** `natural_of` answers the natural value and never the final; no command in `src/party/` lowers a natural value (a test reads every write to the natural table through `raise_natural` and the build only).

---

## Implementation Notes

- `raise_natural` is a command on the concrete `HeroesAndParty` (Decision 3: it moves to a base when 18, 19 or 23 is designed).
- While Building it is accepted and announces nothing (rule 20; story 017 tests that state); in No party it is refused.
- The burst after a raise is one change in rule 19's order; the recompute is story 008's machinery (one recompute, one `stat_changed` per changed stat).

---

## Out of Scope

- Which systems call it (18, 19, 23: not designed). Building-state behaviour (story 017).

---

## Files

- `src/party/party_rules.gd` (`raise_natural`), `src/party/heroes_and_party.gd` (`raise_natural`, `natural_of`, `edge_of`)
- `tests/unit/party/party_natural_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Edge cases: a raise to exactly the cap answers the full amount; a raise on an attribute that feeds no limit (Brawn) announces `attribute_raised` and one `stat_changed`; a raise of Wits on a Scrivener announces `max_mana` changed and leaves mana where it was.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_natural_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-008-a-list-applied-whole-or-not-at-all.md`
- Unlocks: None in this epic
