# Review log: Party movement and camera

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 5 | Recommended: 14
Summary: All 8 required sections are present and the arithmetic holds at the starting values, so the verdict does not rest on structure or maths. It rests on five things a programmer would trip on. One knob name collides with a registered constant of another system. The Staged-mode edge cases and AC-37 contradict Game flow, which stops the world clock in Staged. The safe-ground rule (17) has a garbled sentence at its centre. The causes of a return are not listed, although Hits branches on them. AC-39 names a machine that does not exist. The rest are polish and stale text.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design rule 17, Edge Cases, Tuning Knobs (lines 273, 748, 958): `stuck_time` (2.0 s) is already registered to combat-presentation-and-feedback.md as 20 s, the life of a spent shot.
- [BLOCKING] Edge Cases "Walking" (681-685), "The view" (825-827), AC-37 (1415-1419), AC-22 (1346-1347): they describe a Staged or Watching mode with the world still running, so the body still falls and rides. Game flow rules 4, 5 and 11 stop the world clock in Staged, and Exploring is the only Running mode.
- [BLOCKING] Detailed Design rule 17 (267-277): "While the body has stood on still ground it can walk on for `safe_ground_time` (1.0 s), that spot is remembered" does not say which spot is kept or when it is updated.
- [BLOCKING] Rule 17, Edge Cases "Water" and "Falling", AC-19: the causes of a return are not a closed list, and the stuck cause has no name. Hits rule 23 charges 15%, 15% or 0 by cause.
- [BLOCKING] AC-39 (1426-1429): "the machine the project names as its lowest" does not exist. technical-preferences.md has no target hardware.
- [RECOMMENDED] Formula 1: stated output range is true only at starting values; 270 degrees in one frame is possible inside the stated knob ranges.
- [RECOMMENDED] Rule 10 and AC-12: the uphill part of `move` on a too-steep slope, the steering speed during a slide and the "5.0 m/s along the slope" unit are not stated.
- [RECOMMENDED] Rule 16 and the state table: how long the mover's carried speed lasts after stepping onto still ground is not stated.
- [RECOMMENDED] Rule 15 and Edge Cases "Pushes": a later weaker push erases a larger one still running, so a steady wind cancels a blast.
- [RECOMMENDED] Rules 9, 19 and 20, AC-11: no curve for step smoothing, the landing dip or the view's return; AC-11's quarter-step-per-frame limit may fail an eased curve.
- [RECOMMENDED] Cross-References (1181), Edge Cases "Creatures" (779-781), header (8): stale; systems 12 and 13 are written and have answered.
- [RECOMMENDED] AC-12, AC-14, AC-16, AC-33: set-ups that rule 18 forbids, cannot occur at the default `max_world_step`, or have no stated distance.
- [RECOMMENDED] State table (366): "drops away faster than the body follows" has no number.
- [RECOMMENDED] Tuning Knobs `eye_height` (911): the safe-range ends break the knob's own constraint.
- [RECOMMENDED] Edge Cases "Gaps" (714-717) and rule 25: the 3.5 m figure leaves out a mover's carried speed.
- [RECOMMENDED] Rule 24 (324-329) and the AC preamble: "steps of the world clock" and interpolation assume a fixed step, but Game flow's step is one per drawn frame.
- [RECOMMENDED] AC-24 (1351-1356): the footfall count depends on a starting `step_phase` that is not stated.
- [RECOMMENDED] Rule 17 and Edge Cases "Water": when a return from deep water fires is not stated ("comes to rest" against "falls or is carried into").
- [RECOMMENDED] Game Feel acceptance criteria (1118-1136): "no tester" has no tester count.
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md bbd94acc0640cd6dce0d77e79a10e7be7576aef4
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 523ca167086efb8abf5e03de9dd7818499680b97
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 53643fa7b230810f8cb4b1a777fca1418412af43
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 4374a2cec94eda9fcb3b325e88ceba2f0dd08175
Reviewed-Content-Hash: design/gdd/creature-behaviour.md c8c4f9982667edb49dc7a30166b42f982f3caadc
Reviewed-Content-Hash: design/gdd/conditions.md 56e116782a612e2308b8d0b31a28b8959a96f423
Reviewed-Content-Hash: design/gdd/hero-actions.md 2c0bc206ae3e9548ba2b934391e7fc683f3988e4
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md f9792de3a96b4c3c4c3bbe05fa8a73eb90306cca
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106
Reviewed-Content-Hash: design/art/art-bible.md dbf7926c6650b6a822d746eb9a88c70e558c3482
Reviewed-Content-Hash: .claude/docs/technical-preferences.md 0a8dc2452d793278bc6e45b50db36f9009b2d00d

### Full report

## Design Review: Party Movement and Camera
Specialists consulted: none (lean mode, one independent reviewer). The three standing checks were applied by the reviewer: game design (Player Fantasy), systems (boundary values in every formula), QA (each acceptance criterion).
Re-review: No — first review. No earlier review log existed.

All line numbers refer to the file as hashed above (94,296 bytes). It was read in full by heading ranges: Summary, Overview, Player Fantasy, Detailed Design (rules 1-25, States and Transitions, Interactions), Formulas 1-8, Edge Cases, Dependencies, Tuning Knobs, Visual/Audio, Game Feel, UI Requirements, Cross-References, Acceptance Criteria AC-01 to AC-39, Open Questions. Nothing was left unread.

Owner decisions are fixed and not reviewed: the verbatim instruction of 2026-12-08 ("Stop asking so many questions man. You have free reign. You know what I want."), and the exponential fall cost of 2026-12-12 (a ruling in another document). Everything else in the target is the authoring agent's decision and was reviewed, including the three Open Questions the agent marked for the owner.

### Completeness: 8/8 sections present (8 required at workflow `full`)
`gdd-structure-check.sh` printed PRESENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. No ABSENT or PLACEHOLDER. Every section was spot-read and none is an empty heading. Formulas carries variables, ranges and worked examples for all 8 formulas. Tuning Knobs carries safe ranges and effects. The extra sections (Visual/Audio, Game Feel, UI Requirements, Cross-References, Open Questions) are present and filled.

### Dependency Graph
Declared and implied dependencies against `design/gdd/`:
- ✓ input-and-bindings.md (1) exists
- ✓ game-flow.md (6) exists
- ✓ heroes-and-party.md (7) exists
- ✓ hero-actions.md (8) exists
- ✓ hits-damage-and-defence.md (9) exists
- ✓ conditions.md (10) exists
- ✓ creature-behaviour.md (12) exists
- ✓ creature-roster-and-threat-reading.md (13) exists
- ✓ sound-playback-and-mix.md (36) exists
- ✓ combat-presentation-and-feedback.md (31) exists
- ✓ design/art/art-bible.md exists
- ✗ 3 World structure and area loading: NOT FOUND (index: Not Started)
- ✗ 4 Period rendering: NOT FOUND
- ✗ 5 Interaction: NOT FOUND
- ✗ 14 Shortcuts and mechanisms: NOT FOUND
- ✗ 15 Rest shrines, defeat and return: NOT FOUND
- ✗ 26 World state and object identity, 27 Save and load, 28 Settings: NOT FOUND
- ✗ 39 Staged entrances, 41 Onboarding, 42 Accessibility options, 46 Set-piece stealth: NOT FOUND

The missing ones are all later in design order. The document says so in Cross-References for 14, 3, 26 and 27 ("not yet written"). It wrongly says so for 12 and 13, which now exist (Recommended 6).

Bidirectionality of the written ones, checked in the other documents:
- Input and bindings: names this system as the reader of `move` and `look` and lists `walk_slowly` (rule 4 table and rule 19). ✓
- Game flow: lists system 2 as "Hard. Moves on the world clock." ✓
- Heroes and party: line 859 matches the stat's base, lowest, highest, step and tier. ✓
- Hits: rules 22 and 23 and line 693 name this system. ✓
- Conditions: rule 13 matches. ✓
- Hero actions: rule 19 matches. ✓
- Creature behaviour: rules 1, 7 and 25 match. ✓
- Sound: line 453 matches. ✓
- Combat presentation: rule 5 (no body, no shadow) and rule 32 (view kick, 3.0 degrees top of the table) match. ✓
- Systems index: row 2 lists 1, 6 and 7. The six dependants the document names are the six the index lists. ✓

### Registry Values
Search: the 332 entry names from `grep -E '^  - name:'` were each searched whole-document, case-insensitive, with `_` as `[_ ]`. 26 of them occur (`level_in_force`, `world_step`, `look_rate`, `stat_final`, `target_speed`, `max_world_step`, the 12 owned constants, `bar_gap`, `stuck_time`, plus the ordinary words `lean`, `quality`, `harm`, `heard`, `standing` and `clock_steps`, which are prose and not references). The owned entries were checked line by line against the registry.

Values that agree: `walk_speed_base` 5.0 (rule 5, formula 7, AC-06, knobs); `walk_speed_min` 1.5; `walk_speed_max` 9.0; `back_factor` 0.75; `body_radius` 0.4; `body_height` 1.8; `eye_height` 1.6; `step_height` 0.4; `max_slope` 40; `wade_depth` 0.5; `push_speed_max` 8 (including 1.2 m carried); `platform_speed_max` 6; `target_speed` expression and output range [0, 9.0]; `look_rate` range -3 to 3; `max_world_step` 0.10 (range 0.05 to 0.25); `world_step` range [0, 0.25]; `level_in_force` levels; `bar_gap` 0.1 (cited only in Open Questions). The Hits figures quoted in Open Questions (`safe_fall` 3.0, 5% start, 2.5 m doubling, 13.8 m, 15% return) match the registry.

One conflict:
- Line 273 (rule 17), line 748 (Edge Cases, "Safe ground") and line 958 (Tuning Knobs): `stuck_time` is given as 2.0 s, the time inside something solid before a return. The registry entry `stuck_time` is owned by design/gdd/combat-presentation-and-feedback.md (rule 15): 20 seconds, how long a spent shot stays in the world, with `stuck_max` 12 beside it. Same name, different meaning, a factor of ten apart. See Required item 1.

Registry gap (not a conflict): about 30 numeric knobs owned here are not registered (`careful_factor`, `accel_time`, `stop_time`, `air_control`, `shove_delay`, `shove_factor`, `wade_factor`, `fall_accel`, `fall_speed_max`, `push_decay_time`, `safe_ground_time`, `place_search`, `step_smooth_time` and the view knobs). Other documents cite `careful_factor`, `shove_delay` and `shove_factor` already (creature-behaviour.md lines 1495-1498).

### Required Before Implementation

1. **[registry] `stuck_time` is already taken (rule 17, line 273; Edge Cases, line 748; Tuning Knobs, line 958).** This document: "it is held inside something solid for `stuck_time` (2.0 s)". Registry: `stuck_time` = 20 s, a spent shot's life (combat-presentation-and-feedback.md, rules 15; knob table line 1485). Two systems would read one data key and get two meanings. Fix: rename this document's knob to `stuck_return_time` at all three lines and add it to the registry. Do not rename the combat-presentation one: it is registered and in its Tuning Knobs.

2. **[contradiction with Game flow] Staged and Watching modes are described as running worlds (Edge Cases lines 681-685 and 825-827; AC-37 lines 1415-1419; AC-22 lines 1346-1347; States line 363).**
   - Edge case, line 681: "If the Exploring context ends while `move` is held and the world still runs (a staged mode): `move` reads as nothing and the body stands within `stop_time`. It still falls and is still carried by a mover."
   - Line 825: "If the view is borrowed while the body is falling or on a mover: the body goes on falling or riding."
   - AC-37: "WHEN the context changes from Exploring to Watching while the world runs, THEN it stands within `stop_time`".
   - Game flow rule 4 (lines 134-139): Staged "the world holds still, except for the things the mode names as its performers... the party and every other creature do not" move. Rule 5 (line 151) and the state table (line 350): the world clock is stopped in Staged. Rule 11 (line 211): "Today that means Exploring alone" is Running. Every mode with the Watching context (Defeat, Entrance) is Staged.
   - Inside the document, rule 2 (lines 133-135) says a held body is held "speed and all, and goes on exactly as it was", and the state table (line 363) puts Staged in Held, where the player can do "Nothing". AC-22 (line 1347) then expects "the body's own walking speed is 0 while the view is away", which sits badly with "speed and all".
   - So there is no moment when the context is not Exploring and the body still runs. A programmer cannot implement "stands within `stop_time`" and "keeps its speed" for the same Staged moment, and AC-37 cannot be set up as written.
   - Fix: delete the two edge cases and the "falls or rides while staged" clause, or restate them for Stopped/Staged as "the body is held exactly as it was; on resume it continues from that speed and the then-current `move`". Rewrite AC-37 as "WHEN the level in force goes to Staged and back, THEN the speed and place are unchanged across the hold and the body reaches its target within `stop_time` if `move` was let go during it". Rewrite AC-22's last clause as "the body does not move", dropping "walking speed is 0". If the intent is that the party can fall during an entrance, Game flow rule 4 and the Entrance mode's list of performers must say so. That is a decision for the owner or for system 39, not something to leave implicit.

3. **[rule with no stated outcome] Safe ground: which spot is kept (rule 17, lines 267-277).** The sentence reads: "While the body has stood on still ground it can walk on for `safe_ground_time` (1.0 s), that spot is remembered as **safe ground**." As written it does not say which spot is remembered, or whether the spot is only recorded after standing still. The knob row (line 957) says "Safe ground lags behind the party", AC-19 (lines 1312-1321) fixes two points (a 1.5 s stand then a 2 m walk returns to A; a 0.5 s ledge crossing is not returned to) and Edge Cases (line 750) says "at most a second's walk". All of these fit a continuously updated trailing point. They also fit "the last place the party stood still for 1.0 s", which can be minutes back. Two programmers would build these differently, and that rule is the net under every fall.
   Fix: write the rule as an algorithm. Example: "Each step, if the body has been in contact with still ground continuously for at least `safe_ground_time` (on the world clock), the point where it stood `safe_ground_time` earlier on that ground, with the facing it had then, becomes safe ground. A mover is never safe ground. Standing, walking and sliding on still ground all count. Contact lost or on a mover resets the count to 0." Add an AC with a long walk (say 8 s at full speed on flat floor, then off a ledge) to show the trailing point.

4. **[term used but not defined] The causes of a return are not a closed list (rule 17 lines 267-277; Edge Cases lines 729-731, 756-760; AC-19).** Rule 17 says the return "is announced with its cause" and gives three triggers. Edge Cases name two cause strings ("fell out of the area", "deep water"). The third trigger, "held inside something solid", and the catch-all, "anywhere else it cannot stand", have no named cause. Hits rule 23 (lines 504-508) and formula 8 charge `return_pct` (15%) for a fall out of the area or coming to rest where it cannot stand, and nothing for "stuck", so Hits must tell them apart by cause. The two rules lean on a list that does not exist.
   Fix: in rule 17 define the three causes by name (for example `fell_out_of_area`, `cannot_stand` with deep water as its commonest case, and `stuck`), say which of rule 17's triggers announces which, and add that Hits charges nothing for `stuck`. Pin the cause to AC-19 for each. Without a list Hits' own AC-"stuck" (hits doc line 1827) cannot be run against this document.

5. **[acceptance criterion nobody could pass] AC-39 (lines 1426-1429).** "one step of this system takes no more than 0.5 ms on the machine the project names as its lowest". The project names no machine: `.claude/docs/technical-preferences.md` line 44 reads "Memory Ceiling: [TO BE CONFIGURED — set once target hardware is chosen]". The criterion cannot be passed or failed. Fix: tie it to something that exists, for example "no more than 3% of the 16.6 ms frame budget (0.5 ms) on the machine the test suite runs on, noted in the test record", and say the figure is re-set when target hardware is chosen. Or mark the AC Advisory until hardware is named.

### Recommended Revisions

1. **[systems-designer] Formula 1 output range (line 437).** "−54° to 54° in one frame at the extremes" holds only at the starting values. Inside the stated ranges the extremes are 3.0 (look_rate) × 360 (`turn_speed_yaw`) × 0.25 (`max_world_step`) = 270° in a frame, which is the spin rule 3 says the clamp prevents. Fix: state 270° as the true bound, and add to Knobs that raising `max_world_step` and `turn_speed_yaw` together defeats the guard, or cap one of them.

2. **[systems-designer] Sliding (rule 10, lines 209-212; AC-12).** Three gaps. (a) "Steeper ground cannot be walked up" never says what happens to the uphill part of `move`; at 5.0 m/s against a 4 m/s slide the body would climb unless the part is discarded. (b) "Can still steer across the slope" gives no speed (full `party_walk_speed`, or `air_control`-scaled?). AC-12 only tests "at least 0.5 m". (c) "5.0 m/s along the slope" in AC-12 reads speed along the surface, while formula 3 gives a speed with no stated plane. Fix: state that the uphill component is dropped, give the sideways steering speed, and say whether speed is along the surface or horizontal.

3. **[gameplay-programmer] Carried speed ends when? (rule 16, line 256; table line 371).** "A body that walks or is carried off a mover keeps the mover's speed until it lands or stops." Stepping from a mover onto still ground is neither a landing nor "In the air". It is unclear whether the body keeps sliding at the mover's speed on still ground, and what "stops" means. Fix: "The carried speed is kept only while In the air and ends at the first contact with ground, still or moving."

4. **[game-designer] Push replacement erases a larger push (rule 15 line 248; Edge Cases lines 785-786).** "A new push replaces what is left of the last one." A steady wind or any small push, one frame after a blast, cancels most of the blast. Rule 15 itself names "a wind" as a push source. Edge Cases keep the faster only for pushes in the same step. Fix: the new push replaces the old only if its speed is at least what is left, or the two combine and are held to `push_speed_max`. State it and extend AC-17's replacement case.

5. **[gameplay-programmer] No curve for the view's own movements (rules 9, 19, 20; Game Feel lines 1090-1092; AC-11 lines 1256-1258).** Step smoothing, the landing dip (the shape of its down and up) and the view's return have a time and a size but no function. Game Feel says "eased". AC-11 demands that the view changes by "no more than a quarter of the step in any one drawn frame at 60": a linear ramp over 0.08 s gives 0.208 of the step per frame, but a smoothstep peaks near 0.31 and would fail. Fix: add a short formula 9 for these (curve, start, end) or state the curve, then check the AC against it.

6. **[stale text] Things other documents have since answered.**
   - Cross-References line 1181: "12 Creature behaviour, 13 Creature roster and threat reading (not yet written)". Both exist.
   - Edge Cases lines 779-781: "Whether a barring creature may do that is an open question for systems 12 and 13." Open Questions (line 1459) and creature-behaviour.md rule 25 say no, kept by placement with a check (its AC-41). Update the edge case to cite it.
   - Header line 8 (Creative Director note) still states concern (1) as standing; amend it to point at the same answer, and keep the note that the owner has not seen it.
   - Rule 11 line 222: "Without that system a fall harms nobody" reads oddly now that Hits is written; keep or reword as a statement about the stand-in only.

7. **[qa-lead] Acceptance set-ups that cannot happen or have no size.**
   - AC-12 (line 1263) "placed in the air above the 45° slope" and AC-16 (line 1291) "the party dropped onto a creature": rule 18 moves a placed party to free ground and stands it still, so "placed in the air" is not possible. Use "walks off a ledge onto".
   - AC-14 (line 1277) "one step of 0.25 s": at the default `max_world_step` (0.10, registry) no step can be 0.25 s. Say "with `max_world_step` set to 0.25".
   - AC-16 (line 1287) "six such creatures in a closed ring round the party ... outside the ring within 3 s": no ring radius. At 1.75 m/s after 0.25 s a ring 5 m out fails and one 2 m out passes. State the radius.
   - AC-33 (line 1400) "along the second's direction" contradicts "in either order". Say "along the 6 m/s push's direction".
   - AC-16 (line 1291) "on the floor within 2 s": the slide-off direction from a flat creature top is not defined in rule 14 (line 242). Add "away from the creature's centre".

8. **[gameplay-programmer] "Drops away faster than the body follows" (state table line 366).** This decides whether a descent fires "left the ground" and "landed" (which Hits and Creature behaviour read). Rule 9 only covers stairs. Slopes up to 40° walked down at 9 m/s drop 7.6 m/s. Fix: one number: "the body stays on the ground while the drop under it in one step is no more than `step_height`".

9. **[systems-designer] `eye_height` safe range (line 911).** The knob says "must stay under `body_height` less 0.15". `eye_height` up to 1.7 with `body_height` down to 1.7 (both inside their safe ranges) gives a gap of 0. The roof clearance in Edge Cases (line 818) is 0.17 at the defaults and goes negative. Fix: narrow one range or add the constraint to the "Knobs that work on each other" list.

10. **[systems-designer] The 3.5 m gap leaves out a mover's carried speed (Edge Cases lines 714-717, rule 25).** I reproduced the figures: 0.4 m drop in 0.19 s; 1.35 m at 5.0 m/s; about 3.2 m at 9.0 plus a decaying 8 m/s push (9×0.19 + 1.04 + 0.4 = 3.15). Rule 16 lets a body leave a mover keeping the mover's speed, up to 6 m/s. A body leaving a 6 m/s platform at 9 m/s in the platform's direction covers about 3.25 m with no push and about 4.3 m with one, past 3.5. Fix: add the mover case to the working, and either say gaps near movers need a higher far side or raise the figure.

11. **[gameplay-programmer] The clock model in rule 24 (lines 324-329) and the AC preamble (line 1196).** "the world clock steps 60 times a second" and "the picture moves smoothly between steps of the world clock" describe a fixed step with interpolation. Game flow formula 2 gives one world step per drawn frame, clamped. Both can hold if the engine runs a fixed physics tick, but that is an architecture choice the document does not make. State which. Also rule 24 says the stick turn is on "the world clock", while rule 3 and formula 1 put it on the interface clock; correct rule 24.

12. **[qa-lead] AC-24 (lines 1351-1356).** "two footfalls on stone" over 3.0 m depends on the starting `step_phase`: with 1.5 m between footfalls the count is 1 or 2 by phase. Formula 7 does not say what the phase is when walking starts from standing. State it (for instance, phase 0.5 at rest so the first footfall comes after half a step) and align AC-24 and AC-21.

13. **[systems-designer] When a deep-water return fires (rule 17, lines 267-273; Edge Cases lines 756-760; AC-19 line 1316).** Rule 17: "comes to rest in deep water". Edge Cases: "falls or is carried into deep water: it is returned." The first implies a wait and the second implies at once. Fix: state it as "on the first step the middle of the body is over deep water", or give a delay and a knob.

14. **[qa-lead] Game Feel acceptance criteria (lines 1118-1136).** "No tester describes the walking as 'sliding'" has no tester count or recording method; with 1 tester it passes by luck. Add a minimum number (for example 5) and where the notes are kept (`production/qa/`).

### Specialist Disagreements
None. No specialists were run in lean mode. The reviewer's own checks agreed with the authoring agent's lens notes except for the findings above. The document's own "systems-designer lens" note says "No input was found that gives a value the system cannot use". That holds at the starting values and, for formulas 3 to 8, across their ranges. It does not hold for formula 1's stated output range (Recommended 1).

### Nice-to-Have
- Rule 25 does not say why platforms are 1.6 m wide. Two body widths is the likely reason; say so.
- Fantasy check: circling a creature while keeping it central at 5 m/s needs a turn of about 286°/r a second (r in metres). A stick at 180°/s keeps a target centred down to about 1.6 m radius. Inside that, stick players must slow with `walk_slowly` or shift to a mouse. Not a defect (a close circle is already hard), but the combat room should test it. It is the same room that tests the 0.75 factor.
- Visual/Audio line 1031 says `bob_height` of 0.03 m "is about three lines of a 540-line picture for a wall 2 m away". At 60° over 540 lines, a wall at 2 m has about 4.3 mm per line, so 0.03 m is about 7 lines, and 14 from one extreme of the bob to the other. The note's own later paragraph says the picture is now 960 by 540. Recompute; open question at line 1466 already covers the shimmer risk.
- The product `walk_speed × careful × ground` factors can bring the party to 0.03 m/s at the extremes of the ranges (1.5 × 0.5 × 0.2 × 0.2), close to the "stop" rule 5 forbids. The player chooses `walk_slowly`, so this is acceptable, but rule 5's "kept by arithmetic" holds only for the stat, not for the speed.
- Game Feel line 1101: "the party stands where it stood" for a return describes the safe ground, not the spot it left; say "on safe ground".
- Register the unregistered knobs listed above, at least those other documents already cite.

### Senior Verdict
No creative-director agent was run (lean mode). The reviewer's synthesis: the design delivers its Player Fantasy. The feet are never taken (rules 5, 14, 15), the view answers the hand in the same frame (rule 3), starting and stopping are near-instant (rule 6) and the world never traps the body, because the barring-creature case has been closed by Creature behaviour rule 25. Free-but-not-safe is real: backing away costs a quarter of the speed, and a fall now costs by Hits rule 23. Pillar 4 is served, and Pillar 1 is served by what the body is forbidden to break (rules 8, 10, 13 and 25) and by the world's roads. The numbers hold at the starting values: all 8 formulas, the gap working, the AC arithmetic in AC-04, 06, 08, 13, 17, 21, 28 and 29. The five blocking items are about the seams between this document and others (a registry name, Game flow's staged level, Hits' causes, the missing hardware) and one garbled rule, not about the design. All five are small edits. Nothing here asks for the owner's decision except, possibly, whether an entrance may let the party fall (item 2), and that has a default (no).

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). 8 formulas, 25 rules, about 25 related systems, 3 Hard dependencies on written documents, and an open engine question (whether the engine's own walking body can do rules 9, 10, 12 and 16, Open Questions line 1456) that probably needs an ADR.

### Verdict: NEEDS REVISION
Five blocking items, 14 recommended. The whole document was read. Re-review once the five are fixed; the recommended items can go in the same pass.
