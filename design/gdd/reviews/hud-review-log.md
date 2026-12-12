# HUD (system 30) - review log

## Review - 2026-12-12 - Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 5 | Recommended: 14
Summary: All 8 required sections are present and the document is unusually precise. The arithmetic in all nine formulas and the worked examples in AC-02 to AC-59 checked out. Five items would make programmers build different things or cannot be passed: the plate-fit check has no numbers to run on, a raised hero is said to carry `no_acts` against Conditions, the read's condition marks contradict Creature roster's "words only", the raised hero's studs are stated two ways, and AC-65 cannot pass or fail. The CD-GDD-ALIGN line was written by the authoring agent itself, so this is the first outside read.
Prior verdict resolved: First review
Findings:
- [BLOCKING] The hero plate / Tuning Knobs "What must hold" (lines 254-263, 527-536, 1301-1304): the load-time fit check needs frame thickness, margins and the tally size, none of which is defined; the marks row is 24 of a 26-wide seat with no room for the tally.
- [BLOCKING] Edge Cases (line 1146): "A hero raised while carrying `no_acts` shows the strap" cannot happen: Conditions rule 18 ends passing conditions at Down and rule 4 makes `no_acts` kinds passing.
- [BLOCKING] Rule 30 (lines 595-603) vs Creature roster rule 18 and UI table: the roster says the read is "words only"; the HUD adds condition marks and a "steadied" pin.
- [BLOCKING] Edge Cases / States 3 / Visual table (lines 795, 1145, 1367): raised hero is "Spent with four studs for `rise_time`", against rule 21 and formula 4, which step studs down over the 3.0 s.
- [BLOCKING] AC-65 (line 1868, 1897): the machine is not chosen, so it cannot pass or fail.
- [RECOMMENDED] Formula 1 and AC-05 (lines 893, 1609): `frame_w` 640-959 and "0.39 on one 800 wide" cannot occur; the edge frame is always 640 wide.
- [RECOMMENDED] Rules 16, 24 and State 4 (lines 369-377, 489-492, 804-807): knock and jolt have separate gaps, so a plate can move about 6 times a second against the stated `flash_max` of 3.
- [RECOMMENDED] Rule 28 and formula 7 (lines 548-556, 1025, 1039-1043): prompts have no length cap, so a wrapped prompt enters the clear middle against rule 6.
- [RECOMMENDED] Formula 7 prose (line 1042): 36 x 1.4 = 50.4 characters, over the 50 a line holds at Large.
- [RECOMMENDED] Formula 8 and Edge Cases (lines 1063, 1208-1210): "never reaches the clear middle" is false for a single tall message.
- [RECOMMENDED] Rule 7 and States 1 (lines 229-235, 764-770): no row for a notice over a running world, a stopped world with no screen, or a panel in a base mode other than Exploring; "as they stood" conflicts with dropped timers.
- [RECOMMENDED] Rule 32 vs rule 35 and AC-58 (lines 633-635, 682, 1841): the "Always" option puts a mark in the middle that rule 35 says is never shown.
- [RECOMMENDED] Rule 4 yoke and knob `glyph_size` (lines 183, 1272): the yoke is 36 wide, the seat 26, yet "yoke wider than the seat" is listed as the too-high failure.
- [RECOMMENDED] Dependencies (lines 1231, 1245-1249): Hits, damage and defence calls the HUD a soft dependent and the index row for 30 omits six of its dependencies.
- [RECOMMENDED] Rule 19 vs Hero actions Visual table (line 1265): "held: full, with a doubled edge" against the collar.
- [RECOMMENDED] Formulas 2 and 3 variable ranges (lines 913, 941): do not match Interface foundation's `ui_scale` 1.0-12.0 (2.0 or more supported).
- [RECOMMENDED] Edge Cases (line 1116) vs Visual table (line 1366): a blow that downs a hero knocks the plate, yet "the plate stays where it is".
- [RECOMMENDED] AC-47 (lines 1787-1792): leaves out the immune and steadied lines of rule 29.
- [RECOMMENDED] Tuning Knobs `lasting_cover_max` (line 1293): the low end of its safe range, 0.11, fails with the map corner, 0.129.

Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3cd312dcd4b34d2bc1e423ca28c5995482deafed
Reviewed-Content-Hash: design/gdd/hero-actions.md 2c0bc206ae3e9548ba2b934391e7fc683f3988e4
Reviewed-Content-Hash: design/gdd/conditions.md 56e116782a612e2308b8d0b31a28b8959a96f423
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 53643fa7b230810f8cb4b1a777fca1418412af43
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 4374a2cec94eda9fcb3b325e88ceba2f0dd08175
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 7e6e3b2c50867a75c227a8aba62ac4ed766373ca
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106

### Full report

## Design Review: HUD (system 30, `design/gdd/hud.md`)
Specialists consulted: none (lean: one independent reviewer applied the game-design, systems and QA checks itself)
Re-review: No - first review

All 1,938 lines were read in ranges (every section, tables and all 69 acceptance criteria included). Related documents were read only by the sections the checks needed.

### Completeness: 8/8 sections present (workflow `full`)
`gdd-structure-check.sh` reports PRESENT: Overview, Player Fantasy, Detailed Rules (as `## Detailed Design`), Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. None is empty or a placeholder. Advisory: the Overview is a long section with lists, not one paragraph (the one-paragraph form is in the Summary). The document also carries Visual/Audio, Game Feel, UI Requirements, Cross-References and Open Questions.

### Dependency Graph
- OK heroes-and-party.md, hero-actions.md, conditions.md, interface-foundation.md, hits-damage-and-defence.md, creature-roster-and-threat-reading.md, game-flow.md, input-and-bindings.md, sound-playback-and-mix.md, combat-presentation-and-feedback.md, game-concept.md, design/art/art-bible.md exist.
- Not yet written (named as dependencies, so these are forward references, not broken ones): 5 Interaction, 28 Settings, 32 Hero menus, 33 Map, 41 Onboarding, 42 Accessibility options, 15 Rest shrines, defeat and return. `design/ux/hud.md` does not exist (the UX flag says it is written next).
- Back-references: Heroes and party, Hero actions, Conditions, Creature roster, Game flow, Combat presentation, Hits and Interface foundation all name 30. Hits calls it soft (see R10). The systems index row for 30 lists only 7, 8, 10 and 29, which the document admits (lines 1245-1249).

### Registry Values
Searched the whole document for the 36 HUD-owned registry entries (`plate_w` to `hud_frame_ms`, formulas `hud_row_share` to `lasting_cover`) and for the external ones it quotes (`edge_margin` 8, `min_target` 16, `message_lines_max` 3, `device_swap_time` 0.1, `arrive_time`, `rise_time` 3.0, `clock_steps` 4, `edge_run_top` 140, `edge_run_foot` 44, `edge_max` 4, `edge_hold` 0.6, `hurt_pct` 50, `grave_pct` 25, `hero_name_max` 14, `ui_scale`, `stagger_rest`). No value conflicts. Every HUD knob matches its registry value and safe range; the formula output ranges match (`windup_fill_px` 0-179, `tube_level_px` 0-420, `slip_h` 16-148, `say_intrusion` 0-114). The registry's `reading_line_pitch` note (11, 16, 22) differs from Interface foundation rule 36 (12, 18, 24), which the HUD uses; the HUD agrees with the owning document, so the stale note is the registry's (Other documents).

### Required Before Implementation

1. **Plate layout cannot be built or validated as written** (The hero plate, lines 254-263; Tuning Knobs "What must hold between them", lines 1301-1304; AC-14, line 1645). The rule says "the parts of a plate fit the board: ... the portrait's frame, the seat and their margins within `plate_w`", but the frame thickness, the margins, the tally's size and the gap between the two columns are never given. The portrait is "the picture 48 high, 4 wide to 5 high" (an aspect, so about 38.4 wide plus frame), leaving about 27 of the 74 for a 26-wide seat. The marks row is "two marks of `mark_size`, 12" = 24 under a 26-wide seat, and "a small brass tally stands at the end of the row" has no size, so with the tally it overflows by 2 or more units. Two programmers will place these differently, and the load-time check cannot be coded. Fix: add a plate layout table with x and y of every part on the 74 by 76 board (portrait frame width, column gap, margins, tally size and place, name strip height 8, tube rails), show the sums, and state where the tally sits (for example it replaces the second mark's right half, or the marks row is moved under the portrait). Then restate the check as those sums.

2. **A raised hero cannot carry `no_acts`** (Edge Cases, line 1146: "A hero raised while carrying `no_acts` shows the strap over it"). Conditions rule 18 ends every passing condition at Down and a raised hero "stands up with the lasting conditions only"; Conditions (line 185) says a kind with `no_acts` must be passing; Hero actions line 1064 says "a raised hero is Free". The clause describes a state that cannot exist. Fix: delete the clause and say that a raised hero shows no strap and only the marks of lasting conditions. (The same HUD line 1183, "whatever Conditions lists", is right.)

3. **The read is "words only" in the document that owns it** (Rule 30, lines 595-603: condition marks, tally and a "steadied" pin on the tag). Creature roster rule 18 says "Where and how the read is drawn is 30 HUD's. It is words only", and its UI table says "Words only, in the interface's own lettering". The HUD takes this from system 31 (its rule 42), but the roster was not amended. A programmer reading the roster builds a words-only tag. Fix in Creature roster and threat reading: amend rule 18 and the UI row to "words, then the creature's condition marks (30 HUD rule 30, 31 rule 42)".

4. **What the raised hero's seat shows is stated two ways** (States 3 "Down ... to Spent, for `rise_time`", line 795; Edge Cases line 1145, "Spent with four studs for `rise_time`"; Visual table line 1367; AC-30, line 1709). Rule 21 and formula 4 say studs fall one at each quarter of the recovery; Hero actions line 713 makes the raise a Recovering of `rise_time` (3.0 s). "Four studs for `rise_time`" says they hold at four for 3 seconds; formula 4 says they fall to one. Fix: pick one and write it once. Recommended: the studs follow formula 4 over `rise_time`, starting at four; change the three phrases to "starts at four studs and follows formula 4", and AC-30 to "four studs in that frame and, 1.6 s later, three".

5. **AC-65 cannot pass or fail** (line 1868; the document says so itself at line 1897: "names a machine nobody has chosen"). Fix: either state a reference measurement that exists now (a named profile of the combat room, HUD draw and update time, 95th percentile frame, on the development machine, with the ratio to the 16.7 ms frame), or mark the criterion Deferred, blocked on the architecture decision record the Open Questions already name, and keep it out of the count of passable criteria.

### Recommended Revisions

R1. **Formula 1 range and AC-05** (lines 893, 1609). "frame_w ... 640-959" and "0.39 on one 800 wide" describe a frame that cannot occur: Interface foundation formula 3 gives `edge_w = min(canvas_w, canvas_h x 16/9)`, and one of canvas_w and canvas_h is always exactly its frame figure, so the edge frame is always 640 wide. The document's own edge case (line 1205) agrees. Fix: set `frame_w` to 640, and replace the 800 case in AC-05 with a changed `plate_w`.

R2. **The flash limit is not kept by the plate's three movements** (rules 16, 24, 17; State 4; Tuning Knobs `knock_gap`, line 1278). Knocks and jolts have separate gaps, so knock at 0, jolt at 0.13, knock at 0.34, jolt at 0.47 gives six movements in a second against `flash_max` 3, and the knob text says "Below 0.34 s a plate can move more than `flash_max` times a second; not allowed". Reels are held to 1 in 1.5 s by Hits' `stagger_rest`, so only knock and jolt need joining. Fix: one `move_gap` timer per plate shared by knock and jolt (the registry note would then read "two movements"), and add AC-40 to count jolts and knocks together.

R3. **Prompts have no length cap** (rule 28, formula 7, lines 548-556, 1039-1043). Only a reason is limited (`reason_chars`); a prompt from 5 Interaction can wrap to two lines at Large or Largest and enter the clear middle, against rule 6's "holds nothing but the aim mark" and its single stated exception. Fix: add `prompt_chars` (same 36) as a requirement on 5 Interaction, or widen rule 6's exception to "a reason or a prompt".

R4. **36 x 1.4 is 50.4** (line 1042). At Large a line holds 50, so a 36-character reason in a language 40% longer needs 51. Fix: lower `reason_chars` to 35, or say the check is "36 x 1.4, rounded down, is 50 or fewer".

R5. **"The stack never reaches the clear middle" is not always true** (Edge Cases lines 1208-1210 against formula 8, line 1063: "a single message taller than the stack still shows, whole"). A 6-line message at Largest is 148 tall, so it ends at 156; the clear middle starts at 132 and the stack's 200-wide slip reaches x = 208, past the box's left edge at 200. Fix: cap a message at the lines that fit (four at Largest) with the rest dropped to the hero sheet, or say the exception in rule 6.

R6. **Rule 7 and States 1 have gaps** (lines 229-235, 764-770). No row says what shows for a notice over a running world (Interface foundation rule 24 allows one), for a stopped world with no screen, or for a panel while the base mode is not Exploring (State 1 "Plates only" entry does not test the base mode, rule 7's last row says nothing). "As they stood when the world stopped" (line 232) is also contradicted by the dropped timers and hurt picture (lines 1186-1190, AC-61). Fix: a total table over level x top screen x base mode, and "as the systems say now, with no timers" for the plates.

R7. **The "Always" aim option breaks rule 35** (lines 633-635 against 682; AC-58 counts "a mark in the middle when no press would aim"). Fix: add "except as the player chose with `aim_mark`" to rule 35, or run AC-58 at the default only.

R8. **Yoke width against the seat** (rule 4, line 183: "36 by 12"; Tuning Knobs `glyph_size`, line 1272: too high is "the yoke is wider than the seat it stands over"). The seat is 26 wide, so the starting yoke already breaks the stated failure and, centred on the seat at the board's right, overhangs the plate edge. Fix: say how the yoke is placed (centred on the seat, or flush right) and redraw the failure as "the yoke leaves the plate".

R9. **Hits, damage and defence calls the HUD a soft dependent** (its line 1312) while the HUD calls Hits "Hard" (line 1231). Fix in Hits: change the row to Hard for a stagger and the receiving hero; and in the systems index, add 6, 9, 13 (hard) and 1, 5, 28, 36 (soft) to row 30, 32 and 42 as dependents.

R10. **Hero actions describes the held look differently** (its Visual table, line 1265: "full, with a doubled edge"). The HUD makes it a solid lozenge with a four-piece collar. Fix in Hero actions: say the held look is the HUD's rule 19, and drop "doubled edge".

R11. **Variable ranges outside Interface foundation's** (formula 2 `len_px` 120-420, formula 3 `shape_px` 40-180). `ui_scale` is 1.0-12.0 and 2.0 or more on a supported screen, so the ranges are 140-840 and 60-360. Fix: restate; check that 840 pixels of tube is acceptable at 8K.

R12. **A blow that downs a hero** (line 1116: "The knock still plays") against the Visual table (line 1366: "The plate stays where it is"). Fix: change the table to "the plate stays where it is after the knock".

R13. **AC-47 leaves out two rows of rule 29** (immune and steadied, lines 1787-1792). Add them so every raised line has a criterion.

R14. **`lasting_cover_max` safe range** (line 1293): the low end, 0.11, is below today's 0.129 with the map corner. Raise the low end to 0.13 or say the range is without the map.

### Specialist Disagreements
None: no specialists were run (lean).

### Nice-to-Have
- AC-34 sits on exact boundaries (1.35 of 1.8 s, 0.45 s, 0.75 s of 3.0 s). Doubles gave the stated results in a check, but a test that counts in whole milliseconds will not depend on rounding.
- The yardstick table could carry the 1080 and 720 columns for the tally and the cleat.
- Rule 9 describes the portrait as "4 wide to 5 high"; "a 4 by 5 picture, 48 high" reads faster.
- The header's CD-GDD-ALIGN line is the authoring agent's own review; mark this review as the first outside read when the log is cited.

### Checks applied in place of the specialists
- **Game design (Player Fantasy):** The design delivers "four hands at the edge of my eye": seven outline-only looks, a yoke for who is up, the fill as the one moving thing, and nothing in the middle. The fantasy's three moments (Mossback shoulder, the valley, the tag on the ford) each trace to rules 19-23, 5-6 and 30. Two risks the document already names: the seven looks at 44 by 60 pixels (AC-31, AC-67) and no numbers (rule 10). No rule serves implementability against the fantasy except the 12-unit marks cap (rule 27), which is acknowledged.
- **Systems (boundary values):** Formula 1: 252-408 / 640 gives 0.39-0.64 across the stated knob ranges, so the 0.5 cap can refuse data inside the safe range (it is stated that it will). Formula 2: limit 1 gives only 0 or full, value above limit falls into the clamp and is drawn one pixel short (values are held to the limit by Heroes and party, so it does not arise); limit 999 at 998 gives 209, at 1 gives 1. Formula 3: wind_up 0.1 gives 2 frames at 30 fps, never drawn full. Formula 4: time_left at 0.001 gives 1; `full_time` lengthened mid-recovery raises the stud count back (AC-36 states it). Formula 5, 6 and 9 hold at their ends (16-148; 12.9%). Formula 7: the zero-intrusion claim fails inside the knob ranges (`say_gap` 6, `plate_h` 90, `yoke_h` 16 gives 16 at Largest, one line) but the document refuses such data at load. Formula 8: heights of 148 are shown whole (R5). The knock rate is R2.
- **QA:** Of 69 criteria, 67 are independently testable as written. AC-65 cannot pass or fail (item 5). AC-30 depends on item 4's answer. AC-05's second case cannot be set up (R1). AC-47 misses two rows (R13). AC-15 and AC-58 are absence-over-recording checks, which the document says. The Feel criteria are playtest questions, labelled as such.

### Senior Verdict
Not run in lean mode; the single reviewer's synthesis: the design is coherent and faithful to Pillars 4 and 5, and its numbers are internally consistent. The blocking items are specification gaps and two cross-document contradictions, not design flaws, and are each a short edit. After they are fixed this should pass a second review.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). 17 dependencies (7 hard), 9 formulas, 69 acceptance criteria, two additions to the kit, and two open architecture decisions (how the interface layer draws at screen resolution; the test hook that asks the HUD what it drew).

### Verdict: NEEDS REVISION
