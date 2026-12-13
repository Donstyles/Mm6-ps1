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

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 4 | Recommended: 8
Summary: A re-review of the document as it stands after revision and the cross-document pass. All five blocking items of the first review are answered, and the document now follows rulings R17, R19 and R14. Four new blocking items remain, all small. The test for leaving the ground on a drop gives a frame-rate-dependent result and contradicts rule 9 and the registry. Loading a save sets safe ground two ways. Two equal pushes are resolved two ways, and Hits still says "the last". The timing of a return against its fade is not stated. The numbers hold at the starting values.
Prior verdict resolved: Yes (5 of 5 blocking items answered)
Findings:
- [BLOCKING] States table line 406, rule 9 (203-206), Tuning "Knobs that work on each other", registry `step_height`: the test for walking off a drop adds "the drop of a `max_slope` slope over the distance walked in that step", so a sheer drop of up to 1.9 m is walked down, not fallen, at 9.0 m/s and a 0.20 s step.
- [BLOCKING] Rule 18 (310-314) against rule 23 (357-361), AC-25 (1467-1471) and Edge Cases "Falling" (790-793): a placing "on loading" makes the placed point safe ground, but safe ground is also saved and AC-25 expects it back unchanged.
- [BLOCKING] Rule 15 (252-258) and Edge Cases "Pushes" (848-851): equal pushes resolve two ways (rule 15 replaces, the edge case keeps the first); Hits edge case (1284-1286) still says this system "keeps only the last".
- [BLOCKING] Visual/Audio (1104) against rule 17 (293-308) and AC-19 (1414-1416): the move is "on the first step" in the rules and after a 0.15 s fade in Visual/Audio; what the body does in the fade is not stated.
- [RECOMMENDED] AC-26 (1472-1477): a 0.05 m tolerance across 30, 60 and 144 frames a second cannot be held by the stated stepping.
- [RECOMMENDED] AC-21 (1444-1445): "landings from 0.3 m" cannot happen; rule 9 walks down any drop of 0.4 m or less.
- [RECOMMENDED] Rule 9 (203-209), AC-11: step smoothing has no rule for a second rise arriving before the first is done.
- [RECOMMENDED] Rule 10 (211-217), AC-12: "slides down at up to `slide_speed`" gives no ramp, and a creature's flat top has no slope direction to follow.
- [RECOMMENDED] Rule 17, Open Questions (1581): safe ground across a crossing between areas has no stated outcome.
- [RECOMMENDED] Formula 3 (521-552): inside the stated ranges the target speed reaches 0.0045 m/s, which is a stop, against rule 5's "kept by arithmetic".
- [RECOMMENDED] Header (3-8), rule 11 (227-228): stale text ("a fall harms nobody", Status, Last Verified).
- [RECOMMENDED] Registry: about 25 knobs owned here are still unregistered, and the `step_height` note must follow item 1.
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 3f8530d7af7f5d4a09c8df5d0d02aa59235ae910
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/game-flow.md c5c7db758295ca2ff67d99b7bfe5b9fcfc358094
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b6c24fa3cc5ee35b201f97f5f3804cefffd421e1
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 17d6434168d52c3ba0e196c30b243841207d1839
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 36e87ceb8b859c5934467609c48ef4575775a991
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 269e4611c4ed114d575d49c53c67a28a7cbfecc1
Reviewed-Content-Hash: design/gdd/conditions.md 81914657edae74751691c37d4d9009037cfb8003
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 2ec50f9eb1d03ddb7649670a55eaa0037f4e9c25
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317
Reviewed-Content-Hash: design/art/art-bible.md 7aed66e3f3205a9b5c47e75e014d9c966706c2c4
Reviewed-Content-Hash: .claude/docs/technical-preferences.md 0a8dc2452d793278bc6e45b50db36f9009b2d00d

### Full report (second review)

## Design Review: Party Movement and Camera
Specialists consulted: none (lean mode, one independent reviewer). The three standing checks were applied by the reviewer: game design (Player Fantasy), systems (boundary values in every formula), QA (each acceptance criterion).
Re-review: Yes. The prior verdict was NEEDS REVISION on 2026-12-12 (5 blocking, 14 recommended). The freshness check printed CHANGED for the target, the registry and ten stamped documents, so the full review was run.

Line numbers refer to the file hashed above (1,607 lines, 105,703 bytes). It was read in full by heading ranges: header, Summary, Overview, Player Fantasy, rules 1 to 25, States and Transitions, Interactions, Formulas 1 to 8, Edge Cases, Dependencies, Tuning Knobs, Visual/Audio, Game Feel, UI Requirements, Cross-References, AC-01 to AC-39a, Open Questions. Nothing was left unread. Owner decisions are fixed and not reviewed: the verbatim instruction of 2026-12-08 and the exponential fall cost of 2026-12-12 (a ruling of another document). Rulings R4, R14, R15, R17, R19 and R22 were checked against the document and are followed.

### First review's blocking items
| # | First review's item | Status |
|---|---|---|
| 1 | `stuck_time` collides with the registered 20 s constant of Combat presentation | ANSWERED. Rule 17 table (line 301), Edge Cases (804), Tuning Knobs (1036) and Open Questions (1591) use `stuck_return_time`. The registry holds it (value 2.0, owner this document, referenced by Hits). `stuck_time` is left to Combat presentation. |
| 2 | Staged and Watching described as running worlds, against Game flow | ANSWERED. Rule 2 (132-135), Edge Cases (729-734, 788-789, 890-896), AC-22 (1453-1454), AC-37 (1525-1533) and the Held state (402) now say the body is Held, speed and all, and does not walk, fall or ride in Staged or Stopped. This matches Game flow rules 4 and 11 and ruling R17. |
| 3 | Safe ground: which spot is kept | ANSWERED. Rule 17 (277-291) is now an algorithm: a count of unbroken time On ground, and safe ground is the point where the feet were `safe_ground_time` earlier. AC-19 (1410-1428) pins it with the 8 s walk and the 0.5 s ledge. |
| 4 | Causes of a return not a closed list | ANSWERED. Rule 17 (293-301) has a closed table: `fell_out`, `cannot_stand`, `stuck`. Hits rule 23, formula 8 and its AC use the same three names, and `stuck` costs nothing. AC-19 ends on the closed list. |
| 5 | AC-39 names a machine that does not exist | ANSWERED. AC-39 (1540-1544) counts shape sweeps and probes and is a normal criterion. AC-39a (1545-1548) holds the 0.5 ms and is ADVISORY until the reference machine is named, as ruling R14 asks. |

All 5 answered. Of the first review's recommended items, 1 to 14 were each addressed in the text (formula 1 range 216 degrees, rule 10 slide, rule 16 carried speed, rule 15 replacement, rules 9, 19 and 20 curves, stale text, AC set-ups, the drop test, `eye_height`, the 4.5 m gap, rule 24 clock model, `step_phase`, deep-water timing, tester count). One of them, the drop test (first review's Recommended 8), was answered in a way that is now Required item 1 below.

### Completeness: 8/8 sections present (8 required at workflow `full`)
`gdd-structure-check.sh` printed PRESENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. No ABSENT or PLACEHOLDER. Every section was read and none is an empty heading. Formulas 1 to 8 carry variables, ranges, examples and boundaries. Tuning Knobs carries safe ranges and effects for every number in the rules.

### Dependency Graph
- ✓ input-and-bindings.md (1), game-flow.md (6), heroes-and-party.md (7), hero-actions.md (8), hits-damage-and-defence.md (9), conditions.md (10), creature-behaviour.md (12), creature-roster-and-threat-reading.md (13), hud.md (30), combat-presentation-and-feedback.md (31), sound-playback-and-mix.md (36), design/art/art-bible.md: all exist, and each has its row in Dependencies (ruling R15).
- ✗ 3 World structure and area loading, 4 Period rendering, 5 Interaction, 14 Shortcuts and mechanisms, 15 Rest shrines, defeat and return, 26, 27, 28, 39, 41, 42, 46: NOT FOUND (all later in design order; the document says "not yet written" only for these).
- Bidirectional: systems index row 2 lists 1, 6, 7, 3, 26 (soft), 36 (soft) as the document says; rows 5, 8, 9, 10, 12, 13, 14, 31, 41 and 46 list system 2. Row 39 (Staged entrances) does not list 2 although this document names 39 a Hard dependant; the document says so openly (lines 941-944). Heroes and party (line 909), Hits (1362), Sound (565, 925), Conditions (rule 13) and Hero actions (rule 19) match their rows here. HUD states "Neither" and so does this document (962). Creature behaviour rule 25 and Creature roster rule 20 match rule 14 and the `bar_gap` / `bar_road_width` figures.

### Registry Values
The 361 entry names were searched whole-document, case-insensitive, with `_` as `[_ ]`. 361 lines of matches were checked, in 33 distinct terms. Agreeing: `walk_speed_base` 5.0, `walk_speed_min` 1.5, `walk_speed_max` 9.0, `back_factor` 0.75, `body_radius` 0.4, `body_height` 1.8, `eye_height` 1.6, `step_height` 0.4, `max_slope` 40, `wade_depth` 0.5, `push_speed_max` 8 (1.2 m carried), `platform_speed_max` 6, `careful_factor` 0.4 (0.2 to 0.8), `shove_delay` 0.25 (0.1 to 0.6), `shove_factor` 0.35 (0.2 to 0.6), `stuck_return_time` 2.0 (0.5 to 5), `target_speed` expression and range [0, 9.0], `look_rate` range, `world_step` range [0, 0.20] and `max_world_step` 0.10 (0.05 to 0.20, ruling R4), `bar_gap` 0.1, `bar_road_width` 2.8, and the Hits figures in Open Questions (3.0 m, 5%, 2.5 m, 13.8 m, 15%). The only line that uses `stuck_time` (1591) says it stays with Combat presentation.

One value in conflict with the registry:
- Rule 9 (203-206) and the registry note on `step_height` say a drop of `step_height` or less is walked down and that is the highest. The States table (line 406) lets the body stay on the ground through a larger drop. See Required item 1.

Registry gap, not a conflict: the knobs `safe_ground_time`, `accel_time`, `stop_time`, `air_control`, `wade_factor`, `fall_accel`, `fall_speed_max`, `push_decay_time`, `place_search`, `slide_speed`, `turn_speed_yaw`, `turn_speed_pitch`, `mouse_degrees`, `pitch_limit`, `view_fov` and the view knobs are not registered. `careful_factor`, `shove_delay` and `shove_factor` now are.

### Required Before Implementation

1. **[systems, registry] The test for walking off a drop is frame-rate dependent and contradicts rule 9 (States table line 406; rule 9, 203-206; Open Questions line 1601; registry `step_height`).** The table says the body goes On ground → In the air when "the ground under the body's middle after a step is lower than its feet by more than `step_height` plus the drop of a `max_slope` slope over the distance walked in that step". The tolerance grows with the step and the speed. A sheer drop is then walked down, with no fall and no landing, when it is under `step_height + tan(40°) × speed × step`:
   - 5.0 m/s at 60 frames a second: 0.47 m. At 30 frames a second: 0.54 m. So a 0.5 m ledge is a fall at one frame rate and a walk at the other, against rule 24 and AC-26.
   - 9.0 m/s and a 0.10 s step: 1.15 m. At `max_world_step` 0.20: 1.91 m. AC-24's 1 m ledge is then walked down and no "left the ground" or "landed" is announced, though Hits and Creature behaviour read both.
   - Rule 9 and the registry note ("the highest drop it walks down without leaving the ground") say the limit is `step_height`.
   Fix: make the test geometric and independent of the step. For example: "The body stays On ground while the ground under it is continuous: it follows a surface that falls away at `max_slope` or less, and a step down of `step_height` or less. A drop of more than `step_height` between the ground under the feet before the step and the ground under the middle after it, with no surface joining the two that is no steeper than `max_slope`, is a fall." Then change line 406, line 1601 and the Edge Cases line for stairs, and add an AC: a 0.5 m sheer ledge walked off at 5.0 m/s gives "left the ground" and "landed" at 30, 60 and 144 frames a second, and at 9.0 m/s with `max_world_step` 0.20.

2. **[contradiction inside the document] Loading a save sets safe ground two ways (rule 18, 310-314; rule 23, 357-361; Edge Cases 790-793; AC-25, 1467-1471).** Rule 18: a placing, which it says includes "on loading", makes "the point becomes safe ground". Rule 23 saves safe ground as its own value, the saved place for a body not on still ground is its safe ground (790-793), and AC-25 expects "its place, facing, area and safe ground are the same" after a save and load of a standing party. A standing party that has walked in the last second has safe ground about one second behind its place. Restoring the saved value and applying rule 18 give different safe ground.
   Fix: in rule 18 add "A placing from a load sets safe ground to the saved safe ground. Every other placing sets it to the placed point." Set the count to 0 in both cases. Add to AC-25 a save made 0.5 s after the party began walking, and expect the safe ground read back to be the saved one, not the place.

3. **[contradiction] Two pushes of equal speed, and what Hits expects (rule 15, 252-258; Edge Cases "Pushes", 848-851; Hits, 1284-1286).** Rule 15: a new push "replaces what is left of the last one only if it is at least as fast as what is left", so an equal push replaces. The edge case for two pushes in one step: "the faster one is kept. If they are equal, the first." The same step and an equal speed give the second push (rule 15) or the first (edge case). A programmer picks one, and the direction of the push differs. Hits' edge case says "each asks Party movement and camera for a push, in order. That system's rule 15 keeps only the last", which is neither.
   Fix here: choose one tie rule (for example "equal: the later replaces, as rule 15 says") and write it in both places. Other document: Hits and damage and defence, Edge Cases "Stagger and push" (lines 1284-1286), change "keeps only the last" to "keeps the faster; a later push replaces what is left only if it is at least as fast (its rule 15)".

4. **[rule with no stated outcome] When a return moves the party, and what the body does meanwhile (Visual/Audio 1104; Game Feel 1189; rule 17, 293-308; AC-19, 1414-1416).** Rule 17 and AC-19 return the party "on the first step" the cause is met. Visual/Audio says: "The picture goes to the region's far-haze colour over 0.15 s, the party is moved, and the picture comes back over 0.25 s". That puts the move 0.15 s after the cause. Over those 0.15 s the body could go on falling, walking or being charged by Hits (which charges in the frame of the announcement, Hits rule 23). It is not said which clock the fade runs on, whether `move` still reads, or when "a return" is announced.
   Fix: state it in rule 17. For example: "The return is announced and the party is moved on the step the cause is met. The fade is drawn over it: the picture is already haze-coloured from that step for 0.15 s, the body is Held during those 0.15 s (world clock), and the picture comes back over 0.25 s." Or the other order, with the announcement at the move and the body Held from the cause. Whichever is chosen, AC-19 must say which step it tests, and Visual/Audio must match. If the fade belongs to Period rendering, say that here and ask it there.

### Recommended Revisions

1. **[qa-lead] AC-26 (1472-1477) cannot hold its tolerance.** "differ by no more than 0.05 m" across 30, 60 and 144 frames a second. With semi-implicit stepping the start of a walk adds `v × h / 2` of distance (0.083 m at 30 frames a second, 0.017 m at 144, a difference of 0.066 m) and a stop takes the same away, so one start with no stop already fails. Input also arrives on frame boundaries, a 0.17 m error at 30 frames a second for one press time. Fix: say the recorded input changes only at multiples of 1/6 s (a common frame boundary of 30, 60 and 144), say the body's position is advanced by the mean of the old and new velocity, or widen the tolerance to one step at 30 frames a second (0.17 m at 5.0 m/s).

2. **[qa-lead] AC-21 (1444-1445) "landings from 0.3 m".** Rule 9 and Visual/Audio (1099) say a drop of `step_height` or less is walked and never lands, so the set-up cannot occur. Fix: test formula 8 as Logic with landing speeds of 3.6, 11.5 and 30 m/s, and keep the Integration check to 3.0 m and 60 m.

3. **[gameplay-programmer] Step smoothing with a second rise (rule 9, 203-209; AC-11, 1342-1350).** "The gap between the view and `eye_height` shrinks by the same amount in each equal share of `step_smooth_time`" says nothing for a flight of risers that come faster than 0.08 s apart (a 0.3 m tread at 5.0 m/s is 0.06 s). State whether a new rise restarts the line from the current gap or adds to it, and give the limit on the lag. Add a flight to AC-11 with a bound on how far the view lags `eye_height`.

4. **[gameplay-programmer] Slide speed profile (rule 10, 211-217; AC-12).** "Slides down at up to `slide_speed`" gives no ramp, so a body landing at 11.5 m/s may slide at 0 or at 4. A creature's top (rule 14, 245-250) has no slope, so "down" has no direction: the document gives "away from the creature's centre" only in rule 14. Fix: "reaches `slide_speed` at `fall_accel` along the slope" or "at once", and say the creature case uses the same speed.

5. **[systems-designer] Safe ground across a crossing (rule 17; Open Questions 1581).** If the party walks through a crossing and falls within `safe_ground_time`, safe ground can lie in the other area. Rule 17's "same unbroken stretch of ground" does not say what happens. Until system 3 answers, state the default: a crossing, placed or walked, sets safe ground to the point of arrival.

6. **[systems-designer] Formula 3 inside its stated ranges (521-552).** At the ends of the ranges (stat 1.5, `back_factor` 0.5, `careful_factor` 0.2, `ground_factor` 0.2) the target is 0.0045 m/s, which is a stop, though rule 5 says the party is never stopped "kept by arithmetic" and the boundary example (0.16 m/s) uses only starting factors. Fix: add a floor to the target speed (for example never below `walk_speed_min × 0.1`), or say rule 5 holds for the stat and not the product, and narrow `careful_factor` and `shove_factor` to keep the product above one tenth of the minimum.

7. **[stale text] Header (3-8) and rule 11.** Status "Designed" while the index says In Review; "Last Verified: 2026-12-08" against "Last Updated 2026-12-12"; the header note still says the answer to concern (2) "has not been reviewed" though Hits has been reviewed; rule 11 (227-228) "With only a stand-in for that system, a fall harms nobody" is false now that Hits rule 23 is written. Reword or delete.

8. **[registry] Knobs unregistered; `step_height` note.** Register at least `safe_ground_time`, `accel_time`, `stop_time`, `air_control`, `slide_speed`, `push_decay_time`, `place_search`, `fall_accel`, `fall_speed_max` and `wade_factor`. After Required item 1, the `step_height` note ("the highest drop it walks down without leaving the ground") needs no change if the fix keeps `step_height` as that figure. Per ruling R10 this goes in the asks file, not into the registry by the reviser.

### Specialist Disagreements
None. No specialists were run in lean mode.

### Nice-to-Have
- Rule 25 does not say why platforms are 1.6 m wide (two body widths).
- The Held state is an "other state" in rule 17's count wording. No step runs while it holds, so the count waits; one sentence would close it.
- Systems index row 39 does not list system 2, which this document calls a Hard dependency of 39.
- Open Questions has two answers the owner "has not seen" (fall figures and the shadow decision). They are recorded as such; no action.

### Senior Verdict
No creative-director agent was run. The reviewer's synthesis: the design delivers its Player Fantasy. The feet are never taken (rules 5, 14, 15 and the lowest value 1.5 m/s), the view answers the hand in the frame (rules 3 and 24), the start and stop are short (formula 4), and the world never traps the body (rule 14, rule 25 of Creature behaviour, the stuck return). Free feet are not safe feet: backing away costs a quarter of the speed, and a fall and a return now cost by Hits rule 23. The first review's five blocking items are answered, and the rulings R14, R17 and R19 are followed. The arithmetic holds at the starting values: formulas 1 to 8, the gap working (3.15 m and 4.29 m), AC-04, 06, 08, 13, 17, 19, 21, 22, 24 and 30 were recomputed. The four remaining blocking items are seams: a test that depends on the frame, a save that restores one value two ways, a tie in a push, and the moment of a return. Each is a few lines. The design does not need the owner's decision on any of them.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). 8 formulas, 25 rules, 12 written related systems, about 12 unwritten ones, and an open engine question (whether the engine's own walking body can do rules 9, 10, 12 and 16, Open Questions line 1575) that probably needs an ADR.

### Verdict: NEEDS REVISION
Four blocking items, 8 recommended. The whole document was read. All five blocking items of the first review are answered. Re-review once the four are fixed.

## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 2
Summary: This entry is a closing check. The diff since ace58a1 was read in full and every section it touches (header, rules 9, 11, 14, 17, 18, States, Interactions, formula 5 boundary, Edge Cases, Dependencies, Tuning Knobs, Visual/Audio, Game Feel, AC-16, 19, 21, 25, 26, 33, 39, 40 to 42, Open Questions decisions) was re-read whole; untouched sections stand on the second review. All four blocking items of the second review are answered in the text, and rulings R45, R50, R51, R52, R53, R71 and R78 are carried as ruled. The new registry entries (`ground_probe_step` 0.1, `return_fade` 0.15, `bar_way_slack` 0.6, `slide_speed` note) match the document, and the new criteria (AC-40, 41, 42, and the changed AC-19, 25, 26, 33) can be tested as written. The arithmetic was rechecked: 0.1 m × tan 40° = 0.084 m, 0.2 m × tan 50° = 0.238 m under 0.25 m, 10.5 m is 3 doublings and 40%, AC-26's 0.17 m is 5.0 / 30.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Rule 9 (203-220) against the States table (On ground → Sliding): the ground test looks for "walkable ground (no steeper than `max_slope`)" within `step_height` below. Stepping from flat ground onto a steeper slope finds none, so by the letter the body is In the air and "lands" on the slope, where the table says On ground → Sliding. Say that steeper ground found within `step_height` below makes the body Sliding, with no landing announced.
- [RECOMMENDED] Items of the second review's recommended list that the diff did not touch still stand: step smoothing with a second rise, a ramp for `slide_speed` on a slope, safe ground across an area crossing, the 0.0045 m/s product in formula 3, and registering the remaining knobs. None blocks.
- Blocking items of the second review: 1 (drop test) answered by rule 9, the States table and AC-40; 2 (load and safe ground) by rules 17 and 18 and AC-25; 3 (equal pushes) by rule 15, Edge Cases "Pushes", AC-33, with Hits' edge case now saying the same; 4 (return timing) by rule 17, Visual/Audio, Impact Moments and AC-19.
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 5d0cb645a76dc7019a4f9ab92ef9827a60be674b
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 7733e1e446ae8652d6ea6a433b9f544f93c23c0e
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 9473ef22f4011e5fbfce0fdc3d77b2c68948e567
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 736488658b6b566c3c99805b67be2d9a9ca9f385
Reviewed-Content-Hash: design/gdd/systems-index.md 6b0b514db2f2a6ba172ea1238932c320bc56077d

## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 2
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches (rules 9, 10, 17, formula 3, Tuning Knobs, Animation Feel Targets, AC-06, 12, 43, 44, Open Questions, decisions) was re-read whole; untouched sections stand on the earlier reviews. Every recommended revision of the closing check and of the second review that the closing check carried over is applied, and ruling R87 is carried as ruled. The arithmetic was rechecked (AC-43: 0.1 + 0.2 = 0.3; 0.15 + 0.3 capped at 0.4; 0.15 − 0.3 = −0.15; AC-44: 1.5 × 0.5 × 0.2 × 0.2 = 0.03, lifted to 0.3 and 0.15), and the structure check finds all 8 sections.
Prior verdict resolved: Yes (2 of 2 recommended revisions of the closing check applied: rule 9 Sliding on steeper ground; the carried-over items of the second review also applied: step smoothing with a second rise, slide ramp, crossing between areas, formula 3 floor, knobs registered)
Findings:
- [RECOMMENDED] States table, row On ground → In the air: it still reads "no walkable ground lies within `step_height` below"; rule 9 now says steeper ground found there makes the body Sliding. Add "and no ground at all" to the row.
- [RECOMMENDED] Registry `target_speed` (expression, line 1159) still shows the old formula 3 without `speed_floor`. The document and R87 agree with each other, so the registry is the stale side; change its expression to `max(party_walk_speed * (1 - (1 - back_factor) * max(0, -forward_part)) * careful * ground_factor, speed_floor) * move_length` and add `speed_floor` to its variables (an ask for the coordinating agent, ruling R10).
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md e7efdb862a9de76c3ce451e96a100023e7f35fa2
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1

## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff from 7981e1a to 2754054 of this document was read: one row of the States table (On ground → In the air), which now says "no ground at all" and sends steeper ground to Sliding, as rule 9 does. The registry's `target_speed` change was read against formula 3; everything else stands on the earlier reviews.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 84335d85627adf74f5866c1ccd255e14acd901bf
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912

## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document from 2754054 to 7f95b04 (the header line, Status Approved) and the registry's new `step_smooth_time` entry (0.08 s, safe range 0 to 0.2, owner this document) were read after the third cross-document check and ruling R91; the entry agrees with rule 9, the Tuning Knobs row, Animation Feel Targets and AC-43. Everything else stands on the earlier reviews; the related documents stamped below are stamped as covered by today's cross-document check, not re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/docs/technical-preferences.md 0a8dc2452d793278bc6e45b50db36f9009b2d00d
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md 41a84dc894e82ac21bc50d8d9c4c5aa4b630237c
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md e20955212dd81d600d886e914327d0b7278dec88
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md c745021e4e1ece0d1a59651771c0e15b51d40faf
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md 81c301a5d693e9a35271c715b5a3b5c1e478aaf9
Reviewed-Content-Hash: design/registry/entities.yaml 31bbb48d4d3f65ad3c1cf73b86ee5a26a48f22e1

## Review — 2026-12-12 (stamp after rulings R92 to R95) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document from 7f95b04 to f792e54 (the Dependencies row for 8 Hero actions: a bow's `loose` and `hamstring` slow the feet by a quarter through the `act_feet` modifier, ruling R92) and the registry's changes that name this document (`act_loose`, `act_hamstring` and `view_kick` readers) were read; the row agrees with rules 5 and 15 of this document and Hero actions' rule 19, and AC-07 still holds (no modifier, 5.0). Everything else stands on the earlier reviews; the related documents stamped below are stamped as covered by today's cross-document check, not re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/docs/technical-preferences.md 0a8dc2452d793278bc6e45b50db36f9009b2d00d
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md a253aa195b5c5cbdf07052e8416a99d911f971f8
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 6ccb10d216a5f366ab2f3ef3ac0f68cd7e71635d
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d42c64db544d187760e3c0af5ffa75b32efabc1f
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md a14cb863ec73e428f1928357c25f0baa8bbab6d1
Reviewed-Content-Hash: design/registry/entities.yaml 27e5c7478b94b7ee2b52272ffa17e2ff7af1086b

## Review — 2026-12-12 (stamp after ruling R96) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document and of the registry from f792e54 to 638b7f0 was read after ruling R96: rule 1 now says a flat-ended cylinder, and rule 9's ground test is made on the body's middle line with a gap narrower than `body_radius` counting as ground. This agrees with Edge Cases "Steps, slopes and edges" and "Gaps" (middle over ground; the 0.4 m leading side), rule 25, AC-30 and the roof clearance of 0.17 m, and the registry notes for `body_radius` and `body_height` (values unchanged) match; nothing assumes rounded ends. Everything else stands on the earlier reviews; the related documents stamped below are stamped as covered by the cross-document confirming look, not re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/docs/technical-preferences.md 0a8dc2452d793278bc6e45b50db36f9009b2d00d
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md 2aa16c9c98794247dd6f97709a086d670b8816ba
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md f94033b7c3171f33c1ecb6789b06c1499f8ff188
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 788ba6d0bce9b018aca3c65043af1c2978f8a63b
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R98) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R98 carried into this document what the last architecture records settled. In Party movement and camera, the Edge Cases gained the lip carry (a body past an edge is carried outward at `slide_speed` until its foot is clear, then falls), rule 16 was narrowed (a push aside is tried only along the mover's own flat movement, and a blocked mover may stop up to one frame short), and rule 13 now says deep water's edge stops the party and creatures while shots and sight pass over, and a fall onto deep water is no landing and does no fall harm. The words of acceptance criterion AC-39 changed (R98 point 18): its count of world queries is now the architecture's (ADR-0010 Decision 3), which replaced the first setting of 8 as the criterion allowed; what it protects is unchanged. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/docs/technical-preferences.md 0a8dc2452d793278bc6e45b50db36f9009b2d00d
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md f8d733258e81812610f09973934280cfdc07da79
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 020421c038809c12efcecf9299080dc2f6940aef
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 72df4b44ef6e1526d26b42ae387372433576c7b8
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 833964fb9fe6b971d672cc9f6aed80d82af8a00b
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 6c332a721303d419d4fc459b84aeb940d52e2eb4
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R99) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R99 carried into this document what the architecture review settled. In Party movement and camera, rule 17 and the rows for system 3 now say the lowest point is worked out when the place is built and a place the party cannot stand is painted ground, deep water being one (point 9). Rule 21 now says that while the view is lent or returning the view line runs from the eyes along the party's facing and tilt (point 13 b), and what Period rendering may cut away is a flat plane 0.1 m in front of the view, with no number changed (point 13 c); the Dependencies row for the HUD and a dated Open Questions row follow (points 11 and 13). The words of AC-23 changed to match. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/docs/technical-preferences.md 0a8dc2452d793278bc6e45b50db36f9009b2d00d
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md f8d733258e81812610f09973934280cfdc07da79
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 11ec73fa1b2c70692602011f5cf92486eba6ef79
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R100) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R100 changed nothing in this document. Cross-document files changed; this document's text did not. R100 changed Combat presentation and feedback (how a burst's light comes on and where it stands, soft cards, a proposed rule for the carried light in sun), the systems index's rows for systems 4 and 11, and the rulings file; this log stamps those. The registry gained four constants of Combat presentation's (`light_start_share`, `soft_card_life`, `soft_card_cover`, `carried_light_ease`) and three of its notes changed (`light_rise`, `bright_full`, `piece_life`); this document uses none of them, and no older value changed. Nothing in those changes contradicts this document. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/docs/technical-preferences.md 0a8dc2452d793278bc6e45b50db36f9009b2d00d
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md f8d733258e81812610f09973934280cfdc07da79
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 4cb061c6486ca02e097678cc79a1cb0d4e060600
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md b79f46e1671df304f7ddd62d4363d77530d955c7
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
