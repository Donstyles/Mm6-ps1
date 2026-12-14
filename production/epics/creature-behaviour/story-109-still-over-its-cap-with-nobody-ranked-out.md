# Story 109: Still over its cap with nobody ranked out: a rule, proposed with a failing test and ruled by the lead, that keeps Still at `creatures_still_max` after every cut without taking a drawn creature to Dormant

> **Epic**: Creature behaviour
> **Status**: Ready
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (written by the producer 2026-12-14 from the technical director's rulings)

## Context

Follow-up to story 106 lead ruling 1. Step 4 of the tier cut lets a Still tier over its cap shed its lowest-ranked creature that is quiet and whose target is Dormant. Story 106's builder named an edge it does not cover: a Still tier over its cap holding no creature ranked out, only Still creatures whose move up to Active failed. It was not seen in story 106's run.

ADR-0020 amendment 2026-12-14 (b), Decision 6 step 4, **Open case**, for a follow-up story: "a Still tier over its cap that holds no creature ranked out (only creatures whose move up failed). The rule it writes must keep Still at `creatures_still_max` after every cut and must never take a creature whose piece is drawn to Dormant to make room; the builder proposes it with a failing test and the lead rules."

So this story is in two halves: first a fixture that reaches the case and a test that fails on it; then a rule the builder proposes, the lead's ruling, and the build. The rule is not chosen here.

**GDD**: design/gdd/creature-behaviour.md (rules 3, 11, 40; AC-90 to AC-96).
**Requirement**: TR-behaviour-020
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 6 step 4, amendment 2026-12-14 (b) (the open case); Decision 3 (what is drawn)
**ADR Decision Summary**: Still holds at most `creatures_still_max` after every cut; a creature whose piece is drawn is never taken to Dormant to make room; the rule for the open case is the builder's proposal, ruled by the lead.
**ADR Version**: ADR-0020 2026-12-14 (Accepted), amended 2026-12-14 (b)
**ADR status check**: Accepted. Ready (the rule itself waits on the lead's ruling inside this story, as the amendment says).

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Plain GDScript over packed arrays; `ActivityRules` is pure.

**Control Manifest Rules (Layered places: pieces, visibility and activity (ADR-0020))**:
- Required: a creature that is not quiet is never demoted; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a fixture over plain arrays (`ActivityRules.cut_tiers`), **WHEN** cut, **THEN** it reaches a Still tier over `creatures_still_max` whose every creature's move up failed (none quiet with target Dormant); the builder records how the case arises (which steps, in which order) and whether it can arise in `CreatureActivity` after story 108.
- [ ] **GIVEN** that fixture, **THEN** a test asserting Still at most `creatures_still_max` after the cut is seen failing on today's code, and the failure is recorded.
- [ ] **GIVEN** the builder's proposed rule, written into this story as "Lead ruling needed" with the alternatives considered, **WHEN** the lead rules, **THEN** the ruled rule is built in `ActivityRules` and the failing test passes.
- [ ] **GIVEN** the ruled rule, **THEN** after every cut Still holds at most `creatures_still_max`, and no creature whose piece is drawn (in the party piece's row) is taken to Dormant to make room; a test shows a drawn creature over the cap kept out of Dormant (where it goes instead is the ruling's).
- [ ] **GIVEN** stories 101 to 106 and 108's suites, **THEN** they pass unchanged, or any change is named in the builder notes with the lead's acceptance.

---

## Implementation Notes

- Not assumed here: whether the creatures over the cap stay Active (within named worst frame (g)), wait, or another creature goes. The amendment leaves it to the builder's proposal and the lead.
- Read story 106's builder notes ("Defect found and fixed") for why a first fix, holding the Active creature in Active, broke the swap tests and was withdrawn.
- ADR-0020 gains the ruled line in its next revision; the producer flags it to the technical director when the lead rules.

---

## Out of Scope

- A wake's demotion through step 4 (story 108).
- The sliced recompute (story 107).

---

## Files

- `src/gameplay/creatures/activity_rules.gd`
- `tests/unit/creatures/activity_rules_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/creatures/activity_rules_test.gd` with the open-case test, seen failing before the rule and passing after, under `bash tests/run.sh creature`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-108-a-wake-into-a-full-still-tier.md` (step 4 as its own function)
- Depends on: a lead ruling inside this story (the rule)
- Unlocks: none
