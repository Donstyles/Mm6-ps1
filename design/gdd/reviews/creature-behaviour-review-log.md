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

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 1 | Recommended: 7
Summary: All five blocking items of the first review are answered in the text, and the figures, the registry and the rulings R4, R18, R26, R36, R40 and R43 agree with the document. One state question is still without an outcome: a creature that carries `asleep` is moved to Unaware wherever it is, and when the sleep runs out by time (8 to 16 s) with nothing else carried, no row sends it home or anywhere else, so it stays Unaware and open where it fell asleep. The rest is stale wording about the index and a few table and wording slips.
Prior verdict resolved: Yes (5 of 5)
Findings:
- [BLOCKING] States and Transitions 1, Unaware row (line 847), with rules 13 and 38: a creature put to sleep away from home has no outcome when the sleep ends by time; it stays Unaware (open, "stands at home") where it is and never goes home
- [RECOMMENDED] Interactions (lines 893-895) and Dependencies asterisks: "Systems marked * are not listed against this one in the systems index today"; the index row 12 now lists 6, 7 and 8 and rows 13, 30 and 31 list 12
- [RECOMMENDED] Edge Cases, "The feet" (lines 1382-1383): "it walks at 0.5 m/s" hard-codes the starting value of the knob `creature_speed_min` (0.2 to 1.5)
- [RECOMMENDED] States and Transitions 1 (lines 853-856): the paragraph "Asleep and afraid together" sits between table rows, so the Dead row falls outside the table
- [RECOMMENDED] Rules 5 to 7 and Edge Cases (line 1324): Returning "does not see or hear" is in rule 18 only; the table of senses and the cry edge case do not list a Returning creature
- [RECOMMENDED] States and Transitions 1: Unaware's entry lists "gains `asleep`, from any living mind", but the Hunting, Wary and Returning exit columns do not list it, and AC-23 checks every change against that table
- [RECOMMENDED] Visual/Audio Requirements (lines 1646-1649): "Sound playback and mix's exception for Tell sounds" is the wording R20/R25 replaced (`follows_world_speed`, wind-up sounds of creatures and heroes)
- [RECOMMENDED] AC-75 and Open Questions (line 2466): the bounds still come from a script not kept in the repository (carried from the first review)
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 36e87ceb8b859c5934467609c48ef4575775a991
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 17d6434168d52c3ba0e196c30b243841207d1839
Reviewed-Content-Hash: design/gdd/conditions.md 81914657edae74751691c37d4d9009037cfb8003
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 3f8530d7af7f5d4a09c8df5d0d02aa59235ae910
Reviewed-Content-Hash: design/gdd/game-flow.md c5c7db758295ca2ff67d99b7bfe5b9fcfc358094
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 269e4611c4ed114d575d49c53c67a28a7cbfecc1
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 2ec50f9eb1d03ddb7649670a55eaa0037f4e9c25
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31

### Full report (second review)

## Design Review: Creature Behaviour
Specialists consulted: none (lean, one independent reviewer). The three standing checks were applied by the reviewer: game design (does the design deliver the Player Fantasy), systems (boundary values in every formula), QA (is each criterion independently testable).
Re-review: Yes — prior verdict was NEEDS REVISION on 2026-12-12

The freshness check printed CHANGED for the target, the registry and every stamped related document, so the full review was done. All 2,469 lines of the target were read in ranges: header and Summary, Overview, Player Fantasy, rules 1 to 42, States and Transitions 1 to 4, Interactions, formulas 1 to 8 and the three yardsticks, Loops, Edge Cases, Dependencies, Tuning Knobs, Visual/Audio Requirements, Game Feel, UI Requirements, Cross-References, AC-01 to AC-84 (AC-41 withdrawn), the qa-lead note and Open Questions. Nothing was left unread in the target.

### Completeness: 8/8 sections present (all REQUIRED at workflow `full`)
`gdd-structure-check.sh` reports Overview, Player Fantasy, Detailed Rules (as `Detailed Design`), Formulas, Edge Cases, Dependencies, Tuning Knobs and Acceptance Criteria PRESENT; no ABSENT or PLACEHOLDER. No section is an empty heading. Visual/Audio Requirements, Game Feel, UI Requirements and Cross-References are also present.

### Dependency Graph
- ✓ party-movement-and-camera.md (2), hits-damage-and-defence.md (9), conditions.md (10), game-flow.md (6), heroes-and-party.md (7), hero-actions.md (8): exist, and each names 12 in its Dependencies (checked by grep)
- ✓ creature-roster-and-threat-reading.md (13), hud.md (30), combat-presentation-and-feedback.md (31): exist; the document now says so (the first review's stale "not yet written" is fixed in Dependencies and Cross-References)
- ✓ sound-playback-and-mix.md (36), design/art/art-bible.md, docs/engine-reference/godot/modules/navigation.md: exist
- ✗ 17 Villain encounters, 3 World structure and area loading, 26 World state and object identity, 46 Set-piece stealth, 47 Creature population: NOT FOUND, declared as not yet written
- The systems index row 12 lists 2, 6, 7, 9, 10, 8 (soft) and 3 (second pass); rows 13, 30 and 31 list 12. The document's Interactions legend still says the starred systems are not listed (Recommended 1).

### Registry Values
The registry has 361 entries. Search: the entry names and numeric keys the document carries (the three profiles and five acts, `stagger_rest`, `bar_rest`, `safe_fall`, `fall_pct_start`, `fall_double_m`, `fall_pct_max`, `walk_speed_base`, `back_factor`, `careful_factor`, `body_radius`, `eye_height`, `step_height`, `shove_delay`, `shove_factor`, `max_world_step`, `think_interval`, and every knob of the Tuning Knobs table): 186 lines printed. Every profile and act figure in rule 42, the formula examples and the criteria matches the registry (body, speed, turn, sight, hearing, cry, keep band, leash, push share, reel time; band, tell, lock, lunge, shape, recovery, open, whiff scale, rest). Every knob's starting value and safe range matches (checked 21 by name, the rest by the first review's list). Restated foreign values match their owners: 1.5 s `stagger_rest`, 6 s `bar_rest`, 0.4 `careful_factor`, 0.75 `back_factor`, 0.4 m body, 1.6 m eye, 0.4 m step, 0.25 s and 0.35 shove, `max_world_step` 0.10 s with safe range 0.05 to 0.20 (R4), and the fall curve (5% start, doubling each 2.5 m, past 3.0 m: AC-62's 20, 10 and none for 8.0, 5.5 and 3.0 m re-derived). The registry's `act_plod_charge` note now says 0.5 m. No conflict. Registry formula entries `heard`, `notice_time`, `aim_point`, `slot_angle`, `safe_dist`, `recovery_now`, `slide_dist` and `may_begin` agree with the document's expressions.

### Required Before Implementation

1. **States and Transitions 1, Unaware row (line 847), with rule 13 (lines 337-341) and rule 38, `asleep` row (line 710): nothing says what a creature does when its sleep ends by time.** The Unaware entry reads "the creature gains `asleep`, from any living mind", so a Hunting, Returning or Fleeing creature put to sleep becomes Unaware where it lies ("Asleep, it stands where it fell asleep"). Asleep lasts 8, 12 or 16 s on a creature (Conditions, roster, line 593) and ends early only by harm or rest. When it ends with no `afraid` carried, the only exits listed for Unaware are: the meter rises, harm, `afraid`, and "`asleep` ends while it carries `afraid`". So the creature is left Unaware, open (rule 33, "Its mind is Unaware") and away from home, with rule 13 saying it "stands at home, facing as placed". Wary's route home (Returning after `stay_wary`) is never reached. One programmer will walk it home; another will leave it standing. It also re-opens what rule 18 closes: a creature put to sleep while Returning, or after a chase, stays open to a telling blow for as long as nobody comes near. Fix: add to the Unaware exit column and to rule 38's `asleep` row: "`asleep` ends with nothing else to rouse it: Wary if it is away from home (empty meter, so Returning after `stay_wary`), Unaware if at home". Add one criterion to AC-63: a Hunting `plodder` 10 m from home is laid Asleep for 8 s; 8 s later it is Wary, 20 s after that Returning, and it is not open while Wary.

### Recommended Revisions

1. **Interactions (lines 893-895), Dependencies (lines 1468-1472) and the starred rows.** "Systems marked * are not listed against this one in the systems index today". The index row 12 now lists 6, 7 and 8, and rows 13, 30 and 31 list 12; HUD marks it with a star of its own. Drop the stars on 6, 7, 8 and 30 and reword the legend to name only what the index still lacks (36, which is "neither depends").
2. **Edge Cases, "The feet" (lines 1382-1383).** "If Hobbled would take a creature's speed below `creature_speed_min`: it walks at 0.5 m/s." The knob runs 0.2 to 1.5 and AC-34 itself sets it to 0.2. Say "walks at `creature_speed_min`".
3. **States and Transitions 1 (lines 853-856).** The paragraph "Asleep and afraid together" is placed between the Fleeing row and the Dead row, so the Dead row (line 856) is outside the table when rendered. Move the paragraph under the table.
4. **Rules 5 to 7 and Edge Cases (line 1324).** Rule 18: "While Returning it does not see or hear". Rule 5's table lists `blind` and `asleep` as what stops sight and hearing, not Returning, and rules 6 and 7 say "a creature that is not asleep hears". Add Returning to the table and to rules 6 and 7, and to the cry edge case ("asleep, Fleeing, Returning or already Hunting"); rule 11 already excludes it by naming Unaware and Wary only.
5. **States and Transitions 1.** Unaware's entry names "gains `asleep`, from any living mind", but the exit columns of Hunting, Wary and Returning omit "`asleep` gained (to Unaware)" (Fleeing has it). AC-23 tests every change against this table. List it in each.
6. **Visual/Audio Requirements (lines 1646-1649).** "Sound playback and mix's exception for Tell sounds" is the wording R20 widened and R25 replaced: Sound's rule 8 reads the field `follows_world_speed`, which Combat presentation's rule 46 sets to yes on `<kind>.<act>.windup` and `tell.crest`. Name the field.
7. **AC-75 and Open Questions (line 2466).** The bound "at most two bites and at most two stones" and the note that the criterion allows one more bite than the script found rest on a script not in the repository. Keep the script under `tests/` with the criterion (carried from the first review, still open).

### Specialist Disagreements
None; lean mode ran no specialists. The reviewer left the owner's ten decisions (Open Questions, first ten rows) alone, and the document's four standing concerns (patience beating nerve, the `plodder` costing shooters nothing, retreat from a fast strong creature resting on 13, the pose promise resting on 13 and 31), which are real and are rightly left to the combat room.

### Standing checks

**Game design (does it deliver the Player Fantasy).** Yes. The first moment now reads "as the club comes down on bare ground they press for Corm's great blow and step in", which the yardstick supports: `hew` winds up 1.1 s into a whiff opening of 1.5 s (AC-74's last clause). The second moment follows from rules 16, 17 and formula 5 and AC-75. "Blows from a pack are released one after another" is now stated as releases, with the arrival overlap accepted and recorded in Open Questions. The "never hidden cleverness" list holds: nothing is rolled, a cry carries only what the crier sensed. The one place the fantasy leaks is Required 1: a woken creature left standing open away from home.

**Systems (boundary values in every formula).**
- Formula 1: speed 0 gives noise 0; `loud_speed` at least 2 so no division by zero; `hear_blocked` 0 and 1 behave; `loud_event` forces 1. No degenerate output.
- Formula 2: `notice_near` is now held to `notice_far` (data check, variable row, AC-83); equal values give a constant time; `sense_range` is the larger of the two senses and is never 0; at `flat_distance` = `sense_range` the time is `notice_far`. Re-derived: 1.6, 0.8, 0.4, 0.4 s (AC-16); meter 0.356 (AC-17); 3rd and 6th think (AC-18); 2nd think (AC-82). No degenerate output.
- Formula 3: lead 0, standing party, flat distance 0 give the party's own place; flight is finite (`shot_speed` at least 5); 4.23 and 2.11 m re-derived.
- Formula 4: `min(1, …)` holds 180°; `ring_r` at least 0.5; 33.5°, 14.0°, 26.7° and 180° re-derived.
- Formula 5: 0.4 to 263.5 m (200 + 3 + 60 + 0.5); the three examples re-derived; the claim that no act can begin beyond the line is qualified by the push and lunge edge case.
- Formula 6: `open` equal to `recovery` leaves no guarded part; whiff scale 1 is caught by `open_whiff_min`; every stand-in passes that check (smash 1.5, charge 2.1, bite 0.75, club 1.2, shot 0.8).
- Formula 7: share 0 moves nothing; 1.2 m at 8 m/s and share 1; 0.135, 0.36, 0.45 m re-derived.
- Formula 8: gap 0 leaves the count; count 1 gives one tell; the worked example and AC-47 re-derived.
- Yardsticks: opening-against-wind-up table, feet table (charge 5.6, 1.25 and 2.0 m; bite 0.07 and 0.57 m; smash 2.2 m) and getting-away table (+0.75, +2.0, −0.25, +1.0, −2.25, −1.0; 6.6 and 6.7 s) all re-derived. No contradiction.
- States: the hand and act tables now agree on a broken act (Free or Recovering, then Resting). The mind table lacks the sleep-ends outcome (Required 1).

**QA (is each criterion independently testable).** AC-01 to AC-84 name inputs and outputs, use binary-exact boundaries, and the re-derived figures come out as written (AC-04, 16 to 18, 28, 34, 38, 47, 50, 51, 53, 54, 55, 61, 62, 65, 71 to 74, 82, 83). The three criteria the first review found untestable are fixed (AC-41 withdrawn to 47, Feel criteria carry a tester count, AC-56 and AC-59 now cover the sleeper and the broken act). Remaining: AC-75's bound (Recommended 7); Feel criteria 4 and 5 count no testers (nice-to-have); AC-78 to AC-80 wait for 13 and 31, as stated. No criterion is untestable as written.

### First review's blocking items

| # | First review's blocking item | Status |
|---|------------------------------|--------|
| 1 | Formula 2: clamp inverted when `notice_near` exceeds `notice_far` | ANSWERED. Formula 2 variable row (line 983) holds `notice_near` to `notice_far` and reports it; Output Range (987-989) says equal values give one figure; Tuning Knobs (1519) reads "0.2 to `notice_far`, at most 1.0"; AC-83 tests 1.0 against 0.5; registry `notice_near` note agrees |
| 2 | Formula 2 against the edge case: which sense sets `notice_time` | ANSWERED. Rule 9 (289-290), formula 2 `sense_range` row (982) and boundary text (1001-1005), the edge case (1310-1312) and AC-82 (hear_reach above sight_range) all say the larger sense, so the shorter time; registry note agrees |
| 3 | `no_acts` row against rule 33 and AC-56: a sleeper is both open and not open | ANSWERED. Rule 33 (637-639), rule 38 `no_acts` row (708) "not open on account of the mark; rule 33's other reasons still apply", AC-56 (2191-2192) "`no_acts` alone" and "`asleep`, and so `no_acts` too: yes" |
| 4 | Rule 19 against rule 38 and States 1: asleep and afraid together | ANSWERED. Rule 19 (387-394) and rule 38 rows (710-711): `asleep` wins, Fleeing when the sleep ends; States 1 entries and exits (847, 851-855); AC-63 (2254-2257). The Dead-row layout slip in that edit is Recommended 3 |
| 5 | Rule 34 and States 4: the act after a break by `no_acts`, `asleep` or a fall | ANSWERED. Rule 34 table and paragraph (651-659): the act rests for its `rest`; hand table (865-866) and act table (887-888) agree; AC-59 (2209-2213) checks Resting and 10 s |

5 of 5 answered.

### Nice-to-Have
- Rule 19 "cornered" is a condition of Fleeing but is not in the mind table or in the announcement list (rule 39), so the developer overlay (AC-81) cannot show it. Add a clause to "Mind changed" or a "Cornered" announcement.
- Feel criteria 4 and 5 ("No tester reports"; "A tester who decides to leave") do not say how many testers; state "five testers" once above the list.
- A Wary creature that is in the open part of a recovery is open by rule 33, while rule 12's table says Wary is "No"; add "except by rule 33" to the Wary and Returning cells.

### Senior Verdict
No creative-director agent was run (lean mode). The reviewer's synthesis: the revision answered every blocking item of the first review, and the document is unusually well worked in figures that all re-derive. One state question of the same kind as those fixed is still open (what a creature does when its sleep runs out); it is one sentence in two places and one criterion. After that, the document is ready, and the seven recommended items are wording and layout.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). Eight formulas; six hard dependencies (2, 6, 7, 9, 10, 13) plus four readers; four state machines; a perception, path and turn-scheduling layer needing at least two ADRs (navigation of differently sized bodies; the think scheduler and the turn book). Unchanged from the first review.

### Verdict: NEEDS REVISION

Related documents read for facts, by section: hits-damage-and-defence.md (rules 16 and 27, formula 7 and its registry curve, the pack question), conditions.md (rules 5, 6, 14, 15, 26 and the Asleep row, AC-33), party-movement-and-camera.md (rules 1, 4, 7, 11, 14, 21, 22), game-flow.md (rules 5, 7, 11b, 14, `max_world_step` and its knob rows), heroes-and-party.md (rules 12 to 16 and Dependencies), hero-actions.md (rules 12, 17, 28, 31 and Dependencies), creature-roster-and-threat-reading.md (Dependencies, the profile fields, `never_open`, `bars`, `alone`), combat-presentation-and-feedback.md (rules 10 and 11, Dependencies), sound-playback-and-mix.md (rule 8 and `follows_world_speed`, by grep), systems-index.md (row 12, rows 13, 30, 31, the checklist), hud.md (Dependencies), game-concept.md (Pillars 2 and 4), the rulings file (R1 to R44), and the registry entries listed above. Not read: art-bible.md and navigation.md (cited by the document, existence only; their rule numbers are unverified).

Asks of other documents: none.

## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 2
Summary: This entry is a closing check: the diff since ace58a1 was read in full and every section it touches (Player Fantasy, rules 1, 4 to 7, 13, 25, 37, 38 and 42, States and Transitions 1, Interactions, formula 7, Edge Cases, Dependencies, Tuning Knobs, Visual/Audio, Game Feel, Cross-References, AC-62, AC-63, AC-85 to AC-89, Open Questions) was re-read whole; untouched sections stand on the second review. The one blocking item (a sleep that ends by time) is answered by rule 13, rule 38, States 1 and AC-63 as ruled in R64, and rulings R45, R46, R64, R67, R68, R69, R71 and R75 are carried as ruled with no new contradiction. All 8 sections are present; the registry values for the touched knobs agree.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] States and Transitions 1, Wary row: a creature that wakes into Wary has sensed nothing, but the row says "Turns to the last place it sensed something"; add "or stands as it was if there is none" (rule 14 already says so for harm that was not the party's)
- [RECOMMENDED] AC-86: "never ends on the far side" holds because a body 0.2 s into a fall is about 0.5 m below the far edge at `fall_accel` 22, which is over `step_height` 0.4; say "with `fall_accel` at its starting value" so a changed knob does not silently change the answer
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 9473ef22f4011e5fbfce0fdc3d77b2c68948e567
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 5d0cb645a76dc7019a4f9ab92ef9827a60be674b
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 273a9e07d0072cfc8a2e124b32ff05ea5c563095
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 736488658b6b566c3c99805b67be2d9a9ca9f385
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 7733e1e446ae8652d6ea6a433b9f544f93c23c0e
Reviewed-Content-Hash: design/gdd/game-concept.md cedea406123bd90c4ba4a3584f18b25663c2306a

## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches (rule 42's act table, States and Transitions 1, AC-86) was re-read whole; untouched sections stand on the earlier reviews. The diff has three edits: the sling's stone is noted as drawn 0.2 m across so it throws a shadow, with its hit radius kept at 0.15 m (R80, carried as ruled; registry `act_sling_shot` unchanged and agrees); the Wary row gains "or stands as it was if there is none"; AC-86 now names `fall_accel` 22. All 8 sections are present.
Prior verdict resolved: Yes; both of the closing check's recommended revisions were applied
Findings:
- none
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 711f892836138a259ca95d5fe88db33a10890f83
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1

## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change; the registry's two changes (`target_speed` gains `speed_floor` 0.3 m/s, and a new `idle_gap` entry owned by `hud.md`) were read against it, and the document names neither them nor `idle_blink_gap` or `idle_glance_gap`; the walking figures it relies on (5.0 and 3.75 m/s) are unchanged. Everything else stands on the earlier reviews.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 711f892836138a259ca95d5fe88db33a10890f83
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 84335d85627adf74f5866c1ccd255e14acd901bf
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 9b2c6dd1d629973bd322b89fa1c5b33785f2660a
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 56595b9a0071e6d2964ec515593b2260cea274a6
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 22c4d7d88e620eed57302f70a40e8f47e687f3b9
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c

## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document and of the registry from 2754054 to 7f95b04 was read (after the third cross-document check and ruling R91): the Status line now reads Approved, and the `sling_shot` row says the 0.2 m stone throws a shadow at the starting `shadow_min`, 0.15 m, which matches the registry's `shadow_min` entry (this document is a reader) and leaves the hit radius at 0.15 m. Everything else stands on the earlier reviews; related documents are stamped here because today's cross-document check covered them, not because they were re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 965a8a850516ca33bb93dd29ffbeafc6141070bf
Reviewed-Content-Hash: design/gdd/conditions.md 4710d2a92d198ee0a9f746a1c4a6459604c86bad
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 4c2fc918e6f29bb959f5ce83b72c520d3e3fc6dc
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 41edf54fe9b571e70838ed5726ed8c00004f1db7
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 828882b8a99b5cbab699d186638b9da00b282d86
Reviewed-Content-Hash: design/gdd/hero-actions.md 11b43aca56dd495fcbd38d0b5e711e31962700c8
Reviewed-Content-Hash: design/gdd/heroes-and-party.md f156a23fa54746da7ed57409bcef9e59bf44dfe2
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 9e498b8e2d6c3dc3d36083cb91680143fe4b087f
Reviewed-Content-Hash: design/gdd/hud.md f494b756a7925bb2d07b600471c0c6cc6f3807d2
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md e20955212dd81d600d886e914327d0b7278dec88
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md c745021e4e1ece0d1a59651771c0e15b51d40faf
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md 81c301a5d693e9a35271c715b5a3b5c1e478aaf9
Reviewed-Content-Hash: design/registry/entities.yaml 31bbb48d4d3f65ad3c1cf73b86ee5a26a48f22e1

## Review — 2026-12-12 (stamp after rulings R92 to R95) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document and of the registry from 7f95b04 to f792e54 was read (after the fourth cross-document check and rulings R92 to R95): rule 21's caveat and the paragraph under each yardstick for a party drawing a bow. The figures work again (3.75 and 2.81 m/s walking and backing, 3.75 running; 0.94 and 1.25 worse; 3.41 averaged, +0.41 against a `plodder`, -0.59 against a `slinger`; the 3.41 is Hero actions' own figure), and no changed registry entry names this document. Everything else stands on the earlier reviews; related documents are stamped because today's cross-document check covered them, not because they were re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 458de9063d8a5064eabb85f25a2841c93c8dea94
Reviewed-Content-Hash: design/gdd/conditions.md 4710d2a92d198ee0a9f746a1c4a6459604c86bad
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 566bbf2f16ec37d9ef4f2b13fd2c5fed83358a04
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 19a41dbd70b32cc4005bfc610d16723bdfffe4f2
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 7b9b6fa5275846098973796d6490e0b03f839754
Reviewed-Content-Hash: design/gdd/hero-actions.md c872ee2b22d79d65883ac314a9e81a6eaab08498
Reviewed-Content-Hash: design/gdd/heroes-and-party.md f156a23fa54746da7ed57409bcef9e59bf44dfe2
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 9e498b8e2d6c3dc3d36083cb91680143fe4b087f
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 6ccb10d216a5f366ab2f3ef3ac0f68cd7e71635d
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d42c64db544d187760e3c0af5ffa75b32efabc1f
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md a14cb863ec73e428f1928357c25f0baa8bbab6d1
Reviewed-Content-Hash: design/registry/entities.yaml 27e5c7478b94b7ee2b52272ffa17e2ff7af1086b

## Review — 2026-12-12 (stamp after ruling R96) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change from f792e54 to 638b7f0; the registry's two changed notes (`body_radius` and `body_height` now name an upright cylinder flat at both ends, no value changed) were read against it, and nothing in it assumes rounded ends (its rule 1 already makes every body an upright cylinder). Everything else stands on the earlier reviews; related documents are stamped because the cross-document confirming look covered them, not because they were re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 458de9063d8a5064eabb85f25a2841c93c8dea94
Reviewed-Content-Hash: design/gdd/conditions.md 4710d2a92d198ee0a9f746a1c4a6459604c86bad
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 566bbf2f16ec37d9ef4f2b13fd2c5fed83358a04
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 19a41dbd70b32cc4005bfc610d16723bdfffe4f2
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 7b9b6fa5275846098973796d6490e0b03f839754
Reviewed-Content-Hash: design/gdd/hero-actions.md c872ee2b22d79d65883ac314a9e81a6eaab08498
Reviewed-Content-Hash: design/gdd/heroes-and-party.md f156a23fa54746da7ed57409bcef9e59bf44dfe2
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 9e498b8e2d6c3dc3d36083cb91680143fe4b087f
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md f94033b7c3171f33c1ecb6789b06c1499f8ff188
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 788ba6d0bce9b018aca3c65043af1c2978f8a63b
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R97) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R97 carried into this document what the architecture records settled. In Creature behaviour, rule 3 puts the timing of every creature's act before thinking, and rule 39 says one change announces in the order of its table and a release is shaped like a hero's. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 458de9063d8a5064eabb85f25a2841c93c8dea94
Reviewed-Content-Hash: design/gdd/conditions.md f839fd47c0429820f2aee4e823bb6f8a89673394
Reviewed-Content-Hash: design/gdd/creature-behaviour.md f421c4a97dded8809d760a882d5411cc0bda1655
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 19a41dbd70b32cc4005bfc610d16723bdfffe4f2
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 12a357b423a719060fbaeddddf6b79585ea640cb
Reviewed-Content-Hash: design/gdd/hero-actions.md 7f3c2562aa7fec004461cb9ce2b91c77a6aa065a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 809f280e1c6794f018c36de36828740e1ac3068e
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 7e75625eb73ddf832d4184ef925ed1b1c10c6036
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md f94033b7c3171f33c1ecb6789b06c1499f8ff188
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d22429641c7763a4ac767eb332c7aece93f4b115
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R98) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R98 carried into this document what the last architecture records settled. In Creature behaviour, rule 35 now owns the flinch pose (laid over the current act, sized by the quality of the blow that staggered). Rules 17, 18, 23 and 37 gained readings: the no-way timer waits while a path request is queued or the place is loading, far goals are walked in legs, deep water is ground a creature never walks onto, and a creature that comes to rest on deep water dies. The Edge Case "The feet" now says a moving part of a place pushes a creature as it pushes the party, and the open question on how many creatures may think in one place is closed by reference (24, a proposed figure). No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 154364dbe78fbb32df13b1928f3f9fd777f3d3fc
Reviewed-Content-Hash: design/gdd/conditions.md 82c8715c531ad4225e342a35c78945c20a8ade37
Reviewed-Content-Hash: design/gdd/creature-behaviour.md fd27cbb175c300a72fcd2115f6c2e941104a9ea8
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 4693519e082984a48608788470a40b1ba8e2c2c3
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 20dfe29f5d2b4decab227b846a44d4cd230f8e48
Reviewed-Content-Hash: design/gdd/hero-actions.md 7f3c2562aa7fec004461cb9ce2b91c77a6aa065a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 809f280e1c6794f018c36de36828740e1ac3068e
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md d1ab0b9f4c485c463b7b3f897588eb8deecb04fb
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 72df4b44ef6e1526d26b42ae387372433576c7b8
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 833964fb9fe6b971d672cc9f6aed80d82af8a00b
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 6c332a721303d419d4fc459b84aeb940d52e2eb4
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R99) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R99 carried into this document what the architecture review settled. In Creature behaviour, rule 23 now says every asking creature is answered within 24 frames and walks its present path meanwhile, and rule 37, with pointers in rule 30 and the gameplay-programmer note, says a frame covers at most 12 ground pieces of one creature's move, so a long push or lunge is carried into the next frames (point 7). The Open Question on placement checks for barring creatures is closed by reference to the bake's checks (point 10). No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md a130235f9514184b364c5aa4b1c91e9b2e44762c
Reviewed-Content-Hash: design/gdd/conditions.md eedaabd18a9c2331cbaa42c69332d460e718e928
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 77b2ec462c3f820c05b470309d140580163e88d5
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 4693519e082984a48608788470a40b1ba8e2c2c3
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 4829b91a3df78805dd89da151c16f20a08e99eac
Reviewed-Content-Hash: design/gdd/hero-actions.md 2ef6148bcb9e6b8b4be910f0505ea43ef501f80a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 4056ddc96445e1b7d74b5acfffbba7a240388df8
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md f0b33483bd055fcfd0a332f06b6927a03564b945
Reviewed-Content-Hash: design/gdd/hud.md 188615d5021dc4f26be16756d30a33b9b63ba541
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 11ec73fa1b2c70692602011f5cf92486eba6ef79
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R100) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R100 changed nothing in this document. Cross-document files changed; this document's text did not. R100 changed Combat presentation and feedback (how a burst's light comes on and where it stands, soft cards, a proposed rule for the carried light in sun), the systems index's rows for systems 4 and 11, and the rulings file; this log stamps those. The registry gained four constants of Combat presentation's (`light_start_share`, `soft_card_life`, `soft_card_cover`, `carried_light_ease`) and three of its notes changed (`light_rise`, `bright_full`, `piece_life`); this document uses none of them, and no older value changed. Nothing in those changes contradicts this document. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md c06072e7949284ea47b6840db599831c45adcb74
Reviewed-Content-Hash: design/gdd/conditions.md eedaabd18a9c2331cbaa42c69332d460e718e928
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 77b2ec462c3f820c05b470309d140580163e88d5
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 4693519e082984a48608788470a40b1ba8e2c2c3
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 4829b91a3df78805dd89da151c16f20a08e99eac
Reviewed-Content-Hash: design/gdd/hero-actions.md 2ef6148bcb9e6b8b4be910f0505ea43ef501f80a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 4056ddc96445e1b7d74b5acfffbba7a240388df8
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md f0b33483bd055fcfd0a332f06b6927a03564b945
Reviewed-Content-Hash: design/gdd/hud.md 188615d5021dc4f26be16756d30a33b9b63ba541
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 4cb061c6486ca02e097678cc79a1cb0d4e060600
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md b79f46e1671df304f7ddd62d4363d77530d955c7
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
