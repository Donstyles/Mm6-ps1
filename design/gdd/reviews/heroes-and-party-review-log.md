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

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 1 | Recommended: 9
Summary: A second independent read of the revised document (1,419 lines, read in full). All six blocking items of the first review are answered in the text and in the criteria, and the arithmetic, registry values and cross-citations still hold. One new blocking problem remains at the seam with creatures: rule 12 says the bearers are "the four heroes and the party itself" while rule 13, the catalogue key (ruling R8), AC-14 and AC-27 put creature bearers into this system, and nothing says how a creature bearer is created or dropped. The rest are wording and set-up gaps in criteria.
Prior verdict resolved: Yes (6 of 6 blocking items answered)
Findings:
- [BLOCKING] Core Rules, rule 12 (lines 320-325) against rule 13 (332), AC-14 (1276-1278), AC-27 (1366-1375), Open Questions (1415): creature bearers are used and never defined (no call to make or drop one, no stat bases, no announcements), and the same document says its bearers are only heroes and the party.
- [RECOMMENDED] AC-07 (1229-1230): the -500 and +900 steps give 1 and 999 only at Grit 99 and only if the -500 is gone; setup not stated.
- [RECOMMENDED] AC-24 (1344-1350): "half health" is not a number; the announcements for slots 1 and 2 are listed incompletely.
- [RECOMMENDED] Rules 5 and 21, States table (456-458): "raise natural", "restore hero" and "restore party" while Building have no stated outcome.
- [RECOMMENDED] Rule 13 and formula 1 (335, 542-548): whether percent and flat values are whole is not said; the half-step guarantee holds for step 0.01 only, not for the percent product.
- [RECOMMENDED] Rule 16 (370-372): "several changes as one" names no call, nesting or unclosed-group outcome; AC-18 depends on it.
- [RECOMMENDED] Rule 10 and AC-12 (282-290, 1259-1264): "frame" is not tied to a loop; the check must also run when the world is stopped.
- [RECOMMENDED] AC-21 (1327-1329): the looping listener must change health by a nonzero applied amount each time or the guard is never reached.
- [RECOMMENDED] Tuning Knobs (948-949): `attr_natural_max` safe 30-70 and `attr_final_max` safe 60-99 overlap into "must not exceed"; no outcome stated.
- [RECOMMENDED] Header (lines 8, 19) and Open Questions (1404): stale concern text (Aim "presupposes rolls"; "Key deps: None"; "nothing here stops a raised hero from acting at once").
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 17d6434168d52c3ba0e196c30b243841207d1839
Reviewed-Content-Hash: design/gdd/conditions.md 81914657edae74751691c37d4d9009037cfb8003
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 269e4611c4ed114d575d49c53c67a28a7cbfecc1
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 36e87ceb8b859c5934467609c48ef4575775a991
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/gdd/game-flow.md c5c7db758295ca2ff67d99b7bfe5b9fcfc358094
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b6c24fa3cc5ee35b201f97f5f3804cefffd421e1
Reviewed-Content-Hash: design/gdd/interface-foundation.md 141a153d4eaa469ee54d2fb912099dd1da7d1fda
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 3f8530d7af7f5d4a09c8df5d0d02aa59235ae910
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 2ec50f9eb1d03ddb7649670a55eaa0037f4e9c25

### Full report (second review)

## Design Review: Heroes and Party
Specialists consulted: none (lean, one independent reviewer; the game-design, systems and QA checks were applied by the reviewer)
Re-review: Yes — prior verdict was NEEDS REVISION on 2026-12-12 (first review, 6 blocking, 9 recommended)

The target is 1,419 lines (94,814 bytes). It was read in full by line ranges 1-1419: every section and every table. Nothing was left unread. The freshness check was not needed: the target's hash differs from the first review's (53643fa7... then, e7827fdc... now). Related documents were read by section only, as cited below; the registry was grepped.

Owner decisions treated as fixed and not reviewed: the calling fixed at party creation, "I told you it's like might and magic 6" (2026-12-08); "I want a different set" of attributes (the agent's reading of it was reviewed in the first review and is open in Open Questions); "Knocked down, can be brought back" (2026-12-08); "Dumb System." on slot-based blows (2026-12-12). Rulings R8, R15, R16, R36, R37, R40 and R44 bear on this document and it follows them (see below).

### Completeness: 8/8 sections present (8 required at `full`)
Overview, Player Fantasy, Detailed Design (accepted as Detailed Rules), Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria; all carry real content. The extra sections (Visual/Audio, Game Feel, UI Requirements, Cross-References, Open Questions) are present.

### Dependency Graph
- ✓ 1 input-and-bindings.md, 2 party-movement-and-camera.md, 6 game-flow.md (rule 11b found), 8 hero-actions.md (rules 12, 16, 22, 24a, 27, formula 7 found), 9 hits-damage-and-defence.md (rules 12, 14, 24 and the "Take harm" row, line 172, found), 10 conditions.md, 12 creature-behaviour.md, 13 creature-roster-and-threat-reading.md, 29 interface-foundation.md, 30 hud.md (rules 10, 11, 12, 14, 15, 18, 19 found), 31 combat-presentation-and-feedback.md, 36 sound-playback-and-mix.md, design/art/art-bible.md — all exist. Each of the written ones names this document in its own Dependencies (grep counts 3 to 59). The systems index lists 7 among the dependencies of rows 1, 2, 6, 8, 9, 10, 12, 13, 30, 31 and 36, and row 7 lists 29, so the document's statement at 902-905 is true.
- ✗ not yet written, correctly marked so: 11 Spells and schools, 15 Rest shrines, defeat and return, 18 Skills and masters, 19 Party creation, 22 Items, equipment and inventory, 23 Placed rewards and loot, 24 Attrition and supplies, 25 Trade and services, 27 Save and load, 32 Hero menus. Not findings.

### Registry Values
Searched `design/registry/entities.yaml` for `source: design/gdd/heroes-and-party.md`: 16 owned entries (six callings, `stat_final`, `attribute_edge`, `max_health_base`, `max_mana_base`, `party_size`, `attr_baseline`, `attr_step`, `attr_natural_max`, `attr_final_max`, `pool_limit_cap`). Whole-document search for the six calling names, the attribute and pool knobs, `party_size`, `walk_speed`, `rise_time`, `max_health` and `max_mana`: 92 lines printed, each checked. No conflicts. Callings: health 44/36/30/28/24/18, per Grit 4/4/3/3/3/2, casting none/none/none/Wits/Spirit/Wits, mana 0/0/0/6/10/12, per point 0/0/0/1/2/3 match the registry. Ranges [20, 440], [0, 309], [-3, 22] and the expression of formula 1 match. `pool_limit_cap` note now says "a hero's max_health or max_mana" (first review's registry ask applied). `party_walk_speed` 5.0, 1.5, 9.0, step 0.01 and `rise_time` 3.0 are as owned by 2 and 8. Not in the registry and cited elsewhere: `hurt_pct`, `grave_pct`, `hero_name_max`, `start_attr_total` (advisory, below).

### Required Before Implementation

1. **Creature bearers are used in this document and never defined; rule 12 says they are not there.** Where: Core Rules, rule 12 (lines 320-325) against rule 13 (line 332, "Bearer | Which hero, the party, or which creature"), rule 12's own key by "kind of bearer ... creatures" (303-307), AC-14 (1276-1278, a stat `t` added for creatures), AC-27 (1366-1375, "32 test creature bearers with 8 each") and Open Questions (1415). Wrong, quoting: line 320 "While a party exists its bearers are the four heroes and the party itself"; line 325 "Creature data stays in 13"; Open Questions 1415 "Does 13 keep creature stats itself and borrow the combining rule, or does this system hold creature bearers too? Rule 12 says the first." Yet ruling R8 and AC-14 make the catalogue hold creature stats, and Creature roster (line 676, 1101) says "The stat catalogue and its combining rule hold every creature stat" and cites this document as saying so. Each document cites the other for the answer. There is no call to make a creature bearer, to give it its stat bases (a creature's `max_health` has no formula here), to drop it ("Removing a bearer drops everything on it", line 802, names no call), no statement of what is announced for a creature ("Stat changed" carries "Bearer", 396, but "Hero down" and bands are hero-only), no limit on how many creature bearers exist, and a creature modifier's "Source" and `max_modifiers_per_bearer` are said to hold but the bearer's identity is not defined. Conditions (rules 1 to 3 of conditions.md) and Creature behaviour (rule 21) put modifiers on creatures. Two programmers will build different handshakes with 13. Fix: decide it in this document and state it. Suggested text for rule 12: the catalogue and rules 13 to 17 serve three kinds of bearer, hero, party and creature; add two calls, "add creature bearer" (an identity given by 13, with the base of each creature stat as a number 13 supplies, and tier 2) and "remove bearer" (drops its modifiers, announces nothing), both usable in Live only; "stat changed" is announced for a creature bearer with its identity; "band changed", "hero down" and the pool calls are for heroes only; the 128-modifier limit applies to each creature. Replace line 320 and Open Questions 1415 with that, and let AC-27 and AC-14 stand. If the owner prefers 13 to keep creature stats and only borrow the rule, then drop the creature kind from rule 12 and AC-14 and revise ruling R8. Other document: `design/gdd/creature-roster-and-threat-reading.md`, rule 3 and its Open Questions row (1814), to name the same two calls (or, in the second choice, to say it holds its own bases).

### First review's blocking items

| # | Item (first review) | Status |
|---|---------------------|--------|
| 1 | Catalogue keyed by name only refuses the creature and hero pairs (rule 12, Edge Cases, AC-14) | ANSWERED. Rule 12 (303-307) keys by name and kind of bearer; Edge Cases (859-861) say "for the same kind of bearer"; AC-14 (1271-1279) adds both a refused duplicate and an accepted hero/creature pair. Follows ruling R8. The creature side is still not fully defined: new item 1 above. |
| 2 | "Change health" does not answer whether the hero went Down | ANSWERED. Rule 8 (249-250), formula 6 (743-744, 752), AC-09 (1241-1242) and AC-11 (1251-1255); Hits line 172 reads it. Follows R8. |
| 3 | "Spend mana" with a negative or non-whole cost has no outcome | ANSWERED. Rule 8 (251-253), Edge Cases (776-777), AC-10 (1248-1249). |
| 4 | Aim defined as "how reliably" against Hits rule 12 "no roll to hit" | ANSWERED. Rule 4 (201) now reads "how cleanly ... leans ... (9's `keenness`) ... there is no roll to hit"; Fortune row (206) matches Hits. Stale wording left in the header (line 8): recommended 9. |
| 5 | Dependencies and Interactions claim no dependent is written; "thirteen"; asterisks | ANSWERED. Interactions (521-529) and Dependencies (902-905, 933-937) now state the written set, the table has rows for 12, 31 and 36, asterisks only on 23 and 27, and the counts match the index (checked above). Follows R15. |
| 6 | "Reported" is never defined | ANSWERED. Defined in the words list (128-131) and in the Acceptance Criteria preamble (1187-1189: "exactly one new report names the reason and the value"). |

All 6 of 6 are answered. Of the first review's recommended items: 1 (a heal of 1 raises) accepted on the record (869-873, 1418 i); 2 order of attribute raised (406-409, AC-05, AC-18) fixed; 3 calls while Building (256-258) fixed for pools, not for raise natural and restore (recommended 3 below); 4 AC gaps mostly closed (AC-24 fourth hero, AC-28 to AC-30), a stack-key tie is still only in AC-17 and the Live to No party path in AC-28; 5 AC-26 and AC-27 fixed (HUD rules named; split per R14); 6 Feel threshold fixed (1107-1108); 7 plate numbers fixed (665-666, 955); 8 rounding fixed for step 0.01 only (recommended 4); 9 "three seconds" fixed (68).

### Recommended Revisions

1. **[qa-lead] AC-07 (1229-1230) cannot be set up one way.** "WHEN a flat -500 is put on `max_health`, THEN the limit is 1; WHEN a flat +900, THEN 999." At Grit 99 (limit 440) the results are 1 and 999. At Grit 1 (limit 48) +900 gives 948. If both modifiers are held together the second gives 840. Fix: state "Warden at final Grit 99; the -500 is removed before the +900 is added" (or "from a second source").
2. **[qa-lead] AC-24 (1344-1350).** "slot 2 at half health" is 46 of 92 (Hurt; 47 would be Whole, giving no band change). Say "46 of 92". It lists only "hero raised", "band changed" and "mana changed", but "health changed" is also announced for slots 1 and 2 under rule 19; say whether the criterion lists all announcements or only the named ones, and give the order for slot 1 (health changed, band changed, hero raised).
3. **[systems] Calls with no stated outcome while Building.** "Raise natural" (rule 5, 221-228; 19 is a named caller during creation), "restore hero" and "restore party" (rule 21) while the party is Building. The No party row says every call but "begin building" is refused (456); the Building row (457) says nothing. Fix: one sentence in the States table; add one line to AC-28.
4. **[systems] Value domain of a modifier and the rounding guarantee.** Rule 13 (335) gives limits but not whether flat and percent values are whole numbers or may have decimals; formula 1 (546-548) fixes half-step rounding only for stats of step 0.01, but a percent product such as 35 * 1.30 is also a float. Fix: say percent values are whole numbers, flat values are held in the stat's step, and the product is worked out in integers (for example `(base + flat) * (100 + pct)` over 100 with a half-up divide), and add a half-step case from a percent product to AC-16.
5. **[systems] "A source may make several changes as one" (370-372) names no call.** AC-18 depends on it. Fix: name the call ("change group": begin, add changes, end), say groups do not nest or that they do, and what happens to a group left open when building ends or a source is dropped.
6. **[systems] "Frame" in rule 10 (282-290) and the AC.** The count is "at the end of any frame"; Game flow has a world clock that stops while the screen keeps drawing, and a draught is used with the world stopped (R37). Fix: say "frame" is a rendered frame of the game, so the check runs also when the world clock is stopped, at the point after every call made in that frame has finished (R40).
7. **[qa-lead] AC-21, second part (1327-1329).** "a listener that answers every 'health changed' with a further change" never reaches 64 if the further change applies 0 (nothing is then announced). Fix: "answers every 'health changed' by changing health by -1 and +1 in turn on a hero who has 50 health of 108".
8. **[systems] Knob ranges that can contradict (948-949).** `attr_natural_max` safe 30-70 and `attr_final_max` safe 60-99 allow 70 against 60, which the table says must not occur, with no outcome stated. Fix: "refused at load" as for `grave_pct`, or narrow `attr_natural_max` to 30-60.
9. **[game-designer] Stale statements at the top and in Open Questions.** Line 8 (CD review concerns 2 and 3 still say Aim and Fortune "presuppose rolls of chance" and that callings differ "only in health and mana"; both were answered by Hits and the spreads); line 19 "Key deps: None" against the soft dependency on 29 (884); Open Questions 1404 "nothing here stops a raised hero from acting at once" against `rise_time`. Add "answered 2026-12-12" to each, or reword.

### Specialist Disagreements
None: no specialists ran.

Boundary checks made (systems): formula 1 at pct_total -100 and -250 and below, flat -999 and 999 times 128 modifiers (127,872), base 0, half step (18.5 gives 19), clamps — stay inside `stat_min` to `stat_max`; worked example 19 and AC-16's 19 and 19 (37 at -50%) are right. Formula 2 at 1 (-3), 99 (22), 10, 13, 14, and the table cells for 2 to 5, 6 to 9, 50 to 53, 98 to 99; step 0 refused. Formula 3 at Grit 1 (Scrivener 20, Warden 48) and 99 (440); first-party healths 108, 92, 63, 36 and AC-07's 64 and 60 are right. Formula 4 at casting 1 and 99 for the three casters (7/105, 12/208, 15/309), Tobin 66, non-caster 0 and flat +10 then +50% giving 15. Formula 5 at limits 1, 2, 3, 4 and 108 (55, 54, 28, 27, 0): right in each case. Formula 6 at full pool, zero pool, limit 0, overkill, over-heal and a Down hero harmed: right, and `went_down` is yes exactly once. All six spreads add to 84. No formula goes degenerate inside its stated ranges. The one rule near the edge (a limit that could take a Standing hero Down) is closed by `stat_min` 1.

### Nice-to-Have
- Add registry entries for `hurt_pct`, `grave_pct`, `hero_name_max`, `start_attr_total`, `max_modifiers_per_bearer`, `flat_limit_*`, `pct_limit_*` (still absent; asked in the first review).
- The safe ranges of `hurt_pct` (40-75) and `grave_pct` (10-40) share 40; the loader refuses equal values, but the table could say "grave_pct at most hurt_pct minus 5".
- The Status line (3) says "Designed" while the index says "In Review".
- Rule 12 (303-307) leaves the party kind ("once for the party") without an example; one line would do.

### Senior Verdict [reviewer, in place of creative-director]
The fantasy is delivered. "These are my four, and I know each of them by heart" has a rule behind each of its three lived-in moments: a glance at four plates (bands, shape, no number), a sheet where every number lists its causes (rule 17), and a fall that is announced, shown and answered with a draught and a 3.0 s recovery and never a loss (rules 9, 21, ruling R37). Pillar 3 holds because natural values rise only by a call from something found or taught; Pillar 4 now has Aim as the "how cleanly", never a roll that dilutes a timed blow; Pillar 2's risk (a heal of 1 raises) is named, priced by `rise_time` and recorded as accepted. The six blockers of the first review are closed with real rules and criteria, and the seams with 8, 9, 6, 1 and 36 now agree. What remains is one definition: this document is the combining rule for creatures as well, by ruling and by its own criteria, but it never says how a creature joins or leaves. That is a paragraph and two calls, not a redesign. The recommended items are criteria set-up and wording.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). Fourteen or more systems depend on it, six formulas, a catalogue and an announcement system on which everything builds, and two decisions that need an architecture record (the announce and defer design; where creature bearers live).

### Other documents
- `design/gdd/creature-roster-and-threat-reading.md`: rule 3 and Open Questions (line 1814) to name the calls this document adds for creature bearers (item 1), or, if the owner chooses the other way, to say 13 keeps its own bases. No other document needs a change from this review.
- `design/registry/entities.yaml`: optional entries for `hurt_pct`, `grave_pct`, `hero_name_max`, `start_attr_total` (nice-to-have).
- `design/gdd/systems-index.md`: none.

### Not checked
- Engine feasibility of announce, defer and end-of-frame behaviour (Open Questions 1403): no engine-reference page covers it; correctly marked NOT SOURCEABLE.
- The art bible sections cited in Visual/Audio were not read (existence only).
- Hits, Conditions, HUD, Combat presentation, Creature roster, Creature behaviour, Hero actions, Game flow, Input and bindings, Interface foundation and Sound were read only at the rules this document cites or by search; they were not reviewed.
- Rulings R1 to R7, R9 to R14, R17 to R35, R38 and R39, R41 to R43 do not touch this document and were not applied to it.

### Verdict: NEEDS REVISION

## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 2
Summary: This entry is a closing check: the diff since ace58a1 (three commits, 141 lines added, 49 removed) was read in full and every section it touches (header, Player Fantasy, rules 10, 12, 12a, 19, 20, 21, States, Interactions, Edge Cases, Dependencies, Tuning Knobs, Cross-References, Acceptance Criteria AC-07, AC-12, AC-21, AC-24, AC-27, AC-28, AC-31 to AC-33, Open Questions) was re-read as it now stands; untouched sections stand on the second review. The one blocking item (creature bearers undefined) is answered by rule 12a and AC-31 under R46 and R68, and R69 and R78 are carried. The structure check shows all 8 sections.
Prior verdict resolved: Yes (1 of 1 blocking; of the 9 recommended items 1, 2, 3, 6, 7, 8 and 9 are fixed, 4 and 5 are not)
Findings:
- [RECOMMENDED] Rule 12a and States, Building row: for a creature bearer "stat changed" is announced (12a), while the Building row says "Nothing is announced"; with R68 a creature may be changed while Building or with No party. Say whether the announcement is made in those states, and add it to AC-31's Building case.
- [RECOMMENDED] Rule 13 and formula 1 (second review's items 4 and 5, unchanged): the value domain of modifiers and the integer rounding of a percent product, and the call for "several changes as one" in rule 16, are still unnamed.
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 273a9e07d0072cfc8a2e124b32ff05ea5c563095
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/game-flow.md be08134437e9b06e7596ba3640bc523bdfabf06e
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 9473ef22f4011e5fbfce0fdc3d77b2c68948e567
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 736488658b6b566c3c99805b67be2d9a9ca9f385

Closing-check notes: R46 carried (rule 12a, rule 12, Interactions rows 12 and 13, Open Questions, AC-31). R68 carried (12a, States table, Edge Cases, AC-28, AC-31). R69 carried (rule 20, rule 21, States, Interactions row 6, Dependencies, Cross-References, AC-33; no remaining claim that Game flow calls "restore party"; Game flow has 0 uses of it as a call by this document's name beyond "never called"). R78 carried (second-caller note withdrawn in Open Questions). Registry: `attr_natural_max` 50 and `attr_final_max` 99 unchanged; AC-32 matches the knob rule. AC-07, AC-12, AC-21, AC-24 and AC-28 now state their set-up and can be passed or failed (AC-07 gives 1 and 999; AC-24 gives 46 of 92). Creature-behaviour and Creature roster name the two calls.

## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches (rules 12a, 13, 16, 20; the States Building row; formula 1; Visual/Audio style constraints and asset table; AC-16, AC-18, AC-31; Open Questions) was re-read as it now stands; untouched sections stand on the earlier reviews. Both recommended revisions of the closing check are applied, and R82 (part f) and R86 are carried. The structure check shows all 8 sections.
Prior verdict resolved: Yes (2 of 2 recommended revisions applied)
Findings:
- none
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 9b2c6dd1d629973bd322b89fa1c5b33785f2660a
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1
Reviewed-Content-Hash: design/gdd/hud.md 6f029dd62ff5d954e59ad03a94db05bc52ffc3fc

Confirming-check notes: the creature bearer's "stat changed" is now announced in every state (rule 12a, rule 20, States Building row, AC-31). Modifier values: flats in the stat's step, percents whole (rule 13); formula 1 works the product in whole numbers, with examples that check (1,890/100 = 18.9 gives 19; 500 x 130/100 = 650; 35 x 130/100 = 45.5 gives 46) and AC-16 tests them. R86: a list taken whole or refused whole, values worked out once and announced once; AC-18 tests the swap and the refused list (the refusal names the second change). R82(f): eleven pictures, 4 sets of 44, Grave by the battered picture marked as proposed and not yet seen by the owner; HUD rule 11a exists. No leftover "four pictures" or "fifth picture" wording. Rule 16's "stat that changed and changed back is not announced" agrees with rule 19's "nothing is announced when nothing changed".

## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change from 7981e1a to 2754054; the registry's two changes (`speed_floor` on `target_speed`, and the new `idle_gap` formula owned by the HUD) were read against it. The document uses none of `target_speed`, `speed_floor`, `idle_gap`, `idle_blink_gap` or `idle_glance_gap`, and `party_walk_speed` (1.5 to 9.0) is untouched, so nothing contradicts it; everything else stands on the earlier reviews.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 9b2c6dd1d629973bd322b89fa1c5b33785f2660a
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/gdd/hud.md 7563d4d9f605065d5eaf76dd3e3c7bad944b99d3

## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document from 2754054 to 7f95b04 (the Status line, now Approved, and rule 16's order of judging a list's changes) and the registry's diff were read, after the third cross-document check and ruling R91; no changed registry entry names this document, and rule 16 agrees with rule 13, AC-15 (128 limit) and AC-18. Everything else stands on the earlier reviews; the related documents stamped below record that today's cross-document check covered them, not that they were re-read whole.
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
Scope signal: XL
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change from 7f95b04 to f792e54; the registry diff was read against it, after the fourth cross-document check and rulings R92 to R95. R92's modifier of -25 (stack key `act_feet`, whole percent) on `party_walk_speed` is lawful under rules 13 to 15 and works in formula 1 (5.00 x 75 / 100 = 3.75; backwards 3.75 x 75 / 100 = 2.8125, held as 2.81), and R94's "percentages add" is rule 14 as written; no changed registry entry names this document. Everything else stands on the earlier reviews; the related documents stamped below record that the cross-document check covered them, not that they were re-read whole.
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

## Review — 2026-12-13 (stamp after ruling R97) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R97 carried into this document what the architecture records settled. In Heroes and party, the open question on the change in hand is closed with ADR-0006 Decision 7's words, and Edge Cases say a first party left with fewer than four heroes refuses its file and the game does not start. No value in the registry changed. The verdict of the previous entry stands.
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 020421c038809c12efcecf9299080dc2f6940aef
Reviewed-Content-Hash: design/gdd/interface-foundation.md ac9546f6624c7a5d7f7fac6e4b14057fb9998df3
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
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R99 carried into this document what the architecture review settled. In Heroes and party, rule 20, which lists what stops a build, gained a line saying a saved condition that cannot be put back does not stop it, pointing to Conditions rule 25 (point 14 b). No value in the registry changed. The verdict of the previous entry stands.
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 4cb061c6486ca02e097678cc79a1cb0d4e060600
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md b79f46e1671df304f7ddd62d4363d77530d955c7
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
