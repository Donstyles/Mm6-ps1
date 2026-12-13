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
