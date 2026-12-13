# Review Log: Game Flow (system 6)

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 5 | Recommended: 8
Summary: All 8 required sections are present and the design delivers its Player Fantasy (a stopped world is wholly stopped and resumes exactly). Five defects would make two programmers build different things or stall a required mode: the answer timing of a displaced request, a refused Defeat that is never retried, Defeat's input context, an acceptance criterion that cannot pass as written, and a safe range for `max_world_step` that breaks Creature behaviour. No formula goes degenerate inside its stated ranges.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design rule 8 / States and Transitions table 4: "answers yes or no in that frame" contradicts "Accepted ... becomes Refused" when a higher-priority request displaces it.
- [BLOCKING] Detailed Design rules 8 and 11 / Edge Cases: Defeat (90) loses to Notice (95) in one frame, and "A refused request is not kept for later", so a fallen party can stay in Exploring.
- [BLOCKING] Detailed Design rules 2 and 11: Defeat has two input contexts ("Watching, then Menu") and pause menu "No", against rule 2 (one context) and the Watching definition (only the pause menu opens).
- [BLOCKING] Acceptance Criteria AC-03: Loading is entered "from a test overlay", which rule 11 does not allow, so the criterion cannot pass.
- [BLOCKING] Tuning Knobs `max_world_step`: safe range to 0.25 s breaks Creature behaviour's rule that it "must stay at or under `think_interval`" (0.2 s).
- [RECOMMENDED] Header, Interactions and Dependencies: stale text (concern 1 now answered by Hero actions rule 24; "Only Input and bindings has a design document"); Hero actions, Conditions and other readers missing from the table.
- [RECOMMENDED] Detailed Design rules 8, 11 and 18: no path for an area load from Exploring (Crossing is an overlay, Loading may not be entered from it).
- [RECOMMENDED] Detailed Design rule 13: Defeat and Entrance sit awkwardly against "because a fight begins or ends".
- [RECOMMENDED] Detailed Design rule 15 / AC-15: "next frame after resume_delay" and "first frame at least 0.5 s later" lack a start frame.
- [RECOMMENDED] Detailed Design rule 20 / AC-22: the "reason" values are never listed.
- [RECOMMENDED] Acceptance Criteria: no criterion for rule 18's go-back path, rule 10's top-down order, or two reasons in one frame.
- [RECOMMENDED] Acceptance Criteria AC-30: the 0.05 ms budget names no hardware or build.
- [RECOMMENDED] Registry: `resume_delay`, `slow_max_duration`, `max_stack_depth`, `loading_stall_time`, `max_play_step` and the mode priorities are not registered.
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 523ca167086efb8abf5e03de9dd7818499680b97
Reviewed-Content-Hash: design/gdd/hero-actions.md 2c0bc206ae3e9548ba2b934391e7fc683f3988e4
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3cd312dcd4b34d2bc1e423ca28c5995482deafed
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/creature-behaviour.md c8c4f9982667edb49dc7a30166b42f982f3caadc
Reviewed-Content-Hash: design/gdd/hits-damage-and-defence.md 4374a2cec94eda9fcb3b325e88ceba2f0dd08175
Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md f9792de3a96b4c3c4c3bbe05fa8a73eb90306cca
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4

### Full report

## Design Review: Game Flow
Specialists consulted: none (lean, one independent reviewer). The three standing checks were applied by the reviewer: game design (Player Fantasy), systems (formula boundaries), QA (acceptance criteria).
Re-review: No — first review

Everything below is cited as heading and line number in `design/gdd/game-flow.md` (65,365 bytes, read in full by ranges: lines 1-1008, every section and table). Owner decisions (2026-12-08, "Yes, the world freezes (Recommended)", lines 47-49 and 102-105) were not reviewed.

### Completeness: 8/8 sections present (all REQUIRED at `full`)
`gdd-structure-check.sh` printed PRESENT: Overview, Player Fantasy, Detailed Rules (as `## Detailed Design`), Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria; no ABSENT, no PLACEHOLDER. Spot-read all of them; none is an empty heading. Extra sections present: Summary, Visual/Audio, Game Feel, UI Requirements, Cross-References, Open Questions.

### Dependency Graph
Declared in Dependencies (lines 635-660) and Interactions (lines 371-384):
- ✓ 1 input-and-bindings.md (names Game flow in return: its rule 3, line 125)
- ✓ 2 party-movement-and-camera.md; ✓ 9 hits-damage-and-defence.md; ✓ 12 creature-behaviour.md; ✓ 13 creature-roster-and-threat-reading.md; ✓ 29 interface-foundation.md; ✓ 30 hud.md; ✓ 31 combat-presentation-and-feedback.md; ✓ 36 sound-playback-and-mix.md
- ✓ 8 hero-actions.md exists, and its Dependencies name Game flow (its line 1144), but 8 is absent from this document's Dependencies table (only in Interactions, line 376). Same for 10 conditions.md (see Recommended 1).
- ✗ NOT FOUND, all marked "not yet written" or provisional: 3 World structure and area loading, 5 Interaction, 15 Rest shrines, defeat and return, 27 Save and load, 28 Settings, 32 Hero menus, 33 Map, 34 Conversation and service screens, 35 Title and system menus, 38 People and conversation, 39 Staged entrances.

Bidirectionality of the written pairs holds: Input and bindings, Hero actions, Interface foundation, Creature behaviour, Creature roster, HUD, Hits, Combat presentation, Party movement and Sound each name Game flow.

### Registry Values
Searched the registry for `game-flow` / `Game flow` (about 11 lines) and for each of `max_world_step`, `slow_max`, `resume_delay`, `max_stack`, `stall`, `slow_gap`, `world_speed`, `play_time`. Registry entries owned by this document: `level_in_force` (line 955), `world_step` (971), `max_world_step` (2082). Entries that reference it: `notice_priority` (95), `arrive_time`, `slow_gap` (3.0), `think_interval` (note at 3024), menu-use formula (1542).
- `max_world_step` 0.10 s, safe range 0.05-0.25: matches lines 425, 677, AC-07, AC-31.
- `level_in_force` and `world_step` expressions match formulas 1 and 2.
- `notice_priority` 95 matches rule 11 (line 224).
- `slow_gap` 3.0 s matches the Cross-References row (line 807) and Open Questions (line 1003).
- CONFLICT, see Required 5: registry note on `think_interval` (line 3024): "Game flow's max_world_step must stay at or under it", and `think_interval` is 0.2 s with safe range 0.1-0.5, while this document's safe range for `max_world_step` runs to 0.25 s.
- Not registered (gap, not a conflict): `resume_delay`, `slow_max_duration`, `max_stack_depth`, `loading_stall_time`, `max_play_step`, `pause_on_focus_loss`, and the per-mode priorities other than Notice.

### Required Before Implementation

1. **Rule 8 contradicts the request state table; the asker's answer has no defined timing.** Rule 8 (lines 170-173): "Game flow answers yes or no in that frame." Rule 9 (line 197): the higher priority wins "and the other is refused". States and Transitions, table 4 (line 361): "Accepted ... A higher-priority request in the same frame takes its place, and it becomes Refused." AC-10 (line 870) says the loser "is told it was refused". If a priority-30 request arrives first it has already been told yes in that frame, and a later priority-90 request then turns that yes into a no. A programmer cannot tell whether a yes is final, whether the asker is told twice, or whether all answers are held to the end of the frame. Interface foundation (rule 20, "When Game flow says yes, the mode takes effect at the start of the next frame, and on that frame the screen is drawn") builds on a final yes. Fix: choose one. Either (a) answers are sent at the end of the frame, after every request of the frame has been ranked, and rule 8 and AC-09 say so (the yes still arrives in frame N); or (b) a yes is final and a later request in the same frame is refused for "lower priority than one already accepted", which makes priority apply across frames' arrival order only. Option (a) is what the Edge Cases and AC-10 describe. Then edit table 4 so "Accepted" is not a state the asker has seen.

2. **A refused Defeat is lost, and Notice outranks Defeat.** Rule 8 (lines 175-183): a request is refused if a higher priority was already accepted this frame, and "A refused request is not kept for later." Rule 11 (lines 217, 224): Defeat is 90, Notice is 95 (registry `notice_priority`: "above Defeat (90)"). Interface foundation's rule 24 lets a Notice be raised over a running world "in answer to a press the player has just made". If the party's last hero falls in the frame such a Notice is accepted, Defeat is refused, not retried, and the party sits in Exploring with every hero down; the Edge Case at lines 523-526 shows Defeat winning only against mode requests of lower priority. The document does not state what happens to a fallen party in that case. Fix in this document: add to rule 8 that a request for Defeat that is refused for priority is held and asked again on the next frame (and say that Defeat is never refused for priority by anything except a base-mode change), or give the asker a "must happen" flag; add the case to Edge Cases and to AC-10. (A change of Notice's priority in the registry and in interface-foundation.md rule 24 is the alternative, but it is not needed.)

3. **Defeat's input context and pause flag contradict rule 2 and the definition of Watching.** Rule 2 (lines 111-114): a mode states "its input context, one of those in Input and bindings" (one). Rule 11 table (line 217): Defeat has "Watching, then Menu". Input and bindings, States and Transitions (line 313): "each of its modes maps to exactly one of Exploring, Menu, Conversation, Watching or Blocked". Rule 20 announces one context per mode. The same row gives Defeat "Pause menu over it: No", while the note at lines 230-231 says Watching is "an input context in which only the pause menu can be opened" and AC-29 (lines 951-954) tests that Pause opens from Watching. So Defeat in Watching can open nothing, which also leaves the player with no input at all until the unstated switch to Menu. The Open Question at line 999 admits "should the pause menu open over it?" is open; but the table states "No" as a value to build. Fix: either make Defeat one context (Watching, pause menu Yes, which matches the note and AC-29; system 15 may later change it by swapping in a Menu-context mode), or state how a mode changes its own context ("a mode may name one context change, announced as a change of context with no change of stack") and add it to rule 20 and to Input and bindings. Name the chosen option in the table and remove "Watching, then Menu".

4. **AC-03 cannot pass as written.** Lines 828-831: "GIVEN Exploring with a test overlay on top, WHEN Loading is entered, THEN the stack holds Loading alone". Rule 11 (line 212) lists Loading as "May be entered from: Boot, Title, Pause, Defeat", and rule 8 refuses an entry when the mode on top is not in that list. A test overlay is not in it, so Loading is refused, and AC-12 (line 878) requires the table's values for Loading exactly. Fix: write "Exploring with Pause on top" in place of the test overlay (and list that the overlay owner is told "closed from outside" once for Pause), or add a test mode to Loading's list in test data and say so.

5. **`max_world_step` safe range contradicts a dependent document.** Tuning Knobs (line 677) and Formula 2 (line 425): safe range 0.05-0.25 s. Creature behaviour (line 1502): "`max_world_step` (0.10 s) ... Must stay at or under `think_interval`, or thinks are dropped in slow frames"; registry `think_interval` is 0.2 s, range 0.1-0.5. Any value from 0.21 s to 0.25 s that this document calls safe drops thinks at the starting `think_interval`, and the registry's own note for `think_interval` states the same limit. Fix: either lower the upper end of this safe range to 0.20 (or to 0.10, the lower end of `think_interval`'s range, to hold for every setting of both) and add the dependency to the Knobs that act on each other (lines 688-694), or move the constraint to Creature behaviour. Other documents: creature-behaviour.md line 1502 and the registry notes for `max_world_step` (add the same range) and `world_step` (`output_range` [0, 0.25]) change with the choice; party-movement-and-camera.md line 435 repeats "0.05-0.25 s".

### Recommended Revisions

1. **Stale text in a document marked Designed.** Header concern (1), line 8, still says "until that rule exists a frozen world lets a player heal or change equipment mid-fight for nothing"; Hero actions rule 24 now prices it (2.0 s per use, a fourth refused; Open Questions line 995 says so). Line 367, "Only Input and bindings has a design document", and lines 667-668, "Only Input and bindings is written, so only that pairing can be checked today", are false: ten others are written. Last Verified (line 6) is 2026-12-08 against Last Updated 2026-12-12. The Dependencies table (lines 635-660) leaves out 8 Hero actions and 10 Conditions, which both depend on Game flow in their own documents (hero-actions.md line 1144). Fix: bring these lines up to date and add rows for 8 and 10 as "hard, by their own documents, not listed in the index".

2. **No stated route for an area load from Exploring.** Rule 18 lets Loading take "load an area" tasks, Interactions line 375 says system 3 hands "Tasks for Loading", and Loading is a base mode that replaces the stack. But Loading's "may be entered from" list (line 212) has no Exploring or Crossing, base-mode transitions (lines 329-343) have no Exploring to Loading except from Pause or Defeat, and Crossing (line 217) is an overlay. A crossing that needs a load has no legal sequence. Open Questions line 1000 asks only whether a crossing is seamless. Fix: state the sequence for the non-seamless case (for example "Crossing is the load: it takes tasks, ends by itself, and is not a base mode; Loading is used only for new game, load and return"), or add Crossing to Loading's list and a Crossing to Loading to Exploring row to the table.

3. **Rule 13 against Defeat and Entrance.** "No system may add a mode that the game enters by itself because a fight begins or ends" (lines 248-250) is what keeps fights real time. Defeat is entered by itself when the party falls, which in practice is the end of a fight, and Entrance can begin while creatures attack (Open Questions line 998). The Edge Case at line 623 lists "stopping to dodge a blow (not possible)" but not an entrance beginning mid-blow. Fix: say what the rule forbids, namely a mode whose entry reads whether any creature is aware of the party, and name Defeat (the party is down) and Entrance (the party reaches a place) as outside it, so system 15 and 39 authors do not read it as barring them.

4. **Resume timing is stated three ways.** Rule 15 (line 260): the world clock "starts on the next frame after `resume_delay` ... has passed"; Tuning Knobs (line 679): "At 0 the world starts on the frame after the screen closes"; AC-15 (lines 886-889): Pause left in frame N, world moves in frame N+1 at 0; at 0.5 s "first moves in the first frame at least 0.5 s of interface time later" (later than what?). Frame N (leave asked) and frame N+1 (level back at Running) differ by one frame, which at 60 fps is inside the 33 ms promise. Fix: define the delay from the frame in which the level in force becomes Running (formula 2's `world_running` already reads the level), and restate AC-15 against that frame.

5. **The `reason` values are never listed.** Rule 20 announces "the reason it is there"; AC-22 uses "asked by the player"; rule 17 uses "controller lost" and "window in the background"; rule 10 uses "closed from outside". Hud.md and Interface foundation read these. Fix: list the reasons as data next to the mode table.

6. **Uncovered rules in Acceptance Criteria.** No criterion covers: rule 18's "go back the same way" after a stall and the retry/quit offer when there is no Title (AC-20 tests only the message); rule 10's top-down order of "closed from outside" (AC-03 checks only "exactly once"); rule 17's "both reasons arise in the same frame" (Pause entered once, both announced, line 604); rule 17's window-focus loss while a Menu is open; rule 8's "at most one change per frame" against a swap plus a request. Fix: add one criterion for each, in the AC style used.

7. **AC-30 has no machine.** "averages under 0.05 ms a frame" (lines 958-961) names no hardware, build or measuring tool, and says the figure "is a proposal". It cannot be passed or failed by two testers alike. Fix: name the reference build and machine (or state "on the project's reference machine, once one is named") and keep the figure advisory until then.

8. **Registry gap.** `resume_delay`, `slow_max_duration`, `max_stack_depth`, `loading_stall_time`, `max_play_step` and the priorities of the table at line 209 are gameplay-affecting constants other documents quote (hero-actions.md line 1213 lists `resume_delay`) but are not registered. Fix in `design/registry/entities.yaml`: add them as constants with source `design/gdd/game-flow.md`.

### Specialist Disagreements
None: no specialists were consulted (lean mode). The reviewer found no case where this review and a source document disagree beyond Required 5.

### Nice-to-Have
- Tuning Knobs `max_stack_depth` (line 680): the safe range starts at 4, which equals the deepest known chain (Exploring, Conversation, Service screen, Notice); a safe range should leave room above the known use, so start it at 5.
- Feel Acceptance Criteria (lines 761-766) are phrased as "No tester ..." absolutes; "No tester is ever unsure whether the game is paused" cannot be shown by a finite playtest. Give a count of testers and a threshold (for example 5 testers, none unsure in 15 minutes of play).
- The Player Fantasy "Alternatives considered" (lines 93-96) and the Overview's rejected alternative are good; consider the same for Defeat's staging once Required 3 is settled.
- Quick reference (line 20) says Layer `Foundation`; the index's design-order table (line 541) agrees, and its mapping row (line 232) carries the category `Core`; Open Questions line 1006 already tracks this.

### Checks applied in place of specialists

**Game design (Player Fantasy, lines 63-96).** The fantasy is "when you open a screen the world waits for you, and nothing moves behind your back", with a fence against queuing acts. Rules 4, 5, 14, 15 and AC-06, AC-14, AC-27 deliver it: all world systems share one clock, nothing a stopped world allows can be queued (Hero actions rule 26 empties the remembered press), and resume is exact. One frame of world time passes between the press and the stop (AC-27) and is within the 33 ms promise. The fantasy's "the player always knows which mode the game is in" is weakened by Defeat as specified (Required 3). The accepted repeated-menu use (line 575) is a documented trade against Pillar 4, with `resume_delay` as the stated lever.

**Systems (formula boundaries).**
- Formula 1: stack of 1 to `max_stack_depth` modes gives 0-2; the empty-stack case is covered (2). No degenerate output.
- Formula 2: frame_time 0 gives 0; negative frame_time is outside the stated range ("0 s and up") and is not guarded (a monotonic timer makes it unreachable; worth a line in the architecture record). Output never exceeds `max_world_step`, so 0.25 s at most; at the lowest setting 0.05 s the world is slower than real time below 20 fps, as stated. Dependent limit: Required 5.
- Formula 3: speed clamped to 0-1; duration capped by `slow_max_duration` (0.1-3.0 s); speed 0 holds the world for at most 3.0 s at the top of the range, which is long but bounded and stated. Duration 0 is never live; no division.
- Formula 4: `max_play_step` 1.0 s bounds a 28,800 s frame to 1 s; no overflow case.
- Formula 5: `loading_stall_time` 10-120 s; no division. While a stall Notice is on the stack another stall check could request a second Notice; rule 3 refuses a mode already on the stack, which gives the right result but is not stated.

**QA (acceptance criteria).** AC-01, 02, 04, 05, 07, 08, 09, 11, 12, 13, 14, 16-29, 31-33 name a setup, an action and a measurable result and are independently testable. Not passable as written: AC-03 (Required 4). Ambiguous: AC-10 (answer timing, Required 1), AC-15 (start frame, Recommended 4), AC-22 (reasons, Recommended 5), AC-30 (Recommended 7). The Feel criteria are playtest questions and are labelled as such.

### Senior Verdict
No senior reviewer was spawned (lean mode). The reviewer's synthesis: the design is sound and unusually well specified for a Foundation system, with a clear single owner of pausing, worked boundaries for every formula, and 33 mostly testable criteria. It is not ready to hand to programmers because of five concrete defects, three of them in the request and mode tables that every other system will code against (Required 1-3). All five are local fixes to this document, plus one range decision shared with Creature behaviour.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). Five formulas, one data-driven mode table with a stack, a request arbiter, three clocks and a world-speed stack, twelve or more dependents, and at least one architecture decision record (the engine feasibility question at line 994).

### Verdict: NEEDS REVISION
Five blocking items (Required 1-5). Prior verdict resolved: first review.

Could not check: whether the pinned Godot version can hold the world still while the interface runs, keep three clocks, hold sounds and load in the background (the document itself marks this NOT SOURCEABLE, line 994; `docs/engine-reference/godot/modules/` was not searched because the brief limits this review to design facts).

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 1 | Recommended: 9
Summary: A full re-review of the revised document (90,805 bytes, read in full by ranges). All five blocking items of the first review are answered: displaced is now an event and not a second answer, Defeat is held and never lost, Defeat has two phases, AC-03 is passable, and `max_world_step` stops at 0.20 s. One new contradiction was found: the combat room's list of modes leaves out Notice, which rules 17 and 18 and AC-33, AC-36 and AC-41 need and which Interface foundation adds at start-up. The rest is wording and gaps that do not stop a programmer.
Prior verdict resolved: Yes (5 of 5)
Findings:
- [BLOCKING] Detailed Design rule 11 (line 236) and rule 11b (line 327) against rules 17 and 18, AC-33, AC-36, AC-41: "In the combat room only Boot, Loading, Exploring, Pause and Defeat exist" and "the combat room has five modes", yet the "controller lost" notice, the stall notice and the load-failure offer all need Notice.
- [RECOMMENDED] Rule 18 / AC-36 (lines 389-391, 1187-1191) and States table 2: "try again" starts Loading again, which rule 3 and the list of base-mode changes do not allow; the offer's mode is not named.
- [RECOMMENDED] Rule 2a (lines 123-132): a phase change is "that frame's one change" but has no priority and no stated outcome against a request in the same frame, or when another mode sits above Defeat.
- [RECOMMENDED] Rule 20 (lines 401-405): a swap, and a held Defeat entered with the leave of a Notice, are neither "entered", "left" nor "replaced"; the announcement is not stated.
- [RECOMMENDED] Rule 11 (line 235) and rule 12: "Game flow owns the first five" counts Title, whose row says it is added by 35; AC-12 lists four.
- [RECOMMENDED] Rule 8a and States table 4 (lines 220, 467): "the change that would next leave Exploring on top" is ambiguous; no criterion for a held Defeat dropped by a base-mode change.
- [RECOMMENDED] Rule 11a (line 291): equal priority is refused as "lower priority", and no reason names a refused phase request.
- [RECOMMENDED] Acceptance Criteria AC-29 and AC-12: the Watching test mode is not said to allow the pause menu; Defeat's and Notice's rows are not checked against rule 11.
- [RECOMMENDED] Game Feel acceptance (lines 940-945) and Player Fantasy "every mode has a way out" (line 91): absolutes no finite playtest can pass; Watching and Blocked modes depend on their owner ending them.
- [RECOMMENDED] Header (lines 5-6) and registry: Last Verified is 2026-12-08, and the mode priorities other than Notice's are not registered.
Reviewed-Content-Hash: design/gdd/game-flow.md c5c7db758295ca2ff67d99b7bfe5b9fcfc358094
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/interface-foundation.md 141a153d4eaa469ee54d2fb912099dd1da7d1fda
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b6c24fa3cc5ee35b201f97f5f3804cefffd421e1
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 36e87ceb8b859c5934467609c48ef4575775a991
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 3f8530d7af7f5d4a09c8df5d0d02aa59235ae910
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317
Reviewed-Content-Hash: design/art/art-bible.md 7aed66e3f3205a9b5c47e75e014d9c966706c2c4

### Full report (second review)

## Design Review: Game Flow
Specialists consulted: none (lean, one independent reviewer). The three standing checks were applied by the reviewer: game design (Player Fantasy), systems (formula boundaries), QA (acceptance criteria).
Re-review: Yes — prior verdict was NEEDS REVISION on 2026-12-12

Cited as heading and line number in `design/gdd/game-flow.md` (90,805 bytes; every section and table read by ranges, lines 1-1263). The owner's decision of 2026-12-08 ("Yes, the world freezes (Recommended)", lines 47-49 and 102-105) was not reviewed. Rulings R1 to R44 were read; the document follows R1, R2, R3, R4, R14, R15, R20 (widened), R22, R35, R36, R37 (as it touches the pause screen), R41 and R42, and contradicts none.

### Completeness: 8/8 sections present (all REQUIRED at `full`)
`gdd-structure-check.sh` printed PRESENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria; no ABSENT, no PLACEHOLDER. None is an empty heading. Also present: Summary, Visual/Audio, Game Feel, UI Requirements, Cross-References, Open Questions.

### First review's blocking items
| # | First review's item | Status |
|---|---|---|
| 1 | Rule 8 against the request table: "answers yes or no in that frame" against "Accepted ... becomes Refused" | ANSWERED. Rule 8 (lines 182-202) keeps the same-frame answer and makes a later displacement a separate event, "displaced", not a second answer (ruling R3). States table 4 (lines 462-469) has an Accepted row, a Displaced row and a Refused row; rule 9 (226-228) and AC-10 (1056-1067) test both orders and "exactly one answer". |
| 2 | A refused Defeat is lost, and Notice (95) outranks Defeat (90) | ANSWERED. Rule 8a (216-224) holds Defeat, tells its asker "held", and enters it in the change that closes the Notice, as a swap; only a base-mode change drops it (ruling R2). Edge Cases (649-652, 753-755), table 4 (Held row) and AC-10 (1063-1067) cover it. See Recommended 6 for wording. |
| 3 | Defeat has two input contexts against "exactly one" | ANSWERED. Rule 2a (123-132) adds phases, with one context per mode or phase (ruling R1); the table row (247) says "By phase"; rule 20 announces the phase (405); AC-35 (1181-1186) tests it; Input and bindings (lines 363-368 there) adopts it. The pause menu is "No" over Defeat in both phases, and the Watching note (261-264) agrees. |
| 4 | AC-03 enters Loading from a test overlay, which rule 11 forbids | ANSWERED. AC-03 (1014-1021) now asks for Loading from Pause with a test overlay T beneath it, which is in Loading's "may be entered from" list (243), and checks the top-down order of "closed from outside". |
| 5 | `max_world_step` safe range to 0.25 s against `think_interval` 0.2 s | ANSWERED. Formula 2 (534, 550-552) and the Knobs table (848) read 0.05-0.20 s; the interaction note (864-870) cites Creature behaviour rule 3 (ruling R35); the registry has `max_world_step` note and `world_step` output_range [0, 0.20]; Creature behaviour (line 1573) and Party movement agree. |

All five are answered.

### Dependency Graph
Declared in Dependencies (lines 794-824) and Interactions (479-493):
- ✓ 1 input-and-bindings.md; 2 party-movement-and-camera.md; 7 heroes-and-party.md; 8 hero-actions.md; 9 hits-damage-and-defence.md; 10 conditions.md; 12 creature-behaviour.md; 13 creature-roster-and-threat-reading.md; 29 interface-foundation.md; 30 hud.md; 31 combat-presentation-and-feedback.md; 36 sound-playback-and-mix.md. Each is written and each names Game flow (grep counts of 6 to 45 mentions each). Each has a row, so R15 is met.
- ✗ NOT FOUND, each marked "not yet written": 3 World structure and area loading; 5 Interaction; 15 Rest shrines, defeat and return; 27 Save and load; 28 Settings; 32 Hero menus; 33 Map; 34 Conversation and service screens; 35 Title and system menus; 38 People and conversation; 39 Staged entrances.
- Also referenced and present: `design/art/art-bible.md` (section 7, "No full opaque bands").

### Registry Values
Searched the registry for `game-flow`, `max_world_step`, `resume_delay`, `slow_max`, `max_stack`, `loading_stall`, `max_play_step`, `party_down_hold`, `notice_priority`, `world_step`, `level_in_force`, `slow_gap`, `think_interval`, `room_draughts`. The document's own entries: `level_in_force`, `world_step`, `max_world_step`, `resume_delay`, `slow_max_duration`, `max_stack_depth`, `loading_stall_time`, `max_play_step`, `party_down_hold`. Each value in the document matches: `max_world_step` 0.10 (0.05-0.20), `resume_delay` 0 (0-1.0), `slow_max_duration` 1.0 (0.1-3.0), `max_stack_depth` 6 (4-10), `loading_stall_time` 30 (10-120), `max_play_step` 1.0, `party_down_hold` 1.5 (0.5-4.0), `notice_priority` 95, `slow_gap` 3.0, `think_interval` 0.2. The first review's registry gap is closed except for the mode priorities (Recommended 9). No conflict. Hero actions' numbers (2.0 s a use, refused above 4.0 s owed, so three uses) agree with the header, rule 14 and Cross-References.

### Required Before Implementation

1. **The combat room's list of modes leaves out Notice, which the document needs there.** Rule 11, line 236-238: "In the combat room only Boot, Loading, Exploring, Pause and Defeat exist". Rule 11b, line 327: "So the combat room has five modes: Boot, Loading, Exploring, Pause and this Defeat." Against this: rule 17 (lines 371-374) raises the "controller lost" notice over Pause; rule 18 (389-395) says that with no Title "the game shows the message and offers to try again or quit" and raises a stall notice over Loading; AC-33 enters Notice over Loading, AC-36 shows "the offer", AC-41 requires an any-input notice on top of Pause; and Interface foundation rule 24 says it "adds" Notice "at start-up" with no exception for the combat room. A programmer reading rule 11 leaves Notice out and cannot build rules 17 and 18; one reading rule 24 puts it in and the room has six modes. Fix: change both sentences to six modes, Boot, Loading, Exploring, Pause, Defeat and Notice (Notice added by Interface foundation), and say the stall notice and the load-failure offer are Notice with two choices (it takes one to three). If Notice is meant to be absent in the room, rules 17 and 18, AC-33, AC-36 and AC-41 each need a stated substitute. No change in another document.

### Recommended Revisions

1. **"Try again" after a failed load has no legal transition.** Rule 18 (389-391) and AC-36 (1189-1191): "'try again' starts Loading again with the same tasks". States table 2 (432-447) says base modes follow each other "only in these ways" and has no Loading to Loading; rule 3 refuses a mode already on the stack; rule 11's list for Loading has no Loading. Fix: say "try again" restarts the tasks inside the same Loading, with no change of stack, and that the failure message is a Notice over Loading (see Required 1); or add the row. Say whether the task list restarts from the start or only the failed task.

2. **A phase change competes with a request, and its outcome is unstated.** Rule 2a (123-132): a yes "takes effect at the start of the next frame as that frame's one change (rule 8)", but a phase change has no priority (rule 9 ranks modes), and nothing says which wins against a request in the same frame, whether it can be refused (and why: 11a lists no such reason), or what it does when another mode (for example a Notice) sits above Defeat, since rule 20 announces the mode "now on top". For the stand-in the count holds under a Stopped mode, so the case cannot arise; for 15's Defeat it can. Fix: state that a phase change is held to the next frame in which no stack change is made, that it is refused only when the mode is not on top, and that the announcement is made when the mode is on top.

3. **A swap has no announcement form.** Rule 20 (401-405) lists three kinds of change: "a mode entered on top, a mode left, or the whole stack replaced". A swap (rule 8, 204-210) and a held Defeat entered with the leave of a Notice (rule 8a) are one change that leaves and enters; AC-32 and AC-38 test the stack and the level, not the announcement. Sound, the HUD and Input read these. Fix: add "a mode replaced on top, with the mode left and the mode entered" to rule 20, with the level announced only if it changed (a Notice, Stopped, replaced by Defeat, Staged, changes it from 2 to 1), and put it in AC-32.

4. **"The first five" modes are not the five that are Game flow's.** Rule 11 (235): "Game flow owns the first five". The first five rows are Boot, Loading, Exploring, Pause and Title; the Title row (246) says "35 Title and system menus"; the stand-in Defeat is Game flow's in the room; AC-12 (1072-1074) lists four. Rule 12 (331-336) applies a lenient check to "Game flow's own five modes". Fix: name the modes (Boot, Loading, Exploring, Pause, and the stand-in Defeat) and make rule 12 and AC-12 name the same.

5. **"The change that would next leave Exploring on top" is ambiguous.** Rule 8a (220) and States table 4, Held row (467). It means the change that makes Exploring the top mode again, that is, the leave of the Notice. Fix: write that. Add a criterion for the held Defeat dropped by a base-mode change (rule 8a, "Only a change of base mode drops it"), which no criterion tests, and say what happens while further notices wait in the same Notice mode (Interface foundation, line 867): Defeat waits until the mode is left.

6. **Reasons for refusals are incomplete.** Rule 11a (291): equal priority is refused as "lower priority", which AC-10's "two of priority 30" does not call a lower priority; a refused phase request has no reason. Fix: add "same priority, asked later" and the reasons rule 2a needs.

7. **Two criteria cannot be set up as written.** AC-29 (1150-1153) uses "a Staged test mode in the Watching context" and expects Pause on `open_system_menu`, which needs the mode to allow the pause menu (rule 11 notes, 261-264); say so. AC-12 (1072-1074) checks four rows; Defeat's and Notice's rows (phases, priorities 90 and 95, "may be entered from") are only tested in part by AC-33 and AC-35. Fix: add them to AC-12.

8. **Absolute criteria and a promise that does not hold.** Feel criteria (940-945) "No tester is ever unsure whether the game is paused" cannot be passed by a finite playtest (carried from the first review's Nice-to-Have); give a number of testers and a length of play. Player Fantasy (91) and States (428-430), "every mode has a way out": a Watching phase (Defeat of 15, Entrance) and Crossing take no input, and only their owners end them; the document says so for Defeat (742-744) but a fault leaves the player stuck with the world held. Fix: state the promise as "every mode has a way out or an owner who must end it", or give Watching and Blocked modes a maximum time in data.

9. **Header and registry.** Header line 6: Last Verified 2026-12-08 against Last Updated 2026-12-12; the index calls the system In Review while line 3 says Designed. The mode priorities (Boot, Loading, Exploring, Title 100; Defeat 90; Crossing 80; Entrance 70; Pause 60; Conversation, Rest 50; Service 40; Hero menus, Map 30) are gameplay constants quoted by other documents and not registered; only `notice_priority` is.

### Specialist Disagreements
None: no specialists were consulted (lean mode).

### Nice-to-Have
- Tuning Knobs `max_stack_depth` (line 851) and registry: the safe range starts at 4, the deepest known chain; start it at 5 so the known use sits inside it.
- Rule 17: say what happens to the "controller lost" notice if the controller is lost with Pause already open (Pause is "not applicable" to itself, so the reason is announced and no notice is raised).
- Interactions line 473: "Rows for systems 1, 7, 8, 29, 30, 31 and 36" could say which also appear in Dependencies; the counts in lines 805-808 are right but hard to check.

### Checks applied in place of specialists

**Game design (Player Fantasy, lines 63-96).** The fantasy, "when you open a screen the world waits for you, and nothing moves behind your back", is delivered. All world systems share one clock (rule 5); stopping is prompt (AC-27, one frame); starting is exact (rule 15, AC-15) and nothing is queued (rule 14, AC-14, with Hero actions pricing a menu use). The Defeat phases make "the player always knows which mode the game is in" true: Watching takes no press, Menu has two choices and focus. The accepted repeated-menu use (699-704) is a stated trade against Pillar 4 with `resume_delay` as the lever; pillars 4 and 5 and the "NOT pause-and-queue" line of the concept (253) are respected.

**Systems (boundary values).**
- Formula 1: 1 to `max_stack_depth` (4-10) modes gives 0-2; empty stack gives 2. No degenerate output.
- Formula 2: frame_time 0 gives 0; 0.75 s gives 0.10 s at the default and 0.20 s at the top of the range, never above 0.20 s, the starting `think_interval` (a `think_interval` set below `max_world_step` is held to it at run time, ruling R35); at 0.05 s the world is slower than real time below 20 frames a second, as stated; world_speed 0 gives 0; `resume_delay` up to 1.0 s holds the world, bounded. A negative frame_time is outside the range and unguarded, as before; a monotonic timer makes it unreachable.
- Formula 3: speed clamped to 0-1, duration capped at `slow_max_duration` (0.1-3.0 s); a speed 0 request holds the world at most 3.0 s; duration 0 is never live. No division.
- Formula 4: a 28,800 s frame adds 1.0 s; level 2 adds 0.
- Formula 5: 10-120 s; a Loading with no tasks never stalls; a second notice is refused by rule 3.
No output goes degenerate inside the stated ranges.

**QA (acceptance criteria).** AC-01 to AC-11, AC-13 to AC-28, AC-30 to AC-32, AC-35 to AC-41 name a setup, an action and a measurable result. AC-34 is ADVISORY until the reference machine is named (R14); AC-30 is its machine-independent half. Questions: AC-12 and AC-29 (Recommended 7); AC-36 (Recommended 1). The first review's missing criteria (go-back path, top-down order, two reasons in one frame, a focus loss with a menu open, one change a frame) are now AC-36, AC-03, AC-37 and AC-38. Uncovered: a held Defeat dropped by a base-mode change (Recommended 5).

### Senior Verdict
No senior reviewer was spawned (lean mode). The reviewer's synthesis: the five defects of the first review are all properly answered, and the added rules (8a, 2a, 11b) are well specified and consistent with the rulings and with the documents they touch. One contradiction is left that a programmer would trip on, in the combat room's list of modes; it is a two-sentence fix. The recommended items are wording and gaps for 15's later Defeat.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). Five formulas, a data-driven mode table with phases and a stack, a request arbiter with displacement and a held Defeat, three clocks and a world-speed stack, twelve written dependents, and at least one architecture decision record (the engine feasibility question at line 1250).

### Verdict: NEEDS REVISION
One blocking item (Required 1). Prior verdict resolved: Yes, 5 of 5 blocking items answered.

Other documents: `design/registry/entities.yaml` should register the mode priorities (Recommended 9) and, if Nice-to-Have 1 is taken, the new safe range of `max_stack_depth`. No change is needed in `interface-foundation.md`, `input-and-bindings.md`, `creature-behaviour.md` or the systems index.

Could not check: whether the pinned Godot version can hold the world still while the interface runs, keep three clocks, hold sounds and load in the background (the document marks this NOT SOURCEABLE, line 1250; the engine reference pages were not searched).

## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 4
Summary: This entry is a closing check: the diff since ace58a1 (345 lines) was read in full and every section it touches (rules 8a, 11, 11a, 11b, 12, 18, 20; States tables 2 and 4; Interactions; Dependencies; Cross-References; Edge Cases; AC-12, 29, 32, 36, 40, 42, 43; Open Questions) was re-read whole; untouched sections stand on the second review. The one blocking item, Notice missing from the combat room's modes, is answered (rule 11, rule 11b, AC-12, ruling R60), and rulings R60, R69, R74 and R76 are carried as ruled, with citations that check against Heroes and party rules 20 and 22, Hero actions rule 30, HUD rule 7 and the registry's `mode_priority`. `gdd-structure-check.sh` shows all 8 sections.
Prior verdict resolved: Yes (1 of 1)
Findings:
- [RECOMMENDED] Rule 2a: a phase change still has no stated outcome against a request in the same frame, or when another mode sits above Defeat (second review, Recommended 2); no refusal reason for a phase request in rule 11a.
- [RECOMMENDED] Game Feel acceptance and "every mode has a way out": the absolutes and the owner-dependence of Watching and Blocked modes stand unchanged (second review, Recommended 8).
- [RECOMMENDED] Header line 6: Last Verified is still 2026-12-08; no criterion for a held Defeat dropped by a base-mode change.
- [RECOMMENDED] Rule 11b / AC-43: the plates are asked for "the whole of `party_down_hold`" but AC-43 samples at 1.4 s, which fails if the knob is tuned below 1.5 s; say what the Menu phase shows.
Reviewed-Content-Hash: design/gdd/game-flow.md be08134437e9b06e7596ba3640bc523bdfabf06e
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 273a9e07d0072cfc8a2e124b32ff05ea5c563095
Reviewed-Content-Hash: design/gdd/hero-actions.md 177c03e3580ce23d0c6e83fcf53325be057664cc
Reviewed-Content-Hash: design/gdd/hud.md c67e65d2dc991bd9547909d3c91b2e913773bd55
Reviewed-Content-Hash: design/gdd/interface-foundation.md d749090bd4698eb482a20a8d8552f0e85ebcfa81
Reviewed-Content-Hash: design/gdd/systems-index.md 6b0b514db2f2a6ba172ea1238932c320bc56077d

## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 1
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a (header, Player Fantasy demand, rule 2a, rule 11a, States 1, Game Feel acceptance, AC-10, AC-43) was read in full and every section it touches was re-read whole; untouched sections stand on the earlier reviews. Rulings R79 to R89 do not name this document (R85 only mentions its interface clock). The structure check shows all 8 sections.
Prior verdict resolved: Yes; 4 of the closing check's 4 recommended revisions applied (the phase change in rule 2a and its reasons in rule 11a; the "way out" promise and Feel criteria; the header date and the AC for a held Defeat dropped by a base-mode change; AC-43 now samples the last frame whatever `party_down_hold` is, and states the Menu phase shows no plates).
Findings:
- [RECOMMENDED] Rule 2a: a phase change "waits ... in which its mode is on top" yet a phase request is "refused ... when its mode is not on top"; say that the request is refused only if its mode is not on top when asked, and waits only when a stack change takes effect in the frame (for example a Notice over Defeat the same frame).
Reviewed-Content-Hash: design/gdd/game-flow.md 6020b3520493ba59ab1c49f61a7db77889a34029
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1
Reviewed-Content-Hash: design/gdd/hud.md 6f029dd62ff5d954e59ad03a94db05bc52ffc3fc

## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff from 7981e1a to 2754054 of this document (rule 2a only) was read in full; the phase request is now judged when asked, a granted change waits without being refused, and it is dropped with its mode, which settles the point of the confirming check and agrees with rule 11a. The registry's two changes do not touch this document; everything else stands on the earlier reviews.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/game-flow.md 9468cb66bf008884bd2f30e26499d443762b8e6c
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/gdd/hud.md 7563d4d9f605065d5eaf76dd3e3c7bad944b99d3
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 9b2c6dd1d629973bd322b89fa1c5b33785f2660a
Reviewed-Content-Hash: design/gdd/hero-actions.md 91d112cf5d4f8ed7d0f0d25ce696883074090e89
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3eb7b09b646a60193a4b41936266c24ec842c4f6
Reviewed-Content-Hash: design/gdd/systems-index.md aeeb38202b1aa3bf19a24d5326d129adba896320

## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: The diff of this document from 2754054 to 7f95b04 (Status Approved, Layer Core, one Open Questions row answered) and the registry's changes from the same commit were read, after the third cross-document check and ruling R91; no changed registry entry names this document, and the index row 6 agrees (Core, Approved). Everything else stands on the earlier reviews; related documents are stamped because today's cross-document check covered them, not because they were re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md 41a84dc894e82ac21bc50d8d9c4c5aa4b630237c
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 965a8a850516ca33bb93dd29ffbeafc6141070bf
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 4c2fc918e6f29bb959f5ce83b72c520d3e3fc6dc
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
Summary: The diff of this document from 7f95b04 to f792e54 (one Visual/Audio row: a held world is shown as it was behind a panel and hidden by a sheet, `held_world_dim` 0, ruling R93) and the registry's changes from the same commit were read after the fourth cross-document check; the row agrees with Open Questions and Interface foundation rule 10, and no changed registry entry names this document. Everything else stands on the earlier reviews; related documents are stamped because today's cross-document check covered them, not because they were re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md a253aa195b5c5cbdf07052e8416a99d911f971f8
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 458de9063d8a5064eabb85f25a2841c93c8dea94
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 566bbf2f16ec37d9ef4f2b13fd2c5fed83358a04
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
Summary: Ruling R97 carried into this document what the architecture records settled. In Game flow, frame time is capped at max_play_step (formulas 2 and 4), the tasks keep working under the stall notice, leaving a place is never retried, a play press during the resume delay is dropped, the held-back answers cap is an internal fault, data that cannot be read at start gets the start-up failure screen, the data report joins the Notice notes, two askers own notices, and a notice takes no answer in its first frame (rules 15, 17, 18). No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md 8270a5d12491af14cd8fbe5109a471663484cd09
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 458de9063d8a5064eabb85f25a2841c93c8dea94
Reviewed-Content-Hash: design/gdd/creature-behaviour.md f421c4a97dded8809d760a882d5411cc0bda1655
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
Summary: Ruling R98 carried into this document what the last architecture records settled. In Game flow, rule 11, the mode table, the summary after rule 11b and the Interactions and Dependencies rows for system 29 now say Game flow owns the Notice mode, that each notice shown is owned by whoever asked for it, and that the kit draws it. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md f8d733258e81812610f09973934280cfdc07da79
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 154364dbe78fbb32df13b1928f3f9fd777f3d3fc
Reviewed-Content-Hash: design/gdd/creature-behaviour.md fd27cbb175c300a72fcd2115f6c2e941104a9ea8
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
Summary: Ruling R99 carried into this document what the architecture review settled. In Game flow, rule 2a now says each phase states `plates`, false unless stated and true today only for the stand-in Defeat's Watching phase, so the HUD reads one flag for the mode on top (point 8). No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md f8d733258e81812610f09973934280cfdc07da79
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md a130235f9514184b364c5aa4b1c91e9b2e44762c
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 77b2ec462c3f820c05b470309d140580163e88d5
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
Reviewed-Content-Hash: design/art/art-bible.md f8d733258e81812610f09973934280cfdc07da79
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md c06072e7949284ea47b6840db599831c45adcb74
Reviewed-Content-Hash: design/gdd/creature-behaviour.md 77b2ec462c3f820c05b470309d140580163e88d5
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
