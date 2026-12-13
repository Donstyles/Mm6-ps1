# Evidence: Story 014, `to_screen()` and `env_haze` includes

> **Story**: `production/epics/period-rendering/story-014-screen-and-haze-includes.md`
> **Type**: Visual/Feel
> **Judged by**: art-director, 2026-12-13
> **Run**: `stamp.txt` (Godot 4.7.2, Compatibility, Mesa llvmpipe under xvfb; PICTURE PASS, 63 checks)

## Verdict

**SIGNED OFF.**

The five quads sink into the look test's air. The ramp has no banding the
picture adds. Both criteria are met. The story may leave In Review on this
file.

## What each still shows

### `haze_five_distances.png`

Five squares of 0.5 grey on a near-black ground. Left to right they stand at
8, 20, 38, 120 and 300 m.

- The first three are mid grey. Each is a touch paler and greener than the
  last. At these distances the air is thin, as it should be.
- The fourth, at 120 m, is clearly veiled. It reads as a pale grey-green.
- The fifth, at 300 m, is pale grey-green, close to the far haze.
  It is not the haze whole. It measures 206/209/196. The look test's far haze
  is `#D4D7C9`, about 212/215/201.
- The tint is a grey before it is a colour. The lean is slight and toward
  green. That is the Spring wood's air in the art bible (Section 4, Regions).
- The change from square to square is even. Nothing jumps.

### `to_screen_ramp.png`

Top band: a ramp from display value 0 to 0.25, spread across the width.
Bottom row: flat patches of 0.05, 0.10, 0.2, 0.3, 0.5, 0.75 and 1.0.

- The ramp is smooth to the eye. It shows the steps of 8 bits and no
  wider bands.
- About the first tenth of the ramp is black. That is Compatibility's dark
  end, as ADR-0002 Decision 2 records: 0.025 shows 0.
- The flats step cleanly from near black to white. 0.05 is a very dark grey,
  not black. 0.10 is a dark grey that can still be told from it.

## Against the criterion

| Criterion | Measured | Seen in the still | Met |
|---|---|---|---|
| 0.2 to 1.0 shows c x 255 within 1 | Within 1 | Flats step evenly | Yes |
| 0.10 shows 22, 0.05 shows 7, within 2 | Within 2 | Two dark greys, told apart, neither black | Yes |
| 0 to 0.25, no banding (65 levels) | 65 distinct levels | Smooth ramp; only 8-bit steps | Yes |
| Mobile and Forward+ compile and draw | Pass, no engine error (Completion Notes) | Not in these stills | Yes, on the record |
| Five quads match the look test's `env_haze` within 2 | Pixel-identical at all five | Even sink into pale air | Yes |
| h at 300 m is 0.93 within 0.01 | 0.929 | 300 m square pale, not the haze | Yes |
| No distance gives the haze colour whole | None does; with `haze_most` 0.5, h is 0.50 | 300 m square still has its own value | Yes |
| Still signed off as the look test's air | Same numbers, same far colour | Reads as the Spring wood's air | Yes |

**Against the art bible.**

- Section 4: haze is smooth and thickens evenly with distance. It does.
- Section 4: a haze is a grey before it is a colour. It is.
- Section 4: the Spring wood's band is `#B0B6A7` to `#D4D7C9`. The globals
  carry exactly these.
- Section 2: distance falls to the place's tone, never to black. The haze
  never takes the whole, so a far thing keeps a trace of itself.

The owner's references of 2026-12-13 show mist that fills woods and gives far
things their distance (images 07 and 08). This still is a plain card, not a
scene. Within that, it agrees: the far square sinks without vanishing.

## Notes for later haze stories

These do not block 014. They are for 015 and 022.

1. **Keep authored darks above the crush.** Under Compatibility, display
   values below about 0.03 show black. Section 2 says shade and enclosed
   distance are never black. Every shadow tone and dark surface must stay
   well above 0.03 after light and haze. The deepest shadow tone in the table,
   Enclosed ground `#283028`, is about 0.16. That is safe. Check it again on a
   real card (Validation 17).
2. **The far end is a whisper.** At 300 m a mid grey is about 6 levels from
   the haze. Iron, the darkest lit surface, would be about 12. Section 5 asks
   a far figure to read as a flat outline in the band's tone. 022 should check
   a landmark and a figure at 300 m on the game's own view, not a card.
3. **Past about 293 m, h stops growing.** Layers beyond that are told apart
   only by their own value and the tone, not by more air. An overlook needs
   three or four layers (Section 2). 022 should place them inside the reach,
   or confirm the tone span alone separates the far ones.
4. **Prove smoothness on a floor, not five cards.** Five quads cannot show a
   step between distances. 015 or 022 should draw one ground plane receding
   from 0 to 400 m and look for any stepped join (Section 4 forbids one).
5. **Room colour and the cave mouth.** `apply_haze_room` mixes the room colour
   in by h. How that meets the distance tone (Decision 7) is 015 and 022's. The
   4 m passage at a mouth must show no line from 10 m or more (Section 2).
   Judge it at a real mouth, with a still for art-director.
6. **Other regions are untested.** Only the Spring wood's figures were drawn.
   Autumn, winter and sanctuary hazes, and any night air, should each get one
   still when their places are built. The owner's references read night mist as
   deep blue; that is a region's hue, which the six globals already allow.
7. **Mobile and Forward+ were checked for errors, not for look.** The haze
   there passes through `to_screen()`'s other branch. Story 027 should keep a
   still of the five quads under each so art-director can compare them with
   this one.
