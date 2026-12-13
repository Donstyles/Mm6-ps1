# Story 022 evidence review: fight cards, order and haze

Reviewer: art-director. Story: `production/epics/period-rendering/story-022-fight-cards-order-and-haze.md`.
Judged against: the story's Acceptance Criteria, Test Evidence and Lead rulings 1 to 6; `stamp.txt` in this folder; `design/art/art-bible.md` Section 1 Principle 3 (with its Owner ruling 2026-12-14 and "What this rules out"), Section 2 "Only movers move the shadows", Section 4 "Under the 1999 machine" and its Owner ruling 2026-12-14, Section 8 Technical view "Effects".

Each PNG was opened and looked at. I had no pixel tool, so colours below are read by eye and are approximate; the exact figures are the test's, in `stamp.txt`.

## Story's visual criteria

1. Smoke, fire, smoke on one line from the eye read as the true back-to-front blend in every arrangement, and draw above water, a fall, mist and a glow that are nearer the eye.
2. An added card in haze at h 0.5 is half as bright and keeps its hue, never greyed (added: x (1 - h)).
3. A see-through card in haze has its colour sink toward the haze colour and keeps its see-through value.
4. Required stills: "the three cards in each arrangement, each kind in haze".

Lead ruling 1 applies: added cards are judged at their real colours, every channel 0.2 or more. The fire card here is (0.30, 0.25, 0.20) and the haze view's card (0.90, 0.70, 0.50); both qualify.

## Pictures

| Still | What I saw | Meets criteria? |
|---|---|---|
| `order_smoke_a_fire_smoke_b.png` | Three nested squares on grey 0.40; the nearest (3 m, smoke_b) is the outer dark blue-grey ring, the fire card the middle ring, the far light smoke_a the inner square. Each overlap is lighter where the fire adds under the near smoke; nothing reads out of order. Along the bottom edge of the outer card a strip about one source pixel tall runs about one source pixel past the card on each side, so the bottom edge is a little wider than the top. | Yes for order. Edge note below. |
| `order_smoke_a_smoke_b_fire.png` | Fire nearest: the outer ring is a warm tan (fire added over grey), the middle and inner squares warm greys that brighten toward the centre where every card stacks. The fire adds over both smokes, as added light in front should. | Yes. |
| `order_fire_smoke_a_smoke_b.png` | Fire farthest: the inner square is a cool grey, only slightly brighter than the middle ring, because both smokes lie over the fire. The same one-pixel lip shows along the bottom of the outer smoke_b card. | Yes for order. Edge note below. |
| `order_plains_smoke_a_fire_smoke_b.png` | Vertical bands of water, a fall, mist and a lilac glow nearer the eye fill the frame; the cards draw over all four. The outer and middle cards read clearly; the far smoke_a card (inner square) is hard to tell from the middle ring, because a light smoke over the light lilac lands near the colour already there. | Yes for "draws above the plain surfaces". Only two of the three cards read by eye in this still; the measured figure covers the third. |
| `order_plains_fire_smoke_b_smoke_a.png` | Same bands; three nested squares read: a pink-grey outer ring (smoke_a near), a darker middle (smoke_b), a slightly warmer inner square where the fire sits farthest. All above the plain surfaces. | Yes. |
| `added_card_clear_air.png` | A flat peach card on black, about (229, 178, 127), the stamp's clear value. Even and clean. | Yes. |
| `added_card_in_haze_h50.png` | The card is about half as bright, a warm brown about (115, 89, 63); hue kept, not greyed, as the rule asks. But at all four corners there are thin curved arcs lighter and more orange than the card's field, like the inside of a rounded rectangle. They are not in the clear-air still or either see-through still. The stamp's "over 2304 pixels" is a 48 by 48 window; the card is about 60 source pixels across at 2x, so a band about 6 source pixels wide round the edge, the corners included, was not measured. The arcs sit in that band. | No, until the arcs are explained and measured. |
| `see_through_card_clear_air.png` | A see-through brown card on black, about (140, 96, 60), even. | Yes. |
| `see_through_card_in_haze_h50.png` | The same card with its colour drawn toward the pale blue-grey haze: a taupe about (138, 124, 112). Still see-through over the black (not lifted toward full haze), no rim, no corner marks. | Yes. |

`stamp.txt`: Godot 4.7.2 official, gl_compatibility on llvmpipe, written 2026-12-13T19:29:36; figures match the Completion Notes.

## Against the art bible

- Section 1, Principle 3 ("smooth haze"; one machine for the whole frame): the see-through card takes haze smoothly. The added card's corner arcs are a visible mark in haze that no other surface shows; on a real fire card's soft edge they might hide, but the cause is unknown and the test window excludes them.
- Section 8, Effects: a real effect card has a soft blended edge. These are flat hard-edged test cards, which is right for measuring order and haze; card edges and textures are not judged here. The one-pixel bottom lip on the nearest card is likely a rasterisation edge of the turned quad; under a soft edge it will not read. Not a blocker; worth a glance when Combat presentation makes its first real card.
- Section 4: added light is scaled toward black, not mixed toward the haze colour (Lead ruling 2); the colour is in the air, not on the fire. Consistent.

## Coverage

The Test Evidence asks for "the three cards in each arrangement". The test measures six depth orders; five stills show four distinct orders (three alone, two with plains, one of those orders repeated as a plain view). No still shows smoke_b, smoke_a, fire (the run's worst case, 2.0 in 255), smoke_b, fire, smoke_a, or fire, smoke_b, smoke_a alone.

NOT SIGNED OFF: the hazed added card shows unexplained lighter arcs at its four corners, outside the 48 by 48 window the test measured, and three of the six depth orders have no still; fix: measure `added_card_in_haze_h50` over every pixel of the card (corners and edge band included) against clear x (1 - h), write the worst figure and its pixel into `stamp.txt`, and if any pixel is more than 2 in 255 off, fix `spatial_fx_card_add.gdshader` and retake `added_card_clear_air.png` and `added_card_in_haze_h50.png`; then add the stills `order_smoke_b_smoke_a_fire.png`, `order_smoke_b_fire_smoke_a.png` and `order_fire_smoke_b_smoke_a.png` with the same `--stills` run, keeping the existing stills.

## Round 2 (2026-12-14)

Judged against: the story's "Rework after the art-director's refusal (2026-12-13)", `stamp.txt` (written 2026-12-13T19:38:11), the same art bible sections as round 1, and all eleven PNGs in this folder, each opened again with the Read tool. This round I had no shell, so I could not run Python on the PNGs. The pixel figures below are the builder's; what I report seeing is by eye.

### Pictures

| Still | What I saw | Meets criteria? |
|---|---|---|
| `order_smoke_b_smoke_a_fire.png` (new, the run's worst at 2.0) | Fire nearest: outer ring warm tan, middle ring light peach where smoke_a lies under the fire, inner square a touch greyer where the dark smoke_b is farthest. Reads back to front. | Yes. |
| `order_smoke_b_fire_smoke_a.png` (new) | Light smoke_a nearest: outer ring pale grey-pink, middle ring warmer where the fire lies under it, inner square greyer for smoke_b farthest. | Yes. |
| `order_fire_smoke_b_smoke_a.png` (new) | smoke_a nearest as the outer ring, the darker smoke_b the middle ring, the inner square slightly warmer where the fire is farthest under both smokes. | Yes. |
| The five kept order stills | Same reading as round 1. The one-pixel lip along the bottom of the nearest card is still there, and faint at the bottom corners of the new stills. | Yes. The lip stays a round 1 note, not a blocker. |
| `added_card_clear_air.png` | Flat peach, even, no marks. | Yes. |
| `added_card_in_haze_h50.png` (retaken) | Half as bright, warm brown, hue kept. The four corner arcs are still plainly there: thin curved lines, lighter and more orange than the field, inset at each corner, as in round 1. | No. |
| `see_through_card_clear_air.png`, `see_through_card_in_haze_h50.png` | As round 1: even, no marks. | Yes. |

Coverage: all six depth orders alone now have stills, plus two with the plains. The round 1 coverage finding is closed.

### The arcs

I accept the whole-card check. It reads red, green and blue over all 3600 pixels the card covers, worst 0.5 in 255, and the deliberate corner break (20.5 in 255 at (34, 34)) shows it can see a corner fault in those channels. That closes the measuring half of round 1's fix.

I do not accept the optical explanation, because the other stills rule it out. Three other stills in this folder put one flat colour beside black at the same size and scale (`added_card_clear_air.png` and both see-through stills), and none shows an arc. An effect of a flat field beside black would show in them too, above all in `see_through_card_in_haze_h50.png`, which is about as bright. The arcs show only in the one still where the added card's haze is worked out per pixel. They sit at the corners, the pixels farthest from the card's centre, where `length(VERTEX)` is largest. So the arcs are in the file as the Read tool shows it to me.

Both observations can hold if the arcs are in a channel the check does not read. The check reads channels 0 to 2 only. `_grab` converts to RGBA8, and `_save` writes that RGBA8 image as it is. The Rework's "exactly two colours" does not say whether alpha was counted. A `blend_add` pass also writes the framebuffer's alpha. If the corners' alpha differs from the field's, any viewer that composites the PNG over a light ground shows lighter arcs in exactly those places, while red, green and blue stay at two values. I have not verified this. It is the one cause I can find that fits both the builder's figures and the picture.

Art bible Section 1, Principle 3 (smooth haze): I cannot sign a hazed added card with a mark nobody has accounted for. If alpha is the cause and the game's screen is opaque, the player would never see it. But the evidence has to show what the screen shows, and the story has to say so.

NOT SIGNED OFF: the corner arcs are still visible in `added_card_in_haze_h50.png` and in no other still, and a check of red, green and blue plus a colour count that does not mention alpha cannot rule out alpha as their cause; fix: count the distinct RGBA values (all four channels) and the alpha minimum and maximum over every pixel of the retaken `added_card_clear_air.png` and `added_card_in_haze_h50.png` and write them into `stamp.txt`; if alpha is not 255 everywhere, save the haze stills as opaque RGB (`Image.FORMAT_RGB8` in `_save`), retake both added-card stills, and say in the story whether the game's own screen ever reads that alpha; if alpha is 255 everywhere, write into `stamp.txt` the RGBA of every pixel in the 10 by 10 block at the hazed still's top-left card corner, (68, 68) to (77, 77) at 2x, so the arcs can be found.

## Round 3 (2026-12-14)

My round 2 fix asked for the alpha range and the distinct RGBA count over every pixel. The coordinator measured them with python3 -I and Pillow and sent me these figures. I still had no shell, so I did not measure them myself:

- `added_card_in_haze_h50.png`: RGBA, 256 by 256. Alpha is 255 on every pixel (min 255, max 255). There are exactly 2 distinct RGBA values: (0, 0, 0, 255) on 51136 pixels and (115, 89, 63, 255) on 14400 pixels. The non-black pixels completely fill the box from (68, 68) to (187, 187), 120 by 120 = 14400, so the card is a solid square with sharp corners.
- `added_card_clear_air.png`: the same, with 2 values, alpha 255, and (229, 178, 127) on 14400 pixels.

These figures rule out alpha, and they rule out any arc in the file. A box that is completely filled with one colour has no corner pixel that differs, so the 10 by 10 corner dump from my round 2 fix would add nothing. They also agree with the builder's own count and with the whole-card check (worst 0.5 in 255), which was measured separately. So the arcs I saw in rounds 1 and 2 came from how the image was shown to me, not from what the renderer wrote. I cannot say why only this still showed them. That is a limit of my viewing, not a fault in the card. My round 2 argument that "the other stills rule it out" was wrong, and I withdraw it.

On that basis the hazed added card meets criterion 2: it is half as bright, keeps its hue, is never greyed, and is flat to its corners. Section 1, Principle 3 (smooth haze) is met. All six depth orders have stills, and every round 1 and round 2 finding is closed. One note carries over and does not block sign-off: the one-pixel lip along the bottom edge of the nearest order card, for Combat presentation's first real card. The alpha figures are in this file, not in `stamp.txt`. That is enough for this sign-off.

SIGNED OFF: art-director, 2026-12-14
