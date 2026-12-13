# Review Log: Hero Actions

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 2 | Recommended: 9
Summary: A thorough, well-sourced document. All 8 required sections are present, every number I recomputed (formulas 1 to 6, the yardstick, AC-26, AC-41, AC-44, AC-48) is right, and no value conflicts with the registry or with the heroes, hits, conditions, input, game-flow or movement documents. Two things stop it being handed over as written: the order between a hero's release and a blow or a fall landing in the same frame is left undecided (and has no criterion), and AC-54 cannot be passed or failed. Several test criteria and cross-references also need tightening.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design, rule 29 (line 618) and Edge Cases (line 1058): the outcome when a hero's release and a stagger or "hero down" fall in the same frame depends on an order between systems 8 and 12/9 that is "not decided" (Open Questions line 1866; QA note line 1826); no criterion covers it.
- [BLOCKING] Acceptance Criteria, AC-54 (line 1803): "no more than 0.1 ms ... NOT ASSESSED: the project has no reference machine yet" cannot be passed or failed.
- [RECOMMENDED] Detailed Design, rule 31 (line 635) and rule 11 (line 321): the eight rows give no `look`, so "each passes rule 11" (AC-48) cannot be checked from this document; the defaults of fields the table leaves out (wards, reach height band) are not stated.
- [RECOMMENDED] Cross-References (lines 1471, 1472) and Open Questions (lines 1855, 1857): 12, 13 and 30 are called "not yet written" and "when each is designed", but all three exist; Dependencies has no row for 13, which reads the eight acts' figures.
- [RECOMMENDED] AC-33 (line 1677): lays Dazed on a hero with no blow behind it, which Conditions rule 15 refuses; AC-07 (line 1527) rides on a "harm 0" blow whose quality roll Hits rule 17 does not clearly make.
- [RECOMMENDED] AC-25 (line 1622): the four test blows have no jolt, so a default blow breaks the hold on the first one and the criterion cannot be passed deterministically.
- [RECOMMENDED] AC-51 (line 1788), AC-52 (line 1793) and Feel Acceptance Criteria (line 1376): "or" makes the first pass on any one of three responses; "can still be told apart" and "about as well" have no measure.
- [RECOMMENDED] Formulas, formula 1 (line 800): Output Range "-12 to 88" holds only at `haste_per_edge` 4; across the stated knob range 2 to 6 it is -18 to 132 (the registry's `haste_base` output_range repeats the narrow figure).
- [RECOMMENDED] Tuning Knobs (lines 1180, 1187): `recovery_max` (up to 8.0) can exceed `recovery_cap` (down to 6.0), so a legal row can be silently cut by the cap.
- [RECOMMENDED] Player Fantasy, "The answer in time" (line 108), with rule 31 `stand_over` (line 638): a 3.0 s hold at 70% uptime means the shield is up whenever it was begun early, so the moment the fantasy promises is not delivered by these numbers alone.
Reviewed-Content-Hash: design/gdd/hero-actions.md 2c0bc206ae3e9548ba2b934391e7fc683f3988e4
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 53643fa7b230810f8cb4b1a777fca1418412af43
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 4374a2cec94eda9fcb3b325e88ceba2f0dd08175
Reviewed-Content-Hash: design/gdd/conditions.md 56e116782a612e2308b8d0b31a28b8959a96f423
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 523ca167086efb8abf5e03de9dd7818499680b97
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md bbd94acc0640cd6dce0d77e79a10e7be7576aef4
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3cd312dcd4b34d2bc1e423ca28c5995482deafed
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8
Reviewed-Content-Hash: design/gdd/creature-behaviour.md c8c4f9982667edb49dc7a30166b42f982f3caadc
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 7e6e3b2c50867a75c227a8aba62ac4ed766373ca
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md f9792de3a96b4c3c4c3bbe05fa8a73eb90306cca

### Full report

## Design Review: Hero Actions
Specialists consulted: none (lean mode, one independent reviewer). The three standing checks were applied by the reviewer: game design (does it deliver the Player Fantasy), systems (boundary values in every formula), QA (is each criterion independently testable).
Re-review: No — first review (no earlier log existed)

All 1,874 lines were read, in ranges by heading: Summary, Overview, Player Fantasy, all 31 rules, States and Transitions, Interactions, all six formulas with the yardstick and loops, Edge Cases, Dependencies, Tuning Knobs, Visual/Audio, Game Feel, UI, Cross-References, all 54 acceptance criteria and Open Questions. Nothing was left unread.

Lines marked as the owner's decision (rule 5 first row and rule 9 "unready Heroes can't be picked", 2026-12-08; the 2026-12-12 ruling that heroes are never open) were not reviewed. Everything else was decided by the authoring agent, and the header says no one else has read it.

### Completeness: 8/8 sections present (all required at `full`)
`gdd-structure-check.sh` printed PRESENT for Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs and Acceptance Criteria; nothing ABSENT or PLACEHOLDER. Each section was read and none is an empty heading. Game Feel, UI Requirements, Visual/Audio and Cross-References are present as well.

### Dependency Graph
- ok 1 Input and bindings: `input-and-bindings.md` exists
- ok 2 Party movement and camera: `party-movement-and-camera.md` exists
- ok 6 Game flow: `game-flow.md` exists
- ok 7 Heroes and party: `heroes-and-party.md` exists
- ok 9 Hits, damage and defence: `hits-damage-and-defence.md` exists
- ok 10 Conditions: `conditions.md` exists
- ok 29 Interface foundation, 36 Sound playback and mix: both exist
- ok 12 Creature behaviour, 13 Creature roster and threat reading, 30 HUD, 31 Combat presentation and feedback: all four exist. The document calls 12, 13 and 30 "not yet written" in Cross-References (lines 1471, 1472): stale, see Recommended 2.
- NOT FOUND (not yet written, and the document says so): 11 Spells and schools, 17 Villain encounters, 18 Skills and masters, 22 Items, equipment and inventory, 26 World state and object identity, 27 Save and load, 32 Hero menus, 41 Onboarding. None is a hard dependency of this system; 11, 18 and 22 depend on it.
- Bidirectional: the heroes, hits, conditions, input, game-flow, movement, HUD, combat-presentation and creature-behaviour documents each name system 8 back, and the interface-foundation `act.` group row names Hero actions (line 585). The systems index row 8 lists 1, 2, 7, 9, 10, matching the document; the extra dependencies (6, 29, and 12/32 depending on it) are declared as proposed in the document's closing paragraph.

### Registry Values
Searched the whole document once for all 332 registry entry names, each `_` written as `[_ ]`, case-insensitive: 140 lines printed. The matches are the document's own entries (the eight `act_*` rows, `haste_*`, `press_memory`, `recovery_*`, `rise_time`, `menu_use_*`, `wind_up_*`, `act_hold_max`, `feet_scale_min`, `max_act_definitions`, the six formulas) and the borrowed ones (`party_size` 4, `walk_speed_base` 5.0, `walk_speed_min` 1.5, `hero_bar_time_max` 8.0, `stagger_rest` 1.5, `max_shots`, `attr_baseline`, `attr_step`, `might_per_edge`, `hero_footing`, `bar_rest`, `max_world_step`, `sound_start_ms` 50). The words "harm", "standing", "heard" and "lean" also matched common prose and were checked in place.
- Conflicts: none. Each `act_*` figure (wind-up, hold, recovery, mana, feet, shape numbers, harm range, jolt, push, lean, receivers) agrees with the registry notes. Borrowed values agree with their owners. Hero values used in the examples agree with Heroes and party: Quickness 9, 10, 17, 12 for Aldith, Corm, Wenna and Tobin; Tobin's 66 mana; Aldith's 108 health; and the starting-kit footing of 45 and 30 (Hits rule 24).
- One registry figure is too narrow, and it is the document's own: `haste_base` output_range [-12, 88] (Recommended 6).

### Required Before Implementation
1. **Rule 29 and Edge Cases leave the same-frame order of a release against a stagger, a Down or a blow undecided.**
   Where: Detailed Design, rule 29, line 618 ("has released if the release came first in that frame's order, and is broken if the blow did"); Edge Cases, "Breaking, barring, Down", line 1058; the QA note at line 1826 ("no criterion: the order ... is not decided"); Open Questions line 1866.
   What is wrong: the rule's outcome is "whichever came first", and nothing says which comes first. Hits rule 27 resolves "all strikes issued in one frame ... in the order they were issued", so it is the order in which systems 8 and 12 issue their strikes that decides it. Two programmers will pick different orders, and the choice is the heart of Pillar 4: whether a wind-up that ends on the very frame a heavy blow lands is lost. The Open Question files it under "NOT SOURCEABLE" (the engine's input and physics order), but that covers only how the order is built. Which side wins a tie is a design choice that needs no engine fact. Hits rule 27 also lets a strike issued in a frame "still resolve if its striker goes down earlier in that same frame", which the document's "Down before the release means no release" (rules 20 and 22) does not obviously match for a hero.
   Fix: decide the tie in rule 29 in one line, and carry it into Hits rule 27 and Creature behaviour. A suggested rule: in each frame all hero clocks advance and all hero releases are issued first, then creature acts and strikes; a stagger or Down that arrives later in the frame therefore finds the hero already released. Then add an Integration AC (with Hits, damage and defence): a hero's wind-up ends in the same frame as a creature's blow that would stagger them; the strike is issued, no "act broken" is announced, and the hero is then staggered. Keep the engine-ordering question open only for how that order is built.
   Other documents: `design/gdd/hits-damage-and-defence.md` rule 27 and `design/gdd/creature-behaviour.md` (its time and order rule) must state the same order.
2. **AC-54 cannot be passed or failed.**
   Where: Acceptance Criteria, AC-54, line 1803 ("no more than 0.1 ms ... NOT ASSESSED: the project has no reference machine yet"), repeated at Open Questions line 1867.
   What is wrong: a criterion with no machine to measure on has no outcome; it is listed under Acceptance Criteria as if it were one. The document flags it honestly, but the standard is that each criterion can be passed or failed by a QA tester.
   Fix: either move it out of Acceptance Criteria into Open Questions (where line 1867 already holds it), or restate it so it can be run today: "GIVEN four heroes in acts and eight presses in one frame, THEN this system makes no allocation in the frame and visits each hero once (a counter in the test), and the time is recorded in `production/qa/evidence/` for the technical director to set a budget from". Whichever is chosen, drop "NOT ASSESSED" from the criterion line.

### Recommended Revisions
1. **Rule 31 gives no `look`, and leaves some field defaults unsaid.** Rule 11 (line 321) makes `look` a field "from 31's list", and AC-48 (line 1771) says "each passes rule 11", but the eight rows in rule 31 (lines 635 to 657) do not carry it; the mapping lives only in `combat-presentation-and-feedback.md` rule 9 (line 246: `cut` is `swing_light`, `hew` is `swing_heavy`, `sweep` is `swing_wide`, `rap` is `staff`, `loose` and `hamstring` are `bow`, `kindle` is `cast`, `stand_over` is `ward`). Add a `look` column to the first table and `name_key` as `act.<id>.name`. State that a strike field the table omits takes Hits rule 5 and 7 defaults (ignores wards: no; reach height band 0 to 2.2 m; push 0), so the "Else" column lists only exceptions.
2. **Stale cross-references.** Lines 1471 and 1472 call 12, 13 and 30 "not yet written", and Open Questions lines 1855 and 1857 defer to "when each is designed"; all three exist, and Dependencies (line 1154) already cites Creature behaviour's document. `creature-behaviour.md` lines 1136 to 1152 already tabulate the eight wind-ups against creature openings, which answers part of line 1857. Update these rows. Add a Dependencies row for 13 Creature roster and threat reading: it reads every act's harm range, jolt and wind-up (`creature-roster-and-threat-reading.md` lines 901 to 906) and is a `referenced_by` of the `act_*` registry entries.
3. **AC-33 and AC-07 as written conflict with, or lean on, another document.** AC-33 (line 1677) says "Dazed is laid on him at rank 1 for 3.0 s" with no blow behind it; Conditions rule 15 refuses a `no_acts` condition on a hero unless it rides on a reach, shot or burst. Say "laid by a solid reach blow", as AC-07 does. AC-07 (line 1527) uses "a solid reach blow of harm 0"; Hits rule 17 says a blow whose high harm is 0 "skips these steps", which includes the quality step, so whether it is solid is unclear. Use a harm of 1 to 2.
4. **AC-25 has no jolt on its test blows (line 1622).** Aldith's footing is 45; a default blow of jolt 70 staggers her on the first of the four, breaks the hold, and the other three then fall where chance puts them. Add "each of jolt 0".
5. **Three criteria need a measure.** AC-51 (line 1788) passes if "the plate's shape, the portrait or the wind-up sound has changed within 3 frames": change "or" to "and" (Visual/Audio line 1260 requires all three). AC-52 (line 1793) "can still be told apart": define it, for example "no two shapes share an outline and every pair differs in more than 20% of their pixels once greyed". Feel criterion "do about as well as each other" (line 1376) needs a bound, for example "within 15 percentage points on the first measure".
6. **Formula 1's Output Range is correct only at the first value.** Line 800 gives "-12 to 88 before the stat's limits"; with `haste_per_edge` at the 6 allowed by its range and edge -3 to 22 (line 798) it is -18 to 132. State the range at both ends, or say "at the first value of 4". The registry entry `haste_base` (output_range [-12, 88]) needs the same edit.
7. **Two knob ranges can contradict.** `recovery_max` goes up to 8.0 (line 1187) and `recovery_cap` down to 6.0 (line 1180), so a legal row (recovery 8.0) is cut by the cap at haste 0 although rule 11 calls it valid. Add "`recovery_max` is never above `recovery_cap`" to both rows, and have the start-up check refuse the pair.
8. **The Player Fantasy's first moment is not delivered by `stand_over`'s numbers.** Line 108 promises "Aldith steps across with her shield as the club comes down", and the design test asks for acts that are "timeable". With a 0.25 s wind-up, a 3.0 s hold and a 1.04 s recovery (lines 638, 946) the shield is up 70% of the time, so pressing it early and often works as well as reading the tell; the document admits this (line 1853) but ships it as the first value. Start inside the safe range with less room, for example a hold of 1.5 s, which gives about 54% uptime and makes a late or early press cost a blow, and keep 3.0 s as the figure to test upward from. This is a tuning change; the combat room still decides.
9. **Rule 31's `kindle` row reads as fully specified but its fizzle path is unreachable today.** No condition in Conditions' roster drains mana, and a hero in a wind-up cannot be charged a menu use, so the fizzle in rule 13, AC-22 and the Visual/Audio row (line 1264) cannot occur in the first room. It is a sound rule and the test supplies the drain; say so in rule 13 ("not reachable in the first party's data; kept for spells that cost more later") so no one builds a message line that never shows.

### Specialist Disagreements
None. No specialist ran, and the document's own lens notes (line 698) record no disagreement. One point where this review departs from the document: it files the same-frame ordering under "NOT SOURCEABLE" (engine facts); this review holds that the tie-break is a design decision and so blocking (Required 1).

### Nice-to-Have
- Formula 4 rounds `(feet - 1) x 100`, so a `feet` of 0.996 gives 0 and "no modifier is added" (line 876) although rule 19 says `feet` below 1.0 adds one. Give `feet` a step of 0.01 in rule 11's limits, or say a rounded 0 adds nothing.
- The header (line 8) records a Creative Director review run by the authoring agent itself. After this review, replace it with a pointer to the log, or mark the field "self-run, superseded".
- Rule 25 lets "set an act" take effect at once from a menu "at no cost" while rule 24 charges only uses; the document leaves weapon-swapping cost to 22. A line in rule 25 saying "22 must charge a weapon swap through rule 24, or a hero may change main act for free between presses" would make the intent plain.
- Rule 17's `kindle` is a burst with `whiff_scale` 1.0, so "whiff" is announced and costs nothing; Visual/Audio line 1263 gives a whiff its own sound and the price is invisible for it. Consider saying whether a burst whiff still plays the cutting-air sound.

### Systems check (boundary values)
- Formula 1: edge -3 gives -12 (at 4 per edge), 0 gives 0, 22 gives 88 and is held to 50. No degenerate output; the range statement is the only fault (Recommended 6).
- Formula 2: recovery 6.0 x haste -50 (x1.5) x whiff 2.0 = 18, cut to 8.0; recovery 0.4 at haste 50 gives 0.2, held at 0.3; haste 0 and whiff 1.0 are identity. At the knob extremes (haste_max 60, haste_min -75) nothing divides, goes negative or reaches 0; the floor and cap hold. The only inversion is `recovery_max` against `recovery_cap` (Recommended 7).
- Formula 3: k runs 1 to 3 and `party_size` is 4, so the hero's own slot is never returned; stepping back uses 4 - k and gives 3, 2, 1 as the document shows. All-unready gives nobody.
- Formula 4: feet 1.0 gives 0 (no modifier), 0.3 gives -70 (5.0 x 0.3 = 1.5 m/s, exactly `walk_speed_min`); with Hobbled at -40 the percentages add to -110, the multiplier below zero counts as zero, and the stat floor holds 1.5 (Heroes and party rule 14). Only the rounding corner above.
- Formula 5: 0.45 to 21 s, checked at wind-up 3.0, hold 10.0, recovery 8.0.
- Formula 6: 0 to 6.0 s with the first values, 15 s at both knobs at their highest; `menu_use_time` 0 removes the price, as the document says.
- The yardstick and the example times were all recomputed and match: for example cut 1.802 s, hew 2.9 s, stand_over 4.29 s, hamstring 2.236 s, 70% cover.

### Game-design check (Player Fantasy)
The design delivers "two fingers command four people, and each of them means it": one hero up, two buttons, fixed wind-ups that nothing alters, a price for a whiff, a broken act and a spent hand, and no cancel. The rhythm moment ("each hero has a tempo") and the spent hand ("a second and a half") hold on the numbers: after four acts in a row the first hand is back about 1.36 s later (Wenna). The Corm moment ("the same button, the same numbers; the difference was when") works because a `hew` that whiffs costs 3.35 s and one that lands costs 2.9 s. The shield moment is the weak one (Recommended 8), and the document already carries its own concerns for `loose` having no whiff price and for whether waiting beats pressing at once; those depend on systems 12 and 13 and are rightly open.

### QA check (acceptance criteria)
Of the 54 criteria, nearly all name a given state, an action and a measurable result, most with exact times from the formulas. Problems: AC-54 (Required 2); AC-33, AC-07 and AC-25 need their test blows specified (Recommended 3 and 4); AC-51 and AC-52 and one Feel criterion lack a measure (Recommended 5). AC-13, AC-37, AC-38 and AC-40 need Game flow in the engine, and AC-51 to AC-53 wait on the HUD and 31, as the document says. Rule 29's order has no criterion until Required 1 is settled.

### Senior Verdict [reviewer, lean mode: no creative-director agent was run]
NEEDS REVISION. The design is complete, internally consistent where checked, and consistent with the registry and the documents it depends on. It is not ready for programmers while a release and a blow in the same frame have no stated winner, and while one acceptance criterion cannot be run. Both fixes are small and neither changes a figure. The remaining items tighten tests, correct stale references and one range, and offer one tuning change for the fantasy's first moment.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). Six formulas, nine declared dependencies (1, 2, 6, 7, 9, 10, 29 and the soft ones), a data-driven act definition list, a frame-order rule that needs an architecture decision (the same-frame order of Required 1), and 54 criteria.

### Verdict: NEEDS REVISION

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 2 | Recommended: 6
Summary: Second, independent review of the revised document (2,076 lines, all read). The two blocking items of the first review are answered: rule 29 now decides the same-frame order (hero releases, then creature strikes, then condition ticks, then movement) and AC-56 tests it, and AC-54 is split into a countable criterion and an advisory time budget (AC-55). All 8 sections are present, every figure I recomputed (formulas 1 to 7, the yardstick, AC-26, AC-41, AC-44, AC-48, AC-57, AC-58) is right, and no value conflicts with the registry. Two new blocking items stand: the Visual/Audio row for "Up changed" says the automatic change is silent, which contradicts ruling R38 and the HUD's rule 38; and the last clause of AC-29 cannot be set up (Wenna cannot begin `loose` before a `hamstring` arrow lands, because her recovery is 1.536 s and the arrow lands in 0.5 s at 20 m).
Prior verdict resolved: Yes (2 of 2 blocking items answered)
Findings:
- [BLOCKING] Visual/Audio Requirements, event "Up changed" (line 1413): "Nothing when it changed because a hero acted: the act's own sound is enough" contradicts ruling R38 and HUD rule 38 (tick on every change of who is up, the automatic change after an act included, unless `up_cue_auto` is Off); the Feel criterion "who is up with the plates covered" (line 1516) depends on that cue.
- [BLOCKING] Acceptance Criteria, AC-29, last clause (line 1803): "WHEN Wenna has begun `loose` before the arrow arrives" cannot be set up with a creature 20 m away and no `haste` modifier (the arrow lands 0.5 s after the release; her `hamstring` recovery is 1.536 s).
- [RECOMMENDED] AC-56 (line 1967) and rule 29 last bullet (line 682): the Down case ("the strike stands, the hand then goes to Down") has no criterion; AC-56 covers the stagger only.
- [RECOMMENDED] Header line 8, concern (4): still says cover is held "for 70% of the time"; with the 1.5 s hold it is 54% (line 1051, 2044).
- [RECOMMENDED] Rule 24a, check 4 `charge_refused` (line 583) with rule 24 (lines 539 to 545): the hero who is up is always Standing, unbarred and Ready, so rule 24 can never refuse the charge there; the reason cannot occur, has a text key (line 1556) and no criterion.
- [RECOMMENDED] Feel Acceptance Criteria, first bullet (line 1512) and AC-24 (line 1768): "the slow enemy" is not a named kind; "to within the turning of one frame" has no measure.
- [RECOMMENDED] Rule 31 and Open Questions (lines 714, 2060): `stand_over`'s 1.5 s hold is wider than the Mossback's 1.2 s `plod_smash` tell, so any press from the start of the tell to 0.25 s before the blow is covered; "a mistimed press costs a blow" holds only for a press more than 0.55 s early or in the last 0.25 s. Say so, so the combat room tunes `hold` against the tell and not against uptime alone.
- [RECOMMENDED] Combat presentation and feedback, rule 9 (other document): cites "Hero actions, rule 6" for the `look` field; the field is in rule 11.
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 17d6434168d52c3ba0e196c30b243841207d1839
Reviewed-Content-Hash: design/gdd/conditions.md 81914657edae74751691c37d4d9009037cfb8003
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b6c24fa3cc5ee35b201f97f5f3804cefffd421e1
Reviewed-Content-Hash: design/gdd/game-flow.md c5c7db758295ca2ff67d99b7bfe5b9fcfc358094
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 36e87ceb8b859c5934467609c48ef4575775a991
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4

### Full report (second review)

## Design Review: Hero Actions
Specialists consulted: none (lean mode, one independent reviewer). The three standing checks were applied by the reviewer: game design (does it deliver the Player Fantasy), systems (boundary values in every formula), QA (is each criterion independently testable).
Re-review: Yes, prior verdict was NEEDS REVISION on 2026-12-12 (2 blocking, 9 recommended)

All 2,076 lines were read, in ranges by heading: the header, Summary, Overview, Player Fantasy, all 31 rules and 24a, States and Transitions, Interactions, all seven formulas with the yardstick and loops, Edge Cases, Dependencies, Tuning Knobs, Visual/Audio, Game Feel, UI Requirements, Cross-References, all 59 acceptance criteria and Open Questions. Nothing was left unread. The freshness check reported the document changed; a full review was done, not a partial one.

Lines marked as the owner's decision (rule 5 first row and rule 9 "unready Heroes can't be picked", 2026-12-08; the 2026-12-12 ruling that heroes are never open) were not reviewed. Decisions the authoring agent or the coordinating agent made alone (revisions 1 to 6, rulings R18, R37 to R40) were reviewed as fair game.

### First review's blocking items
| Item | Status |
|------|--------|
| 1. Same-frame order of a release against a stagger, a Down or a blow undecided (rule 29, Edge Cases, AC) | ANSWERED. Rule 29 (lines 666 to 687) fixes the order: hero clocks, releases, holds, recoveries and presses; then creature strikes; then condition ticks; then movement (R18, R40). The stagger case and the Down case each have a stated outcome (release stands, no "act broken"). Edge Cases line 1165 repeats it; Hits rule 27 and Creature behaviour rule 3 state the same order (checked in both files); AC-56 (line 1967) tests the stagger and the hold ending in the frame of a blow. The Down case has no criterion (Recommended 1). |
| 2. AC-54 cannot be passed or failed ("NOT ASSESSED") | ANSWERED. AC-54 (line 1955) now counts work (no allocation, each hero visited once, each press taken once) and records the time; AC-55 (line 1962) carries the 0.1 ms budget, marked ADVISORY until the reference machine is named, as ruling R14 asks. |

The first review's nine recommended items are also answered: `look` column and field defaults (rule 31, lines 700 to 734); stale references and the Dependencies row for 13 (lines 1293, 1294); AC-33 and AC-07 (harm 1 to 2, jolt 0); AC-25 (jolt 0); AC-51 "each", AC-52 and the Feel bound (15 points); formula 1's range at both ends (line 878) and the registry (`[-18, 132]`); `recovery_max` against `recovery_cap` (lines 1320, 1329); `stand_over` hold 1.5 s; the fizzle path marked unreachable (rule 13).

### Completeness: 8/8 sections present (all required at `full`)
`gdd-structure-check.sh` printed PRESENT for Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs and Acceptance Criteria; nothing ABSENT or PLACEHOLDER. Each section was read and none is an empty heading.

### Dependency Graph
- ok 1 Input and bindings, 2 Party movement and camera, 6 Game flow, 7 Heroes and party, 9 Hits, damage and defence, 10 Conditions, 29 Interface foundation, 36 Sound playback and mix: files exist.
- ok 12 Creature behaviour, 13 Creature roster and threat reading, 30 HUD, 31 Combat presentation and feedback: exist, and the document now says so (rule R15 met).
- NOT FOUND, and the document says "not yet written": 11 Spells and schools, 18 Skills and masters, 22 Items, equipment and inventory (Cross-References lines 1616 to 1618). 17, 26, 27, 32 and 41 are also unwritten and are named as soft or "neither depends" rows. None is a hard dependency of this system.
- Bidirectional: the systems index row 8 lists 1, 2, 6, 7, 9, 10 and 29 (soft); rows 11, 12, 13, 17, 18, 22, 30, 31 and 41 list 8 as theirs. 32 Hero menus is declared "proposed", as the document says.

### Registry Values
All 361 names in `design/registry/entities.yaml` were searched in the document in one pass, each `_` written as `[_ ]`, case-insensitive: 171 lines printed. The matches are the document's own entries (the eight `act_*` rows, `haste_*`, `press_memory`, `recovery_*`, `rise_time`, `menu_use_*`, `room_draughts`, `draught_share`, `wind_up_*`, `act_hold_max`, `feet_scale_min`, `max_act_definitions`, the seven formulas) and borrowed ones (`party_size` 4, `walk_speed_min` 1.5, `hero_bar_time_max` 8.0, `stagger_rest`, `max_shots`, `sound_start_ms` 50, `hero_footing`). The figures of every `act_*` entry (wind-up, hold, recovery, mana, feet, shape numbers, harm, jolt, push, lean, receivers) agree with rule 31. `haste_base` output_range is `[-18, 132]`, agreeing with formula 1; `recovery_cap` 8.0 and `recovery_max` 6.0 agree with the knob rows; `up_cue_auto` (owned by the HUD) is the entry the Visual/Audio row contradicts (Required 1).
- Conflicts: none with a registry value. The one contradiction found is with a ruling (Required 1).

### Required Before Implementation
1. **Visual/Audio, "Up changed", says the automatic change of who is up is silent; ruling R38 and HUD rule 38 say it ticks.**
   Where: Visual/Audio Requirements, event table, line 1413: "A soft tick when the player stepped or picked. Nothing when it changed because a hero acted: the act's own sound is enough."
   What is wrong: ruling R38 (decided 2026-12-12 at the cross-document review): "The HUD's tick plays on every change of who is up, the automatic change after an act included, at the new hero's slot ... A knob, `up_cue_auto` (On; Off allowed)". HUD line 1479 and its AC-72 say the same. Two programmers would build different sound lists from the two documents, and the Feel criterion at line 1516 ("who is up? with the plates covered ... from the cues alone") can only be met with the cue the row removes.
   Fix: replace the "Heard" cell with "A soft tick at the new hero's slot on every change of who is up: a step, a pick, or the automatic change after an act (the HUD's rule 38). With the HUD's `up_cue_auto` Off, nothing for the automatic change", and the Priority cell "High to see, medium to hear". The cue is the HUD's; this document only states that it is wanted.
2. **AC-29's last clause cannot be set up.**
   Where: Acceptance Criteria, AC-29, lines 1803 to 1804: "WHEN Wenna has begun `loose` before the arrow arrives, THEN Conditions is still asked."
   What is wrong: the givens are a creature 20 m away and no modifier on `haste`. A `hamstring` arrow (40 m/s) lands 0.5 s after the release at 0.7 s; Wenna's hand then recovers for 1.6 x 0.96 = 1.536 s. She is not Ready until 1.536 s after the release, so she cannot begin `loose` before the arrow lands. Even at 40 m (flight 1.0 s) with `haste` 50 (recovery 0.8 s) it takes a change to the givens that the criterion does not state. As written no tester can pass or fail it, and it is the only test of rule 18's "asked even if the hero has since begun another act or gone Down".
   Fix: rewrite the clause: "WHEN Wenna, with a modifier of +50 on `haste` (recovery 0.8 s), has begun `loose` 0.8 s after the release of a `hamstring` that lands on a stand-in creature 40 m away (flight 1.0 s), THEN Conditions is still asked when it lands", and add "WHEN Wenna goes Down while the arrow is in the air, THEN Conditions is still asked".

### Recommended Revisions
1. **Add the Down case to AC-56.** Rule 29's last bullet (line 682) gives an outcome for a hero put Down in the frame the wind-up ends (strike stands, hand then goes to Down) and Hits rule 27 backs it; nothing tests it. Add: "GIVEN Tobin's `kindle` wind-up ends in the frame a creature's blow takes him to 0 health, THEN the burst is issued, 8 mana is spent, no 'act broken' is announced and his hand is Down."
2. **Header concern (4) is stale** (line 8): "cover held for 70% of the time" is the first draft's figure; the table and the yardstick give 54% (lines 1051, 2044). Change the number or say "54% (70% in the first draft)".
3. **`charge_refused` cannot occur** (rule 24a, line 583, with rule 24's refusals, lines 539 to 545): the hero who is up is Standing, not barred and Ready, so rule 24 accepts the charge. Drop the reason and its text key (line 1556, "four reasons"), or say it is kept for a later caller. AC-58 does not test it either.
4. **Two criteria without a measure.** Feel criterion 1 (line 1512) "the slow enemy": name the kind (the plodder of Creature roster and threat reading). AC-24 (line 1768) "to within the turning of one frame": say "the centre equals the centre computed from the view line of the previous frame, within `view_turn_rate` times one step" or simply "equals the previous frame's reported place".
5. **The first moment of the fantasy and the numbers.** Line 108 promises the shield "as the club comes down". `stand_over` is up from 0.25 s to 1.75 s after the press; the Mossback's `plod_smash` tell is 1.2 s (registry `act_plod_smash`). Any press from the start of the tell up to 0.25 s before the blow is covered, so reading the tell matters only against a press 0.55 s early or in the last 0.25 s. The 54% figure is an uptime; the window is what a player feels. Add the window to Open Questions concern (4) and to the Tuning Knobs `hold` row ("1.5 s covers a 1.2 s tell with 0.3 s to spare"), so the combat room tunes the hold against the tells (hold below the tell length is the first thing to try).
6. **Other document: Combat presentation and feedback rule 9** cites "Hero actions, rule 6" for the `look` field; it is in rule 11 (`look` row, line 324). Hero actions rule 6 does not mention it.

### Specialist Disagreements
None. No specialist ran.

### Nice-to-Have
- Yardstick, "The Scrivener is the store" (line 1060): "`kindle` matches `hew` against one creature" is not what the table shows (8.5 against 11.4 harm for each second of hand; 22 against 33 harm). Say "comes within three quarters of `hew`".
- Interactions (line 819) says the system "depends on six others"; Dependencies (line 1271) says seven (29 softly). Say "six, and 29 softly".
- Status line 3 says "Designed"; the systems index says "In Review". Align at the next index update.
- The header's CD-GDD-ALIGN line (line 8) is a self-run check by the authoring agent; mark it "self-run, superseded by the two independent reviews" once this one is answered.

### Systems check (boundary values)
- Formula 1: Quickness 1 gives edge -3, so -12 at 4 per edge; 99 gives 22, so 88, held to 50; at 2 and 6 per edge the range is -6 to 44 and -18 to 132, as stated. A natural 50 gives 10 and 40. No degenerate output.
- Formula 2: recovery 6.0 x haste -50 (1.5) x whiff 2.0 = 18, cut to 8.0; recovery 0.4 at haste 50 gives 0.2, held at 0.3; at the knob extremes (`haste_max` 60, `haste_min` -75) the multiplier is 0.4 and 1.75, never zero or negative. `recovery_max` (up to 8.0) can no longer exceed `recovery_cap` (down to 6.0): both rows refuse the pair.
- Formula 3: k runs 1 to 3 against `party_size` 4; stepping back uses 4 - k and gives 3, 2, 1 as the example shows (slot 2 back: 1, 4, 3, checked). The hero's own slot is never returned.
- Formula 4: feet 0.3 gives -70 (5.0 x 0.3 = 1.5, `walk_speed_min`); a `feet` of 0.996 rounds to 0 and adds no modifier, now said at line 957.
- Formula 5: 0.45 to 21 s at the limits (3.0 + 10.0 + 8.0).
- Formula 6: 2.0 to 6.0 s with the first values, 15 s with both knobs at their highest; `menu_use_time` 0 removes the price, as stated.
- Formula 7: 0.4 of 108, 92, 63, 36 gives 43, 36, 25, 14 (checked); 0.1 of 108 gives 10; 1.0 gives 108; a limit of 1 still gives 1.
- The yardstick and the example times were all recomputed and match: cut 1.802 s, hew 2.9, sweep 2.4, loose 1.364, hamstring 2.236, rap 1.7, kindle 2.6, stand_over 2.79 s; 6.7, 11.4, 7.1, 6.6, 2.2 and 8.5 for each second; cover 54% (1.5 of 2.79).

### Game-design check (Player Fantasy)
The design delivers "two fingers command four people, and each of them means it": one hero up, two buttons, fixed wind-ups that nothing changes, three prices (a whiff, a broken act, a spent hand), no cancel and no queue. The spent hand holds on the numbers (after four main acts pressed in a row the first hand, Wenna's, is back 1.364 s after her press). The Corm moment holds: a whiffed `hew` costs 3.35 s against 2.9 s for a landed one, and the wind-up of 1.1 s fits inside the plodder's recovery. The shield moment now holds in principle with the 1.5 s hold, but its window is wider than the tell it answers (Recommended 5), so it rewards a press during the tell more than a press on a read. The document carries its own open concerns for `loose` having no price and for waiting against pressing at once, and rightly leaves them to the combat room (R39).

### QA check (acceptance criteria)
Of the 59 criteria, nearly all name a given state, an action and a measurable result with exact times from the formulas, and the numbers checked are right. Problems: AC-29's last clause cannot be set up (Required 2); AC-24 and one Feel criterion lack a measure (Recommended 4); the Down case of rule 29 has no criterion (Recommended 1); `charge_refused` has none and cannot occur (Recommended 3). AC-13, AC-37, AC-38 and AC-40 need Game flow in the engine, and AC-51 to AC-53 wait on the HUD and 31, as the document says. AC-55 is ADVISORY and named so (R14).

### Senior Verdict [reviewer, lean mode: no creative-director agent was run]
NEEDS REVISION. Both blocking items of the first review are answered, and the document is internally consistent, matches the registry and follows the rulings except at one row: the Visual/Audio table still says the automatic change of who is up makes no sound, which ruling R38 reversed. One acceptance criterion also cannot be set up as written. Both fixes are small and change no figure. The remaining items tighten two tests, remove a reason that cannot occur, and ask that the shield's window be written down beside its uptime.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). Seven formulas, nine dependencies (1, 2, 6, 7, 9, 10, 29 and the soft ones), a data-driven act definition list, a frame-order rule that needs an architecture decision (how the order in rule 29 is built in the engine), a combat-room stand-in (rule 24a), and 59 criteria.

### Verdict: NEEDS REVISION

## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 1
Summary: This entry is a closing check: the diff since ace58a1 was read in full and every section it touches was re-read whole; untouched sections stand on the second review. Both blocking items of the second review are answered (the "Up changed" row now follows R38 and R61; AC-29 now has two setups that can be run, each worked through: Wenna taken to 0 health with the arrow landing at 0.5 s, and a creature 38 m away with her haste held at 50, recovery 0.8 s, `loose` begun about 0.82 s after the release against a 0.95 s flight). Rulings R61, R69, R72, R76 and R78's note are carried; the `whiff_scale` change to 1.0 to 1.5 agrees across rule 11, formula 2 (13.5 s before the cap), AC-26 and Tuning Knobs; the structure check prints all 8 sections.
Prior verdict resolved: Yes (2 of 2 blocking items answered; of the 6 recommended items, 1, 2, 3, 4 and 6 are carried into the text, and 5 (the shield's window beside its uptime) is not and stays a recommendation)
Findings:
- [RECOMMENDED] AC-60 (rule 17): "`cut` issued first and killing it" cannot happen against the default stand-in creature (100 health, `cut` harm 8 to 12); say "a stand-in creature with 5 health".
Reviewed-Content-Hash: design/gdd/hero-actions.md 177c03e3580ce23d0c6e83fcf53325be057664cc
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/systems-index.md 6b0b514db2f2a6ba172ea1238932c320bc56077d
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md a9b19fb52ae64ba32b15c086c88fa573313ddbda
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 7733e1e446ae8652d6ea6a433b9f544f93c23c0e

## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches was re-read whole; untouched sections stand on the earlier reviews. The diff is one line, in AC-60, which now says "a stand-in creature with 5 health", so `cut` can kill it as the criterion needs. No ruling from R79 to R89 names this document, and the structure check prints all 8 sections.
Prior verdict resolved: Yes (1 of 1 recommended revision of the closing check applied)
Findings:
- None.
Reviewed-Content-Hash: design/gdd/hero-actions.md 91d112cf5d4f8ed7d0f0d25ce696883074090e89
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1

## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change from 7981e1a to 2754054; the registry's two changes (`target_speed` with `speed_floor`, and the new `idle_gap`) were read against it, and it names none of `target_speed`, `speed_floor`, `idle_gap`, `idle_blink_gap` or `idle_glance_gap`. Everything else stands on the earlier reviews.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/hero-actions.md 91d112cf5d4f8ed7d0f0d25ce696883074090e89
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/systems-index.md aeeb38202b1aa3bf19a24d5326d129adba896320
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 9b2c6dd1d629973bd322b89fa1c5b33785f2660a
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 22c4d7d88e620eed57302f70a40e8f47e687f3b9
Reviewed-Content-Hash: design/gdd/conditions.md d9c79401d783b1d366fedc209cb7e74b0b17c510
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b695345f908fbea95662fa35eaab2a8a82a920ea
Reviewed-Content-Hash: design/gdd/game-flow.md 9468cb66bf008884bd2f30e26499d443762b8e6c
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 711f892836138a259ca95d5fe88db33a10890f83
Reviewed-Content-Hash: design/gdd/hud.md 7563d4d9f605065d5eaf76dd3e3c7bad944b99d3
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 792b4ae887a4d965ddbf66e870389aa106148287

## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document from 2754054 to 7f95b04 is one line, the Status, now Approved; the registry diff holds no entry that names this document. The related documents are stamped to record that today's cross-document check covered them, not that I re-read them whole; everything else stands on the earlier reviews.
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
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document and of the registry from 7f95b04 to f792e54 was read in full, after the fourth cross-document check and rulings R92 to R95, and each touched rule, edge case, knob row and AC-30 was re-read whole; the figures were worked again (-25 gives 3.75 forwards and 2.8125, shown as 2.81, backwards; with Hobbled rank 1 at -20 the percentages add to -45, so 2.75; backing away averages (0.5 x 2.8125 + 0.864 x 3.75) / 1.364 = 3.41, a gain of 0.41 on the plodder's 3.0 where it was 0.75; 0.5 of 1.364 is 37%) and all agree, as do the registry's `act_loose`, `act_hamstring` and `feet_percent` entries. The structure check prints all 8 sections; everything else stands on the earlier reviews, and the related documents are stamped only to record that today's cross-document check covered them, not that I re-read them whole.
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
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R97 carried into this document what the architecture records settled. In Hero actions, rule 11 says an act's id starts with a letter and is at most 32 characters. No value in the registry changed. The verdict of the previous entry stands.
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
Scope signal: L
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
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R99 carried into this document what the architecture review settled. In Hero actions, rule 7, check 1 is now worded as the filter that drops play presses while the world is not Running, the resume delay included, because Input does not know whether the world runs (point 5). No value in the registry changed. The verdict of the previous entry stands.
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
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 4cb061c6486ca02e097678cc79a1cb0d4e060600
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md b79f46e1671df304f7ddd62d4363d77530d955c7
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
