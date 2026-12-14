# Evidence: place pipeline story 018, `gate_court`'s look

**Story**: `production/epics/place-pipeline/story-018-gate-court-look-signed-off.md`
**Drawn by**: `tests/picture/places_gate_court_picture.gd` (bakes gate court in a second engine process, as the owner bakes it, then draws it). Stills kept with `xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . -s tests/picture/places_gate_court_picture.gd -- --stills`.
**Renderer**: Godot 4.7.2, Compatibility (`gl_compatibility`) on Mesa llvmpipe, 960 by 540, 75-degree view, eye 1.6 m. `stamp.txt` beside this file holds the run's measured lines.
**What is drawn**: the baked cells and the portcullis part through the production shaders (`spatial_env_baked`, `spatial_fx_glow`), the manifest's haze figures, `shadow_keep` and sun, one sun from the render bridge with the bridge's own shadow look. No textures exist yet (story 029 and the kit stories bring them), so every surface is white under its baked light: these are clay stills. Values read lighter and flatter in hue than textured stone and earth will; the stills judge light, shade, haze and shape, not material.

## The five stills and the caster

| File | Eye | What it shows (looked at) |
|---|---|---|
| `01-arrival-eye-960x540.png` | The arrival placement, facing up the road | The road rolling up the rise to the gatehouse. The sun now stands to the right of the path (yaw 135, pitch 30; about 85 degrees off the road's line), so the gatehouse's west face and the curtain walls either side are in shade and the gatehouse's south face is lit: a dark threshold mass against the pale sky, its arch a darker hole in it. The walls' shadows lie on the ground at their feet. The gatehouse's top and corners are no longer ruled lines: they lean and bow a little. The shaded faces are a flat blue-grey with little change across them (no texture, and bounce from even ground). |
| `02-gate-from-inside-960x540.png` | On the court, 13 m in from the gatehouse, looking at the passage's inner mouth | The gatehouse's court face and the west wall lit, the passage dark inside with the shut portcullis's stepped head in it and the sun falling on one jamb. The gatehouse's top edge bows visibly; the curtain walls' tops wobble. The south-west corner of the court is in the west wall's shadow (left), a soft-edged patch. Where walls meet the paving there is a thin, even dark line (contact shade). At the south-west and north-west corners a thin dark vertical seam shows where two wall ends meet (a recess, darkest, as it should be, but narrow and a little ragged). |
| `03-court-from-stair-top-960x540.png` | At the stair's head on the walkway, looking south-west over the court | The court from above: the rampart's and the east wall's shadows lie across the near court with wide soft edges (about a metre of fall-off); the far court and the south and west walls are lit. The gatehouse stands above the west wall with its arch. The walls' feet carry a soft dark line. The rampart's court face (left, in shade) and the stair's treads (bottom left) are dark but not black. Some faint streaking remains along the shadow's far edge. |
| `04-walkway-960x540.png` | On the walkway near its west end, looking east along it and down over the court | The walkway as a level strip running east between the parapet (right, its inner face in shade, its top lit) and the drop to the court (left), the court below in plan with the rampart's shadow along its north side: a layer below seen from the layer above. The parapet's inner face carries the darkest shade in the frame, still well above black. |
| `05-doorway-haze-960x540.png` | On the court 7 m from the inner mouth, portcullis lifted, looking west through the passage | The passage as a framed hole: the vault and sides in shade lit from below (dark grey, never black), the floor's sunlit band, and through the outer mouth the road and land beyond, pale in the air. The passage's haze and the open air's are one colour (both rooms take the place's haze, story 017 ruling 4), so the fade is continuous by construction: no step at either mouth, measured in the bake (below). At this distance the haze takes 3 to 8 percent, so the far view through the arch is pale mainly from light, not from haze. |
| `06-figure-caster-960x540.png` | 6 m from a figure-sized caster on the court, side-on to the sun | A stand-in figure (a 1.8 m capsule; ADR-0014's figure shader is not built) standing in full sun (`s` 1). Its shadow falls on the baked paving to the left, the figure's true shape stretched, with a soft edge. Its side away from the sun takes the shadow tone, a grey a little darker than its shadow on the ground, never black. Behind: the lit south wall and the east wall in shade, the stair against the north wall. |

## Measured (the picture test's checks, all passing)

- Every still draws at 960 by 540, not blank.
- **Not flat**: 5th to 95th percentile luminance spans at least 60 in 255 in every still (01: 76 to 213; the story-017 first frame and this test's first run of 01 measured 50, and failed).
- **Never black**: the 1st-percentile luminance is at least 20 in 255 in every still (lowest: 37, still 04). Before the bounce, still 05's was 2 (the vault went black) and still 02's 18.
- **Near air**: the haze takes 0.136 at 30 m (art bible Section 2, Near row: at most 0.15). Before: 0.176.
- **Doorway**: over 2,695 drawn triangles within 4 m of the passage, the baked haze colour (`CUSTOM0.gba`) changes across no edge (0.00 in 255; bound 3.00 plus the fade's own slope).
- **Caster**: the ground in the figure's shadow keeps 0.669, 0.701, 0.758 of the light beside it (in light, R G B), against `shadow_keep` 0.635, 0.671, 0.729: on the baked ground, darker by a third, and never below the shadow tone. Its dark side draws (138, 142, 147), not black, and at least `shadow_keep` of the ground's light under its feet.

## Known faults for the art-director to judge

- Clay stills: no textures, so stone, earth and grass are one white; the shaded faces are flat blue-grey sheets.
- The walls' contact shade where they meet the paving is a thin line (centimetres), not a wide soft band; the art bible's "darkest where things meet the ground" holds but is subtle at this distance.
- Thin dark seams at the inside corners where two wall ends meet (still 02, left and right corners).
- `shadow_keep` is the lightest open-ground ratio (ADR-0001 Decision 6), so on this rolling place a mover's shadow on flat paving is light (keeps two thirds of the light).
- The window glow is on the gatehouse's sunlit court face and does not read in daylight; no light is baked round it.

## art-director sign-off

Verdict:

Signed:

Date:

Notes (a failed sign-off names the kit story to fix; the story stays In Review):
