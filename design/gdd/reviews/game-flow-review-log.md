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
