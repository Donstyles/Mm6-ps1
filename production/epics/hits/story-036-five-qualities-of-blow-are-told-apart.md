# Story 036: A tester sorts grey pictures of glancing, solid, telling, turned and immune blows without a mistake

> **Epic**: Hits, damage and defence
> **Status**: Blocked
> **Layer**: Feature (`src/gameplay/hits/`)
> **Type**: Visual/Feel
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-14

## Context

Visual/Audio Requirements: the rules fail if the player cannot tell how cleanly a blow landed. Hits supplies the quality, turned and immune facts in "strike resolved"; Combat presentation and feedback (31) shows them. The GDD writes this criterion here because the rules depend on it and says 31 should carry its own copy.

**GDD**: `design/gdd/hits-damage-and-defence.md` (Visual/Audio Requirements; AC-46)
**Requirement**: `TR-hits-016`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0006: Event architecture
**ADR Decision Summary**: `strike_resolved(account: BlowAccount)` is the one fact Combat presentation reads (an R handler), with each hit's quality, turned and immune flags.
**ADR Version**: ADR-0006 2026-12-12
**ADR status check**: Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: pictures taken in the running combat room (run-and-observe procedure, `.claude/docs/run-and-observe.md`), converted to grey tones.

**Control Manifest Rules (Test Rules)**:
- Player-visible stories keep a screenshot in `production/qa/evidence/`. (coding-standards; ADR-0013 D11)

---

## Acceptance Criteria

*From Hits AC-46 (Visual/Audio Requirements, Visual):*

- [ ] **GIVEN** the combat room's stand-in feedback and ten pictures in grey tones, two each of a glancing blow, a solid blow, a telling blow, a turned blow and a blow on an immune creature, **WHEN** a tester who has played for fifteen minutes sorts them, **THEN** all ten are sorted correctly. The pictures are kept.

---

## Implementation Notes

- No Hits code: this is evidence. If the sort fails, the fix is Combat presentation's, raised against its epic.

---

## Out of Scope

- The feedback itself (combat-presentation epic).

---

## Files

- `production/qa/evidence/hits-blow-quality-sort-*.png`, `production/qa/evidence/hits-blow-quality-sort-evidence.md`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by producer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: the ten retained pictures and the tester's sort, with lead sign-off, in `production/qa/evidence/hits-blow-quality-sort-evidence.md`.

**Status**: [ ] Not yet captured

---

## Dependencies

- Depends on: `production/epics/hits/story-019-harm-reaches-heroes-through-change-health.md`, `production/epics/hits/story-029-strikes-in-one-frame-resolve-in-order.md`
- Other epics: combat-presentation (`production/epics/combat-presentation/EPIC.md`, no stories yet): the stand-in feedback in the combat room. Cannot be done until it exists.
- Unlocks: none

---

## Completion Notes (2026-12-14)

**Blocked.** The criterion needs the combat room's stand-in feedback, pictures taken in it and a tester's sort. None of that exists: there is no `src/presentation/combat/` and no combat room, and the combat-presentation epic has no stories (`production/epics/combat-presentation/EPIC.md`: "Not yet created"). The story says it "Cannot be done until it exists" and "No Hits code", so nothing was invented and no picture was taken.

**The Hits half is already built.** "strike resolved" carries a `BlowAccount` whose `hits` are `HitResult`s with `quality` (GLANCING, SOLID, TELLING; NONE when immune or touched for 0), `turned` (rule 26, `turned_share`) and `immune`, the facts Combat presentation will read to tell the five blows apart (ADR-0006, an R handler). They are tested by stories 004 (quality), 005 (`hits_harm_test.gd`, the turned flag) and 016 (immune, harm 0, still a hit and not a whiff). No new test was added: one would only repeat those.

Lead ruling needed: story 036 waits on the combat-presentation epic's stand-in feedback in a combat room (its stories are not written). Write that epic's stories, including the combat room, then unblock this one.

Lead ruling needed: a turned blow also has a quality (a solid blow can be turned). The GDD's Visual/Audio table shows "turned" as sparks or grit "in place of the creature's stuff", so the sort's "turned" pictures are read as turned whatever the quality, and glancing, solid and telling pictures as not turned. Confirm for the combat-presentation stories.

Lead ruling needed: story 019 (AC-41, "a turned blow is told" with real Heroes and party) is still Ready; this story lists it as a dependency.


## Lead rulings (2026-12-14)

1. **Blocked, as reported.** The combat-presentation epic owes the stand-in feedback and a combat room. The lead writes those stories when that epic is made, and they unblock this one. Hits' half is already built: "strike resolved" carries the quality, turned and immune for each hit.
2. **A turned blow is shown as turned, whatever its quality.** This follows the GDD's Visual/Audio table, where turned is drawn "in place of the creature's stuff". The combat-presentation stories carry this rule.
3. Story 019 (AC-41, with real Heroes and party) stays a dependency. It waits on Heroes and party.
