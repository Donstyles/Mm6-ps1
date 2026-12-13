# Story 036 evidence: the compression steps against the picture

Story: `production/epics/period-rendering/story-036-compression-steps-pass-the-picture-test.md`
Reviewer: art-director, 2026-12-14
Inputs: the twelve stills in this folder (each pair lossless left, compressed right, with a 3x unsmoothed crop of the frame's middle), `figures.txt`, the story's measured table, build notes and Lead rulings (2026-12-14), and the art bible, Section 6 ("Texture philosophy" and "Owner ruling 2026-12-14: fidelity (surfaces, foliage and props)") and Section 8 ("Texture memory at the new sizes", "Texture import", "The internal picture").
All figures are llvmpipe. No figure here was re-measured: I had no shell, so the numbers are `figures.txt` and the story's table, and the per-surface estimates below are arithmetic on them.

## What the look asks of a compressed texture

- Every world texture is read smoothed with mipmaps; up close a surface goes soft and never shows squares (Section 6). Block compression must not put its own 4 by 4 squares into a surface, which smoothing does not hide (Section 8, Texture import).
- A tile keeps the grit of its photograph and is quiet at shape scale (Section 6). Compression must not flatten the grit or add a pattern.
- Foliage cards have an outline of leaf tips and gaps (Section 6). Compression must not move that outline in a way the eye reads as a change of shape.
- Colour is a consequence, never a code (Section 4): a small even tone shift is acceptable where nothing sits beside it to compare, and the slow tone patches carried at the vertices already move a surface by more than 2 in 255.

## The control

`planted_wall_*`: every 4 by 4 block flattened, near wall at 1 m. It looks plainly wrong, as it must: at the full frame the irregular flagstones read as a grid of squared cobbles, and in the 3x crop each block is a flat square with hard steps between. Mean 6.18 in 255, 14.8 percent of pixels off by more than 12. The near read and the gate can both see a block edge. This is what every other pair is judged against.

## Step by step

| Step | Pair | What I see | Verdict |
|---|---|---|---|
| 1 BPTC far mass | `step1_far_*` | No difference I can find at full frame or in the 3x crop. Same grain, same tone. | Acceptable |
| 2 BPTC ground, wall at 1 m | `step2_wall_*` | The nearest read in the set (about 2.8 pixels a texel, a block about 11 pixels). No square, no seam, no flattened grit; the joint moss and the stone speckle survive. Worst pixel 12, none over 12. | Acceptable |
| 2 BPTC ground, floor | `step2_floor_*` | Identical at full frame; the crop across the mip blend is the same. | Acceptable |
| 3 BPTC foliage atlas, near card | `step3_card_*` | Leaf shapes, the lighter and darker halves and the warm turned leaves all hold. In the 3x crop I cannot find the 115 flipped edge pixels by eye. | Acceptable |
| 4 DXT1 far mass | `step4_far_*` | No block pattern at full frame or in the crop. Side by side the compressed face is a hair darker and a hair more olive. Alone, it is not distinguishable. | Acceptable |

### Step 4 in detail (the closest call)

- Texture mean moved R -1.582, G -0.656, B -1.993 in 255 against a limit of 2.55: 78 percent, passing. The shift is darker overall and, because G falls least, slightly greener. On a mid grey brown stone that is under the step a viewer notices even side by side, and in the game no lossless twin stands beside it: step 4 takes every far-mass tile at once, and import settings are per file.
- The ADR puts a far mass more than 100 m from any path and under at least 30 percent haze. Haze pulls both pictures toward the same haze hue, so the shift the player can see is at most about 70 percent of the no-haze still. The vertex tone patches (Section 6, at least one every 8 to 12 m of open ground; the same intent on a face) move tone by more than this.
- DXT1's own risk, 4 by 4 squares and 5:6:5 banding, does not show: at 100 m a block is under a pixel, and the block-edge contrast at the top level rose only from 1.001 to 1.088.
- The look is acceptable. See finding 1 for why the frame figure (1.023 in 255) understates the face.

### Step 3's cut-out edge in detail

- 35,104 pixels covered lossless, 35,119 compressed (100.043 percent); 115 flipped in a lossless edge band of 7,833 (1.5 percent of the band); the band differs by a mean of 1.674 in 255.
- The flips are single pixels on an edge that is already a one-pixel stair at this read, and they go both ways (net 15 gained). A one-pixel jog on a leaf tip is the same size as the step the edge takes from one frame to the next as the card turns to the eye, so it does not read as a change of outline. No leaf loses a tip, no gap closes, no leaf grows a square corner.
- The outline holds. Acceptable at this read; see finding 2 on whether this is the nearest read.

## Findings

1. **The view figures are spread over empty frame.** The frames are the 960 by 540 internal picture, and the black around the surface is identical in both pictures, so it counts as zero difference. By the stills' geometry the far face covers about 213,750 of 518,400 pixels (41 percent), the near card 35,104 (6.8 percent), the floor about two thirds and the wall all of it. Over the surface alone the figures would be about:
   - step 1 far face: mean about 0.69 in 255;
   - step 4 far face: mean about 2.5 in 255, over the picture test's 2.0 at the no-haze view of Lead ruling 6, and about 1.7 at the ADR's 30 percent haze minimum;
   - step 3 near card: mean about 1.5 in 255, and about 261 pixels off by more than 12, which is about 0.74 percent of the card against the test's 0.1 percent.

   The wall (criterion 2's sharpest read) is not diluted, and the deliberate break still fails the card view at 2.04 percent, so the gate as built does catch a gross block failure. It does not change my verdict on these stills: I judged the surfaces by eye, not by the frame figure. But on real textures the frame-wide gate is 2.4 times looser on a far face and about 15 times looser on a card than the picture test's thresholds mean, and the step-4 margin reported as "the closest call" is really over the line at no haze. Routed to the lead: before a real texture relies on the automated gate, story 074 (or a follow-up to this suite) should gate each view over the pixels the surface covers, and the lead should rule whether the far-mass view is judged with no haze or at the ADR's 30 percent. Not a condition of this sign-off, because criterion 4 keeps the art director's eye on every real texture's stills.
2. **The card view is not the nearest read a card meets.** Story 028's near card shows the atlas at roughly one texel a pixel; the wall is at about 2.8 pixels a texel. A shrub or ground clump beside a path can come within a metre of the camera. The one block-structure figure that moved is on this texture: the leafcard's block-edge contrast rose from 0.974 to 1.241 at the top level (the paving's rose from 1.001 to 1.019). That may be colour under alpha 0, which nobody sees, or it may be real. At the read shown there is no square in the leaves. For story 074: the first real foliage atlas that takes step 3 is shown at the nearest read a card meets in play (a card about 1 m ahead, filling the frame), with the block-edge contrast measured over covered texels only.
3. **The stand-ins are stand-ins.** The far-mass stand-in is the 4 m paving tile, not an 8 to 16 m cliff or mountainside photograph, so its repeat at 100 m is two to four times denser than a real far mass and shows as a grid in both pictures; that grid is the tile, not compression. A real far-mass photograph carries more chroma (mountainside greens), where DXT1's 5:6:5 endpoints lose most. The per-texture mean gate refuses such a tile by name, and criterion 4 brings its stills back to the art director. I sign the first real texture of each step from fresh stills, at the views above.
4. **The art bible is behind ADR-0020.** Section 8 still says "the art standard stays lossless until they do" and "Textures this small stay lossless". ADR-0020 Decision 10 has now ruled. I will amend Section 8 to cite the four steps and the never-compressed list; that is my own document and does not hold up this story.

## Decision

Every step's compressed picture is acceptable for the game's look. No block edge shows at any read in the set; no grit is flattened; the foliage outline holds; step 4's tone shift is below what a player sees on a hazed far mass with no lossless twin beside it. The control looks wrong, so the read could have shown a failure. Findings 1 and 2 are routed to the lead and story 074 and do not hold this story.

SIGNED OFF: art-director, 2026-12-14

## Re-take for story 036b (builder, 2026-12-13; not part of the sign-off above)

The stills in this folder were re-taken by `tests/picture/render_compression_steps_picture.gd` for story 036b (`production/epics/period-rendering/story-036b-compression-views-judge-the-surface-only.md`), which judges every view over the surface's own pixels (the frame's alpha, drawn over a transparent background), far masses at 30 percent haze, and a leaf card 1 m ahead filling the frame. The signed stills above are in git. New pairs: `step1_far_haze30_*`, `step4_far_haze30_*`, `step3_card_1m_*`. `figures.txt` is the new run's.

Masked figures (mean in 255; share of covered pixels off by more than 12): step 1 far 30% haze 0.4547, 0.0000% (no haze 0.6907); step 2 wall 0.7640, 0.0000%; floor 0.6687, 0.0000%; step 3 card 2.2 m 1.4628, **0.7421%** (FAIL); step 3 card 1 m 1.3685, **0.5728%** (FAIL); step 4 far 30% haze 1.6347, 0.0000% (no haze 2.4812, printed); planted control 6.1773, 14.7897% (fails, as it must). Pillow gives the same figures from the stills.

Lead ruling 1 of 2026-12-14 (after the 036b build): step 3 is REFUSED for cut-out foliage atlases on these figures; the atlas stays lossless at every step (`CompressionSteps.STEP_3_CUTOUT_REFUSAL`). The suite now gates that refusal and prints the two card views without gating them; it passes 42 checks. The `step3_card_*` and `step3_card_1m_*` pairs show why the step is refused, not a step that will be taken. The art director's review of these stills is owed.

## Art director review of 036b (2026-12-14)

Reviewer: art-director. Inputs: story 036b (whole), the re-taken stills in this folder (nine pairs, each with its 3x crop, all looked at), `figures.txt`, the 036b build notes and Lead rulings 1 to 4, ADR-0020's compression steps (the "Compression is the lever" and "Never compressed" lines), and the art bible, Section 6 ("Owner ruling 2026-12-14: fidelity (surfaces, foliage and props)") and Section 8 ("Texture memory at the new sizes", "Texture import"). All figures are llvmpipe. I re-measured nothing; the figures are `figures.txt`.

### The fix answers my earlier findings

- Finding 1 (whole-frame dilution): every gated figure is now over the surface's covered pixels, and the count is printed. The masked figures match what I estimated from the stills' geometry (far face 0.69 and 2.48 against my 0.69 and about 2.5; card 0.74 percent against my 0.74). Step 4 at 30 percent haze is 1.63, beside my estimate of about 1.7.
- Finding 2 (the card was not the nearest read): the 1 m card filling the frame was added, and the block-edge contrast now leaves out texels the cut-out never draws. The rise stays (1.005 to 1.239 over drawn texels), so it was not colour under alpha 0; it is real.
- The control still looks plainly wrong (`planted_wall_*`: squared cobbles at full frame, flat squares with hard steps in the crop) and still fails at 6.18 and 14.8 percent, so the stills could show a failure.

### Step by step, at play distance

| Step | Pair | What I see | Verdict |
|---|---|---|---|
| 1 BPTC far mass, 30% haze (gated) | `step1_far_haze30_*` | No difference at full frame or in the crop: same grain, same grey-green under the haze. | Indistinguishable |
| 1 BPTC far mass, no haze (printed) | `step1_far_*` | No difference I can find. | Indistinguishable |
| 2 BPTC ground, wall at 1 m | `step2_wall_*` | The joint moss, the stone speckle and the slab edges are the same in the crop; no square, no seam. | Indistinguishable |
| 2 BPTC ground, floor | `step2_floor_*` | Same at full frame; the crop across the mip blend toward the horizon is the same. | Indistinguishable |
| 4 DXT1 far mass, 30% haze (gated) | `step4_far_haze30_*` | Side by side, the compressed face is a hair more olive; no block pattern, no banding. Alone, I could not tell which is which. | Indistinguishable at play |
| 4 DXT1 far mass, no haze (printed) | `step4_far_*` | Side by side, a hair darker and more olive than at 30 percent; still no squares. This is the 2.48 view; no far mass is seen this way (ADR-0020). | Not judged; printed is right |
| 3 BPTC foliage atlas, card 2.2 m (refused) | `step3_card_*` | At full frame close to the same; in the crop the compressed leaves are slightly duller, the lighter rims of the leaves a little softer. | Shows a loss |
| 3 BPTC foliage atlas, card 1 m (refused) | `step3_card_1m_*` | Plain side by side: the compressed card is softer all over. The fine streaks and vein lines inside the leaves and the bright serrated rims are smeared, and the greens go slightly murkier. The outline itself holds: I cannot find the 690 flipped edge pixels by eye. | Shows a loss |

### Does the refusal of step 3 match what I see?

Yes, and for a reason the gated figure does not carry. The 0.74 and 0.57 percent off by more than 12 fail the test, and the eye sees more than those pixels: at 1 m the whole card loses the grit inside its leaves. Section 6 asks a surface to keep the grit of its photograph, and a leaf cluster has to read as many small leaves (each at least 4 texels long). A shrub beside a path is that close. The means (1.46 and 1.37) are under 2.0, so on the mean alone this card would have passed; it is the share off by more than 12 that caught it. The refusal is the right call. Keeping every foliage atlas lossless costs 16 MiB out of the example place's 133 MiB. That is the price of the look, and the budget's own answer (fewer textures) stands.

### Anything visible that the figures miss

1. **On the passing steps, nothing.** Steps 1, 2 and 4 at 30 percent haze look the way their figures say. The faint darker vertical band across the middle of both far-face views is the same in the lossless and compressed halves, so it is the view and the stand-in tile, not compression.
2. **On step 3, the softening inside the leaves** (above). The step is refused, so this does not hold the story. If anyone proposes step 3 again for a different atlas, the mean alone must not carry it. The card at 1 m comes back to the art director's eye.
3. **Step 4's pass rests on the haze.** It passes because a far mass is under at least 30 percent haze at 100 m (ADR-0020). An overlook (Section 2: "Enclosure is paid out at an overlook") is where a place may want clear air and a long view. A place whose haze is thinner at 100 m than the far-camera fixture's would show the no-haze still, which is over 2.0. Routed to the lead: the place bake should refuse step 4 for a place whose haze at 100 m falls under 30 percent, or the ADR should say who checks it. This is a placement rule outside this story, so it is not a condition.
4. **The stand-ins are still stand-ins** (my finding 3 of story 036). The far-mass tile is paving, so the greener chroma of a real mountainside, where DXT1 loses most, is still unseen. I sign the first real texture of each step from fresh stills.
5. **My own debt:** the art bible's Section 8 still reads "the art standard stays lossless until they do". When I amend it to cite ADR-0020's steps, I will name step 3 as refused for cut-out foliage atlases (036b Lead ruling 1) and add foliage atlases to the never-compressed list. That does not hold this story.

### Decision

Steps 1, 2 and 4 (at 30 percent haze) look the same as lossless at play distance. The step 3 refusal matches the card stills, and the 1 m card shows a softening the figures do not fully carry. Nothing was loosened. The control still fails, as it must.

SIGNED OFF
