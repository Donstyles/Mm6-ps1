# World textures

World surfaces' colour maps and foliage atlases (ADR-0002 Implementation Guidelines, Textures; art
bible Section 6). Every file here is an imported texture, never an image loaded by script.

## Import settings

Every texture here takes the project's import default for textures (`project.godot`,
`[importer_defaults]` `texture`, period rendering story 028), so a new file needs no settings of its
own:

| Setting | Value | Why |
|---|---|---|
| `compress/mode` | 0 (lossless) | Kept without loss until a measurement allows block compression (ADR-0020 Decision 10's order). |
| `mipmaps/generate` | true | Every world texture is read with linear filtering and mipmaps (art bible Section 6). |
| `detect_3d/compress_to` | 0 (off) | The engine's own default, 1, would switch a texture to VRAM compression on first use in 3D. |
| `process/fix_alpha_border` | true | A cut-out's colour is carried past its edge, so filtering finds no dark rim. |

Filtering is chosen in each shader, never here (`filter_linear_mipmap` for world tiles; a cut-out as
`spatial_env_cutout.gdshader` has it). `tests/picture/render_texture_import_picture.gd` checks every
`.import` file under this folder against the table, and a cut-out under `foliage/` for the last row.
No texture here is wider than 512 px (art bible Section 6, 2026-12-14). Interface pictures and
figure sheets do not live here and carry their own `.import` files. The sky pictures live in
`assets/art/world/sky/` (one painted sky a haze preset, `sky_<preset>.png`, drawn by
`tools/art/sky_tiles.py`; place pipeline story 037): they are under this folder, so their `.import`
files are checked against the table like every other.

## Stand-ins

Lead decision 9 (story 028): no production tile exists yet, so the look test's own images are the
first world textures, copied byte for byte, so the import is checked like with like. The art pipeline
replaces them.

| File | Copied from | Source and licence |
|---|---|---|
| `tiles/paving.png` (512 px) | `prototypes/look-test-room/textures/paving.png` | Poly Haven `grassy_cobblestone`, CC0 |
| `foliage/leafcard.png` (256 px) | `prototypes/look-test-room/textures/leafcard.png` | ambientCG `LeafSet014`, `LeafSet016`, CC0 |
| `tiles/timber.png` (128 px, 1 m) | Drawn by script for place pipeline story 018's third rework (gate court's portcullis) | Made here, no source image. Four vertical boards 0.25 m wide (32 px), each a slightly different value (1.03, 0.97, 1.01, 0.99), a 2 px seam at 0.55 at each board's edge, and a slow grain of two waves across each board (0.02 at 9 px, 0.012 at 4 px), scaled so the tile's mean is (168, 124, 51): Ochre's role (art bible Section 4, timber) one step under its ceiling `#B88838`. Its lightest texel is (183, 135, 55), under the ceiling. A stand-in, for the art-director to replace or rule on. |
| `tiles/iron.png` (128 px, 1 m) | Drawn by script for place pipeline story 046 (the kit's gate frames, lattices, portcullis and drawbridge straps) | Made here, no source image. Iron's role (art bible Section 4, `#302820`, shortcut hardware) with a faint hammered mottle of three waves (0.03, 0.02, 0.015 of the value), its mean exactly (48, 40, 32). A stand-in, for the art-director to replace or rule on. |
| `tiles/birch_bark.png`, `tiles/oak_bark.png` (128 px, 1 m) | Drawn by `tools/art/bark_tiles.py` for place pipeline story 032 ruling 14 (the kit trees' trunks) | Made here, no source image: sums of waves, the same bytes every run. Birch: pale, mean (209, 204, 189), with short dark horizontal lenticels. Oak: dark vertical furrows, mean (61, 48, 38). Each mean is its kind's `trunk_colour` in `place_kit_tree_knobs.json`. Stand-ins, for the art-director to replace or rule on. |

The processing of both is described in `prototypes/look-test-room/textures/SOURCES.md`.
