# Review log: Hits, Damage and Defence (system 9)

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 2 | Recommended: 11
Summary: The document is complete (8/8 sections), its arithmetic checks out at every worked example, boundary value and acceptance-criterion number I re-derived, and it matches the registry and the written documents it depends on. Two things stop implementation: the catalogue cannot hold the six stats "once for heroes and once for creatures" as Heroes and party's rule 12 is written (and Heroes says creature data stays in 13), and AC-47 cannot be passed or failed because no reference machine exists. The rest is stale cross-references, a test-design gap in the two criteria that carry the owner's rule 14 ruling, and a few unspecified corners (a direct strike on the party, the merge of a fall and a return).
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design, rule 24 (l.533-535) with Open Questions (l.1948): the six stats are entered "once for heroes and once for creatures under the same name", but Heroes and party's rule 12 gives each catalogue entry one "kind of bearer" and says "Creature data stays in 13"; the question is left Open and no document decides it.
- [BLOCKING] Acceptance Criteria, AC-47 (l.1893-1897): the 0.5 ms budget is "NOT ASSESSED until the technical director names" a reference machine; no one can pass or fail it, and a story that cites it cannot close.
- [RECOMMENDED] Dependencies (l.1294-1295), Cross-References (l.1592-1595), Open Questions: "None is written yet" and "(not yet written)" for 12, 13 and others, but 8, 10, 12, 13, 30 and 31 are written; 31 is not in the tables.
- [RECOMMENDED] Core Rules, rules 2 and 20 (l.167, 442-447): "take harm" must answer "whether the receiver went down", but Heroes and party's "change health" answers only the amount applied.
- [RECOMMENDED] Core Rules, rules 5 and 10 (l.204, 277-279): a direct strike on the party (the trap the rule names) has no stated rule for which hero takes it; "falls on" is defined only for a strike that touches the body.
- [RECOMMENDED] Acceptance Criteria, AC-18 and AC-20 (l.1713-1726): the default stand-in strike has no harm, and 3,000 to 8,000 landed blows with any harm put the heroes Down, which changes who can be chosen; the criteria that prove the owner's ruling cannot be run as written.
- [RECOMMENDED] Acceptance Criteria, AC-11 (l.1678-1682): "resolves 0.5 s later" is not what the geometry gives (contact at 9.55 m, 0.4775 s) and the tolerance is one step.
- [RECOMMENDED] Acceptance Criteria, "What the QA lens found" (l.1901-1904): the claim that every rule has a criterion is untrue for rule 3 (own striker, `folk`, world strikes), rule 21 (went down is not staggered), rule 22 (dead zone).
- [RECOMMENDED] Core Rules, rule 23, Formula 8, Edge Cases (l.516, 1007-1009, 1243-1246): the merge of a landing and a return is described three ways, and only the return-second order is specified, including the "never below 1" clamp.
- [RECOMMENDED] Core Rules, rule 23 (l.504-509): the causes of a return are not named as Party movement and camera announces them, so "came to rest where it cannot stand" and "stuck" cannot be matched to a cause value.
- [RECOMMENDED] Player Fantasy (l.95, 105-108) with Summary (l.15-16): "Every blow has a reason" is delivered for whether a blow lands and how hard, not for which hero; the document's own concern (1) stands, and "each as likely as the next" ignores cover and `all`.
- [RECOMMENDED] Edge Cases (l.1264-1269) with Open Questions (l.1934): walking out of every blow, the Pillar 2 gate, is open with no numeric trigger for building a held reach.
- [RECOMMENDED] Registry: formulas 2, 9 and 10 and the knobs `ward_min`, `fall_merge_time`, `bearing_dead_zone`, `turned_share`, `account_keep` are not in `design/registry/entities.yaml`.
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 4374a2cec94eda9fcb3b325e88ceba2f0dd08175
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 53643fa7b230810f8cb4b1a777fca1418412af43
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md bbd94acc0640cd6dce0d77e79a10e7be7576aef4
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/hero-actions.md 2c0bc206ae3e9548ba2b934391e7fc683f3988e4
Reviewed-Content-Hash: design/gdd/conditions.md 56e116782a612e2308b8d0b31a28b8959a96f423
Reviewed-Content-Hash: design/gdd/creature-behaviour.md c8c4f9982667edb49dc7a30166b42f982f3caadc
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 7e6e3b2c50867a75c227a8aba62ac4ed766373ca
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 3b6ac8947f3f3e8c9ac9e6e0ff6cac06fdb8d805

### Full report

## Design Review: Hits, Damage and Defence
Specialists consulted: none (lean mode, one independent reviewer). The three standing checks were applied by the reviewer: game design (does the design deliver the Player Fantasy), systems (boundary values in every formula), QA (each acceptance criterion testable).
Re-review: No — first review (no earlier log existed).

Reading coverage: the whole target was read in ranges, lines 1 to 1952, every section and table. Related documents were read by section: Heroes and party (rules 1 to 22, formulas 1, 2 and 6), Party movement and camera (rules 1, 9 to 11, 14, 15, 17, 18 and the falling and safe-ground edge cases), Game flow (rules 4 to 7), Creature behaviour (rules 21, 31 to 37), Creature roster and threat reading (rules 3 to 8, 11 to 14, l.878), Hero actions and Conditions and Combat presentation (rule headings and the lines that cite this document), the systems index, the registry (the entries this document owns or is cited by), the concept (Core Loop and pillars 2 and 4). Not read in full: Hero actions, Conditions, Combat presentation, Sound playback and mix; only the lines that name this document were checked against it.

### Completeness: 8/8 sections present, 8 required at workflow `full`
Overview, Player Fantasy, Detailed Design (accepted as Detailed Rules), Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. `gdd-structure-check.sh` lists all eight as PRESENT and no ABSENT or PLACEHOLDER. Each was spot-read and holds real content. Visual/Audio, Game Feel, UI Requirements, Cross-References and Open Questions are also present.

### Dependency Graph
- ✓ heroes-and-party.md (7), exists
- ✓ party-movement-and-camera.md (2), exists
- ✓ game-flow.md (6), exists
- ✓ hero-actions.md (8), exists
- ✓ conditions.md (10), exists
- ✓ creature-behaviour.md (12), exists. The target calls it "not yet written" (l.1592)
- ✓ creature-roster-and-threat-reading.md (13), exists. The target calls it "not yet written" (l.1593)
- ✓ combat-presentation-and-feedback.md (31), exists
- ✓ hud.md (30), exists
- ✗ Spells and schools (11), Items, equipment and inventory (22), World structure and area loading (3), Rest shrines, defeat and return (15), Hero menus (32): NOT FOUND, all "Not Started" in the systems index. The target says so for 11 and 22 and calls 3, 15 and 32 soft or absent. No broken link.
Bidirectional: Heroes and party (l.840), Party movement and camera (l.875), Game flow (l.660), Conditions (l.1050), Creature roster (l.1051 and 1304) and the systems index (row 9; l.410) all name this system. The index row 9 lists 7, 2 and 6, matching the target.

### Registry Values
Searched the target for every registry entry this document owns or is cited by that carries a value (`glance_line`, `telling_line`, `glance_mult`, `telling_mult`, `lean_limit`, `lean_per_edge`, `fortune_lean`, `might_per_edge`, `armour_leak`, `ward_max`, `harm_cap`, `hero_footing`, `stagger_rest`, `safe_fall`, `fall_pct_start`, `fall_double_m`, `fall_pct_max`, `return_pct`, `max_shots`, `max_targets_limit`, and the formulas `reach_touches`, `lean`, `quality`, `harm`, `staggered`, `fall_harm`, `return_harm`) and for the values owned elsewhere (`body_radius` 0.4, `body_height` 1.8, `push_speed_max` 8, `pool_limit_cap` 999, the four first-party health limits, `attr_baseline` 10 and `attr_step` 4 through the edge examples). I did not grep all 332 entry names against the document; I searched the ones above. Result: no conflict. Every value in Rules, Formulas, Tuning Knobs and Acceptance Criteria equals the registry, and each registered expression equals the formula text. I re-derived the first party's stats from Heroes and party's spread and formula 2 (Aldith 108 health, `might` 2, `slip` -4, footing 45; Corm 92, 4, 0, 30; Wenna 63, `keenness` 4, `slip` 4, 20; Tobin 36, -2, 0, 15, Fortune edge 1) and all match l.1058-1063 and AC-37. Not registered (see Recommended 11): formulas 2, 9 and 10; knobs `ward_min`, `fall_merge_time`, `bearing_dead_zone`, `turned_share`, `account_keep`. The deprecated entries `from_front`, `front_half_angle` and `fall_pct_per_m` are marked deprecated and are not used in the target.

### Required Before Implementation

1. **Detailed Design, rule 24 (l.533-535) and Open Questions (l.1948): the six stats cannot be entered the way the document says.** The words: "Six stats are added to Heroes and party's catalogue at start-up (its rule 12), each once for heroes and once for creatures", and the open question "Heroes and party's catalogue gives each stat one kind of bearer ... Can the catalogue hold that?" Heroes and party's rule 12 (l.278-281) gives each entry one field, "the kind of bearer it belongs to (hero, party or creature)", and l.297-299 says "Creature data stays in 13", while its own open question (l.1318) asks whether 13 or Heroes holds creature bearers. Creature roster rule 3 says a creature bears these stats "in Heroes and party's catalogue". Three documents answer differently, and a programmer building the catalogue must pick one: two entries with one name (a duplicate), one entry with a list of bearer kinds, or a second catalogue in 13. Fix: decide it in this document and amend the other two. Suggested decision: one entry per stat with a set of bearer kinds. Rule 24 says "each stat is one catalogue entry whose bearer kinds are `hero` and `creature`; the base comes from formula 10 for a hero and from 13's data for a creature". Close the Open Questions row. **Other documents:** `design/gdd/heroes-and-party.md` rule 12, change "the kind of bearer it belongs to (hero, party or creature)" to "the kinds of bearer it belongs to (one or more of hero, party, creature)", and resolve its open question at l.1318 the same way; `design/gdd/creature-roster-and-threat-reading.md` rule 3 needs no change if the suggested decision is taken.

2. **Acceptance Criteria, AC-47 (l.1893-1897): a criterion nobody can pass or fail.** The words: "this system uses no more than 0.5 ms. No reference machine has been named, so this criterion is NOT ASSESSED until the technical director names one." It is also an Open Questions row (l.1952). A story cannot close against a criterion that cannot be judged. Fix: rewrite it now so it can be run, for example "on the development machine in the Godot profiler, with 16 receivers, 32 instant strikes issued in one frame and 64 shots in flight, this system's script time is at most 5% of the 16.6 ms frame budget at 60 fps (0.83 ms) in each of 100 consecutive frames, and the machine and the measured maximum are recorded in `production/qa/evidence/`", and keep the 0.5 ms target as a Recommended figure to hold once a reference machine is named. Delete "NOT ASSESSED" from the criterion.

### Recommended Revisions

1. **Dependencies (l.1294-1295), Cross-References (l.1592-1595), Open Questions.** "None is written yet, so none can be checked in return" sits above rows that cite 8's and 10's documents, and Cross-References calls 12 and 13 "not yet written" though both exist and Open Questions (l.1933, 1940) quotes them. 30 HUD (hud.md) and 31 Combat presentation and feedback are written; 31 is cited by rule number in Visual/Audio and Game Feel but has no row in Dependencies or Cross-References. Fix: replace the sentence with a line saying which dependents are written and which hold a return line to this document (all of 8, 10, 12, 13 and 31 do), and add rows with file paths for 12 (rules 31 to 37), 13 (rules 3 to 8) and 31 (rules 23, 24, 29, 48, 52).

2. **Core Rules, rules 2 and 20 (l.167, 442-447): "went down".** "Take harm ... answers with the amount really taken and whether the receiver went down. For a hero this is Heroes and party's 'change health'". Heroes and party's call answers only the amount applied (rule 8, formula 6); a hero going Down is announced afterwards (rule 19, "Hero down"). Rule 21 needs "went down" at step 7. Fix: say that for a hero "went down" is read from the hero's health after the call (0 means Down, Heroes and party rule 9), not from the answer.

3. **Core Rules, rules 5 and 10 (l.204, 277-279).** Rule 10 names "a trap that has already judged for itself that the party stepped on it" as a direct strike, and rule 14 is about a blow that "touches the party's body". A direct strike names receivers; the party is one body of four receivers. Which hero takes a trap's blow, or all of them, is unstated, and "Falls on" is defined only for the touch case. Fix: add to rule 10 "A direct strike that names the party falls as rule 14 says, by its 'falls on'; a direct strike that names a hero harms that hero alone."

4. **Acceptance Criteria, AC-18 and AC-20 (l.1713-1726).** These prove the owner's ruling on rule 14, but the stand-in strike in the preamble has no harm, and 4,000 blows of any harm above 0 put every first-party hero Down within a few blows. Down heroes are never chosen (rule 14), so the 22% to 28% claim fails by construction. Fix: state "harm 0 to 0, so nobody is ever put Down" in both criteria (rule 17 allows a strike whose high harm is 0 to land), or say each hero is restored between blows.

5. **Acceptance Criteria, AC-11 (l.1678-1682).** "resolves on the creature 0.5 s later". The creature is 10 m ahead with radius 0.35, the shot has radius 0.1 and starts from an unstated point. With the start at the party's middle contact is at 10 − 0.35 − 0.1 = 9.55 m, 0.4775 s, 22 ms away from 0.5 s, more than one step at 60 fps. Fix: name the start point and give the expected contact time from the geometry, or give the shot radius 0 and a start 0.35 m from the creature's edge.

6. **Acceptance Criteria, QA note (l.1901-1904).** "Every rule from 1 to 29 ... has a criterion, except these" is not true. No criterion covers: rule 3's `folk` and world sides and "no strike harms its own striker"; rule 21's "A receiver that went down from the blow is not staggered" (formula 6's `went_down`); rule 22's `bearing_dead_zone`; rule 16's immune-and-open case (Edge l.1188); rule 18's "a blow of such a kind still lands and is reported". Fix: add one criterion each (a burst centred 0.1 m from a receiver's middle does not push; a blow that puts a creature down with jolt 100 does not stagger it) and correct the note.

7. **Core Rules, rule 23, Formula 8, Edge Cases (l.516, 1007-1009, 1243-1246).** Rule 23 says "only the larger cost is charged"; Formula 8 and the Edge Cases say the first cost is charged when it happens and the second charges `max(0, second − first)`. These agree in total, but only for a landing then a return. For a return then a landing within `fall_merge_time`, the second charge is a fall that can put a hero Down, and the "never below 1 health" in l.1246 would then contradict rule 23's "puts every Standing hero Down". Fix: state one rule for both orders, and say which clamp applies to a fall that comes second. Add an AC for a return then a landing.

8. **Core Rules, rule 23 (l.504-509).** The causes in Party movement and camera's rule 17 and edge cases are "fell out of the area", "deep water" and being held inside something solid; this document says "came to rest where it cannot stand" and "stuck inside something solid". Fix: list the cause values exactly as Party movement and camera announces them and say which cost 15% and which cost nothing (deep water is in the costing group by the rule 23 text; say so).

9. **Player Fantasy (l.95, 105-108) with Summary (l.15-16) and Overview (l.37).** "Every blow has a reason, and I can say what it was." Whether a blow lands and how hard are fully explained by position, tells and the account; which hero takes it is chance alone (rules 14 and 25), and the document's own concern (1) at l.8 and l.1931 still stands. The fantasy paragraph at l.105-108 handles it ("the player knows at once what they did wrong: they were in reach"), which delivers the reason a blow landed but not why it fell on the Scrivener. Fix: narrow the headline to "Every blow that lands on us has a reason I can name: where we stood, and when" or add the covering hero's steering as the answer to "why her". Summary line 15-16 and Overview line 37 say "each as likely as the next" without the cover exception of rule 14, and `all` blows fall on every hero; add "unless a hero is covering" to both.

10. **Edge Cases and Open Questions on walking out of every blow (l.1264-1269, 1934).** This is the document's own concern (2) and the Pillar 2 gate. The rules here give no counter: a blow is one moment, no hold, no roll to hit, free feet. Creature roster rule 11 makes what is too strong slower than the party. The remaining answer is the combat-room playtest. It is correctly open, but it should have a numeric trigger, for example "if a tester defeats the first rank 4 creature without being hit, rule 6's held reach (Open Questions l.1935) is built". Without a trigger the question is never closed.

11. **Registry (design/registry/entities.yaml).** Add formulas `hero_chance` (formula 2), `burst_touches` (formula 9) and the stat-base formulas (formula 10), and constants `ward_min` (-100), `fall_merge_time` (1.0), `bearing_dead_zone` (0.2), `turned_share` (0.5), `account_keep` (32), each with `source: design/gdd/hits-damage-and-defence.md`. `hero_chance` outputs 0 to 1; `burst_touches` is yes or no like `reach_touches`. This is a change to the registry, not the target.

### Specialist Disagreements
None. No specialists ran.

### Nice-to-Have
- Formulas, formula 5 note (l.892-894): "Armour is at its most useful when it is more than three quarters of the blow: beyond that the leak takes over and more armour does nothing". It is the other way round: armour is useful until it reaches three quarters of the blow; beyond that the leak sets the floor and more armour does nothing. Reword.
- Formula 8 (l.992): formula 7 guards the ceiling against rounding noise with `round(…, 3)`; formula 8 does not. With a float `return_pct` computed as `max_health × (return_pct / 100)`, 20 × 0.15 can come out as 3.0000000000000004 and ceil to 4. Apply the same guard, or say the product is taken before the division.
- Edge Cases (l.1121): "Every 'no more than' in rules 7, 9 and 14 includes the limit". Rule 14 has none; replace 14 with 13 or 23.
- Edge Cases (l.1136-1139): "the one whose identity sorts first". Name the identity (creature id, slot) so two programmers sort the same way.
- AC-43 (l.1874-1877): identical hit lists at 30, 60 and 144 steps a second need "scripted movement" defined as positions by time, not by step; say so.
- AC-45 (l.1882-1884): "Data" is not one of the proof kinds named in the preamble (Logic, Integration, Visual). Add it to the preamble or call it Logic.
- Edge Cases (l.1237-1238): the sentence on "the doubling could not be worked out" is satisfied by the 0 to 200 m range already stated in formula 7; the clamp before multiplication is harmless but the case cannot occur.

### Systems check, boundary values
Worked every formula at its lowest, highest and zero inputs; no output goes degenerate inside the stated ranges.
- F1: `flat_distance` 0 is handled (`off_angle` 0, gap negative); `asin` argument held at 1; `half_angle` 180 reaches all round. AC-05's edges (45.61° and 2.15 m) check.
- F2: `standing` 0 is excluded; `covering` over `standing` cannot occur (only Standing heroes cover).
- F3: the sum spans -290 to 290 and is held at ±40; Fortune edge difference 25 gives 50, inside the sum.
- F4: percentages sum to 100 − (`telling_line` − `glance_line`) while neither clamp bites; with `glance_line` 40, `telling_line` 80 and lean ±40 they stay inside 0 to 100. The table's last column and "a factor of 1.75" re-derive (0.70 to 1.225).
- F5: lowest 1, highest 999, both re-derived; armour 200 and ward 90 give 0.0125 and hold to 1. Examples A to D re-derive.
- F6: `jolt_now` 0 to 150; a footing of 150 can be met by a telling jolt 100, 151 cannot (AC-31).
- F7: table values re-derived for all four heroes at 5.5, 8, 10.5, 13 and 15.5 m; 3.1 m gives 6, 5, 4, 2 (AC-34); the whole limit is reached at 13.805 m, and the ceiling makes it exact for every limit up to 999 from 13.8 m. A hero with limit 1 pays 1 for any fall past 3 m, which is acceptable.
- F8: `health` 1 gives 0; AC-35 values re-derive (43 and 1).
- F9: `flat_part` clamps at 0 inside the body; `up_part` 0 inside the height band. Example re-derives.
- F10: ranges -6 to 44 and -12 to 88 re-derive from edge -3 to 22.
Loops: "Fewer standing, more harm each" runs away by design and is bounded by Creature roster rule 13 (a blow on `all` is at most half the heaviest blow).

### Game design check, Player Fantasy
The moment in the fantasy (step out of the club, step in while the brute is open, a telling blow) is delivered by rules 12, 16 and 21 and by Creature behaviour's rule 33 and rule 32 (the open part of a recovery), and Player Fantasy's "because the brute was open" now holds every time. The second half (the blow that lands on the party, and the player knows what they did) is delivered for position and timing and not for which hero, which is the Recommended 9 item. Pillar 4 ("a price if mistimed") is delivered by the stagger (rule 21) and the whiff cost in 8 and 12. Pillar 2 ("must read as too strong before it is fought") is carried by 13, as the target says; the yardstick table binds nobody, as the target admits, and 13 has since answered it. No contradiction with an owner's ruling was found; the owner's three rulings of 2026-12-12 and the instruction of 2026-12-08 were not reviewed.

### QA check, acceptance criteria
47 criteria. Each of AC-01 to AC-45 names a given, a trigger and a measurable result, and every number I recomputed (AC-01, 05, 10, 16, 19, 22, 23, 25, 26, 31, 34, 35, 36, 37, 41) is right. Not independently testable as written: AC-47 (blocking), AC-18 and AC-20 (harm unspecified), AC-11 (timing). AC-46 needs one tester to sort ten pictures without an error; it is passable and failable, but a single tester makes it fragile; use two. The Feel Acceptance Criteria are playtest questions, labelled as such, and are not counted.

### Senior Verdict [reviewer, lean mode; no creative-director agent ran]
A careful, complete and unusually self-checked document. Its arithmetic, registry entries and cross-references to the written documents are right. It records its own open concerns honestly, including the ones this review would have raised (which hero is hit; walking out of every blow). What stops it is two items that a programmer cannot resolve alone: where the six stats live in the catalogue, and a performance criterion with no machine to run on. Both are small to fix. The Recommended items are cleanup of stale text and test-design gaps; none changes a rule.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). 10 formulas, 29 rules, 9 hard dependencies, one start-up catalogue change that touches Heroes and party, a swept-path physics test that may need an architecture decision record (Open Questions l.1949), and a registry addition.

### Verdict: NEEDS REVISION
