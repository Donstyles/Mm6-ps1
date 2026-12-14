# Story 109: Still over its cap with nobody ranked out: a rule, proposed with a failing test and ruled by the lead, that keeps Still at `creatures_still_max` after every cut without taking a drawn creature to Dormant

> **Epic**: Creature behaviour
> **Status**: Done (lead ruled 2026-12-14: step 3 Still before Dormant, plus step 5)
> **Layer**: Feature (`src/gameplay/creatures/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 3
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (built by the ai-programmer; written by the producer 2026-12-14 from the technical director's rulings)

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

- [x] **GIVEN** a fixture over plain arrays (`ActivityRules.cut_tiers`), **WHEN** cut, **THEN** it reaches a Still tier over `creatures_still_max` whose every creature's move up failed (none quiet with target Dormant); the builder records how the case arises (which steps, in which order) and whether it can arise in `CreatureActivity` after story 108.
- [x] **GIVEN** that fixture, **THEN** a test asserting Still at most `creatures_still_max` after the cut is seen failing on today's code, and the failure is recorded.
- [x] **GIVEN** the builder's proposed rule, written into this story as "Lead ruling needed" with the alternatives considered, **WHEN** the lead rules, **THEN** the ruled rule is built in `ActivityRules` and the failing test passes.
- [x] **GIVEN** the ruled rule, **THEN** after every cut Still holds at most `creatures_still_max`, and no creature whose piece is drawn (in the party piece's row) is taken to Dormant to make room; a test shows a drawn creature over the cap kept out of Dormant (where it goes instead is the ruling's).
- [x] **GIVEN** stories 101 to 106 and 108's suites, **THEN** they pass unchanged, or any change is named in the builder notes with the lead's acceptance.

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
**Status**: [x] Created: `tests/unit/creatures/activity_rules_test.gd`, 3 tests (story 109 section). Seen failing on the code before this story (HEAD's `activity_rules.gd`, restored for the run): all 3 (Still 2 against 1 in both fixtures; 1,308 of 192,512 exhaustive start states end with Still over its cap). Passing after. `bash tests/run.sh creature`: 139 passed, 12 suites (was 136). `bash tools/ci/spine_check.sh .`: exit 0. AC 3 is ticked when the lead rules.

---

## Dependencies

- Depends on: `production/epics/creature-behaviour/story-108-a-wake-into-a-full-still-tier.md` (step 4 as its own function)
- Depends on: a lead ruling inside this story (the rule)
- Unlocks: none


## Builder notes (2026-12-14)

**Files**
- `src/gameplay/creatures/activity_rules.gd`: `cut_tiers` step 3 in two passes (Still, then Dormant) and a new step 5; private `_came_down`; the doc comment lists steps 1 to 5.
- `tests/unit/creatures/activity_rules_test.gd`: 3 tests, `_count` helper, constants `SECOND` and `EXHAUST_*`.
- No other file. `CreatureActivity` is unchanged: it calls `cut_tiers` as before.

**How the case arises (AC 1).** `test_still_over_its_cap_with_nobody_ranked_out_is_reached_by_three_cuts_and_held`, caps 2 Active and 1 Still, four quiet route-and-sight candidates X, A, B, D starting Dormant, every cut a legal one (Still within 1, Active within 2):
1. Cut 0: X and A Active, B Still, D Dormant.
2. Cuts 1 and 2 (the party moves): B ranks first, so its target is Active, and X ranks out to Still. B's move up fails (Active is full: X's clock is running, not due). X's clock reaches 1 s.
3. Cut 3 (the party moves again): D ranks first and A ranks out to Dormant (A's clock starts). Step 2 moves X down to Still (2 s due), freeing one Active slot. Step 3, in rank order, gives the slot to D, Dormant but ranked above B; B's move up fails again. Still holds B (target Active) and X (target Still): 2 against 1, and nobody in it is quiet with target Dormant, so step 4 lets nobody go. Today's tiers: X Still, A Active, B Still, D Active.

So the case needs step 2 (an Active creature due down to Still) and then step 3 (the slot it frees taken by a Dormant creature ranked above a Still creature waiting for Active). A second way needs no Dormant creature at all: Active past its cap after a wake (ADR-0013's named worst frame (g)), where a creature coming down from Active frees no usable Active slot (`test_a_creature_due_down_into_a_full_still_tier_waits_in_active_when_active_is_past_its_cap`, Active 3 against 2). Note the Still tier is not only creatures whose move up failed: it holds one waiting for Active and the one that just came down (target Still); with neither ranked out, step 4 has nobody.

**Can it arise in `CreatureActivity` after story 108?** Yes, by reading, not by run: each recompute ranks and cuts its working set (every Active and Still creature and every candidate, Dormant candidates included) with these same rules, route costs change as the party moves, and story 108's `serve_wake` puts Active past its cap within (g). Nothing upstream guards either way. It was not seen in story 106's two-floor run (Still at most 24 there), and this story does not reproduce it through `CreatureActivity` (rule-level fixtures only).

**Seen failing (AC 2)**, on HEAD's `activity_rules.gd` (story 108's), copied in for the run and then restored:
- fixture 1: `cut 3: Still held to its cap of 1 expected at most 1.0, got 2.0`; tiers `[1, 0, 1, 0]` against `[1, 0, 0, 2]`.
- fixture 2: `Still held to its cap of 1 expected at most 1.0, got 2.0`; X `[0, 1, 1, 0]` against `[0, 1, 0, 0]`.
- exhaustive: `cuts ending with Still over its cap expected 0, got 1308`.

**Lead ruling needed: the rule (built, recommended).** Two clauses in `cut_tiers`:
- **Step 3, Still before Dormant.** Moves up run in two passes, each in rank order: first Still creatures, then Dormant ones. A creature with a body is served before one without, so an Active slot that step 2 frees goes to the Still creature waiting for it, not past it to a Dormant one while Still stays full. The Dormant one takes the next free slot (it falls to Still now if Still has room, as before).
- **Step 5, the one coming down waits.** If Still is still over `still_max` after step 4, a creature that step 2 moved down from Active into Still this cut goes back to Active, highest-ranked first, until Still holds `still_max`. Its clock stays due, so it comes down in the first cut with room. Nobody is taken to Dormant for room, drawn or not.

Why both: Still grows in a cut only by step 2's moves from Active (step 3 enters Still only into room; step 4 only lets go). Step 5 undoes those moves, so Still ends within `still_max` whenever it began so (every cut and every wake leaves it so). Step 5 alone would put the waiting creature back into an Active tier that a Dormant creature has just filled, growing Active past `active_max` from a cut, outside (g); step 3's order stops that, so step 5 fires only when Active began the cut past its cap, and Active then ends no larger than it began. Shown, not only argued: `test_every_cut_from_every_small_state_holds_still_and_takes_nobody_ranked_in_to_dormant` cuts every start state of four drawn creatures (caps 2 and 1, ceiling 3: 47 tier sets with Still within 1 and Active within 3, times every clock, quiet and candidate flag, 192,512 cuts) and finds Still over its cap 0 times, Active past both its cap and its start 0 times, a creature not ranked out taken to Dormant 0 times. Out of the suite I also ran four creatures at caps (1, 1) and (1, 2) and five at (2, 2) and (1, 2), all zero.

**Alternatives considered (each measured on the same exhaustive test, then restored):**
1. Step 5 alone ("the one coming down waits"): one clause, but a cut grows Active past `active_max` outside (g) in 436 states (fixture 1 ends with 3 Active against 2). This is story 106's withdrawn first fix made safe for swaps (it runs after step 3), still not enough alone.
2. Step 3's order alone ("Still before Dormant"): no Active growth, but Still ends over its cap in 872 states, every one with Active past its cap at the cut's start (after a wake within (g)); fixture 2 fails.
3. Another creature goes: let go the lowest-ranked quiet Still creature whose piece is not drawn, whatever its target. Needs a drawn flag in `ActivityRows` written by `CreatureActivity` from the party's row; takes a creature ranked in to Dormant, which step 3 brings back next cut (a body out of and into the registry, a figure gone and back); and has no answer when every one is drawn, so it needs the wait as well. Not built.
4. The Still creature waiting for Active goes up past `active_max`: grows Active outside (g) by a cut. Not built.

**What the player sees.** A Still creature (a body, perhaps drawn, standing) starts thinking before a Dormant creature ranked just above it; the Dormant one waits a cut or more. A creature due down from Active to Still waits in Active while the tier is full, at most until an Active creature's own clock lets it go (within `demote_delay`). Rank order and rule 4 determinism are otherwise unchanged.

**Implementation notes.**
- Step 5 knows who came down by the clock step 2 keeps for them (a Still creature targeting Still has no clock otherwise); every such clock is cleared before the cut returns unless the creature went back to Active, where it stays due. The exhaustive test checks no clock is left on a Still creature targeting Still. No field was added to `ActivityRows`; the lead may prefer one (`came_down`, a byte) over the kept clock.
- Cost: step 3 walks the working set twice instead of once; step 5 walks it once more only in a cut where a creature came down from Active to Still. No allocation.
- The exhaustive test takes about 3 s of the suite.
- Story 101 to 106 and 108 tests pass unchanged (none changed).

**Lead rulings needed**
1. Rule: accept step 3's order (Still before Dormant) and step 5 (the one coming down waits in Active, clock kept due) as the rule for ADR-0020 amendment (b)'s open case. ADR-0020's next revision is owed the line; the producer flags it to the technical director. Or rule for alternative 3 (another creature goes), which needs a drawn flag and keeps step 5 as its fallback.
2. Accept the kept clock as step 5's mark, or ask for an `ActivityRows` field.
3. When ruled, tick AC 3 and set Status to Done.


## Lead rulings (2026-12-14, lead programmer)

1. **The rule is accepted as built: step 3 moves Still creatures up before Dormant ones, and step 5 lets a creature due down wait in Active while Still is full.** It keeps Still at `creatures_still_max` after every cut, takes nobody to Dormant to make room, and needs no drawn flag. "Another creature goes" is turned down: it churns a ranked-in creature's body out and back each cut, needs a new field written by `CreatureActivity`, and still needs the wait when every creature is drawn. Going up past `active_max` is turned down: it grows Active outside named worst frame (g).
2. **Step 5 finds who came down by the clock step 2 keeps.** Accepted: the clock already exists, the reading is written in the doc comment at the helper, and the exhaustive test checks no clock is left behind. No `came_down` field is added.
3. **The player-visible cost is accepted.** A Dormant creature ranked just above a Still one waits a cut or more; a creature due down stays Active for at most `demote_delay` while Still is full.
4. **ADR-0020's next revision owes the ruled line** for Decision 6 step 3's order and step 5. It is listed in the session checkpoint's open items for the technical director.
5. AC 3 ticked; the story is Done.
6. **Correction to ruling 3 (2026-12-14, after the technical director's review).** "At most `demote_delay`" was wrong: the wait ends only when another quiet Active creature ranked out reaches its own `demote_delay`, and a moving party can restart that clock, so the wait has no fixed limit. Ruling 3 now reads: a creature due down stays Active while Still is over its cap, usually within `demote_delay` when rankings hold. No time bound is promised or tested; the two size bounds are what the exhaustive test pins. ADR-0020 amendment 2026-12-14 (c) is worded this way.
