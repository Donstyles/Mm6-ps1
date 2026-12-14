# Story 006: Modifiers on the book: a source adds, replaces and takes away flat and percent modifiers, every bad modifier is refused with its reason, and `max_modifiers_per_bearer` holds

> **Epic**: Heroes and party
> **Status**: Ready
> **Layer**: Core (`src/party/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Rule 13: a modifier is one bonus or penalty on one stat of one bearer, carrying bearer, stat, kind (flat or percent), value, source, an optional stack key and a label. One source holds one modifier of each kind on each stat of each bearer; adding it again replaces the value. A source can take away one modifier or all of its own. Refused: a stat not in the catalogue or not on that bearer; a value of 0, outside the limits, not a number, or not in its domain (a flat not in the stat's step, a percent not whole); a modifier beyond `max_modifiers_per_bearer`; and (ADR-0018 Guideline 7) a modifier with no label. ADR-0018 Decision 3: every modifier change enters through `apply(changes, out)`; this story makes the single-change path and the `ModifierBook` entries; story 008 makes the list's all-or-none judgement and the one recompute.

**GDD**: `design/gdd/heroes-and-party.md`, rules 13, 16 (single changes); Edge Cases "Modifiers"; AC-04, AC-15.
**Requirement**: `TR-party-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0018: The play modules' contracts (Decisions 1, 3; Key Interfaces `ModifierChange`, `ChangeAnswer`, `apply`; Guideline 7)
**ADR Decision Summary**: `ModifierChange` carries rule 13's fields with an `op` (ADD, REMOVE, REMOVE_ALL_OF_SOURCE); `apply` returns `out.accepted`, naming the first failing index and its reason word; an empty label is refused.
**ADR Version**: ADR-0018 2026-12-13
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `value` is a `float` in `ModifierChange`; the whole-number and hundredths checks use ADR-0007 D4's rule (range-check the float, then convert). NaN and infinities are "not a number" and refused.

**Control Manifest Rules (Core, Heroes and party; Play module contracts)**:
- Required: callers use `PartyStats`; an `apply` is all or none. (ADR-0018 D3)
- Required: a `ModifierChange` names a text key label; an empty label is refused. (ADR-0018 G7)
- Required: rule code is a `static func` in `party_rules.gd`; the book is written only by the module. (ADR-0018 D1, G2)

---

## Acceptance Criteria

- [ ] **GIVEN** a Live party, **WHEN** a test source applies one ADD each of: value 0; flat 1,000; percent -101; percent 501; a stat that does not exist; the party stat `party_walk_speed` on a hero; a hero stat on the party bearer; an empty label; NaN, **THEN** each is refused, `out.failed_index` is 0, `out.reason` is the rule-13 word (`zero_value`, `out_of_limits`, `unknown_stat`, `not_on_bearer`, `no_label`, `not_a_number`), and nothing changes or is announced. (AC-15)
- [ ] **GIVEN** a hero, **WHEN** a source adds a flat +3 Brawn and then a flat +5 Brawn with the same source system and item, **THEN** the hero holds one such modifier, of value 5, and final Brawn is natural + 5; **WHEN** the source removes all of its modifiers (REMOVE_ALL_OF_SOURCE), **THEN** final Brawn equals natural Brawn. (AC-15)
- [ ] **GIVEN** a hero with natural Brawn 50, **WHEN** a source adds a flat +80, **THEN** final Brawn is 99 and natural Brawn is 50; **WHEN** it is replaced by a flat -80, **THEN** final Brawn is 1. (AC-04)
- [ ] **GIVEN** a whole stat, **WHEN** a flat of +0.5 or a percent of +12.5 is added, **THEN** each is refused (`not_in_step`); **GIVEN** a hundredths stat, **WHEN** a flat of +0.25 is added, **THEN** it is accepted, and +0.255 is refused. (AC-16 last clause)
- [ ] **GIVEN** a hero holding 128 modifiers, **WHEN** one more is added, **THEN** it is refused (`bearer_full`) and exactly one report names the bearer (a leak, Edge Cases); **WHEN** a REMOVE of a modifier that is not held is applied, **THEN** it is refused (`not_held`).

---

## Implementation Notes

*Derived from ADR-0018 Decisions 1 and 3:*

- `ModifierBook` (the store) keeps, per bearer, `Array[ModifierEntry]` in the order added (rule 17 lists them so), and an index from (stat, kind, source_system, source_item) to the entry for replace and remove.
- `PartyRules.check_change(book_view, change, stats, tuning, out)` is the one-change judgement (story 008's `check_list` calls it over a scratch copy). Reason words are snake_case ids (ADR-0018 D8's convention); list them as `const` `StringName`s on `PartyRules` (identifiers, not gameplay values).
- A REMOVE names the source and the stat and kind; `value`, `stack_key` and `label` are ignored on REMOVE.
- The final value of a changed stat is worked out with `PartyFormulas.final_in_steps` and the row's clamp; with no stack keys yet every modifier counts (story 007 adds rule 15).
- Refusals during No party and Building for hero and party bearers are story 017's; this story tests in Live.

---

## Out of Scope

- Stack keys (story 007); a list of changes and the one recompute with announcements (story 008); limits cutting pools (story 008).

---

## Files

- `src/party/modifier_book.gd`, `src/party/party_rules.gd` (`check_change`), `src/party/heroes_and_party.gd` (`apply`, single change)
- `tests/unit/party/party_modifiers_test.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, 2026-12-14). Unit tests through `PartyRig`, each change list built by the test's own code as `Array[ModifierChange]` (Guideline 3). Edge cases: values exactly at -999, 999, -100 and 500 are accepted; the same source with a flat and a percent on one stat holds two modifiers; two sources with the same item name are two modifiers.

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/party/party_modifiers_test.gd`, must exist and pass under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/heroes-and-party/story-004-the-stat-catalogue.md`, `story-005-the-first-party-built-from-new.md`
- Unlocks: `story-007-stack-keys-and-the-combining-rule.md`, `story-008-a-list-applied-whole-or-not-at-all.md`
