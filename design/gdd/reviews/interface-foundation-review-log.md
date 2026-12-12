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
