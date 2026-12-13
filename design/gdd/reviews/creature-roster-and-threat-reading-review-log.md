# Review log: Creature roster and threat reading (system 13)

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 5 | Recommended: 8
Summary: The document is unusually thorough and its arithmetic holds: every figure in formulas 1 to 7, the four yardsticks, the first-four-kinds tables and AC-22 to AC-62 reproduces by hand and matches the registry. Five defects would stop or split a programmer: AC-54 asserts a hurt-state change that formula 4 says does not happen, the `loomer`'s 3.0 m body cannot be "wider than a 4 m road", the "villain" mark that rule 16 and AC-35 depend on is not a field anywhere, the read is specified as name, standing and hurt word "and nothing else" while HUD rule 30 and 31's rule 42 add condition marks and a steadied pin to it, and AC-02 cannot pass beside rule 15. All five are local fixes; none needs a redesign.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Acceptance Criteria, AC-54 (line 1609-1611): a `plodder` at 100 of 160 is Hale (formula 4), so the first change is Hale to Failing, not "(Hurt, Failing)".
- [BLOCKING] Core Rules rule 25 / Visual/Audio Requirements / Player Fantasy / AC-51 (lines 510, 1151, 100-102, 1596): the `loomer` is a cylinder of radius 1.5 m (3.0 m across) yet must be "wider than the road" and "wider than a 4 m road"; no road width is defined anywhere.
- [BLOCKING] Core Rules rule 16 and rule 1 (lines 370, 162-183), AC-35 (line 1512): "a kind that 17 marks as a villain" has no field in the kind's row; a test cannot write a made-up villain and two programmers would invent two flags.
- [BLOCKING] Core Rules rules 18 and 19, UI Requirements, AC-50 (lines 413-418, 433-438, 1283, 1587-1591): the read is "a name, one standing word and at most one hurt word, and nothing else", but HUD rule 30 and Combat presentation rule 42 add the creature's condition marks and a "steadied" pin to the read tag, and "read began/changed" carries nothing to feed them.
- [BLOCKING] Acceptance Criteria, AC-02 (lines 1365-1367): "each is reported once" cannot hold; health 1 and health 20,000 lie outside every rank's health band, so rule 15 reports each a second time.
- [RECOMMENDED] Formulas 2 and 3 (lines 704-743): standing is worked from the one act with the largest raw `act_high`, and from the mean of four blow counts; a kind with an armour-ignoring or ward-evading lesser act, or a party with one very tough hero, reads lighter than it is.
- [RECOMMENDED] Core Rules rules 10 and 20 (lines 291-294, 440-442): the check is on mass only, so a rank 1 kind 8 m tall and 0.1 m thick, or a rank 5 kind 0.43 m tall, passes while "size on screen is its rank" and Visual's "no lower rank may look larger" are broken.
- [RECOMMENDED] Dependencies and Cross-References (lines 1068-1069, 1332): 30 HUD and 31 Combat presentation are stated as "not yet written"; both exist and are Designed.
- [RECOMMENDED] Tuning Knobs, "What must hold between them" and Edge Cases (lines 1109-1123, 957-959): only two relations have a stated outcome when broken.
- [RECOMMENDED] Acceptance Criteria, AC-47 (lines 1575-1578): the `slinger` is 30 m away, beyond its 24 m sight and 10 m hearing, so the criterion cannot fail on the thing it names.
- [RECOMMENDED] Game Feel, Feel Acceptance Criteria (lines 1264-1275): no tester count or pass threshold; "describes the read as looking at it" has no protocol.
- [RECOMMENDED] Core Rules rule 1 (lines 181, 185-195): a kind with no `stuff` is refused, but the list of refused rows omits it, and no criterion covers it.
- [RECOMMENDED] Core Rules rule 23 and AC-05 (lines 490-493, 1375): AC-05 tests "this system lists the living creatures", an operation rule 23 does not offer.
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 7e6e3b2c50867a75c227a8aba62ac4ed766373ca
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 53643fa7b230810f8cb4b1a777fca1418412af43
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 4374a2cec94eda9fcb3b325e88ceba2f0dd08175
Reviewed-Content-Hash: design/gdd/conditions.md 56e116782a612e2308b8d0b31a28b8959a96f423
Reviewed-Content-Hash: design/gdd/creature-behaviour.md c8c4f9982667edb49dc7a30166b42f982f3caadc
Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md bbd94acc0640cd6dce0d77e79a10e7be7576aef4
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3cd312dcd4b34d2bc1e423ca28c5995482deafed
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106
Reviewed-Content-Hash: design/art/art-bible.md dbf7926c6650b6a822d746eb9a88c70e558c3482

### Full report

## Design Review: Creature Roster and Threat Reading
Specialists consulted: none (lean mode, one independent reviewer). The three standing checks were applied by the reviewer: game design against the Player Fantasy, systems with boundary values in every formula, QA on every acceptance criterion.
Re-review: No — first review

How this was read. All of the target (113 KB) was read in line ranges, every section and table, lines 1 to 1733. Cross-document facts were taken from the registry by grep and from the related documents by section: Hits rule 5 and formulas 5 and 6 and its yardstick; Creature behaviour rules 25, 27, 28, 33, 41 and formulas 5 and 6; Conditions' roster, `bar_rest` and holds; HUD rule 30; Combat presentation rules 24 and 42; Heroes and party's first party; the concept's pillars and MVP definition; the art bible's creature rows. Not read in full: the rest of those documents, and Hero actions (its figures were taken from registry entries, which the target's yardstick 2 reproduces).

### Completeness: 8/8 sections present (all 8 required at `workflow: full`)
`gdd-structure-check.sh` printed PRESENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. No ABSENT, no PLACEHOLDER. Every section holds real content. Extra sections present and in order: Visual/Audio Requirements, Game Feel, UI Requirements, Cross-References, Open Questions.

### Dependency Graph
Systems named in Dependencies and Interactions:
- ✓ heroes-and-party.md (7), hits-damage-and-defence.md (9), conditions.md (10), creature-behaviour.md (12): exist, and each lists 13 in its Dependencies.
- ✓ party-movement-and-camera.md (2): exists. It lists 13 only as a soft dependency for the barring mark (its Dependencies, line 877); it does not list 13's use of the view line. See Other documents.
- ✓ game-flow.md (6): exists, lists 13 (line 658).
- ✓ interface-foundation.md (29): exists, names the group `creature.` (line 586).
- ✓ hud.md (30): exists. The target calls it "not yet written" (lines 1068-1069, 1332). Stale; see Recommended 3.
- ✓ combat-presentation-and-feedback.md (31): exists, Designed. The target lists it among "not yet written" (line 1068-1069). Stale.
- ✓ hero-actions.md (8), sound-playback-and-mix.md, design/art/art-bible.md, game-concept.md, systems-index.md: exist.
- ✗ 17 Villain encounters, 20 Danger gradient and encounter placement, 23 Placed rewards and loot, 26 World state, 27 Save and load, 32 Hero menus, 40 Journal, 41 Onboarding, 47 Creature population: NOT FOUND, all "Not Started" in the index. The target says so and sets obligations on them. Two of the acceptance criteria wait on 47 (AC-33, AC-53).
- ✗ 4 Period rendering, 45 Region atmosphere and weather: NOT FOUND; named once in Tuning Knobs as "when they exist".

### Registry Values
Searched the whole target for the registry's creature, kind, act, condition and knob names plus the numeric keys they carry (`darter|slinger|plodder|loomer|kind_*|creature_health_max|creature_hurt_pct|creature_failing_pct|creature_mass|creature_speed_max|heavy_raw|mass_bands|blow_bands|health_bands|grim_speed_max|barring_speed_max|tell_*|all_blow_share|cond_rank_caps|bar_*|not_today_blows|dangerous_blows|fair_blows|read_*|seen_first_margin|walk_speed_base|back_factor|armour_leak|open_whiff_min|condition_*|act_*`): 209 matching lines, every one checked against the registry or the owning document.
Conflicts: none.
Checked and agreeing: the four `kind_*` entries (body, mass, health, might, slip, armour, footing, holds, rank, standing, blows, jolt, push, carried condition, `stuff`); `creature_loomer` profile and both act rows (every field); the three stand-in profiles' bodies; `plod_charge` (band 5 to 7, tell 1.5 s, rest 10 s) against rule 14's bar checks; `dart_bite`, `plod_smash`, `sling_club`, `sling_shot` tells against rule 12's floors; the seven conditions' families and marks against rule 8 and AC-21; every knob in Tuning Knobs against its registry value and safe range; the first party's health, armour and footing; `walk_speed_base` 5.0 and `back_factor` 0.75; `bar_rest` 6.0; `armour_leak` 0.25; the hero acts' harm and jolt (`cut`, `hew`, `sweep`, `loose`, `rap`, `kindle`) behind yardsticks 1 and 2.
Systems check, by hand: formulas 1 to 7 and all four yardsticks reproduce, including party_blows 51, 31, 13, 7 and 325, 214, 44, 16; the 0.7, 1.1, 1.5, 1.0, 1.3, 1.6 and 0.4 second start times of the fourth yardstick; the 8.9 m reach (leash 0 + radius 1.5 + band 7.0 + 0.4); the 360 arrows, 258 and 106 blows and 328 mana; AC-37's six party_blows; AC-29's 52, 35, 5 and Down; AC-25, 26, 27, 28, 30, 31 outcomes.

### Required Before Implementation

1. **AC-54 contradicts formula 4** (Acceptance Criteria, AC-54, lines 1609-1611). The text reads: "a `plodder` at 100 **WHEN** one call takes 65 **THEN** ... 'creature harmed' (65, the reason, 100, 35, 160) is announced and then 'hurt state changed' (Hurt, Failing)." A `plodder` at 100 of 160 is Hale: formula 4 gives Hurt at 96 or less, and the document's own boundary says "97 of 160 is Hale". Health 35 is Failing (3,500 ≤ 4,000). The change is Hale to Failing, which is also what AC-15 says for a single call. A correct implementation fails this criterion as written. Fix: change "(Hurt, Failing)" to "(Hale, Failing)", or start the `plodder` at 90 and take 55 to keep the Hurt-to-Failing pair the author wanted.

2. **The `loomer` is not wider than the road** (Core Rules rule 25 line 510 with lines 1151, 100-102 and AC-51 line 1596). Rule 25 gives the `loomer` a cylinder of radius 1.5 m, so 3.0 m across. The Visual table says rank 5 is "wider than the road", Player Fantasy has it "wider than the road", and AC-51 says "the `loomer` stands above the eye-line and wider than a 4 m road". No road width is defined in this document, the concept or the art bible; "4 m" appears only in AC-51. A picture of the specified body cannot pass AC-51 unless the drawn model exceeds the cylinder, which nothing permits or forbids (the body is "the volume of the body the game collides with, not a weight", formula 1). Two artists would read this two ways. Fix, either: (a) say that the cylinder is the body of collision and mass and that a drawn model may exceed it in width but not in height, by at most a stated share, and give the road width AC-51 uses in one named place; or (b) widen the `loomer` (radius 2.1 m or more gives 4.2 m across, mass about 44 m³, still rank 5) and recompute Creature behaviour's rule 25 `bar_gap` fit, the 8.9 m reach (becomes 9.5 m), the 5.9 to 8.9 m start of yardstick 4, the stamp tables and registry `kind_loomer` and `creature_loomer`. Also correct the "wider than the road" ground in whichever place stays.

3. **The villain mark has no field** (Core Rules rule 16 line 370, rule 1 lines 162-183, AC-35 line 1512; also Interactions line 660 and Edge Cases line 1004). Rule 16: "A kind that 17 Villain encounters marks as a villain is not checked by rules 10 to 14 and has no standing". Rule 15 skips checks for it, rule 18 gives it name and hurt word only, and AC-35 needs "a made-up kind marked as a villain". The kind's row (rule 1) has `alone` ("For 17 Villain encounters to set") but no villain flag, and the Interactions table lists "Which kinds are villains" and "which stand `alone`" as two separate things. A programmer cannot write the test, and cannot tell whether `alone` is the mark. Fix: add a field `villain` to the rule 1 table ("No unless stated; for 17 to set; a villain's row is exempt from rules 10 to 14, has no standing"), or state that `alone` is the mark and delete the second phrase in Interactions. Rule 8's own treatment of villain immunities and the missing 17 are then 17's.

4. **What the read carries contradicts HUD and Combat presentation** (Core Rules rule 18 lines 413-418 and rule 19 lines 433-438; UI Requirements line 1283; AC-50 lines 1587-1591). The target says "Read began is announced with three things: its name, its kind's standing ... and its hurt state", the UI row says "one line of words", rule 19 says what the read "never says", and AC-50 requires "a name, one standing word and at most one hurt word, and nothing else". HUD rule 30 (a document that depends on this one and was written after it) says: "After the words the tag carries the marks of the conditions the creature bears ... While the creature is steadied it also carries a small 'steadied' pin", and says 31 asked for it (31's rule 42, tested by its AC-60 and AC-61). A creature carrying Dazed, read in the combat room, fails AC-50 as written; and nothing in 13's announcements says who supplies the marks. Fix in this document: in rule 18 say that the tag also shows the creature's condition marks and the steadied pin as HUD rule 30 specifies, that those come from Conditions' own announcements and that 13 sends nothing for them; change rule 19's "never says" list and the UI row to match; add "except the marks of rule 30 of the HUD" to AC-50, and run AC-50 on creatures that bear no condition, or say that the marks are 30's to test.

5. **AC-02 cannot pass beside rule 15** (Acceptance Criteria, AC-02, lines 1365-1367). "One made-up kind with a `health` of 0 and one with 30,000 ... THEN they load with a health of 1 and of 20,000, and each is reported once." Rule 15 checks "its health ... against its rank's band", and the lowest health of any band is 20 and the highest 2,000. Each kind is held to its limit and reported (one report), then fails the band check (a second report). Fix: say "each is reported once for the limit" and that the test counts only limit reports, or give each made-up kind a rank and add the band reports to the expected list (two each).

### Recommended Revisions

1. **Standing can read lighter than the blows are** [systems]. Formula 2 picks the heavy act by the largest raw `act_high` and formula 3 works armour and ward for that one act only; the document's promise is "It cannot say *slight* of something that kills" (Player Fantasy, line 136). A kind with `act A` of 30 that armour meets and `act B` of 28 that ignores armour (as `kindle` does) is worked from A; against a party of armour 20 or more A does 10 and B does 28. All four first kinds are bodily and armour-meeting, so nothing in the data shows it, but rule 17 is written to hold for every kind. Second, the mean hides spread: with health limits 36, 36, 36 and 999 and a blow of 40, party_blows is 1+1+1+25 = 28, hero_blows 7 and the word is "a fair fight", though one blow downs three heroes. Fix: define the heavy blow as the act with the most harm against this party's heroes (the largest `blow_on` summed or maximised over heroes), and add one criterion with a skewed party; or state in rule 17 that the mean is chosen and what it hides, and cap the contribution of any one hero at `fair_blows`.

2. **The "size is rank" rule is only a rule on mass** [game-designer]. Rule 10 and formula 1 bound mass, and rule 20 and the Visual rules promise "Its size on screen is its rank" and "no kind of a lower rank may look larger on screen than one of a higher rank at the same distance". Radius 0.1 m with height 8 m is a rank 1 kind (mass 0.25 m³) 2.5 times taller than the `loomer`; radius 3 m with height 0.43 m is rank 5 and knee-high. Fix: add a check on height by rank (bands of height, as for mass) or on the larger of height and width, with the same reporting as rule 15.

3. **Stale dependency statements** (lines 1064-1069 and 1332). "17, 20, 23, 30, 31, 32, 40, 41 and 47 are not yet written" and "30 HUD (not yet written)": 30 and 31 are written and Designed, and the same document uses their rules (UI Requirements line 1283, Interactions line 666). Fix: remove 30 and 31 from the "not yet written" list and point the Cross-References row at `hud.md` rule 30.

4. **Broken knob relations have no stated outcome** (Tuning Knobs lines 1109-1123; Edge Cases lines 957-959). Only "failing not below hurt" and "standing lines not rising" are said to be refused and replaced; AC-65 tests one of them. Nothing says what happens if `grim_speed_max` is 5.0 or more, the tells do not rise, `bar_act_rest` is below `bar_rest`, `read_range` is not more than `seen_first_margin`, or a band list does not rise, and AC-65 does not say which of two clashing values is replaced (it assumes the lower-ranked name). Fix: one sentence: any relation in "What must hold between them" that fails is refused at start-up, the first values of the knobs named are used, and it is reported; name which knob of each pair is reset.

5. **AC-47 cannot fail** (lines 1575-1578). "An Unaware `slinger` 30 m away, facing away ... looked at for 5 s ... its notice meter is 0 and its mind is Unaware." The `slinger`'s `sight_range` is 24 m and `hear_range` 10 m (registry), and it faces away, so its meter is 0 whether or not looking does anything. Fix: put it at 8 m, inside hearing, facing away, with the party still, so that any noise or notice caused by the read would show.

6. **Feel criteria have no sample or threshold** (lines 1264-1275). "A new player puts them in order of danger correctly", "a new player ... does not attack the `loomer` first, or attacks it once and leaves", "After fifteen minutes, a player describes the read as 'looking at it'". Fix: say how many testers and what share must pass (for example 5 of 6), how the description is gathered (an open question, coded by two readers), and that the concept's go/no-go playtest is where they are run.

7. **Rule 1's list of refused rows omits `stuff`** (line 181 against lines 185-195). The `stuff` row says "A kind without one is refused when the data is read"; the bad-row list names `id`, `rank`, `family` and profile only, and AC-03's five made-up kinds do not include it. Fix: add it to the list and to AC-03 (31's own AC covers its side).

8. **AC-05 tests an operation that is not offered** (line 1375 against rule 23 lines 490-493). "this system lists the living creatures ... THEN they come in the order 2, 5, 7". Rule 23 lets other systems ask about "any kind" and "any creature"; there is no list. Fix: add "the living creatures, in order of placement number" to rule 23's list of what may be asked.

### Specialist Disagreements
None; there were no specialists. Two points where this review departs from what the document's own header and Open Questions already concede, so the reader can judge: (a) the header's concern 2 and Open Question 17 (a pack or a long fight reads lighter) is treated here as design intent, not a defect; Recommended 1 is about a different gap, the choice of heavy act and the mean; (b) the header accepts the four-creature combat room; this review leaves it alone (see Nice-to-Have 3).

### Nice-to-Have
1. Rule 18 breaks ties "failing that, the nearest in angle"; formula 7 adds "then the smallest dist, then the lowest placement number". Put the full order in rule 18.
2. The Game Feel table gives "shown within 2 frames" for the read (line 1223); HUD rule 30 says "in that frame". State that the 2 frames are the HUD's draw time.
3. The concept's MVP step 1 asks for three enemy types and step 4 already has "one clearly too-strong enemy" in the two-region loop (concept line 449). The fourth creature in the combat room is disclosed and argued in Open Questions; the owner may prefer to keep the `loomer` out of the room's pass/fail test. A decision, not a defect.
4. Formula 3 notes `hero_blows` as float and compares with `≤`; say that it is exact arithmetic on integers (`party_blows ≤ 8` and so on, as the boundary note does) so that no float comparison enters.
5. Performance is not discussed. Formula 7 runs for every living creature in range each frame, with a line test; say that only creatures within `read_range` are tested, and that standing is recomputed on a stat change, not each frame.
6. Rule 11 gives the highest rank 5 blow as 80 but the band edge rule says an edge belongs to the higher rank, and there is no higher rank; say whether 80 is allowed (rule 13's "one of 40" assumes it is).

### Senior Verdict [creative-director]
Not run (lean mode, no specialists). Reviewer's own reading: this design delivers its Player Fantasy. "I looked, I knew, and I chose" is carried by three things that the document makes checkable: size follows rank by a check on data (with the height gap of Recommended 2), the word is worked from the same sums as the blow, and what is too strong is slow, long in its tell and seen first. The first four kinds are numerically coherent and the `loomer` really is unbeatable and leavable by the first party. The honest costs are the ones the author named: the gate is tame by construction, standing counts one blow, and patience is cheap until 24 Attrition exists. Nothing contradicts Pillar 2, 3 or 4, and "killing earns nothing" agrees with Pillar 3. The five blockers are local and mostly one-line; none puts a pillar at risk.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). Seven formulas and four yardsticks, a data reader with about a dozen checks, one state machine for the read and one for hurt state, 15 or more declared dependencies (7 hard upstream, 8 or more downstream), and at least one architecture decision still open (where creature stats live, Open Questions). Not XL: it adds no engine-wide mechanism and its content is four kinds.

### Verdict: NEEDS REVISION
Five blocking items, all fixable in the target document (blocker 4 also wants the note below for HUD). Once they are fixed the document needs only a re-read of the changed passages and a re-run of the hand-checks of AC-54, AC-51 and AC-02.

### Other documents
- `design/gdd/party-movement-and-camera.md`, Dependencies: add 13 as a hard reader of the view line (its rule 21), not only the soft "marks which creatures bar the way" row (line 877). Also update its line 1181 and any "13 ... (not yet written)" row, since 13 is written.
- `design/gdd/hud.md`: no change is asked if blocker 4 is fixed in the target by adopting HUD rule 30 as written; if the owner prefers the read to carry words only, HUD rule 30's "condition marks" and "steadied" paragraph and Combat presentation rule 42 (and its AC-60, AC-61) would have to go instead.
- `design/gdd/systems-index.md` (13's row and the mapping checklist): already records that 2, 6, 30, 32 and 40 are not listed against 13; nothing new beyond Recommended 3's wording.
- `design/registry/entities.yaml`: only if blocker 2 is resolved by widening the `loomer` (option b): `kind_loomer` (`body_radius_m`, `mass_m3`), `creature_loomer` (`body_radius_m`), `act_loom_stamp` notes (the 0.7 s figure) and `creature_mass` examples. A new `villain` field (blocker 3) would add one key to the `creature_kind` type.

### Could not check
- Hero actions and Sound playback and mix were not read; the hero acts' figures were taken from registry entries (which match the target's yardstick 2) and the Effects group rule was not verified.
- Conditions was read for its roster, marks, holds and `bar_rest` only; its rules 14 and 15 on how a mark is laid on a creature were not read.
- The art bible was searched for the creature rows and the road/eye-line wording only.
- AC-17, AC-51 and the Feel criteria need pictures or people; they were judged for testability, not run.

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 1 | Recommended: 5
Summary: The revision answers all five blocking items of the first review: AC-54 now reads (Hale, Failing), the `villain` field exists in rule 1 and the registry, rule 18 and the UI row carry condition marks as ruling R12 says, AC-02 counts limit reports only, and AC-05's list is now in rule 23. The arithmetic of formulas 1 to 7, the four yardsticks and AC-22 to AC-62 reproduces by hand and agrees with the registry. One new defect came in with the fix to the road width: the `loomer` is a solid cylinder 3.0 m across, rule 20 and AC-51 and AC-68 place it across a way of 2.8 m or less, and Creature behaviour's rule 1 makes a creature solid to the world, so the placement the document requires cannot stand as written. Local fix; no redesign.
Prior verdict resolved: Yes (5 of 5)
Findings:
- [BLOCKING] Core Rules rule 20, Tuning Knobs `bar_road_width`, AC-51 and AC-68 (lines 456-462, 1165, 1664-1671, 1754-1757): a 3.0 m solid body must stand in a way "2.8 m or narrower at its body"; Creature behaviour rule 1 says it is "solid to the world", so the body overlaps both walls and no rule says what the world does about it.
- [RECOMMENDED] Acceptance Criteria, AC-50 (lines 1662-1663): says the condition marks are "tested by Combat presentation's AC-60 and AC-61"; those test the body effects and refusals, and the read tag's marks are HUD's AC-71.
- [RECOMMENDED] Core Rules rule 16 and rule 1 (lines 373-376, 172): a villain is "off the ladder" yet `rank` must be 1 to 5; nothing says whether rules 8, 20 (width) and 21 (senses) bind a villain.
- [RECOMMENDED] Core Rules rules 10 and 20, Visual/Audio (lines 292, 1213, 1240): "size on screen is its rank" and "no kind of a lower rank may look larger" are checked on mass only (first review's Recommended 2, unchanged).
- [RECOMMENDED] Formulas 2 and 3 (lines 724-788): heavy act by largest raw `act_high` and the mean of four blow counts (first review's Recommended 1); now disclosed in Open Questions but not bounded by a rule or a criterion.
- [RECOMMENDED] Acceptance Criteria, AC-65 (lines 1742-1744): the relation reset names more knobs than the criterion lists (`creature_hurt_pct`, `not_today_blows`, `fair_blows` also go back to their first values), so two programmers may reset different sets.
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 269e4611c4ed114d575d49c53c67a28a7cbfecc1
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 17d6434168d52c3ba0e196c30b243841207d1839
Reviewed-Content-Hash: design/gdd/conditions.md 81914657edae74751691c37d4d9009037cfb8003
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 36e87ceb8b859c5934467609c48ef4575775a991
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 3f8530d7af7f5d4a09c8df5d0d02aa59235ae910

### Full report (second review)

## Design Review: Creature Roster and Threat Reading
Specialists consulted: none (lean mode, one independent reviewer). The three standing checks were applied by the reviewer: game design against the Player Fantasy, systems with boundary values in every formula, QA on every acceptance criterion.
Re-review: Yes — prior verdict was NEEDS REVISION on 2026-12-12

How this was read. The freshness check printed CHANGED for the target, the registry and every related document, so the full review was done. All of the target (123 KB, 1,823 lines) was read in line ranges, every section and table. Cross-document facts: the registry by grep (kind, act and knob entries, `bar_road_width`, `villain`); Creature behaviour rules 1 and 25; Party movement rule 14 text and its dependency row; HUD rule 30 and AC-71; Combat presentation rule 42 and AC-59 to AC-62; Heroes and party rule 22; Hits' footing and glancing rules; the rulings file R1 to R44; the concept's Pillars 2 to 4. Not read in full: the rest of those documents.

### Completeness: 8/8 sections present (all 8 required at `workflow: full`)
`gdd-structure-check.sh` printed PRESENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. Nothing ABSENT or PLACEHOLDER. Extra sections in order: Visual/Audio Requirements, Game Feel, UI Requirements, Cross-References, Open Questions.

### Dependency Graph
- ✓ heroes-and-party.md (7), hits-damage-and-defence.md (9), conditions.md (10), creature-behaviour.md (12), party-movement-and-camera.md (2, lists 13 at its line 953), game-flow.md (6), hero-actions.md (8), interface-foundation.md (29), hud.md (30), combat-presentation-and-feedback.md (31), sound-playback-and-mix.md (36): all exist. The stale "not yet written" statements for 30 and 31 are gone (Dependencies lines 1123-1126).
- ✗ 17 Villain encounters, 20, 23, 26, 27, 32, 40, 41, 47: NOT FOUND, stated as "not yet written" in the target, correctly (R15).
- ✗ 4 Period rendering, 45 Region atmosphere and weather: NOT FOUND, named once in Tuning Knobs as "when they exist".

### Registry Values
Searched the whole target for the registry's kind, act, condition and knob names and the numeric keys they carry: 236 matching lines. Every value checked against the registry or the owning document. Conflicts: none. Checked: the four `kind_*` entries (body, mass, health, might, slip, armour, footing, holds, rank, `bars`, `villain: false`), the seven `act_*` bands, tells and rests against rule 12's floors, `bar_road_width` 2.8 and `kind_loomer` ("3.0 m against 2.8 m"), all 25 knobs of Tuning Knobs against their registry values, `walk_speed_base`, `back_factor` 0.75, `armour_leak` 0.25, `harm_cap` 999, the first party's health 108, 92, 63, 36 (Heroes and party rule 22).
Systems check by hand: formulas 1 to 7 reproduce at the figures and at their edges (party_blows 51, 31, 13, 7 and 325, 214, 44, 16 as far as rechecked: 51, 31, 13, 7 and 16); the fourth yardstick's six start times (0.7, 1.1, 1.5, 1.0, 1.3, 1.6 s) and the hobbled 0.4 s; AC-14, 15, 23, 25 to 31, 37, 40, 54 and 61 reproduce.

### Required Before Implementation

1. **A solid body 3.0 m across is to stand in a way of 2.8 m or less** (Core Rules rule 20, lines 456-462; Tuning Knobs `bar_road_width`, line 1165; AC-51, lines 1664-1671; AC-68, lines 1754-1757; Edge Cases line 1087). Rule 20: a kind that bars "must be wider than that, twice its radius" and may be placed "only where the way it bars is `bar_road_width` or narrower at its body". AC-68 passes a `loomer` "placed across a way 2.8 m wide" and AC-51 puts it "in a way `bar_road_width` (2.8 m) wide between two walls". The body is the cylinder the game collides with (formula 1: "the volume of the body the game collides with"), and Creature behaviour's rule 1 says a creature "is solid to the world". A cylinder 3.0 m across between walls 2.8 m apart overlaps each wall by 0.1 m; the document does not say whether the placement is refused by collision, the body is pushed out of the way, or a barring creature's body is exempt from the world's walls at the sides. Two programmers would build a placement tool that refuses the very placement AC-68 expects to pass, or one that lets a creature sit inside a wall. This is the fix to the first review's blocker 2 landing in a new contradiction. Fix, either: (a) state in rule 20 that a barring creature's body is not tested against the world's walls at its two sides (it is placed, does not move: `leash_range` 0, Creature behaviour rule 25, and it is a wall to the party by Party movement rule 14), and that the way is measured between the walls at the height of its middle; add this to AC-68 as an expected result ("the creature is placed and its body is inside the walls by 0.1 m on each side"); or (b) define the road's width as the width of the clear ground and let the walls stand back above the road at the creature's height, and say so in rule 20 and AC-51. Creature behaviour's rule 1 may need one clause ("except a barring creature at its placement, rule 25") if (a) is taken: that is a change in `design/gdd/creature-behaviour.md`.

### Recommended Revisions

1. **AC-50 points at the wrong criteria** [QA] (AC-50, lines 1661-1663). "The condition marks and 'steadied' pin of HUD rule 30 are tested by Combat presentation's AC-60 and AC-61." Combat presentation's AC-60 tests a poisoned, hobbled and dazed Mossback's body effects and AC-61 tests refusals; neither looks at the read tag. HUD's own AC-71 (hud.md line 2012) is the criterion that tests the marks and the pin. Fix: cite `hud.md` AC-71. The same wrong pair may be carried into the HUD's note; check it when fixing.
2. **A villain's rank and which checks bind it** [systems] (rule 16, lines 373-376; rule 1 `rank`, line 172; rule 8, line 274). Rule 1 refuses a kind whose `rank` is not 1 to 5; rule 16 says a villain is "off the ladder" and exempts it from rules 10 to 14 only. Nothing says whether a villain has a rank, whether rule 8's "a kind of rank 5 is immune to the `mind` family" applies to it, or whether rule 15's width check (rule 20) and sense check (rule 21) bind it. AC-35 gives the made-up villain no rank. Fix: one sentence in rule 16 ("a villain's `rank` is [any of 1 to 5 / ignored]; rules 8, 20 and 21 [do / do not] bind it"), and a rank in AC-35's made-up kind.
3. **The size-is-rank rule is a rule on mass only** [game-designer] (rule 10 line 292, rule 20 line 462, Visual/Audio lines 1213 and 1240). First review's Recommended 2, not taken. "Its size on screen is its rank" and "no kind of a lower rank may look larger on screen than one of a higher rank at the same distance" are not checked by anything on data: a rank 1 kind 8 m tall and 0.1 m thick passes rule 10. Fix: a check on height by rank (bands), reported as rule 15 reports, or say in rule 20 that for kinds beyond the first four it is the art director's sign-off (AC-17, AC-51) that holds it.
4. **Standing from one act and a mean of four** [systems] (formulas 2 and 3, lines 724-788; Open Questions line 1823). First review's Recommended 1. It is now disclosed and carried in Open Questions, which is an honest answer for the first four kinds, none of which has an armour-ignoring or ward-evading lesser act. It is still a gap in rule 17's own promise ("It cannot say *slight* of something that kills", line 136). Fix: before the next kind with such an act is written, either work the heavy act as the one with the most harm against these four heroes, or cap each hero's blow count at `fair_blows` in the mean, and add one criterion with a skewed party (health limits 36, 36, 36, 999 and a blow of 40: party_blows 28, "a fair fight", with one blow downing three heroes).
5. **AC-65 lists two knobs where the rule resets more** [QA] (AC-65, lines 1742-1744; Tuning Knobs lines 1169-1171; Edge Cases lines 1002-1007). The rule: "every knob of this document that it names goes back to its first value". With `creature_failing_pct` 60 the relation names `creature_hurt_pct` too; with `dangerous_blows` 1 it names `not_today_blows`, `dangerous_blows` and, through the second relation, `fair_blows`. The criterion expects "the first values, 25 and 4". Fix: list the six knobs and their first values in the THEN, and say that each failed relation is reported once.

### Specialist Disagreements
None; there were no specialists.

### Nice-to-Have
1. Game Feel's "shown within 2 frames" (line 1285) against HUD rule 30's "in that frame": say the 2 frames are the HUD's draw time (first review's Nice-to-Have 2, unchanged).
2. Rule 13's title, "No one blow ends a fresh party" (line 335), is true of the first party's health (36 to 108) only; a party of four heroes of 20 health is downed by a blow of 40 on `all`. Say "the first party" in the title or in the Open Questions row (line 1795).
3. A relation reset to "first values" may itself break a relation with a knob owned elsewhere (for example `grim_speed_max` reset to 4.5 while Party movement's `walk_speed_base` is tuned to 4.0). The document says other owners' knobs are left alone; one line on what is then reported would close it.
4. Formula 7's `acos` argument should be clamped to -1..1 in the data note, since a unit vector's rounding can leave it outside by a hair.
5. Performance (first review's Nice-to-Have 5): say that only creatures within `read_range` are tested each frame and that standing is recomputed on a stat change, not every frame. Under R14 nothing here needs a time criterion.

### Senior Verdict [creative-director]
Not run (lean mode, no specialists). Reviewer's own reading: the design still delivers "I looked, I knew, and I chose". The first review's fixes are in and are sound, and the document is stronger for them: a field for the villain, a stated road width, a read that matches what HUD and Combat presentation drew, and criteria that can pass. The one defect left that stops a programmer is geometric and local (the body that is wider than the road must be allowed to stand in it). The honest costs the document names, the tame gate, the pack that reads lighter, cheap patience until 24 Attrition exists, and the two combat-room predictions of R39, are open questions and not defects, and none contradicts Pillar 2, 3 or 4.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). Seven formulas and four yardsticks, a data reader with about a dozen checks, two state machines (hurt state, the read) and a standing table, more than 15 dependencies, and one architecture decision still open (where creature stats live, Open Questions). Not XL.

### Verdict: NEEDS REVISION
One blocking item (item 1 above), fixable in this document with, for option (a), one clause in Creature behaviour's rule 1. After it is fixed a re-read of rule 20, AC-51 and AC-68 is enough.

### First review's blocking items

| # | First review's blocking item | Status |
|---|------------------------------|--------|
| 1 | AC-54 asserts "(Hurt, Failing)" for a `plodder` going from 100 to 35 of 160 | ANSWERED (AC-54, line 1684: "hurt state changed" (Hale, Failing); 100 of 160 is Hale by formula 4 and 35 is Failing, 3,500 ≤ 4,000, which agrees with AC-15) |
| 2 | The `loomer`'s 3.0 m body cannot be "wider than a 4 m road"; no road width defined | ANSWERED in what it asked (rule 20 line 456 defines `bar_road_width` 2.8 m, a kind that `bars` must be wider, rule 15 checks it, AC-67 and AC-68 test it, registry and Creature behaviour rule 25 and Party movement carry it; AC-51 now uses 2.8 m). The fix opens a new blocking item: the body is solid and wider than the way (Required item 1) |
| 3 | The villain mark in rule 16 and AC-35 is not a field | ANSWERED (rule 1 line 181 adds `villain` and says it, not `alone`, is the mark; Interactions line 680 and Dependencies line 1108 agree; AC-35 line 1582 writes the field; the registry has `villain: false` on all four kinds). A rank for a villain is left open (Recommended 2) |
| 4 | The read is "name, standing, hurt word and nothing else" but HUD rule 30 and Combat presentation rule 42 add condition marks and a "steadied" pin | ANSWERED (rule 18 lines 434-440 and rule 19 lines 445-446 carry the marks, say they come from Conditions and that this system's announcements carry words alone; UI row line 1351, Visual/Audio line 1219 and Interactions lines 678 and 685 agree; AC-50 line 1657 runs on creatures bearing no condition). The AC points to the wrong test of the marks (Recommended 1) |
| 5 | AC-02 "each is reported once" cannot pass beside rule 15 | ANSWERED (AC-02, lines 1433-1437: "reported once for its limit", the test counts limit reports only, and the band reports are AC-25's) |

Result: 5 of 5 answered; 1 new blocking item.

### Other documents
- `design/gdd/creature-behaviour.md`, rule 1 (line 186) and rule 25: only if Required item 1 is taken as option (a): one clause that a barring creature's body is not tested against the sides of the way it is placed across, so that a body of 3.0 m may stand in a way of 2.8 m.
- `design/gdd/hud.md`: if Recommended 1 is taken, check that HUD rule 30's own note ("tested here by AC-71", line 654) is the only test pointer; no change is asked of it.
- `design/registry/entities.yaml`: no change asked; `kind_loomer` notes and `bar_road_width` already agree with the target. If Required item 1 is fixed by option (b), the notes on `bar_road_width` ("the widest clear way ... stand across") would need the same wording as rule 20.

### Could not check
- AC-13, AC-17, AC-51 and the Feel criteria need pictures or people; judged for testability, not run.
- Hero actions, Sound playback and mix, Game flow, Interface foundation and the art bible were not read this time; the hero acts' figures were taken from the target's yardstick 2 and registry entries as in the first review, and spot checks of that table were not repeated beyond the stagger lines of yardstick 1.
- Conditions was searched for `no_acts` and `steadied` only; its rules 14 and 15 on how a mark is laid were not re-read.

## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 1
Summary: This entry is a closing check: the diff since ace58a1 was read in full and every section it touches (Overview, Core Rules 3 and 20, Interactions, Formula 2, Edge Cases, Tuning Knobs, Visual/Audio, Acceptance Criteria AC-50, 51, 65, 68, 69, Open Questions) was re-read whole; untouched sections stand on the second review. The one blocking item, a 3.0 m solid body in a way of 2.8 m or less, is answered by ruling R45: the road (`bar_road_width`, for the check on data) is told apart from the clear way (body to under body plus `bar_way_slack`, 0.6 m), and rule 20, the edge cases, AC-51, AC-68 and AC-69 agree with it and with the registry. R45, R46, R71 and R75 are carried as ruled, and the changes broke nothing inside the document.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Open Questions, the row "The road a barring creature stands across has a width" (line 1867): its question column still says the creature "may be placed only across a way that narrow or narrower"; the Resolution column corrects it (R45), but the question text now reads against rule 20. Reword the question column.
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 736488658b6b566c3c99805b67be2d9a9ca9f385
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 273a9e07d0072cfc8a2e124b32ff05ea5c563095
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 5d0cb645a76dc7019a4f9ab92ef9827a60be674b
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 9473ef22f4011e5fbfce0fdc3d77b2c68948e567
Reviewed-Content-Hash: design/gdd/game-concept.md cedea406123bd90c4ba4a3584f18b25663c2306a

## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches (Core Rules rule 25's note on the weight of each act, and the Open Questions road-width row) was re-read whole; untouched sections stand on the earlier reviews. The stone note carries R80 and agrees with Creature behaviour's `sling_shot` row (drawn 0.2 m, hit radius 0.15 m); the road-width question now reads as rule 20 and R45 do. Structure check shows all 8 sections.
Prior verdict resolved: Yes (1 of 1 recommended revisions of the closing check applied)
Findings:
- none
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 56595b9a0071e6d2964ec515593b2260cea274a6
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 711f892836138a259ca95d5fe88db33a10890f83

## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change between 7981e1a and 2754054; the registry's two changes (`speed_floor` on `target_speed`, the new `idle_gap` formula) were read against it, and the document mentions none of `target_speed`, `speed_floor`, `idle_gap` or the idle gap knobs. Everything else stands on the earlier reviews.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 56595b9a0071e6d2964ec515593b2260cea274a6
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 711f892836138a259ca95d5fe88db33a10890f83

## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: Read the diff of this document and of the registry from 2754054 to 7f95b04, after the third cross-document check and ruling R91: the header Status line and the stone's shadow sentence (now "at the starting `shadow_min`, 0.15 m", matching the registry's 0.15 and a 0.2 m stone). Everything else stands on the earlier reviews; related documents stamped here were covered by today's cross-document check, not re-read whole.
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
Summary: Read the diff of this document and of the registry from 7f95b04 to f792e54, after the fourth cross-document check and rulings R92 to R95: rule 11's "no bow being drawn" caveat, prediction (b) and its Open Questions row, and the note under yardstick 4. The new figures work again (3.75 × 0.75 = 2.81 m/s while drawing; 3.41 m/s averaged, 0.41 m/s over a `plodder`'s 3.0, matching Hero actions' edge case) and the caveats agree with rules 11 and 25 and the registry; everything else stands on the earlier reviews, and related documents stamped here were covered by today's cross-document check, not re-read whole.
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
Reviewed-Content-Hash: design/gdd/heroes-and-party.md f156a23fa54746da7ed57409bcef9e59bf44dfe2
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 9e498b8e2d6c3dc3d36083cb91680143fe4b087f
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/interface-foundation.md dfdb7dd2b81170f03a055ea18b71d155ed0fb9cc
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 6ccb10d216a5f366ab2f3ef3ac0f68cd7e71635d
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d42c64db544d187760e3c0af5ffa75b32efabc1f
Reviewed-Content-Hash: design/gdd/systems-index.md a14cb863ec73e428f1928357c25f0baa8bbab6d1
Reviewed-Content-Hash: design/registry/entities.yaml 27e5c7478b94b7ee2b52272ffa17e2ff7af1086b

## Review — 2026-12-12 (stamp after ruling R96) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change between f792e54 and 638b7f0; the registry's two changed notes (`body_radius` and `body_height` now name an upright cylinder flat at both ends, values unchanged) were read against it, and its only uses of `body_radius` (rule 20 and the `bar_way_slack` knob and relation: twice 0.4 m is 0.8 m) assume nothing about rounded ends. Everything else stands on the earlier reviews; related documents stamped here were covered by the cross-document confirming look, not re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md 2aa16c9c98794247dd6f97709a086d670b8816ba
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 458de9063d8a5064eabb85f25a2841c93c8dea94
Reviewed-Content-Hash: design/gdd/conditions.md 4710d2a92d198ee0a9f746a1c4a6459604c86bad
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 566bbf2f16ec37d9ef4f2b13fd2c5fed83358a04
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 19a41dbd70b32cc4005bfc610d16723bdfffe4f2
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 7b9b6fa5275846098973796d6490e0b03f839754
Reviewed-Content-Hash: design/gdd/heroes-and-party.md f156a23fa54746da7ed57409bcef9e59bf44dfe2
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 9e498b8e2d6c3dc3d36083cb91680143fe4b087f
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/interface-foundation.md dfdb7dd2b81170f03a055ea18b71d155ed0fb9cc
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md f94033b7c3171f33c1ecb6789b06c1499f8ff188
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 788ba6d0bce9b018aca3c65043af1c2978f8a63b
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R98) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R98 carried into this document what the last architecture records settled. In Creature roster and threat reading, rule 2 gained the line that 24 creatures may be awake in one place, a proposed figure held by the architecture records, and that a place with more is refused when it is baked. No value in the registry changed. The verdict of the previous entry stands.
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
Summary: Ruling R99 changed nothing in this document. Cross-document files changed; this document's text did not. R99 changed Combat presentation and feedback, Conditions, Creature behaviour, Game flow, Heroes and party, Hits, damage and defence, HUD and Party movement and camera, which this log stamps; those changes are readings and small corrections and do not contradict this document. No value in the registry changed. The verdict of the previous entry stands.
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
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 4056ddc96445e1b7d74b5acfffbba7a240388df8
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md f0b33483bd055fcfd0a332f06b6927a03564b945
Reviewed-Content-Hash: design/gdd/hud.md 188615d5021dc4f26be16756d30a33b9b63ba541
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 4cb061c6486ca02e097678cc79a1cb0d4e060600
Reviewed-Content-Hash: design/gdd/systems-index.md b79f46e1671df304f7ddd62d4363d77530d955c7
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
