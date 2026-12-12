# Review log: design/gdd/game-concept.md

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope: concept document; the 8-section check does not apply
Scope signal: M
Specialists: none (lean, one independent reviewer)
Blocking items: 3 | Recommended: 7
Summary: The concept has content, five pillars, a Visual Identity Anchor (one-line rule plus three principles), an understandable core loop and a named audience, so the concept gate's checks pass. It is internally consistent except for Pillar 2 against the sealed heart. Several statements have been overtaken by later records: the engine is chosen and running, the MVP proofs are now built as real pieces in a different order, the Next Steps list is out of date, and about half of the Open Questions are answered.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Technical Considerations / Risks / MVP step 0 / Next Steps: say no engine is chosen and that running one in the cloud container is unverified; Godot 4.7.2 is pinned and running, and line 368 of the same document already names it.
- [BLOCKING] Game Pillars, Pillar 2: "No door ever keeps you from new ground" contradicts the sealed heart that "opens with things found out in the world"; the single sanctioned lock is recorded only in the systems index.
- [BLOCKING] MVP Definition and Next Steps: the grey-box proofs, their order and the "/prototype browser sketch before any engine" step are overtaken by the roadmap (built in src/, nothing thrown away, walk before fight).
- [RECOMMENDED] Scope Tiers: "Every system" for Tier 1 and the word "MVP" disagree with the systems index (47 systems, 2 at Full Vision; index MVP is the combat room only).
- [RECOMMENDED] Open Questions: experience from kills, how an act is shown, the party's shadow, and dying/travel/crossing ownership are answered or assigned elsewhere.
- [RECOMMENDED] MVP step 1: "three enemy types" against system 13 and roadmap Milestone 3, which have four creatures including the too-strong one.
- [RECOMMENDED] Core Identity and Scope Tiers: calendar estimates (10-20 weeks MVP) against the roadmap's session estimates.
- [RECOMMENDED] Header and Next Steps: Pillar 5 wording still recorded as not re-reviewed; no review record found.
- [RECOMMENDED] Technical Considerations item 1: Compatibility renderer against project.yaml `rendering: "Forward+"`.
- [RECOMMENDED] Core Identity vs Session-Level: session length 1 to 2 hours against 30 to 120 minutes.
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106
Reviewed-Content-Hash: production/roadmap.md 4a4b1d4e2cf1512622d717011f00ad737311c94a
Reviewed-Content-Hash: .claude/skills/gate-check/references/gate-systems-design.md 573ef7932b7116fafd7905dff85a793357ec0a8d
Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8
Reviewed-Content-Hash: design/art/art-bible.md dbf7926c6650b6a822d746eb9a88c70e558c3482
Reviewed-Content-Hash: project.yaml 64f01c2983566fb474afb0b77d8802ea549cff38

### Full report

## Design Review: The Folded Kingdom, game concept
Specialists consulted: none (lean; the three standing checks were applied by the reviewer)
Re-review: No — first review

### Completeness
The 8-section checklist does not apply (concept document). The concept gate (`gate-systems-design.md`) was applied instead:
- Document exists and has content: PASS (489 lines).
- Pillars defined: PASS. Five pillars with design tests, intended tensions and eight anti-pillars (lines 170 to 249).
- Visual Identity Anchor section with a one-line visual rule and at least two supporting principles: PASS. Line 257 gives the rule; lines 262 to 266 give three principles, each with a design test.
- Core loop described and understandable: PASS. Four time scales and retention hooks (lines 133 to 166).
- Target audience identified: PASS. Core Identity line 31, Bartle/Quantic Foundry notes, Target Player Profile (lines 339 to 349).
- Not part of the gate but noted: no prototype report (`prototypes/` holds a look-test room and an interface mock-up, not a core-loop prototype); the gate lists this as recommended only.

### Dependency Graph
A concept names no dependencies. Documents it points to: `design/gdd/systems-index.md` (exists), `design/gdd/input-and-bindings.md` (exists), art bible (`design/art/art-bible.md`, exists), `references/` and `references/interface/` (not checked).

### Registry Values
Searched every one of the registry's entry names (with `_` read as `[_ ]`) across the whole concept. It printed 4 lines (117, 279, 283, 360); each is an incidental word match (for example "explorers", "characters do not shadow themselves"), not a registry value. The registry holds system-level entities and the concept states none of their values, so there was nothing to contradict. Not cross-checked: the numeric figures in the concept (960 by 540, 300 to 600 triangles, tier hours) are not registry entries.

### Required Before Implementation

1. **Engine: the concept contradicts itself and is overtaken.** Lines 8 ("no engine is chosen"), 357 ("None recommended here ... `/setup-engine` chooses"), 404 ("NOT ASSESSED until an engine is chosen"), 416 ("Whether an engine can be run and screenshotted in the cloud containers ... is unverified"), 434 ("Which engine ...") and 445 (MVP step 0) all treat the engine as open. Line 368 of the same document says "The look-test room does all of this in Godot 4.7.2's Compatibility renderer". Later record: `project.yaml` `engine: Godot 4.7.2`; `docs/engine-reference/godot/VERSION.md` ("Installed at pin time ... probed ... `godot --version` in the agents' cloud container"); `prototypes/look-test-room/` with `shots/`; the art bible. A reader starting from the concept would run an engine choice that is done, or would think rendering is unassessed. Fix: record Godot 4.7.2 as chosen (point to `project.yaml`); mark step 0 done; change the TD-FEASIBILITY note on line 8 and line 404 to "engine-specific feasibility assessed for rendering only (look-test room); combat feel, saves and loading not yet assessed"; delete line 434's engine question and line 416 risk 6 (keep the music and 3D art source questions). Also line 368 says Compatibility renderer while `project.yaml` says `rendering: "Forward+"`: reconcile in the concept or the config (this one is Recommended 6).

2. **Pillar 2 against the sealed heart (lines 192 to 194 against 159 to 160 and 435).** Pillar 2: "Every road is open from the first minute. No door ever keeps you from new ground". Long-Term Progression: the sealed heart "opens with things found out in the world, not with story flags"; Open Questions: "What opens the sealed heart, and how many of those things are there?" The sealed heart is a door that keeps the party from ground, so the pillar's own design test ("If we're debating a locked door ... picks the monster") forbids it. The resolution exists only in the systems index, "Creative Director Note (Alpha)": "One lock only (21, 17): the sealed heart is the single sanctioned lock, and its document says so and why." The concept does not say it. Fix: add to Pillar 2 one sentence: the sealed heart is the single sanctioned lock; it opens by things found in the world and no key gates new ground otherwise; and mention it in anti-pillars. Add the index's rule that a villain's arena never traps the party as a way to keep it from ground.

3. **MVP Definition and Next Steps against the roadmap.** (a) Lines 446 to 449 call the proofs "grey-box"; Scope Tiers line 465 calls the MVP "proof, not shippable". `production/roadmap.md`, "How it is built" 1: "Nothing after the look tests is thrown away. Every milestone below is built in the game proper (`src/`) ... The concept's grey-box proofs are built as the first real pieces". (b) Order: the concept says "(in this order)" combat room (step 1), then mountain (step 2). The roadmap puts Milestone 2 "The walk" (one real place, "the gorge") before Milestone 3 "The fight", and says "Milestones 2 and 3 answer the concept's MVP steps 1 and 2". Step 2's content ("the visible mountain at final scale ... frame time and memory measured") is not in Milestone 2's row, which is a walkable gorge with HUD frame, map and sound bed. (c) Line 479: "`/prototype` — a playable browser sketch of the core loop ... before any engine" is contradicted by the same roadmap rule and the chosen engine. (d) Lines 477 to 488: `/art-bible`, `/map-systems` and `/design-system` have been done (13 documents, an art bible, a systems index); `/design-review` of the concept is this review. Fix: rewrite MVP step wording as "built as real pieces under tests" with a pointer to the roadmap; state that step 2's measurements (final-scale mountain, sealed heart in view from the sanctuary, frame time and memory) are carried by a named roadmap milestone, or say they were moved; replace the Next Steps list with a pointer to the roadmap and the index's Next Steps. Roadmap change: Milestone 2 should say where the mountain-at-scale measurement lands (see Other documents).

### Recommended Revisions

1. **Scope Tiers: terms disagree with the index.** Line 466 "Tier 1 ... Features: Every system" and the term "MVP". Index Overview: 47 systems of which 2 are Full Vision ("Store features; set-piece stealth", "Later") and "MVP | 13 | The grey-box combat room ... MVP step 1"; "Vertical Slice 16 ... MVP steps 2 to 6"; "Alpha 16 ... Needed for Tier 1". In the concept "MVP" is steps 0 to 6. Fix: in Scope Tiers add one line mapping the concept's MVP to the index's MVP plus Vertical Slice and Tier 1 to Alpha; change "Every system" to "Every system except store features and set-piece stealth (index: Full Vision), unless the owner promotes them". Release (roadmap Milestone 6) lists "the store", so state whether store features are in Tier 1.

2. **Open Questions answered or assigned since** (lines 420 to 434). Quote and later decision:
   - "Do kills grant any experience at all? Decide with the progression design." The index (line 213) says "Experience, levels and skill points are not a system"; `creature-roster-and-threat-reading.md` decides "killing earns nothing by itself" (index Next Steps). Mark decided, leaving only the owner's word.
   - "How is one hero's committed act shown with no visible hands: portraits, overlays, sound?" Decided by systems 8, 30 and 31: a brass lozenge with seven looks on each hero's board, a yoke for who is up, wind-up sounds built to the act's exact length (index Next Steps, systems 8, 30, 31). Owner has not seen the picture.
   - "Does the party cast a shadow on the ground? Does it carry a light?" System 31 (index): "nothing of the party is drawn in the world, so no hands, no weapon ..., no body and no shadow". The light question stays open.
   - "What does dying cost? Decide in the first system design." Assigned to system 15 with the amounts owned by 24 (index, High-Risk Systems); no earlier document may assume an answer. Still open, but its place is now named.
   - "Is there any travel between rest shrines" is assigned to system 15 (index, "Left out on purpose"). "Is a crossing between regions seamless or a short load" is assigned to system 3 (already in the concept).
   - "Is there set-piece stealth?" The index tiers it Full Vision (system 46), tentative.
   - "Which engine" decided (see Required 1).
   Fix: strike or mark each, with the document that decided it.

3. **MVP step 1: "three enemy types (one slow and readable, one fast, one ranged)"** against the index (system 13 row, "a fourth creature, too strong for the first party, is added to the combat room", the `loomer`) and roadmap Milestone 3 ("four creatures"). Line 454 allows "more than three enemy types plus the too-strong one", so the concept can read either way. Fix: say "three enemy types plus one too strong to face" in step 1, and keep the two-region loop's too-strong enemy (step 4) as the same creature. Also step 1's pass test "testers time actions against tells without watching the interface" sits against system 31's note that "with the sound off a hero's wind-up is read on the plate alone"; say which cue the pass counts (sound, plate, or either).

4. **Estimates in two units.** Concept: MVP "10-20 weeks"; Tier 1 "10-24 months". Roadmap: sessions (Milestones 0 to 4 total about 22 to 35 sessions) and "Milestone 5 is not estimated ... estimated when Milestone 3 ends". The index says the pace has not been converted ("No calendar estimate is given from one day of data"). Fix: add under the table "Superseded for planning by `production/roadmap.md` Estimates; re-estimate at the end of Milestone 3", replacing "after MVP steps 1 and 2" (line 35).

5. **Pillar 5 wording not re-reviewed (line 6, line 482).** "that wording has NOT been re-reviewed" and Next Steps asks for "the creative director's look at Pillar 5 as reworded". I found no record of that look in the index, art bible grep results or roadmap. The wording has since been used by `game-flow.md` and `conditions.md` ("usability always respects the player's time"). Fix: record the look or note it as still owed in the roadmap's Open list; otherwise a reader cannot tell if the pillar is settled.

6. **Technical Considerations item 1 names the Compatibility renderer** ("The look-test room does all of this in Godot 4.7.2's Compatibility renderer") while `project.yaml` sets `rendering: "Forward+"`. One of them is wrong or the intent changed. Fix: state which renderer the game uses and why, in the concept or in an ADR (roadmap Milestone 1 owns the picture decision).

7. **Session length.** Core Identity and Target Player Profile: "1 to 2 hours"; Session-Level loop: "30-120 minutes"; roadmap Milestone 4: "Thirty to sixty minutes of the real game". Pick one range for sessions and call the 30 to 60 minutes a build length, not a session.

### Specialist Disagreements
None (no specialists in lean mode).

### Nice-to-Have
- Line 284 says hero portraits "with health bars". It is the owner's wording (art bible quotes it) so it was not reviewed; system 30 (`hud.md`, rules 10 and 15) renders health as levels in glass and bites on the board with no numbers. A pointer to `design/gdd/hud.md` in that bullet would stop a reader drawing numeric bars.
- Line 63 to 66 names the discarded concept ideas by title; fine, but "Court of Masques" etc. are not referenced anywhere else. No action needed.
- The header block (lines 6 to 9) could carry a one-line "overtaken" note once the Required items are applied.

### Senior Verdict
No creative-director role in lean mode; the reviewer's synthesis: the concept's design content (pillars, loop, anchor, audience) is sound and consistent apart from Pillar 2's absolute wording against the sealed heart. The problem is age. Nine days of decisions (engine, art bible, thirteen system documents, roadmap) have moved the practical facts, and a person who starts from the concept would plan around a missing engine, throwaway grey-boxes and a browser prototype. The three required items are all small edits.

### Scope Signal
Rough scope signal: M for revising the concept (about a dozen edits in 6 sections, no new ADR). Producer should verify.

### Statement-by-statement list of statements the later record has overtaken
| Concept line | Statement | Later decision and where |
|---|---|---|
| 8, 357, 404, 416, 434, 445, 480 | No engine is chosen; engine run unverified; `/setup-engine` chooses | Godot 4.7.2 in `project.yaml`, `docs/engine-reference/godot/VERSION.md`, `prototypes/look-test-room/` |
| 192 to 194 | "No door ever keeps you from new ground" | Index, Priority Tiers, CD note (Alpha): "the sealed heart is the single sanctioned lock" |
| 35, 465 | MVP "10-20 weeks"; re-estimate after MVP steps 1 and 2 | Roadmap, Estimates: sessions; re-estimate when Milestone 3 ends; index Next Steps: no calendar estimate |
| 446 to 449, 465 | Grey-box proofs; MVP "proof, not shippable"; step order 1 then 2 | Roadmap, How it is built 1 (real pieces, nothing thrown away); Milestones 2 (walk) before 3 (fight) |
| 446 | "three enemy types" in the combat room | Index Next Steps (system 13): fourth creature, the `loomer`; roadmap Milestone 3: four creatures |
| 466 | Tier 1 "Features: Every system" | Index Overview: 2 systems at Full Vision; roadmap Milestone 6 lists the store |
| 422 | "Do kills grant any experience at all?" | Index line 213 and system 13: killing earns nothing by itself |
| 428 | How an act is shown with no visible hands | Systems 8, 30, 31 (index Next Steps) |
| 429 | Does the party cast a shadow | System 31: no body, no shadow |
| 479 to 488 | Next Steps list (`/prototype` browser sketch, `/art-bible`, `/map-systems`, `/design-system`) | Art bible, systems index with 13 documents written; roadmap rule 1 |
| 368 | Compatibility renderer | `project.yaml` `rendering: "Forward+"` |

### Verdict: NEEDS REVISION

## Review — 2026-12-12 — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope: concept document; the 8-section check does not apply (judged as a concept: pillars, anti-pillars, core loop, scope tiers, risks, agreement with the 13 system documents, the index, the roadmap and rulings R1 to R44)
Scope signal: S
Specialists: none (lean, one independent reviewer)
Blocking items: 0 | Recommended: 4
Summary: All three blocking items of the first review are answered in the text (engine, Pillar 2's single lock, MVP and Next Steps against the roadmap), and the document follows R11. The concept is complete (five pillars, nine anti-pillars, four-scale core loop, scope tiers, risks) and consistent inside itself. What is left is wording: Pillar 2's first sentence is still absolute, Tier 2 and 3 do not say where store features and stealth land, the go/no-go names no tester count, and the renderer line does not point to the proposed ADR-0002. Four system documents still quote the concept's old go/no-go wording.
Prior verdict resolved: Yes (3 of 3 blocking items answered)
Findings:
- [RECOMMENDED] Game Pillars, Pillar 2 (line 192): "No door ever keeps you from new ground" is still absolute; the exception comes two lines later (196 to 200). Say "No door but the sealed heart".
- [RECOMMENDED] Scope Tiers (lines 487 to 492): Tier 2 and Tier 3 say "Same systems", which leaves store features (44) and set-piece stealth (46) in no tier; the index gives Full Vision target "Release" while the roadmap leaves store features out of Milestone 6.
- [RECOMMENDED] MVP step 1 (line 464): "testers time actions against tells ... the controller scores about as well" names no tester count or threshold, and says "The owner playtests"; hero-actions and the creature roster use six new players, 15 percentage points and 5 in 6.
- [RECOMMENDED] Technical Considerations item 1 (line 376): says the renderer is open and not picked; `docs/architecture/adr-0002-rendering-path.md` (Proposed) now proposes Compatibility while `project.yaml` still says Forward+. Add the pointer.
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317
Reviewed-Content-Hash: production/roadmap.md 27890bc43457fb96c04ddfb58bf6b0bcbd8dc545
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 36e87ceb8b859c5934467609c48ef4575775a991
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 269e4611c4ed114d575d49c53c67a28a7cbfecc1
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b6c24fa3cc5ee35b201f97f5f3804cefffd421e1
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-12.md 50edd43ef6c0933adfb655fdd88874a8e1eaad02
Reviewed-Content-Hash: design/art/art-bible.md 7aed66e3f3205a9b5c47e75e014d9c966706c2c4
Reviewed-Content-Hash: docs/architecture/adr-0002-rendering-path.md d1f973190bf3e57373d68ea9af19f29bd2a28c8c
Reviewed-Content-Hash: project.yaml 4224ab592d765851aa9c4293d82349d53d5b6afb

### Full report (second review)

## Design Review: The Folded Kingdom, game concept
Specialists consulted: none (lean; the three standing checks were applied by the reviewer)
Re-review: Yes — prior verdict was NEEDS REVISION on 2026-12-12

### Completeness
The 8-section checklist does not apply (concept document; `gdd-structure-check.sh` reports none of the 8 headings, as expected). Judged as a concept, read whole (514 lines, by ranges):
- Pillars: PASS. Five pillars with design tests (lines 172 to 238), intended tensions (240 to 244).
- Anti-pillars: PASS. Nine (248 to 256); the locked-door line now names the sealed heart as the one exception.
- Core loop: PASS. Four time scales and retention hooks (133 to 166).
- Scope tiers and MVP: PASS. MVP steps 0 to 6 (463 to 469), mapping to the index (483 to 485), four tiers (487 to 497).
- Risks: PASS. Design, technical, market, scope risks and open questions (393 to 447), each decided item marked with its deciding document or "decided at revision, owner may overrule".
- Visual Identity Anchor: PASS (rule at 264, three principles 269 to 274).
- Audience: PASS (Core Identity 31; Target Player Profile 346 to 356).
Internal consistency: engine (8, 364, 412, 424, 442, 463) says one thing; session length 30 minutes to 2 hours at 33, 148, 352, 447; enemy count "three plus one too strong" at 464 and 473; tier content at 370 and 490 to 492 agree; the sealed heart is a lock at 159, 196, 249 and 432 and nowhere denied. No contradiction found.

### Dependency Graph
A concept names no dependencies. Documents it points to, all present: `systems-index.md`, `input-and-bindings.md`, `design/art/art-bible.md`, `production/roadmap.md`, `docs/engine-reference/godot/VERSION.md`, `prototypes/look-test-room/`, the thirteen system documents it names by path (creature-roster-and-threat-reading.md, hud.md, combat-presentation-and-feedback.md). `references/` not checked.

### Registry Values
The concept states no registry entity values (361 entries, all system-level). Earlier search by entry names printed only incidental word matches; the concept's figures (960 by 540, tile sizes, triangle counts) match the art bible (lines 35, 36, 1109, 1564) and are not registry entries. Nothing to contradict.

### Agreement with the system documents, the index, the roadmap and the rulings
- R11: followed in every part (engine chosen; renderer left to the Milestone 1 record; Pillar 2 names the one lock; MVP proofs built as real pieces with the walk-then-fight order; calendar figures marked superseded at 35 and 480).
- Index: tier map at 483 to 485 matches the index's "How the tiers map" (MVP = step 1; Vertical Slice = steps 2 to 6; Alpha = Tier 1). Pillar 2's "one lock" matches the index's Alpha note ("the sealed heart is the single sanctioned lock"). "No keys" (14, 22) and the "NOT locked doors" anti-pillar agree.
- Roadmap: Tier 1 content (3 regions, 2 dungeons, 2 villains, 5 skeletons, 5 to 8 hours) matches roadmap lines 8 to 11; step 2 is carried by Milestone 2 (roadmap line 44 names the sealed heart in view, a reachable landmark, frame time and memory); Milestone 4 holds steps 3 to 6.
- Creature roster: four creatures, the `loomer`, agree with 464.
- The thirteen documents cite the concept for Pillars 2, 3, 4 and 5, the anti-pillars, the go/no-go and MVP steps 1 and 5; each citation I checked still holds except the quotation noted under Other documents.

### Required Before Implementation
None.

### Recommended Revisions
1. **Pillar 2, line 192.** "Every road is open from the first minute. No door ever keeps you from new ground" is absolute; "The one lock" paragraph (196 to 200) is the exception. A reader of the first paragraph alone (the index and several documents quote it) misses the lock. Fix: "No door but the sealed heart ever keeps you from new ground".
2. **Scope Tiers, lines 487 to 492.** Tier 2 and Tier 3 read "Same systems", meaning Tier 1's list, which excludes store features (44) and set-piece stealth (46). Where those two land is not said; the index's Priority Tiers says Full Vision targets "Release", the roadmap's Milestone 6 says store features "stay in the full vision unless the owner promotes them". Fix: Tier 3 features "Same, plus store features (44) and set-piece stealth (46) if the owner keeps them". Index change below.
3. **MVP step 1, line 464.** The go/no-go (the one gate the concept calls explicit) says "The owner playtests both control schemes" and "testers ... about as well" with no count or threshold. The documents that measure it say otherwise: Hero actions (Feel Acceptance Criteria: at least half of tries; within 15 percentage points) and the roster (at least six new players, five in six pass). Fix: one sentence in step 1, "the owner decides; the measures are those in Hero actions and Creature roster, Feel Acceptance Criteria".
4. **Technical Considerations item 1, line 376.** The renderer is "open"; `docs/architecture/adr-0002-rendering-path.md` (Proposed, 2026-12-12) proposes Compatibility and `project.yaml` line 41 still says `rendering: "Forward+"`. Fix: add "proposed in ADR-0002, not yet accepted; `project.yaml` is not yet changed". Still the concept's job to name, not to pick (R11).

### Specialist Disagreements
None (lean).

### Nice-to-Have
- Line 291 (owner's wording): "four hero portraits with health bars"; `hud.md` draws no health numbers or bars. A pointer to `design/gdd/hud.md` would stop a reader drawing bars.
- Line 42 to 43 (Core Fantasy): "ten hours later" against a first shippable tier of 5 to 8 hours (490).
- Line 54 to 55 (Hook): "broken bridges" is the only mention; the index permits "far-side bars and one-way shortcuts" and does not name a broken bridge as a mechanism.

### Standing checks
- Game design: the document delivers its Core Fantasy through pillars 1 to 3 and the loop; the fantasy's reversal and the fold are testable only from Milestone 4 (the index says so).
- Systems: the concept defines no formulas; its figures (tiers, hours, months) are consistent with one another. Tier 2 totals (5 regions, 5 dungeons, 4 villains, 8 skeletons) sit inside Tier 3's range.
- QA: MVP steps 0, 3, 5 and 6 are pass or fail; step 1 gains its measures from the system documents (Recommended 3); step 2 has no numbers for "frame time and memory" until a reference machine is named (roadmap Milestone 2 says so).

### Senior Verdict
Lean mode has no creative director; the reviewer's synthesis: the revisions did what the first review asked and the concept again matches the record. What remains is wording that a careful reader will trip on once, not something that would make two people build different things.

### Scope Signal
Rough scope signal: S for the remaining wording edits (four sentences). Producer should verify.

### First review's blocking items
| Item | Status |
|---|---|
| 1. Engine: the concept treated the engine as open | ANSWERED. Line 8 (chosen since), 364 (Godot 4.7.2, run and screenshotted), 412, 424 (resolved), 442, 463 (step 0 done), 506 to 507. No "no engine" statement is left except line 8's history. The renderer is left open on purpose (R11), at 376. |
| 2. Pillar 2 against the sealed heart | ANSWERED. Lines 196 to 200 state the single sanctioned lock, that it opens by things found, no other door or key, and that a villain's arena never traps the party; line 249 repeats it in the anti-pillars; 432 and 159 to 160 agree. (First sentence still absolute: Recommended 1.) |
| 3. MVP Definition and Next Steps against the roadmap | ANSWERED. Lines 457 to 462 (real pieces, nothing thrown away, walk then fight, go/no-go before regions), 465 (step 2 carried by Milestone 2), 503 to 514 (overtaken list with each item's fate; `/prototype` withdrawn). |

First review's recommended items: 1 (tier terms), 2 (open questions), 3 (enemy count and which cue), 4 (estimates), 6 (renderer, as R11 allows), 7 (session length) are applied; 5 (Pillar 5 look) is recorded as owed (lines 6 and 510, roadmap Open).

### Other documents
- `design/gdd/creature-behaviour.md` lines 128 to 129, 227, 1683 to 1684 and 2446, and `design/gdd/hero-actions.md` line 126 to 127: they quote the concept as "time actions against tells without watching the interface"; the concept now reads "reading the creature and the sound without watching the hero plates". Update the quotations.
- `design/gdd/creature-roster-and-threat-reading.md` lines 94 and 1797: "the concept asked for three" / "The concept asks that room for three"; the concept now says three plus the `loomer`. Update.
- `design/gdd/systems-index.md` lines 28 to 33 and 300 to 303: "grey-box" for the combat room and mountain (the concept and roadmap now say real pieces), and Full Vision "Release" against the roadmap's Milestone 6; say that Milestone 2 (step 2) is built before Milestone 3 (step 1).
- `project.yaml` line 41 or ADR-0002: the renderer disagrees (Forward+ against a proposed Compatibility); settle when ADR-0002 is accepted.

### Not checked
`references/` and `references/interface/` (existence only by the concept's own claim); the hud.md and conditions.md citations of the concept were read only through grep lines; no run of the game.

### Verdict: APPROVED

## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: S
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This entry is a closing check. The diff since ace58a1 was read in full and every section it touches (Pillar 2, Technical Considerations, Open Questions, MVP Definition, Scope Tiers) was re-read whole; untouched sections stand on the second review. All four recommended revisions of the second review are applied (Pillar 2 line 192 now says "No door but the sealed heart"; Tier 2 and 3 say "Tier 1's systems", with store features (44) and stealth (46) placed in Tier 3; step 1 points to the measures in Hero actions and Creature roster; line 376 names ADR-0002, Proposed, against `project.yaml` Forward+). R77 and R78 are carried: the carried light is answered, not open (Open Questions, torch spell, owner's ruling).
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/game-concept.md cedea406123bd90c4ba4a3584f18b25663c2306a
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83

## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: S
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This entry is a confirming check. The diff from 2a287e9 to 7981e1a was read in full and every section it touches (header note, Pillar 5, Intended tensions, Anti-Pillars, Visual Identity Anchor rendering rules, Next Steps) was re-read whole; untouched sections stand on the earlier reviews. R81 is carried in all six parts (tension reworded, effect cards held to object limits, pointer to the art bible's "## 8. Asset Standards" which exists, anti-pillar exceptions, review note and Next Steps, soft wide mover's shadow with the ADR-0002 pointer and R80's 0.15 m note). No contradiction found.
Prior verdict resolved: Yes (the closing check had no recommended revisions, so 0 of 0)
Findings:
- none
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1
Reviewed-Content-Hash: design/art/art-bible.md 41a84dc894e82ac21bc50d8d9c4c5aa4b630237c
Reviewed-Content-Hash: docs/architecture/adr-0002-rendering-path.md d913ea89744bf3a8f1ab9e593da5bca1d8b0d333

## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: S
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change from 7981e1a to 2754054; the registry's two changes (`target_speed` carrying `speed_floor`, new formula entry `idle_gap`) were read against it, and the concept names none of those terms. Everything else stands on the earlier reviews.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/art/art-bible.md 41a84dc894e82ac21bc50d8d9c4c5aa4b630237c
Reviewed-Content-Hash: docs/architecture/adr-0002-rendering-path.md d913ea89744bf3a8f1ab9e593da5bca1d8b0d333

## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: S
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change from 2754054 to 7f95b04; the registry's diff over that range was checked and no changed or new entry names the concept, and R91 does not name it. Everything else stands on the earlier reviews; the related documents stamped here are covered by today's cross-document check, not re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: .claude/skills/gate-check/references/gate-systems-design.md 573ef7932b7116fafd7905dff85a793357ec0a8d
Reviewed-Content-Hash: design/art/art-bible.md 41a84dc894e82ac21bc50d8d9c4c5aa4b630237c
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 965a8a850516ca33bb93dd29ffbeafc6141070bf
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 4c2fc918e6f29bb959f5ce83b72c520d3e3fc6dc
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 41edf54fe9b571e70838ed5726ed8c00004f1db7
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-12.md d881c8f8c3a98a213d0a477e68fc31acfb5c8fae
Reviewed-Content-Hash: design/gdd/hero-actions.md 11b43aca56dd495fcbd38d0b5e711e31962700c8
Reviewed-Content-Hash: design/gdd/hud.md f494b756a7925bb2d07b600471c0c6cc6f3807d2
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md c745021e4e1ece0d1a59651771c0e15b51d40faf
Reviewed-Content-Hash: design/gdd/systems-index.md 81c301a5d693e9a35271c715b5a3b5c1e478aaf9
Reviewed-Content-Hash: design/registry/entities.yaml 31bbb48d4d3f65ad3c1cf73b86ee5a26a48f22e1
Reviewed-Content-Hash: docs/architecture/adr-0002-rendering-path.md a2466064b28759d419614e703994f4b880d68343
Reviewed-Content-Hash: production/roadmap.md 574ade160a0d61bca6a1bbe06920bcc3b87d8cb3
Reviewed-Content-Hash: project.yaml 4224ab592d765851aa9c4293d82349d53d5b6afb

## Review — 2026-12-12 (stamp after rulings R92 to R95) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: S
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change from 7f95b04 to f792e54; the registry's diff over that range names the concept in no entry. R92 (a bow's draw slows the party by a modifier of -25, from press to release) agrees with the pillars: Pillar 4's test picks the act "that can be punished", the party can still always reposition (a slowed walk is not a stopped one), and "Movement is always free" (line 138) holds as free of locks, not of every modifier. Everything else stands on the earlier reviews; the related documents stamped here are covered by the fourth cross-document check, not re-read whole. The stamp of `production/roadmap.md` has uncommitted changes and its gate line will be rewritten when the gate verdict is recorded, so that stamp goes stale by design.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: .claude/skills/gate-check/references/gate-systems-design.md 573ef7932b7116fafd7905dff85a793357ec0a8d
Reviewed-Content-Hash: design/art/art-bible.md a253aa195b5c5cbdf07052e8416a99d911f971f8
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 458de9063d8a5064eabb85f25a2841c93c8dea94
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 566bbf2f16ec37d9ef4f2b13fd2c5fed83358a04
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 19a41dbd70b32cc4005bfc610d16723bdfffe4f2
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-12.md 2418b641f14954767156c0cdbe70f501c9243c46
Reviewed-Content-Hash: design/gdd/hero-actions.md c872ee2b22d79d65883ac314a9e81a6eaab08498
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d42c64db544d187760e3c0af5ffa75b32efabc1f
Reviewed-Content-Hash: design/gdd/systems-index.md a14cb863ec73e428f1928357c25f0baa8bbab6d1
Reviewed-Content-Hash: design/registry/entities.yaml 27e5c7478b94b7ee2b52272ffa17e2ff7af1086b
Reviewed-Content-Hash: docs/architecture/adr-0002-rendering-path.md fe2675fcbe08e6a44ec8d8847ee92c5cb3934cb7
Reviewed-Content-Hash: production/roadmap.md 60aaed1a66456edf0e2ee3fd40d7b3fa91ecec4e
Reviewed-Content-Hash: project.yaml 4224ab592d765851aa9c4293d82349d53d5b6afb
