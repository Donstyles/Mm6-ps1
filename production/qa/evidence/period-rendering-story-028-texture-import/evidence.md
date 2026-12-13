# Evidence: Story 028, world textures imported on purpose

> **Story**: `production/epics/period-rendering/story-028-world-texture-import-settings.md`
> **Type**: Visual/Feel
> **Run**: Godot 4.7.2, Compatibility (`gl_compatibility`) on llvmpipe, 2026-12-13. `tests/picture/render_texture_import_picture.gd` passes 35 checks. Figures: `figures_use_nearest_mipmap_filter_false.txt` (the project's value) and `figures_use_nearest_mipmap_filter_true.txt` (a run from a scratch copy of the project with the setting flipped).
> **Judged by**: `art-director`, NOT YET. The far crown's outline is theirs to judge (ADR-0002 Validation 11, Verification Required 13).

## What the importer wrote

A scratch project with no import default, given `leafcard.png`, wrote these settings in its `.import`
(the 4.7.2 importer's own output; these are the names ADR-0002 calls unverified):
`compress/mode=0`, `mipmaps/generate=false`, `process/fix_alpha_border=true`,
`detect_3d/compress_to=1`. So the engine's defaults already give lossless and the alpha border; the
two settings that had to be set on purpose are `mipmaps/generate` (off by default) and
`detect_3d/compress_to` (1 by default: VRAM compression on first use in 3D).

The project's import default (`project.godot`, `[importer_defaults]` `texture`) now sets all four.
`assets/art/world/tiles/paving.png.import` and `assets/art/world/foliage/leafcard.png.import` were
written by the importer from that default, not by hand, and read `compress/mode=0`,
`mipmaps/generate=true`, `detect_3d/compress_to=0`, `process/fix_alpha_border=true`. Every other
setting is the engine's own default. What each does, as measured:

| Setting | What it did here |
|---|---|
| `compress/mode=0` | The texture loads uncompressed: the tile as format 4 (RGB8), the cut-out as format 5 (RGBA8). |
| `mipmaps/generate=true` | The tile holds 9 mip levels below its 512 px, the cut-out 8 below its 256 px; the imported tile draws to 0 in 255 from one whose mipmaps `Image.generate_mipmaps()` made. |
| `detect_3d/compress_to=0` | After drawing in 3D the `.import` still reads `compress/mode=0` and `vram_texture` false. |
| `process/fix_alpha_border=true` | The cut-out differs from the script-loaded image at its cut edge only: worst pixel 21 in 255, 0.0006% of pixels over 12, mean 0.0012. The look test had already carried leaf colour into the empty texels, so it changes almost nothing. |

## Figures (Validation 11)

| View | Imported against script-loaded | Line |
|---|---|---|
| Tile on a grounded floor (`spatial_env_baked`, `filter_linear_mipmap`), 4 m a tile, eye 1.6 m, floor to 60 m | mean 0.0000, worst 0 | under 1: PASS |
| Cut-out on a standing 2 m card 2.2 m ahead (`spatial_env_cutout`, `filter_linear`, no mipmaps read, as the look test loaded its cards) | mean 0.0012, worst 21 | under 1: PASS |

## `use_nearest_mipmap_filter` (Verification Required 10)

`rendering/textures/default_filters/use_nearest_mipmap_filter` is false (the default; the project does
not set it). The same near tile view drawn with it true (a scratch copy of the project, the engine
restarted, since the setting is read at start) differs from the false view by a mean of 0.5222 in
255, worst 29, 0.0168% of pixels over 12. The sky rows (0 to 180) do not differ; the floor differs
by a mean of about 0.9 to 1.0 a channel from the horizon to row 450 and 0.33 in the nearest rows
(450 to 540), where the picture reads mostly the full-size level. Where the picture falls between two
mip levels, false blends the two (trilinear) and true takes the nearer one. Stills: `tile_near_use_nearest_mipmap_filter_false.png` and `_true.png`. It
does not touch `filter_linear` reads (the cut-out), which read no mip level.

## The far crown (Verification Required 13): for art-director

Nine crossed 2.5 m cards of `leafcard.png` about a centre 6 m up, at 30 m and 60 m from the eye.
Each pair is the cut-out as it is (`filter_linear`, no mip level read: left) and the same code
reading `filter_linear_mipmap` (the smaller mip levels: right).

| Distance | Pixels covered, as it is | With mip levels | Share |
|---|---|---|---|
| 30 m | 1105 | 1141 | 103.3% |
| 60 m | 279 | 281 | 100.7% |

The crown does not thin on the smaller mip levels: it covers as much or a little more. What changes
is inside the outline: as it is, the crown is speckled, single texels picked from a texture 8 to 16
times larger than its picture (the look that shimmers when the eye moves); with mip levels it is
smoother and flatter, the leaf shapes inside merged. Stills: `crown_30m_linear_left_mipmap_right.png`,
`crown_60m_linear_left_mipmap_right.png`, and each one's `_crop.png` (the middle, 4 times, no
smoothing). The near pairs: `tile_near_imported_left_script_right.png`,
`cutout_near_imported_left_script_right.png`.

The production cut-out shader is not changed: ADR-0002's Guidelines keep each card's filter as its
look test shader had it until this judgement.

## Sign-off

**Owed.** `art-director`: does the far crown keep its outline at 30 m and 60 m, and does that hold
for both filters? If the mipmapped crown is preferred, `spatial_env_cutout.gdshader`'s `card_tex`
moves to `filter_linear_mipmap` in a later story.

## Art director sign-off (2026-12-14)

Read: the story, this file, both figures files, and every still in this folder (the crown pairs and
their crops at 30 m and 60 m, the near tile and cut-out pairs, the two `use_nearest_mipmap_filter`
tile views). Judged against the art bible: Section 6, "Texture philosophy" and "Owner ruling
2026-12-14: fidelity (surfaces, foliage and props)", Foliage as cards; Section 8, Texture import,
Filtering and decision 3; Section 9, reference 5 (the outline carries the character).

**The outline.** The far crown keeps its outline at 30 m and 60 m with both filters. With mip levels
it covers 103.3% of the crown as it is at 30 m (1141 against 1105) and 100.7% at 60 m (281 against
279); the run with `use_nearest_mipmap_filter` true gives 100.4% at 60 m (280). In the crops the two
outlines share their extent and their main lobes: a ragged edge of leaf tips and gaps, no card seen
edge-on, no rounding into a blob. The smaller mip levels do not thin the crown at these distances.
Validation 11's crown clause passes.

**The near views.** Tile mean 0.0000 and cut-out mean 0.0012, both under 1 in 255; the stills agree,
and the cut-out's worst pixel sits on its cut edge only. The two `use_nearest_mipmap_filter` views
cannot be told apart by eye; the project's value, false (blending two levels), suits "read smoothed"
and should stay.

**The filter: switch `spatial_env_cutout.gdshader`'s `card_tex` to `filter_linear_mipmap`.**

1. The art bible already asks for it. Section 6: "Every world texture is read with linear filtering
   and mipmaps", restated for foliage cards in the owner ruling of 2026-12-14. Section 8 gives the
   reason: without the chain far surfaces sparkle. A cut-out card is a world texture; `filter_linear`
   on it is carried over from the look test, not chosen.
2. The crown as it is breaks the bible where it matters. Its inside is speckle: single texels taken
   from a texture 8 to 16 times larger than the picture, warm flecks and dark holes side by side at
   random. Its edge breaks into loose single pixels. In motion both are the shimmer that Section 8
   decision 3 calls the unstable half of the period look. The mipmapped edge is lobes, which hold.
3. The mipmapped crown's flatter inside is the right trade. At 30 m a leaf of 4 texels is well under
   one pixel, so the lighter and darker halves the bible asks of a leaf cannot be shown there; what
   the speckle shows instead is noise, not leaves. The mipmapped crown keeps crown-scale light and
   dark (lighter outer lobes, darker hollows), stays a mid olive and never goes black (Section 6),
   and lets the outline carry the tree, as reference 5 asks. Haze takes a far crown further toward
   flat in any case.
4. The import already pays for the chain (8 levels, about a third more memory on each cut-out). Under
   `filter_linear` that memory buys nothing (Lead ruling 3).

**Conditions on the later story that makes the switch** (the shader is outside this story's files;
each condition is measured):

- The near cut-out comparison is rerun with the shader changed: imported against script-loaded, mean
  under 1 in 255, as Validation 11 asks.
- The far crown is measured at 30 m, 60 m and 100 m, and coverage with mip levels stays at or above
  95% of the `filter_linear` coverage at each distance. 100 m is added because the smallest levels,
  where averaged alpha thins a cut-out, are not reached at 60 m. If it falls under 95%, the fix is in
  the alpha threshold or a coverage-keeping mip chain, judged again by `art-director`, not a return
  to `filter_linear`.
- A before and after still pair of the 30 m crown is retained in that story's evidence.

**What this sign-off does not cover.** It is judged from stills; the shimmer in point 2 is the
bible's reasoning and the speckle's look, not an observation in motion. The first grey-box wood is
to be looked at in motion with the switched shader. The leaf card is the look test's stand-in, not a
production cluster card of 20 to 60 leaves; the crown clause is judged again on the first production
atlas.

SIGNED OFF: art-director, 2026-12-14
