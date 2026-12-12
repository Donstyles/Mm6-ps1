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
