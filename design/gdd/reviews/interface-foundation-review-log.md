# Review Log: Interface Foundation

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 6 | Recommended: 12
Summary: All 8 required sections are present and the design is unusually complete: formulas check out at their boundaries and the worked examples are arithmetically right. The blocking problems are of three kinds. Eight registry entries still hold the first (bitmap-grid) design's values and contradict the document. The document contradicts itself on the hand face's line pitch. Four rules or criteria cannot be built or passed as written (repeat versus fresh press, click-versus-confirm ordering, the one-cue criterion for tab presses, and a knob range that breaks its own stated constraint).
Prior verdict resolved: First review
Findings:
- [BLOCKING] Registry (formulas 1, 3, 5, 8; rules 35, 37; formula 9): entries ui_scale, edge_frame_w, text_floor_met, line_chars, hand_line_pitch, reading_line_pitch, block_w_min/max and arrive_time carry the superseded design's values.
- [BLOCKING] Tuning Knobs, "Knobs that act on each other" (line 1407): "the hand face's 17 units between lines" contradicts rule 35 (hand lines apart 20, body 17).
- [BLOCKING] Core Rules 12 and Edge Cases (lines 373, 1187): "held" versus "fresh press" cannot be told apart from what Input and bindings sends.
- [BLOCKING] Core Rules 16 and AC-23 (lines 417, 1727): "the one pressed first acts" is undefined for a click, which acts on release.
- [BLOCKING] Core Rules 16 and 41 against AC-59 (lines 409, 740, 1904): a tab press moves focus and changes the page, so it is two cue moments, but AC-59 demands exactly one cue.
- [BLOCKING] Tuning Knobs `focus_cue_gap` (lines 1370, 1395): its safe range 0.03 to 0.15 s includes values that break its own constraint "must stay below" Input and bindings' `nav_repeat_interval` (range 0.03 to 0.50 s).
- [RECOMMENDED] Core Rules 42 and 10 (lines 453, 743, 335): whether the sheet's ground settles with its content is not stated; if it does, the world shows for 7 frames, against rule 10.
- [RECOMMENDED] Core Rules 13 (line 382): `pointer_wake` is not defined as per-frame or accumulated movement.
- [RECOMMENDED] Core Rules 25 (line 505): a message is "one line" but may wrap; `message_lines_max` is in unspecified units.
- [RECOMMENDED] Core Rules 30 (line 559): which prompts a screen's row holds is unclear for actions the screen never uses.
- [RECOMMENDED] Core Rules 24 (lines 489, 497): an any-input notice has no stated safe choice, though "a notice without a safe choice cannot be built".
- [RECOMMENDED] Core Rules 16 and 39 (lines 405, 696, 713): `back` "never discards something the player made without a notice", but drafts are dropped by `back` with none.
- [RECOMMENDED] States and Transitions table 1 (line 791): Pressed exit by `press_time` versus a click still held is undefined.
- [RECOMMENDED] Acceptance Criteria AC-08, AC-12, AC-57 (lines 1665, 1682, 1897): not independently testable as worded.
- [RECOMMENDED] Acceptance Criteria: no criterion for rules 16 (tabs, scroll rates), 17 (pick-up and put-down), 25 (messages across a sheet), 35 (plain lettering), the below-comfortable line of rule 5.
- [RECOMMENDED] Cross-References and Dependencies: `heroes-and-party.md` does not cite this document though it owns the `hero.` and `stat.` key groups.
- [RECOMMENDED] Open Questions row 1 (line 1919): engine feasibility is unresolved while the engine reference says mouse and keyboard focus are separate since 4.6; rule 11 depends on it.
- [RECOMMENDED] Formula 5 and rule 36 (line 661): "1.42" and AC-46 hold only while `body_floor_div` is 45.
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3cd312dcd4b34d2bc1e423ca28c5995482deafed
Reviewed-Content-Hash: design/registry/entities.yaml 3d87ac9dda88b79d84a643708573e602982a5cb0
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 55711697802c20118f929c8785c7e859610c87c4
Reviewed-Content-Hash: design/gdd/game-flow.md 99fa5e448fef8f61ed237eead40cc030ae587fe3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 523ca167086efb8abf5e03de9dd7818499680b97
Reviewed-Content-Hash: design/gdd/hud.md 1e96be213b9aa1865b9b8ec58ea685275650bdd8
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md f9792de3a96b4c3c4c3bbe05fa8a73eb90306cca
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 6bf4ab3b87c1666540970042d7ffd7b1af361bd5
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 53643fa7b230810f8cb4b1a777fca1418412af43
Reviewed-Content-Hash: design/art/art-bible.md dbf7926c6650b6a822d746eb9a88c70e558c3482
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 7e6e3b2c50867a75c227a8aba62ac4ed766373ca
Reviewed-Content-Hash: design/gdd/creature-behaviour.md c8c4f9982667edb49dc7a30166b42f982f3caadc

### Full report

## Design Review: Interface Foundation
Specialists consulted: none (lean mode; the game-design, systems and QA checks were applied by the one reviewer)
Re-review: No — first review

All 1,946 lines were read, in ranges by heading, tables included: Summary, Overview, Player Fantasy, Core Rules 1 to 45, States and Transitions, Interactions, Formulas 1 to 9, Edge Cases, Dependencies, Tuning Knobs, Visual/Audio, Game Feel, UI Requirements, Cross-References, Acceptance Criteria AC-01 to AC-61, Open Questions. Nothing was left unread. The owner's quoted decisions (lines 63 to 86; the 2026-12-12 "No full opaque bands" line) were not reviewed, only checked for consistent use.

### Completeness: 8/8 sections present (all REQUIRED at `full`)
`gdd-structure-check.sh` reports PRESENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. None is a placeholder. Extra sections (Visual/Audio, Game Feel, UI Requirements, Cross-References, Open Questions) are also present. The Formulas section has variables, ranges and worked examples for all nine formulas.

### Dependency Graph
- ok `design/gdd/input-and-bindings.md`: exists, and names this document in return (lines 147 to 153, 323, 391, 852).
- ok `design/gdd/game-flow.md`: exists. It names this document in return (line 224 Notice row at priority 95, "Every mode except Boot", no pause menu; line 380; line 641).
- ok `design/gdd/sound-playback-and-mix.md`: exists, names this system (line 797, soft dependency, "ten moments").
- ok `design/gdd/hud.md`: exists, names this system throughout (rules 5, 29, 31).
- ok `design/gdd/combat-presentation-and-feedback.md`: exists, names this system.
- ok `design/art/art-bible.md`, `design/gdd/game-concept.md`: exist.
- not bidirectional: `design/gdd/heroes-and-party.md` exists but does not mention Interface foundation, though rule 32 and the Cross-References table give it the `hero.` and `stat.` key groups (see Recommended 10).
- NOT FOUND, and the document says so: 5 Interaction, 4 Period rendering, 19 Party creation, 28 Settings, 32 Hero menus, 33 Map, 34 Conversation and service screens, 35 Title and system menus, 40 Journal, 42 Accessibility options, 43 Localisation readiness, 44 Store platform integration. These are all flagged "not yet written", which is expected.

### Registry Values
Entries owned by this document (source: design/gdd/interface-foundation.md): ui_scale, edge_frame_w, text_floor_met, message_time, line_chars, sheet_frame_w, sheet_frame_h, min_window_w, min_window_h, edge_margin, min_target, hand_line_pitch, reading_line_pitch, body_floor_div, text_growth, block_w_min, block_w_max, device_swap_time, arrive_time, notice_priority, notice_queue_max, message_lines_max (22 entries; the `^  - name:` list and the owner-block grep were checked; the whole document was read, so every mention was checked, not only the grep lines).

Agree with the document: sheet_frame_w 640, sheet_frame_h 360, min_window 1280 by 720, edge_margin 8, min_target 16, body_floor_div 45, text_growth 0.4, device_swap_time 0.1, notice_priority 95 (and Game flow's table agrees), notice_queue_max 4, message_lines_max 3, message_time (expression and 2.0 to 8.0 s).

**Conflicts (these are Required item 1):**

| Registry entry | Registry says | Document says |
|---|---|---|
| ui_scale | `max(1, floor(min(...)))`, "always a whole number" | Formula 1 (line 888): `min(...)`, "not rounded"; rule 2: 2.625 at 1680 by 1050 |
| edge_frame_w | `min(canvas_w, floor(canvas_h * 16 / 9))` | Formula 3 (line 939): no floor |
| text_floor_met | `body * ui_scale >= screen_h / body_floor_div`; hand body 16, title body 21 | Formula 5 (line 1013): also `body_px_min` (18); rule 35 (line 620): hand body 17, title body 25 |
| line_chars | avg_advance 6, 9, 12; output 24 to 75 | Formula 8 (line 1112): 3.85, 5.78, 7.71; output 24 to 74 |
| hand_line_pitch | 17 ("capitals 12, body 16") | Rule 35 (line 620): lines apart 20, capitals 9, body 17 |
| reading_line_pitch | 11; "16 at Large and 22 at Largest" | Rules 35 and 36 (lines 620, 649 to 653): 12, 18 and 24 |
| block_w_min, block_w_max | 288 and 450 | Rule 37 (line 673) and Tuning Knobs: 190 and 288 |
| arrive_time | 0.1 s, "stepped arrival ... in arrive_steps (3) steps" | Formula 9 (line 1126): 0.12 s, smooth, no steps |

Also: the registry notes for sheet_frame_w, min_window_w, min_window_h and edge_margin are consistent, but the min_window_w note says "Below it a unit falls to 1 screen pixel", which is no longer how formula 1 works (it falls toward 1.0 continuously, 1.997 at 1279 by 719).

### Required Before Implementation

1. **Registry is stale against the document (eight entries).** Where: registry entries in the table above; document lines 886 to 1151, 618 to 622, 649 to 653, 673. The registry still records the first design (whole-number unit, 6, 9 and 12 advances, 288 to 450 blocks, 3-step arrival). A programmer who reads the registry builds the withdrawn bitmap-grid design; one who reads the GDD builds the smooth one. Fix: update the eight entries in `design/registry/entities.yaml` to the document's values and expressions (listed in the table above), bump `revised:`, and drop the "stepped arrival" and "always a whole number" wording. The document needs no change. [systems check]

2. **The hand face's line pitch contradicts itself.** Where: Tuning Knobs, "Knobs that act on each other", last bullet (line 1407): "the hand face's 17 units between lines: a row of one hand line is 17 units and clears the target". Rule 35's table (line 620) gives the hand face "Lines apart 20", "Body 17"; AC-47 (line 1841) measures "lines 60 apart" at 3 pixels a unit, which is 20. A list row is therefore either 17 or 20 units tall, and a screen of 12 rows differs by 36 units. Fix: say which figure sets a list row (state "a row is `hand_line_pitch` high"), correct line 1407 to "20 units between lines (17 of body)", and set the registry's `hand_line_pitch` to the same figure (see item 1).

3. **Held versus fresh `navigate` is not something the kit can see.** Where: rule 12 (line 373 "a direction that is being held stops at the last row ... A fresh press at the end wraps"), Edge Cases (line 1187), AC-16 (line 1697). Input and bindings rule 12 (line 259 of that document) only says `navigate` "fires once, waits `nav_repeat_delay`, then fires every `nav_repeat_interval`", and passes nothing that marks a fire as a repeat, and no release of a direction on the axis pair. AC-16 cannot be built. Fix: here, state that the kit treats a `navigate` fire as a repeat when Input and bindings marks it so. Other document: `design/gdd/input-and-bindings.md`, rule 12 and its Interactions row for system 29, add a "repeat" flag on each `navigate` fire (false for the first fire after the direction was neutral, true for each later fire while it stays held).

4. **"The one pressed first acts" is undefined for a click.** Where: rule 16, last bullet (line 417), Edge Cases (line 1184), AC-23 (line 1727). A click acts on release (rule 16, line 400), so a click can be pressed at 9.990 s, released at 10.004 s, while `confirm` is pressed at 10.000 s. "Pressed first" gives the click; the AC's own wording ("a click released at 10.004 s") gives `confirm`. Two programmers build different things. Fix: write "the act with the earlier time acts: `confirm` by its press time, a click by its release time", and add the pressed-before-confirm case to AC-23 with its expected result.

5. **AC-59 cannot pass for a tab press.** Where: rule 16, tab bullet (line 409: "The new page's focus is its remembered piece"), rule 41 (line 731: "focus moved" and "a page changed" are two moments), AC-59 (line 1904: "exactly one cue"). A tab press moves focus and changes the page, so it asks for two cues. The same applies to a `confirm` that opens a notice (confirm cue and notice cue), and to a `back` that closes a screen (back cue; arrival cue of the screen beneath is not asked, which is fine, but the rule is not stated). Fix: add to rule 41 "a page change plays the page cue only; focus set by a page change or by a screen opening plays no focus cue", and word AC-59 as "exactly one cue from the moments of rule 41 that the press causes, listed per press kind", or exempt `confirm` acts that raise a notice.

6. **`focus_cue_gap`'s safe range breaks its own constraint.** Where: Tuning Knobs (line 1370: range 0.03 to 0.15 s) and "Knobs that act on each other" (line 1395: "the gap must stay below the interval, or a held direction loses ticks"). Input and bindings' `nav_repeat_interval` ranges 0.03 to 0.50 s (its line 890). At `focus_cue_gap` 0.05 (the default) and `nav_repeat_interval` 0.03, every other step is silent, inside both stated safe ranges; at gap 0.15 and interval 0.10 (default) the same. Fix: define the gap as `min(focus_cue_gap, nav_repeat_interval - one frame)`, or narrow `focus_cue_gap`'s safe range to "below `nav_repeat_interval`" and say in Input and bindings' knob row that its floor is this gap.

### Recommended Revisions

1. **Does the sheet's ground settle with its content?** Rule 42 (line 743) draws "the screen" `settle_dist` (6) units above its place, over 0.12 s; rule 10 (line 331) says a sheet's ground runs to the canvas edges "so the world is not seen while a sheet is open"; AC-57 (line 1897) says no frame shows it "part clear". If the ground moves up with the content, 6 units of world show at the bottom for about 7 frames. Fix: state that only the sheet's content settles and its ground does not move (or is drawn 6 units taller), and make AC-57 measurable ("no world pixel is visible inside the canvas on any arrival frame of a sheet").
2. **`pointer_wake` is per-frame or accumulated?** Rule 13 (line 382): "Only movement of at least `pointer_wake` units does." AC-18 (line 1707) moves 1 unit, then 3 units. A slow drift of 0.5 unit a frame never wakes under the per-frame reading and does under the accumulated one. Fix: state "movement summed since the pointer last rested, where resting means no movement for N ms", and give the wake in AC-18 a step.
3. **A message is "one line" but may wrap; the unit of `message_lines_max` is unclear.** Rule 25 (line 505) says "one line of words"; line 517 lets it wrap; the HUD (rule 31, line 611) says this document's rule 25 "now says a message may wrap", and HUD formula 8 (line 1049) bounds the stack by height. The registry says the unit is "lines". Fix: rewrite the first sentence as "one slip of words", define `message_lines_max` as slips, and say the HUD's height bound can show fewer.
4. **Which prompts does a screen's prompt row hold?** Rule 30 (line 559): a prompt "for each of `confirm`, `back`, `secondary` and the tab actions that does something now", and one with nothing to do is drawn Unavailable "so the row does not jump". For a screen that never uses `secondary` or tabs, it is not said whether the Unavailable prompt is shown. Fix: add to the screen definition of rule 19 "which of the row's actions it uses", and say the row holds exactly those.
5. **Any-input notice and the safe choice.** Rule 24 (lines 489 to 500): every notice names a safe choice and "a notice without a safe choice cannot be built" (AC-33), but an any-input notice ("controller lost") is answered by any input and has no choices. Fix: say an any-input notice has exactly one choice, which is its safe choice, and AC-33 allows it.
6. **`back` on a draft.** Rule 16 (line 405): `back` "never discards something the player made without a notice first". Rule 39 (line 696) and rule 40 (line 713): `back` drops the draft and closes the board with no notice. A hero's name typed in Party creation is something the player made. Fix: either exempt a draft in rule 16 by name, or give "keep, drop, go on" a notice when the draft differs from the kept words.
7. **Pressed state against a held click.** States and Transitions table 1 (line 791): Pressed exits "when `press_time` has passed; or, for a click, the button is released or dragged off". For a click held longer than 0.06 s, the piece leaves Pressed (to Focused) while the click is still pending. Fix: say "a click's Pressed look lasts until the release or the drag-off, but not less than `press_time`".
8. **Untestable wording in three criteria.** AC-08 (line 1667): "each state can still be told from the other four" in greyscale. Fix: name the difference, for example "each differs from the others by at least one named shape element (hand, stroke, set-down)". AC-12 (line 1682): "as wide as the edge frame" tests an exact equality, so a piece one unit narrower passes the check while being a band. Fix: use rule 10's meaning, for example "wider than a stated share of the edge frame", and state that share (HUD's `row_share_max` is 0.5 and may be the number). AC-57 (line 1897): "none shows it part clear" (see item 1).
9. **Rules with no criterion.** None covers: rule 16's tab wrap and `scroll` rates (`wheel_rows`, `scroll_rate`); rule 17's pick-up and put-down by `confirm` and `drag_start`; rule 25's "message waiting when a sheet opens is shown after it closes"; rule 35's plain lettering and the italic's replacement; rule 5's below-comfortable line; rule 29's widest-width rule when an action's pictures differ in width. Fix: add one AC each, with the starting values.
10. **A key-group owner that does not know it.** Rule 32 and Cross-References row (line 1611) give `hero.` and `stat.` to Heroes and party; `design/gdd/heroes-and-party.md` has no mention of this document. Other document: `design/gdd/heroes-and-party.md`, add to its Dependencies a row "29 Interface foundation: its names are text keys in the `hero.` and `stat.` groups (rules 31 and 32)", as Creature roster and Hero actions have done.
11. **The engine question under rule 11 is open but the rules assume yes.** Open Questions row 1 (line 1919): the engine reference (`docs/engine-reference/godot/modules/ui.md`, line 19) says mouse and touch focus has been separate from keyboard and gamepad focus since 4.6, and rule 11 asks for a single focus. This is honestly marked NOT SOURCEABLE for the rest. Fix: no change to this document needed beyond keeping the deadline; but the first story for this system must not start before the ADR, as the row says. Left as Recommended because the document says so and the question is assigned.
12. **The 1.42 figure and AC-46 hold only at `body_floor_div` 45.** Rule 36 (line 661) and AC-46 (line 1832) state the default size for named screens as fact, but formula 5's result depends on the knob, whose safe range (30 to 60) moves the 1.42 ratio (at 30, Standard is never the default on 16:9). Fix: say in rule 36 "at the starting values" and note the formula as the rule.

### Specialist Disagreements
None; no specialists were run.

### Nice-to-Have
- AC-61 (line 1782) sits between AC-35 and AC-36 out of numeric order; renumber or note why.
- Game Feel, input table (line 1493): the pointer "must not trail the hand at any frame rate" with a 17 ms budget cannot be met at 30 frames a second (one frame is 33 ms); say "one frame at the display's rate, and the pointer is a hardware-rate or latest-sample draw".
- Formula 4, Output Range (line 991): "cannot pass 640 + 4.0 x 360 = 2080" holds only inside the sheet frame; on a wider canvas the bound is higher. Say so or drop it.
- The Creative Director line (header, line 8) records that no separate reviewer had read the document before this review; once this review's items are resolved, update it.
- Rule 5 and the Tuning Knobs row for `min_window` (line 1352): the safe range runs to 1920 by 1080, though nothing in the document says what would change at that size; say what the upper bound is for.

### Game-design check (does it deliver its Player Fantasy?)
Largely yes. The fantasy has six promises (always know where you are; every press answers; usable on the frame it appears and gone the next; the prompt shows the device in hand and catches up within a tenth of a second; no clipped words; the same on every screen), and rules 7, 44, 20 and 21, 29, 37 and 19 deliver each, with criteria. Two soft spots: (a) rule 8, which lets focus rest on unusable rows, trades extra presses for clarity, as the header itself says, and is left to the menu proof; (b) "a press never does nothing in silence" is met by rule 44, but the item 5 count of cues and item 6 of the draft rules bend it at the edges. The pillar line on usability (Pillar 5) and the controller-equals-mouse fence (Pillar 4, concept go/no-go) are carried by rules 11 to 17 and AC-25. No rule contradicts the pillars or tone.

### Systems check (boundary values)
- Formula 1: 640 by 360 gives 1.0; 7680 by 4320 gives 12.0; 1279 by 719 gives 1.997; no division by zero (frame figures are fixed). Fine.
- Formula 2 and 3: the dominant direction is exactly 640 or 360; `edge_w` never falls under 640; `sheet_y` is 0 or more. Portrait screens (for example 1280 by 1600) give an edge frame 640 wide by 800 tall; legal, and the HUD sits at the far corners; not degenerate.
- Formula 4: scores are 0 or more; ties are fully ordered; the "centre further" test removes self and behind. One soft spot: overlapping pieces give `ahead` 0 and can beat a piece directly in line; not degenerate.
- Formula 5: at `body_floor_div` 30 to 35, Standard is never met on 16:9; Largest is met on every screen wider than 0.71 of its height. At 640 by 360 only Largest passes. No NaN, no empty result (the "Largest if none" fallback). Fine.
- Formula 6: `message_min` and `message_max` ranges meet at 4.0 without crossing. Fine. `chars` over 120 is clamped by `message_max`.
- Formula 7: `lead` never lets the lower bound pass the upper; `visible` 1 and 2 give lead 0; focus 0 and the last row work as shown. Fine.
- Formula 8: at 190 and Largest gives 24 characters, the stated floor; 288 at Standard gives 74. Fine.
- Formula 9: `arrive_time` 0 is handled; a long frame still lands on the same figure. Fine.
All worked examples in the document were recomputed and are right (for example 2.625, 2.133, 3.84 s, 2.67, 0.67, 0.17, 54, 36, 27).

### QA check (criteria)
Of 61 criteria, 49 are independently testable as worded. Not as worded: AC-08, AC-12, AC-23 (ordering), AC-57, AC-59 (see Required 4 and 5 and Recommended 1 and 8). The seven Feel criteria are playtest questions and are labelled so; they are acceptable as such, though "no tester loses track" has no sample size. Coverage gaps are in Recommended 9.

### Senior Verdict
No creative-director agent was run in lean mode. Reviewer's synthesis: the design is coherent, well argued and carefully worked, and its behaviour is settled. It should not go to programmers yet because the registry, which programmers are told to trust, describes a design the owner rejected, and because one contradiction (line pitch), one missing input (repeat flag) and two criteria that cannot be passed as written would each make two programmers build different things. All six are small edits; none needs a design decision from the owner. The look itself (the owner's open questions in the header and Open Questions) is not a blocker for this document.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). Nine formulas, 45 rules, 13 dependencies (12 in the index plus 4 relations not yet indexed), a new mode added to Game flow, a text-key table shared by every system, and likely several ADRs (the separate smooth interface layer, outline-face rendering at a fractional unit, the single focus over the engine's separate focuses, the pointer, the keyed table).

### Verdict: NEEDS REVISION

## Review — 2026-12-12 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean, one independent reviewer)
Blocking items: 4 | Recommended: 13
Summary: All six blocking items of the first review are answered: the registry now holds the smooth design's values, the hand pitch is 20 everywhere, `repeat`, the click-versus-`confirm` ordering, the one-cue rule and the `focus_cue_gap` clamp are all in place and the criteria match them. The document as it now stands has four new blocking items: its controller-lost edge case contradicts Game flow's rule 17 and ruling R42; a press dropped under rule 16 has no stated outcome and contradicts rule 44; rule 12 does not say whether a fresh press at the end of a list wraps or leaves for a piece beyond it; and `min_target`'s safe range includes values its own row calls unsafe.
Prior verdict resolved: Yes (6 of 6)
Findings:
- [BLOCKING] Edge Cases, "Screens and notices" (lines 1259-1261): "Game flow enters Pause and no notice is raised" contradicts Game flow rule 17 and ruling R42 (Pause, and Game flow asks for an any-input notice over it).
- [BLOCKING] Core Rules 16, 41, 44 and Edge Cases (lines 425-428, 800-803, 1225-1227): the press "dropped" when two acts arrive in one frame has no stated cue, while rule 44 allows only `navigate` toward an edge to do nothing.
- [BLOCKING] Core Rules 12 and Formula 4 (lines 372-377, 1016-1021): a fresh `navigate` at the last row of a list or grid "wraps to the other end", but a piece may lie beyond the list (formula 4, a named neighbour); which wins is not stated.
- [BLOCKING] Tuning Knobs, `min_target` (line 1412) against rule 9 (line 325): safe range 14-24 includes 14 and 15, which the row itself says "break the art bible's floor".
- [RECOMMENDED] Dependencies (line 1375): "These twelve match the systems index" over a table of thirteen rows.
- [RECOMMENDED] Core Rules 24 and AC-61 (lines 496-498, 1856-1860): "a press the player has just made" has no window; "the first meaningful input" is undefined.
- [RECOMMENDED] Core Rules 28 (line 566): the HUD's rule 26 departs from it (no "not bound" tile on a plate's pick key) and says "both documents say so"; this one does not.
- [RECOMMENDED] Formula 3 (lines 994-996) and registry `edge_frame_w`: edge_w is always 640 on every supported screen, but the output range says "640 to canvas_w".
- [RECOMMENDED] Core Rules 5 and Formula 2 (lines 222-225, 966): no upper bound on canvas height; HUD's `frame_h` is 360-600 and Combat presentation's 360-480.
- [RECOMMENDED] Visual/Audio Requirements (line 1501) against rule 1 and formula 1: art painted at 6 pixels a unit is scaled up where `ui_scale` runs to 12.
- [RECOMMENDED] Core Rules 42, `working_step`, AC-58 (lines 787, 1439, 1974): "flash" is undefined; the working mark steps 8 times a second against `flash_max` 3.
- [RECOMMENDED] Core Rules 16 and 24 (lines 410, 489): `back` closes "the letter board, then a notice, then the screen", but a notice is on top and takes all input.
- [RECOMMENDED] States and Transitions 1 and rule 13 (lines 829-835, 383-390): "a click gives focus first, rule 13", but rule 13 gives focus only for pointer movement of `pointer_wake`.
- [RECOMMENDED] States and Transitions 2 and 5 (lines 837-848, 870-877): no row for a displaced yes (Asked to Closed), a notice raised while Arriving, or a waiting message when the base mode changes.
- [RECOMMENDED] Rule 10 (lines 350-357): the art bible's mood table (line 375) says a world behind a menu "dims to its shadow tone"; this document chooses no dim and does not name that line.
- [RECOMMENDED] Game Feel, Input Responsiveness (lines 1556-1560) and Acceptance Criteria: the frame counts are "the criterion" but no AC states them (3 frames for `confirm`, click, `back`; 6 for a text-size change).
- [RECOMMENDED] Rule 41 and AC-55 (lines 760-762, 1959-1963): "never loses ticks" ignores frame jitter at gap equal to interval; AC-55 does not say how each of the ten moments is caused.
Reviewed-Content-Hash: design/gdd/interface-foundation.md 141a153d4eaa469ee54d2fb912099dd1da7d1fda
Reviewed-Content-Hash: design/registry/entities.yaml 9a6f4b5e603f003d2fc50e8dc80f173ca6184d05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 26988edc854d7bf1b53aeaf10fa5693dd2c190f4
Reviewed-Content-Hash: design/gdd/game-concept.md 9a4379a8afcadaa50d3f6ca6fee608c5a784ee26
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b6c24fa3cc5ee35b201f97f5f3804cefffd421e1
Reviewed-Content-Hash: design/gdd/game-flow.md c5c7db758295ca2ff67d99b7bfe5b9fcfc358094
Reviewed-Content-Hash: design/gdd/hud.md 7557e38eede892e4f8d9bcf376bbadb10f1d0d31
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 2ec50f9eb1d03ddb7649670a55eaa0037f4e9c25
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 9f5114cd3bc4415e8122168180ec9c483cadcec4
Reviewed-Content-Hash: design/gdd/heroes-and-party.md e7827fdccbf4d59ae4b0cd86c97977bb6a15e283
Reviewed-Content-Hash: design/gdd/hero-actions.md 49b13121c9b5dbf6001f35485fa181bd19a19d3f
Reviewed-Content-Hash: design/gdd/conditions.md 81914657edae74751691c37d4d9009037cfb8003
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 269e4611c4ed114d575d49c53c67a28a7cbfecc1
Reviewed-Content-Hash: design/gdd/systems-index.md d011c908a94048761cd154164b4d7008b8958317
Reviewed-Content-Hash: design/art/art-bible.md 7aed66e3f3205a9b5c47e75e014d9c966706c2c4
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b

### Full report (second review)

## Design Review: Interface Foundation
Specialists consulted: none (lean mode; the game-design, systems and QA checks were applied by the one reviewer)
Re-review: Yes — prior verdict was NEEDS REVISION on 2026-12-12

All 2,075 lines were read in ranges by heading, tables included: header, Summary, Overview, Player Fantasy, Core Rules 1 to 45, States and Transitions 1 to 5, Interactions, Formulas 1 to 9, Edge Cases, Dependencies (both tables), Tuning Knobs, Visual/Audio, Game Feel, UI Requirements, Cross-References, Acceptance Criteria AC-01 to AC-67, Open Questions. Nothing was left unread. The owner's quoted decisions (lines 63 to 86, the 2026-12-12 "No full opaque bands") were not reviewed, only checked for consistent use. Freshness check: the target changed since the first review (hash differs), so this is a full review.

### First review's blocking items

| # | First review's blocking item | Status |
|---|---|---|
| 1 | Eight registry entries held the withdrawn bitmap design | ANSWERED. Registry lines 1380-1440 and 2870-3030 now give `ui_scale` `min(...)` not rounded, `edge_frame_w` with no floor, `text_floor_met` with `body_px_min`, `line_chars` with 3.85/5.78/7.71 and 24-74, `hand_line_pitch` 20, `reading_line_pitch` 12, `block_w_min/max` 190/288, `arrive_time` 0.12 smooth. Every one agrees with the document. |
| 2 | Hand face's line pitch contradicted itself (17 vs 20) | ANSWERED. Rule 35 (line 644) says a row "is `hand_line_pitch` high ... 20 units"; Tuning Knobs (line 1466) says "20 units between lines (17 of body)"; AC-47 and the registry agree. |
| 3 | Held versus fresh `navigate` not visible to the kit | ANSWERED. Rule 12 (lines 375-377), Edge Cases (1228-1230) and AC-16 (1768-1771) read the `repeat` flag; Input and bindings rule 12 (line 292) carries it (ruling R6). The remaining question about what a fresh press does at the end of a list is new item 3 below. |
| 4 | "The one pressed first acts" undefined for a click | ANSWERED. Rule 16 (lines 425-428) uses the act's time (`confirm` by press, click by release, `confirm` on a tie); Edge Cases (1225) and AC-23 (1798-1803) agree and the three cases in AC-23 compute correctly. The outcome of the dropped press is new item 2. |
| 5 | AC-59 "exactly one cue" impossible for a tab press | ANSWERED. Rule 41 (lines 763-772) now says a press asks for one cue and what it causes plays none; AC-59 (1976-1983) names the page cue for a tab, the refusal cue for a refused press, and the confirm cue alone for a `confirm` that raises a notice or opens a sheet. |
| 6 | `focus_cue_gap` range broke its own constraint | ANSWERED. Rule 41 (lines 760-762) and the knob row (1428) make the gap in force the smaller of `focus_cue_gap` and `nav_repeat_interval`, as ruling R6 says. See Recommended 13 for a residual wording point. |

Result: 6 of 6 answered.

### Completeness: 8/8 sections present (all REQUIRED at `full`)
`gdd-structure-check.sh` reports PRESENT: Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria. None is a placeholder. Extra sections (Visual/Audio, Game Feel, UI Requirements, Cross-References, Open Questions) are present.

### Dependency Graph
- ok `input-and-bindings.md`, `game-flow.md`, `sound-playback-and-mix.md`, `hud.md`, `combat-presentation-and-feedback.md`, `heroes-and-party.md`, `hero-actions.md`, `conditions.md`, `creature-roster-and-threat-reading.md`: all exist and each names this document in return (Input line 153-159 and 455; Game flow 255 and 489; Sound 933; HUD 924 and 1324; Combat 1108 and 1608; Heroes 917; Hero actions 1284; Conditions 1098; Creature roster 1394).
- ok `design/art/art-bible.md`, `design/gdd/game-concept.md`, `design/gdd/systems-index.md`: exist; the index row 29 lists 1, 6 and 36 (soft), matching the document.
- NOT FOUND, and the document says "not yet written": 5 Interaction, 4 Period rendering, 19 Party creation, 28 Settings, 32 Hero menus, 33 Map, 34 Conversation and service screens, 35 Title and system menus, 40 Journal, 42 Accessibility options, 43 Localisation readiness, 44 Store platform integration. Correct.
- Stale count: Dependencies line 1375 says "These twelve" over a first table of thirteen rows (Recommended 1).

### Registry Values
Terms searched (whole document, case-insensitive, `_` as `[_ ]`): ui_scale, edge_frame_w, text_floor_met, message_time, line_chars, sheet_frame_w/h, min_window_w/h, edge_margin, min_target, hand_line_pitch, reading_line_pitch, body_floor_div, text_growth, block_w_min/max, device_swap_time, arrive_time, notice_priority, notice_queue_max, message_lines_max: 97 lines printed, plus searches for 17, 450, "whole number", "stepped", "bitmap". Every line agrees with the registry. No conflicts. Two registry points for the coordinating agent: `min_target`'s note and range (item 4 below) and `edge_frame_w`'s output range [640, 7680] (Recommended 4). The registry's `notice_priority` 95 agrees with Game flow's table (line 255).

### Required Before Implementation

1. **The controller-lost edge case contradicts Game flow and ruling R42.** Where: Edge Cases, "Screens and notices", lines 1259-1261: "If the active controller is lost while exploring: Game flow enters Pause and no notice is raised. The any-input notice is for the cases where Pause cannot open (Game flow, rule 17)." Game flow rule 17 (lines 366-372) and AC-41 (line 1225) say Pause is entered with the reason and Game flow "asks Interface foundation for an any-input notice ... over the pause screen, as soon as Pause has taken effect"; ruling R42 settles it ("Game flow, when it enters Pause for that reason"). A programmer following this edge case builds no notice over Pause; one following Game flow builds one. Fix: replace with "Game flow enters Pause with the reason and asks for an any-input notice over the pause screen (Game flow rule 17, ruling R42). The first input from any device answers it and the pause screen stays." Keep the Visual/Audio row (line 1494), which already agrees. [game-designer check]

2. **A dropped press has no stated outcome.** Where: rule 16, last bullet (lines 425-428: "the one with the earlier time acts and the other is dropped"); Edge Cases (1225-1227); rule 44 (lines 800-803: "The one press that may do nothing is `navigate` toward an edge"); rule 41 ("Each `confirm`, click, `back`, `secondary` or tab press asks for one cue"). A `confirm` dropped because a click acted in the same frame gets, by rule 44, "the act, or the refusal with its reason", and by rule 16 neither. AC-23 says "only the act of `confirm` happens" and is silent on the cue. Two programmers build a silent drop and a refusal cue. Fix: decide and write one line in rule 16: either "a dropped press plays the refusal cue and the reason line says nothing" or add "a press dropped by this rule" to rule 44's exceptions and to rule 41 as "asks for no cue", and add the cue to AC-23's three cases. The player-facing sense of rule 44 favours the refusal cue. [game-designer, QA check]

3. **A fresh `navigate` at the end of a list: wrap or leave?** Where: rule 12 (lines 372-377: "A screen may name the neighbour ... Otherwise the kit finds the nearest piece that way by position (formula 4). If no piece lies that way, focus stays ... In a list or a grid, a fire that [is a repeat] stops at the last row or cell. A fire not so marked ... wraps to the other end"). Formula 4 (lines 1016-1021) makes any focusable piece beyond the focus a candidate, so a button below a list is a candidate for `navigate` down from the list's last row. The rule does not say whether the fresh press goes to that button or wraps to the first row. Read literally the button can never be reached from the list except by a named neighbour. A repeat fire "stops at the last row", so that case is also unclear when a piece lies beyond. For a grid, "the other end" is also not said (end of the row, or the first row of the same column). AC-16 tests only a list with nothing beyond it. Fix: add to rule 12: "At the last row of a list (or last cell of a grid in that direction): a fresh press goes to the piece the screen names or formula 4 finds beyond it, and wraps to the first row (in a grid, the first cell of the same column or row) only when there is none; a repeat fire stops." Add an AC with a button below a list. If the design intends wrap to win, say so and say how the pieces beyond are reached. [game-designer, QA check]

4. **`min_target`'s safe range includes values its own row calls unsafe.** Where: Tuning Knobs, `min_target` (line 1412): safe range "14–24"; decrease effect "Below 16 it breaks the art bible's floor of 48 screen pixels at 1080 lines"; rule 9 (line 325) takes 16 as "the art bible's floor". Safe range should not include values that break the floor it protects. The registry carries the same range (note on `min_target`). Fix: set the safe range to 16-24 and drop "below 16" to a note that the floor is the lower bound. Other document: `design/registry/entities.yaml`, `min_target` notes "Safe range 14 to 24" to "16 to 24". [systems check]

### Recommended Revisions

1. **Stale count** (line 1375): "These twelve match the systems index" over thirteen rows (1, 6, 19, 30, 31, 32, 33, 34, 35, 40, 42, 43, 44). Say thirteen. [systems check]
2. **`just made` and `meaningful` are undefined** (rule 24, lines 496-498, 510-511; AC-61, 1856-1860). AC-61 uses "this frame or the last" and tests only "this frame" and "none"; the rule says "just". Write the window in the rule ("a press read in the frame of the ask or the frame before") and say what counts as meaningful input for an any-input notice (a press or a click, not pointer movement or stick drift). [QA check]
3. **Rule 28 against the HUD's rule 26.** HUD line 2073 records that its pick key is not drawn when unbound, "departs from Interface foundation's rule 28 ... both documents say so"; this document does not mention it. Add to rule 28 "except where a piece's owner states otherwise (the HUD's pick key, its rule 26)". Other document: none.
4. **Formula 3's output range misstates the result** (lines 994-996: "edge_w from 640 to canvas_w"). Because one canvas side is always exactly its frame figure, edge_w is exactly 640 on every supported screen (HUD line 966 already says "Always 640"). Say so, and drop "up to sixteen ninths" from rule 4's sense or keep it as the reason. Other document: `design/registry/entities.yaml`, `edge_frame_w` output_range [640, 7680] to [640, 640] or a note.
5. **No upper bound on the canvas's other side.** Rule 5 sets only a minimum window. Formula 1 allows 640 by 4320; the HUD's `frame_h` is 360-600 and Combat presentation's is 360-480. Name the tallest supported canvas (or the narrowest aspect) and say what happens beyond it (the window cannot be made so narrow, or the frame is held at that height). Other documents: HUD formula range and Combat presentation range follow the figure chosen.
6. **Scaling up.** Visual/Audio (line 1501) paints each piece "at 6 screen pixels to a unit ... and scaled down smoothly", but formula 1's range reaches 12.0 (7680 by 4320), where it would be scaled up, which rule 1 forbids ("Nothing in the interface is drawn small and scaled up"). Either cap supported screens at 6.0 or paint at 12.
7. **"Flash" is undefined and the working mark may break the limit.** Rule 42 and AC-58 say nothing flashes "more than three times in a second"; the working mark steps 8 times a second (`working_step` 0.125 s, line 1439) and the knob note says "below 0.08 s it nears the flash limit". Define a flash (a piece's whole brightness changing, on and off) and state that a turning mark is not one, or lower the claim; AC-58 then can be passed.
8. **`back` order** (rule 16, line 410): "the letter board, then a notice, then the screen". A notice is on top (layer 3) and nothing beneath takes input (rule 24), so with a board open and a notice raised `back` answers the notice. Say "the topmost".
9. **A click and focus.** States table 1 (line 834) says "a click gives focus first, rule 13", but rule 13 gives focus only for movement of `pointer_wake`; a click under a pointer that has not woken is not covered. Say that a click takes focus at once, whatever the pointer's rest.
10. **State tables have gaps.** Table 2 has no row for a yes displaced before taking effect (Asked to Closed, "displaced", rule 20) or for a notice raised during Arriving; rule 25 does not say what a *waiting* message does when the base mode changes (only a showing one is dropped).
11. **The art bible's mood table** (`design/art/art-bible.md` line 375) says a world behind a menu "dims to its shadow tone and never blurs"; rule 10 chooses no dim. The document flags the choice as the authoring agent's but does not name that line. Name it in Open Questions row "Behind a panel". Other document: art bible, change that line when the owner rules.
12. **Frame-count criteria missing.** Game Feel (lines 1556-1560) says the frame counts "are the criterion", but no AC states them (3 frames for `confirm`, click and `back`; 6 for a change of text size or language), and the millisecond figures are ADVISORY per R14. Add one AC for the counted frames.
13. **Cue gap wording** (rule 41, lines 760-762; knob row 1455): "a held direction never loses ticks" is not guaranteed at a gap equal to the interval, since a fire one frame early falls inside the gap. Ruling R6 sets the clamp, so keep it, but say "one frame's tolerance" or state that a tick may be lost to frame jitter. AC-55 should also say how each of the ten moments is caused (a moment a press causes plays no cue of its own).

### Specialist Disagreements
None; no specialists were run.

### Nice-to-Have
- AC-61 sits between AC-35 and AC-36 out of numeric order.
- Header line 8: "no separate reviewer has read this document" is no longer true after two independent reviews; update it.
- Formula 7: `rows` ranges from 0 while `focus` is defined only from 0 to rows - 1; an empty list shows one row (rule 15), so say rows is 1 or more.
- Formula 8: 3.85 x 2 is 7.70, the table says 7.71; say both come from the measured face.
- Player Fantasy line 157: "A press never does nothing in silence" is stronger than rule 44's exemption of `navigate` at an edge; add "`navigate` at an edge aside".
- AC-62 tests `tab_next` wrap only; add `tab_previous` from the first page.
- Rule 12, grid: "last row or cell" does not say which axis wraps (covered by Required 3).

### Game-design check (does it deliver its Player Fantasy?)
Yes. Each promise has a rule and a criterion: every press answers (44, AC-59; the dropped press is Required 2), the screen is usable on the frame it appears (20, AC-26) and gone the next (21, AC-28), the brass hand and madder line mark where you are (7, AC-08), an unusable remedy stays and says why (8, AC-10), the foot shows the device in hand and follows it in a tenth of a second (26 to 30, AC-38), no clipped words (37, AC-48), and the same on every screen (6, 19, 30). The pointer, wheel and keys reach everything a controller does (17, AC-25, AC-63). No rule contradicts the pillars' tone; the Pillar 5 line on usability and the Pillar 4 fence are carried. The one place the fantasy is bent is a press dropped in silence (Required 2).

### Systems check (boundary values)
- Formula 1: 640 by 360 gives 1.0; 1279 by 719 gives 1.997; 7680 by 4320 gives 12.0; no division by zero. Fine.
- Formula 2: one side always exactly its frame figure; 640 by 4320 gives a canvas 640 by 4320 (legal by the formula, unbounded, Recommended 5).
- Formula 3: edge_w is 640 at every input (output range wrong, Recommended 4); sheet_x and sheet_y never negative.
- Formula 4: scores 0 or more; ties fully ordered; overlap gives ahead 0 (not degenerate). The worked example recomputes (20, 28, 15).
- Formula 5: recomputed all six AC-46 cases (Standard at 1920x1080, 1680x1050, 1280x720; Large at 1280x1024, 1600x1200, 1024x600, 800x450; Largest at 640x360); each is right. At `body_px_min` 24 and 640 by 360 nothing is met and Largest is the fallback. The 1.42 and 0.95 ratios recompute (640/450, 640/675).
- Formula 6: min and max meet at 4.0 without crossing; the three examples recompute (3.84, 2.0, 8.0).
- Formula 7: lead never lets the lower bound pass the upper; both worked examples recompute (rows 1-10, rows 20-29); `rows` 0 undefined (Nice-to-Have).
- Formula 8: 190/7.71 = 24, 288/3.85 = 74, 210 gives 54, 36, 27; AC-49 right.
- Formula 9: t = 0 gives 6.0, 0.04 gives 2.67, 0.08 gives 0.67, 0.1 gives 0.17; `arrive_time` 0 guarded.
- AC-01 to AC-05, AC-07, AC-12, AC-47 and AC-65 were recomputed and are right.

### QA check (criteria)
Of 67 criteria plus 7 Feel questions, 64 are independently testable as worded. Not as worded: AC-23 (no cue stated for the dropped press, Required 2), AC-16 (no case with a piece beyond the list, Required 3), AC-61 ("just made", Recommended 2), AC-55 (how each moment is caused, Recommended 13), AC-58 ("flash" undefined, Recommended 7). The seven Feel criteria are playtest questions and labelled as such. The first review's gaps (rules 16, 17, 25, 35, 5) now have AC-62 to AC-66.

### Senior Verdict
No creative-director agent was run in lean mode. Reviewer's synthesis: the revision answered every blocking item of the first review and the registry is now trustworthy; the arithmetic is clean throughout. What is left is small: one sentence that contradicts Game flow's settled rule, one press whose outcome is unwritten, one navigation case every list screen will hit, and one knob range. All four are edits that need no owner decision (item 2 needs a one-word choice, and the player-facing sense favours the refusal cue). The look questions and the 8-asset art cost remain the owner's and are not blockers for this document.

### Scope Signal
Rough scope signal: XL (producer should verify before sprint planning). Nine formulas, 45 rules, 13 index dependencies plus 8 other relations, a new Game flow mode, a keyed text table shared by every system, and several likely ADRs (separate smooth interface layer, outline faces at a fractional unit, one focus over the engine's two, the pointer, the keyed table).

### Verdict: NEEDS REVISION

## Review — 2026-12-12 (closing check) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); closing check by the second reviewer
Blocking items: 0 | Recommended: 7
Summary: This entry is a closing check: the diff since ace58a1 was read in full and every section it touches (rules 10, 12, 13, 16, 28, 41, 44; States table 2; Interactions; Formula 3; Edge Cases; Dependencies; the min_target knob; AC-16 and AC-23; Open Questions) was re-read whole; untouched sections stand on the second review. All four blocking items are answered and rulings R42, R62, R63 and R76 are carried as ruled. The recommended items that were not taken up are wording or cross-note matters and do not hold the verdict.
Prior verdict resolved: Yes (4 of 4)
Findings:
- [RESOLVED] Edge Cases, controller lost (was 1259): now Pause with the reason, then an any-input notice over it, as Game flow rule 17 and R42 say.
- [RESOLVED] Rules 16, 41, 44, Player Fantasy, AC-23 (R62): the later of two acts is dropped silently and listed as one of two silent cases; criteria and rule agree.
- [RESOLVED] Rule 12, Edge Cases, AC-16 (R63): named neighbour, then formula 4, then wrap; a repeat never wraps; the list-with-button and grid cases are in AC-16 and recompute.
- [RESOLVED] Tuning Knobs min_target: range 16-24, and the registry note and range agree. Registry edge_frame_w [640, 640] agrees with the new Formula 3 output range.
- [RECOMMENDED] Tuning Knobs, knobs that act on each other (line 1490): "a held direction never loses ticks" contradicts rule 41's new "may lose its tick to that frame's jitter".
- [RECOMMENDED] Rule 24 and AC-61: "just made" press has no window; "meaningful input" undefined (unchanged from second review).
- [RECOMMENDED] Rule 5 and Formula 2: no upper bound on canvas height against HUD 360-600 and Combat 360-480 (unchanged).
- [RECOMMENDED] Visual/Audio: art painted at 6 pixels a unit is scaled up where ui_scale runs to 12, against rule 1 (unchanged).
- [RECOMMENDED] Rule 42, working_step, AC-58: "flash" undefined; the working mark steps 8 times a second (unchanged).
- [RECOMMENDED] States tables 2 and 5: no row for a notice raised during Arriving, or a waiting message when the base mode changes (the displaced yes is now covered).
- [RECOMMENDED] Game Feel and Acceptance Criteria: the frame counts are "the criterion" but no AC states them; AC-55 does not say how each moment is caused (unchanged).
Reviewed-Content-Hash: design/gdd/interface-foundation.md d749090bd4698eb482a20a8d8552f0e85ebcfa81
Reviewed-Content-Hash: design/registry/entities.yaml 94493c543f60f0b316ef620ddb12a187946ade63
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 5d0b69bdbfef4a5110ac1a2cc49fc7e287313a83
Reviewed-Content-Hash: design/gdd/game-flow.md be08134437e9b06e7596ba3640bc523bdfabf06e
Reviewed-Content-Hash: design/gdd/systems-index.md 6b0b514db2f2a6ba172ea1238932c320bc56077d

## Review — 2026-12-12 (confirming check after the gate's fixes) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); confirming check by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This entry is a confirming check: the diff from 2a287e9 to 7981e1a was read in full and every section it touches (rules 3, 5, 24, 25, 42; States tables 2 and 5; Formulas 2 and 3; Edge Cases; Tuning Knobs; Visual/Audio; Game Feel; AC-55, AC-58, AC-61, AC-68 to AC-70; Open Questions) was re-read whole; untouched sections stand on the earlier reviews. Ruling R88 is carried as ruled, and the new figures and criteria recompute.
Prior verdict resolved: Yes (7 of 7 recommended revisions of the closing check applied)
Findings:
- [APPLIED] Knobs that act on each other: "ticks at each step" with the one-frame-early loss stated, now matching rule 41 (R88 c).
- [APPLIED] Rule 24 and AC-61: "just made" is the frame of the ask or the frame before, with the two-frames-before case; meaningful input is Input and bindings' rule 9 (names agree with its formula 7).
- [APPLIED] Rules 3 and 5, Formulas 2 and 3, Edge Cases, AC-69: supported shapes 4:3 to 32:9 (canvas 640 by 480 to 1280 by 360, edge frame 360 to 480 high); AC-69 figures recompute (ui_scale 3.0 and 4.0, sheet_y 60, edge_x 320, anchors 632, 472, 952, 640).
- [APPLIED] Visual/Audio: art painted at 12 pixels a unit, so never scaled up (R88 c).
- [APPLIED] Rule 42 and AC-58: a flash is defined; the working mark is not one.
- [APPLIED] States tables 2 and 5, rule 25, AC-70: Arriving to Covered, and a waiting message dropped on a base mode change (R88 b).
- [APPLIED] Game Feel, AC-68 and AC-55: the frame counts are criteria and each moment's cause is stated.
- Structure check: 8/8 sections present. No registry knob was touched by the diff.
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3eb7b09b646a60193a4b41936266c24ec842c4f6
Reviewed-Content-Hash: design/registry/entities.yaml e17aa24741b230089eab0dbea412006a917eb78f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 36535de04029261af50cb922de6cf1d45a9393e1
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b695345f908fbea95662fa35eaab2a8a82a920ea

## Review — 2026-12-12 (last stamp, after ruling R90) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); last stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: This document did not change from 7981e1a to 2754054; the registry's two changes (speed_floor on target_speed, new idle_gap) were read against it and neither is named or contradicted anywhere in it. Everything else stands on the earlier reviews.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: design/gdd/interface-foundation.md 3eb7b09b646a60193a4b41936266c24ec842c4f6
Reviewed-Content-Hash: design/registry/entities.yaml 2b02978dc226dc1a5e3417b4085de8da3d36a882
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 8a71de8aa0a39d5773d599bb0d61249cbc23a912
Reviewed-Content-Hash: design/gdd/input-and-bindings.md b695345f908fbea95662fa35eaab2a8a82a920ea

## Review — 2026-12-12 (stamp after ruling R91) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: Read the diff of this document (the Status line only) and of the registry from 2754054 to 7f95b04: the three formula entries now naming canvas_h agree with formula 2's name for the edge frame's height, and switch_stick_min, switch_mouse_min and switch_window carry this document as a reader and match rule 24's use of them. Everything else stands on the earlier reviews; the related documents stamped here were covered by today's cross-document check, not re-read whole.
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
Reviewed-Content-Hash: design/gdd/hero-actions.md 11b43aca56dd495fcbd38d0b5e711e31962700c8
Reviewed-Content-Hash: design/gdd/heroes-and-party.md f156a23fa54746da7ed57409bcef9e59bf44dfe2
Reviewed-Content-Hash: design/gdd/hud.md f494b756a7925bb2d07b600471c0c6cc6f3807d2
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/interface-foundation.md 5cd8de2282de9bd7701fc462e70375891749bd83
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md c745021e4e1ece0d1a59651771c0e15b51d40faf
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md 81c301a5d693e9a35271c715b5a3b5c1e478aaf9
Reviewed-Content-Hash: design/registry/entities.yaml 31bbb48d4d3f65ad3c1cf73b86ee5a26a48f22e1
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b

## Review — 2026-12-12 (stamp after rulings R92 to R95) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (lean); stamp by the second reviewer
Blocking items: 0 | Recommended: 0
Summary: Read the diff of this document (rule 11's second paragraph, rule 35's table) and of the registry from 7f95b04 to f792e54: rule 11 agrees with HUD rule 26, with rule 7's table (a tile's Pressed look has no hand), with rule 17 and with every acceptance criterion; rule 35's harm-chip faces agree with Combat presentation rule 28 and `chip`; the nine new registry entries match this document's values and ranges. Everything else stands on the earlier reviews; the related documents stamped here were covered by today's cross-document check, not re-read whole.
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
Reviewed-Content-Hash: design/gdd/hero-actions.md c872ee2b22d79d65883ac314a9e81a6eaab08498
Reviewed-Content-Hash: design/gdd/heroes-and-party.md f156a23fa54746da7ed57409bcef9e59bf44dfe2
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md f1aabec2cff04eb25915880dee88641d9c3da228
Reviewed-Content-Hash: design/gdd/interface-foundation.md dfdb7dd2b81170f03a055ea18b71d155ed0fb9cc
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d42c64db544d187760e3c0af5ffa75b32efabc1f
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md a14cb863ec73e428f1928357c25f0baa8bbab6d1
Reviewed-Content-Hash: design/registry/entities.yaml 27e5c7478b94b7ee2b52272ffa17e2ff7af1086b
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b

## Review — 2026-12-13 (stamp after ruling R97) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R97 carried into this document what the architecture records settled. In Interface foundation, rule 31 draws the start-up failure screen with the engine's own font and theme, and rule 24 settles the two askers of Notice and that a notice takes no answer in its first frame. No value in the registry changed. The verdict of the previous entry stands.
Prior verdict resolved: Yes
Findings:
- none
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/art/art-bible.md 8270a5d12491af14cd8fbe5109a471663484cd09
Reviewed-Content-Hash: design/gdd/combat-presentation-and-feedback.md 458de9063d8a5064eabb85f25a2841c93c8dea94
Reviewed-Content-Hash: design/gdd/conditions.md f839fd47c0429820f2aee4e823bb6f8a89673394
Reviewed-Content-Hash: design/gdd/creature-behaviour.md f421c4a97dded8809d760a882d5411cc0bda1655
Reviewed-Content-Hash: design/gdd/creature-roster-and-threat-reading.md 19a41dbd70b32cc4005bfc610d16723bdfffe4f2
Reviewed-Content-Hash: design/gdd/game-concept.md 164408c7cc58b549c1b9fe9afeea046e9206048c
Reviewed-Content-Hash: design/gdd/game-flow.md 12a357b423a719060fbaeddddf6b79585ea640cb
Reviewed-Content-Hash: design/gdd/hero-actions.md 7f3c2562aa7fec004461cb9ce2b91c77a6aa065a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 809f280e1c6794f018c36de36828740e1ac3068e
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 020421c038809c12efcecf9299080dc2f6940aef
Reviewed-Content-Hash: design/gdd/interface-foundation.md ac9546f6624c7a5d7f7fac6e4b14057fb9998df3
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md d22429641c7763a4ac767eb332c7aece93f4b115
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md dbae508017b82ccaf8e16367222d35534ccdc530
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b

## Review — 2026-12-13 (stamp after ruling R98) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R98 carried into this document what the last architecture records settled. In Interface foundation, rule 24 (first bullet) and the Interactions and Dependencies rows for system 6 no longer say this document adds the Notice mode: Game flow owns it, each notice shown is owned by whoever asked for it, and the kit draws it. No value in the registry changed. The verdict of the previous entry stands.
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
Reviewed-Content-Hash: design/gdd/hero-actions.md 7f3c2562aa7fec004461cb9ce2b91c77a6aa065a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 809f280e1c6794f018c36de36828740e1ac3068e
Reviewed-Content-Hash: design/gdd/hud.md 80f6131de4d0f4ce65c2f6c6df091d5a4f4264e3
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 020421c038809c12efcecf9299080dc2f6940aef
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 833964fb9fe6b971d672cc9f6aed80d82af8a00b
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md 6c332a721303d419d4fc459b84aeb940d52e2eb4
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b

## Review — 2026-12-13 (stamp after ruling R99) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
Specialists: none (stamp after a cross-document ruling; no new review pass)
Blocking items: 0 | Recommended: 0
Summary: Ruling R99 changed nothing in this document. Cross-document files changed; this document's text did not. R99 changed Combat presentation and feedback, Conditions, Creature behaviour, Game flow, Hero actions, Heroes and party, HUD, Input and bindings and Sound playback and mix, which this log stamps; those changes are readings and small corrections and do not contradict this document. No value in the registry changed. The verdict of the previous entry stands.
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
Reviewed-Content-Hash: design/gdd/hero-actions.md 2ef6148bcb9e6b8b4be910f0505ea43ef501f80a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 4056ddc96445e1b7d74b5acfffbba7a240388df8
Reviewed-Content-Hash: design/gdd/hud.md 188615d5021dc4f26be16756d30a33b9b63ba541
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 11ec73fa1b2c70692602011f5cf92486eba6ef79
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md ee0abd31df88e270e181ef63b723f7cfd130ccf4
Reviewed-Content-Hash: design/registry/entities.yaml dfa8de9e516323d5ec336ee30ccd11ad1b328068
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b

## Review — 2026-12-13 (stamp after ruling R100) — Verdict: APPROVED
Review mode: lean · Workflow: full
Scope signal: XL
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
Reviewed-Content-Hash: design/gdd/hero-actions.md 2ef6148bcb9e6b8b4be910f0505ea43ef501f80a
Reviewed-Content-Hash: design/gdd/heroes-and-party.md 4056ddc96445e1b7d74b5acfffbba7a240388df8
Reviewed-Content-Hash: design/gdd/hud.md 188615d5021dc4f26be16756d30a33b9b63ba541
Reviewed-Content-Hash: design/gdd/input-and-bindings.md 1f0d722d26fa21f5c8e9dd336b532cd3be6b57be
Reviewed-Content-Hash: design/gdd/interface-foundation.md d386178b551ac66ec65460f14943444af836f798
Reviewed-Content-Hash: design/gdd/reviews/cross-document-rulings-2026-12-12.md 4cb061c6486ca02e097678cc79a1cb0d4e060600
Reviewed-Content-Hash: design/gdd/sound-playback-and-mix.md a90e58be0c0233d78cb163e8df9165a8299e8a37
Reviewed-Content-Hash: design/gdd/systems-index.md b79f46e1671df304f7ddd62d4363d77530d955c7
Reviewed-Content-Hash: design/registry/entities.yaml c9828670fd16de4ceff4108f3c4c91ba5de3e3e4
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b
