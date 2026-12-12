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
