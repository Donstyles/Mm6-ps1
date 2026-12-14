# Story 046: The Loading line reads on a vellum slip and shows no hand

> **Epic**: Interface foundation and the kit
> **Status**: Ready
> **Layer**: Foundation (system 29's rules; `src/ui/kit/`, `src/ui/screens/loading/`)
> **Type**: UI
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (set by /dev-story)

## Context

Story 044 built the Loading sheet. The art-director's review of it (section "Art-director review (2026-12-14)" in `story-044-the-loading-screen.md`) failed two things:

1. Contrast: madder "Loading" on the oak table measures 1.22:1 (text floor 4.5:1); its under-stroke 1.22:1 (graphics floor 3:1). The `status_line` rows say `"ground": "vellum"`, but no vellum is drawn: the line sits on bare oak.
2. Read: with the brass hand, madder and under-stroke, the line draws exactly like a focused menu choice, yet `confirm` does nothing.

The GDD was amended on 2026-12-14 (`design/gdd/interface-foundation.md`): rule 6 adds the Status line piece; rule 7 says a piece that cannot act has no Focused or Pressed look and is drawn as Rest; rule 11 draws the hand only on a piece that can act; rules 41 and 44 make `confirm` or a click on a status line silent; read lettering sits on vellum, so a status line on a bare table sits on a vellum slip. New AC-71 and AC-72.

**GDD**: `design/gdd/interface-foundation.md` (rules 6, 7, 10, 11, 41, 44; AC-08, AC-11, AC-71, AC-72)
**ADR**: ADR-0011

## Acceptance Criteria

- [ ] AC-1 (AC-71): in `assets/data/ui/ui_look.json`, the `status_line` Focused row equals its Rest row: ink `ink`, no `stroke`, `stroke_u`, `hand` or `hand_gap_u`. With focus on the line, its drawn box is the same as at Rest (no hand, no madder, no stroke). If `KitLookSchema` requires a hand on every focused row, it gains a named exception for `status_line` only, with a test that the exception does not reach `choice`.
- [ ] AC-2 (AC-72): a test sheet whose only focusable piece is a status line is not refused and opens with focus on it. `confirm` or a click on the line gives no Pressed look, no outcome and no cue over that frame and the next.
- [ ] AC-3: the Loading sheet's `WorkingLine` sits on a `KitPlate` named `Slip` (look kind `plate`, ground vellum) in `loading_screen.tscn`. Starting sizes from the review: `Slip` at `Rect2(256,164,128,32)`, `WorkingLine` at `Rect2(260,170,120,20)`, the slip fitting the longest translation and capped at 280 units wide. `arrival_path` is `Slip`.
- [ ] AC-4: the five story-044 pictures are retaken into `production/qa/evidence/interface-kit-story-046-loading-slip/` and read back. Each Loading picture prints the line's contrast sampled from pixels: ink on vellum at least 4.5:1, the brass mark on oak at least 3:1. No `4d4d4d` pixel; no hand beside "Loading".

## Out of scope

- Moving the line to the reading face (story 044 ruling 2) waits until the faces differ.

## Test Evidence

- `tests/integration/ui/` (AC-1, AC-2, AC-3); pictures for AC-4.
