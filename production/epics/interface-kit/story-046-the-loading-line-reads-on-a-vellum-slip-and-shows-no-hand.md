# Story 046: The Loading line reads on a vellum slip and shows no hand

> **Epic**: Interface foundation and the kit
> **Status**: Done
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`, `src/ui/screens/loading/`)
> **Type**: UI
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14

## Context

Story 044 built the Loading sheet. The art-director's review of it (section "Art-director review (2026-12-14)" in `story-044-the-loading-screen.md`) failed two things:

1. Contrast: madder "Loading" on the oak table measures 1.22:1 (text floor 4.5:1); its under-stroke 1.22:1 (graphics floor 3:1). The `status_line` rows say `"ground": "vellum"`, but no vellum is drawn: the line sits on bare oak.
2. Read: with the brass hand, madder and under-stroke, the line draws exactly like a focused menu choice, yet `confirm` does nothing.

The GDD was amended on 2026-12-14 (`design/gdd/interface-foundation.md`): rule 6 adds the Status line piece; rule 7 says a piece that cannot act has no Focused or Pressed look and is drawn as Rest; rule 11 draws the hand only on a piece that can act; rules 41 and 44 make `confirm` or a click on a status line silent; read lettering sits on vellum, so a status line on a bare table sits on a vellum slip. New AC-71 and AC-72.

**GDD**: `design/gdd/interface-foundation.md` (rules 6, 7, 10, 11, 41, 44; AC-08, AC-11, AC-71, AC-72)
**ADR**: ADR-0011

## Acceptance Criteria

- [x] AC-1 (AC-71): in `assets/data/ui/ui_look.json`, the `status_line` Focused row equals its Rest row: ink `ink`, no `stroke`, `stroke_u`, `hand` or `hand_gap_u`. With focus on the line, its drawn box is the same as at Rest (no hand, no madder, no stroke). If `KitLookSchema` requires a hand on every focused row, it gains a named exception for `status_line` only, with a test that the exception does not reach `choice`.
- [x] AC-2 (AC-72): a test sheet whose only focusable piece is a status line is not refused and opens with focus on it. `confirm` or a click on the line gives no Pressed look, no outcome and no cue over that frame and the next.
- [x] AC-3: the Loading sheet's `WorkingLine` sits on a `KitPlate` named `Slip` (look kind `plate`, ground vellum) in `loading_screen.tscn`. Starting sizes from the review: `Slip` at `Rect2(256,164,128,32)`, `WorkingLine` at `Rect2(260,170,120,20)`, the slip fitting the longest translation and capped at 280 units wide. `arrival_path` is `Slip`.
- [x] AC-4: the five story-044 pictures are retaken into `production/qa/evidence/interface-kit-story-046-loading-slip/` and read back. Each Loading picture prints the line's contrast sampled from pixels: ink on vellum at least 4.5:1, the brass mark on oak at least 3:1. No `4d4d4d` pixel; no hand beside "Loading".

## Out of scope

- Moving the line to the reading face (story 044 ruling 2) waits until the faces differ.

## Test Evidence

- `tests/integration/ui/` (AC-1, AC-2, AC-3); pictures for AC-4.

## Builder notes (2026-12-14)

**Files.** Changed: `assets/data/ui/ui_look.json` (the `status_line`/`focused` row now equals its Rest row: ink `ink`, no `stroke`, `stroke_u`, `hand` or `hand_gap_u`); `src/ui/kit/kit_look_schema.gd`; `src/ui/kit/kit_status_line.gd`; `src/ui/screens/loading/loading_screen.gd`, `loading_screen.tscn`; `tests/integration/ui/ui_loading_screen_test.gd`; `tests/unit/ui/ui_look_data_test.gd`; `tests/visual/loading_screen_capture.gd`. New: `tests/integration/ui/ui_status_line_test.gd` (with `.uid`); five PNGs in `production/qa/evidence/interface-kit-story-046-loading-slip/`. No `src/app/` change. No new `class_name`. `schema.md` was regenerated and came out unchanged (no field changed, only a row check).

**Decisions made in the build.**
1. The schema exception (AC-1). `KitLookSchema` did not require a hand on a focused row, but it did refuse `ink` at `focused` (`STATE_INKS`: madder or dark cut only), which is the same wall. It gains `DRAWN_AS_REST = [&"status_line"]`, the one named exception: a kind in it letters its focused row in the inks of Rest (`state_inks(state, kind)`; `pair_allowed` takes an optional `kind`). Any row of such a kind with a stroke or a hand is refused (`status_line.<state>.stroke` / `.hand`). The exception is tested not to reach `choice`.
2. `KitStatusLine.drawn_look()` always returns Rest, so the line draws as Rest even if a later data edit gave its focused row other signs; `look()` still says Focused, so `describe()` and a screen reader know where focus is. The data and the code both say Rest; the shipped-row test holds the data to it.
3. The slip fits the words (AC-3). `LoadingScreen.lay_out` lays out at the scene's rects (`Slip` `Rect2(256,164,128,32)`, `WorkingLine` `Rect2(260,170,120,20)`, both against the sheet frame), measures the line's full words, and if they need more room widens the slip about its middle (x 320), the line keeping its 4-unit inset each side, never past `slip_cap_w_u` (exported, 280). It then lays out once more. Words longer than the cap end in an ellipsis (rule 37). The fit follows whichever language is shown, not a list of every translation: only English ships, and a language change lays the sheet out again.
4. The slip is a `KitPlate`, look kind `plate`, drawn as the `plate`/`rest` row's flat vellum tone. No plate material ships yet, so it has no shadow or edge (the review's "the kit's shadow and edge as every plate does" comes with the plate material).
5. `arrival_path` is `Slip`: in picture 01 the slip and its line sit 12 px (6 units, `settle_dist`) above their place in 02; the table and the mark are in place on the first frame.

**Tests.** `ui_loading_screen_test.gd` 13 (8 from story 044, one edited: the line now has no hand and the hand is hidden; the motion-off arrival check reads the slip's offset): the shipped `status_line` focused row equals its Rest row (AC-1); with focus the line is drawn as Rest, ink colour, no stroke, no hand rect, hand hidden, same words box as at Rest (AC-1); the `Slip` plate, vellum, the line its child, the two rects, `arrival_path` `Slip` (AC-3); a translation about four times English grows the slip about x 320 under the cap, words whole; a very long one caps the slip at `Rect2(180,164,280,32)` with an ellipsis. `ui_status_line_test.gd` 3 (AC-2): a test sheet whose only focusable piece is a status line on a slip is defined with no fault and opens with focus on it, drawn as Rest with no hand; `confirm`, and a left click released over the line, give over that frame and the next: drawn Rest, look Focused (no Pressed), no hand, no stroke, no act reaching the screen, no cue of any kind, the mode unchanged. `ui_look_data_test.gd` 2 more: the status line's focused row in ink is taken while a choice's is refused, and `DRAWN_AS_REST` is exactly `[status_line]`; a status-line row with a hand or a stroke is refused.

Seen failing: `can_act()` true, the confirm and click tests fail; `drawn_look` override taken out, all three AC-2 tests fail; `takes_focus()` false, "not refused" fails; the old madder/hand focused row put back, the shipped-row test fails; `DRAWN_AS_REST` empty, both schema tests fail; the fit skipped, the two fit tests fail; `arrival_path` back to `WorkingLine`, the slip test fails.

Filters: `ui` 369 passed, `title` 22 passed, `app` 237 passed; `bash tools/ci/spine_check.sh .` exit 0.

**Run-and-observe (AC-4).** `tests/visual/loading_screen_capture.tscn` as in story 044, now also printing a `CONTRAST` line per Loading picture sampled from the picture's own pixels: the slip found as the box of every `vellum` pixel, the ground under the letters (the slip's commonest tone), the darkest letter pixel, the WCAG 2.1 ratio; the madder pixels on the slip; the brass pixels in the slip's band across the window (a hand would show there); the mark's commonest non-oak tone against the oak in a 4 px ring outside its box. Renderer `gl_compatibility`; Loading ran 70 frames at 1280x720; one fault, the expected title refusal; no `ERROR:`.

| Picture | `4d4d4d` px | Black px | Slip (px) | Ground under letters | Darkest letter | Line ratio (floor 4.5) | Madder px | Brass px in line band | Mark brass / oak beside | Mark ratio (floor 3) | Hand |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-loading-first-frame-1280x720 | 0 | 0 | (512,316) 256x64 | e2d4b2 | 322619 | 10.02 | 0 | 0 | c8a454 / 5c3e24 | 4.10 | hidden |
| 02-loading-later-1280x720 (0.276 s later, mark 2) | 0 | 0 | (512,328) 256x64 | e2d4b2 | 322619 | 10.02 | 0 | 0 | c8a454 / 5c3e24 | 4.10 | hidden |
| 03-exploring-first-frame-1280x720 | 6 (in the place's own picture) | 0 | | | | | | | | | no Loading piece |
| 01-loading-first-frame-1440x1080 | 0 | 0 | (576,490) 288x72 | e2d4b2 | 322619 | 10.02 | 0 | 0 | c8a454 / 5c3e24 | 4.10 | hidden |
| 01-loading-first-frame-2560x1080 | 0 | 0 | (1088,474) 384x96 | e2d4b2 | 322619 | 10.02 | 0 | 0 | c8a454 / 5c3e24 | 4.10 | hidden |

The mark sits `edge_margin` in at every size (16/16 px, 18/18, 24/24), as in story 044. Each picture was read back: oak over the whole window, a pale vellum slip in the middle with "Loading" in dark ink, no hand, no underline, no madder; the brass mark spoke-up in 01 and at a quarter turn in 02; 03 is `gate_court` with no Loading piece. The flat stand-in tones give exactly the review's worked figures (10.02 and 4.10).

**Lead rulings needed:** none. Story 044's ruling 2 (the two `status_line` rows move to the reading face when the faces differ) still stands.
