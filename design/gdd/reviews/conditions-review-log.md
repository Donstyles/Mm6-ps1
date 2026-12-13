# Review Log: Conditions (system 10)

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 5 | Recommended: 11
Summary: The document is complete (8/8 required sections, plus feel, UI and cross-references) and its arithmetic checks out against the first party, the registry and the Hits and Heroes documents. Five defects would make a programmer build something other than what was meant: a Player Fantasy figure that contradicts the registry, a laying check that contradicts the edge cases and AC-04, a rule 6 opening line that contradicts its own bullets and AC preamble, a clock formula that can exceed its stated range, and an acceptance criterion that cannot be passed. All five are small, local fixes.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Player Fantasy (line 94): "Tobin has 30 health"; Heroes and party rule 22 and this document's own formula 3 table (lines 769-773) give Tobin 36.
- [BLOCKING] Rule 5, check 1 (line 223): refuses a bearer that "already carries `max_conditions_per_bearer` (12)", but Edge Cases (lines 906-908) and AC-04 (lines 1370-1373) say renewing or replacing a carried kind still works.
- [BLOCKING] Rule 6 (lines 237-238): "laid only if that blow did real harm", but the bullets lay on any solid or telling blow, and the AC preamble (lines 1335-1337) lays Dazed on a solid reach blow of harm 0.
- [BLOCKING] Rule 9 with formulas 4 and 6 (lines 291, 795-803, 835-842): `full_time` after a same-rank dose is "the new dose's time", but the time left can be larger (hold rose since the first dose), so `clock_steps_left` reaches 5 of 4; the stated output range (1 to `clock_steps`) is broken.
- [BLOCKING] AC-55 (lines 1698-1702): cannot be passed or failed (no reference machine exists); it is NOT ASSESSED by its own text.
- [RECOMMENDED] Rule 9 (lines 285-298) and rule 5 check 5/7: the same-rank and stronger-dose rows never apply to a `no_acts` kind, and the answer `steadied` is also given while the bearer is barred, not steadied.
- [RECOMMENDED] Rule 26 (lines 556-564): `keenness` and Fortune rows do not say flat or percent, which rule 2 requires; the creature speed stat for Hobbled is not named (`move_speed`, Creature behaviour rule 21).
- [RECOMMENDED] Formula 1 and Formula 2 output ranges (lines 691, 732): stated as -18 to 132 and 1.0 to 900.0 s, true only at the starting knobs; the knobs' safe ranges give -24 to 176 and up to 1050 s.
- [RECOMMENDED] Rules 12, 24 and formula 3 (lines 322-334, 523-534, 745): the tick at the exact moment the time runs out is promised, but time is a float; the count of ticks can come out one short.
- [RECOMMENDED] Rule 2 (lines 184-186): the start-up check "`asleep` needs `no_acts`" and "harm 0 means no strike" appear only in rule 14, Formula 3 and Edge Cases.
- [RECOMMENDED] Visual/Audio table (lines 1154, 1165) and UI table (line 1262): the superseded text sits beside the "Changed" text in one cell.
- [RECOMMENDED] Cross-References (lines 1313-1320) and Interactions (line 637): 12, 13 and 30 are marked "not yet written"; all three documents exist and cite this one.
- [RECOMMENDED] Player Fantasy (lines 107-111) and Overview (line 67): "No hidden roll" and "uses no chance" while whether a condition takes hold depends on the quality roll in Hits, damage and defence.
- [RECOMMENDED] Rule 22 (lines 490-503): the face of "the heavier condition" has no tie-break for equal weights across families.
- [RECOMMENDED] Acceptance Criteria (AC-04, AC-33, AC-37, AC-39, AC-50) and Feel Acceptance Criteria (line 1247): several criteria bundle five or more assertions; "about the same" on controller and keyboard has no measure.
- [NICE] Systems index line 90 describes Conditions as "Lasting states"; the document keeps passing and lasting kinds.
Reviewed-Content-Hash: design/gdd/conditions.md 56e116782a612e2308b8d0b31a28b8959a96f423
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 53643fa7b230810f8cb4b1a777fca1418412af43
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 4374a2cec94eda9fcb3b325e88ceba2f0dd08175
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md bbd94acc0640cd6dce0d77e79a10e7be7576aef4
Reviewed-Content-Hash: design/gdd/hero-actions.md 2c0bc206ae3e9548ba2b934391e7fc683f3988e4
Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/creature-behaviour.md c8c4f9982667edb49dc7a30166b42f982f3caadc
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 7e6e3b2c50867a75c227a8aba62ac4ed766373ca
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3cd312dcd4b34d2bc1e423ca28c5995482deafed
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106
Reviewed-Content-Hash: design/art/art-bible.md dbf7926c6650b6a822d746eb9a88c70e558c3482

### Full report

## Design Review: Conditions
Specialists consulted: none (lean, one independent reviewer). The three standing specialist checks were applied by the reviewer: game design against the Player Fantasy, systems with boundary values in every formula, QA on every acceptance criterion.
Re-review: No, first review
Coverage: all 1,726+ lines of `design/gdd/conditions.md` were read in ranges (Summary to Open Questions, every table). Related documents were read by section only: Heroes and party (rules 4 to 22, formulas by registry), Hits, damage and defence (rules 2 to 26), Interface foundation (rules 32 to 34), the game concept pillars and technical table. Other documents were checked by grep for the rule numbers Conditions cites. Not read: Sound playback and mix (not stamped; only grepped for "condition") and the art bible beyond the "at most four discrete steps" line. Nothing in the target was left unread.

### Completeness: 8/8 sections present (workflow `full`)
`gdd-structure-check.sh` printed PRESENT for Overview, Player Fantasy, Detailed Rules (as `## Detailed Design`), Formulas, Edge Cases, Dependencies, Tuning Knobs and Acceptance Criteria. No ABSENT and no PLACEHOLDER. Each was spot-read and holds real content. Visual/Audio, Game Feel, UI Requirements, Cross-References and Open Questions are also present.

### Dependency Graph
- ok heroes-and-party.md (7): exists
- ok hits-damage-and-defence.md (9): exists
- ok game-flow.md (6): exists
- ok party-movement-and-camera.md (2): exists
- ok interface-foundation.md (29): exists
- ok sound-playback-and-mix.md (36): exists
- ok hero-actions.md (8): exists
- ok creature-behaviour.md (12): exists; cites Conditions rules 5, 6, 14, 15
- ok creature-roster-and-threat-reading.md (13): exists; cites Conditions rules 7, 8, 14, 15, 23, 24
- ok hud.md (30): exists; cites rules 20, 21, 22, formula 6
- ok combat-presentation-and-feedback.md (31): exists; rules 42 to 46 confirmed
- not found: 11 Spells and schools, 22 Items, equipment and inventory, 32 Hero menus, 15 Rest shrines, defeat and return, 24 Attrition and supplies, 26 Save and persistence, 27 Save and load, 47 Creature population (all "Not Started" or unwritten; the document marks them so)

Bidirectionality: Heroes and party (lines 466, 841, 1111), Hits (698, 1301), Party movement (399, 876), Hero actions (755, 1143), HUD, Creature behaviour, Creature roster, Combat presentation and Interface foundation (`cond.` group, line 584) all name Conditions. Game flow names conditions only in its world-clock table (line 151); Conditions says that is intended ("a rule on each document"). No gap found.

### Registry Values
Searched the whole document for the 26 registry entry names that concern this system (ten `condition_*` kinds, `hold_base`, `condition_time`, `condition_total_harm`, `renewed_time`, `cure_reaches`, `clock_steps_left`, `hold_per_edge`, `hold_max`, `hold_min`, `min_condition_time`, `hero_bar_time_max`, `bar_rest`, `tick_default`, `clock_steps`, `max_conditions_per_bearer`, `max_condition_modifiers`) plus `venom`, `keenness`, `walk_speed`, `stagger_rest`: 68 lines printed by the combined pattern, all checked.
- All ten roster rows (rule 26) match the registry: times, ranks, cure words, weights, tiers, families, marks, hold kind.
- `hold_per_edge` 6, `hold_max` 75, `hold_min` -50, `min_condition_time` 1.0, `hero_bar_time_max` 8.0, `bar_rest` 6.0, `tick_default` 3.0, `clock_steps` 4, `max_conditions_per_bearer` 12, `max_condition_modifiers` 6: all match.
- Formulas 1 to 6 expressions match the registry. `condition_total_harm` range [0, 178200] = 900 x 198, consistent with the document.
- Cross-document values: `walk_speed_base` 5.0 and `walk_speed_min` 1.5 (Party movement) agree with AC-18, AC-30, AC-31 and the Hobbled range note. Tobin's 66 mana (AC-28) matches Heroes rule 22. Aldith 108 health (AC-25) matches. **Conflict: Player Fantasy line 94 gives Tobin 30 health; Heroes rule 22 and the registry-backed first party give 36** (blocking item 1).
- Edge arithmetic: `floor((attr - 10) / 4)` reproduces every row of Formula 1's example table (Grit 16, 14, 11, 9; Spirit 12, 10, 9, 13) and AC-12.
- Worked examples recomputed and correct: 33.8 s and 38.2 s (Formula 2); totals 7/22/60 and 8/24/64 (Formula 3, AC-26); 11.3 s dire Hobbled (AC-18); 30.7 s (AC-14); 86 health (AC-25); clock steps 4, 3, 2, 1, 1 (AC-47); yardstick 45% and 57%.

### Required Before Implementation
1. **Player Fantasy, line 94, "Tobin has 30 health and the venom will take 24 of it".** Tobin has 36 (Heroes and party rule 22; this document's own Formula 3 table, lines 769-773, "Share of his 36"). The central worked moment of the fantasy then states a different hero from the one the rules define, and a tester checking the moment against the first party will fail it. Fix: "Tobin has 36 health and the venom will take 24 of it". The choice still holds (24 of 36 is two thirds).
2. **Rule 5, check 1, line 223.** The first check refuses when "the bearer already carries `max_conditions_per_bearer` (12)", and the table is "the first that applies gives the answer". Renewing or replacing a kind already carried would then be `refused`. Edge Cases lines 906-908 say "Renewing or replacing a kind it already carries is still allowed", and AC-04 (lines 1370-1373) requires `renewed` at the limit. A programmer following the table fails AC-04; one following the edge case does not match the table. Fix: in check 1, reword to "the bearer carries `max_conditions_per_bearer` (12) conditions and does not already carry this kind".
3. **Rule 6, lines 237-238, "it is laid only if that blow did real harm".** The bullets that follow lay on any solid or telling blow, and the Acceptance Criteria preamble (lines 1335-1337) lays Dazed on "a solid reach blow of harm 0". A programmer who reads "real harm" as "harm taken of at least 1" will never lay a dazing roar that does no harm, which is the case rule 15 and the second Player Fantasy moment are built on. Fix: replace the opening with "it is laid unless the blow glanced, the bearer was immune to it, or it took the bearer down; the harm it did does not matter, so a blow of harm 0 lays it", and state the same for a hit entry with harm taken 0.
4. **Formulas 4 and 6 with rule 9, lines 291, 795-803, 835-842.** Rule 9 says a same-rank dose gives "the larger of the time left and the new dose's time. Nothing else changes", while Formula 6 says "A renewal sets `full_time` to the new dose's time" and `full_time` is "the time of the dose that last set the clock". Boundary case: Poisoned strong is laid when the bearer's hold is -6 (38.2 s); an amulet then raises `hold_body` to 6, and 1.0 s later the bearer is bitten again at the same rank: time left 37.2, new dose 33.8, renewed time 37.2 (the max), `full_time` 33.8 by the formula's text, so `clock_steps_left = ceil(4 x 37.2 / 33.8) = 5`. The stated output range "1 to `clock_steps`" and the registry range [1, 8] at `clock_steps` 4 are broken, and the HUD would be asked to draw a fifth step the art bible forbids. Fix: in rule 9 and Formula 4 say `full_time` becomes `renewed_time` (the value actually kept), and add to Formula 6 "`time_left` never exceeds `full_time`"; add a case to AC-47 (time left 37.2, full time 37.2 gives 4).
5. **AC-55, lines 1698-1702.** "no more than 0.2 ms ... on the reference machine", and the criterion itself says "No reference machine has been named, so this criterion is NOT ASSESSED". Nobody can pass or fail it, and it blocks nothing because it cannot be run. Fix: replace it with a criterion that can be run now, for example "GIVEN 4 heroes and 16 creatures each carrying 5 conditions, 3 with ticks, WHEN one frame is stepped, THEN no allocation grows a list beyond its starting size and the stepping makes no call outside this system other than the strikes, mana changes and announcements this document specifies (counted by a test double)", and keep the 0.2 ms figure as a Tuning/Performance note until the technical director names a machine. If the project prefers to keep AC-55 as written, it must be moved out of Acceptance Criteria into Open Questions, where it already also sits (line 1752).

### Recommended Revisions
1. **Rule 9, lines 285-298, and rule 5 checks 5 and 7.** For any `no_acts` kind, rule 15 makes the same-rank and stronger-dose rows unreachable (check 5 answers `steadied` before check 7 or 8 is reached; AC-35 confirms). Rule 9 does not say so. Also the player is told `steadied` for a bearer that is currently barred, not steadied, and the HUD has a message (`ui.hud.cond_steadied`) for it. Fix: add to rule 9 "A `no_acts` kind is never renewed or replaced (rule 15)", and give the barred-already case its own answer word (`barred`), or state in rule 5 that `steadied` covers both and that the HUD text must not say the hero is resting. If a new word is chosen, HUD and Combat presentation (their `cond_steadied` text and rule 43) need the matching change.
2. **Rule 26, lines 556-564, and rule 2 (line 174).** Rule 2 requires each modifier to say flat or percent. The roster states "%" for Hobbled, Weakened and Fevered but not for `keenness` (Afraid, Blinded) or Fortune (Cursed). The Tuning Knobs text (lines 1101-1106) only works if they are flat, but a programmer must infer it. Also "Creature: the same on its own speed" does not name the stat; Creature behaviour rule 21 adds it (`move_speed`). Fix: write "flat" in those rows and name `move_speed`.
3. **Formulas 1 and 2, lines 691 and 732 (and registry entries `hold_base`, `condition_time`).** "-18 to 132" holds only at `hold_per_edge` 6 (the knob allows 3 to 8, giving -24 to 176). "1.0 to 900.0 s (600 at a hold of -50)" fails at `hold_min` -75, which the knob table allows (1050 s), and `min_condition_time` 0.5 breaks the "1.0" lower bound in Formulas 2, 3 and 4. Fix: state both ranges "at the starting knob values" or widen them to the knob ranges, and make the 900 s cut in Edge Cases (line 1017) a stated cap in Formula 2. Other document: `design/registry/entities.yaml`, entries `hold_base` and `condition_time`, `output_range` to match whichever is chosen.
4. **Rules 12 and 24, Formula 3 (lines 322-334, 523-534, 745) and AC-22.** "A tick that falls due at the very moment the time runs out still happens" and `ticks = floor(condition_time / tick)` need exact comparison, but time is counted down in frame steps of a float clock; a mild poison of exactly 24.0 s at 3.0 s ticks can end one frame before its eighth tick and total 7, not 8, depending on rounding. Fix: say the world clock for this system is whole milliseconds (times rounded to the tenth are exact in that unit) or that a tick is due when elapsed time is within 1 ms of a whole tick; AC-22's "within one step" stays.
5. **Rule 2, lines 184-186.** The start-up checks list only `no_acts` passing and the party-speed stack key; "`asleep` without `no_acts`" and "a lasting kind with harm ticks" are checked in AC-01 and Edge Cases (lines 1022-1024) but are absent from the rule that defines the checks. Also rule 12's "never less than 1" reads as if a harm of 0 would still strike; the Formula 3 variables table says it issues no strike. Fix: list all four refusals in rule 2 and say "a harm of 0 issues no strike" in rule 12.
6. **Visual/Audio table lines 1154 and 1165, UI table line 1262.** The old design (mark and plate above a creature; steadied mark on the plate) is left in the cell with "**Changed 2026-12-12 by 31's rule 42**" after it. An implementer or an asset specifier reading the left half builds what 31 has forbidden. Fix: delete the superseded text, keep the one-line "Changed by" note.
7. **Cross-References lines 1313-1320 and Interactions line 637.** Rows for 12 Creature behaviour, 13 Creature roster and threat reading and 30 HUD say "(not yet written)" and link no file; all three exist (`design/gdd/creature-behaviour.md`, `design/gdd/creature-roster-and-threat-reading.md`, `design/gdd/hud.md`) and cite this document. Fix: link them and cite their rules (Creature behaviour 21, 33, 38; Creature roster 14, 20, 25; HUD 11, 22, 27, 30). Dependencies line 1056-1061 is correct; only the Cross-References table is stale.
8. **Player Fantasy lines 107-111 and Overview line 67.** "No hidden roll" and "It uses no chance" are true of this system, but whether a bite takes hold depends on the quality roll in Hits, damage and defence (rule 15: about one blow in five glances at no lean). The fantasy of a clock the player can read is not hurt, but a reader who takes "no chance" literally will be misled when one in five bites slips. Fix: add one clause: "the only chance is the blow's own quality roll in Hits, damage and defence, and the player already reads it from the blow's mark".
9. **Rule 22, lines 490-503 and Rule 20.** "A hero with both shows the face of the heavier condition", with no rule for equal weights across `body` and `mind`; the list order tie-break (the order laid) is given for rule 20 only. Weights are tunable "freely" (line 1108), so a tie will occur. Fix: "on equal weight the one laid first".
10. **Acceptance Criteria bundling.** AC-04, AC-33, AC-37 (six separate cases), AC-39, AC-45 and AC-50 each hold many assertions under one checkbox; a failure of one hides the rest and the "independently testable" test is not met. Fix: split into one case per outcome (AC-37 into asleep-after-strike, woken, shove, immune blow, poison wake, own tick). Feel Acceptance Criteria line 1247 "the answers are about the same" has no measure; fix: "the share of correct answers differs by no more than one in five between the two devices".
11. **Rule 15, line 380, "A creature may be barred by any call".** Combined with "and the party cannot keep one helpless either" (line 385) this is sound, but the fantasy's "Pillar 4: price if mistimed" also needs the converse: nothing here tells the party that a creature is steadied other than the HUD pin (31's rule 43). Combat feedback owns it; add one sentence here that the answer `steadied` on a creature must be shown (already in the Visual/Audio table, line 1157) so it is not dropped by a later change in 31. Low risk, listed because the loop in Edge Cases (lines 1031-1035) depends on it.

### Specialist Disagreements
None. This was one reviewer.

### Nice-to-Have
- Systems index line 90 reads "Lasting states such as poisoned or asleep"; the document keeps both passing and lasting kinds. (Other document: `design/gdd/systems-index.md`, system list entry 10.)
- Rule 4: the `boon` family has no roster entry and no test kind outside AC-08, AC-15, AC-40, AC-42; fine for MVP, but name the first user (Spells and schools) in rule 4 once 11 is written.
- The lens notes inside rule 26 ("Lenses") and the "QA lens found" list are authoring notes; moving them out of the rules would shorten a section a programmer must read.
- "Creative Director Review (CD-GDD-ALIGN)" header (line 8) records a self-review by the authoring agent; a real creative-director pass remains unrecorded.

### Specialist-check summary (lean mode)
- **Game design, Player Fantasy delivery.** The rules deliver the fantasy: marks, a clock that steps, a named source, a way out, no stopped feet. The two moments in the fantasy are reproducible from the rules (Tobin's strong poison is 12 ticks of 2 = 24; Corm's strong Dazed is 4.0 s and the fantasy's roar is a burst, which rule 15 permits). One figure (Tobin's health) is wrong (item 1). Pillar 4's "price if mistimed" now rests on rule 15 and on Creature roster rule 14 (tell of at least 1.2 s), which exists. Pillar 3 is served only by hooks, as the document itself admits.
- **Systems, boundary values.** Formula 1: edge -3 to 22 and `hold_per_edge` 3 to 8 give -24 to 176, clamped to -50..75 by the stat; no degeneracy. Formula 2: hold 75 on a 1.0 s base gives 0.3, raised to `min_condition_time`; hold -50 on 600 s gives 900; the hero cap applies after hold. Formula 3: time under one tick gives 0 ticks (stated); ward 90 on harm 4 gives 1; ward -100 on harm 99 gives 198; no division by zero (tick is at least 1.0). Formula 4: fine except for the `full_time` link (item 4). Formula 5: boolean. Formula 6: breaks at time left above full time (item 4); `full_time` is never 0 (at least 1.0). The no_acts loop is bounded by the yardstick (45% to 57% at worst for one bearer).
- **QA, independent testability.** 54 of 55 criteria are testable with their stated set-up; the ones checked by arithmetic (AC-03, 12, 13, 14, 17, 18, 19, 25, 26, 47) all recompute correctly. AC-55 is not testable (item 5). AC-53 relies on a one-tester recognition test, which is a pass/fail but of small power; acceptable for a first pass. The Feel criteria are playtest questions and the document says so.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). Six formulas, a closed table of ten data rows, fifteen or more relations to other systems (19 listed), three joint start-up registrations (two stats, one kind of harm), a save record, and an announcement surface used by HUD and Combat presentation. No new ADR is strictly needed; one could be useful for "the clock steps in whole milliseconds" (Recommended item 4) and for the modifier and mark list that other systems read.

### Verdict: NEEDS REVISION
Five blocking items, all local and small; none asks for a design change. After items 1 to 5 are fixed and the Recommended items 1 to 3 are decided, the document is close to APPROVED. NOT ASSESSED does not apply: every section was read.

Other documents asked to change: `design/registry/entities.yaml` (entries `hold_base` and `condition_time` `output_range`, if Recommended item 3 widens the ranges); `design/gdd/systems-index.md` (entry 10 wording, nice-to-have); `design/gdd/hud.md` and `design/gdd/combat-presentation-and-feedback.md` (only if Recommended item 1 gives the already-barred case a new answer word).


## Review — 2026-12-12 (second review) — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 1 | Recommended: 8
Summary: The five blocking items of the first review are all answered in the text and the arithmetic still checks out against the registry and the related documents (the revisions and the cross-document rulings R18, R31, R37 and R40 are carried in without contradiction). One new blocking item remains: the roster of rule 26 never states which bearers each kind is for, although rule 2 makes Bearers a required field and rule 5, Edge Cases and AC-05 act on it; Cursed is the case where two programmers would build different things. The fix is a column of data.
Prior verdict resolved: Yes (5 of 5 blocking items answered)
Findings:
- [BLOCKING] Rule 26 roster (lines 585-599) with rule 2 (line 176) and rule 5 check 2 (line 230): "Bearers | Heroes, creatures or both" is a field of every row, but no roster row gives it, and the Modifiers field's "which bearers it is for" is given only for Hobbled and Weakened. Cursed ("Fortune -4 / -8 / -12, flat") is the case that bites: Fortune is an attribute on a hero (Heroes and party rule 4), but a creature has only a "Fortune edge" stat (Creature roster line 176), where -4 would be four edges, not one; Heroes and party rule 13 refuses a modifier on a stat the bearer does not have, and rule 11 here provides for no refusal but a full bearer.
- [RECOMMENDED] Rule 11 (lines 322-324): "with itself as the source". Heroes and party rule 13 allows one modifier of each kind on each stat from one source, so two hobbled heroes (one on the party's `party_walk_speed` each; AC-30, Edge Cases lines 1022-1024) need distinct sources; say "this condition on this bearer".
- [RECOMMENDED] Formula 3 output range (lines 803-804): "`tick_harm` 1 to 198 (99 at a ward of -100)" is wrong; it is 198 at a ward of -100 and 99 at a ward of 0 (AC-26 has it right).
- [RECOMMENDED] Rule 5, check 1 (line 229): a comma list ending "or the kind carries `no_acts`, the bearer is a hero and no reach, shot or burst is behind the call"; the last three clauses are one condition and read as separate items. Write "the kind carries `no_acts` and the bearer is a hero and no reach, shot or burst is behind the call".
- [RECOMMENDED] Player Fantasy (lines 87-89, 107-109): "you know what it is, who did it, what it is costing and when it will be over, without opening a menu" and "as a face, a mark and a sound, on a hero and on a creature alike". The plate shows two marks and a tally (HUD rule 27), who laid it is a message line at the moment of laying, the clock has four steps, and a creature has no plate (31's rule 42). Soften to what is delivered (what and about how long at a glance; who and the exact time on the hero sheet), or the criterion in Feel cannot be met by the design as written.
- [RECOMMENDED] Yardstick (lines 898-904) and knobs `hero_bar_time_max` and `bar_rest` (lines 1130-1131): the table works only at the starting values; over the safe ranges (12 s and 3.0 s) the worst share is 80%, and a hero with `hold_mind` -50 is dazed for 7.5 s, not 5 (56%). Add a line giving the worst case over the knob ranges or couple the two ranges, since Player Fantasy says "Never helpless for long".
- [RECOMMENDED] Rule 23 (lines 535-536) gives "-50 to 75" as fixed limits while Tuning Knobs make them `hold_min` and `hold_max` (lines 1127-1128, safe ranges -75 to -25 and 60 to 90); say "`hold_min` to `hold_max`" (AC-48 and AC-12 keep the starting values).
- [RECOMMENDED] Acceptance Criteria: AC-02 (line 1401) checks that each kind "has figures", not the figures of rule 26; no criterion lays Hobbled on a creature (`move_speed`), Weakened on a creature (`might`), Blinded, Hushed or Cursed, so the roster's values can drift untested. Add one data-driven criterion that compares every figure of every kind with rule 26, and one that lays each kind on each bearer it is for.
- [RECOMMENDED] Acceptance Criteria bundling, carried from the first review and not changed: AC-04 (lines 1412-1419), AC-33, AC-37 (1618-1628), AC-39, AC-45 and AC-50 each hold five or more outcomes under one checkbox. Split one per outcome.
- [RECOMMENDED] Rule 16 table, "party rests" row (line 425) and rule 19 (line 472): the row says "Passing ones" without "on every hero"; rule 19 limits it to heroes. Creatures are not rested; say so in the table.
- [NICE] Systems index entry 10 still reads "Lasting states" (carried from the first review; other document `design/gdd/systems-index.md`).
- [NICE] The "Lenses" and "What the QA lens found" blocks are authoring notes inside the rules; the header's "Creative Director Review" is still a self-review.
Reviewed-Content-Hash: design/gdd/conditions.md 81914657edae74751691c37d4d9009037cfb8003
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 17d6434168d52c3ba0e196c30b243841207d1839
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 36e87ceb8b859c5934467609c48ef4575775a991
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 269e4611c4ed114d575d49c53c67a28a7cbfecc1
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f

### Full report (second review)

## Design Review: Conditions
Specialists consulted: none (lean, one independent reviewer). The three standing checks were applied by the reviewer: game design against the Player Fantasy, systems with boundary values in every formula, QA on every acceptance criterion.
Re-review: Yes, prior verdict was NEEDS REVISION on 2026-12-12 (5 blocking items)
Coverage: all 1,836 lines of `design/gdd/conditions.md` were read in ranges (Summary to Open Questions, every table). The freshness check said CHANGED for the target, the registry and every related file, so the full review was done. Related documents were read by section: Hits, damage and defence (rules 5, 6, 15 to 19, 26, 27), Heroes and party (rules 12 to 18), HUD (rules 11, 27), Combat presentation and feedback (rules 42 to 46), Creature behaviour (rules 21, 33, 38), Creature roster and threat reading (rule 14, stat rows), Hero actions (rules 18, 21, 24), the concept's Pillars 2 to 4, the registry entries for the ten kinds and the Formulas, and all rulings R1 to R44. Not read: Party movement and camera, Game flow, Interface foundation, Sound playback and mix and the art bible (checked only by the figures Conditions quotes from them, which the first review had matched); no part of the target was left unread.

### First review's blocking items
| # | Item | Status |
|---|------|--------|
| 1 | Player Fantasy: "Tobin has 30 health" | ANSWERED (line 94 now "Tobin has 36 health and the venom will take 24 of it"; matches Heroes and party rule 22 and Formula 3, lines 809-813) |
| 2 | Rule 5 check 1 refused a carried kind at the limit | ANSWERED (line 229: "carries `max_conditions_per_bearer` (12) conditions and does not already carry this kind"; Edge Cases 951-953 and AC-04 agree) |
| 3 | Rule 6 "only if that blow did real harm" | ANSWERED (lines 247-250: laid unless glanced, immune or taken down; "a solid blow of harm 0 ... lays it"; consistent with the AC preamble and Hits rule 17, where a strike of high harm 0 exists) |
| 4 | Same-rank dose could push `clock_steps_left` to 5 | ANSWERED (rule 9 line 303 and Formula 4 lines 837-838 set `full_time` to `renewed_time`; Formula 6 lines 876-887 states "never more than `full_time`" and works the 37.2 s case; AC-47 lines 1694-1697 tests it; registry notes agree) |
| 5 | AC-55 could not be passed or failed | ANSWERED (AC-55 lines 1747-1755 now counts calls and list growth with a test double; the time budget is AC-56, ADVISORY until the reference machine is named, as R14 asks) |

### Completeness: 8/8 sections present (workflow `full`)
`gdd-structure-check.sh`: PRESENT for Overview, Player Fantasy, Detailed Rules (as `## Detailed Design`), Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria; no ABSENT, no PLACEHOLDER. Each holds real content. Visual/Audio, Game Feel, UI Requirements, Cross-References and Open Questions are also present.

### Dependency Graph
- ok heroes-and-party.md, hits-damage-and-defence.md, game-flow.md, party-movement-and-camera.md, interface-foundation.md, sound-playback-and-mix.md, hero-actions.md, creature-behaviour.md, creature-roster-and-threat-reading.md, hud.md, combat-presentation-and-feedback.md: all exist and cite this document (R15: the thirteen written documents each have a row or a citation).
- not found, and marked "not yet written" in the text: 11 Spells and schools, 15 Rest shrines, defeat and return, 22 Items, equipment and inventory, 24 Attrition and supplies, 26 World state, 27 Save and load, 32 Hero menus, 47 Creature population.
- Dependencies line 1087 counts five dependencies and eight dependents, and the table lists exactly those.

### Registry Values
Searched the whole document for the ten `condition_*` names, `hold_base`, `condition_time`, `condition_total_harm`, `renewed_time`, `cure_reaches`, `clock_steps_left`, `hold_per_edge`, `hold_max`, `hold_min`, `min_condition_time`, `hero_bar_time_max`, `bar_rest`, `tick_default`, `clock_steps`, `max_conditions_per_bearer`, `max_condition_modifiers`, `venom`, `keenness`, `walk_speed` and `stagger_rest`: 114 lines printed, all checked. No conflict. Roster times, ranks, cure words, weights and tiers match the ten registry entries; the formula ranges now match the registry's revised ranges ([-24, 176], [0.5, 1050.0], [0, 207900], [1, 8]); `bar_rest` 6.0, `hero_bar_time_max` 8.0, `min_condition_time` 1.0, `tick_default` 3.0, `max_conditions_per_bearer` 12, `clock_steps` 4 agree. Cross-document: `lean_per_edge` 4 and `fortune_lean` 2 (Cursed's "each 4 points is one point of edge, which is 2 on the lean"), `glance_line` 20 and `telling_line` 95 (Afraid's range note), `lean_limit` 40 (Blinded's) all agree with Hits. Worked examples recomputed and correct: formula 1 table, 33.8 and 38.2 s, 7/22/60 and 8/24/64, shares 6/20/56 and 22/67 per cent, 11.3 s, 30.7 s, 86 health, steps 4/3/2/1/1 and 4 for the 37.2 s case, yardstick 45% and 57%.

### Required Before Implementation
1. **Rule 26 roster, lines 585-599 (with rule 2 line 176; rule 5 check 2 line 230; Edge Cases line 933; AC-05).** Rule 2 makes "Bearers: Heroes, creatures or both" a field of every row and gives it no default. None of the ten roster rows states it, and "which bearers it is for" on each modifier is stated only for Hobbled ("Hero: ... Creature: ...") and Weakened. Check 2 answers `cannot bear` for a bearer that is not one of the kind's bearers, so the answer for every kind on every bearer depends on a value the document does not give. The case that splits implementations is Cursed, "Fortune -4 / -8 / -12, flat": a hero has the attribute Fortune (Heroes and party rule 4), a creature has only a "Fortune edge" stat (Creature roster, stat rows, line 176), so a flat -4 on it is four points of edge, not one, and Heroes and party rule 13 refuses a modifier on a stat the bearer does not have, for which rule 11 here says nothing (it covers only a full bearer). Fix: add a Bearers column to the roster (for example Poisoned, Hobbled, Dazed, Asleep, Afraid, Weakened, Blinded, Hushed, Fevered: both; Cursed: heroes only, or give the creature figure in edge points) and, for rows with different stats per bearer, the stat for each; add to rule 11 "if Heroes and party refuses a modifier for any reason, the condition is still laid without it and the refusal is reported". Add the column to the registry entries only if the coordinating agent wants it there (`design/registry/entities.yaml`, the ten `condition_*` entries, a `bearers` field).

### Recommended Revisions
1. **Rule 11, lines 322-324 and Edge Cases 1022-1024.** "with itself as the source": Heroes and party rule 13 keeps one modifier of each kind per stat per source, so a Hobbled on Aldith and one on Corm, both on the party's `party_walk_speed`, must have different sources or the second replaces the first and AC-30 fails. Fix: "the source is this condition on this bearer (kind and bearer), so that two hobbled heroes hold two modifiers".
2. **Formula 3 Output Range, lines 803-804.** "`tick_harm` 1 to 198 (99 at a ward of -100)": it is 198 at -100 and 99 at 0. Fix the parenthetical.
3. **Rule 5, check 1, line 229.** The last three clauses ("the kind carries `no_acts`, the bearer is a hero and no reach, shot or burst is behind the call") are one condition; join them with "and".
4. **Player Fantasy, lines 87-89 and 107-109.** The promise to know "who did it, what it is costing and when it will be over, without opening a menu", and a mark on a creature, are not what the HUD (two marks and a tally; a four-step clock) and Combat presentation (nothing over a creature; marks on the read tag only while looked at) deliver. Fix: promise what the plate shows (what and about how long, at a glance) and put who and the exact time on the hero sheet; say "on a hero's plate and a creature's body and read tag".
5. **Yardstick lines 898-904; knobs lines 1130-1131.** Worked only at the starting values. Over the safe ranges `hero_bar_time_max` 12 and `bar_rest` 3 give 80%; a hero with `hold_mind` -50 is dazed for 7.5 s (56%). Fix: add the worst case over the ranges to the yardstick or couple the ranges. The creature side is held by Creature roster rule 14 (one barring creature per pack, a rest of 8 s or more), which should be cited here.
6. **Rule 23, lines 535-536.** Fixed "-50 to 75" against knobs `hold_min` and `hold_max`; write the limits as the knobs.
7. **Acceptance Criteria.** AC-02 does not check the roster's figures; Hobbled on a creature, Weakened on a creature, Blinded, Hushed and Cursed have no criterion; AC-04, AC-33, AC-37, AC-39, AC-45 and AC-50 bundle five or more outcomes. Fix: one data-driven criterion that compares every figure with rule 26 and one that lays each kind on each bearer it is for; split the bundles.
8. **Rule 16 table, line 425, and rule 19.** "The party rests: Passing ones" does not say heroes only; creatures are not rested. Say so in the table.

### Specialist Disagreements
None. One reviewer.

### Nice-to-Have
- Systems index entry 10 "Lasting states" (other document: `design/gdd/systems-index.md`).
- Move the "Lenses" and "QA lens found" authoring notes out of the rules; a real creative-director pass is still unrecorded (header line 8).
- Tuning Knobs `hold_min` "Too low" says "twice their time"; at -75 it is 1.75 times.

### Specialist-check summary (lean mode)
- **Game design, Player Fantasy delivery.** The rules deliver the two moments: Tobin's strong poison is 12 ticks of 2 = 24 of his 36; the roar that dazes Corm is a burst, which rule 15 allows, with a tell of 1.2 s or more (Creature roster rule 14). "No hidden roll" now names the quality roll as the only chance. Gap: the plate's two marks and four-step clock deliver "what and about how long", not "who did it" or "when" in seconds (Recommended 4).
- **Systems, boundary values.** Formula 1: edge -3 to 22 times 3 to 8 gives -24 to 176, held by the stat. Formula 2: hold 75 on 1.0 s gives 0.3, raised to `min_condition_time`; hold -50 on 600 s gives 900; -75 gives 1050; hero cap applies after hold. Formula 3: time under a tick gives 0 ticks; ward 90 on harm 4 gives 1; ward -100 on 99 gives 198; tick is at least 1.0. Formula 4: `renewed_time` never below `time_left`, and `full_time` follows it. Formula 6: `time_left` never exceeds `full_time` now, so 1 to `clock_steps`; `full_time` at least 0.5. Formula 5: boolean. Yardstick: 80% at the ends of the two knobs (Recommended 5). The 1 ms allowance in rule 24 holds AC-22 and AC-58.
- **QA, independent testability.** 59 criteria; all can be passed or failed with their stated set-up (AC-55 now counts calls; AC-56 is ADVISORY). Arithmetic in AC-03, 12, 13, 14, 17, 18, 19, 22, 25, 26, 30, 33, 34, 44, 46, 47, 50, 57 and 58 recomputed and correct. Gaps are in Recommended 7.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). Six formulas, a closed table of ten kinds, nineteen listed relations, a save record and an announcement surface used by HUD and Combat presentation. No new ADR is required.

### Verdict: NEEDS REVISION
One blocking item, a missing column of data, not a design change. With the Bearers column added and rule 11's refusal wording widened, the document has no blocking item left. Every section was read, so NOT ASSESSED does not apply.

Other documents asked to change: none required. Optional: `design/registry/entities.yaml` (a `bearers` field on the ten `condition_*` entries, if the coordinating agent adds one); `design/gdd/systems-index.md` (entry 10 wording, nice-to-have).


## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 2
Summary: This entry is a closing check. The diff since ace58a1 was read in full and every section it touches (Player Fantasy, rules 1, 2, 5, 11, 16, 21, 23 and 26, Formula 3, the yardstick, Edge Cases, AC-24 and AC-60 to 62, Open Questions) was re-read as it now stands; untouched sections stand on the second review. The one blocking item is answered: rule 26 has a Bearers column (nine kinds both, Cursed heroes only), rule 11 and rule 5 say what happens when Heroes and party refuses a modifier (`modifier refused`, ruling R47), and AC-24, AC-60 and AC-61 test it. The structure check shows 8 of 8 sections.
Prior verdict resolved: Yes (1 of 1 blocking item answered)
Findings:
- [RECOMMENDED] Acceptance Criteria: AC-04, AC-33, AC-37, AC-39, AC-45 and AC-50 still bundle five or more outcomes under one checkbox (carried from the first and second reviews); split one per outcome.
- [RECOMMENDED] Visual/Audio Requirements and UI Requirements: no row says what is shown for "condition not laid" with `modifier refused`; HUD (line 658) and Combat presentation (line 905) already say "nothing, noted for the team", so one line here would close the loop.
- Checked and clean: R47 carried as ruled; the other recommended items of the second review (rule 11 source, Formula 3 parenthetical, rule 5 check 1, Player Fantasy, yardstick over the knob ranges, rule 23 limits, rule 16 rest row) are all in the text; 12/15 = 80% and 7.5/13.5 = 56% recompute; AC-61's nine kinds are the nine "both" rows; no knob or registry value was changed (`hold_min` -50, `hold_max` 75, `hero_bar_time_max` 8.0, `bar_rest` 6.0 agree).
Reviewed-Content-Hash: design/gdd/conditions.md 9885096ff032991592f127b4536dd053db991c2b
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 736488658b6b566c3c99805b67be2d9a9ca9f385
Reviewed-Content-Hash: design/gdd/hud.md c67e65d2dc991bd9547909d3c91b2e913773bd55
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md a9b19fb52ae64ba32b15c086c88fa573313ddbda


## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches (Visual/Audio Requirements events table, UI Requirements list, Acceptance Criteria) was re-read; untouched sections stand on the earlier reviews. The diff adds one row and one bullet saying `modifier refused` is shown nowhere, and splits the six bundled criteria into single-outcome ones (AC-04a to e, 33a to d, 37a to f, 39a to d, 45a to d, 50a to g); every split keeps its original set-up and outcome and each can be passed or failed on its own. No ruling from R79 to R89 names this document.
Prior verdict resolved: Yes (2 of 2 recommended revisions of the closing check applied: the six bundles split, and the `modifier refused` rows added to Visual/Audio and UI Requirements; both agree with HUD line 658 and Combat presentation line 905)
Findings:
- No blocking or recommended item. No other line of the document refers to the old numbers AC-04, AC-33, AC-37, AC-39, AC-45 or AC-50; no knob, formula or registry value was touched; the structure check shows 8 of 8 sections.
Reviewed-Content-Hash: design/gdd/conditions.md d9c79401d783b1d366fedc209cb7e74b0b17c510
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1


## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change; the registry's two changes (`speed_floor` on the party's walking-speed formula, and the new `idle_gap` entry owned by the HUD) were read against it. Neither contradicts anything it says (it names no `target_speed`, `speed_floor` or `idle_gap`, and its Hobbled and `walk_speed_min` text concerns the stat's floor, not the formula's); everything else stands on the earlier reviews.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/conditions.md d9c79401d783b1d366fedc209cb7e74b0b17c510
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912


## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: Read the diff of this document and of the registry from 2754054 to 7f95b04, after the third cross-document check and ruling R91: the document changed only in the Status line (Approved), and no registry change names it. Heroes and party rule 16 (a list is judged in order, taken whole or refused whole) agrees with rule 11 here (a condition's modifiers go on as one change, a replacement swaps as one change, and any refusal means the condition is not laid, ruling R47); everything else stands on the earlier reviews. Related documents are stamped to record that today's cross-document check covered them, not that they were re-read whole.
Prior verdict resolved: Yes
Findings:
- none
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
Reviewed-Content-Hash: design/gdd/interface-foundation.md 5cd8de2282de9bd7701fc462e70375891749bd83
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md e20955212dd81d600d886e914327d0b7278dec88
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md c745021e4e1ece0d1a59651771c0e15b51d40faf
Reviewed-Content-Hash: design/gdd/systems-index.md 81c301a5d693e9a35271c715b5a3b5c1e478aaf9
Reviewed-Content-Hash: design/registry/entities.yaml 31bbb48d4d3f65ad3c1cf73b86ee5a26a48f22e1


## Review — 2026-12-12 (stamp after rulings R92 to R95) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: Read the diff of this document and of the registry from 7f95b04 to f792e54, after the fourth cross-document check and rulings R92 to R95: this document did not change and no registry entry that changed names it (only `act_loose`'s note mentions Hobbled rank 1). R94's example holds against rules 11 and 13 here: Hobbled's -20 % (stack key `hobbled`) and a bow's draw of -25 % (key `act_feet`) are both percent modifiers on `party_walk_speed` with different keys, so both count and add, 5.0 x 0.55 = 2.75 m/s; Hobbled at -50 % with a draw gives 1.25, held at `walk_speed_min` 1.5 by the stat's own limits (Edge Cases, Movement). Everything else stands on the earlier reviews; related documents are stamped to record that today's cross-document check covered them, not that they were re-read whole.
Prior verdict resolved: Yes
Findings:
- none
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
Reviewed-Content-Hash: design/gdd/interface-foundation.md dfdb7dd2b81170f03a055ea18b71d155ed0fb9cc
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 6ccb10d216a5f366ab2f3ef3ac0f68cd7e71635d
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d42c64db544d187760e3c0af5ffa75b32efabc1f
Reviewed-Content-Hash: design/gdd/systems-index.md a14cb863ec73e428f1928357c25f0baa8bbab6d1
Reviewed-Content-Hash: design/registry/entities.yaml 27e5c7478b94b7ee2b52272ffa17e2ff7af1086b

## Review — 2026-12-13 (stamp after ruling R97) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R97 carried into this document what the architecture records settled. In Conditions, Edge Cases say blows landing in the same step are simultaneous and a sleeper wakes at that step's drain, rule 18 says nothing is laid on the dead, and rule 21 gives the settled reading of the change in hand. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md 8270a5d12491af14cd8fbe5109a471663484cd09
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
Reviewed-Content-Hash: design/gdd/interface-foundation.md ac9546f6624c7a5d7f7fac6e4b14057fb9998df3
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md f94033b7c3171f33c1ecb6789b06c1499f8ff188
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d22429641c7763a4ac767eb332c7aece93f4b115
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R98) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R98 carried into this document what the last architecture records settled. In Conditions, rule 6 now points to Hits, damage and defence rule 26 for when a shot's condition is laid, and the Input Responsiveness row adds "for a shot, one frame later". This is a reading, not a design change. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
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
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 72df4b44ef6e1526d26b42ae387372433576c7b8
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 833964fb9fe6b971d672cc9f6aed80d82af8a00b
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R99) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R99 carried into this document what the architecture review settled. In Conditions, rule 25 and the Edge Cases now say a saved condition whose kind exists but whose modifiers Heroes and party refuses when it is put back is dropped and reported as one whose kind the data no longer has, the hero's other conditions are put back, and the build goes on (point 14 b). A new criterion, AC-63, covers it. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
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
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 11ec73fa1b2c70692602011f5cf92486eba6ef79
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
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 4cb061c6486ca02e097678cc79a1cb0d4e060600
Reviewed-Content-Hash: design/gdd/systems-index.md b79f46e1671df304f7ddd62d4363d77530d955c7
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
