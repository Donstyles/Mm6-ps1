# Review Log: Input and Bindings

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 5 | Recommended: 9
Summary: The document is thorough and its formulas, worked examples and registry values hold up at their boundaries. Five gaps would make two programmers build different things: `delete` has no default binding, the one-context-per-action rule contradicts the action table, no clock is named for press times and repeat timers, `navigate` has no rule for diagonal stick pushes, and Game flow's Defeat mode needs two contexts where this document allows one.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design rule 4 / rule 5: `delete` is an action with no default binding on either device, so AC-04 cannot pass
- [BLOCKING] Detailed Design rule 3 vs rule 4: "Every action belongs to one context" but `confirm`, `back`, `navigate`, `open_system_menu` sit in two or three; rebind, clash and reset scope undefined
- [BLOCKING] Detailed Design rule 16, Formulas 7 and 8, rule 8: no clock named for press times, `hold_time`, `switch_window`, `capture_timeout`; Menu runs with the world clock stopped
- [BLOCKING] Formulas 5 and 8 / `navigate`: no rule for which direction a diagonal stick or D-pad push gives
- [BLOCKING] States and Transitions 1 vs `game-flow.md` rule 11: Defeat has the context "Watching, then Menu"; this document says each mode maps to exactly one
- [RECOMMENDED] Interactions with Other Systems and Cross-References: stale claims that no other document exists
- [RECOMMENDED] Dependencies and header: "depends on no other system" but takes base context from Game flow and requests from Interface foundation
- [RECOMMENDED] Edge Cases / rule 10: mouse wheel while `free_pointer` is held is not stated; multi-notch collapse conflicts with "no press is ever lost"
- [RECOMMENDED] Rule 17 vs rule 18: whether a still-held movement key or stick counts after focus returns or a controller reconnects
- [RECOMMENDED] Tuning Knobs vs Formula 5: `stick_press` range 0.30-0.90 vs press_at 0.10-0.90; stick values for Formula 5 and `capture_stick_min` not said to be dead-zoned or raw
- [RECOMMENDED] Formula 8: `nav_fires` counts fires since the hold began, but fires are dropped when a frame is slow
- [RECOMMENDED] Rule 5, `confirm` and `back`: "left click on a piece", "right click" listed beside two slots
- [RECOMMENDED] Acceptance Criteria: AC-12, AC-42 ambiguous; several rules and transitions have no criterion
- [RECOMMENDED] Open Questions row 1: rules 7, 9 and 14 rest on engine abilities not sourced in the pinned reference
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 523ca167086efb8abf5e03de9dd7818499680b97
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/hero-actions.md 2c0bc206ae3e9548ba2b934391e7fc683f3988e4
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3cd312dcd4b34d2bc1e423ca28c5995482deafed
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md bbd94acc0640cd6dce0d77e79a10e7be7576aef4
Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/systems-index.md 1996076bd8eb3cc6596d020dafec043f7771f106

### Full report

## Design Review: Input and Bindings
Specialists consulted: none (lean: one independent reviewer applied the game-design, systems and QA checks itself)
Re-review: No — first review (no prior log existed; `design/gdd/reviews/` was created for this entry)

How read: the whole target (1300 lines, 85 KB) was read in ranges, every section and table. Related documents were read by section or by targeted search: `game-flow.md` (rules 2 to 5, 11 to 17), `hero-actions.md` (rules 7 to 10), `interface-foundation.md` (rule 12 and the grep hits for `navigate`, `delete`), `party-movement-and-camera.md` (rule 7, formulas 1 and 2 hits), `hud.md` and `combat-presentation-and-feedback.md` (reference rows only), `systems-index.md` (the enumeration rows), `game-concept.md` (Pillar 4, rows on controller parity and rebinding). The Owner's-decision lines (rule block at lines 100 to 109, the hero pick rule, "Mouse always looks") were not reviewed. The Creative Director concern about no direct controller hero pick (line 8, Open Questions row 3) is the owner's and was left alone.

### Completeness: 8/8 sections present (all 8 required at workflow `full`)
`gdd-structure-check.sh` printed PRESENT: Overview, Player Fantasy, Detailed Rules (the document uses `## Detailed Design`, accepted), Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. No ABSENT or PLACEHOLDER. Spot-read all of them; none is an empty heading. Visual/Audio, Game Feel, UI Requirements, Cross-References and Open Questions are also present.

### Dependency Graph
- ✓ party-movement-and-camera.md (system 2): exists
- ✓ game-flow.md (6): exists
- ✓ hero-actions.md (8): exists
- ✓ interface-foundation.md (29): exists
- ✓ combat-presentation-and-feedback.md (31): exists
- ✓ hud.md: exists (referenced in Open Questions)
- ✗ Interaction (5): NOT FOUND (not yet designed; document says so)
- ✗ Settings (28): NOT FOUND (not yet designed)
- ✗ Accessibility options (42): NOT FOUND
- ✗ Hero menus (32), Map (33), Store platform integration (44): NOT FOUND
Bidirectional check: Game flow, Hero actions, Party movement, Interface foundation, Combat presentation and the HUD all name this document. The three missing systems cannot yet.

### Registry Values
Entries owned by this document: `axis_out` (formula, output [0, 1]) and `look_rate` (formula, [-3.0, 3.0]). Both match Formulas 6 and 3. `look_distance` is deliberately unregistered (unbounded), as the registry note says and as the document states. Entries that reference it: `party_size` = 4 (the four `hero_pick` actions match), `device_swap_time` = 0.1 s (document says 100 ms, 6 frames: matches), `press_memory` = 0.15 s (document line 1040: matches), `sound_start_ms` = 50 (document's 50 ms target: matches).
Whole-document search: the 332 entry names were each searched in the target, case-insensitive, `_` as `[_ ]`. Hits: `axis_out` (2 lines), `look_rate` (3), `device_swap_time` (1), `press_memory` (1), `sound_start_ms` (1); `quality`, `heard` and `standing` matched only as ordinary English words (lines 975, 927, 133). No line gives any entry a different value. No registry conflicts.

### Required Before Implementation

1. **`delete` has no default binding** (Detailed Design, rule 4, line 153, against rule 5, lines 164 to 184). Rule 4 lists "typed characters, `confirm`, `back`, `delete`" as Text entry actions, and rule 19 says every action states "a default for both devices". Rule 5 has no `delete` row. AC-04 (line 1068) requires every rule 4 action to have "exactly the inputs in the rule 5 table", so it cannot pass for `delete`. Fix: add a `delete` row to rule 5 (keyboard: Backspace; controller: say the letter board's own key, or "Not applicable" if Interface foundation's rule 40 board handles it), and say whether `delete` is essential under rule 7.

2. **"One context" contradicts the action table** (Detailed Design, rule 3, line 122 against rule 4, lines 133 to 153). Rule 3: "Every action belongs to one context." Rule 4 puts `open_system_menu` in Exploring and Watching, `navigate` and `confirm` and `back` in Menu and Conversation (and the last two in Text entry as well). Rules 7, 8 and the Edge Cases ("one input, one action, per context"; swap on clash; Reset for "one action") do not say whether `confirm` in Menu and `confirm` in Conversation are one action with one pair of slots or two actions. Two programmers will store these differently, and a clash in Conversation could move a binding the player set in Menu. Fix: rewrite rule 3 to say an action has a set of contexts and one set of slots shared across them, and add one sentence to rule 7 saying a clash is checked in every context of both actions; or split the actions per context and say so. Then reword the bindings-screen row in UI Requirements to match.

3. **No clock is named for any time value** (rule 16 line 283; rule 8 line 233; Formulas 7 and 8). Press times, `hold_time`, `switch_window` and `capture_timeout` are given in seconds without saying whose seconds. Game flow (rule 5) says the world clock stops in every Stopped mode and "nothing may measure [time] any other way"; Menu and Conversation are Stopped. A programmer who uses the world clock for `nav_repeat_delay` gets menus that never repeat and a Capture that never times out. Hero actions' `press_memory` is stated "on the world clock" and compares against these press times. Fix: add to rule 16 that press times are machine real time read once per frame; that Formulas 7 and 8 and `capture_timeout` use the interface clock (which always runs); and that Hero actions converts a press time to the world clock itself. Name the conversion's owner. Ask Hero actions to confirm.

4. **`navigate` has no rule for diagonals** (rule 4 line 147; Formula 5 line 540; Formula 8 line 635). `navigate` is an "axis pair, repeating", fired from a stick at `stick_press` 0.50 "in one direction" and from the D-pad. Interface foundation rule 12 moves focus "one piece in that direction". Nothing says whether a stick pushed at 45 degrees (x and y both 0.55) fires two directions, one, or an eight-way direction, whether the D-pad's diagonal does, or whether "changing direction starts a new hold" (line 660) applies when a diagonal slides to a cardinal. Programmers will differ, and Menu play on a controller depends on it. Fix: state that `navigate` delivers one of four directions per fire; for a stick, the axis with the larger absolute value wins and a tie goes to vertical; for a D-pad diagonal, the most recently pressed direction wins (as rule 15 does for keys). Add an AC.

5. **Defeat needs two contexts; this document allows one** (States and Transitions 1, line 311, "each of its modes maps to exactly one of ..."). `design/gdd/game-flow.md` rule 11 table gives Defeat the input context "Watching, then Menu", and rule 2 there says a mode states one input context. The two documents contradict, and nothing says how a context changes inside one mode. Fix, in `game-flow.md`: split Defeat into two modes (a Watching one and a Menu one) or add a mode field "context changes at" with a named trigger. In this document, add a sentence to States and Transitions 1 saying which it is.

### Recommended Revisions

1. **Stale "nothing exists" statements.** Interactions with Other Systems, line 380: "No other system's design document exists yet, so every row ... is provisional"; Cross-References, line 1027: "None of the system documents named here is written yet, so no file path can be given" while the table beneath gives eight paths. Dependencies (lines 850 to 865) says the opposite. Replace both with the list of what is still unwritten (Interaction, Settings, Accessibility, Hero menus, Map, Store platform).

2. **Dependencies claim "depends on no other system"** (line 840, and Quick reference line 20 "Key deps: None"), but Interactions row 6 takes "the base context for the current mode" from Game flow and row 29 takes requests to start Text entry and Capture. The index also lists no dependency. Say these are soft interface dependencies (the system works on Exploring alone without them), and list them in the Dependencies table. Layer assignment in `systems-index.md` ("Core") against this document's "Foundation" header should be reconciled.

3. **Mouse wheel with `free_pointer` held** (rule 10, lines 244 to 251). It says mouse buttons click and "Keys still work", and says nothing of the wheel, which is `hero_previous` and `hero_next` by default and `scroll` for pieces. State which. Related: Edge Cases line 707 collapses several notches in one frame to one press, which drops input and sits against Player Fantasy's "No input is ever lost while others are held". Either say each notch is one press (several in a frame, in order), or state the loss as a deliberate choice for `hero_next` and name why.

4. **Held inputs after focus returns or a controller reconnects** (rule 17 line 291, rule 18 line 293, Edge Cases lines 737 to 748). Rule 17 says "axis pairs are read at once" after a context change, so a held W moves the party. Rule 18 releases and cancels every held action on focus loss, and the reconnect case makes held buttons wait for release. Whether a held movement key or a stick still pushed gives `move` after refocus is not said, though it is a common case (Alt-Tab with W held). Say it, and add an AC beside AC-21.

5. **Analog threshold details** (Formula 5 line 547, Tuning Knobs line 884, rule 8 line 232). `stick_press` is 0.10 to 0.90 in Formula 5 and 0.30 to 0.90 in Tuning Knobs. Formula 5's `analog_raw` for a stick direction and rule 8's `capture_stick_min` do not say whether the value is the raw reading or has passed the dead zone (formula 1). Settle the range, and say "after formula 1".

6. **Formula 8 count versus dropped fires** (lines 637 to 658). `nav_fires` is "how many times `navigate` has fired since the hold began", but at low frame rates fires are "dropped, never saved up", so the formula over-counts what was delivered. Rename the output "fires due" or give the delivered count separately.

7. **`confirm` and `back` rows list more than two inputs** (rule 5, lines 179 and 180). `confirm` shows Enter, Space and "left click on a piece"; `back` shows Esc and "right click". Rule 6 allows two slots. Say that a pointer click on a piece is Interface foundation's and not a binding, or give it a slot. Say whether `back`'s Esc slot counts as a slot given it is reserved.

8. **Acceptance Criteria gaps and ambiguities.** AC-12 (line 1101): it is unclear whether the ignored controller button restarts the 5 s countdown ("with no input for `capture_timeout`", rule 8); say whether "5 s" is counted from the capture start or from the button. AC-42 (line 1251): the pointer is free only when keyboard and mouse is active (rule 10); add "keyboard and mouse is the active device" to the GIVEN, and a controller case that expects Hidden. No AC covers: the overlay ending when Game flow changes the base context (line 331); the pointer's Let-go state (line 362); a changed `navigate` direction restarting the hold (line 660); `walk_slowly` in toggle mode; the swap on clash in Conversation; rule 11's "no smoothing" on the mouse (a test that the output equals the input times sensitivity). AC-43's 0.2 ms "is a proposal"; either make it the gate or move it to Open Questions. AC-45 sits between AC-26 and AC-27 out of order.

9. **Engine abilities are assumed, not sourced** (Open Questions row 1, line 1284). Rules 7, 9 and 14 depend on four engine abilities the pinned reference does not cover. The document says so honestly. The risk is that Detailed Design is signed off before the answer. Make the ADR a stated gate on the stories for rules 7, 9 and 14 and on AC-17, and say which rules change if the answer is no (for example key position, which the layout rule 14 needs).

### Specialist Disagreements
None (no specialists spawned in lean mode).

### Nice-to-Have
- Cross-References line 1046 says the art bible item is "In conflict: see Open Questions"; Open Questions row 4 says it was decided 2026-12-12 by HUD rules 23, 24 and 26, with the art bible's item marked. Update the Nature column.
- Rule 9 has no dwell time between active-device switches. A player holding a stick while moving the mouse flips prompts at every move. Interface foundation's `device_swap_time` (0.1 s) governs the picture change, not the switch. Consider a minimum dwell of one `switch_window`.
- The CD-GDD-ALIGN line (line 8) is long and mixes its status with the later settled concern; move the settled concern to Open Questions only.
- Rule 14 says defaults are "by position"; the Edge Case at line 818 handles non-QWERTY. Add the Windows Alt-Tab and Left Alt `free_pointer` collision to the first hands-on test list (Alt can open window menus on some platforms).

### Checks applied in place of specialists
- **Game design** (does the design deliver "the controls disappear"): mostly yes. Context, press and focus rules are built so that nothing is delayed or saved up. The three places that work against it are item 3 under Recommended (wheel notches dropped), the keyboard-rollover limit (Edge Cases line 684, honestly flagged, defaults keep acts on the mouse), and Blocked/Watching discarding presses by design. None contradicts the fantasy as stated; the first should be a stated decision.
- **Systems** (boundary values through every formula). Formula 1: divisor never below 0.40 (dz_outer 0.80, dz_inner 0.40); output clamps 0 to 1; no degenerate output. Formula 2: 0 and 1 fixed for exponent 1.0 to 3.0; the example 0.4375^1.5 = 0.2894 matches the 0.289 in AC-28 within 0.001. Formula 3: range -3 to 3 matches the registry; the AC-29 values match within tolerance. Formula 4: unbounded by design, with no divide. Formula 5: press_at 0.10 forces release_at to 0.05 through the load-time clamp, so there is no stuck-down input at 1 and no impossible up at 0; fine. Formula 6: the key beats a stick of any length below 1, which AC-32 states on purpose; a full push ties and the active device decides, so floating-point 0.99999 against 1.0 could flip the winner, so say the tie test uses a tolerance. Formula 7: `max(switch_stick_min, dz_inner + 0.10)` is bounded at 0.50 for dz_inner 0.40; no degenerate output. Formula 8: example (8 fires at 1.05 s) recomputed and correct; the divisor floor is 0.03. No formula goes degenerate inside its stated ranges.
- **QA** (independent testability): the criteria carry numbers, device states and an expected result; none is "works correctly". The ones that fail are listed in Recommended 8 and Required 1 (AC-04 for `delete`).

### Senior Verdict
Lean mode: no separate senior review. The document is unusually complete. The five blockers are narrow, mostly one-sentence rule additions plus one change to Game flow. With them closed, and the stale statements fixed, it is ready for implementation. The engine-ability question (Recommended 9) should become an ADR before the first story.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). Eight formulas, eight dependencies, three of which are unwritten systems, and one likely new ADR (engine input abilities).

### Verdict: NEEDS REVISION

## Review — 2026-12-12 (second review) — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean, one independent reviewer)
Blocking items: 4 | Recommended: 8
Summary: The revision answers all five blocking items of the first review, and the cross-document rulings R1, R5, R6, R30 are followed. Four new gaps would make two programmers build different things: a swap on a rebinding clash can create a second clash in a context the player was not editing, Space is both a default `confirm` slot and a typed character in Text entry, the rules for binding an axis pair (four directions, mouse movement, Capture) have no stated outcome, and AC-40 states a time with no reference machine against ruling R14.
Prior verdict resolved: Yes (5 of 5 blocking items answered)
Findings:
- [BLOCKING] Detailed Design rule 7 (lines 234 to 237) and Edge Cases, Rebinding (lines 859 to 862): the swap hands the first action's old input to the second action, which may hold contexts the first does not have; a third action there may already own that input; no outcome stated
- [BLOCKING] Rule 5 (line 188) against Edge Cases, Text entry (lines 850 to 851) and AC-26: Space is `confirm`'s second slot by default and a typed character; "Only `confirm`, `back` and `delete` act" and "it types its character" cannot both hold for Space
- [BLOCKING] Rule 7 (lines 242 to 243), rule 8 (line 251), rule 5 (line 194): an axis pair "takes either an analog source (a stick, mouse movement) or four buttons"; no outcome for `move` on the mouse, `look` on four buttons, Capture of a four-button set, or `scroll`'s two-key second slot
- [BLOCKING] AC-40 (line 1325): "within 100 ms" is a time with no reference machine; ruling R14 asks for a counted part and an ADVISORY timed part
- [RECOMMENDED] Header line 20 vs Dependencies lines 911 to 916 and the systems index: key deps omit 7; Layer `Foundation` against the index's `Core`
- [RECOMMENDED] Formula 6: the tie test between a diagonal key vector and a full stick is a floating-point comparison
- [RECOMMENDED] Interactions with Other Systems (lines 442 to 473): no table rows for 7, 30, 31; the list heading "Relations the systems index does not list yet" is false
- [RECOMMENDED] Rule 3 (line 133), States and Transitions row Watching (line 383), AC-45, AC-49: "nothing acts" beside "`open_system_menu` fires"
- [RECOMMENDED] Rule 4 and Interactions row 29: `scroll` delivers a wheel count or a stick rate; the kind, the curve and the unit are not stated
- [RECOMMENDED] Rule 12: `navigate` with two opposite keys, or a stick and the D-pad pushing different ways at once, has no stated result
- [RECOMMENDED] States and Transitions 1 (lines 369 to 374): what happens when Game flow changes the mode while a letter board is open
- [RECOMMENDED] Acceptance Criteria gaps: clash with an empty slot, reset of one action, Space in Text entry, held W after refocus is only in AC-50, AC-45 out of order
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b6c24fa3cc5ee35b201f97f5f3804cefffd421e1
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/game-flow.md c5c7db758295ca2ff67d99b7bfe5b9fcfc358094
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f
Reviewed-Content-Hash: design/gdd/interface-foundation.md 141a153d4eaa469ee54d2fb912099dd1da7d1fda
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 3f8530d7af7f5d4a09c8df5d0d02aa59235ae910
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317

### Full report (second review)

## Design Review: Input and Bindings
Specialists consulted: none (lean: one independent reviewer applied the game-design, systems and QA checks itself)
Re-review: Yes — prior verdict was NEEDS REVISION on 2026-12-12

How read: all 1473 lines of the target, in ranges, every section and table. The freshness check printed CHANGED for the target and the registry, so a full review was done. Read for facts: the rulings file (all of it, R1 to R44); the first review's log; `game-flow.md` (rules 2a and 11 text, the modes table, Defeat edge cases, dependency rows); `interface-foundation.md` (rules 12, 38 to 40, the scroll rule, the Input rows and edge cases); `hero-actions.md` (press clock lines); the grep hits of `heroes-and-party.md`, `hud.md`, `party-movement-and-camera.md` and `combat-presentation-and-feedback.md` for this document; `systems-index.md` row 1 and the dependency columns; `game-concept.md` (Pillar 4 and the controller and rebinding lines). Lines the owner decided (the quoted rule block, lines 100 to 109) were not reviewed. Nothing was unreadable.

### Completeness: 8/8 sections present (all 8 required at workflow `full`)
`gdd-structure-check.sh`: PRESENT Overview, Player Fantasy, Detailed Rules (as `## Detailed Design`), Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. No ABSENT or PLACEHOLDER. None is an empty heading.

### Dependency Graph
- ✓ party-movement-and-camera.md (2), game-flow.md (6), heroes-and-party.md (7), hero-actions.md (8), interface-foundation.md (29), hud.md (30), combat-presentation-and-feedback.md (31): exist
- ✗ 5 Interaction, 28 Settings, 42 Accessibility options: not yet written (the document says so); also 32 Hero menus, 33 Map, 35 bindings screen, 44 Store platform: not written
- Bidirectional: Game flow, Hero actions, Party movement, Interface foundation, Combat presentation, HUD and Heroes and party all name this document. Per R15, every written dependency has a row (Dependencies lines 921 to 939); 9, 10, 12, 13, 36 neither read nor are read by input and need none.

### Registry Values
Searched every one of the 361 entry names in the target, case-insensitive, `_` as `[_ ]`. Hits: `look_rate` (3 lines: 544, 546, 1270), `axis_out` (2: 635, 637), `press_memory` (2: 329, 1121), `sound_start_ms`, `party_size` (939), `device_swap_time` (1034); `quality`, `heard`, `Standing` match as English words only. Values: `press_memory` 0.15 s (registry: 0.15, world clock; the document says Hero actions measures it on the world clock: match); `party_size` 4 (match); `device_swap_time` 100 ms (registry 0.1 s: match); `sound_start_ms` 50 (match); `look_rate` range -3 to 3 and `axis_out` 0 to 1 match formulas 3 and 6. No conflicts.

### First review's blocking items
| # | Item | Status |
|---|------|--------|
| 1 | `delete` has no default binding (AC-04 cannot pass) | ANSWERED: rule 5 row `delete` (line 190: Backspace, second slot Delete; no controller default, ruling R30), rule 7 essential on keyboard only (lines 238 to 241), AC-57 and AC-58. AC-04 can now pass. |
| 2 | "One context" against the action table | ANSWERED: rule 3 (lines 122 to 126: one set of slots shared by all contexts), rule 4 note (lines 161 to 162), rule 7 clash across shared contexts (lines 236 to 237), Reset (lines 246 to 247), UI row (line 1086), AC-46. A new gap in the swap is B1 below. |
| 3 | No clock named for press times and timers | ANSWERED: rule 16 (lines 324 to 330, ruling R5), rule 8 (line 255), Formulas 7 and 8 variable rows, Tuning Knobs `capture_timeout`, AC-47. Hero actions line 257 to 260 agrees. |
| 4 | No rule for diagonal `navigate` | ANSWERED: rule 12 (lines 287 to 296, ruling R6), formula 5 `analog_raw` (line 610), AC-48. Interface foundation rule 12 reads the `repeat` flag. |
| 5 | Defeat needs two contexts | ANSWERED: States and Transitions 1 (lines 362 to 368, ruling R1) with Game flow rule 2a and its modes table row; AC-49 and Game flow AC-35 test it. |

### Required Before Implementation

B1. **A swap on a clash can create a second clash** (Detailed Design rule 7, lines 234 to 237; Edge Cases, Rebinding, lines 859 to 862). Rule 3 gives an action several contexts and rule 7 says "One input, one action, per context", with a clash checked where the two actions share a context. The swap gives action B the input action A had. B may have a context A does not have, and a third action C may already hold that input there. Example reachable by rebinding alone: `tab_next` (Menu) is given Backspace, which is allowed because `delete` is only in Text entry; the player then sets `tab_next`'s slot to Enter; Enter swaps with `confirm` (Menu, Conversation, Text entry), which receives Backspace, already `delete`'s in Text entry. The document states no outcome (refuse, cascade, or allow two actions on one input), so the invariant "one input, one action, per context" can break and two programmers will differ. Fix: in rule 7 and the Edge Case add "A swap that would give the moved action an input already held, in any context of the moved action, by a third action is refused with a message naming that action", and an AC beside AC-46 using the example above.

B2. **Space is both `confirm` and a typed character** (rule 5 line 188 "Enter (second slot: Space)"; Edge Cases, Text entry, lines 850 to 851: "If a key bound to an action is pressed during Text entry: it types its character. Only `confirm`, `back` and `delete` act"; AC-26 tests W and Enter only). By default Space is bound to `confirm`, and in a name field a player types spaces. The two sentences give opposite answers for Space (and for any printable key the player binds to `confirm`, `back` or `delete`). Fix: say that in Text entry a key that produces a character types it even when it is bound to `confirm`, `back` or `delete`, so Space confirms nowhere in Text entry and Enter, Esc, Backspace and Delete act; add Space to AC-26 (types a space, `confirm` does not fire). Also say whether the same holds for a printable key the player gives to `delete`.

B3. **Binding an axis pair has no stated outcome** (rule 7 lines 242 to 243: "An axis pair takes either an analog source (a stick, mouse movement) or four buttons"; rule 8 line 251; rule 5 line 194; Edge Cases line 779). Four things are missing. (a) `move` bound to mouse movement: the mouse gives a distance (formula 4), `move` must be a direction of length 0 to 1; no conversion is given. (b) `look` bound to four buttons: no value kind (rate or distance), no speed, no sensitivity or curve. (c) Capture "the next key, button, wheel notch or stick push becomes the binding": for a slot holding four directions it is not said whether Capture runs four times, in what order, or whether one capture can replace one direction, and clash and "essential" checks are per input. (d) `scroll`'s second slot, "Page Up, Page Down", is two buttons, not four, and the wheel default for an axis pair sits against the Edge Case that refuses "a direction of an axis pair" for the wheel. Fix: list, in rule 7, the sources each axis pair accepts (`move`: left or right stick, four keys; `look`: either stick, mouse movement, and say what four buttons deliver or that they are not offered; `scroll`: wheel, a stick, two keys for vertical only), state that Capture on a four-button set captures the four directions one at a time in the order up, down, left, right with Esc cancelling all, and reword the wheel Edge Case to name the actions (`move`, `look`). Add an AC for a four-key capture.

B4. **AC-40 states a time with no reference machine** (line 1325: "the prompt shows the bottom face button within 100 ms"). Ruling R14: split such a criterion into a counted part and an ADVISORY timed part, "until the reference machine is named in the Milestone 1 architecture record (performance budget)". AC-43 and AC-56 were split; this one was not. Fix: "the prompt shows the bottom face button by the sixth drawn frame after the press (counted, not timed)" as the criterion, with the 100 ms figure kept as an ADVISORY line. Interface foundation's `device_swap_time` (0.1 s, 6 frames at 60) is the source.

### Recommended Revisions

1. **Header and layer** (line 20 and the Layer). "Key deps: None hard; soft on 6 Game flow and 29 Interface foundation" omits 7 Heroes and party, which Dependencies (lines 911 to 916) and the index row 1 list as soft. Layer `Foundation` against the index's `Core` for row 1 (Game flow's own header also says Foundation). Add 7 to the header; ask `systems-index.md` row 1 to read Foundation, or change the header to Core.
2. **Formula 6 tie** (line 637). A diagonal key vector is (0.707, 0.707) in floating point, length near 1, against a stick at exactly 1.0 after the clamp: "on a tie" can flip. State the comparison tolerance (for example 0.001, the document's own).
3. **Interactions with Other Systems** (lines 442 to 473). No table rows for 7 Heroes and party, 30 HUD, 31 Combat presentation (31 appears only in a list), and the list heading "Relations the systems index does not list yet" is false: the index lists 6, 7, 30 and 31. Add the rows and replace the heading with "Other relations".
4. **Watching wording** (line 133, line 383, AC-45, AC-49). "Nothing acts there" sits beside "`open_system_menu` fires". Say: the action is delivered to Game flow in every Watching phase; Game flow refuses it where the mode does not allow the pause menu (Game flow's AC-35). Then AC-49 and AC-45 read the same.
5. **`scroll`'s value** (rule 4 row, Interactions row 29). Wheel gives a notch count (Edge Cases line 776 "the full count"), a stick gives a rate (Interface foundation: `scroll_rate` rows a second at a full push, "in proportion to the push"). Say it is marked as one or the other like `look`, and that a stick is shaped by formula 1 and the straight line (exponent 1.0), as `move`.
6. **`navigate` with two sources at once** (rule 12). Two opposite keys (up and down), or the stick pushed one way and the D-pad another, have no stated result. Say rule 15's "pressed last wins" applies and that D-pad and stick are one `navigate` hold, the larger.
7. **A letter board open when the mode changes** (States and Transitions 1, lines 369 to 374). Say the board ends first, as an overlay does (lines 393 to 394), and the context follows the new mode. Interface foundation's edge case (screen closed from outside) already ends Text entry.
8. **Acceptance criteria not covered**: a clash with an empty slot (the other action loses the input, line 234 to 236); Reset of one action whose slots serve several contexts (lines 246 to 247); AC-21's refocus step (W must be pressed again) is only in AC-50; AC-45 sits between AC-26 and AC-27, out of order.

### Specialist Disagreements
None (no specialists spawned in lean mode).

### Nice-to-Have
- Rule 3 (lines 127 to 130) is hard to parse: the Watching and Blocked definitions are interleaved with "and only where the mode allows it". Give each context its own bullet.
- Rule 9 still has no dwell time between active-device switches (first review, Nice-to-Have); a stick held while the mouse moves flips prompts at each move.
- The `Last Verified` date (2026-12-08) and the long CD-GDD-ALIGN line (line 8) are out of step with the 2026-12-12 revisions.
- Open Questions row for `delete` (line 1466) keeps a superseded decision ("on the controller the left face button") beside its replacement; mark it "Superseded by the next row" in its first column.

### Checks applied in place of specialists
- **Game design** (does the design deliver "the controls disappear"): yes. Presses are never held back or saved up, contexts and focus return are explicit, the wheel keeps no lost notches, and the controller has one rule for every ambiguity (diagonals, Defeat, letter board). The two places that can break the feeling are B2 (a name field that submits on a space) and B1 (a rebinding that silently gives two actions one input).
- **Systems** (boundary values through every formula). F1: divisor at least 0.40 (dz_outer 0.80, dz_inner 0.40); output clamped 0 to 1. F2: 0 and 1 fixed for exponent 1.0 to 3.0. F3: -3.0 to 3.0, matching the registry; AC-29 values recomputed. F4: unbounded by design, no divide. F5: press_at 0.10 forces release_at 0.05 by the load clamp; stick direction press 0.30 to 0.90 is reachable on an axis-aligned push at the end of the range; a diagonal needs a larger push by design. F6: bounded 0 to 1; zero vector defined; the tie compare is Recommended 2. F7: threshold `max(switch_stick_min, dz_inner + 0.10)` is at most 0.50 for the dead zone limit 0.40. F8: example recomputed (8 fires at 1.05 s; exactly at 0.40 s gives 2, at 0.39 s gives 1); divisor floor 0.03. No formula goes degenerate inside its stated ranges.
- **QA** (independent testability): every AC names a state, a number and an expected result. Not passable as written: AC-40 (B4). AC-17 and AC-39 wait on stated gates (Open Questions row 1 and Hero actions) and say so. AC-43 and AC-56 follow R14. The "Feel Acceptance Criteria" are playtest questions and are labelled so.

### Senior Verdict
Lean mode: no separate senior review. The first review's five blockers are closed and the cross-document rulings are followed throughout. The four remaining items are narrow, each a sentence or two plus one criterion, and none touches the formulas. With them closed the document is ready for implementation; the engine-ability architecture record (Open Questions row 1) remains the gate it already states.

### Scope Signal
Rough scope signal: L (producer should verify before sprint planning). Eight formulas, ten dependencies, three unwritten, and one likely new ADR (engine input abilities).

### Verdict: NEEDS REVISION

## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 3
Summary: This entry is a closing check: the diff since ace58a1 was read in full and every section it touches was re-read whole; untouched sections stand on the second review. All four blocking items of the second review are answered (B1 rule 7 and AC-59, ruling R54; B2 States and Transitions 1, Edge Cases and AC-26, R55; B3 rules 7 and 8, Edge Cases and AC-60, R56; B4 AC-40, R57). Rulings R54 to R57 are carried as ruled; no new contradiction was found against the formulas, the registry or Game flow and Interface foundation. gdd-structure-check: all 8 sections present.
Prior verdict resolved: Yes (4 of 4 blocking items answered)
Findings:
- [RECOMMENDED] Rules 7 and 8: `navigate` (essential, four directions, defaults arrows, W A S D, D-pad, left stick) is not named in the axis rule; say it follows the two-axis rule (one stick or four buttons, no mouse) and is captured up, down, left, right
- [RECOMMENDED] Rule 8 and Text entry: a letter given to `delete` (or both slots) satisfies the essential check yet can fire nowhere in Text entry (R55); refuse a typing key on `delete`, or say it does not count as a binding for the essential rule
- [RECOMMENDED] Rule 8: while capturing for `look`, mouse travel past `switch_mouse_min` within `switch_window` captures the mouse; the hand that clicked the slot may do this by accident; say the count starts after the first still frame, or ask for the mouse capture by a button
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f82fa6392111da48f7be5bfc7c70f595eed2db82
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/game-flow.md be08134437e9b06e7596ba3640bc523bdfabf06e
Reviewed-Content-Hash: design/gdd/interface-foundation.md d749090bd4698eb482a20a8d8552f0e85ebcfa81

## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches (rule 7, rule 8, Acceptance Criteria) was re-read; untouched sections stand on the earlier reviews. The diff applies the three recommended revisions of the closing check and adds AC-61; it breaks nothing in the formulas, knobs or registry values. No ruling from R79 to R89 names this document. gdd-structure-check: all 8 sections present.
Prior verdict resolved: Yes (3 of 3 recommended revisions applied)
Findings:
- Applied: `navigate` joins the two-axis rule (stick or four buttons, no mouse, no wheel) in rule 7 and rule 8's refusal list
- Applied: a typing key cannot be given to `delete` (rule 7, rule 8), so `delete` always holds a key that can fire
- Applied: mouse travel for `look` Capture is counted only from the first still frame after Capture starts (rule 8)
- AC-61 covers all three and can be tested as written
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b695345f908fbea95662fa35eaab2a8a82a920ea
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1

## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change from 7981e1a to 2754054; the registry's two changes (`speed_floor` on `target_speed`, the new `idle_gap`) were read against it and nothing in this document names them. Everything else stands on the earlier reviews.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b695345f908fbea95662fa35eaab2a8a82a920ea
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/gdd/game-flow.md 9468cb66bf008884bd2f30e26499d443762b8e6c
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3eb7b09b646a60193a4b41936266c24ec842c4f6

## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: Read the diff of this document and of the registry from 2754054 to 7f95b04, after the third cross-document check and ruling R91: the document changed only in the Status line (Approved), and the registry's new `switch_stick_min` (0.50, range 0.30 to 0.90), `switch_mouse_min` (80, 10 to 400) and `switch_window` (0.25 s, 0.05 to 1.00) match formula 7 and the Tuning Knobs rows. Everything else stands on the earlier reviews; the related documents are stamped here as covered by today's cross-document check, not re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 965a8a850516ca33bb93dd29ffbeafc6141070bf
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 828882b8a99b5cbab699d186638b9da00b282d86
Reviewed-Content-Hash: design/gdd/hero-actions.md 11b43aca56dd495fcbd38d0b5e711e31962700c8
Reviewed-Content-Hash: design/gdd/heroes-and-party.md f156a23fa54746da7ed57409bcef9e59bf44dfe2
Reviewed-Content-Hash: design/gdd/hud.md f494b756a7925bb2d07b600471c0c6cc6f3807d2
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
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
Summary: Read the diff of this document (empty) and of the registry from 7f95b04 to f792e54, after the fourth cross-document check and rulings R92 to R95. The registry's new `nav_repeat_interval` (0.1 s, range 0.03 to 0.50, rule 12) matches Tuning Knobs and formula 8; Interface foundation's rule 11 text on `free_pointer` agrees with rule 10. Everything else stands on the earlier reviews; related documents are stamped here as covered by today's cross-document check, not re-read whole.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 458de9063d8a5064eabb85f25a2841c93c8dea94
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 7b9b6fa5275846098973796d6490e0b03f839754
Reviewed-Content-Hash: design/gdd/hero-actions.md c872ee2b22d79d65883ac314a9e81a6eaab08498
Reviewed-Content-Hash: design/gdd/heroes-and-party.md f156a23fa54746da7ed57409bcef9e59bf44dfe2
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/interface-foundation.md dfdb7dd2b81170f03a055ea18b71d155ed0fb9cc
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md 6ccb10d216a5f366ab2f3ef3ac0f68cd7e71635d
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d42c64db544d187760e3c0af5ffa75b32efabc1f
Reviewed-Content-Hash: design/gdd/systems-index.md a14cb863ec73e428f1928357c25f0baa8bbab6d1
Reviewed-Content-Hash: design/registry/entities.yaml 27e5c7478b94b7ee2b52272ffa17e2ff7af1086b

## Review — 2026-12-13 (stamp after ruling R97) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R97 carried into this document what the architecture records settled. In Input and bindings, rule 18 notes the Linux key-held-through-focus-return limit, rule 17 makes navigate wait for a held input, attack and quick_spell pressed in one frame are delivered in arrival order, delete on the keyboard is the field's own erasing (rule 7, Text entry), and AC-35, AC-57 and AC-61 are brought in line. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 458de9063d8a5064eabb85f25a2841c93c8dea94
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 12a357b423a719060fbaeddddf6b79585ea640cb
Reviewed-Content-Hash: design/gdd/hero-actions.md 7f3c2562aa7fec004461cb9ce2b91c77a6aa065a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 809f280e1c6794f018c36de36828740e1ac3068e
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 020421c038809c12efcecf9299080dc2f6940aef
Reviewed-Content-Hash: design/gdd/interface-foundation.md ac9546f6624c7a5d7f7fac6e4b14057fb9998df3
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md f94033b7c3171f33c1ecb6789b06c1499f8ff188
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d22429641c7763a4ac767eb332c7aece93f4b115
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068

## Review — 2026-12-13 (stamp after ruling R98) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: L
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R98 changed nothing in this document. It changed Combat presentation and feedback, Game flow, Interface foundation and Party movement and camera, which this log stamps; those changes are readings and do not contradict this document. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 154364dbe78fbb32df13b1928f3f9fd777f3d3fc
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 20dfe29f5d2b4decab227b846a44d4cd230f8e48
Reviewed-Content-Hash: design/gdd/hero-actions.md 7f3c2562aa7fec004461cb9ce2b91c77a6aa065a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 809f280e1c6794f018c36de36828740e1ac3068e
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 020421c038809c12efcecf9299080dc2f6940aef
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
Summary: Ruling R99 carried into this document what the architecture review settled. In Input and bindings, the Edge Case on stored bindings that cannot be read now says a damaged file with a readable older copy gives the older copy's bindings and no notice, and only when neither can be read are the defaults used and the player told once (point 13 a). The words of AC-36 changed to match, and a dated Open Questions row records it. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md a130235f9514184b364c5aa4b1c91e9b2e44762c
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 4829b91a3df78805dd89da151c16f20a08e99eac
Reviewed-Content-Hash: design/gdd/hero-actions.md 2ef6148bcb9e6b8b4be910f0505ea43ef501f80a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 4056ddc96445e1b7d74b5acfffbba7a240388df8
Reviewed-Content-Hash: design/gdd/hud.md 188615d5021dc4f26be16756d30a33b9b63ba541
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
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
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md c06072e7949284ea47b6840db599831c45adcb74
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 4829b91a3df78805dd89da151c16f20a08e99eac
Reviewed-Content-Hash: design/gdd/hero-actions.md 2ef6148bcb9e6b8b4be910f0505ea43ef501f80a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 4056ddc96445e1b7d74b5acfffbba7a240388df8
Reviewed-Content-Hash: design/gdd/hud.md 188615d5021dc4f26be16756d30a33b9b63ba541
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/party-movement-and-camera.md fe654e7ce20ddc6716692f911fe1685dd48a819b
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 4cb061c6486ca02e097678cc79a1cb0d4e060600
Reviewed-Content-Hash: design/gdd/systems-index.md b79f46e1671df304f7ddd62d4363d77530d955c7
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
