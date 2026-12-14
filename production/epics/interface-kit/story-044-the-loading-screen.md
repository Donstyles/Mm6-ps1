# Story 044: The launch Loading shows a Loading sheet: the kit's ground over the whole window, one lettered line, and the working mark turning at the sheet frame's lower right

> **Epic**: Interface foundation and the kit
> **Status**: Done
> **Layer**: Foundation (system 29's rules; the sheet drawn in Presentation, `src/ui/screens/loading/`; App lines in `src/app/` by the lead)
> **Type**: UI
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14

## Context

World-structure story 013 ran the launch Loading windowed at 1280 by 720 while `gate_court` built. Its first Loading frame (`production/qa/evidence/world-structure-story-013-gate-court-loaded/01-loading-first-frame-1280x720.png`) is flat grey `4d4d4d`, the world viewport's clear colour, because the kit has no Loading screen. Story 013's lead ruling 4 gives that gap to this epic. This is that story.

Game flow asks for a screen "that shows the game is working, with motion on the interface clock so a stall can be told from work" (Visual/Audio Requirements; UI Requirements, "That the game is loading, and that it is still working": Loading screen, every frame, on the interface clock). The pattern library fixes only the Working Mark for it: the lower right of the sheet frame, `edge_margin` in, no sound (`design/ux/interaction-patterns.md`, Working Mark, P7; Gaps, "Loading screen layout | 35 (or Game flow's stand-in) | Only the Working Mark is fixed here"). The HUD spec's context table says the same: over Loading the HUD shows nothing, and the Working Mark sits at the sheet frame's lower right (`design/ux/hud.md`, Loading row). Loading is a base mode, Stopped, with the Blocked input context (`assets/data/flow/flow_modes.json`). ADR-0011's table puts it with Title: "A base mode whose screen is a sheet (Title, Loading)": OverWorld hidden, that sheet in Screens. Decision 6 names App as the builder of "Game flow's pause panel, Defeat and loading sheet" at stage 10.

So the Loading screen is Game flow's stand-in sheet, drawn with the kit (Interface foundation rule 10, ruling R76): a sheet bound to mode `loading`, its ground the kit's table top over the whole canvas (rule 10: "its ground runs on to the edges of the canvas, so the world is not seen while a sheet is open"), the existing `KitWorkingMark` (story 017's piece; the kit already turns the marks of every shown screen in `present`), and one lettered line. The line is there because a screen with no piece that takes focus is refused at definition (rule 11; Edge Cases, "If a screen has no piece that takes focus at all"; ADR-0011 Decision 6.1). It is also what a screen reader says while the game loads.

The title is the model: `src/ui/screens/title/` holds `TitleScreen` (a `KitScreen` whose `Table` fills the root's canvas in `lay_out`) and `TitleOwner` (built once at stage 10 (f), defines the screen with its own `ModeAsker`, never asks for the mode because Game flow enters it itself). The Loading screen follows the same shape.

**GDD**: `design/gdd/interface-foundation.md` (rules 6, 10, 11, 19, 20, 42, 43; the Marks table's working mark); `design/gdd/game-flow.md` (rule 18; States and Transitions, Loading "Shows that it is working"; Visual/Audio Requirements; UI Requirements)
**UX**: `design/ux/interaction-patterns.md` (Sheet-Frame Layout; Working Mark, P7); `design/ux/hud.md` (context table, Loading row)
**Requirement**: `TR-ui-003`, `TR-ui-004`, `TR-ui-005`, `TR-ui-008`, `TR-ui-015`; serves TR-flow-012 and TR-flow-013 (the launch Loading)
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks; ADR-0005: State and dependency injection (stage 10 (f), screen owners)
**ADR Decision Summary**: ADR-0011 Decision 1's table: a base mode whose screen is a sheet hides OverWorld and shows that sheet. Decision 6: a screen is a scene built once by its owner (App for Game flow's loading sheet) at stage 10, defined with `Screens.define(def, root, asker)`; no focusable piece is refused with one fault; shown the frame its mode applies. Decision 2 and 10: lettering native, pictures kept in `production/qa/evidence/`. ADR-0004 Decision 5: the interface clock runs in every mode, so the mark turns while Loading holds the world Stopped. ADR-0005 Decision 9: stage 10 (f) builds each screen owner after the kit.
**ADR Version**: ADR-0011 2026-12-13 (amended 2026-12-13); ADR-0004 2026-12-12 (amended 2026-12-13); ADR-0005 2026-12-12 (amended 2026-12-13)
**ADR status check**: Accepted, all. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH (epic level)
**Engine Notes**: The pictures are a real windowed run (`godot --path . --windowed --resolution <size>` under Xvfb, `.claude/docs/run-and-observe.md`), not a parse check. The launch path reaches Loading only with the Title row taken out of the mode table in memory, as `tests/integration/app/world_structure_shot.gd` does (with a Title row, Boot goes to Title and "New game" is Unavailable).

**Control Manifest Rules (Presentation, ADR-0011; Foundation, composition root)**:
- Required: every piece is a `KitPiece`; position and size are set only in `lay_out`. (ADR-0011 Guidelines)
- Required: screenshots are taken at the listed resolutions and kept in `production/qa/evidence/`. (ADR-0011 D10)
- Required: App builds every service in Boot stages; a screen's owner is built at stage 10 (f) after the kit. (ADR-0005 D9)
- Forbidden: `Tween`; root stretch; `content_scale_factor`. (ADR-0011 Alternatives)
- Forbidden: words written in code; every word comes from a keyed table through `Text`. (Interface foundation rule 31; ADR-0007)

---

## Acceptance Criteria

*From Game flow's Visual/Audio and UI Requirements (Loading), Interface foundation rules 10, 11, 19, 20, 42 and 43, the pattern library's Working Mark (P7) and world-structure story 013's lead ruling 4:*

- [x] **AC-1 Defined at Boot.** **GIVEN** App booted headless through the real stages on the shipped data, **THEN** `services.loading_owner` holds a `LoadingOwner` whose screen the kit took: `kit.screens().handle_of(&"loading")` is not null, its definition is mode `loading`, form `SHEET`, `back_at_last` `BACK_NOTHING`, first piece the line `working_line`; the owner is in `built` after the title's owner; no fault is logged; and `stage_10_check_keys` checks the screen's keys, so English has words for `loading.working` (no WARNING). **AND GIVEN** the kit not built, **THEN** no Loading owner is built and nothing is logged for it.
- [x] **AC-2 Shown with Loading, gone with it.** **GIVEN** the whole-game boot with the Title row taken out (the launch path straight to Loading, world-structure story 013's test data), **WHEN** frames run, **THEN** on the first frame Loading is the top the Loading root is under `Screens`, whole, with OverWorld hidden; focus is on `working_line`, which takes focus and cannot act (`can_act()` false), and its `describe()` names its words; no press reaches it (input context Blocked); and on the first Exploring frame the root is no longer under `Screens` and no Loading piece is drawn.
- [x] **AC-3 The mark turns on the interface clock.** **GIVEN** that run, **THEN** while Loading is on top the mark's `position()` steps by one every `working_step` (0.125 s) of interface time, through all 8 positions in 1 s of Loading, with the world Stopped and world time unchanged; **AND GIVEN** interface motion off (`ui.motion` false), **THEN** it still turns the same way (story 017 ruling 2) and the sheet is in place on its first frame. The mark asks no sound.
- [x] **AC-4 Retained windowed screenshots (UI evidence).** **GIVEN** the game run windowed through the real Boot, launch path to the launch Loading of `gate_court`, at 1280x720, **WHEN** the first Loading frame and a Loading frame at least 0.25 s of interface time later are captured, **THEN** in both every pixel of the window is the sheet's (the table top's ground under the line and the mark): no pixel of the world clear colour `4d4d4d` and none black; the working mark's box is inside the sheet frame's lower right, `edge_margin` (8 units, 16 px at 1280x720) in from the sheet frame's right and bottom edges; the line reads "Loading" (or the words `loading.working` holds) in the reading face; and the mark's position differs between the two frames. The first Exploring frame of the same run shows `gate_court` with no Loading piece left. The same first Loading frame is captured at 1440x1080 and at 2560x1080 launch sizes with the same no-`4d4d4d` check, and the mark is `edge_margin` in from the sheet frame's corner there (at 1440x1080 the sheet frame is 1440 by 810 at y 135; at 2560x1080 it is 1920 by 1080 at x 320). All five PNGs are retained in `production/qa/evidence/interface-kit-story-044-loading-screen/` and each is `Read` back before the story closes; the run's printed lines (renderer, frames Loading ran, the mark's positions, the `4d4d4d` count per frame) go in the story's completion notes.

---

## Implementation Notes

- **Files, after the title.** `src/ui/screens/loading/loading_screen.tscn` and `loading_screen.gd` (`LoadingScreen extends KitScreen`, `@tool`, `static func definition() -> ScreenDef`, `setup(parts)`, `text_keys()`, `lay_out` filling `Table` with the root's canvas exactly as `TitleScreen.lay_out` does). Nodes: `Table` (`KitPlate`, `look_kind` `table_top`), `WorkingLine` (the line, `piece_id` `working_line`, anchored to the sheet frame, centred, one hand line high) and `Mark` (`KitWorkingMark`, `place_u` `Rect2(620, 340, 12, 12)` against the sheet frame, which is the frame's 640 by 360 less `edge_margin` 8 and the mark's 12 by 12 look row). `loading_owner.gd` (`LoadingOwner`, after `TitleOwner`): builds once, defines with `ModeAsker.new(&"loading")`, never asks for the mode (Game flow enters Loading itself, and the kit shows the sheet from the recorded `mode_changed`), `text_keys()`, `teardown()`.
- **Words.** One key, `loading.working`, English "Loading", in a new `assets/text/en/loading.json` laid out as `title.json` is. If `Text` reads a fixed list of table files rather than the folder, add the file to that list.
- **Lead ruling needed: what the focusable line is.** Default: a `KitChoice` subclass beside `KitEmptyRow` (`KitStatusLine`, kind `status_line`) whose `can_act()` is false and which is never Unavailable, so a reader says its words and not "unavailable"; its look rows copy the choice's Rest and Focused rows in `assets/data/ui/ui_look.json` (story 003's check covers the new rows). The one brass hand then sits beside it, as rule 11 says for any focused piece. The art director looks at AC-4's pictures for the hand beside "Loading"; if it reads as a menu, that is a GDD question (a screen with no focusable piece is refused today) for the game designer, not a change in this story.
- **App lines (the lead's, last).** `src/app/services.gd`: `var loading_owner: LoadingOwner`. `src/app/boot_stages.gd`: `_build_loading(services)` straight after `_build_title(services)` in `stage_10`, appended to `built`; `stage_10_check_keys` also checks `services.loading_owner.text_keys()`. No wiring: the owner hears nothing.
- **The picture run.** Extend `tests/integration/app/world_structure_shot.gd` with `--size` and a second Loading capture, or add `tests/visual/loading_screen_capture.gd` on the same launch path. The `4d4d4d` count is over every pixel of the read-back image.
- Rule 41's arrival cue is asked when the Loading sheet first shows (no press opened it), as story 017's ruling 3 accepted for the title. Nothing new is added for it.
- The Loading root is a sheet, so on a resize it depends on story 045 (a shown sheet's root follows the canvas). This story's pictures are taken at launch sizes, which `Screens._show` already fits.

---

## Out of Scope

- The notices over Loading for a failed or stalled load (Game flow rule 18; their own stories in the flow and kit epics).
- System 35's real Loading screen layout (art, a picture of the place, hints): the pattern library leaves it to 35. This is Game flow's stand-in.
- A share-done bar: Loading shows no share done (Game flow; pattern library, "Progress bar | Working Mark").
- A loading sound: Game flow's Visual/Audio row says "Not yet specified"; the mark asks no sound (P7).
- A shown sheet keeping the canvas after a window resize: story 045.

---

## Files

- `src/ui/screens/loading/loading_screen.tscn`, `src/ui/screens/loading/loading_screen.gd`, `src/ui/screens/loading/loading_owner.gd`
- `src/ui/kit/kit_status_line.gd` (if the default ruling holds) and its rows in `assets/data/ui/ui_look.json`
- `assets/text/en/loading.json`
- `src/app/services.gd`, `src/app/boot_stages.gd` (the lead's lines)
- `tests/integration/ui/ui_loading_screen_test.gd` (AC-1 to AC-3)
- `tests/integration/app/world_structure_shot.gd` or `tests/visual/loading_screen_capture.gd` (AC-4)
- `production/qa/evidence/interface-kit-story-044-loading-screen/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: the producer applied the QA lens; AC-1 to AC-3 are automated and observable through `Services`, `Screens`, `describe()` and `KitWorkingMark.position()`; AC-4 is five retained pictures with a pixel count. The qa-lead agent was not run, per the coordinator's brief.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: the five retained PNGs in `production/qa/evidence/interface-kit-story-044-loading-screen/`, each `Read` back; and `tests/integration/ui/ui_loading_screen_test.gd` passing under `bash tests/run.sh`.

**Status**: [x] Created: `tests/integration/ui/ui_loading_screen_test.gd` (8 tests, passing) and five PNGs in `production/qa/evidence/interface-kit-story-044-loading-screen/`, each read back

---

## Dependencies

- Depends on: `story-010-a-screen-shows-the-frame-after-its-mode.md`, `story-017-motion-on-the-interface-clock-and-motion-off.md` (`KitWorkingMark`, turned by the kit), `story-020-focus-moves-on-when-its-piece-goes.md` (`KitEmptyRow`, the model for a line that takes focus and cannot act) (all Complete)
- Depends on (other epics): `production/epics/world-structure-and-loading/story-013-app-builds-world-structure-and-loads-gate-court.md` (Complete: the launch Loading of `gate_court` and its shot script); `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md` (Complete: the owner pattern)
- May land before or after: `story-045-the-title-ground-fills-the-window-at-any-aspect.md` (needed only for a Loading sheet that sees a resize)
- Unlocks: world-structure story 013's criterion 3 re-shot with a Loading screen; period-rendering story 029's no-black-frame stills with a drawn Loading frame

## Builder notes (2026-12-14)

**Lead ruling taken (the focusable line):** the default. `src/ui/kit/kit_status_line.gd`, `KitStatusLine extends KitChoice`, kind `status_line` (added to `KitLookSchema.KINDS`; `schema.md` regenerated by `tools/data/write_schema_docs.gd`), `can_act()` false, `set_unavailable` refused (never Unavailable, so a reader never says "unavailable"). Its two look rows in `assets/data/ui/ui_look.json` copy the choice's Rest and Focused rows, so the one brass hand points at "Loading".

**Files.** New: `src/ui/kit/kit_status_line.gd`; `src/ui/screens/loading/loading_screen.gd`, `loading_screen.tscn`, `loading_owner.gd` (with `.uid`s); `assets/text/en/loading.json` (`loading.working`, "Loading"; `Text` reads the folder, so no list to add it to); `tests/integration/ui/ui_loading_screen_test.gd`; `tests/visual/loading_screen_capture.gd` and `.tscn`. Changed: `assets/data/ui/ui_look.json`, `src/ui/kit/kit_look_schema.gd`, `src/ui/kit/schema.md`, `src/app/services.gd` (`loading_owner`), `src/app/boot_stages.gd` (`_build_loading` straight after `_build_title`; `stage_10_check_keys` checks its keys), `tests/integration/app/app_boot_stage_one_test.gd` (the built order now has `LoadingOwner` after `TitleOwner`), `tests/integration/app/app_start_up_try_again_test.gd` (see below).

**Decisions made in the build.**
1. The line's words are set in the middle of the piece (`KitStatusLine.words_left_u` adds half the room the words leave), so "Loading" is centred in the sheet frame and the hand follows the words. The piece is `Rect2(180, 170, 280, 20)` against the sheet frame (20 units: one hand line).
2. The mark's `place_u` is worked out in `LoadingScreen.lay_out` from the `edge_margin` knob and the `working_mark` look row's `size_u` (today 620, 340, 12, 12, as the story gives), so a knob change moves it; the scene keeps the story's numbers as the fallback.
3. `arrival_path` is `WorkingLine`: only the line settles on arrival (formula 9), so the table top and the mark are in place on the first frame (AC-4's first-frame measure holds with motion on). Seen in the pictures: the line is 12 px higher in 01 than in 02.
4. The line letters in the `hand` voice (the choice rows it copies). AC-4 says "the reading face"; every voice is today the engine's fallback face (Open Sans SemiBold, printed), so the picture is the same either way. If the reading face is wanted, it is a change of `voice` in the two `status_line` rows.
5. `app_start_up_try_again_test` counted orphan nodes after a second Boot against the count before the first. The Loading sheet's root is kept out of the tree while Title is shown (rule 21: kept, not freed), so the count is now "before plus the kept screen roots that are out of the tree" (4 nodes). `Screens.teardown` frees them, and no leak was printed in any run.

**Tests.** `ui_loading_screen_test.gd`, 8 tests: AC-1 (owner built and defined after the title's, the def, no fault; `text_keys` and the English words; with `loading.json` gone exactly one WARNING for `loading.working`; with no kit no owner and nothing logged), AC-2 (launch path: first Loading frame the root under `Screens` and on top, OverWorld hidden; focus `working_line` and context `blocked` on all 70 Loading frames; an `Enter` press sent through the engine during Loading gave 0 events; first Exploring frame the root out of `Screens`, no hand), the line (`KitStatusLine`, takes focus, `can_act()` false, `set_unavailable` refused, `describe()` "Loading", Focused, hand at its left and shown), AC-3 with motion on and with `ui.motion` false (every Loading frame's position equals `UiFormulas.working_position` of interface time since the first, all 8 positions in the first second, world time unchanged; motion off: the line's arrival offset 0 on the first frame). Seen failing: with `_build_loading` taken out 7 of 8 fail; with the `stage_10_check_keys` line taken out the WARNING test fails ("expected 1, got 0"); with `can_act()` true the line test fails.

Filters: `ui` 359 passed, `title` 22 passed, `app` 237 passed, `flow` 218 passed; `bash tools/ci/spine_check.sh .` exit 0.

**Run-and-observe (AC-4).** `tests/visual/loading_screen_capture.tscn` under `xvfb-run -a -s "-screen 0 3840x2160x24"`, `--windowed --resolution WxH --audio-driver Dummy`, `-- --shot-dir=<evidence> [--first-only]`. Renderer `gl_compatibility`. Loading ran 70 frames at 1280x720 (3.82 s of interface time to Exploring's first frame); the mark's positions, frame by frame: `[0, 0, 1, 1, 1, 2, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 6, 6, 6, 7, 7, 7, 7, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 6, 7, 0, 2, 3, 3, 4, 4, 5, 6, 6, 7, 0, 1, 2, 2, 3, 3, 4, 5, 5]` (windowed frames are uneven in wall time; the headless test holds the one-tick-per-`working_step` rule exactly). One fault, the expected one: the title refused with its mode taken out. No `ERROR:` and no leak line.

| Picture | Top | `4d4d4d` px | Black px | Sheet frame (px) | Mark box (px) | Gap right / bottom (edge_margin px) | Mark position | Line |
|---|---|---|---|---|---|---|---|---|
| 01-loading-first-frame-1280x720 | loading | 0 | 0 | (0,0) 1280x720 | (1240,680) 24x24 | 16 / 16 (16) | 0 | "Loading", hand shown |
| 02-loading-later-1280x720 (0.277 s later) | loading | 0 | 0 | (0,0) 1280x720 | (1240,680) 24x24 | 16 / 16 (16) | 2 | "Loading", hand shown |
| 03-exploring-first-frame-1280x720 | exploring | 6 (in the place's own picture) | 0 | | root out of the tree | | | no hand |
| 01-loading-first-frame-1440x1080 | loading | 0 | 0 | (0,135) 1440x810 | (1395,900) 27x27 | 18 / 18 (18) | 0 | "Loading", hand shown |
| 01-loading-first-frame-2560x1080 | loading | 0 | 0 | (320,0) 1920x1080 | (2180,1020) 36x36 | 24 / 24 (24) | 0 | "Loading", hand shown |

Each picture was read back: the table top's oak over the whole window, "Loading" in madder with its under-stroke and the brass hand at its left in the middle, the brass working mark at the sheet frame's lower right (spoke up in 01, at a quarter turn in 02); 03 is `gate_court` with no Loading piece.

**For the art director (story's own note):** look at 01 for the hand beside "Loading". It is drawn exactly as a focused menu choice (madder, under-stroke, hand). If it reads as a menu, that is the GDD question the story names, for the game designer.


## Lead rulings (2026-12-14, after build)

1. Accepted: the two test edits outside the file list (`app_boot_stage_one_test.gd` built order, `app_start_up_try_again_test.gd` orphan count allowing the kept Loading root).
2. The hand voice stands for now (every voice is the fallback face, so the picture is the same); when the faces differ, the two `status_line` rows move to the reading face as AC-4 says.
3. Story 044 is Done. The art-director reviews picture 01: madder "Loading" on the oak ground looks low in contrast to the lead, and the hand beside it draws exactly like a focused menu choice. A follow-up story takes whatever the review asks.


## Art-director review (2026-12-14)

All five pictures were read: 01 and 02 at 1280x720, 03, 01 at 1440x1080 and 01 at 2560x1080. Checked against: the art bible's Section 4 "Interface palette", "Measured" and Section 7 "Readability" (`design/art/art-bible.md`); Interface foundation rules 6, 7, 10 and 11 and its Edge Cases (`design/gdd/interface-foundation.md`); and `design/accessibility-requirements.md` (rows "Text contrast, read lettering" and "Contrast of interface graphics", WCAG 2.1 1.4.3 and 1.4.11 used as yardsticks).

The parts that pass: the table top covers every pixel. The working mark sits `edge_margin` in at the sheet frame's lower right at all three sizes. At a quarter turn in 02 it is easy to tell apart from the spoke-up mark in 01. Brass on oak clears the 3:1 graphics floor. The world is not seen anywhere. Story 044 stays Done, and the two items below go to a follow-up story.

### Measurements

WCAG 2.1 relative luminance, worked out from the shipped data rows (`assets/data/ui/ui_grounds.json`, `assets/data/ui/ui_inks.json`). The table top in the pictures matches the `oak` row, which is `5C3E24`. No pixel sampler was run in this review. These figures are for flat tones. The anti-aliased edges of the `hand`-voice strokes, about 2 px wide at 1280x720, read lower than the figures say.

| Pair, as drawn or proposed | Foreground | Ground | Ratio | Floor | Result |
|---|---|---|---|---|---|
| "Loading", Focused (as built) | `madder` 157,31,24 | `oak` 92,62,36 | **1.22 : 1** | 4.5 : 1 (read lettering) | Fails by 3.7x |
| The under-stroke (as built) | `madder` | `oak` | 1.22 : 1 | 3 : 1 (graphic) | Fails |
| "Loading", Rest look on the same ground | `ink` 50,38,25 | `oak` | 1.52 : 1 | 4.5 : 1 | Fails. A colour swap alone does not fix it |
| Brass hand and working mark | `bright_brass` 200,164,84 (assumed tone of the brass pieces) | `oak` | 4.10 : 1 | 3 : 1 (graphic) | Passes |
| Proposed: Rest look on a vellum slip | `ink` | `vellum` 226,212,178 | 10.02 : 1 | 4.5 : 1 | Passes |
| Proposed: madder on a vellum slip (for reference) | `madder` | `vellum` | 5.41 : 1 | 4.5 : 1 | Passes |

The art bible already predicted the failing pair. "Measured" lists Madder on Oak at 1.3 : 1 for the flat palette.

### Concern 1, contrast: FAIL

At 1.22 : 1, the madder "Loading" on oak is the lowest-contrast lettering in the kit. It breaks three written rules, and taste does not enter into it:

- Interface foundation rule 7 says lettering appears only in its five pairs, and "The kit offers no other pair". Madder is allowed on vellum only. The status-line rows say `"ground": "vellum"`, but no vellum is drawn under the line. The line sits straight on the `table_top` plate, whose ground is `oak`. The data says vellum and the picture shows oak.
- The accessibility requirements set a floor of 4.5 : 1 for all read lettering, measured on vellum ("The kit offers no other pair"). 1.22 : 1 is far below it.
- Art bible Section 2, the "Menus and inventory" state, asks for "strong text contrast". Section 4 says "The main pair is dark ink on vellum, as in a book."

The cause is in the layout, not in the palette. Rule 10 says a sheet is "a thing lying on a table (a book, a map, a tray), and the table top is its ground." The Loading sheet has the table but nothing lying on it, so its line is lettered on bare wood.

**Fix (follow-up story, no GDD change):** put the line on a small slip of vellum lying on the table.

1. In `src/ui/screens/loading/loading_screen.tscn`, add a `KitPlate` named `Slip`, with `look_kind` `plate` (the existing `plate`/`rest` row, `"ground": "vellum"`), placed against the sheet frame. Make `WorkingLine` its child. The plate gets the kit's shadow and edge as every plate does.
2. Starting figures: `Slip` at `Rect2(256, 164, 128, 32)` units against the sheet frame, centred on (320, 180). `WorkingLine` shrinks from `Rect2(180, 170, 280, 20)` to `Rect2(260, 170, 120, 20)`, so it stays one hand line high and above `min_target`. "Loading" is about 48 units wide, which leaves room for the margins. The slip must also hold the longest localisation of `loading.working`. If the slip is sized to the words, cap it at the old 280-unit width.
3. Set `arrival_path` to `Slip` so the slip and its line arrive together (formula 9). The table and the mark stay in place on the first frame, as AC-4 requires.
4. Re-shoot AC-4's five pictures. Add a check that samples the darkest vellum tone under the letters, per the accessibility doc's test row "Text contrast".

Rejected: a pale ink on oak (Parchment on Oak would be 6.3 : 1). That would be a new lettering pair, which needs a rule 7 change, and the art bible moved pale-on-dark off the main pair on 2026-12-12. A cut-brass plaque (`dark_cut` on `bright_brass`, about 6.7 : 1 on the stand-in tones) also passes, but cut brass is the kit's look for names and keys, and it would put the line in the same metal as the working mark. Vellum is the right material for the one thing on this screen that is read.

### Concern 2, does the hand read as a menu: FAIL

Yes. Picture 01 shows a one-item menu: a single centred line, in madder, underlined, with the brass hand pointing at it. Rule 7 makes this the Focused look of a choice, and the bible calls the hand "the kit's one sign of focus... this is where the player's hands are." By the time Loading first shows, the player has seen this exact look on the title screen meaning "press confirm here." On Loading, confirm does nothing. The input context is Blocked, so the press gets no refusal cue either. Each launch would teach the player that the hand can point at something that does not respond. That weakens the one focus sign the whole kit relies on, and the fault is in the meaning, not the polish. To a modern eye the madder underline alone also reads as a link. Behind all of this, `KitStatusLine` copies the choice's Focused row, so it says "choice" visually even though it is not one.

**Fix (needs a GDD change, then a follow-up story):** the status line keeps focus, because rule 11, rule 15 and the Edge Cases refusal still need a focusable piece, and the screen reader still speaks "Loading". It does not draw the Focused look.

1. In `assets/data/ui/ui_look.json`, make the `status_line`/`focused` row identical to the `status_line`/`rest` row. Set `"ink": "ink"` (not `madder`), and delete `"stroke"`, `"stroke_u"`, `"hand"` and `"hand_gap_u"`. The hand is not shown. If `KitLookSchema` requires a hand on every `focused` row, the schema needs a carve-out for kind `status_line`, which is a tech-side check for the follow-up story.
2. Together with the Concern 1 fix, the line becomes ink on a vellum slip at 10.0 : 1, the kit's plainest reading pair, with nothing that offers a press. The brass mark turning at the corner is then the screen's only motion, which is what the pattern library's P7 intends.
3. The arrival cue (rule 41) and the rest of story 044's behaviour are unchanged.

**GDD change, for the game designer** (`design/gdd/interface-foundation.md`). Today rule 11 says "Focus is always drawn, on both devices, by the brass hand of rule 7", so the data fix above breaks the GDD as written. The designer must rule first. The proposed amendment:

- Rule 6's piece table: add a **Status line** row, described as "One line of words that takes focus only so that it is read and spoken; it cannot be chosen", with Takes focus "Yes (drawn as Rest)".
- Rule 7: add the exception to the Focused row, or under the table. "A piece that cannot act (a status line) has no Focused look: with focus it is drawn as at Rest, with no hand, no madder and no stroke. The hand is shown only where `confirm` can do something."
- Rule 11: change "Focus is always drawn ... by the brass hand" to "always drawn on a piece that can act".
- Edge Cases, "If a screen has no piece that takes focus at all": no change. The status line still satisfies it.

The alternative is to let a screen with no actionable piece open with no focus and announce its title. That changes the Edge Cases refusal, AC-11 and ADR-0011 Decision 6.1, and costs more for the same picture. I do not recommend it, but the choice is the game designer's.

### For the follow-up story

Order of work: the game designer's amendment to rules 6, 7 and 11 first. Then the follow-up story: the `ui_look.json` `status_line`/`focused` row set equal to Rest; the `Slip` plate in `loading_screen.tscn` with the new rects and `arrival_path`; and AC-4 re-shot with a contrast sample. Lead ruling 2, moving the two `status_line` rows to the reading face once the faces differ, still stands. With the hand gone, the reading face suits the line even better, because the line is read and not chosen.
