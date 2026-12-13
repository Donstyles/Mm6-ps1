# Story 019 evidence: never past the shadow tone

Story: `production/epics/period-rendering/story-019-never-past-the-shadow-tone.md`
Figures: `stamp.txt` in this folder (llvmpipe, gl_compatibility, Godot 4.7.2, written 2026-12-13T18:25:12).
Governing record: ADR-0002 Decision 7 ("Never darker than the shadow tone") and Validation 25.

## Technical director

Read: the story in full (Completion Notes, Lead rulings 2026-12-14), `stamp.txt`,
`tests/picture/render_shadow_tone_bound_picture.gd`, `keep_line`, `pass_sum_shortfall`, `to_light` and
`to_display` in `tests/support/picture_measure.gd`, both fixtures diffed against
`src/render/shaders/env_ground_light.gdshaderinc`, ADR-0002 Decision 7, Validation 25 and the real-card
kit's B7 entry. `pass_sum_shortfall` was re-worked independently at 1000 steps: 5.537, 5.306, 4.867
(0.30, 0.32, 0.36) and 8.233 (0.12), so the 200-step grid under-reads by under 0.01.

**1. Do the checks test the bound the ADR states? Yes.**
- Sun alone at s 1, 0.5, 0: `keep_line(B, -, A, -, keep, clip A)`, per channel, every one of 65536
  pixels, which is Validation 25's line as written.
- Torch at s 0: the sun's pass T against S, the torch's pass B - T against A - S, clipping read from A.
  This is the per-light bound of Decision 7, each pass on its own, so slack in one cannot hide the other.
- Whole pixel: asserted per channel against that channel's worked figure plus 1, not against red's.
- Guards against a vacuous pass are present and were seen working: the figure must darken B by at
  least 30, B must come within 3 of the line where the bound is tight (s 0 and s 1, and the torch's
  pass at s 0), the torch must add at least 60 at the feet, and clipping is capped at 1%. Break 3 (the
  patch out of the sun's call) is caught only by these guards, which is the evidence they are needed.
- s 0.5 sits 15.2 above its line, as the record's `shadow_keep + a^2 s (1 - s)` predicts. It is not
  tight by design. Its bite is shown by fixture (1), not by a tightness guard.

**2. Are the tolerances honest? Yes.**
- Sun line within 1: B's own rounding is at most 0.5, and the line's slope against A is at most 0.61
  step per step at keep 0.30, so A's rounding moves it by at most 0.30. Worst case 0.8, allowed 1.
  Measured 0.4 at s 1 and s 0.
- Torch passes within 2: two frames on each side, so at most 1.0 from B - T and 0.61 from A - S.
  Worst case 1.6, allowed 2. Measured 0.8 and 0.8 here; the owner's card (B7) 0.84 and 1.32.
- Whole pixel at worked figure + 1: honest, and if anything slightly strict. The worst-case rounding
  is B's two passes (1.0) plus A's line (0.30), so 1.3, against the 1 allowed. It holds because the
  worked figure is a supremum over pass pairs and a real pixel does not sit at the worst pair. See
  ruling 4 below for what that means for a miss.

**3. Are the margins acceptable? Yes, with the hardware run owed (below).**
- Whole pixel: 6.15 / 6.04 / 5.40 against 6.54 / 6.30 / 5.87, so margins of 0.39 / 0.26 / 0.47 on
  llvmpipe, which is deterministic. The kit on the owner's card (B7) already measured 6.40 / 6.23 /
  5.75, which is inside this story's line on all three channels, by 0.14 / 0.07 / 0.12. That is
  narrow but measured, not hoped for. Accepted.
- Dark bake: measured 15.28, `to_light()` split 15.22, `engine_light()` split 14.46. The 0.3 band is
  14.92 to 15.52, so the build sits 0.36 and 0.24 inside it. Break 4 (the swap) read 14.52, 0.40
  outside the band. The robust discriminator is the second assertion, "nearer `to_light()` than
  `engine_light()`" (0.06 against 0.82 for the build, 0.70 against 0.06 for the swap). The 0.3 band is
  the fragile part on another driver. The open floor's model residual (-0.11) is already a third of
  it. Accepted on llvmpipe.

**4. Do the planted fixtures and the drift check prove the suite bites? Yes.**
- The diff against the production include is exactly the `PLANTED` lines: fixture (1) has 2 (lines 111
  and 121), fixture (2) has 1 (line 151). There is no other drift.
- Fixture (1) fails the sun line by 51.4 (s 1) and 22.0 (s 0.5) against 1 allowed. Fixture (2) fails
  the torch's pass by 32.1 against 2. Each names the frame, the pixel and the channel. The margins are
  more than ten times the tolerance.
- Breaks 1 to 7 on the production include and on `keep_line` itself were each seen caught and
  restored. The two `keep_line` unit tests (clipping, pass difference) were seen failing.
- Gap, not blocking: the drift check exempts the `PLANTED` lines and only requires that each differs
  from production. If a later story edits one of those exact lines (111, 121 or 151), the fixture
  keeps its old text and the check stays green. Owed: the fixture header should record the
  production text of each planted line, and the check should compare against it.

**5. Are lead rulings 2, 3 and 4 sound? Yes in substance. Their hand-offs are not wired.**
- Ruling 2 (line-for-line fixtures, re-copy on any include edit): sound. A drifted fixture proves
  nothing, and the check fails loudly and names the line. However, the ruling says "020 and 021 are
  told so in their briefs", and neither story file mentions the fixtures, the `PLANTED` lines or this
  story. Owed: add the note to stories 020 and 021.
- Ruling 3 (keep 0.12, tolerance 0.3): the choice of keep is sound, because it is the darkest tone the
  record measured, where the two splits stand furthest apart. The tolerance is sound on llvmpipe. The
  re-measurement is pointed at the wrong story. Story 027 runs Mobile on software Vulkan (advisory),
  and this suite's dark-bake check returns without judging under any renderer but Compatibility. So
  027 cannot re-measure it. Owed: point the re-measurement at the first build on the owner's machine
  (EPIC.md, Blocked parts, V17 row). There, if the 0.3 band fails while the "nearer" assertion holds,
  the band is re-measured; the split is not reopened.
- Ruling 4 (6.15 against 6.54; reopen Decision 7 rather than widen the tolerance): sound as policy,
  and the owner's card already meets the line (above). Two corrections are owed. (a) Stories 022 to
  024 are fight-card stories run on llvmpipe, so they will not see a real card. The flag belongs with
  the same owner's-machine run as ruling 3. (b) An excess of up to about 0.3 over the line can come
  from A's own 8-bit rounding, which the "+ 1" does not cover (item 2). So a real-card miss by 0.3 or
  less is first checked against rounding, before Decision 7's explanation is called wrong.

**Owed (none of these changes a figure, the test or the include):**
1. Stories 020 and 021: the ruling 2 note (re-copy both fixtures and re-plant their faults).
2. Rulings 3 and 4: move the hand-off from stories 027 and 022 to 024 to the owner's-machine run in
   EPIC.md, with the qualifier in item 5.
3. Fixture drift check: record and compare the production text of the planted lines (a follow-up task,
   not this story's).

Technical director: SIGNED OFF (2026-12-14). The figures meet Validation 25 as written. The tolerances
are at or above the honest rounding budget except the whole-pixel "+ 1", which is slightly strict
(1.3 worst case), and the margins hold on llvmpipe and, for the whole pixel, on the owner's card.
Both fixtures fail by more than ten times their tolerance. Owed items 1 and 2 are corrections to the
record, to be made before `/story-done`; item 3 is a follow-up task.

## Art director

Judged by: art-director, 2026-12-13 (the session's date; judged after reading the lead rulings
and the technical director's sign-off, both dated 2026-12-14). I read the story in full, `stamp.txt`,
all 21 stills, ADR-0002 Decision 7, and art bible Section 2 ("The place owns the light", "Only
movers move the shadows", "How a wood is lit") and Section 4 ("Primary palette", "Regions", "Under
the 1999 machine"). I did not measure pixels myself: the hex figures below are the stamp's, and
anything marked "by eye" is mine.

**Verdict: signed off.** The bound looks the way the record says it should. A figure's
patch on a floor already at the shadow tone reads as contact, not as a hole. Where the torch,
a shadow and a patch meet, the result is a soft shadow in a warm pool and nothing goes toward
black. No still shows a crush or a seam. I accept the stand-in keep's Lichen grey for this
story. The table's `#486058` is not the target, and the reasons are under ruling 5.

### Per still or group

**`sun_s100`, `sun_s050`, `sun_s000` (A and B).** These are measurement frames from 10 m
straight down on a flat pale grey, not look frames.
- At s 1 the figure's shadow is a cool grey strip. It is cooler than the neutral ground, as a
  keep with more blue than red should make it (Decision 7: "a shadow may be cooler than the
  ground"). The skirt shows as a soft widening at the far end, with no ring.
- At s 0.5 the strip is lighter and the patch is a soft darker core at the feet. It is lighter
  than at s 1 or s 0 on purpose (`shadow_keep` + a^2 s (1 - s), 15.2 above the line). It is the
  same half-light grounding I accepted in story 018 (ruling 3) and is not a lift.
- At s 0 there is a round soft patch and no shadow. A round patch is right in shade (Section
  2 forbids it only where the sun reaches).
- None of the three goes below the line by more than 0.4 in 255. None reads as darker than its
  shadow.
- **Met.**

**`torch_s000` (A, B, S, T): the whole-pixel shortfall.** This is the frame that carries the
6.15 / 6.04 / 5.40 in 255 shortfall.
- By eye the patch in the torch pool is one soft dark disc that fades evenly into the pool.
  There is no darker ring, no hard core and no step where the sun's pass and the torch's pass
  add. The shortfall does not show as a shape of its own. That agrees with Decision 7 ("it only
  deepens a patch already at its darkest under the torch").
- Seen from straight above, a disc that dark in a bright pool is stark. That is the angle and
  not the bound: from the party's eye a figure covers most of its own patch (story 018,
  ruling 5).
- Whether it is noticed in a real place is Criterion 18's dark corridor, below.
- **Met.**

**`torch_s050` (A, B, S, T), with `torch_shadow_patch_one_spot` and `_no_figure`: torch,
shadow and patch on one spot.** These answer my story 017 and 018 note for this story.
- From the party's eye, the sun's shadow runs off the figure as a soft grey strip through the
  torch's warm pool. The torch fills it, so it is lighter inside the pool than outside. That is
  right: the torch adds light and casts no shadow (Section 2).
- The patch is a soft darkening at the base. It joins the shadow with no gap and no second
  shape.
- Beside the body the floor goes from `#D2D3A7` to `#B1B38D` when the figure is added, far
  above the whole-pixel line `#7A7E68`. The darkest channel is 0.553 there, and the view's
  darkest point is 0.357, against a crush threshold of 0.03.
- The pool's brightest point does not clip by eye.
- Nothing goes toward black, and nothing is lifted: the strip is light only where the torch
  lights it.
- **Met.** The spot holds at or above its keep and well clear of black.

**`patch_on_shadow_tone_floor` and `shadow_tone_floor_no_patch`: the patch on a floor at the
shadow tone.** This answers my story 018 note ("draw the patch on a floor at the place's
shadow tone").
- Without the patch, the figure stands on the dim grey-green floor (`#575E54`) as if pasted on.
- With the patch, a soft dark ellipse lies at the feet. It is a little wider than the body, has
  no edge, and is gone well inside half a metre.
- At 0.3 m before the feet the floor goes from `#565E53` to `#3C433C`, about half the shade's
  light. Its darkest channel is 0.235. It reads as the figure's weight on the ground, not as a
  hole and not as a stain.
- It is darker than the shade around it. That is intended: Decision 7 says that under cover the
  patch takes the point to at most `shadow_keep` of the baked shade, "darker than the baked
  shadow on purpose" (ADR-0014 Decisions 7 and 9). On a floor already at the shadow tone, a
  patch drawn only "in the shadow tone" could not be seen. So this is not "past the shadow tone"
  in the sense the bible forbids. The bible's wording needs to catch up with it (owed item 1).
- **Met.**

**`lichen_grey_full_shadow_beside_spring_tone`.** This still is judged under ruling 5, below.
- The open Lichen grey is `#98A088`, the figure's sun shadow is a soft sliver beside it, and the
  plain strip on the right is the table's `#486058`.
- The shadow is the figure's shape with a soft edge, as Section 2 asks.
- The sliver is thin from this eye height, so the hue of the full shadow reads better on the
  broad floor of `patch_on_shadow_tone_floor`, which is the same colour (`#575E54` against
  `#565E54`, 1 level apart).

**`dark_bake_open` and `dark_bake_patch_at_full`.** These are a numeric fixture (keep 0.12,
neutral haze, a bake ramping 9 to 30 in 255), not a place, so I do not judge them as a look.
- By eye the open floor sits at about 30 to 40 in 255 and keeps its gentle ramp.
- With the patch over all of it, the floor drops to about 20 in 255, still a dark grey with the
  ramp faintly visible. It is not crushed against the 0.03 threshold.
- The bake itself sits below every shadow tone in Section 4's table (Enclosed ground is
  `#283028`) and its haze is neutral grey, not the enclosed tone. A real place built like this
  would break "never to black" by its bake alone, before any patch. That is the fixture's
  choice, made to set the two splits as far apart as they get, and is right for what it tests.
- The stamp gives the darkest open point (0.114) but not the darkest point with the patch
  (owed item 3).
- **Not a look; no fault.**

### Crushed or lifted, across the folder

- **Crushed:** nothing. The lowest stated darkest channel in a look still is 0.235 (patch
  on the shadow-tone floor). The torch spot's is 0.553. The dark-bake fixture is about 20 in 255
  by eye and is not a look.
- The near black behind every view is the clear colour (0.04, 0.05, 0.05), not world.
- **Lifted:** nothing past where it belongs. The only shadows lighter than their full keep are
  the s 0.5 frames (half light, by design) and the strip in the torch's pool (filled by the
  torch, as it should be).
- No still shows the world's own baked light regraded by a mover or a light (Section 2, "The
  place owns the light").

### Lead ruling 5: Lichen grey in full shadow against `#486058`

**Ruling: accepted for this story, and the table's `#486058` is not the target for the
Spring wood's real keep.**

- **The value is right.** Under the stand-in keep (0.30, 0.32, 0.36), Lichen grey in full shadow
  shows `#565E54`. Its relative luminance is about 0.106 (L* about 38.9), against `#486058` at
  about 0.105 (L* about 38.6). The story's "lighter" is true of the red channel only (86
  against 72). In value the two are the same shade. So these stills show the shadow at the
  right depth, and nothing in this story's look is wrong by being too light or too dark.
- **The hue differs, and the table's is the stale one.**
  - `#565E54` is a dim olive-grey, with blue 2 levels under red. `#486058` is a clear blue-green,
    with blue 16 over red.
  - To draw `#486058` on Lichen grey, the keep would need to be about (0.21, 0.33, 0.40). That
    is a shadow that takes away twice as much red as blue.
  - Section 4 now says the Spring wood's shade is "a dim grey that leans cool", that "no region
    sets a blue-green shade against an orange light", and that haze is "a grey before it is a
    colour". The haze itself was moved off blue-green on 2026-12-12.
  - The table's shadow tone was chosen for the earlier flat cast shadow and the earlier
    blue-green haze. Its own cell says "not ruled: the look test no longer uses it", and the
    Section 4 record says the shadow-tone hexes "need a look against the first lit scene".
- **What the real keep should look like.** The keep is not an art number (Decision 7: the bake
  derives it, ADR-0001 asks row 12), so the art lever is the bake's shade colour, not the keep.
  The target I would give it, for the owner to rule, is this:
  - Lichen grey in full shadow at about the stand-in's value (L* about 39).
  - Blue level with red or a few levels over it, so the shade leans cool beside the warm key
    without going to the table's blue-green.
  - As a guide only, not a value to type: a keep of about (0.29, 0.32, 0.38) would give about
    `#555E56`.
  - The stand-in misses this by a hair, which does not matter for a bound test.

### Owed to later stories and records (none blocks 019)

1. **Art bible, Section 2, "Only movers move the shadows"** (mine, at the next bible pass).
   "A soft dark patch at its feet instead, in the shadow tone" should say what Decision 7 does:
   the patch is darker than the shade it stands in, and never below `shadow_keep` of that shade.
   As written, a patch on a floor at the shadow tone could not be seen.
2. **Art bible, Section 4, the Spring wood row** (a proposal to the owner). Replace `#486058` as
   the Spring wood's shadow tone with the target under ruling 5, or mark it superseded, once
   ADR-0001's bake derives the real keep.
   - At that point, retake `lichen_grey_full_shadow_beside_spring_tone` with a broad shadow (a
     wall's or a wide caster's) beside the strip, not a sliver, and judge the real keep against
     the prose, not the old hex.
   - Look at the other regions' rows the same way. They were chosen for the same flat shadow.
3. **Picture fixtures.** The dark-bake line in `stamp.txt` should also give the darkest point
   with the patch at full, as the other stills give theirs, so a crush there is a figure and
   not an eye judgement.
4. **ADR-0002 Criterion 18's dark corridor.** Judge by eye, from the party's view, a figure with
   its patch in the darkest corner of an enclosed place at its real keep (down to 0.12), under
   the torch.
   - The patch must read as contact, not as a black hole.
   - The whole-pixel shortfall must show no ring.
   - Nothing may fall under the Enclosed ground tone toward black.
5. **Story 015.** My 017 note stands: the torch on a sunlit pale floor (Mortar at s 1) must not
   clip. This story's torch spot (strength 0.3, Lichen grey, s 0.5) does not clip, but it is not
   that case.
6. **ADR-0014 and the Figures epic.** My 018 note stands: keep a still of a real silhouette in
   shade on a floor at the place's shadow tone. With legs and a stance, more of the patch will
   show than round a box.

Art-director: SIGNED OFF (2026-12-14)
