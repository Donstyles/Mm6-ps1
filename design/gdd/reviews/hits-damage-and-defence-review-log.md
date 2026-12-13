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

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 2 | Recommended: 4
Summary: Second, independent review of the revised document (2,105 lines, read whole in ranges). Both blocking items of the first review are answered: the catalogue question is closed by Heroes and party's rule 12 as amended (keyed by name and bearer kind, ruling R8) with rule 24 here worded to match, and AC-47 is split into a runnable count of work and an ADVISORY time budget (ruling R14). Every formula, worked example, table value and acceptance-criterion number I re-derived is right and matches the registry. Two new blocking items remain, both small: Edge Cases says Party movement and camera's rule 15 "keeps only the last" push, which that rule contradicts; and the charge for a return to safe ground has no stated reason word, while Combat presentation plays its hard landing on "a fall that costs health" and this document says a return has no sound of its own.
Prior verdict resolved: Yes (2 of 2 blocking items answered)
Findings:
- [BLOCKING] Edge Cases, "Stagger and push" (l.1284-1286): "That system's rule 15 keeps only the last" contradicts Party movement and camera's rule 15, "A new push replaces what is left of the last one only if it is at least as fast as what is left; otherwise it is ignored."
- [BLOCKING] Detailed Design, rule 23 (l.519-527) with rule 5's reason list (l.214), rule 26 (l.622-626), Visual/Audio (l.1488-1489) and AC-35 (l.1902-1907): a return is charged "in the same way" as a fall but its reason word is never named; Combat presentation's rule 38 plays a hard landing for "a fall that costs health", and this document says a return has "No sound of its own".
- [RECOMMENDED] Acceptance Criteria, AC-12 (l.1760-1765): "spent at 30 m" depends on a shot range of 30 m that this criterion does not state (only AC-11 does).
- [RECOMMENDED] Rule 26 (l.618-621) with AC-53 (l.2019) and rule 4 (l.191-195): the place of a direct strike is "the receiver's middle", and AC-53 says "each hero's place is that hero's middle", but a hero has no body of its own; say it is the party body's middle.
- [RECOMMENDED] Rules 13 and 22 (l.307-313, 482-497) with formula 1 (l.793): `bearing` and the direction of a push are undefined when two middles coincide (flat distance 0, reachable by pressing through a creature, rule 4 and AC-08); the dead zone is stated for bursts only.
- [RECOMMENDED] Dependencies (l.1351-1358): "lists five dependencies ... The first is in this table" then "Three more came out of this design": the counts and the order do not map to the tables below them (7; then 2, 6, 30; then 3 softly); reword.
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 17d6434168d52c3ba0e196c30b243841207d1839
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 3f8530d7af7f5d4a09c8df5d0d02aa59235ae910
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 36e87ceb8b859c5934467609c48ef4575775a991
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 269e4611c4ed114d575d49c53c67a28a7cbfecc1
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f
Reviewed-Content-Hash: design/gdd/conditions.md 81914657edae74751691c37d4d9009037cfb8003
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26

### Full report (second review)

## Design Review: Hits, Damage and Defence
Specialists consulted: none (lean mode, one independent reviewer). The three standing checks were applied by the reviewer: game design (does the design deliver the Player Fantasy), systems (boundary values in every formula), QA (each acceptance criterion testable).
Re-review: Yes, prior verdict was NEEDS REVISION on 2026-12-12 (first review). The freshness check printed CHANGED for the target, the registry and every stamped related document; the full review was done.

Reading coverage: the whole target, lines 1 to 2105, every section and table, in ranges. Related documents were read by section or by the lines that cite this document: Heroes and party (rule 12, rule 8 and the "went down" answer, formula 2 and 3 lines, the first party's table), Party movement and camera (rules 1, 11, 15, 16, 17 and the causes table), Creature behaviour (rules 3, 29 to 37), Creature roster and threat reading (rules 3 and 4 and the lines that cite this document), Hero actions (rule 23 and the stagger lines), Conditions and HUD (the lines that cite this document), Combat presentation (rules 23, 29, 38, 48, 52 by heading and rule 38 in full), the systems index (rows 8 to 13, 22, 30), the registry (the entries this document owns, by name and value), the rulings file (R1 to R44, all) and the concept (Moment-to-Moment, Pillars 2 and 4). Not read in full: Game flow (rules 4, 5, 6, 13, 14 were checked by heading only), Hero actions, Conditions, HUD and Combat presentation beyond the lines named; `docs/engine-reference/godot/modules/physics.md` (UNCHANGED since the first review, not re-read).

### Completeness: 8/8 sections present, 8 required at workflow `full`
`gdd-structure-check.sh` prints all eight PRESENT (Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria) and no ABSENT or PLACEHOLDER. Each was read and holds real content. Visual/Audio, Game Feel, UI Requirements, Cross-References and Open Questions are also present.

### Dependency Graph
- ✓ heroes-and-party.md (7), party-movement-and-camera.md (2), game-flow.md (6), hero-actions.md (8), conditions.md (10), creature-behaviour.md (12), creature-roster-and-threat-reading.md (13), combat-presentation-and-feedback.md (31), hud.md (30), sound-playback-and-mix.md: all exist.
- ✗ Spells and schools (11), Items, equipment and inventory (22), World structure and area loading (3), Rest shrines, defeat and return (15), Hero menus (32): NOT FOUND, all Not Started. The target says so ("not yet written"), correctly now, and calls 3, 15 and 32 soft or absent. No broken link.
- Bidirectional: the systems index row 9 lists 7, 2, 6, 30 and 3 (soft), matching the target. 8, 10, 12, 13, 30 and 31 name this system in return (checked at the lines cited above).
- The first review's stale "not yet written" statements for 8, 10, 12, 13, 30, 31 are gone; each now has a row with file path and rule numbers.

### Registry Values
Searched the target for every registry entry this document owns or is cited by that carries a value or expression: `glance_line` 20, `telling_line` 95, `glance_mult` 0.5, `telling_mult` 1.5, `lean_limit` 40, `lean_per_edge` 4, `fortune_lean` 2, `might_per_edge` 2, `armour_leak` 0.25, `ward_min` -100, `ward_max` 90, `harm_cap` 999, `hero_footing` 20, `stagger_rest` 1.5, `safe_fall` 3.0, `fall_pct_start` 5, `fall_double_m` 2.5, `fall_pct_max` 100, `return_pct` 15, `fall_merge_time` 1.0, `bearing_dead_zone` 0.2, `turned_share` 0.5, `account_keep` 32, `max_shots` 64, `max_targets_limit` 8; formulas `reach_touches`, `lean`, `quality`, `harm`, `staggered`, `fall_harm`, `return_harm`, `hero_chance`, `burst_touches`, `might_base`, `keenness_base`, `slip_base`; and the values owned elsewhere (`body_radius` 0.4, `body_height` 1.8, `push_speed_max` 8, `pool_limit_cap` 999, `attr_baseline` 10, `attr_step` 4, `max_world_step` 0.10). Result: no conflict. Every value in Rules, Formulas, Tuning Knobs and Acceptance Criteria equals the registry and every registered expression equals the formula text. The first review's Recommended 11 (missing registry entries) is done: `hero_chance`, `burst_touches`, the three base formulas and the five knobs are now registered. `from_front`, `front_half_angle` and `fall_pct_per_m` are still in the registry marked deprecated and appear nowhere in the target (a grep for "front half" and "from front" finds nothing). I re-derived the first party (Aldith 108 health, Corm 92, Wenna 63, Tobin 36, from Heroes and party's table and formula 3) and the stats table l.1119-1124 against formula 10; all match.

### First review's blocking items

| # | Item (first review) | Status |
|---|---------------------|--------|
| 1 | Rule 24 and Open Questions: the six stats "once for heroes and once for creatures" cannot be entered because Heroes and party's rule 12 gave each entry one kind of bearer | ANSWERED. Heroes and party's rule 12 (l.298-307) now says "An entry is known by its name together with its kind of bearer. The same name may be entered once for heroes, once for the party and once for creatures", with its decision (a) logged at l.1418 and ruling R8. This document's rule 24 (l.555-559) says the same and cites it; its Open Questions row (l.2089) is Closed; Creature roster rule 3 (l.215) lists the six as "Hits, damage and defence" rows and its `max_health` as its own. Heroes and party's own open question (l.1415, who holds creature bearers) is that document's and does not block this one. |
| 2 | AC-47: the 0.5 ms budget was NOT ASSESSED, so nobody could pass or fail it | ANSWERED. AC-47 (l.1976-1982) now counts machine-independent work (at most 512 sight rays, 64 shot path tests, no node added) and can be run today; AC-47a (l.1983-1986) holds the time budget and is marked ADVISORY until the reference machine is named in the Milestone 1 architecture record, as ruling R14 asks. The count 512 = 32 strikes x 16 receivers re-derives. |

Count answered: 2 of 2.

### Required Before Implementation

1. **Edge Cases, "Stagger and push" (l.1284-1286): a statement about another document that is false.** The words: "If two strikes push the party in one frame: each asks Party movement and camera for a push, in order. That system's rule 15 keeps only the last." Party movement and camera's rule 15 (l.252-256) says "A new push replaces what is left of the last one only if it is at least as fast as what is left; otherwise it is ignored. So a steady wind never cancels a blast." A 6 m/s push followed by a 3 m/s push in one frame keeps the 6, not the last. A programmer who writes the sentence into a test, or into this system's push step ("send only the last"), builds the wrong thing. Fix: replace with "each asks Party movement and camera for a push, in order, and that system's rule 15 decides which one stands (a later push replaces an earlier one only if it is at least as fast as what is left of it)". Add the 6-then-3 case to AC-33.

2. **Rule 23 (l.519-527), rule 5 (l.214), rule 26 (l.622-626), Visual/Audio (l.1488-1489), AC-35 (l.1902-1907): a return's reason word is never given.** Rule 23 says `fell_out` and `cannot_stand` cost "in the same way" as a fall, a direct strike of the `bodily` kind that ignores armour and wards "with the reason `fall`". Read plainly, a return carries the reason `fall` too. But rule 26 gives the reason word so that "a listener tell a fall from a trap's direct strike", Combat presentation's rule 38 plays `party.land_hard`, tips the view and draws cries for "a fall that costs health", and this document's Visual/Audio table says a return has "No sound of its own" and only a portrait flinch. Two programmers will name the return's reason differently (`fall`, `return`, none), and one of them will make every chasm return play a hard landing. Fix: name the reason word for a return in rule 23 and in rule 5's list (for example `return`), add it to AC-35 ("each with the reason `return`") and to AC-53's second case, and say in Visual/Audio that 31 plays the hard landing for the reason `fall` only. **Other documents:** `design/gdd/combat-presentation-and-feedback.md` rule 38, change "A fall that costs health (Hits' fall harm)" to "A strike with the reason `fall` (Hits, rule 23)", so a return with the reason `return` plays no landing.

### Recommended Revisions

1. **AC-12 (l.1760-1765).** "THEN it is spent at 30 m" uses a range the criterion does not give (AC-11's shot has range 30 m; AC-12's has none stated). Add "of range 30 m" to the shot of AC-12.
2. **Rule 26 (l.618-621), AC-53 (l.2019), rule 4.** "For a direct strike, the receiver's middle", and "each hero's place is that hero's middle": heroes have no bodies (rule 4). Say the place of any hit on a hero is the party body's middle (for a reach, the point of the party body nearest the striker), so 31's edge mark and cries have one point to read.
3. **Rule 13, rule 22, formula 1 (`bearing`).** When two middles coincide (flat distance 0, which pressing through a creature can reach, AC-08 stops at 0.3 m) `bearing` and "away from the blow's source" have no direction. The dead zone of 0.2 m is stated for bursts only. Fix: apply `bearing_dead_zone` to a reach's push as well, and say that for ordering in rule 13 a bearing of 0 is used at flat distance 0.
4. **Dependencies (l.1351-1358).** "The systems index lists five dependencies ... The first is in this table" and "Three more came out of this design, and the index now lists them" do not map to the tables (7; then 2, 6, 30; 3 is in the last table). Reword to "The index lists 7, 2, 6 and 30 as hard and 3 as soft", then the tables.

### Specialist Disagreements
None. No specialists ran.

### Nice-to-Have
- Rule 23 (l.515) and formula 7 (l.1010): "A fall of 13.8 m or more takes the whole limit". At exactly 13.8 m the share is 99.87%, so a hero with a limit above about 770 loses `max_health - 1`; the exact threshold is 13.805 m. Immaterial for the first party (36 to 108); say "13.81 m" or "a limit under 770".
- Edge Cases (l.1183-1184): "Every 'no more than' in rules 7, 9 and 13 includes the limit". Rule 13 holds no "no more than"; replace 13 with 5 (most receivers).
- Rule 23 merge (l.534-539): a landing, a return and a second landing each within 1.0 s of the one before are not covered (does the pair window chain?). One sentence ("each event is compared with the one before it") closes it.
- Open Questions (l.2075): "the held reach of the next row" reads as a table row; say "of the next question".
- Rule 20 (l.453): the line after "(for a hero, Heroes and party's rule 8)" is over-long from an edit; cosmetic.

### Systems check, boundary values
Every formula was worked at its lowest, highest and zero inputs. Nothing goes degenerate inside the stated ranges.
- F1: `flat_distance` 0 gives `off_angle` 0 (the `min(1, ...)` and the first branch); AC-05's edges re-derive (45.61 degrees; 2.15 m).
- F2: `standing` 0 is excluded; `covering` cannot exceed `standing`; chances sum to 1.
- F3: sum spans -290 to 290, held at plus or minus 40.
- F4: `glancing_pct` and `telling_pct` re-derived for every table row (60/40/0 at -40 through 0/55/45 at +40) and the "harm on average" column (0.70, 0.80, 0.925, 1.025, 1.125, 1.225); with `glance_line` 40 and `telling_line` 80 they still sum to at most 100.
- F5: lowest 1, highest 999 re-derived (0.0125 held to 1; 3,597 held to 999); examples A to D and AC-25, AC-26 re-derive.
- F6: `jolt_now` 0 to 150; footing 150 met by a telling jolt 100, 151 not (AC-31).
- F7: all 24 cells of the table re-derived with `ceil` (for example Tobin at 13 m: 28.8 to 29); 3.1 m gives 6, 5, 4, 2 (AC-34); knob rows "24.6 m at `fall_double_m` 5" and "9.5 m at 1.5" re-derive; the at-limit threshold is the Nice-to-have above.
- F8: `health` 1 gives 0; AC-35 (43 and 1), the merge example (17 then 5, leaving 86) and AC-48 (17 then 91, Down; 17 then 22) re-derive; AC-36 (22 then nothing; 11 then 6; 11 then 17) re-derives.
- F9: `flat_part` 0 inside the body; `up_part` 0 inside the height band; example (2.8 and 3.1 against 3) re-derives.
- F10: -6 to 44 and -12 to 88 re-derive from edge -3 to 22; AC-37 (Corm Brawn 22 gives `might` 6; +3 armour makes a blow of 10 cost 4) re-derives.
Loops: "Fewer standing, more harm each" runs away by design and is bounded by Creature roster rule 13.

### Game design check, Player Fantasy
The moment (step out of the club, step in while the brute is open, a telling blow) is delivered by rules 12, 16 and 21 and by Creature behaviour's rules 32 and 33 (the open part of a recovery is open every time), so "because the brute was open" holds. The headline is now narrowed to "Every blow that lands on us has a reason I can name: where we stood, and when", which the rules deliver for whether a blow lands and how hard; which hero takes it is chance, steered only by cover (Hero actions rule 23, which exists and agrees with rule 14 here), and the paragraph at l.107-112 says so. That answers the first review's Recommended 9 and the document's concern (1) in wording; the steering question stays open, honestly. Walking out of every blow (concern 2, Pillar 2's gate) now has a numeric trigger (l.2075): the fourth creature defeated with no hit taken. The owner's rulings of 2026-12-12 (no rows, heroes never open, exponential fall) are followed throughout (no row logic survives in the rules; rule 16, formula 2 and formula 7 match). Pillar 4's "price if mistimed" is delivered by rule 21's stagger and the whiff costs in 8 and 12; Pillar 2's reading before the fight is 13's, as stated. No contradiction with a pillar or an owner's line found.

### QA check, acceptance criteria
55 criteria (AC-01 to AC-55, with AC-47a). Each names a given, a trigger and a measurable result, and every number I recomputed is right (AC-01, 05, 10, 16, 19, 22, 23, 25, 26, 31, 34, 35, 36, 37, 41, 48, 54). The first review's untestable items are fixed: AC-11 now gives the geometry (9.55 m, 0.4775 s); AC-18 and AC-20 say "harm 0 to 0 (so nobody is ever put Down)"; the QA note's claim of full coverage now has AC-48 to AC-52 for rules 3, 16, 21, 22 and 23 and the return-then-landing order. Not independently testable as written: none. AC-47a is ADVISORY by ruling R14, not a failing criterion. Small gaps: AC-12 (Recommended 1), AC-53 (Recommended 2), AC-33 (add the 6-then-3 push, Required 1) and AC-35 and AC-53 (the return's reason, Required 2). AC-46 still rests on one tester sorting ten pictures; two would be sturdier.

### Senior Verdict [reviewer, lean mode; no creative-director agent ran]
The first review's two blockers are properly answered, and the revision also cleared nine of its eleven Recommended items (stale cross-references, "went down", direct strike on the party, AC-11, AC-18 and AC-20, the merge in both orders with a criterion for each, the cause names, the Player Fantasy headline, the numeric trigger, the registry). The arithmetic is exact. What remains is two small defects in how this document describes its neighbours: a push rule it mis-states, and a return whose reason word is missing where 31 keys a sound on it. Both are one-line fixes.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). 10 formulas, 29 rules, 9 hard dependencies, a start-up catalogue entry for two kinds of bearer, a swept-path physics test that may need an architecture decision record (Open Questions l.2090).

### Verdict: NEEDS REVISION

## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 2
Summary: This entry is a closing check. The diff since ace58a1 was read in full and every section it touches (Core Rules 2, 5, 23, 26, 27; States; formulas 7 and 8; Edge Cases; Dependencies; Visual/Audio; Cross-References; Acceptance Criteria; Open Questions) was re-read whole; untouched sections stand on the second review. Both blocking items are answered: the second push now follows Party movement and camera's rule 15 with the 6-then-3 case in AC-33 (R52), and a return carries the reason `return` in rules 5, 23, 26, Visual/Audio, AC-35 and AC-53 (R48). R67, R71, R72 and R78 are carried as ruled; the new numbers re-derive (AC-57: 999 and 20; AC-59: 44, 37, 26, 15), `creature_health_max` 20,000 matches the registry, and the structure check lists all 8 sections.
Prior verdict resolved: Yes (2 of 2 blocking items; recommended 1 to 4 also done)
Findings:
- [RECOMMENDED] Rule 14 and formula 2 with rule 2 and rule 27 (R72): rule 14 says a Down hero "is never chosen", while rule 27 says a hero put Down earlier in the frame is "still touched" and takes nothing. Say that a blow on `one` chooses among heroes Standing at that moment, and that "touched, takes nothing" applies to a direct strike that names the hero and to a shot meeting a receiver put down in the same frame (rule 8 stops a shot only at "a receiver that can be harmed").
- [RECOMMENDED] Rule 23, `stuck` bullet: add that the same cause is announced for a body sliding off a creature's top with no room (Party movement and camera, rule 17 as changed by R71), as the Edge Case now does.
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 7733e1e446ae8652d6ea6a433b9f544f93c23c0e
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 5d0cb645a76dc7019a4f9ab92ef9827a60be674b

## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 1
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches (rules 8, 14, 23 and formula 2's variables) was re-read whole; untouched sections stand on the earlier reviews. The diff applies both of the closing check's recommended revisions and no ruling from R79 to R89 changes this document. The structure check lists all 8 sections, and no knob or registry value was touched.
Prior verdict resolved: Yes (2 of 2 recommended revisions applied: rule 14 and formula 2 now choose among heroes Standing at that moment, with rule 8 and rule 14 saying where "touched, takes nothing" applies; rule 23's `stuck` bullet names the slide off a creature's top)
Findings:
- [RECOMMENDED] Rule 14 (new last paragraph) with Edge Cases "If a shot meets the party's body while no hero is Standing: it flies on through": a shot that meets the party when its last Standing hero went Down earlier in the same frame is "touched" by rule 14's wording and "flies on" by the Edge Case; say which.
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 1fbe51de09100264026e0041afed06bfc8c4aae6
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1

## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff from 7981e1a to 2754054 of this document (rule 14's last paragraph and two edge cases) was read in full against rules 8 and 27 and ruling R90 point 2; it settles the shot-versus-last-Down-hero point and the three texts agree. Everything else stands on the earlier reviews; the structure check lists all 8 sections and the registry's changes do not touch this document.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 22c4d7d88e620eed57302f70a40e8f47e687f3b9
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 84335d85627adf74f5866c1ccd255e14acd901bf

## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: Read the diff of this document from 2754054 to 7f95b04 (the header line only, Status Approved) and of the registry (no entry that names this document changed), and HUD AC-25's new case against rules 10, 14 and 27: a direct strike that names a hero put Down earlier in the frame touches and takes nothing, so it is not a blow; that reading is right. Everything else stands on the earlier reviews; the related documents stamped here are covered by today's cross-document check, not re-read whole.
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
Reviewed-Content-Hash: design/gdd/systems-index.md 81c301a5d693e9a35271c715b5a3b5c1e478aaf9
Reviewed-Content-Hash: design/registry/entities.yaml 31bbb48d4d3f65ad3c1cf73b86ee5a26a48f22e1
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 3b6ac8947f3f3e8c9ac9e6e0ff6cac06fdb8d805

## Review — 2026-12-12 (stamp after rulings R92 to R95) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document from 7f95b04 to f792e54 is empty, and the registry's changes in that range (the bow's `feet`, `harm_chip` and the nine new entries) name this document nowhere, so nothing in it is contradicted. Everything else stands on the earlier reviews; the related documents stamped here are covered by the cross-document check, not re-read whole.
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
Reviewed-Content-Hash: design/gdd/systems-index.md a14cb863ec73e428f1928357c25f0baa8bbab6d1
Reviewed-Content-Hash: design/registry/entities.yaml 27e5c7478b94b7ee2b52272ffa17e2ff7af1086b
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 3b6ac8947f3f3e8c9ac9e6e0ff6cac06fdb8d805

## Review — 2026-12-12 (stamp after ruling R96) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document from f792e54 to 638b7f0 is empty; the registry's two changed notes (`body_radius`, `body_height`: an upright cylinder flat at both ends) agree with rule 2 and formulas 1 and 9, and nothing in this document assumes rounded ends. Everything else stands on the earlier reviews; the related documents stamped here are covered by the cross-document look, not re-read whole.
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
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 3b6ac8947f3f3e8c9ac9e6e0ff6cac06fdb8d805

## Review — 2026-12-13 (stamp after ruling R97) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R97 carried into this document what the architecture records settled. In Hits, damage and defence, rule 21 says a creature that dies of a hit is not also announced as staggered, and Open Questions gains the question of chance after a load (restart from the master seed is in force). No value in the registry changed. The verdict of the previous entry stands.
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
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 3b6ac8947f3f3e8c9ac9e6e0ff6cac06fdb8d805

## Review — 2026-12-13 (stamp after ruling R98) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R98 carried into this document what the last architecture records settled. In Hits, damage and defence, rule 26 now says when a shot's condition is laid: a reach, burst or direct strike's issuer lays it in the frame of the hit, a shot's issuer lays it at its next step, one frame after the hit, and the lay comes whether or not the striker still stands but never on a dead creature. This is a reading, not a design change. No value in the registry changed. The verdict of the previous entry stands.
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
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 3b6ac8947f3f3e8c9ac9e6e0ff6cac06fdb8d805

## Review — 2026-12-13 (stamp after ruling R99) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R99 carried into this document what the architecture review settled. In Hits, damage and defence, rule 8 now says a shot is spent at the surface of deep water and passes over its edge, and rule 25 says the kept accounts are emptied each time a party is made ready (point 6). Rule 14 and formula 2 now say one number is drawn to choose the hero for a `one` blow whenever at least one hero can be chosen, also when exactly one can, and none when none can; formula 2's example gains the case of one, and a new criterion, AC-60, covers it (point 14 a). No value in the registry changed. The verdict of the previous entry stands.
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
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 4fce519c31a69b7e8234ec5715316025849b586b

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
Reviewed-Content-Hash: design/gdd/systems-index.md b79f46e1671df304f7ddd62d4363d77530d955c7
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 4fce519c31a69b7e8234ec5715316025849b586b
