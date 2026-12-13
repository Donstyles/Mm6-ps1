# Review log: Combat presentation and feedback (system 31)

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 11 | Recommended: 9
Summary: The document is complete (8/8 sections, 54 rules, 10 formulas, 76 criteria) and its worked arithmetic mostly checks out, but it is wrong or ambiguous in places a programmer would trip on. The wind-up sound's promise to land its crest on the release is not kept during a slowed moment, the fall cue sits in a group that cannot lower the mix, rule 8's order contradicts the importances in rule 46 (so AC-10 cannot pass), and several numeric claims (the Tell count of 30, the creature fan angle, the bright-cover figures) do not reproduce from the rules, the registry or the dependent documents. All are local edits; no pillar is contradicted and no redesign is needed.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design, rules 11 and 48 (lines 273-300, 798-816): wind-up sound is not re-timed when the world is slowed, so the crest no longer lands on the release.
- [BLOCKING] Detailed Design, rules 36 and 46 (lines 586-589, 765; Game Feel line 1699): `hero.fall` is in the Interface group, which by Sound rule 19 lowers nothing; "Sound lowers everything ordinary under it" cannot happen.
- [BLOCKING] Detailed Design, rule 8 against rule 46, and AC-10 (lines 214-228, 739-776, 1852): the list order contradicts the importances; AC-10 fails as written.
- [BLOCKING] Acceptance Criteria AC-04, AC-64 and the Tell count (lines 1620, 1768, 1832, 2071): "30" Tell-or-above sounds is 31 by the document's own counting (33 with the hero-side laying cues); "131 definitions" conflicts with "defined twice".
- [BLOCKING] Detailed Design rule 40, Yardstick, AC-58 (lines 654-662, 1290, 2044-2048): the creature fan is stated as 50° wide; the registry's `act_plod_smash` is a half-angle of 50° (100° across).
- [BLOCKING] Formula 9, AC-69 (lines 1251-1254, 2092-2096): burst cover figures (4%, 19%, 25.1%) do not follow from `view_fov` 60° at 16:9 (3.2%, 16.9%, 23.0%); "cover" is not defined; the 6 m case would be full, not dim.
- [BLOCKING] Detailed Design rules 42 and 44, Edge Cases, AC-60 (lines 685-687, 718-722, 1417-1418, 1559, 2052-2056): the poison drip runs on a 1.5 s timer and also "falls at once" on a 3 s tick; AC-60's 3 s window lands on both.
- [BLOCKING] Detailed Design rule 26 and Edge Cases (lines 433-437, 1332-1333; AC-37 1950-1953): "the ear gets one" hit sound cannot come from Sound's `min_gap`, which is per name; different qualities are different names.
- [BLOCKING] Detailed Design rule 38 against formula 5 (lines 611-613, 1125-1128): a hard landing "draws cries by rule 31", but the set H admits only heroes "struck solidly or tellingly"; no one cries.
- [BLOCKING] Detailed Design rule 2 and AC-02 (lines 154-160, 1824-1827): "changes no ... time" and "Switched off, the fight comes out the same" are false while rule 48 slows the world; AC-02 fails by design.
- [BLOCKING] Formula 3 (lines 1073-1074; registry `edge_mark_place`): `side` ignores `ahead_dead`; a blow from 2° on slot 1 gives right by the formula and left by rule 29 and AC-42.
- [RECOMMENDED] Rule 32 (lines 521-536): direction of the kick between the dead zones is not stated.
- [RECOMMENDED] Rule 48 (line 804): a villain has no standing, so "a creature that mattered" has no stated outcome.
- [RECOMMENDED] Rule 46 limits (lines 741, 767, 775): per-hero and per-bearer limits cannot be written in Sound's definition fields.
- [RECOMMENDED] Formulas 3, 6, 7, 10: stated output ranges do not contain the extremes of their input ranges and differ from the registry.
- [RECOMMENDED] Rule 29 and Tuning Knobs (lines 489-491, 1509): `edge_max` total or per side.
- [RECOMMENDED] Formula 8 and constraints (lines 1214, 1555): garbled sentence; the 10% bound leaves out falls.
- [RECOMMENDED] Rule 30 and AC-45 (lines 501-505, 1988-1991): a shielded blow from behind has no stated sound.
- [RECOMMENDED] Rule 40 (lines 663-664): the stamp's ring of dust has no card count.
- [RECOMMENDED] Player Fantasy and Feel criteria (lines 12, 1733): telling four heroes apart by ear rests on a 0.3 pan step; say how distinct looks carry it, or give wind-ups a per-slot cue.
[output of review-receipts.sh hash]
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md f9792de3a96b4c3c4c3bbe05fa8a73eb90306cca
Reviewed-Content-Hash: design/gdd/hero-actions.md 2c0bc206ae3e9548ba2b934391e7fc683f3988e4
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 4374a2cec94eda9fcb3b325e88ceba2f0dd08175
Reviewed-Content-Hash: design/gdd/creature-behaviour.md c8c4f9982667edb49dc7a30166b42f982f3caadc
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 7e6e3b2c50867a75c227a8aba62ac4ed766373ca
Reviewed-Content-Hash: design/gdd/conditions.md 56e116782a612e2308b8d0b31a28b8959a96f423
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 53643fa7b230810f8cb4b1a777fca1418412af43
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 523ca167086efb8abf5e03de9dd7818499680b97
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md bbd94acc0640cd6dce0d77e79a10e7be7576aef4
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3cd312dcd4b34d2bc1e423ca28c5995482deafed
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106

### Full report

## Design Review: Combat Presentation and Feedback
Specialists consulted: none (lean, one independent reviewer). The three standing checks were applied by the reviewer: game design against Player Fantasy, systems (boundary values in every formula), QA (each criterion independently testable).
Re-review: No, first review (no earlier log existed; `review-receipts.sh check` printed RECEIPT: NONE)

All of the target (lines 1 to 2172) was read, every section, tables included. Nothing was left unread. Related documents were read by the sections named in the findings, not whole.

### Completeness: 8/8 sections present (all 8 REQUIRED at workflow `full`)
`gdd-structure-check.sh` printed PRESENT: Overview, Player Fantasy, Detailed Rules (as `## Detailed Design`), Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. No ABSENT or PLACEHOLDER lines. Each was spot-read and holds real content. The document also carries Summary, States and Transitions, Interactions, Visual/Audio Requirements, Game Feel, UI Requirements, Cross-References and Open Questions. Nothing is advisory-missing.

### Dependency Graph
Designed documents, all present on disk:
- ✓ hero-actions.md (8), hits-damage-and-defence.md (9), conditions.md (10), creature-behaviour.md (12), creature-roster-and-threat-reading.md (13), heroes-and-party.md (7), hud.md (30), interface-foundation.md (29), sound-playback-and-mix.md (36), game-flow.md (6), party-movement-and-camera.md (2), input-and-bindings.md (1), game-concept.md, design/art/art-bible.md
- ✗ Not yet written, and marked `*` by the document itself: 4 Period rendering, 5 Interaction, 11 Spells and schools, 28 Settings, 32 Hero menus, 42 Accessibility options. All are "Not Started" in the systems index. The Interactions table states what this document needs of each. This is expected for the stage and is not a blocker.
Bidirectional check: Hero actions, Hits, Conditions, Creature behaviour, the roster, Heroes and party, HUD, Interface foundation, Sound, Game flow, Party movement and Input each name system 31 in their own Dependencies or Interactions tables, and the cross-references quoted in this document (HUD rule 4 row, rule 17 cleat, Conditions Visual/Audio "Changed 2026-12-12 by 31's rule 42", roster `stuff` field, Hero actions `look` field, Creature behaviour `look` field) were found where claimed. The systems index row for 31 still lists only 5 of the 17 dependencies (see Other documents).

### Registry Values
Registry `design/registry/entities.yaml`: 62 entries are owned by this document (formulas `windup_sound_parts` to `piece_share`, constants `onset_len` to `bright_cover_max`); entries from other documents were checked as follows. The whole-document search used the act names (`cut`, `hew`, `sweep`, `loose`, `hamstring`, `rap`, `kindle`, `stand_over`, `dart_bite`, `sling_club`, `sling_shot`, `plod_charge`, `plod_smash`, `loom_sweep`, `loom_stamp`), the condition names, `rank`, `standing`, `tell_min`, `tells_at_once`, `wind_up_min`, `bar_rest`, `marks_shown`, `plate_reel`, `account_keep`, `edge_margin`, `view_fov` and `flash_max`; it printed 127 lines, and each was checked.
Agreeing with the registry: wind-up lengths (`cut` 0.45, `hew` 1.1, `stand_over` 0.25 with hold 3.0), tells (`plod_smash` 1.2, `dart_bite` 0.5), ranks (Needlejaw 1, Hedge-slinger 2, Mossback 3, Fordbeast 5), `stuff` words, standing words (Slight, A fair fight, Dangerous, Not today), `tells_at_once` 2, `tell_min` 0.4, `bar_rest` 6.0, `plate_reel_time` 0.3, `marks_shown` 2, `account_keep` 32, `edge_margin` 8 with `msg_stack_max` 120 (132), `map_slot` 72 (84), `min_target` 16 (28), `view_fov` 60, `flash_max` 3, `interface_voices` 4, the first party's slots 1 to 4 (Aldith, Corm, Wenna, Tobin), and the formula-by-formula numeric examples (formulas 1, 2, 3, 6, 7, 8 and 10 recomputed and correct).
Conflicts:
- Line 1290 and AC-58 (line 2046): the fan of dust is "across 50°" and "50° wide"; registry `act_plod_smash` says "reach, range 2.2 m, half-angle 50 degrees", and Hits rule 7 defines half-angle as each side of the facing. See blocking item 5.
- Registry `edge_mark_place` repeats formula 3's `side` line without `ahead_dead` (blocking item 11).
- Registry output ranges differ from the document's: `rank_pitch` [0.5, 1.0] against 0.6 to 1.0; `edge_mark_place` [130, 440] against 140 to 436; `piece_share` [1, 15] against 1 to 11 (Recommended 4).
- Registry `bright_full` notes "A kindle burst nearer than about 6 m is dim", repeating the unreproducible figure (blocking item 6).
- `onset_len` registry note repeats "shortest hero wind-up (0.25)"; Hero actions' `wind_up_min` is 0.15 (Recommended, within item 4 of Nice-to-Have).

### Required Before Implementation
Each item says where, what, and the fix.

1. **Wind-up sound against a slowed world. Rules 11 and 48, lines 273-300 and 798-816 (also Edge Cases line 1324-1326).** Rule 11 promises the crest's "peak lands on the release in every case". Rule 48 slows the world to as little as 0.25 for 0.40 s on a fall, and says "A slowed world slows every creature's tell with it, and every hero's wind-up, so nothing is gained or lost in time against a tell". Sound's rule 8 says sounds "keep their own speed and pitch" and a playing sound "is not held". So during a slow the act's release is pushed later in wall time while the wind-up sound (built to the original length, played at real speed) reaches its crest early: with a fall at 0.25 speed, a release 0.3 s of world time away is 1.2 s away in wall time, and the crest, 0.12 s long, plays about 0.9 s before it. The Pillar 4 promise (time the release by ear) is broken exactly in the moment the party is most hurt, and the document says the opposite. Nothing states what the wind-up sound does. Fix: state it. Either (a) a slowed moment re-times every running wind-up sound as rule 11's "length changed" case does (the crest is moved to the new release time; the body is cut or held), with the rule written into rule 11 and a criterion; or (b) running wind-ups are exempt: no slowed moment begins while an act is in its last `crest_lead` of wall time; or (c) accept the mismatch and delete the sentence "nothing is gained or lost in time against a tell". Add an acceptance criterion for whichever is chosen. [systems]

2. **`hero.fall` cannot lower the mix from the Interface group. Rules 36 and 46, lines 586-589 and 765; Feel line 1699 ("`hero.fall` over a lowered mix"); Interactions line 1004-1010.** Rule 36: "Critical, and not placed, so it fills the ear. Sound lowers everything ordinary under it." Rule 46 puts `hero.fall` in the Interface group. Sound rule 19: "Interface sounds are never lowered and lower nothing", and Sound formula 5 applies ducking only for sounds "Playing" that lower Ambience, Effects, Voices and Music; `critical_reserve` is also a reserve in the Effects, Ambience and Voices pool only (rule 18). So the heaviest moment in the game does not duck anything and has no reserved voice. The same applies to every Tell in the Interface group (`hero.ready.*`, `act.break`, `hero.stagger`, `hero.band_grave`, `hero.rise`). Fix: move `hero.fall` to Effects (or Voices) so it ducks and uses the Critical reserve, and decide the same for the Tells that must be heard over a fight; or state in rule 36 that it does not duck and delete the claim and the Feel line. The Open Question on `interface_voices` (line 2158) should be settled together with this. Other document: Sound playback and mix, rule 19/formula 5 example uses a hero's fall as a ducking Critical, which this document must then match.

3. **Rule 8's order contradicts the importances of rule 46; AC-10 cannot pass. Lines 214-228, 739-776, 1852-1854.** Rule 8 says "Sounds give way by the importance rule 46 gives them, which follows this list", and AC-10 requires that "the event higher in the list never has the lower importance". It does not hold: item 1 (creature wind-up, Tell) is above item 2 (hero falls, Critical); item 4 (a blow on the party, `party.blow.*` Action) is above item 5 (hero ready, act broken, both Tell); items 6 and 7 (Action) are above item 8 (conditions, whose laying cue on a hero is Tell, line 773). Because Sound resolves everything by importance (Sound rule 18), the claim "the order of rule 8 is kept by the importance each sound is given in rule 46 and by nothing else" (lines 1005-1007) is false for these pairs. Fix: pick one. Either reorder rule 8 to match the importances (Critical fall first, then Tells in the order wanted, then Actions), or change importances (for instance `party.blow.*` to Tell, which also makes the blow itself carry its visible equal), and rewrite AC-10 against a stated table. Say plainly whether rule 8 governs the ear (importance) or the draw budget (rule 47) or both.

4. **The count of Tell-or-above sounds, and of definitions. AC-04 (line 1831-1833), AC-64 (2071-2075), Visual/Audio line 1620, UI line 1768, index line 704.** The document says 30 Tell-or-above and 131 definitions. Counting the table of rule 46 the way the 131 is reached (one name per row entry, 4 voice sets, 4 kinds, 7 acts) gives 131 names, but 31 Tells: `act.break` 1, `hero.ready` 4, `hit.immune` 1, `party.blow.behind` 1, `voice.<set>.fall` 4, `hero.stagger` 1, `hero.band_grave` 1, `hero.fall` 1, `hero.rise` 1, `<kind>.hunt` 4, `<kind>.open` 4, `<kind>.<act>.windup` 7, `tell.lock` 1. The two `cond.lay.*` cues are Tell on a hero (line 773) and make 33. The 30 is reached only by counting `voice.<set>.fall` once and including `cond.lay.*`, which is not how the 131 is counted. Separately, line 781 says a sound that serves both a creature and a hero "is defined twice, once in each group", which would make the `cond.*` rows (9 names) 18 definitions and the total 140, while AC-64 says 131 and also "defined in both groups". A tester cannot tell whether to expect 131 or 140, or 30 or 31. Fix: state the counting rule, give the corrected figures in all five places, and list the names so AC-04 and AC-64 can be checked by diff, not by arithmetic. The 30 caption keys (line 1768) follow the same number.

5. **The creature fan angle. Rule 40, Yardstick line 1290, AC-58 lines 2044-2048 (and Edge/Feel lines using "true angle").** The document says the fan lies "along an arc 2.2 m out and 50° wide" and that at 2.2 m "across 50°" it is "1.9 m wide ... a third of the picture from 3 m". Registry `act_plod_smash`: "reach, range 2.2 m, half-angle 50 degrees"; Hits rule 7: a receiver is touched when it lies "within the half-angle of the striker's facing". The true stroke is 100° across, 2 × 2.2 × sin 50° = 3.4 m wide, about half the picture at 3 m (the picture is 6.2 m wide there). Rule 40 says the trace is drawn "at its true reach and across its true angle", so an implementation faithful to the rule fails AC-58. Fix: AC-58 and the Yardstick row read "half-angle 50°, 100° across, 3.4 m wide, about half the picture from 3 m"; check the same misreading is not in the hero side (rule 14 relies on Hero actions' own figures, so only restate the numbers). Also say how the 5 cards are spread over the 100° (even spacing along the outer edge).

6. **Bright cover is undefined and its worked figures do not reproduce. Formula 9 lines 1238-1254, AC-69 lines 2092-2096; registry `bright_full` note.** "cover: the share of the picture the effect would cover at its largest" has no method. With `view_fov` 60° (the height) at 16:9 the picture at distance d is 1.155 d by 2.052 d, 2.37 d²; a 2.5 m disc (19.6 m²) covers 3.2% at 16 m, 16.9% at 7 m and 23.0% at 6 m. The document gives 4%, 19% and 25.1%, which fit a picture of about 2.17 d², so no stated field of view or aspect gives them. By the stated method the burst at 6 m is full, and AC-69's "full, full and dim" fails; the threshold falls near 5.75 m. Fix: define cover (projected disc area, or a screen-space bounding rectangle, at the centre distance, over the picture area at the current `view_fov` and aspect); recompute the three figures from it; change "about 6 m" in the registry note and in the text if the method changes it. Make AC-69 state the method.

7. **The poison drip has two clocks. Rules 42 and 44, lines 685-687 and 718-722; Edge Cases line 1417-1418; constraint line 1559; AC-60 lines 2052-2056.** Rule 42: pieces fall "as it is laid and every `cond_fx_period`, 1.5 s, after". Rule 44: "On a creature the drip of rule 42 falls at once" at a tick. Conditions' poison ticks every 3.0 s, the first tick "one whole tick after the condition is laid". The Edge Case "A creature that was dripping drips again at its next tick" says the drip is tick-driven; the constraint "`cond_fx_period` ≤ the shortest tick (3 s)" says it is a separate timer. Two programmers will build a timer plus a tick-triggered drop (extra drops at 3 s, 6 s, ...) or one of the two. AC-60 ("3 drops fall ... at the laying and every 1.5 s" after 3 s) has events at 0, 1.5 and 3.0 s, the last coinciding with the tick; the count is 6, 9 or 12 pieces. Fix: say whether the tick adds a drip or only the timer drips; state pieces per event (3, `cond_fx_pieces`), whether the timer restarts at a tick, and restate AC-60 with exact counts at 0.0, 1.5 and 3.0 s; fix the load-from-save edge case accordingly.

8. **"The ear gets one" hit sound cannot be made by `min_gap`. Rule 26 lines 433-437, Edge Cases lines 1332-1333, AC-37 lines 1950-1953.** Rule 26: this system "asks for the heaviest quality first, and Sound's rule 16 drops the rest inside the sound's `min_gap`". Sound rule 16 states `max_instances` and `min_gap` per definition (per name). `hit.telling`, `hit.solid`, `hit.glancing` and `hit.turned` are different names, so a sweep that lands tellingly on one and solidly on three plays both `hit.telling` and `hit.solid`; "one hit sound (the cleanest)" for three hits (line 1333) does not follow. AC-37 checks only the first request, so the defect would pass. Fix: either this system asks for one hit sound per frame (the heaviest quality) and its `stuff.*` layer, and the criterion says so, or the rule is rewritten as "one of each name"; also state the same for `party.blow.*` when a strike on all four carries different qualities.

9. **A hard landing's cries have no outcome. Rule 38 lines 611-613 against rule 31 and formula 5, lines 507-519 and 1125-1128.** Rule 38: a fall that costs health "draws cries by rule 31". Formula 5 builds H from heroes who "lost health, was struck solidly or tellingly, did not fall, and has not cried"; a landing is not a strike and has no quality, so H is empty and nobody cries. Rule 31 also says "Harm from a condition draws none". AC-55 does not test the cries. Fix: define H to include a hero who lost health to a hard landing (with a quality rule for it, for example treated as solid), and add the cries to AC-55; or delete "and draws cries by rule 31".

10. **Rule 2 and AC-02 against rule 48. Lines 154-160, 159-160, 1824-1827; Overview line 40-41.** Rule 2: "It changes no health, no time, no aim and nobody's place. A fight run with this system switched off has the same outcome, blow for blow." Rule 48 asks Game flow to slow the world, which changes time; a human's wall-clock inputs land at different world times with and without slowing (the world loses up to 0.30 s per moment). AC-02 ("one fight played from the same inputs twice, the second time with this system switched off ... the two records are the same") fails whenever a slowed moment occurs, and `slowed_moments` defaults On. Fix: rule 2 gains "except the slowed moments of rule 48, which change when events happen on the wall clock and nothing about what they do"; AC-02 is run with `slowed_moments` Off and inputs keyed to the world clock, and a second criterion covers the On case (events keep their order on the world clock).

11. **Formula 3's `side` contradicts rule 29. Lines 1073-1074 and 1092; registry `edge_mark_place`.** Formula: `side = right if bearing > 0, left if bearing < 0`. Rule 29: a source within `ahead_dead`, 5°, of straight ahead or straight behind puts the mark on the struck hero's side, and AC-42 expects a 2° blow on Aldith (slot 1) on the left. By the formula it is on the right, and bearing 0 has no side at all. The rule is clear but the formula (the part a programmer copies, and the registry copy) is not. Fix: add to formula 3 `if |bearing| ≤ ahead_dead or |bearing| ≥ 180 − ahead_dead: side = sign(slot_offset) of the struck hero (both sides for 0)`, add `ahead_dead` to the variable table, say whether the test is ≤ or <, and update the registry expression. Other document: `design/registry/entities.yaml`, `edge_mark_place`.

### Recommended Revisions

1. **Kick direction. Rule 32, lines 521-536 and formula 6.** "Turned away from the blow's side. From dead ahead: tipped back. From behind: tipped forward" is a rotation of one angle about two possible axes. Nothing says which axis a flank blow uses, whether "dead ahead" is `ahead_dead`, or how the offset is composed for a blow at 40° or 150°. State: yaw away from the side for 5° to 175°, pitch back inside `ahead_dead` of ahead, pitch forward inside it of behind; and that "largest" picks the direction of the largest cause. [game-designer]
2. **Villains and "a creature that mattered". Rule 48, line 804.** The slow is for a creature whose standing was Dangerous or Not today; the roster says a villain's kind "has no standing". The death of a villain, the clearest "mattered", asks for nothing, and no rule says that is intended. State it, or add "a villain" to the case (system 17 is not designed; Pillar 5 gives villains a moment). [game-designer]
3. **Per-source limits in rule 46. Lines 741, 767, 775.** "1 to a hero", "0.5 s to a hero" and "0.2 s to a bearer" are not fields of a Sound definition (`max_instances` and `min_gap` are per name). Applied by name, `act.<look>.windup` "1" lets two heroes sharing a look cut each other off. Say how they are met: per-slot names, or a gate in this system. [systems]
4. **Output ranges that the inputs break. Formulas 3, 6, 7 and 10.** Formula 6 states `kick_units` 0 to 36; at `kick_max` 5°, `view_fov` 50° and `frame_h` 480 it reaches 48. Formula 3 states `edge_y` 140 to 436; the knob ranges give 130 to 440 (the registry says 130 to 440). Formula 7 states 0.6 to 1.0; `rank_pitch_min` 0.5 allows 0.5 (the registry says 0.5 to 1.0). Formula 10 states `given` 1 to 11 against registry 1 to 15; `burst_pieces` for a telling blow may be tuned to 14 plus the dust card. Align the document and the registry. [systems]
5. **`edge_max` per side or in total. Rule 29 lines 489-491, Tuning Knobs line 1509, AC-44.** The rule says "at most 4 marks stand at once"; the knob's "Too high" says "a fence of iron down each side". With four heroes struck from both flanks, 4 in total drops the oldest on the other side. State which, and AC-44 how many are on each side. [ux-designer]
6. **Formula 8's note and bound. Line 1214 and registry note ("falls apart"), constraint line 1555.** "The largest share of play that can be slowed, falls apart" is a fragment (it means "a fall apart"). The ≤ 10% bound counts kills only; a fall always may slow, 0.40 s at 0.25 each time, with no gap. A hero raised and felled repeatedly is bounded by Hero raising costs, not by anything here. State the falls' bound (for example the most falls in a minute that `rise_time` and Conditions allow), or accept it in words. [systems]
7. **A shielded blow from behind. Rules 20 and 30 and AC-45, lines 375-379, 501-505, 1988-1991.** "A blow taken on the shield plays `ward.blow` instead" of the blow sound; the behind cue is a Tell whose visible equal is the barbed mark, and rule 29 allows "barbed and hollow". Hits has no facing rule, so a shielded blow from behind is possible. Say whether `party.blow.behind` still sounds. [ux-designer]
8. **The stamp's ring of dust. Rule 40 lines 663-664, AC-58.** "A ring of dust cards at the burst's true radius" (10 m for `loom_stamp`) gives no card count; `fan_cards` is the reach's. At 10 m, 5 cards are not a ring. Add `ring_cards` or say how many per metre of circumference, and that the ring is drawn clear of the party's own position. [technical-artist]
9. **Telling four heroes apart by ear. Player Fantasy lines 88-131 and 304-312, Feel criterion line 1733.** The only per-slot difference in a wind-up is placement at ±0.15 and ±0.45 of pan (Sound formula 2); adjacent heroes differ by 0.3, and "it never leans fully to one ear". The ready cues get four pitches; wind-ups do not. The criterion "with the plates covered ... say which hero's act is winding up" will be carried, if at all, by the fact that each first hero has a distinct look (Aldith light swing and shield, Corm heavy and wide, Wenna bow, Tobin staff and fire). Say so in rule 12, or give the onset a per-slot pitch like the ready cues, so the fantasy does not rest on a pan step. [game-designer]

### Specialist Disagreements
None; no specialists were run in lean mode. One judgement call is flagged for the coordinating agent: items 3 and 4 of Required could be read as Recommended by a reviewer who treats AC wording as soft; they are placed in Required because an acceptance criterion that cannot be passed was a blocking category in the brief.

### Nice-to-Have
1. Rule 23 defines "its moment" as the time "the flinch is held and the pieces are in the air", 80, 120 and 200 ms; the Feel table has pieces in the air about 20 frames (330 ms) and lying to frame 36. Reword so "moment" is the flinch only.
2. Rule 6 forbids marks "under a creature", and rules 16, 40 and 42 put a ring, a ring of dust and a darkened patch on the ground under one. The Edge Case for the ring settles it for the ring; say once in rule 6 that marks on the ground that belong to a place or an event are not "on" a creature.
3. The `fx_piece_max` constraint "≥ 4 × (telling `burst_pieces` + 1)" uses the starting value; with the telling knob at its safe 14 it needs 60. Write it against the knob's top.
4. The constraint "`onset_len` + `crest_lead` ≤ the shortest hero wind-up (0.25 s)" uses the shortest defined act; Hero actions' `wind_up_min` is 0.15 (safe 0.10 to 0.25). Formula 1 copes, but the sentence "every act in the game has an onset and a whole crest" is true only of the first eight acts. Reword.
5. `edge_run_foot` ≥ `edge_margin` + `min_target` + 4 assumes one key tall; HUD rule 34 allows two keys to a lower corner and a vellum tag. State the layout it was checked against, or the constraint (44 today) is at the limit with the keys stacked.
6. The Quick reference says Layer `Presentation`; the systems index lists the Category as UI. Align on the next mapping pass.
7. Rule 28's chip sits "at the place of the blow" and is interface in the world; AC-40 would be clearer if it said the chip's anchor is world-projected each frame and clamped to the edge frame when the creature is off screen.

### Senior Verdict [creative-director role, applied by the single reviewer]
The design holds together on its pillars: the wind-up sound built to length, the iron edge mark, pieces of the struck thing and a rare slowed moment are a coherent answer to Pillars 4 and 2, and they are served at the right weight for Pillar 5 (staging over detail). The Player Fantasy passage is delivered by the rules, with two softer points (Recommended 9 and the document's own accepted concern about a muted game). The findings are not design disagreements; they are places where the rules cannot yet be built the way the prose says. The one that touches the fantasy is blocking item 1: the moment the player is hurt most, the sound that is supposed to be timed against stops being timeable, and the document says the opposite. Fix that, the Interface-group conflict (item 2) and the rule 8 order (item 3) first; the rest are counts, figures and wording. The CD-GDD-ALIGN line in the header records the authoring agent's own CONCERNS; it is not an independent sign-off and this review does not replace the owner's look at the nine decisions of tone the document lists.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). Seventeen dependencies (twelve designed, six not yet written), ten formulas, 54 rules, 131 sound definitions and about 150 recordings, four options, two interface pieces, and a drawing budget that needs an architecture decision (a pooled piece and card system on the Period rendering pass, and the slowed moment's contract with Game flow and Sound). At least one new ADR is likely (effects budget and the interface/world clock split).

### Verdict: NEEDS REVISION
Eleven blocking items, all local edits. Nothing here needs the design to change; items 1, 2 and 3 need a decision, and the rest need a correction. Revising and re-reviewing is the next step.

### Other documents
- `design/gdd/sound-playback-and-mix.md`: its rule 19 and formula 5 example name a hero's fall as a ducking Critical; once item 2 is decided there, say which group `hero.fall` and the hero-state Tells are in, and answer its Open Question on `interface_voices` (line 1252). If wind-up sounds are to be re-timed under a slow (item 1a), rule 8 needs the exception.
- `design/registry/entities.yaml`: `edge_mark_place` (add the `ahead_dead` rule to `side`; align the output range), `bright_full` (the "about 6 m" note, after item 6), `rank_pitch` and `piece_share` output ranges, `onset_len` note (the 0.25 s shortest wind-up).
- `design/gdd/systems-index.md`: row 31 lists 5 of the 17 dependencies; the checklist line at 703 already says to add the others at the next mapping pass. Also line 700 repeats "a fall apart", and line 704 the counts 131 and 30 that item 4 changes.
- `design/gdd/game-flow.md`: nothing to change unless item 1 chooses to exempt running wind-ups; then its rule 7 should say who may refuse a request.

### Could not check
- Whether the art bible's Effects line, Section 5 poses and the 2026-12-10 amendment say what this document claims: `design/art/art-bible.md` was not read (its pages were out of scope for the brief). The claims about it were taken as stated.
- The sound of anything: whether a body "cut at any length" can sound like one gesture, whether two crests can be told apart in a crowd, and whether 0.3 of pan separates four heroes are listening tests the document itself leaves open.
- Hits' Impact Moments and the HUD's pieces were read only at the rows quoted; the HUD's own acceptance criteria were not re-run.
- The first-room sound count (about 150 recordings) was added up from the Visual/Audio table and agrees (144 plus takes).

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 1 | Recommended: 10
Summary: A re-review of the document as revised and then changed again by the cross-document rulings. All eleven blocking items of the first review are answered: the figures recompute (142 definitions, 34 Critical or Tell, cover 3.2/16.9/23.0/33.1%, fan 100° across, drip on one timer), the wind-up sound follows the world clock by `follows_world_speed`, and rules 2, 8, 26, 29 and 31 now say what the formulas say. One new blocking gap remains: nothing says which act makes `act.whiff.light` and which `act.whiff.heavy`, or which sound a burst makes when it meets nothing, so two programmers would wire different sounds. The ten recommended items are places where a rule or criterion is loose rather than wrong.
Prior verdict resolved: Yes (11 of 11 blocking items answered)
Findings:
- [BLOCKING] Detailed Design rule 17 and rule 46 (lines 405-410, 826; AC-26 lines 2095-2099): `act.whiff.light` and `act.whiff.heavy` are never mapped to acts or looks, and a burst that meets nothing has no stated sound.
- [RECOMMENDED] Edge Cases and rule 30 (lines 1515-1516, 553-554): a blow with no source and no place has no stated blow sound or placement.
- [RECOMMENDED] Rule 46 and Edge Cases (lines 848, 1544-1545): `hero.fall` carries `min_gap` 0.5 s while "a fall is never held back by a gap".
- [RECOMMENDED] Rule 11 and Edge Cases (lines 323-325, 1461-1462): a wind-up lengthened after its crest has begun has no stated outcome.
- [RECOMMENDED] AC-69 (lines 2292-2298): the bursts' timing against the one-second flash count is not stated, so "full, full, full and dim" is not independent of it.
- [RECOMMENDED] Rules 20 and 29, Interactions (lines 425, 533, 1095): how this system knows a blow was "taken on the shield" is not stated.
- [RECOMMENDED] Feel criterion 3 (lines 1909-1910): tests "from the side its sound comes from" while rule 12 says the look, not the side, tells four heroes apart.
- [RECOMMENDED] Rule 47, Feel Input Responsiveness (lines 910-911, 1839-1847): the 1.0 ms and latency figures have no criterion, split as ruling R14 asks.
- [RECOMMENDED] Rule 38 and Interactions (lines 688-690, 1096): ruling R24's reason word `fall` is not named as how a hard landing is recognised.
- [RECOMMENDED] Tuning Knobs (lines 1682, 1723): `edge_run_top` safe range starts at 130, below the constraint's 132.
- [RECOMMENDED] Rules 23 and 26 (lines 447, 480-487): `hit.immune`, a Tell, can never sound in a frame that also holds a glancing or better hit.
- none other.
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 2ec50f9eb1d03ddb7649670a55eaa0037f4e9c25
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 17d6434168d52c3ba0e196c30b243841207d1839
Reviewed-Content-Hash: design/gdd/conditions.md 81914657edae74751691c37d4d9009037cfb8003
Reviewed-Content-Hash: design/gdd/game-flow.md c5c7db758295ca2ff67d99b7bfe5b9fcfc358094
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 269e4611c4ed114d575d49c53c67a28a7cbfecc1
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 3f8530d7af7f5d4a09c8df5d0d02aa59235ae910
Reviewed-Content-Hash: design/gdd/interface-foundation.md 141a153d4eaa469ee54d2fb912099dd1da7d1fda
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317

### Full report (second review)

## Design Review: Combat Presentation and Feedback
Specialists consulted: none (lean, one independent reviewer). The three standing checks were applied by the reviewer: game design against Player Fantasy, systems (boundary values in every formula), QA (each criterion independently testable).
Re-review: Yes, prior verdict was NEEDS REVISION on 2026-12-12 (11 blocking). The freshness check printed CHANGED for the document and the registry, so the full review was run. All of the target (lines 1 to 2426) was read by ranges, every section, tables included. Nothing was left unread. The rulings file (R1 to R44) was read whole; Sound's rules 1a, 2, 5, 6, 8, 10, 16 to 19 and formula 5, Hits' rules 22 and 26, Game flow's rule 7, Hero actions' rule 28, HUD's table rows and Conditions' Visual/Audio rows were read by section for the cross-document facts.

### Completeness: 8/8 sections present (all 8 REQUIRED at workflow `full`)
`gdd-structure-check.sh` printed PRESENT: Overview, Player Fantasy, Detailed Rules (as `## Detailed Design`), Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. No ABSENT or PLACEHOLDER. Each section was read and holds real content (54 rules, 10 formulas, 81 criteria AC-01 to AC-81 with AC-73, AC-78 to AC-81 added).

### Dependency Graph
All written dependencies exist on disk: 8 Hero actions, 9 Hits, 10 Conditions, 12 Creature behaviour, 13 Creature roster, 7 Heroes and party, 30 HUD, 29 Interface foundation, 36 Sound, 6 Game flow, 2 Party movement, 1 Input, game-concept, art bible. Not yet written and marked `*`: 4 Period rendering, 5 Interaction, 11 Spells, 28 Settings, 32 Hero menus, 42 Accessibility options; this is correct under ruling R15 (thirteen documents exist) and the Interactions table says what is needed of each. Bidirectional check: HUD (rule 4 row, its Dependencies row 31), Interface foundation (row 31), Conditions (Visual/Audio changed by rules 42 to 45), Roster (`stuff`), Hero actions (`look`, line 1622), Sound (rules 1a, 8) each name system 31. The index row 31 lists 14 dependencies and the document's closing paragraph of Dependencies matches it.

### Registry Values
62 entries are owned by this document (formulas `windup_sound_parts` to `piece_share`; constants `onset_len` to `bright_cover_max`). The whole-document search used the act names, `rank`, `standing`, `tell_min`, `tells_at_once`, `wind_up_min`, `bar_rest`, `marks_shown`, `plate_reel_time`, `account_keep`, `edge_margin`, `msg_stack_max`, `map_slot`, `min_target`, `view_fov` and `flash_max`, and the new figures; each hit was compared. No conflicts. Specifically: `act_plod_smash` half-angle 50° (the document now says 100° across, 3.4 m); `act_cut` 0.45, `act_hew` 1.1, `act_stand_over` 0.25 with hold 1.5 (the document's AC-29 says 1.5 s; the first review's note of 3.0 was the old value); `edge_mark_place` expression now carries `ahead_dead` and `[130, 440]`; `rank_pitch` `[0.5, 1.0]`; `piece_share` `[1, 15]`; `bright_full` note "5.75 m" and the four cover figures agree with formula 9, which I recomputed (2.37 d² picture: 3.2%, 16.9%, 23.0%, 33.1%); `cond_fx_period` note "only this timer drips" agrees. `view_fov` 60 (range 50 to 75) is Party movement's rule 19; `flash_max` 3 is Interface foundation's; neither has its own registry entry, and the document cites them as owned elsewhere. Formula by formula, I recomputed every worked example (formulas 1 to 10, the Yardstick, AC-14, AC-41, AC-42, AC-46, AC-55, AC-66, AC-69, AC-79) and all agree.

### Required Before Implementation
1. **Which whiff sound an act makes. Rule 17, lines 405-410; rule 46 row at line 826; rule 16 lines 391-403; AC-26 lines 2095-2099.** Rule 17: "the whiff sound plays in place of any hit sound: `act.whiff.light` or `act.whiff.heavy`". Nothing says which acts are light and which heavy. The look table (rule 9) names seven looks; Hero actions' announcement carries only "whether it was a whiff" and the act's `id` (its rule 28), and its Visual/Audio table says only "2: light and heavy". A reach or a burst may whiff (rule 17 says "a reach or a burst that met nothing"): `cut`, `hew`, `sweep` and `rap` are reaches, `kindle` is a burst. So a programmer must guess whether `sweep` (wide) and `rap` (staff) are light or heavy, and what `kindle` that meets nothing plays (`act.whiff.*`, or only `act.cast.release`, or `burst.fire`). Rule 16 also never says when `burst.fire` (rule 46, Action, "16") is asked for: at the release, only when the burst goes off, or also when it whiffs. AC-26 tests only `hew` (heavy) and a spent arrow, so any mapping for the other four passes. Fix: add a column to rule 9's table, "Whiff", with `light` for `swing_light` and `staff` and `heavy` for `swing_heavy` and `swing_wide`, or whatever is intended, and "none, the release sound only" for `bow` and `ward`; say in rule 16 that `burst.fire` is asked for in the frame the burst goes off, and whether a burst that meets nothing plays a whiff cue in its place or beside it; extend AC-26 to one act of each look. [game-designer, sound-designer]

### Recommended Revisions
1. **A blow with no source has no sound outcome. Edge Cases lines 1515-1516; rule 30 lines 553-554.** The edge case lists "a fall, a condition, a trap with no place" as blows with no source and gives only the edge mark and the kick. Rule 30 says `party.blow.*` is "placed at the one who struck", which a place-less trap does not have, and Sound's Placement (rule 10) needs a source or a position. Say the sound is Party-placed (Sound's table: "the party as one body"), or that none plays. [sound-designer]
2. **`hero.fall` `min_gap` against "never held back". Rule 46 line 848; Edge Cases lines 1544-1545; rule 36.** `hero.fall` carries "1; 0.5 s" (Sound's rule 16 drops a request inside `min_gap`), while the edge case says "A fall is never held back by a gap". A second hero who falls 0.2 s after the first gets her line but no `hero.fall`, and the document does not say so. This system already makes "one `hero.fall`" for a frame, so set the definition's `min_gap` to 0 and keep `max_instances` 1, or say the second is dropped. [systems]
3. **A wind-up lengthened after its crest has begun. Rule 11 lines 323-325; Edge Cases lines 1461-1462; AC-17.** "If that time is already past, the crest is skipped" is read by AC-17 as the crest's new start. If the crest is already playing when Hero actions or a condition lengthens the wind-up, the crest cannot be moved later, and no rule says whether it is cut, finished early, or whether the release sound comes early. State it (finish the crest, release sound at the new release, or cut the crest and re-enter a second one). [systems]
4. **AC-69 mixes two judgements. Lines 2292-2298.** The bursts at 16, 7, 6 and 5 m are judged "full, full, full and dim" by cover, but each also needs `bright_frames` below `flash_max`; the criterion does not say they begin apart or that the count is 0 when each is judged, so a tester who starts them in one second sees the fourth go dim for the wrong reason. Say each burst is judged with `bright_frames` 0. [qa]
5. **How "taken on the shield" is known. Rules 20 and 29 lines 425 and 533; Interactions line 1095.** Hits' "strike resolved" carries `turned` but no "covered" (its rule 26); the only record of cover is Hero actions' hand state (Holding the `cover` act) which "any system may ask" (its rule 28). The Interactions row for Hero actions does not list that ask. State the test ("the struck hero's hand is Holding `stand_over`") and add the row, so the hollow mark, `ward.blow` and AC-29 and AC-45 can be built one way. [ux-designer]
6. **Feel criterion 3 tests the thing rule 12 gave up. Lines 1909-1910 against 349-353.** "With the plates covered... say which hero's act is winding up, from the side its sound comes from." Rule 12 now says the side "only lean[s]" and the look chiefly tells the four apart. Reword to "from its sound" so a pass can come from look and side together, or the criterion fails for the reason rule 12 already gave. This answers the first review's Recommended 9 in the rule but not in the criterion. [game-designer]
7. **Performance and latency figures have no criterion (ruling R14). Rule 47 lines 910-911; Input Responsiveness lines 1839-1847.** "At most `fx_frame_ms`, 1.0 ms ... on the machine the game is tuned for", and 16 ms and 50 ms rows. No AC states them. Add one machine-independent criterion (for example, pieces alive never above `fx_piece_max` after rule 47, hit effects never above `hit_fx_max`; AC-65 covers part) and one ADVISORY criterion for the time figures, "until the reference machine is named in the Milestone 1 architecture record (performance budget)". [qa]
8. **Ruling R24's reason word is not used. Rule 38 lines 688-690; Interactions line 1096.** R24 says rules 25, 26, 28 and 38 and the Interactions row read the place and the reason word `fall`. Rules 25 to 28 name the place; rule 38 says "a fall that costs health (Hits' fall harm)", without saying it is recognised by the strike's reason word, and the Hits row lists "the place and the source" and not the reason. Name it in both. [systems]
9. **`edge_run_top` range against its own constraint. Lines 1682 and 1723; registry `edge_run_top` safe range 130 to 180.** The constraint says `edge_run_top` ≥ `edge_margin` + `msg_stack_max` + 4 = 132; the knob's safe range starts at 130, so 130 and 131 are "safe" and break the constraint. The knob row, formula 3's variable table (130–180) and the registry should read 132–180 (output range 132 to 440). AC-76 (120 is refused) is unaffected. Other document: `design/registry/entities.yaml` `edge_run_top` and `edge_mark_place` output range. [ux-designer]
10. **A Tell that cannot sound. Rules 23 and 26 lines 447 and 480-487.** Rule 26 orders the one hit sound "telling, then solid, then turned, then glancing, then without effect"; `hit.immune` is a Tell (it teaches that a blow does nothing), but in a sweep that also lands a glancing blow on another creature it is never asked for, and only the pale puff shows. That may be intended; say so, or let `hit.immune` sound beside the cleanest hit when no other hit of the frame is without effect. [game-designer]

### Specialist Disagreements
None; no specialists were run in lean mode.

### Nice-to-Have
1. The Overview's "Decisions taken here that the owner has not seen" lists eight; the header (line 8), the Open Questions and the systems index count nine. The ninth, heroes cry out (rule 31), is missing from the Overview's list.
2. Rule 6 still says nothing is drawn "under a creature", while rules 40 and 42 put dust and a darkened patch on the ground under one; the ring's edge case settles the ring only. Say once that marks that belong to a place or an event are not "on" a creature.
3. The poison's dark spots (2 s, line 767) and the heal gap (0.5 s, line 683) are fixed in the text and are not Tuning Knobs. Whether the spots count toward Conditions' "at most 8 pieces to a creature": at `cond_fx_pieces` 4 and `cond_fx_period` 1 s, drops plus spots can pass 8.
4. Rule 23 layers `stuff.*` under each hit sound, but AC-31 checks the layer only for the first three rows; `hit.turned` should layer `stuff.grit` (rule 24) and `hit.immune` nothing. Say so in the criterion.
5. Edge Cases line 1558 says an option turned Off mid-moment runs out "at most 0.4 s", but `fall_slow`'s safe length reaches 0.6 s.
6. The Quick reference says Layer `Presentation`; the systems index Category is UI.
7. Rule 29's "a blow that fell on all puts one on each side" is true only within `ahead_dead` of ahead or behind (formula 3 and AC-42 are right); a clause ("then") would stop a reader taking it for every blow on all four.
8. The stamp's ring is 12 cards over a 10 m radius (about 5 m apart); the Open Question on the look test covers it, but the Visual/Audio table could say the ring is drawn clear of the party.
9. The States table's Held row says "No new effect begins" while rule 37 lets `hero.rise` and the rise line sound under a menu; add "except the Interface cues of rule 37".

### First review's blocking items

| # | First review's item | Status | Where |
|---|---|---|---|
| 1 | Wind-up sound not re-timed in a slowed world | ANSWERED | Rule 11 (lines 326-332) and rule 48 (929-937): a running wind-up sound plays at world speed; rule 46 (888-892) sets `follows_world_speed` yes on the four wind-up names; Edge Cases 1488-1494; AC-77 (2329-2336). Ruling R20, R25 and Sound's rule 8 agree. |
| 2 | `hero.fall` in Interface cannot lower the mix | ANSWERED | Rule 36 (654-659) and rule 46 (883-887) now say lowering follows importance (R9); Sound's rule 19 and formula 5 say the same ("`hero.fall`, Critical, gives the room its 10 dB"). `interface_voices` raised to 6 in Sound and the registry. |
| 3 | Rule 8 order contradicts rule 46; AC-10 unpassable | ANSWERED | Rule 8 (217-251) split into the drawing-budget order and the ear's order by importance, which matches rule 46 row by row (I checked every sound); AC-10 (2030-2036) rewritten against rule 47. |
| 4 | Counts 30 and 131 | ANSWERED | Rule 46 counting rule (866-882): 142 definitions, 34 Critical or Tell (1 + 33), the 34 listed by name; I recounted both from the table. AC-04 (2008), AC-64 (2269), Visual/Audio (1796), UI (1944) and the index agree. |
| 5 | Creature fan 50° against half-angle 50° | ANSWERED | Rule 40 (735-738), Yardstick (1450), AC-58 (2239-2244): 100° across, 3.4 m, 5 cards 25° apart. |
| 6 | Bright cover undefined, figures wrong | ANSWERED | Formula 9 (1385, 1395, 1408-1413) defines cover; the figures recompute; AC-69 (2292-2298) and the registry note agree. (Recommended 4 above is a smaller point about AC-69's timing.) |
| 7 | Poison drip on two clocks | ANSWERED | Rule 42 (767) and rule 44 (798-803): only the timer drips; Edge Case 1586-1587; constraint 1734; AC-60 (2248-2254) gives 0.0, 1.5 and 3.0 s, 9 pieces. |
| 8 | "The ear gets one" cannot come from `min_gap` | ANSWERED | Rule 26 (480-487): this system asks for one hit sound a frame; AC-37 (2140-2145) checks `hit.telling` alone and `party.blow.telling` alone. |
| 9 | A hard landing's cries have no outcome | ANSWERED | Rule 31 (575-576), formula 5 (1269-1273), rule 38 (688-690) and AC-55 (2226-2229). |
| 10 | Rule 2 and AC-02 against the slow | ANSWERED | Rule 2 (154-163) names the slowed moments as the one exception; AC-02 (2000-2004) runs with them Off; AC-78 (2337-2342) covers On. |
| 11 | Formula 3's `side` ignores `ahead_dead` | ANSWERED | Formula 3 (1214, 1224, 1235-1237); registry `edge_mark_place` carries the same expression; AC-42 (2164-2168) recomputed: 142 left, 314 right barbed, 140 both. |

Eleven of eleven are answered. The first review's nine Recommended items were each taken up (kick direction, villains, per-source limits, output ranges, `edge_max`, formula 8, shielded blow from behind, ring cards, telling four heroes apart) apart from the Feel criterion in Recommended 6 above.

### Phase 3 checks
- Game design: the Player Fantasy passage is delivered by the rules. The wind-up sound built to length, the lock knock, the open sound, the placed whiff and the edge mark carry "fight by ear and from the corner of my eye", and the slow is held rare by `slow_gap` against the stated dislike of hit-stop. The softer points are the document's own Open Questions (a muted game; four heroes by ear), both flagged. Pillars 2, 4 and 5 are not contradicted.
- Systems: boundary values were put into every formula. Formula 1 at windup 0.10 to 10 and pitch 0.5 to 1 (crest_from stays within 0 to `crest_lead`); formula 2 at slot_step 0.5 (±0.75); formula 3 at frame_h 360 to 480 and the knob corners (130 to 440; run never negative); formula 6 at the corner (48 units); formula 7 at ranks 1 to 10; formula 8 at the corners (0.9 s, 50%); formula 9 at d ≤ r and r = 0 (r = 0 with d = 0 is undefined, but a zero-radius effect is not a bright one); formula 10 at room 0 (given 1). None goes degenerate inside its stated range.
- QA: 81 criteria; each names a rule and a type. The ones that mix judgements are noted in Recommended 4; AC-05, AC-70 and AC-32 rest on a lead's reading of pictures, as the document says.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). Seventeen dependencies (twelve written), ten formulas, 54 rules, 142 sound definitions over about 150 recordings, four options, two interface pieces, a drawing budget needing an architecture decision, and the slowed moment's contract with Game flow and Sound.

### Verdict: NEEDS REVISION
One blocking item, a local edit (a table column and two sentences). Nothing needs the design to change. With item 1 fixed the document has no blocking item left, and the ten recommended items can be taken at the same time or left to the combat room.

### Other documents
- `design/registry/entities.yaml`: `edge_run_top` safe range 132 to 180 and `edge_mark_place` output range 132 to 440 (Recommended 9); nothing else.
- `design/gdd/hero-actions.md`: its Visual/Audio line "Whiff sounds: 2: light and heavy" (line 1427) and "The first room has 6 looks" (line 1426; this document has 7 with `ward`) are left unchanged by this review; the whiff mapping lives in this document (Required 1).
- `design/gdd/hits-damage-and-defence.md`: none. `design/gdd/sound-playback-and-mix.md`: none.

### Could not check
- The sound of anything: whether a body cut at any length sounds like one gesture, whether two crests can be told apart in a crowd, whether a world-speed wind-up sounds right slowed to a quarter, and whether 0.3 of pan plus the look separates four heroes. They are listening tests that the document leaves open.
- `design/art/art-bible.md` was not read; its claims (the Effects line, section 5, the amendment of 2026-12-10) were taken as stated.
- `design/gdd/creature-behaviour.md`, `heroes-and-party.md` and `input-and-bindings.md` were not read for this review (they are not stamped above); the claims this document makes about them (rule 39's announcements, slots and voice sets, rule 20 vibration) were taken as stated and, for Creature behaviour and Heroes and party, as the first review found them.
- Whether Godot 4.7.2 can draw the pieces and cards within 1.0 ms: no figure for a reference machine exists (Recommended 7).

## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 4
Summary: This entry is a closing check. The diff since ace58a1 was read in full and every section it touches (rules 9, 10a, 16, 17, 20, 23, 29, 36 to 38, 43, 46, 49, 51, formulas 3, 7, 9, 9a, Edge Cases, Dependencies, Tuning Knobs, Visual/Audio, Feel criteria, Acceptance Criteria AC-26 to AC-90, Open Questions) was re-read whole; untouched sections stand on the second review. The one blocking item (the whiff mapping) is answered by rule 9's table, rules 16 and 17 and AC-26. Rulings R48, R58, R65, R66, R67, R70, R77 and R78 are carried as ruled; rule 10a, rule 49, formulas 9 and 9a, the registry's light entries and AC-86 to AC-89 agree with each other (I recomputed the rise and fade steps at 60 and 10 frames a second, and the dim share 0.3).
Prior verdict resolved: Yes (1 of 1 blocking item answered)
Findings:
- [RECOMMENDED] AC-70 (rule 49): still says the dim form is "no brighter than the scene round it"; rule 49 now says "taken as that scene is without the effect's own light", and a dim burst keeps a light of 0.3. Add the same words to the criterion.
- [RECOMMENDED] AC-87 and AC-89: each has a clause about the light the party carries, which 11 Spells and schools owns and has not written. AC-89's clause lacks AC-87's "if there is one"; mark both as untestable until a stand-in exists.
- [RECOMMENDED] Formula 9a: `dt` range 0 to 0.1 s, but Game flow's `max_world_step` allows up to 0.20 s. The `min(..., 0.5)` keeps the result right; widen the stated range.
- [RECOMMENDED] Rule 46 (R58, R70): names that sound for one hero and take Sound's default `min_gap` 0.05 s (`act.<look>.release` for two heroes of one look, `act.whiff.*`, `act.fizzle`, `hero.attr_raised`) lose the second of two in one frame; say so or state `min_gap` 0 for them.
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md a9b19fb52ae64ba32b15c086c88fa573313ddbda
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 7733e1e446ae8652d6ea6a433b9f544f93c23c0e
Reviewed-Content-Hash: design/gdd/hero-actions.md 177c03e3580ce23d0c6e83fcf53325be057664cc

## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 1
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches (rules 7, 10a, 14, 15, 34, 40, 46, 49, 51, formula 9 and 9a, Tuning Knobs, Visual/Audio, Game Feel, AC-08, AC-09, AC-09a, AC-51, AC-58, AC-70, AC-85 to AC-91, Open Questions) was re-read whole; untouched sections stand on the earlier reviews. Rulings R79, R80, R83 and R89 are carried as ruled, the structure check shows 8 of 8 sections, and the registry's `fx_fade_out`, `shadow_min` and `fx_lights_max` agree with the knob rows.
Prior verdict resolved: Yes (4 of 4 recommended revisions of the closing check applied: AC-70, the party-light clauses of AC-87 and AC-89, `dt` to 0.2 s, and `min_gap` 0 on the five further per-hero names with AC-85)
Findings:
- [RECOMMENDED] Rule 49 and formula 9a: the tell case of R79 drops a card to its dim form frame by frame, but formula 9a says a light's peak is worked once as its carrier begins; say whether a card dimmed over a tell also lowers its light to `light_dim_share` (AC-91 tests the card only).
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md eb0f86a381f1c372ebdf5e808a3840ae64dd5dc1
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1
Reviewed-Content-Hash: design/gdd/hud.md 6f029dd62ff5d954e59ad03a94db05bc52ffc3fc

## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 1 | Recommended: 0
Summary: Read the diff from 7981e1a to 2754054 of this document (rule 49, formula 9a, AC-91) and the formula's variable table and example beside it; everything else stands on the earlier reviews. The point raised at the confirming check is settled in the formula line, rule 49 and AC-91, but the variable table still says the opposite.
Prior verdict resolved: Yes
Findings:
- [BLOCKING] Formula 9a, variable table, `light_peak` row (line 1623): "Worked once, as the carrier begins ... a change of the option is followed by the carriers that begin after it" contradicts the formula line (1611) and rule 49, which now work the peak again in each frame in which the tell case changes the carrier's form. Fix: reword the row to "worked as the carrier begins, and again in each frame in which rule 49's case of a tell changes its form; a change of the option is followed only by carriers that begin after it".
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 792b4ae887a4d965ddbf66e870389aa106148287
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/gdd/hud.md 7563d4d9f605065d5eaf76dd3e3c7bad944b99d3

## Review — 2026-12-12 (last stamp, after the light_peak row) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: Only the `light_peak` row of formula 9a's variable table changed since my last entry (diff 2754054 to 1598697, one row). It now agrees with the formula line, rule 49 and AC-91; everything else stands on the earlier reviews.
Prior verdict resolved: Yes (1 of 1)
Findings:
- none
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 058c2f9c612d201e6729b5622ca0056981820399
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/gdd/hud.md 7563d4d9f605065d5eaf76dd3e3c7bad944b99d3

## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: Read the diff of this document and of the registry from 1598697 to 7f95b04, after the third cross-document check and ruling R91: the header line, `canvas_h` in formulas 3 and 6, `light_from` in formula 9a (AC-91's figures recomputed: 0.61 s at a share of 0.3, out by 0.7 s at 0), and the `hero.stagger` row. Everything else stands on the earlier reviews; the related documents stamped below record that today's cross-document check covered them, not that I re-read them whole.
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
Scope signal: as before
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: Read the diff of this document and of the registry from 7f95b04 to f792e54, after the fourth cross-document check and rulings R92 to R95: rule 28, formula 4 (`chip_look`), AC-39, rule 29, rule 46 caption keys, the `edge_run_foot` check (8 + 18 + 4 = 30) and AC-43 (six lines ending at 156 agrees with the HUD's rule 6). Registry entries `harm_chip` and `edge_run_foot` agree; structure check 8/8. Everything else stands on the earlier reviews; related documents are stamped as covered by today's cross-document check, not re-read whole.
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
Scope signal: as before
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R98 carried into this document what the last architecture records settled. In Combat presentation and feedback, rule 23 now says the flinch pose is laid over the act the creature is in and never replaces it, that its size is the quality of the blow that staggered (carried in Creature behaviour's view), and that a solid blow that does not stagger shows no flinch. Rule 46 now says this document asks Sound to play a creature's footfalls, using the step sound of the ground kind under the creature, placed at the creature, so no sound definition is added. No value in the registry changed. The verdict of the previous entry stands.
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
Scope signal: as before
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R99 carried into this document what the architecture review settled. In Combat presentation and feedback, rule 48 now says a slowed moment asked for in a frame begins with the next frame's world step and formula 8's length counts from there (point 3), and rule 10a and the Dependencies row for the rendering record say every place has one sun and at most eight lights without shadows (point 4). Point 12 corrected formula 6 to use the tangent, `kick_units = tan(kick) / tan(view_fov / 2) x canvas_h / 2`, with the `kick_units` range, Output Range, example, boundaries and the solid blow's yardstick row corrected from it; the kick's angle is still the rule. The words of AC-48 changed (now about 3.3 units; the angles it tests are unchanged). No value in the registry changed. The verdict of the previous entry stands.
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
Scope signal: as before
Specialists: none (stamp after a cross-document ruling; the change was checked by an independent reviewer, not a new review pass of the whole document)
Blocking items: 0 | Recommended: 0
Summary: Ruling R100 carried into this document what the owner's look test settled. Rule 10a: a look's light starts at `light_start_share` of its peak (1.0 for the burst of fire) in its carrier's first frame when the carrier is drawn at full, and beside a dim carrier and under Dimmed it starts at 0 and takes `light_rise`; one carrier has one light, which stands toward the eye by the rendering record's `light_stand_off`; proposed and waiting for the owner's eye, the carried light's strength follows one less the party's sun share, eased over `carried_light_ease` (0.35 s). Rules 23 and 24: pieces and soft cards are thrown at every distance and beside every form, a soft card lives `soft_card_life` (0.3 s), and `scale` throws the dry dust card on a telling blow. Rule 49 and formula 9: pieces and soft cards are never bright, a turned blow's sparks excepted, and a soft card covers at most `soft_card_cover` (0.5). Formula 9a, the Tuning Knobs, the Dependencies rows and the Edge Cases follow. AC-08, AC-31, AC-36, AC-69, AC-86, AC-89 and AC-91 changed and AC-92 was added. An independent reviewer who did not write the change checked it against the ruling (NEEDS REVISION: five blocking faults and fifteen recommended, all carried in, the stricter start for a dim burst's light among them) and then confirmed the fixes (APPROVED, with seven small corrections, all applied). The registry gained `light_start_share`, `soft_card_life`, `soft_card_cover` and `carried_light_ease`, and the notes of `light_rise`, `bright_full` and `piece_life` changed; no older value changed. The verdict of the previous entry stands.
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
