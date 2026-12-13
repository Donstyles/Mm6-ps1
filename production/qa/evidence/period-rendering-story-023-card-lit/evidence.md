# Story 023 evidence review: the see-through card lit by the torch

Reviewer: art-director. Story: `production/epics/period-rendering/story-023-see-through-card-lit-by-the-torch.md`.
Judged against: the story's Acceptance Criteria, Test Evidence and Lead rulings 1 to 6 (rulings 4, 5 and 6 bear on this story); `stamp.txt` in this folder; `design/art/art-bible.md` Section 1 Principle 3 (with its Owner ruling 2026-12-14), Section 2 "Only movers move the shadows" (the owner's 2026-12-12 ruling on torch and spell light), Section 8 Technical view "Effects".

Each PNG was opened and looked at. I had no pixel tool, so values below are read by eye and are approximate; the exact figures are the test's, in `stamp.txt`.

## Story's visual criteria

1. In a covered part, the lit card shows about 48 in 255 with the torch off and about 101 with it on, and is never brighter than 48 off: it brightens under the torch and does not glow without it.
2. The rejected paths look wrong as the ADR says: an unshaded card with the place's light stays at 48 under the torch; one at its authored colour glows in the dark.
3. In sun with no torch, the lit card matches the unshaded card with the same light handed in.
4. Required stills: torch off, torch on, in sun.

Lead ruling 4 applies: the calibrated scene (flat grey card, white torch at the eye) stands, since it reproduces the ADR's 48 and 101. Lead ruling 5 applies: a card lit less from behind or far to the side is accepted, so a torch at the eye is the right test.

## Pictures

| Still | What I saw | Meets criteria? |
|---|---|---|
| `dark_part_lit_card_torch_off.png` | A flat dark grey card on black, about 48. It sits in the place's dim light and does not glow. | Yes. |
| `dark_part_lit_card_torch_on.png` | The same card, clearly brighter, a mid grey about 100. Very faint broad rings centred on the card show the torch's falloff from the eye stepping one level at a time in 8-bit; smooth to the eye, no dither, no hard edge. | Yes. |
| `dark_part_unshaded_card_torch_on.png` | Indistinguishable from the torch-off still, about 48: the unshaded card ignores the torch, the failure the lit path avoids. | Yes, as the contrast case. |
| `dark_part_unshaded_card_authored_colour.png` | A flat grey about 127, far brighter than the place's light allows: the card glowing in the dark, the other failure. | Yes, as the contrast case. |
| `in_sun_lit_card.png` | A flat grey about 115 on black, even across the card. | Yes (the stamp records 0 pixels differing from the unshaded card). |
| `in_sun_lit_card_in_caster_shadow.png` | Looks identical to the open-sun still, about 115. No caster is in frame; the card takes no sun shadow, as an `s` 0, no-patch card should. | Yes (0 pixels differ from the unshaded card). |

`stamp.txt`: Godot 4.7.2 official, gl_compatibility on llvmpipe, written 2026-12-13T19:29:37. Torch off 48.0, on 100.0, unshaded 48.0 off and on, authored 127.0, in sun 115.0 both with 0 pixels differing. All within the criterion.

## Against the art bible

- Section 2, the owner's 2026-12-12 ruling: a torch adds to a place's light while it lasts and leaves it as it was when it goes out; it never regrades it. The off and on pair shows exactly that: the dim card rises under the torch and returns to the place's level without it.
- Section 1, Principle 3 (soft light owned by the place; one machine for the frame): the lit card reads the same in sun as the plain unshaded path, so smoke and dust will not stand apart from the world around them. The torch-on falloff is smooth, with no dither or banded edge drawn for effect.
- Section 8, Effects: real cards get a soft blended edge; these are flat test cards, right for measuring light, and card edges are not judged here.

## Notes, not blocking

- The stamp gives the torch energy as 0.7; the Completion Notes give 0.68. Probably rounding in the stamp; the figures are the same either way. Worth making them agree when the story is next touched.
- A smoke card under a creature's sun shadow stays as bright as in the open (the caster-shadow still). This follows the ADR's `s` 0 card and Section 2's rule that only movers move shadows on the world; whether a smoke cloud should darken where a creature shades it is a Combat presentation look question, not this story's.

SIGNED OFF: art-director, 2026-12-14
