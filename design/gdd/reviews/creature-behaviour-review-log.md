# Review Log: Creature Behaviour (system 12)

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 5 | Recommended: 12
Summary: All eight required sections are present and the three stand-in creatures, the registry and the eight formulas agree with each other; every worked figure I re-derived (yardsticks, AC-16 to AC-18, AC-28, AC-38, AC-54, AC-61) comes out as written. Five rules are still short of buildable: one formula clamps with its bounds the wrong way round inside its own stated ranges, one formula and one edge case disagree about which sense times the notice meter, and three state questions (a sleeping creature's openness, a creature that is both asleep and afraid, and what becomes of an act whose tell was broken by a mark or a fall) have no stated outcome. The rest is stale text about documents that now exist, a Player Fantasy moment that the figures do not quite deliver, and a few untestable or deferred criteria.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Formulas 2, notice_time: `clamp(…, notice_near, notice_far)` is inverted when `notice_near` exceeds `notice_far`, which the stated ranges allow (0.2–1.0 against 0.5–4.0)
- [BLOCKING] Formulas 2 against Edge Cases, Senses and noticing: formula takes `sense_range` from sight if seen, else hearing; edge case says "the shorter `notice_time` is used"
- [BLOCKING] Core Rules 38 (`no_acts`) against rule 33 and AC-56: `asleep` kinds also carry `no_acts` (Conditions, rule 14), so a sleeper is both "open" and "not open"
- [BLOCKING] Core Rules 19 against 38 and States and Transitions 1: a creature carrying `afraid` and `asleep` is Fleeing by one rule and Unaware by another
- [BLOCKING] Rule 34 and States and Transitions 4: an act whose tell is broken by `no_acts`, `asleep` or a fall has no state to go to and no stated `rest`
- [RECOMMENDED] Rule 20 against Edge Cases "dies in the frame its tell ends" and AC-33: the exception is in two places and not in the rule
- [RECOMMENDED] Dependencies, Cross-References, Interactions: say 13, 30 and 31 are "not yet written" and that Game flow and Heroes and party "do not yet name this system"; all exist, and Open Questions says the lines were added
- [RECOMMENDED] Player Fantasy, first moment: pressing `hew` "as the arm rises" releases it 0.1 s before the smash falls, not into the opening
- [RECOMMENDED] Rule 29 and Formula 8: "one blow in any half second" holds for releases, not for blows; a shot lands up to 1.4 s after its release
- [RECOMMENDED] Feel Acceptance Criteria: three criteria have no count of testers
- [RECOMMENDED] AC-41: tests a placement tool that does not exist and belongs to 47
- [RECOMMENDED] Rules 21 and 41, formulas 4 and 8, Tuning Knobs: stated ranges disagree with each other
- [RECOMMENDED] Rule 42 note and registry `act_plod_charge`: "1.0 m short of its lunge and reach together" is 0.5 m
- [RECOMMENDED] Rule 37: a creature's fall (gravity, height measured) is "as the party does" and nothing more
- [RECOMMENDED] Rule 6: cites rule 21 of Party movement and camera for a "view point"; that rule is a view line
- [RECOMMENDED] AC-75: its bounds ("at most two bites") come from a script that is not kept
- [RECOMMENDED] systems-index.md row 12 and hud.md: dependency lists out of step with this document
Reviewed-Content-Hash: design/gdd/creature-behaviour.md c8c4f9982667edb49dc7a30166b42f982f3caadc
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 4374a2cec94eda9fcb3b325e88ceba2f0dd08175
Reviewed-Content-Hash: design/gdd/conditions.md 56e116782a612e2308b8d0b31a28b8959a96f423
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md bbd94acc0640cd6dce0d77e79a10e7be7576aef4
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 53643fa7b230810f8cb4b1a777fca1418412af43
Reviewed-Content-Hash: design/gdd/hero-actions.md 2c0bc206ae3e9548ba2b934391e7fc683f3988e4
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 7e6e3b2c50867a75c227a8aba62ac4ed766373ca
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106
Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8

### Full report

## Design Review: Creature Behaviour
Specialists consulted: none (lean, one independent reviewer). The three standing checks were applied by the reviewer: game design (does the design deliver the Player Fantasy), systems (boundary values in every formula), QA (is each criterion independently testable).
Re-review: No — first review

All 2,353 lines of the target were read in ranges: Summary and Overview, Player Fantasy, every rule 1 to 42, States and Transitions, Interactions, the eight formulas and three yardsticks, Loops, Edge Cases, Dependencies, Tuning Knobs, Visual/Audio Requirements, Game Feel, UI Requirements, Cross-References, Acceptance Criteria AC-01 to AC-81 and Open Questions. Related documents were read by the sections this document leans on (listed at the foot); nothing was left unread in the target.

### Completeness: 8/8 sections present (all REQUIRED at workflow `full`)
`gdd-structure-check.sh` reports Overview, Player Fantasy, Detailed Rules (as `Detailed Design`), Formulas, Edge Cases, Dependencies, Tuning Knobs and Acceptance Criteria PRESENT, and no PLACEHOLDER or ABSENT. The Formulas section has variables, ranges and worked examples for each of the eight formulas. No section is an empty heading. The document also carries Visual/Audio Requirements, Game Feel, UI Requirements and Cross-References.

### Dependency Graph
- ✓ party-movement-and-camera.md (2): exists
- ✓ hits-damage-and-defence.md (9): exists
- ✓ conditions.md (10): exists
- ✓ game-flow.md (6): exists
- ✓ heroes-and-party.md (7): exists
- ✓ hero-actions.md (8): exists
- ✓ creature-roster-and-threat-reading.md (13): exists. The document calls it "not yet written" (see Recommended 2)
- ✓ hud.md (30): exists. Same
- ✓ combat-presentation-and-feedback.md (31): exists. Same
- ✓ sound-playback-and-mix.md (36): exists
- ✓ design/art/art-bible.md: exists
- ✓ docs/engine-reference/godot/modules/navigation.md: exists
- ✗ villain encounters (17): NOT FOUND. Declared, and the document says so
- ✗ world structure and area loading (3): NOT FOUND. Second pass only
- ✗ set-piece stealth (46), creature population (47), world state and object identity (26), accessibility options (42): NOT FOUND. Declared as not yet written
Bidirectionality: stated by 2, 9, 10, 6, 7, 8 and 13 (checked in their Dependencies tables). hud.md does not name 12 (Recommended 12).

### Registry Values
The registry has 332 entries. Entries owned by this document: three behaviour profiles (`creature_plodder`, `creature_darter`, `creature_slinger`), five act rows, formulas `noise` to `may_begin`, and the knobs `think_interval` to `acts_max`. The whole-document search used the entry names plus the numeric keys they carry (creature kinds, the five act names written with `_` or a space, `stagger_rest`, `bar_rest`, `safe_fall`, `walk_speed_base`, `back_factor`, `careful_factor`, `body_radius`, `eye_height`, `step_height`, `max_world_step`, `push_decay_time`, `shove_delay`, `shove_factor`, `hero_bar_time`): 169 lines printed. Every profile figure in rule 42, in the formula examples and in the criteria matches the registry (body, speed, turn, sight, hear, cry, keep band, leash, push share, reel time; every act's band, tell, lock, lunge, shape, recovery, open, whiff, rest). Every knob's starting value and safe range in Tuning Knobs matches. Figures owned elsewhere that this document restates (5.0 and 0.75 walking, 0.4 `careful_factor`, 0.4 m body, 1.6 m eye, 1.5 s `stagger_rest`, 6 s `bar_rest`, 0.10 s `max_world_step`, 0.4 m step, 0.3 s push decay, 1.6 m shortest hero reach, 0.45 to 1.1 s wind-ups, the fall curve) match their owners. The fourth creature (`loomer`) is 13's, and its profile fits this document's limits and formula 5 (8.9 m). No conflict. One wording claim in the registry notes is wrong (Recommended 8).

### Required Before Implementation

1. **Formulas, 2. How long noticing takes (lines 920–934), with Tuning Knobs (lines 1448–1449): the clamp is undefined inside the stated ranges.** `notice_time = … clamp(notice_far × flat_distance / sense_range, notice_near, notice_far)` has `notice_near` 0.2–1.0 s and `notice_far` 0.5–4.0 s. At `notice_near` 1.0 and `notice_far` 0.5 the lower bound is above the upper; a clamp then returns whichever way the engine's function orders its arguments, and "notice_time runs from `notice_near` beside the creature to `notice_far` at the edge" (rule 9) runs backwards. The Output Range line ("from `notice_near` to `notice_far`") is false there. Fix: add a data check that `notice_near` is no more than `notice_far` (report and hold it to `notice_far`, as rule 41 does for `keep_min`), and narrow the knob table to "0.2 to `notice_far`". Boundary worked: at `notice_near` = `notice_far` the time is constant, which is fine.

2. **Formulas, 2 (line 931) against Edge Cases, "If two senses sense the party in one think" (lines 1253–1254).** The formula says `sense_range` is "`sight_range` if the party is seen; otherwise formula 1's hear_reach". The edge case says "the shorter `notice_time` is used". They agree only while `hear_reach` is no larger than `sight_range`. Profile limits allow `hear_range` up to 40 m against `sight_range` from 0 (a creature with poor sight), and a `loud_event` makes `noise` 1. There the formula gives the longer time and the edge case the shorter, so two programmers will build different notice times. AC-18 passes under either reading, so no test separates them. Fix: define `sense_range` as the larger of `sight_range` (if seen) and `hear_reach` (if heard), which is the shorter time, and say so in the variable row. Add one criterion with `hear_reach` above `sight_range`.

3. **Rule 38, `no_acts` row (line 663) against rule 33 (lines 588–600), AC-56 (lines 2111–2118) and Conditions, rule 14.** The `no_acts` row says "It is not open". Conditions rule 14 says every kind that carries `asleep` "must also carry" `no_acts` (Asleep, rule 26, carries both). A sleeping creature therefore carries `no_acts`, and rule 33 says a sleeping creature is open. Rule 33's closing "not open merely for being … barred from acting" does not settle it, because the `no_acts` row states no condition. AC-56 says "no … carrying `no_acts`" and "yes … while it carries `asleep`", which fails for the one creature that carries both. Fix: in the `no_acts` row write "It is not open on account of the mark; rule 33's other reasons still apply"; in AC-56 say "carrying `no_acts` alone" and add "carrying `asleep`, and so `no_acts` too: open".

4. **Rule 19 (line 367) against rule 38, `asleep` row (line 664), and States and Transitions 1 (lines 800–804).** Rule 19: "A creature that carries `afraid` is Fleeing whatever it was before." Rule 38: with `asleep` "Its mind is Unaware and its meter empty". The kinds Asleep (stack key `sleep`) and Afraid (`fright`) are different, so one creature can carry both. The mind table has no row for it: Fleeing exits only on `afraid` ending or death, and Unaware lists `afraid` as an exit to Fleeing. A sleeper that walks away is a bug a player would see. Fix: state precedence. Suggested: `asleep` wins (mind Unaware, no walking, open); when the sleep ends, `afraid` still carried makes it Fleeing. Add the row to the mind table and one criterion to AC-32 or AC-63.

5. **Rule 34 table (lines 612–616) and States and Transitions 4 (lines 831–837): what becomes of the act after a break by `no_acts`, `asleep` or a fall.** Only the stagger says "The act's `rest` begins"; a `no_spells` break goes through a recovery, after which rule 32 starts the `rest`. For the other three the hand goes Free, but the act's own state table has the exit "its tell is broken" with no destination (Resting is entered "by a stagger" only). So it is open whether `plod_charge` (rest 10 s) can begin again at once when the creature wakes, and AC-59 does not say. Fix: say in rule 34 that a break by any cause puts the act in Resting for its `rest` (or in Ready; choose), change the Resting entry to "its tell was broken", and add the check to AC-59.

### Recommended Revisions

1. **Rule 20 (lines 379–380) against Edge Cases (lines 1344–1345) and AC-33 (lines 1956–1957).** Rule 20 says "A tell in progress ends with no release"; the edge case and AC-33 say a creature that dies in the frame its tell ends still issues the strike. Both are the right answer (Hits, rule 27: same-frame blows both land), but a programmer who reads rule 20 alone builds the other. Add "except in the frame the tell ends (Edge Cases)" to rule 20.

2. **Dependencies (lines 1402–1405, 1423–1427), Cross-References (line 1743), Interactions asterisks (lines 844–860).** "13, 17, 30, 31, 46 and 47 are not yet written": 13, 30 and 31 are written (systems index: Designed). "Game flow and Heroes and party do not yet name this system and must": both do (game-flow.md line 652, heroes-and-party.md line 843), and Open Questions (line 2353) says "Resolved 2026-12-12". Cross-References row for 13 says "(not yet written)" while Open Questions (line 2343) says 13 answered. Update the text so a reader is not sent to chase work that is done.

3. **Player Fantasy, first moment (lines 106–111), checked against the yardstick (lines 1131–1158).** "They press for Corm's great blow as the arm rises, step back out of the swing, watch the club come down on bare ground, step in, and Corm's blow lands while the thing is still bent over." `hew` winds up in 1.1 s; `plod_smash` tells for 1.2 s. Pressed as the arm rises (tell start), `hew` releases 0.1 s before the smash, on a creature that is not yet open, and from a party that has stepped back out of its 2.0 m reach. It lands in the opening only if pressed 0.1 s or more after the tell starts and the party is back within reach by 1.1 s later, or (the reading that works comfortably) pressed as the club falls onto bare ground, when the whiff opening is 1.5 s. Reword the moment to the second order, so the fantasy and AC-74 describe the same thing.

4. **Rule 29 (lines 535–540) and Formula 8, and Player Fantasy (lines 141–142): "At most one blow in any half second" is true of releases, not blows.** A shot is "judged only when it arrives" (rule 31); `sling_shot` at 22 m/s over its 30 m range takes up to 1.4 s, and rule 29 counts a shot's release. A stone can land within 0.1 s of another creature's blow, which the guarantee and Hits' open question were meant to prevent. Either say "released" in all three places and accept the arrival overlap, or have the shot's arrival time counted in the book. State the choice, and name it in Open Questions.

5. **Feel Acceptance Criteria (lines 1673–1687).** Three have no count of testers: "a tester names each creature's acts" (first), "a tester can tell the open part … at 6 m" (second) and "Testers describe a retreat as the creature giving up" (last). Add "at least four of five testers" (the figure the third and fifth already use per tester), so each can be passed or failed.

6. **AC-41 (lines 2006–2010) with the qa-lead note (lines 2310–2312).** The criterion tests a placement checker that 47 will build; the document admits it "cannot pass until 47 exists". It cannot be passed by implementing this document. Move it to 47's criteria (with a pointer here), and keep rule 25's last bullet as the requirement placed on 47.

7. **Stated ranges that disagree.** (a) Rule 41 and AC-34 fix `move_speed` at 0.5 to 12 while the knobs `creature_speed_min` (0.2–1.5) and `creature_speed_max` (8–15) say the limits move; make rule 41 and AC-34 read the knobs. (b) Formula 8 gives `tells_in_book` as 0–2 while `tells_at_once` goes to 4. (c) Formula 4 gives `keep_max` 0–4 while `ring_limit` goes to 6. (d) Formula 5's top, 263.5 m, is 200 + 3 + 60 + 0.5, which needs party radius 0.5; its variable row says 0.4. Align the four.

8. **Rule 42 (lines 757–758) and registry `act_plod_charge` notes: "The far edge of the charge's band is 1.0 m short of its lunge and reach together."** Band end 7.0 m; lunge 6 m plus reach 1.5 m is 7.5 m; the margin is 0.5 m, which is also what the yardstick shows (7.0 − 6.0 = 1.0 m left, reach 1.5 m). Correct to "0.5 m inside". The registry's act note carries the same claim.

9. **Rule 37 (lines 645–648): a creature's fall.** "falls as the party does" does not name gravity, the fall speed or how the height fallen is measured for a creature (Party movement and camera's rule 11 and the landing announcement are the party's). AC-62 tests heights of 3.0, 5.5 and 8.0 m with no way to produce them. Name the rule to reuse, and say the height is from where the feet left the ground to where they land.

10. **Rule 6 (line 239) and Interactions (line 848): "the party's view point (Party movement and camera, rule 21)".** Rule 21 there is the view line, and the point is `eye_height` above the body's feet (its rule 1). Cite rule 1, and use "view point" once with that definition.

11. **AC-75 (lines 2251–2262) and the qa-lead note (lines 2313–2317).** The bound "at most two bites and at most two stones" comes from "a small script at 20 different think moments" that is not in the repository, and the note adds that the criterion allows one more than the script found. Keep the script (it is the reference implementation of the rule) under `tests/` with the criterion, so a failing run can be read against it.

12. **Other documents' dependency lists.** `design/gdd/systems-index.md` row 12 lists 2, 9, 10 and 3 (second pass) only; this document hard-depends on 6 and 7 and softly on 8 (recorded in the index checklist but not in the row). `design/gdd/hud.md` Dependencies does not name 12 although this document lists 30 as a soft reader of rule 39. Both are small edits for the next mapping pass.

### Specialist Disagreements
None; lean mode ran no specialists. The reviewer disagrees with one of the authoring agent's own judgements: Open Questions lists the six-second `lose_time`, `no_way_time` and nothing-mends loop as the owner's (accepted). I left it alone; it is tracked as concern 1 of the document's own review line.

### Standing checks

**Game design (does it deliver the Player Fantasy).** Largely yes. A fixed tell, a locked aim, one release moment, an opening that is longer after a miss, and a limit on simultaneous tells together give "does what it did last time, and this time I am ready". The second moment (running and being let go) follows from rules 16, 17 and formula 5 and is checked by AC-75. Two gaps: the first moment's order of events does not fit the figures (Recommended 3), and the half-second guarantee does not cover shots (Recommended 4). The four standing concerns in the document's own header (patience beating nerve, the `plodder` costing a party of shooters nothing, retreat from a fast and strong creature resting on 13's blow weights, the pose promise resting on 13 and 31) are real and are rightly left to the combat room; I have not repeated them.

**Systems (boundary values in every formula).**
- Formula 1: speed 0 gives noise 0 and reach 0; `loud_speed` cannot be 0 (range 2–8); `hear_blocked` 0 and 1 behave; `loud_event` gives 1 regardless of speed. No degenerate output.
- Formula 2: degenerate when `notice_near` exceeds `notice_far` (Required 1). `sense_range` is never 0 because it is used only when sensed. At `flat_distance` equal to `sense_range` the time is `notice_far`. Disagrees with an edge case on which sense (Required 2).
- Formula 3: lead 0, a stationary party and flat distance 0 all give the party's own place; output bounded by `17 × lead × (aim_lock + flight)`; `shot_speed` at least 5 so flight is finite.
- Formula 4: `min(1, …)` holds 180°; `ring_r` is at least 0.4 + 0.1 so never 0; all worked figures check (33.5°, 14.0°, 26.7°).
- Formula 5: 0.4 to 263.4 m at the stated limits (263.5 with party radius 0.5); `leash_range` 0 is fine for a barring creature.
- Formula 6: `open` equal to `recovery` leaves no guarded part; whiff scale 1 is caught by `open_whiff_min`.
- Formula 7: `push_share` 0 moves nothing; the maximum, 8 m/s at share 1, is 1.2 m.
- Formula 8: `release_gap` 0 leaves only the count; `tells_at_once` 1 gives one tell; the equal-to-the-gap case is why the criteria use exact binary figures. No degenerate output.
- Yardsticks: every row re-derived (bite 0.07 m and 0.57 m when backing away; running margins 1.1 m and 0.7 m; charge 5.6 m, 2.2 m clear and 64°/44°/29°; smash 104°, 54°, 37° off the line with the 9° allowance for body width; opening-against-wind-up tables). All consistent with the rows and with Hits' formula 1.
- States: the hand and act tables lose the act's fate on three breaks (Required 5); the mind table lacks the asleep-and-afraid case (Required 4).

**QA (is each criterion independently testable).** AC-01 to AC-77 are specific, name their inputs, and check against figures I re-derived; the "binary exact" boundary convention is sound. AC-07 depends on recorded rolls (stated). AC-23 and AC-42 are checks over a recorded 60 s run and are testable with a scripted party. Not independently testable as written: AC-41 (Recommended 6), the three Feel criteria without a tester count (Recommended 5), AC-75's bound (Recommended 11). AC-78 to AC-81 wait on 31 and the overlay, as stated. AC-56 fails for a sleeping creature (Required 3). AC-59 does not check the act's state after a break (Required 5).

### Nice-to-Have
- Rule 5's table lists "Being harmed by the party" as stopped by "Nothing"; rule 10 limits it to Unaware, Wary and Returning, and a Fleeing creature keeps fleeing. Say "none of the senses' limits; only the minds of rule 10".
- The turn book's "last release that happened" (rule 29) does not say whether a creature standing alone counts; AC-48's "no two Act released less than 0.5 s apart" would then fail for a standing-alone creature. Say it is excluded.
- Rule 21's three-way speed table has no row for exactly 3.75 or 5.0 m/s (gap stays level); add "equal speed holds the gap".
- Rule 17 does not say whether the no-way timer holds or empties on a think spent Telling or Recovering. State "holds".
- Edge case on `blind` and Rule 28: say that a blind creature's `needs_line` test is made from its eye point to the last known place, so a wall cutting that line stops it.
- The states table puts Wary as "Above 0 the meter"; a creature roused by harm that was not the party's is Wary with an empty meter (rule 14). Add one clause to rule 9.

### Senior Verdict
No creative-director agent was run (lean mode). The reviewer's synthesis: the design is coherent and unusually well worked in figures. Its pillar fit is real: tells are fixed, blows are single moments, openings are longer after a miss, and leaving works by rule. The faults are local: one formula bound, one formula against one edge case, and three unanswered state questions. All five blocking items are fixes of a sentence or a table row; none moves a figure or a stand-in creature. After they are made, a re-review should be short.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). Eight formulas; six hard dependencies (2, 6, 7, 9, 10, 13) plus four readers; four state machines; a perception, path and turn-scheduling layer that will need at least two ADRs (navigation of differently sized bodies; the think scheduler and the turn book). The first pass is "everything one room needs", so the built part is smaller than the document.

### Verdict: NEEDS REVISION

Related documents read for facts, by section: hits-damage-and-defence.md (rules 2 to 9, 14, 16, 21 to 23, 27; formulas 1 and 7; the pack question), conditions.md (rules 5, 6, 13 to 15, 21, 26; Open Questions on open), party-movement-and-camera.md (rules 1, 4, 7, 14, 15, 21, 22), game-flow.md (rules 5, 7, 14; `max_world_step`; Dependencies), heroes-and-party.md (rules 12 to 16; Dependencies), hero-actions.md (rules 17, 28, 31; Dependencies), creature-roster-and-threat-reading.md (rules 1 and 25 and the fourth kind; Dependencies), combat-presentation-and-feedback.md (rules 10 and 11), game-concept.md (Pillars 2 and 4, anti-pillars, MVP step 1), systems-index.md (row 12, the checklist, the MVP note), hud.md (Dependencies), and the registry entries listed above. Not read: art-bible.md, sound-playback-and-mix.md (cited, not checked); the cross-references to their rule numbers are unverified.
