# Evidence: Story 037, the cut-out shader reads its mip levels

> **Story**: `production/epics/period-rendering/story-037-cutout-reads-mip-levels.md`
> **Type**: Visual/Feel
> **Figures**: `stamp.txt` in this folder, written by `tests/picture/render_cutout_mips_picture.gd` with `--stills`.
> **Judged by**: `art-director`, from stills (Lead ruling 2: the crown growing by 4 to 6 percent at 30 and 60 m).

## What I looked at

- The story, its Acceptance Criteria, Implementation Notes and Lead rulings (2026-12-14).
- `stamp.txt`: the crown covers 1179 of 1112 pixels at 30 m (106.0%), 298 of 287 at 60 m (103.8%),
  105 of 105 at 100 m (100.0%); the near cut-out, imported against script-loaded, mean 0.0020 in 255,
  worst 21.
- Every still in this folder, each read with the Read tool:
  - `crown_30m_full_resolution_left_mipmap_right.png` and its `_crop.png`
  - `crown_60m_full_resolution_left_mipmap_right.png` and its `_crop.png`
  - `crown_100m_full_resolution_left_mipmap_right.png` and its `_crop.png`
  - `cutout_near_imported_left_script_right.png`
- For comparison: story 028's `cutout_near_imported_left_script_right.png` and
  `crown_30m_linear_left_mipmap_right_crop.png`, and my sign-off in story 028's `evidence.md`.
- `src/render/shaders/spatial_env_cutout.gdshader` (`card_tex : filter_linear_mipmap`,
  `cut_threshold = 0.42`) and the picture test, to know what each figure compares.
- The art bible, by section: Section 1, Principle 3 and its fidelity ruling; Section 2, "How a wood is
  lit"; Section 4, "Under the 1999 machine"; Section 5, "Distance: what survives"; Section 6, "Texture
  philosophy" and "Owner ruling 2026-12-14: fidelity (surfaces, foliage and props)", Foliage as cards.

## Judgement

**Story 028's conditions are met.** The shader reads mip levels; coverage is at or above 95% at 30, 60
and 100 m; the near cut-out, imported against script-loaded, has a mean of 0.0020 in 255, under 1;
the before and after pairs of the 30 m crown are kept. At 100 m, where 0.5 gave 86.5%, 0.42 keeps the
whole crown (100.0%), and the 100 m crop shows the same small mass on both sides.

**The growth (Lead ruling 2).** 106.0% at 30 m and 103.8% at 60 m are areas. As a width, 6% of area is
about 3%, under one pixel on each side of a crown about 45 pixels across. In the crops the two crowns
share their extent, their main lobes and their leaf-tip edge; nothing rounds into a blob and no card
shows edge-on. What grows is inside the outline: single-pixel holes that the full-resolution crown
shows as speckle close up. At 30 m a leaf is under one pixel, so those holes are not gaps the bible
can ask for (Section 6 asks that "a spray's outline is leaf tips and gaps", and the outline holds).
The growth is accepted.

Measured against the crown I signed in story 028 (`filter_linear` at 0.5: 1105 at 30 m, 279 at 60 m)
rather than this story's baseline (which already uses 0.42), the shipped crown is 106.7% and 106.8%.
That is still under one pixel a side and changes nothing in this judgement; it is recorded so the
figure is not read as smaller than it is.

**The inside of the crown.** Flatter and a mid olive, as in story 028, never black (Section 2, "the
shade is deep green, never black"). Section 4: each surface "averages to its palette role, because
distance and haze reduce it to that average". Section 5: at the far read, everything inside the
outline may vanish. Accepted, as in story 028's point 3.

**The near cut-out.** Story 037's still and story 028's cannot be told apart by eye, the worst pixel
is 21 on the cut edge as before, and the mean is under 1.

## Notes, not findings

- Acceptance criterion 3 says "differs from its kept picture". No kept picture exists for this view
  in `tests/picture/kept/`; the figure is imported against script-loaded, both drawn at 0.42, which is
  the comparison my story 028 condition asked for. It does not measure the near card's change from
  0.5 to 0.42 against story 028's still. By eye there is none. Whether the criterion's wording should
  be amended is for the producer and QA, not a look finding.
- Story 028's limits stand: judged from stills, not in motion, on the look test's stand-in card. The
  first grey-box wood is looked at in motion, and the crown clause is judged again on the first
  production leaf-cluster atlas.
- `spatial_env_sprite.gdshader` keeps 0.5 (Lead ruling 3) and is not judged here.

SIGNED OFF: art-director, 2026-12-14
