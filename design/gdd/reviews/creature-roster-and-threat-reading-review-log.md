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
