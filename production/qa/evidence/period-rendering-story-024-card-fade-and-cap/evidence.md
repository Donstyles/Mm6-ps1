# Story 024 evidence: card fade on an instance uniform, and the card past the cap

Story: `production/epics/period-rendering/story-024-card-fade-and-the-cap.md` (ADR-0002 Validation 19 (d) and 21 (c)).
Reviewed 2026-12-14 by technical-director.

## How the figures were taken

- Stills read with the Read tool and measured with Pillow 13.0.0 (`python3 -I`), pixel by pixel, in this folder.
- `bash tests/picture/run_picture.sh render_card_fade_and_cap` rerun at review (no `--stills`, so the stills on disk are the ones stamped 2026-12-13T19:58:29): `PICTURE PASS render_card_fade_and_cap: 44 checks, renderer gl_compatibility`, `PICTURE RUN PASSED: 1 suites`. Godot 4.7.2.stable.official, Compatibility, llvmpipe (LLVM 20.1.2), official editor binary (a debug build).
- Tolerance: 2 in 255 per channel, from the criteria.

## Criterion 1: 60 see-through and 60 added cards, fades 0 to 1, instance uniform against a material per card

| Figure | Needed | Measured | Result |
|---|---|---|---|
| h 0: largest per-channel difference, instance form against material per card (`wall_h0.0_instance` vs `wall_h0.0_material`, 640 by 360) | at most 2 in 255 | 0 in 255; 0 pixels over 2 (the two PNGs are byte-identical, same SHA-256) | pass |
| h 0.5: the same (`wall_h0.5_instance` vs `wall_h0.5_material`) | at most 2 in 255 | 0 in 255; 0 pixels over 2 (byte-identical) | pass |
| Draw calls, h 0 | one a card, 120 either way | 120 and 120 (rerun) | pass |
| Draw calls, h 0.5 | one a card, 120 either way | 120 and 120 (rerun) | pass |
| Not vacuous, h 0: fade 0 card gone (column 0 centre against background 25) | within 1.5 of 25 | 25.0 in every row | pass |
| Not vacuous, h 0: fade shows (column 0, 10, 19 red, see-through row 0) | rising | 25.0, 96.0, 161.0 | pass |
| Not vacuous, h 0: fade shows (added row 3) | rising | 25.0, 146.0, 255.0 | pass |
| Not vacuous, h 0.5: haze carried and each row's haze colour shows (column 19, rows 0, 1, 2) | distinct | (159, 146, 134), (109, 109, 121), (165, 104, 76) | pass |
| Not vacuous, h 0.5: haze changes the picture from h 0 (column 19, added row 3) | differs from h 0 | (129, 106, 82) against (255, 203, 153) at h 0 | pass |

## Criterion 2: share of 4, five see-through cards in a dark room, the fifth on the duplicated material

| Figure | Needed | Measured | Result |
|---|---|---|---|
| Whole picture, past the cap against under the cap (`room_past_cap` vs `room_under_cap`, 640 by 180, 2x nearest) | at most 2 in 255 | 0 in 255; 0 pixels over 2 (byte-identical) | pass |
| Fifth card centre, past the cap on its duplicated material | within 2 of under the cap | (60.0, 46.0, 52.0) against (60.0, 46.0, 52.0) | pass |
| Not vacuous: fifth card carries its own haze colour and fade, not the first card's or the default | differs from first card by more than 6 | first (70.0, 66.0, 66.0), distance about 25 | pass |
| Dark room: fifth card not drawn with the default baked light | red below 101.4 | 60.0 | pass |
| Cards refused a slot | 0 at share 5, 1 at share 4 | 0 and 1 (suite check passed) | pass |
| Log lines on refusal, naming the caller, a warning in a debug build | exactly 1, names `cards`, WARN | 1 line, names `cards`, WARN level check passed on the debug-build binary | pass |

## Notes

- Six stills are on disk (four wall, two room), which is every still the Test Evidence line asks for. The story's Status line says "7 stills"; the count there is wrong, the evidence is complete. The story's owner may correct the line; no figure depends on it.
- Figures hold on Compatibility under llvmpipe only. Mobile and Forward+ are checked by the suite for a drawn picture, not measured; the reference-machine check stays with the measuring epic (ADR-0013 S5), out of this story's scope.

SIGNED OFF: technical-director, 2026-12-14
