# Review log: Heroes and Party (design/gdd/heroes-and-party.md)

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 6 | Recommended: 9
Summary: All 8 required sections are present and the arithmetic (formulas 1 to 6, all worked examples, AC-07, AC-08, AC-13, AC-16, AC-18) checks out at the boundaries; the registry values for the six callings, the three base formulas and the attribute knobs match. The blocking problems are all at the seams with documents written after this one: the stat catalogue forbids the same-named stat that Hits and Creature roster add for creatures, "change health" does not return what Hits expects, rule 4's Aim line contradicts Hits rule 12, "spend mana" has no outcome for a negative cost, "reported" has no channel, and three Dependencies statements still say nothing else is written. None needs a redesign.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Core Rules, rule 12 (lines 278-293), Edge Cases (812-813), AC-14: catalogue refuses a second stat "with the same name", yet Hits (rule 24) adds each of six stats "once for heroes and once for creatures" and Creature roster adds creature `max_health` beside the hero one.
- [BLOCKING] Core Rules, rule 8 (lines 234-241): "change health" answers only the amount applied; Hits (its "Take harm" row, line 167) expects "whether the receiver went down" from it.
- [BLOCKING] Core Rules, rule 8 (lines 238-241): "spend mana" with a negative or non-whole cost has no stated outcome; a negative cost passes the "at least cost" test and adds mana past the limit.
- [BLOCKING] Core Rules, rule 4 (line 190) and header concern 3 (line 8): Aim is "how reliably a blow or a shot lands", but Hits rule 12 says "There is no roll to hit"; Aim feeds `keenness`.
- [BLOCKING] Interactions (456-459, 463, 486-489) and Dependencies (854, 878-880): text says no dependent is written, only Input and Game flow exist, the index lacks 2, and "thirteen" match; the same document cites written documents 2, 8, 9, 10, 12, 13, 30, 31.
- [BLOCKING] Rule 12 (line 292), Edge Cases (790, 797, 811), AC-14, AC-15, AC-21, AC-22: "reported" is asserted by four criteria and never defined (no channel, no payload).
- [RECOMMENDED] Edge Cases, "Raising a hero again and again" (821-824): a heal of 1 raises a hero; the only price is 8's 3.0 s. Decide a minimum raise or accept it on the record.
- [RECOMMENDED] Rule 19 (364-385): order of "attribute raised" against "stat changed" is not stated.
- [RECOMMENDED] Rule 8 and States (426-428): "change health/mana" while Building, and "change mana" on a Down hero, have no stated outcome.
- [RECOMMENDED] AC-24 (1270-1274): the fourth hero is not described; no AC for stack-key tie, No-party refusal, Live to No party to Building path, party-down mark returning and re-announcing, "change mana".
- [RECOMMENDED] AC-26 (1282-1286) and AC-27 (1287-1292): no reference image or named machine, so neither can be passed or failed as written.
- [RECOMMENDED] Game Feel, Feel Acceptance Criteria (1052-1059): no tester count or pass threshold.
- [RECOMMENDED] Formula 3 "Why" (621-622) and `pool_limit_cap` knob (898): "readable on a plate" and "a plate needs a fourth figure" contradict HUD ("The HUD shows no number") and this document's own UI table.
- [RECOMMENDED] Formula 1 (504): `round_step` with step 0.01 in floats can round a true half-step the wrong way; specify integer hundredths.
- [RECOMMENDED] Player Fantasy (68-69): "the two seconds it takes to get her up" against `rise_time` 3.0 s.
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 53643fa7b230810f8cb4b1a777fca1418412af43
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106
Reviewed-Content-Hash: design/gdd/hero-actions.md 2c0bc206ae3e9548ba2b934391e7fc683f3988e4
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 4374a2cec94eda9fcb3b325e88ceba2f0dd08175
Reviewed-Content-Hash: design/gdd/conditions.md 56e116782a612e2308b8d0b31a28b8959a96f423
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 7e6e3b2c50867a75c227a8aba62ac4ed766373ca
Reviewed-Content-Hash: design/gdd/creature-behaviour.md c8c4f9982667edb49dc7a30166b42f982f3caadc
Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md f9792de3a96b4c3c4c3bbe05fa8a73eb90306cca
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md bbd94acc0640cd6dce0d77e79a10e7be7576aef4
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 523ca167086efb8abf5e03de9dd7818499680b97

### Full report

## Design Review: Heroes and Party
Specialists consulted: none (lean, one independent reviewer; the game-design, systems and QA checks were applied by the reviewer)
Re-review: No — first review (no prior log existed; `review-receipts.sh check` printed RECEIPT: NONE)

The target is 1,320 lines (84 KB) and was read in full by line range: lines 1-1320, every section and table. Nothing was left unread. Related documents were read by section only (see the stamps above); the registry was grepped, not read whole.

Owner decisions treated as fixed and not reviewed: the calling is fixed at party creation (2026-12-08, "I told you it's like might and magic 6"); "I want a different set" of attributes (the reading of it into seven specific attributes is the agent's and was reviewed); "Knocked down, can be brought back" (2026-12-08); the 2026-12-12 "Dumb System." ruling on slot-based blow taking (recorded in Open Questions, not reviewed).

### Completeness: 8/8 sections present (8 required at `full`)
Overview, Player Fantasy, Detailed Design (accepted as Detailed Rules), Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. `gdd-structure-check.sh` reported all eight PRESENT and no PLACEHOLDER. Spot-read for emptiness: all eight carry real content. Visual/Audio, Game Feel, UI Requirements, Cross-References and Open Questions are additional sections, not required.

### Dependency Graph
The document's own table (lines 837-862) plus the Cross-References table (1097-1117):
- ✓ 2 party-movement-and-camera.md — exists (rule 5 cited: `party_walk_speed` tier 3, base 5.0, 1.5 to 9.0, step 0.01 — matches registry `walk_speed_*`)
- ✓ 8 hero-actions.md — exists (rules 12, 16, 22, 27 cited and found; `rise_time` 3.0 matches registry)
- ✓ 9 hits-damage-and-defence.md — exists (rules 14, 17, 20, 24 found)
- ✓ 10 conditions.md — exists (rules 11, 12, 18, 23, 25 found)
- ✓ 12 creature-behaviour.md — exists
- ✓ 13 creature-roster-and-threat-reading.md — exists
- ✓ 30 hud.md — exists (rules 10, 11, 14, 15 found)
- ✓ 31 combat-presentation-and-feedback.md — exists (rules 12, 31, 35 to 37 found)
- ✓ 1 input-and-bindings.md — exists (`hero_pick_1` to `hero_pick_4` found)
- ✓ 6 game-flow.md — exists (rules 5, 11, 14 found; rule 5 is "Three clocks")
- ✓ sound-playback-and-mix.md rule 20 — exists, found
- ✓ design/art/art-bible.md — exists
- ✗ 11 Spells and schools — NOT FOUND (Not Started in the index)
- ✗ 15 Rest shrines, defeat and return — NOT FOUND (Not Started)
- ✗ 18 Skills and masters — NOT FOUND (Not Started)
- ✗ 19 Party creation — NOT FOUND (Not Started, Alpha)
- ✗ 22 Items, equipment and inventory — NOT FOUND (Not Started)
- ✗ 23 Placed rewards and loot — NOT FOUND
- ✗ 24 Attrition and supplies — NOT FOUND (Not Started)
- ✗ 25 Trade and services — NOT FOUND (Not Started)
- ✗ 27 Save and load — NOT FOUND
- ✗ 32 Hero menus — NOT FOUND (Not Started)
The missing ones are all later systems that depend on this one and the document marks them "not yet written". That is expected for a Foundation system and is not a finding. Direction check: the systems index lists 7 as a dependency of 2, 8, 9, 10, 11, 13, 15, 18, 19, 22, 24, 25, 30, 32; 12, 23, 27 and 31 are recorded as pending the next mapping pass (index lines 668, 689, 703). The documents for 2, 8, 9, 10, 12, 13, 30 and 31 each name this one in their own Dependencies, so the pairing is bidirectional where both sides are written.

### Registry Values
Searched `design/registry/entities.yaml` (332 entries) for entries owned by this document (`source: design/gdd/heroes-and-party.md`): 16 found: `calling_warden`, `calling_hewer`, `calling_outrider`, `calling_wayfarer`, `calling_tender`, `calling_scrivener`, `stat_final`, `attribute_edge`, `max_health_base`, `max_mana_base`, `party_size`, `attr_baseline`, `attr_step`, `attr_natural_max`, `attr_final_max`, `pool_limit_cap`. Entries owned elsewhere that this document restates (`walk_speed_base/min/max`, `rise_time`) were also checked. Every value was compared with the document wherever it appears:
- Six callings: base health 44/36/30/28/24/18, per Grit 4/4/3/3/3/2, casting none/none/none/Wits/Spirit/Wits, base mana 0/0/0/6/10/12, per point 0/0/0/1/2/3 — all match rule 3, formula 3 and 4 ranges, AC-07, AC-08, AC-25.
- `attr_baseline` 10, `attr_step` 4, `attr_natural_max` 50, `attr_final_max` 99, `pool_limit_cap` 999, `party_size` 4 — match the rules, knobs and AC.
- `max_health_base` range [20, 440] and `max_mana_base` range [0, 309] — match. `attribute_edge` range [-3, 22] — matches.
- `walk_speed_base` 5.0, `walk_speed_min` 1.5, `walk_speed_max` 9.0 — match line 859. `rise_time` 3.0 — matches lines 839 and 1307.
No value conflicts. Two registry notes need a wording change (see "Other documents"): `pool_limit_cap` says "the highest value max_health or max_mana may take" while the creature `max_health` runs to `creature_health_max` 20,000; and the registry has no entry for `hurt_pct` (50), `grave_pct` (25), `hero_name_max` (14), `start_attr_total` (84), `flat_limit_*`, `pct_limit_*` or `max_modifiers_per_bearer`, all of which other documents already cite (HUD cites `hero_name_max`; Hits cites `pool_limit_cap`). That omission is advisory.
Whole-document search: the reviewer searched the target for the six calling names, the nine owned stat names, the four band words and the numeric keys above; every line was checked against the registry or the formulas, whatever section it sat in (including the rule 22 table, the Formulas examples and the ACs). The two-way arithmetic checks: all six spreads add to 84; the rule 22 healths (108, 92, 63, 36) and Tobin's mana 66 follow from formulas 3 and 4; the edge table of formula 2 is right in every cell; the formula 5 example (55 Whole, 54 Hurt, 27 Grave at limit 108) is right; AC-16's four results (19, 1, 1, 19) are right.

### Required Before Implementation

1. **The stat catalogue cannot hold the stats that two written documents add to it.** Where: Core Rules, rule 12 (lines 278-293), Edge Cases "Announcements and the catalogue" (812-813), AC-14 (1201-1207). Wrong: rule 12 says a catalogue entry has "a name, the kind of bearer it belongs to" and the edge case says "If two systems add a stat with the same name at start-up: the second is refused and reported." Hits rule 24 (`design/gdd/hits-damage-and-defence.md`) adds six stats "each once for heroes and once for creatures"; Creature roster (line 217) adds a creature `max_health` beside this document's hero `max_health` (tier 1; the creature one is tier 2, highest 20,000). Read literally, the second of each pair is refused and the creatures have no health limit or `might`. Two programmers would resolve it differently (key by name, or key by name and bearer kind). Fix: in rule 12 say the catalogue is keyed by name together with bearer kind (hero, party, creature); change the edge case to "the same name for the same kind of bearer"; add to AC-14 a case where one name is added for heroes and again for creatures and both are accepted, and one where the same name is added twice for heroes and the second is refused. Fix lives here; Hits and Creature roster need no change.

2. **"Change health" does not return what Hits needs from it.** Where: rule 8 (231-241), formula 6 (684-707). Wrong: the call "answers with the amount that was really applied". Hits (line 167) defines "Take harm" as answering "with the amount really taken and whether the receiver went down" and states "For a hero this is Heroes and party's 'change health'"; its rule 20 uses the "went down" answer to decide whether a blow staggers. Heroes and party never says it returns that. Fix: add to rule 8 that "change health" and "change mana" answer with the amount applied and, for health, whether the hero went from Standing to Down by this call; add it to formula 6's output, AC-09 and AC-11 (a call that takes a hero to 0 answers "went down: yes"; harm to a Down hero answers 0 and "went down: no").

3. **"Spend mana" has no outcome for a negative or non-whole cost.** Where: rule 8 (238-241). Wrong: "If the hero is standing and has at least `cost` mana, the mana is taken". A cost of -5 satisfies that test and "takes" -5, that is adds 5, and can push mana above `max_mana`, breaking the pool invariant of rule 7. The "not whole is refused" sentence (246-247) covers "amounts", not "cost". Fix: state that a cost below 0 or not whole is refused, as for the change calls; add a line to AC-10 (spend -1 and spend 1.5: refused, mana unchanged).

4. **Rule 4 defines Aim in terms Hits has since overruled.** Where: rule 4 table (line 190) and the header concern 3 (line 8); Open Questions row at 1309 says "Rule 4's wording for Aim ... should be read as how cleanly". Wrong: "Aim | How reliably a blow or a shot lands" — Hits rule 12 says "There is no roll to hit. ... Nothing in this system makes a blow miss by chance"; Aim feeds `keenness`, "the striker's part of the lean" (rule 24). The sentence on line 203-204 says "This document fixes what each attribute means", so the meaning stated here is the binding one and it is wrong. Fix: reword Aim to "how cleanly a blow lands: it sets the lean toward a better quality (9's `keenness`)"; do the same for the shot in the Fortune row if needed; update the header concern 3 and the Player Fantasy "Different hands" bullet if they lean on rolls to hit.

5. **Dependencies and Interactions state things the same document contradicts.** Where: lines 456-459 and 463, 486-489, 854-855, 878-880. Wrong, quoting: "Of the systems above, none is written yet, so no pairing can be checked today. The two written documents, Input and bindings and Game flow, neither depend on this one" (878-880) — but lines 839-843, 859 and 862 cite rules in the written hero-actions, hits-damage-and-defence, conditions, creature-behaviour, party-movement-and-camera and combat-presentation documents. "Neither written dependency document conflicts" (486) is the same stale claim. "These thirteen match the systems index" (854) sits under a table of fourteen rows (12 was added). Row 2 in the Interactions table carries the "not listed in the index" asterisk (463) while line 859 says "The index now lists the dependency" (and index row 2 does list 7). The Interactions table has no row for 12 Creature behaviour (`move_speed`) though line 843 lists it, and row 31 has no asterisk though it is not in the index. Fix: replace 878-880 and 486-489 with a statement that the pairings with 2, 8, 9, 10, 12, 13, 30 and 31 were checked on 2026-12-12 and by which findings (items 1, 2, 4 of this review show they were not all fully checked), correct "thirteen", remove the asterisk from row 2, add a row for 12 and an asterisk to 12 and 31.

6. **"Reported" is used as an observable outcome and never defined.** Where: rule 12 (292, "with a report that names it"), Edge Cases (790, 797, 811), AC-14 ("refused and reported"), AC-15 ("refused and reported"), AC-21 ("the fault is reported"), AC-22 ("the correction is reported"). Wrong: a test can only pass or fail on something it can observe; the document defines "refused" in its word list (line 119) but not "reported". One programmer will write to the log, another will emit an announcement, a third will return a value. Fix: add a word to the list at lines 111-120: "**Reported** means written to the game's log with a reason, hero slot and the offending value, and available to a test as a list of reports" (or whatever the architecture decision chooses), and add "report" to the table in rule 19 if it is to be heard. The AC then reads the list.

### Recommended Revisions

1. **[game-designer] A heal of 1 raises a hero.** Edge Cases (821-824), Open Questions (1307), header concern 1 (line 8). The only price of a fall is 8's `rise_time` 3.0 s, now written. The document accepts this as an agent decision with Pillar 2 risk named. Consider a minimum health on being raised (for example the greater of 1 and a share of the limit) or record "accepted" with the reason, since the owner has not ruled on it.
2. **[systems] Order of "attribute raised" against "stat changed".** Rule 19 (380-382) fixes the order for pool changes only. A raise of Grit announces "attribute raised", "stat changed" for Grit and `max_health`, and possibly a pool cut. Fix: add "attribute raised comes first, then stat changed lowest tier first, then pool changes", and make AC-05 or AC-18 assert it.
3. **[systems] Calls with no stated outcome in some states.** "Change health" and "change mana" while Building (the State table says nothing is announced and no pool is cut, line 427, but not whether the call is accepted); "change mana" on a Down hero (rule 9 says a Down hero keeps mana). Fix: one sentence each.
4. **[qa-lead] AC gaps and one incomplete setup.** AC-24 (1270-1274) describes three of four heroes. No criterion covers: a stack-key tie (Edge Cases 745-747), calls refused in No party (426), the Live to No party to Building path (430), the party-down mark returning to Up and announcing again on a later fall (449-452), "change mana", band announcements on a restore. Add one line each.
5. **[qa-lead] AC-26 and AC-27 cannot be passed or failed as written.** AC-26 (1282-1286) compares a screenshot to "that Visual/Audio Requirements asks for", which only says "a lasting change ... carried by shape". Point it at HUD's mock-up or its rules 11, 14 and 15 and name the frames. AC-27 (1287-1292) names "the machine used for the combat room"; name it, or state the figure as a ratio of the measured frame, and say how the 0.5 ms is measured. The document admits the second gap (1296-1297).
6. **[qa-lead] The four Feel criteria (1052-1059) have no threshold.** State the number of testers and the share who must pass (for example all of 3).
7. **[systems] Formula 3 and `pool_limit_cap` mention numbers on a plate.** "Three figures at most keeps the number readable on a plate" (621-622) and "Above 999 a plate needs a fourth figure" (898). HUD says it "shows no number" and the UI table (1069) puts both numbers on the sheet only. Move the reason to the sheet.
8. **[systems] Rounding at step 0.01.** Formula 1 (504) is stated in floats; `floor(x / 0.01 + 0.5)` on a float can round a true half-step down. Say stats with step 0.01 are held as whole hundredths, or that the half-step rule is tested in AC-16 for a 0.01 stat (for example `party_walk_speed`).
9. **[game-designer] Player Fantasy "the two seconds it takes to get her up" (68-69)** against `rise_time` 3.0 s. Say "a few seconds" or "three".

### Specialist Disagreements
None: no specialists ran. The three standing checks were applied by the reviewer: the game-design check found the fantasy delivered (see verdict), the systems check found no formula that goes degenerate inside its stated ranges (every boundary below), and the QA check produced Recommended items 4 to 6 and Required item 6.

Boundary checks made (systems): formula 1 at pct_total -100, -250 and below, flat -999 and 999 times 128 modifiers, base 0, half steps (18.5 gives 19, 18.9 gives 19), stat_max and stat_min clamps — all stay inside `stat_min` to `stat_max`. Formula 2 at 1 (-3), 99 (22), 10 and 13 (0), 14 (1) — correct; step 0 refused. Formula 3 at Grit 1 (Scrivener 20, Warden 48) and 99 (440); with -500 flat 1; with +900 flat 999 — correct. Formula 4 at casting 1 and 99 for each casting calling, non-caster 0, percent on base 0 giving 0, flat +10 then percent +50 giving 15 — correct. Formula 5 at limit 1 (health 1 is Whole), limits 2 and 3 (health 1 Hurt, no Grave), limit 4 (health 1 Grave), limit 108 at 54, 55, 27, 28 — correct. Formula 6 at full pool, zero pool, limit 0 mana, overkill harm, over-heal — correct. The only degenerate input found is the negative `cost` in item 3 above.

### Nice-to-Have
- The safe ranges of `hurt_pct` (40 to 75) and `grave_pct` (10 to 40) share the value 40; picking 40 for both is inside both ranges and refused by the loader. Say "grave_pct at most hurt_pct minus 5" or narrow one range.
- The "Where the decisions come from" table (lines 45-53) quotes the owner's naming of a commercial game; fine as a record, but the attribute set (one-for-one with that game's seven) is already Open Questions row 1310, and the anti-pillar bars any name from an existing game. Keep the row open until 9, 10, 11 each name a job for every attribute (9 has now given Brawn, Aim, Quickness and Fortune jobs; Grit, Wits and Spirit still rely on 10 and 11).
- Registry entries for `hurt_pct`, `grave_pct`, `hero_name_max`, `start_attr_total`, `max_modifiers_per_bearer`, `flat_limit_*` and `pct_limit_*` would let other documents cite one source.
- The header review line (8) names concerns by number for rules that have since moved; once the items above are fixed, restate them.

### Senior Verdict [reviewer, in place of creative-director]
The design delivers its Player Fantasy. "These are my four, and I know each of them by heart" is served by a fixed party of four with a name, a face and a calling; a fall that is announced and shown by shape and never a loss; a sheet that lists every cause of every number (rule 17); and a price for getting up that Hero actions now pays (3.0 s). The three lived-in feelings the document promises (read the party from four faces, point at where a number came from, down is a problem and not a punishment) each have a rule behind them, not only text. Pillar 3 is held by natural values rising only through a call from what is found or taught; Pillar 2's risk (a heal of 1 raises) is named and half answered. The rules are tight and the arithmetic is exact.

What stops it from being handed over is not the design but its seams. This document was written first and its neighbours were written against it; six places now disagree or are silent where a neighbour needs an answer (catalogue keying, the answer of "change health", a negative mana cost, the meaning of Aim, stale dependency claims, and the undefined "reported"). Each is a paragraph, not a redesign. One further caution: the document was reviewed once before only by its own author ("no separate reviewer has read this document"), so this is the first independent read.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). Fourteen systems depend on it (13 in the index plus 12), six formulas, a stat catalogue and event system that every other system builds on, and an unresolved architecture decision (Open Questions row 1: whether the engine can announce changes in-frame and defer listener calls). At least two decisions will need an architecture decision record: the record, announcement and listener-queue design, and whether creature bearers live in this catalogue or in 13's data.

### Other documents
- `design/registry/entities.yaml`: `pool_limit_cap` note should read "The highest value a hero's max_health or max_mana may take" (creature health runs to `creature_health_max`, 20,000). Optionally add entries for `hurt_pct`, `grave_pct`, `hero_name_max`, `start_attr_total`.
- `design/gdd/hits-damage-and-defence.md`: none required if item 2 is fixed in this document. If the authors prefer to leave "change health" as is, change the "Take harm" row (line 167) to derive "went down" from Standing before and after.
- `design/gdd/creature-roster-and-threat-reading.md`: none, once item 1 is fixed here (its rule 3 already adds creature `max_health`).
- `design/gdd/systems-index.md`: none new; the pending mapping-pass entries for 2, 12, 23, 27, 31 already stand (lines 668, 689, 703).

### Not checked
- Engine feasibility of the announce, defer and end-of-frame behaviour (Open Questions row 1): no engine-reference page covers it, so it was not checked; it is correctly marked NOT SOURCEABLE in the document and must go to an architecture decision record.
- The art bible sections cited in Visual/Audio were not read (only the file's existence was checked).
- The Hits, Conditions, HUD, Combat presentation, Creature roster and Hero actions documents were read only at the rules this document cites and the sections found by search; they were not reviewed.

### Verdict: NEEDS REVISION
