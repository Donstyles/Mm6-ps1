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
