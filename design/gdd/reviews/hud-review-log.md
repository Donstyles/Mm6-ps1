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


## Review - 2026-12-12 - Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 1 | Recommended: 8
Summary: A second, independent read of all 2,092 lines. The five blocking items of the first review are all answered: the plate now has a placed layout whose sums check, the raised hero no longer carries `no_acts`, the creature roster says "words, then condition marks", the raised hero's studs are stated once and agree in four places, and AC-65 is split into a work count and an advisory time budget. One new blocking item remains: rule 16 never says which of Hits' "strike resolved" announcements are blows, and Hits sends one for a poison tick, a fall and a trap as well, so two programmers will knock the plate for different things (AC-27 would fail on one build and pass on the other).
Prior verdict resolved: Yes (5 of 5 blocking items answered; 14 of 14 recommended items from the first review also answered)
Findings:
- [BLOCKING] Rule 16 / Interactions row 9 (lines 411-431, 920): "a blow" is never tied to what Hits announces. Hits (rule 10, rule 26, ruling R24) sends "strike resolved" for a direct strike too (a condition's burn, a fall, a trap), with quality solid and a reason word. The HUD reads only "receiver and quality", so a poison tick or fall knocks the plate, against the same rule's "a loss of health with no blow behind it (a condition's tick, a fall) ... does not knock the plate" and AC-27. A hit that landed with harm 0 (immunity) has no stated outcome either.
- [RECOMMENDED] Rules 16, 17, 24 and State 4 (lines 421-425, 434-438, 537-541, 872-881, 1247-1251): a reel is outside the shared `knock_gap`, so a knock at 0, a reel at 0.1, a knock at 0.44 and one at 0.78 are four movements in a second against `flash_max` 3.
- [RECOMMENDED] Tuning Knobs (lines 1360, 1364-1365, 1373, 1396-1410): safe ranges the load check refuses at the starting parts: `plate_w` 60-73, `mark_size` 13-16, `marks_shown` 3 (38 against a 26 seat), and `knock_gap` 0.34 when `flash_max` is set to 1 or 2.
- [RECOMMENDED] Rule 22 and rule 9a (lines 507-512, 275-301): the strap has no place or size in the layout table, and it lies over the lozenge, so AC-14's "none overlaps another" cannot hold for it.
- [RECOMMENDED] Rule 37 (line 761): "the shield's step" is named as a movement and defined nowhere; rule 25 says the sign takes a knock.
- [RECOMMENDED] Rule 30 and AC-71 (lines 648-656, 2012-2019): the "steadied" pin has no size or place, and no sum shows that name, two marks, the tally and the pin fit `read_w_max`.
- [RECOMMENDED] Rule 24 (line 537): a jolt goes "to one side" and the side is not given.
- [RECOMMENDED] AC-54 and rule 28 (lines 608-610, 1939-1941): the prompt length limit has no criterion; AC-54 measures refusal sentences only.
- [RECOMMENDED] Rule 7 and Game flow (lines 228-251; game-flow lines 271-278): the bare pause screen with the "Draught for <name>" rows has no stated form (panel or sheet), so whether the plates, which the draught test needs, are in view under it is open. Game flow or system 35 must say it is a panel.

Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/interface-foundation.md 141a153d4eaa469ee54d2fb912099dd1da7d1fda
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f
Reviewed-Content-Hash: design/gdd/conditions.md 81914657edae74751691c37d4d9009037cfb8003
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 17d6434168d52c3ba0e196c30b243841207d1839
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 269e4611c4ed114d575d49c53c67a28a7cbfecc1
Reviewed-Content-Hash: design/gdd/game-flow.md c5c7db758295ca2ff67d99b7bfe5b9fcfc358094
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b6c24fa3cc5ee35b201f97f5f3804cefffd421e1
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 36e87ceb8b859c5934467609c48ef4575775a991
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 2ec50f9eb1d03ddb7649670a55eaa0037f4e9c25
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 3f8530d7af7f5d4a09c8df5d0d02aa59235ae910

### Full report (second review)

## Design Review: HUD (system 30, `design/gdd/hud.md`)
Specialists consulted: none (lean: one independent reviewer applied the game-design, systems and QA checks itself)
Re-review: Yes - prior verdict was NEEDS REVISION on 2026-12-12

All 2,092 lines were read in ranges, every section and every table (the 72 acceptance criteria and the Open Questions included). The freshness check printed CHANGED for the document, the registry, the concept and eleven related documents, so this is a full review. Related documents were read only by the sections the checks needed.

### First review's blocking items

| # | Item | Status |
|---|------|--------|
| 1 | Plate layout could not be built or validated (no frame thickness, margins, tally size) | ANSWERED. Rule 9a (lines 275-313) places every part on the 74 by 76 board with x, y and size; the sums were re-run and hold (across 2+42+2+26+2 = 74; down 3+8+1+51+1+5+1+5+1 = 76; marks row 12+12+2 = 26 in a 26 seat, ending at y 60 above the frame's foot at 63; no two table parts overlap). Tuning Knobs (lines 1396-1410) restates the check as those sums, and AC-14 and AC-68 test it. See Recommended 2 for ranges that the sums refuse |
| 2 | A raised hero cannot carry `no_acts` | ANSWERED. Edge Cases (lines 1222-1227) now says a raised hero shows no strap because Conditions ends every passing condition at Down; this agrees with conditions.md line 456-462 and AC-30 ends "no strap shows" |
| 3 | Read marks against Creature roster's "words only" | ANSWERED. creature-roster-and-threat-reading.md rule 18 (line 436) and its UI row (line 1351) now say "Words, then condition marks" and cite HUD rule 30; ruling R12 stands |
| 4 | Raised hero's studs stated two ways | ANSWERED. States 3 (line 867), Edge Cases (1222-1225), the Visual table (1473), AC-30 (1819-1824) and Open Questions (2086) all say: four studs at the start, formula 4 over `rise_time`. Worked: 4 x 2.0/3.0 = 2.67 gives 3 at 1.0 s; 4 x 1.0/3.0 = 1.33 gives 2 at 2.0 s; the edge case's 0.75, 1.5 and 2.25 s steps are exact boundaries |
| 5 | AC-65 cannot pass or fail | ANSWERED. Split by ruling R14: AC-65 (line 1987) counts redraws and asks per frame on any machine; AC-70 (line 2007) holds `hud_frame_ms` and is marked ADVISORY until the reference machine is named. AC-65 does rest on a test hook that the Open Questions say is not yet decided; the document says it must be built with the HUD |

All five answered. The first review's fourteen recommended items were also checked and are answered (frame_w fixed at 640; one shared `knock_gap`; prompt held to `reason_chars`, now 35, 35 x 1.4 = 49; rule 6 names the tall single message; rule 7 is a total ordered table; the "Always" exception is in rule 35; the yoke is flush right with its failure restated; Hits calls the HUD hard; Hero actions says "collar"; ranges 140-840 and 60-360; the Visual table says the plate stays after the knock; AC-47 includes immune and steadied; `lasting_cover_max` low end is 0.13).

### Completeness: 8/8 sections present (workflow `full`)
`gdd-structure-check.sh` prints PRESENT for Overview, Player Fantasy, Detailed Rules (as `## Detailed Design`), Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. None is empty. Also present: Visual/Audio, Game Feel, UI Requirements, Cross-References, Open Questions.

### Dependency Graph
- OK, files exist: heroes-and-party, hero-actions, conditions, interface-foundation, hits-damage-and-defence, creature-roster-and-threat-reading, creature-behaviour, game-flow, input-and-bindings, party-movement-and-camera, sound-playback-and-mix, combat-presentation-and-feedback, game-concept, systems-index.
- Not yet written, correctly named as forward references: 5 Interaction, 28 Settings, 32 Hero menus, 33 Map, 41 Onboarding, 42 Accessibility options, 15 Rest shrines, defeat and return. `design/ux/hud.md` does not exist (the UX flag says it comes next).
- Bidirectional: every written dependency names 30 in its own table (Hits calls it hard, as the HUD does; Creature behaviour, Input, Party movement, Sound, Game flow, Interface foundation, Creature roster, Combat presentation do too). The systems index row 30 now lists 6, 7, 8, 9, 10, 13, 29 and softly 1, 5, 12, 28, 36, as the document says (lines 1340-1344).
- The Interactions table (lines 912-930) has no row for 12 Creature behaviour, which the Dependencies table lists (Nice-to-Have).

### Registry Values
Searched the whole document for the 42 HUD-owned registry entries (`plate_w` to `up_cue_auto`, formulas `hud_row_share` to `lasting_cover`) and for the external figures it restates (`edge_margin` 8, `min_target` 16, `message_lines_max` 3, `device_swap_time` 0.1, `arrive_time` 0.12, `rise_time` 3.0, `clock_steps` 4, `max_conditions_per_bearer` 12, `edge_run_top` 140, `edge_run_foot` 44, `edge_max` 4, `edge_hold` 0.6, `press_time` 0.06, hurt 50 and grave 25, `hero_name_max` 14, `ui_scale` 1.0-12.0). No value conflicts. Every HUD knob matches its registry value and safe range; the formula output ranges match (`hud_row_share` 0.39-0.64, `tube_level_px` 0-840, `windup_fill_px` 0-359, `hand_steps_left` 1-4, `slip_h` 16-148, `say_intrusion` 0-114). `knock_gap`'s registry note ("a knock or a jolt, shared") matches rule 16. Hero examples match their documents: Aldith 108 and Warden `stand_over` 0.25/1.5/1.0, Corm `hew` 1.1 wind-up and 1.8 recovery, Tobin 66 mana and `kindle` 8, the Fordbeast's stamp (the `loomer`'s `loom_stamp`, falling on all).

### Required Before Implementation

1. **Which announcements are a blow** (rule 16, lines 411-431; Interactions row 9, line 920; AC-27, line 1808; AC-69, line 2003). Rule 16 starts "When a strike lands on a hero, that hero's plate shows it ... the whole plate takes a knock" and ends "A loss of health with no blow behind it (a condition's tick, a fall) drops the tube ... It does not knock the plate". The only input named for a blow is "Strike resolved, with each hit's receiver and quality" (line 920). Hits, damage and defence rule 10 says a direct strike "is how harm with no blow behind it is done: a condition burning each second, a fall, a trap", rule 15 gives those quality solid, and rule 26 (ruling R24) announces "strike resolved" for them too, carrying the strike's shape and its reason word (`fall`, `poison`). So a poison burn each second and a fall arrive by the very announcement that rule 16 knocks on, and the HUD names no field that tells them apart; the reason word that R24 added for this is not mentioned anywhere in the HUD. One build knocks the plate each tick (AC-27 fails), another keys off "health changed" and never knocks (AC-25 fails for a hit). Related gaps: a trap's direct strike is neither said to be a blow nor not; and a hit that landed with harm 0 (immunity, Hits rule 18) has no stated outcome on a plate. Fix: in rule 16 and the Interactions row say the HUD reads each hit's strike shape and reason word as well as receiver and quality, and define a blow as a hit of a strike whose shape is a reach, a shot or a burst and whose harm taken is above 0; a hit of a direct strike (a condition's burn, a fall, a trap) is harm with no blow: tube, tide mark and hurt picture only, no knock. Add to AC-27 a fall of 6 m (no knock) and to AC-25 an immune hit (no tube change, no knock). No other document needs to change; if the owner wants a trap to knock, Hits would add a word to its reason list and the HUD's rule would name it.

### Recommended Revisions

1. **A reel is outside the shared gap** (rules 16, 17, 24; State 4; Edge Cases lines 1247-1251; knob `knock_gap`, line 1373). The document says a plate "never begins more than `flash_max` knocks and jolts together in a second; reels are held apart by `stagger_rest`". But a stagger starts a reel "from any state" and the gap counts only a "knock or a jolt". A knock at 0, a reel at 0.1, a knock at 0.44 and a jolt at 0.78 are four movements in a second against Interface foundation's `flash_max` 3. Fix: count a reel as a movement in the one gap (a blow or refusal within `knock_gap` of a reel's start moves nothing), and say that a reel itself is never refused; the worst case is then a knock, a reel and one more, 3 in a second. Add the case to AC-40.

2. **Safe ranges that the load check refuses** (Tuning Knobs lines 1360, 1364, 1365, 1373, with the sums at 1396-1410). With the starting parts, across needs `plate_w` of at least 74, so 60 to 73 are "safe" yet refused; `mark_size` 13 to 16 and `marks_shown` 3 fail the marks-row sum (2 x 13 + 2 = 28 and 3 x 12 + 2 = 38 against a 26 seat; 12 + 34 + 2 + 16 = 64 against 63); and `knock_gap` 0.34 breaks "`knock_gap` >= 1 / `flash_max`" when `flash_max` is set to 1 or 2. AC-05 uses `plate_w` 60. Fix: give each of these a range "with the parts of rule 9a at their starting size" or state the range as the sums give it (`plate_w` 74-90, `mark_size` 12 unless the seat is widened, `knock_gap` the larger of 0.34 and 1 / `flash_max`), and keep AC-05's 60 as a formula case only, saying so.

3. **The strap has no place** (rule 22 lines 507-512; rule 9a). "A leather strap across the seat" is a visible state with no size, angle or layer, and it overlaps the lozenge, studs and collar, so AC-14's "none overlaps another" cannot hold for it. Fix: add a row to 9a ("the strap: across the seat, 26 by 6, centred, over the seat's contents, the one part allowed to overlap") and let AC-14 name it.

4. **"The shield's step"** (rule 37, line 761) is listed among the only movements, and defined nowhere; rule 25 says the sign "takes one knock with the plate". Fix: replace it with "the shield sign's knock, with its plate".

5. **The steadied pin and the tag's width** (rule 30, lines 648-656; AC-71). The pin has no size or place, and no sum shows that a name, two 12-unit marks, the tally (2) and the pin fit `read_w_max` 200 beside the standing and hurt words at Largest, so the claim "all inside `read_w_max`" cannot be checked. Fix: give the pin a size (for example 12 by 12) and add a sum of the form name + words + 2 x `mark_size` + 2 + pin <= `read_w_max`, with rule 31's wrap as the stated outcome when it fails, as in Edge Cases line 1262.

6. **Which side a jolt goes** (rule 24, line 537): "to one side and back" with no side. Two builds differ. Fix: "toward the centre of the row" (plates 1 and 2 right, 3 and 4 left) or "to the right, always".

7. **Prompt length has no test** (rule 28, lines 608-610; AC-54, lines 1939-1941). Rule 28 holds prompts to `reason_chars`, 35, yet AC-54 measures only `act.refused.` sentences. Fix: add an Integration criterion in which every prompt that 5 Interaction supplies is measured, marked blocked on that system, or say in rule 28 that the limit is checked by 5 Interaction's own criteria.

8. **The bare pause screen's form** (rule 7, lines 228-251; Game flow lines 271-278; ruling R37). The combat room's test of raising a hero is a "Draught for <name>" row on the pause screen, and the test is only useful with the four plates in view. The HUD shows plates under a panel and nothing under a sheet; Game flow and Interface foundation do not say which form the bare pause screen takes. Fix in Game flow (or system 35 when written): "the bare pause screen is a panel", and have the HUD's AC-10 use it as its panel case.

### Specialist Disagreements
None: no specialists were run (lean).

### Nice-to-Have
- Header line 8 (CD-GDD-ALIGN) still says "no separate reviewer has read this document"; two independent reviews now have. Update the line after this review.
- The Interactions table (lines 912-930) lacks a row for 12 Creature behaviour, which Dependencies (line 1327) lists as soft.
- AC-34 and AC-30 sit on exact boundaries (1.35 of 1.8 s gives exactly 3.0; 0.75 of 3.0 s gives exactly 1.0). A test that counts in whole milliseconds will not depend on rounding.
- A Notice raised over Defeat's Watching phase makes the level Stopped (Game flow, line 313), so rule 7's row 2 ("Staged, whatever is on top") no longer applies and row 4 would show four Down plates. Probably wanted; say so in one line, or say that the level in force is that of the Defeat mode.
- The formula 9 example counts "about 1,512" for three keys; a key on its tag has no stated size. One line in rule 34 would let AC-59 be exact.

### Checks applied in place of the specialists
- **Game design (Player Fantasy):** The design still delivers "four hands at the edge of my eye". The three moments trace to rules: Corm's brass near full (rules 19, 20), Wenna's one stud (21), Tobin's strap (22); the open valley (rules 5, 6, 35, with the clear middle and the aim mark only when aiming); the tag on the ford (rule 30). The added condition marks on the read do not break "one line and leaves". The tick for every change of who is up (R38) serves "the ear knows whose press is next". The one rule that serves building over the fantasy is the 12-unit marks cap (rule 27), already acknowledged.
- **Systems (boundary values):** Formula 1: 252/640 to 408/640 gives 0.39 to 0.64 and the 0.5 cap refuses 0.54 (AC-06 checks 344/640). Formula 2: limit 1 gives 0 or full; 998 of 999 at 210 px gives 209; 1 of 999 gives 1; value above limit is excluded by Heroes and party; limit 3 gives 70 px a point. Formula 3: wind-up 0.1 at 30 fps shows 2 frames and never full; output 0 to `shape_px` - 1 matches the registry's 359. Formula 4: `time_left` 0.001 gives 1; `full_time` lengthened mid-recovery raises the count (AC-36 checks 2.8 s with 2.0 left gives 3); the four worked values and the raise values re-computed and agree. Formula 5: counts 0-12 give 0-3 shown and a tally. Formula 6: 12/18/24 line gaps give 16 to 148, matching the registry. Formula 7: re-computed all six table cells (say_top = 262 - slip_h; 0, 0, 0, 6, 0, 18) and the maximum 114 at slip 148; the one-line zero holds at the starting values, and is refused at load for `plate_h` 90 with `yoke_h` 16 as the document says. Formula 8: 52+52+2 = 106 fits, a third gives 160; a single slip of 148 shows whole and reaches y 156, the case rule 6 accepts. Formula 9: 24,440 / 230,400 = 0.106 and 29,624 / 230,400 = 0.129; with a 6,000 piece 0.155 is refused. No formula goes degenerate inside its stated ranges. The knock/reel count is Recommended 1.
- **QA:** Of 72 criteria, 71 are independently testable as written; AC-70 is advisory by design. AC-27 and AC-25 depend on the answer to Required item 1. AC-14 cannot hold for the strap (Recommended 3). AC-54 leaves out prompts (Recommended 7). AC-65 counts work and needs the test hook the Open Questions leave to an architecture record. AC-31, 50, 67 and the Feel criteria are drawings or playtests, labelled as such. AC-15 and AC-58 are absence checks over a recording, which the document says.

### Senior Verdict
Not run in lean mode; the single reviewer's synthesis: this is a much firmer document than the one first reviewed. Every blocking item of the first review is answered in the text and in the neighbouring documents, and the arithmetic holds throughout. One real gap remains, and it is a short edit: rule 16 must say which of Hits' announcements are blows, now that Hits sends one for every harm. After it is fixed, and ideally the eight recommended items, the document should pass.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). 17 dependencies (7 hard), 9 formulas, 72 acceptance criteria, two additions to the kit, and two open architecture decisions (how the interface layer draws at screen resolution; the test hook that asks the HUD what it drew).

### Verdict: NEEDS REVISION


## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL (unchanged)
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 4
Summary: This entry is a closing check: the diff since ace58a1 was read in full and every section it touches was re-read whole (rules 7, 9a, 16, 24, 29, 37, 38, States 1 and 4, Interactions, Edge Cases, Dependencies, Tuning Knobs, Visual/Audio, Cross-References, AC-05 to AC-75, Open Questions); untouched sections stand on the second review. The one blocking item of the second review is answered in rule 16 ("What is a blow") and AC-25 and AC-27, and rulings R49, R70, R73, R74 and R78 are carried as ruled. `gdd-structure-check.sh` prints PRESENT for all 8 sections.
Prior verdict resolved: Yes (1 of 1 blocking item answered; of the 8 recommended items, 6 answered: ranges, strap, shield sign's knock, jolt side, prompt-length AC-73, pause screen as a panel in Game flow line 279)
Findings:
- [RECOMMENDED] Rules 16, 17 and State 4 (not changed): a reel still sits outside the shared `knock_gap`, so four movements in a second remain possible against `flash_max` 3 (second review, Recommended 1).
- [RECOMMENDED] Rule 30 and AC-71 (not changed): the "steadied" pin has no size or place and no width sum inside `read_w_max` (second review, Recommended 5).
- [RECOMMENDED] AC-25 (line ~1854) against Hits rule 19 ("outside immunity, the least harm a landed blow can do is 1") and rule 17 step 2: a hero-hit of harm 0 comes only from the Down-earlier-in-the-frame case (R72); the "test act whose highest harm is 0" fixture may not be buildable. Prefer the R72 case as the test.
- [RECOMMENDED] Registry `knock_gap` note still says "Safe range 0.34 to 1.0"; the HUD now says the larger of 0.34 and 1 / `flash_max`, to 1.0 (registry ask for the coordinating agent).
- Checked and consistent: rule 9a strap row (26 by 6 at y 26-32, centred on the seat's 12-46); rule 7 row 2 exception, State 1, Edge Cases and AC-75 agree on Defeat's Watching phase (Game flow rule 11b); tick pitch notes 0, 3, 7, 10 semitones match `ready_steps` (1.50 and 1.78 in AC-74 are right); `plate_w`, `mark_size` and `marks_shown` ranges match the registry notes.
Reviewed-Content-Hash: design/gdd/hud.md c67e65d2dc991bd9547909d3c91b2e913773bd55
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/game-flow.md be08134437e9b06e7596ba3640bc523bdfabf06e
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md a9b19fb52ae64ba32b15c086c88fa573313ddbda
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 7733e1e446ae8652d6ea6a433b9f544f93c23c0e


## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL (unchanged)
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 1 | Recommended: 1
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches was re-read whole; untouched sections stand on the earlier reviews. The closing check's four recommended revisions are applied, and R82, R83, R84 and R88 (a) are carried as ruled, with formula 10 and its example re-computed and correct. One acceptance criterion now contradicts the rule it tests: R82 (f) added `battered` as row 5 of rule 11, and AC-17 still expects `rest` for a Grave hero.
Prior verdict resolved: Yes (4 of 4 recommended revisions of the closing check applied: reel and cleat in the one gap, R83; the pin's size, place and width sum, R84; AC-25 on the R72 case; the registry `knock_gap` note now matches). `gdd-structure-check.sh`: all 8 sections PRESENT.
Findings:
- [BLOCKING] AC-17 (lines 1953-1957) against rule 11 row 5 and States 2: "Grave and nothing else, rest" now fails, since a hero in the Grave band shows `battered`. Fix: change the case to "Grave and nothing else, `battered` (rest if the owner strikes row 5)", and add "Whole and nothing else, rest (or an idle variant, by rule 11a)".
- [RECOMMENDED] Registry: formula 10 (`idle_gap`) has no entry among the HUD's formulas (the six idle knobs are there); add one, as every other HUD formula has.
- Checked and consistent: formula 10 ranges against the knob ranges and registry notes, its draw order and worked example (11 s glance; blink shown 11.9 to 12.02 s); the one `knock_gap` across rules 16, 17, 24, State 4, Edge Cases, AC-26 and AC-78 (0.1 s stagger inside the gap begins no reel; 0, 0.44, 0.78 knocks); AC-71's pin sum (38 units, 162 for words); `frame_h` 360-480 (R88 a); AC-76 and AC-78 testable as written.
Reviewed-Content-Hash: design/gdd/hud.md 6f029dd62ff5d954e59ad03a94db05bc52ffc3fc
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1


## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL (unchanged)
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff from 7981e1a to 2754054 of this document (AC-17 only) and the registry's new `idle_gap` entry were read; everything else stands on the earlier reviews. AC-17 now expects `battered` for Grave and rest or an idle variant for Whole, in line with rule 11 and 11a; `idle_gap` matches formula 10 (output range 2 to 40 s covers the knob ranges). All 8 sections are present.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/hud.md 7563d4d9f605065d5eaf76dd3e3c7bad944b99d3
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/gdd/game-flow.md 9468cb66bf008884bd2f30e26499d443762b8e6c
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 792b4ae887a4d965ddbf66e870389aa106148287
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 22c4d7d88e620eed57302f70a40e8f47e687f3b9


## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL (unchanged)
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document and of the registry from 2754054 to 7f95b04, after the third cross-document check and ruling R91, was read (Status line, rule 11 note, formula 7's `canvas_h`, AC-25's direct strike, two Open Questions rows; the registry's `canvas_h` entries agree with formula 7); everything else stands on the earlier reviews. The related documents stamped below are stamped as covered by today's cross-document check, not re-read whole. All 8 sections are present; Status Approved is agreed.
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/interface-foundation.md 5cd8de2282de9bd7701fc462e70375891749bd83
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md e20955212dd81d600d886e914327d0b7278dec88
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md c745021e4e1ece0d1a59651771c0e15b51d40faf
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md 81c301a5d693e9a35271c715b5a3b5c1e478aaf9
Reviewed-Content-Hash: design/registry/entities.yaml 31bbb48d4d3f65ad3c1cf73b86ee5a26a48f22e1


## Review — 2026-12-12 (stamp after rulings R92 to R95) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL (unchanged)
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document and of the registry from 7f95b04 to f792e54, after the fourth cross-document check and rulings R92 to R95, was read: the corner key's tile and 28 by 18 tag (1+16+1+1+8+1 = 28), the tall message under the edge marks' run, the pointer sentence of rule 26, and the cover figures (3 x 28 x 18 = 1,512; 23,432 / 230,400 = 10.2% in the combat room; 10.6% and 12.9% unchanged), with AC-59 and the registry's `edge_run_foot` note (44 >= 30) agreeing. Everything else stands on the earlier reviews; the related documents stamped below are stamped as covered by today's cross-document check, not re-read whole. All 8 sections are present.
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/interface-foundation.md dfdb7dd2b81170f03a055ea18b71d155ed0fb9cc
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 6ccb10d216a5f366ab2f3ef3ac0f68cd7e71635d
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d42c64db544d187760e3c0af5ffa75b32efabc1f
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md a14cb863ec73e428f1928357c25f0baa8bbab6d1
Reviewed-Content-Hash: design/registry/entities.yaml 27e5c7478b94b7ee2b52272ffa17e2ff7af1086b

## Review — 2026-12-13 (stamp after ruling R98) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL (unchanged)
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R98 changed nothing in this document. It changed Combat presentation and feedback, Conditions, Creature behaviour, Creature roster and threat reading, Game flow, Hits, damage and defence, Interface foundation, Party movement and camera and Sound playback and mix, which this log stamps; those changes are readings and do not contradict this document. No value in the registry changed. The verdict of the previous entry stands.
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 020421c038809c12efcecf9299080dc2f6940aef
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 72df4b44ef6e1526d26b42ae387372433576c7b8
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 833964fb9fe6b971d672cc9f6aed80d82af8a00b
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 6c332a721303d419d4fc459b84aeb940d52e2eb4
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R99) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL (unchanged)
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R99 carried into this document what the architecture review settled. In the HUD, rule 7 and the States table now read the one `plates` flag for the mode on top and name no mode (point 8). Rule 32 now says that while the view is lent or returning the middle of the picture is empty, whatever the `aim_mark` option, with the Interactions and Dependencies rows for system 2 and a dated Open Questions row to match (point 11). A new criterion, AC-79, was added and the words of AC-55 changed to add that the view is at the eyes. No value in the registry changed. The verdict of the previous entry stands.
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 11ec73fa1b2c70692602011f5cf92486eba6ef79
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R100) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL (unchanged)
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 4cb061c6486ca02e097678cc79a1cb0d4e060600
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md b79f46e1671df304f7ddd62d4363d77530d955c7
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
