# Evidence: place pipeline story 018, `gate_court`'s look

**Story**: `production/epics/place-pipeline/story-018-gate-court-look-signed-off.md`
**Drawn by**: `tests/picture/places_gate_court_picture.gd` (bakes gate court in a second engine process, as the owner bakes it, then draws it). Stills kept with `xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . -s tests/picture/places_gate_court_picture.gd -- --stills`.
**Renderer**: Godot 4.7.2, Compatibility (`gl_compatibility`) on Mesa llvmpipe, 960 by 540, 75-degree view, eye 1.6 m. `stamp.txt` beside this file holds the run's measured lines.
**What is drawn**: the baked cells and the portcullis part through the production shaders (`spatial_env_baked`, `spatial_fx_glow`), the manifest's haze figures, `shadow_keep` and sun, one sun from the render bridge with the bridge's own shadow look. No textures exist yet (story 029 and the kit stories bring them), so every surface but the portcullis is white under its baked light: these are clay stills. Since the third rework the portcullis is drawn with a timber stand-in tile (Ochre's role, one step under its ceiling). Values read lighter and flatter in hue than textured stone and earth will; the stills judge light, shade, haze and shape, not material.

**Resubmission (2026-12-14, story 018 rework under lead rulings 7 and 8).** All seven stills are retaken from the same eyes as the first submission (01 to 06 unchanged; 07 is new). What changed since the sign-off below was written:
- **Why the wall-foot line broke into ticks (05), and the fix.** A light sample that starts inside closed masonry or under the ground (a wall's sunk foot row, paving run in under a wall or the gatehouse) took black light. Nothing there is seen, but the triangles that cross a wall's foot interpolated that black up into the seen face and out into the seen paving, and the sun splits then cut those triangles diagonally, so the black reached the seen side in a V once per 0.5 m column: the serrated, dashed line. The light bake now finds such a corner (the ray straight up from it meets a face from behind) and gives it the light of the darkest open corner next to it on the same face. Where something meets the ground, the ground and the face now keep the shade they have there, with no black drawn into them. 12,411 of the place's corners are buried; 9,701 take a neighbour's light (the rest are sunk bottoms and sealed wall ends, never seen).
- **Foot rows.** Every curtain wall and the parapet now carry a vertex row 0.12 m above the ground or the walkway (the builder's `wall` call takes a foot row), so the light at a foot is sampled in the open. Before, the parapet's first row fell anywhere from just under the walkway to 0.13 m up with its top's height, and its foot was drawn from a buried row (the blotches in 04).
- **Parapet top.** It rises and falls over 0.35 m (was 0.15 m, the shared least); the walkway floor stays level. The walkway is now sampled in 0.5 m squares.
- **Gatehouse.** Each face is one lattice of vertices shared with its neighbours (the arch's points carried up to the crown, the arch's heights carried out to the corners, even 1 m columns from the crown to the top), so no part of a face meets another part at a seam: the two straight creases and the bright specks at their tops (02) are gone. The bend now fades out over 1.5 m from the passage room's box, so no bent face enters the passage. A second, shorter wave (three times the warp's frequency, 0.6 of its reach, twice as much up and down) is added, so the top and corners are uneven at the arrival's range. The bend no longer moves the foot row up or down. The court face stands 0.3 m proud of the curtain walls, and the two west walls run 1 m on into the gatehouse, so the joint is a closed step. The dashed dark dots down its edge (05) were the walls' black end faces seen through the slit of an open joint.

**Second resubmission (2026-12-14, story 018 second rework under lead rulings 18 to 20).** All seven stills retaken from the same eyes after a rebake. What changed:
- **The stepped edge in the vault (02, 07) is the portcullis, not a shadow.** Enlarged, its steps have pixel-hard vertical and horizontal edges, never a soft fade: they are the shut portcullis's stepped head (three timber rows over the leaf, `GATE_HEAD`), seen through the passage in the same flat dark clay tone as the shaded vault behind it. It shows in 02 and 07, where the gate is shut, and not in 05, where it is lifted. The cells do not cast the engine's shadow, so nothing else can draw a hard edge there. It is a real object's edge (Section 3), and on clay it reads like a shadow's. Texture (story 029, the kit) will tell timber from stone. Changing its shape is not this story's call.
- **The bake's sun split is finer where the sun's soft edge is narrow anyway.** Your reading of the cause was right for the bake: at 0.5 m an edge could jump from sun to shade (seen in a unit test). An edge whose `s` changes by more than `sun_share_step` (0.5) is now split until it is no longer than `sun_share_least` (0.0625 m), and no open edge in gate court jumps more than 0.5. The parapet's shadow on the walkway (04) is drawn as soft smudges that follow the parapet's rising and falling top; the fine streaks in 03's fall-off remain (advisory, `sun_rays`).
- **The gatehouse's court face stands 1 m proud** (was 0.3 m). Its return is now a continuous face from foot to top (02 left, about x 305; 03 about x 250 to 275; 05 and 07).
- **The place's shade is lifted.** The sky's light is raised at its own hue, (0.30, 0.33, 0.38) to (0.40, 0.44, 0.505). The sun is lowered by twice as much, (0.80, 0.76, 0.66) to (0.60, 0.54, 0.41), so sunlit open ground (sky plus half the sun at gate court's 30-degree pitch) keeps its colour per channel: (0.70, 0.71, 0.71). As a result the sun reads warmer on faces turned toward it. The bounce is unchanged.

**Third resubmission (2026-12-14, story 018 third rework under lead ruling 21).** All seven stills retaken from the same eyes after a rebake. What changed:
- **The portcullis's head follows the arch.** The stepped head (three narrowing timber rows, `GATE_HEAD`) is replaced by one leaf whose head follows the vault's curve 0.05 m inside it, at the vault's own angles. From the court its outline is the arch's.
- **It has its own timber tone.** The leaf is drawn with a timber stand-in tile (`assets/art/world/tiles/timber.png`: vertical boards, mean (168, 124, 51), Ochre one step under its ceiling), through the materials store's shared material for that texture. Every other surface is still white clay.
- Nothing else changed: the light figures, the walls and the gatehouse are as in the second resubmission.

## The seven stills (looked at, 2026-12-14, third resubmission)

| File | Eye | What it shows (looked at) |
|---|---|---|
| `01-arrival-eye-960x540.png` | The arrival placement, facing up the road | The gatehouse and curtain walls a blue-grey threshold mass on the rise, lighter than before; the gatehouse's lit south face a warm pale strip; in the arch the outer face of the shut portcullis reads as an ochre arched door. Its top dips and its corners lean. The rolling ground's shadows are soft. 1st-percentile luminance 77. |
| `02-gate-from-inside-960x540.png` | On the court, 13 m from the gatehouse, looking at the inner mouth | The gatehouse's court face, now 1 m proud: on the left (about x 305) its return is one shaded face from the foot to near the top; on the right (about x 605 to 620) a lit return. Inside the arch the shut portcullis is a dark warm-brown arched leaf with faint vertical boards (about x 440 to 520), its head following the arch a hand inside the vault; the vault and the right jamb show beside and above it in their cool grey. No stepped or square shape. The leaf draws about (26, 22, 14) against the vault's (51, 52, 53). The west wall's shadow over the south-west corner (left) is a lifted blue-grey. The north-west corner seam (about x 730) is unchanged (kit 041). |
| `03-court-from-stair-top-960x540.png` | At the stair's head, looking south-west over the court | The rampart's and east wall's shadows across the court, wide and soft, now a mid blue-grey rather than near charcoal. The gatehouse stands proud of the west wall with a clear return (about x 250 to 275). Faint streaks remain in the fall-off on the right (about x 800 to 900). |
| `04-walkway-960x540.png` | On the walkway near its west end, looking east | The parapet's shadow along the walkway's right half, soft, with smudges that follow its rising and falling top toward the far end (about x 600 to 700); no lattice-step dashes on enlargement. The walkway's open edge is still level (kit 044). |
| `05-doorway-haze-960x540.png` | On the court 7 m from the inner mouth, portcullis lifted | The passage a framed hole: vault and jambs charcoal, never black (1st percentile 35), the floor's sunlit band, the road pale beyond. No staircase in the vault. The proud face's edges are clean. No haze step at either mouth. |
| `06-figure-caster-960x540.png` | 6 m from the caster on the court, side-on to the sun | The capsule's shadow a blue-grey strip on the paving (102, 108, 122 against 168, 168, 168 beside it), the same family as the shaded east wall behind; its dark side (93, 101, 117). |
| `07-figure-at-shadow-edge-960x540.png` | The figure on the rampart's baked shadow's edge | The mover's shadow and the rampart's baked shadow read as one lifted tone. Measured: mover (87, 95, 107), baked (82, 89, 103), sunlit paving (160, 160, 156). The rampart's face (left) is a cool mid grey. Inside the arch the portcullis is the same round-headed brown leaf (about x 800 to 870, y 155 to 250), the vault's grey to its right; no staircase. |

## Measured (the picture test's checks, all passing: 47 checks)

- Every still draws at 960 by 540, not blank. Not flat: the smallest 5th to 95th spread is 02's, 127 to 213. Never black: the lowest 1st percentile is 32 (07, the portcullis's leaf; it was 35, 05).
- **Check 9, the shade's depth (new)**: in still 07 the rampart's full baked shadow on open paving draws (82, 89, 103), luminance 88.4, against sunlit paving (160, 160, 156), 159.9: 0.553 of it (per channel 0.512, 0.555, 0.658), inside 0.50 to 0.62. Seen failing on the old figures at 0.406 (61, 68, 78 against 164, 166, 162).
- Near air: 0.136 at 30 m. Doorway: the baked haze colour steps by 0.00 in 255 across every edge within 4 m of the passage.
- Caster (06): the ground in its shadow keeps 0.337, 0.382, 0.497 of the light beside it, its ground's `sun_keep` 0.2745, 0.3255, 0.4471.
- Still 07 (story 079's checks 7 and 8): the mover's shadow is lighter than the baked shadow by 5.6, 6.2, 4.4 in 255, never darker (ruling 1's 8). A full cut there draws (82.0, 89.9, 102.5), the baked shadow within 1. The dark side (85, 93, 107) is within 2.2 of the mover's shadow; its 1st percentile is 92.
- `shadow_keep` (0.2588, 0.3137, 0.4314), was (0.149, 0.1725, 0.2353); `shade_light` (0.20, 0.22, 0.2525).
- The darkest shade in each still, as 1st-percentile luminance over 07's sunlit paving: 01 0.46, 02 0.30, 03 0.37, 04 0.39, 05 0.22, 06 0.47, 07 0.20 (the timber leaf; 0.29 before it). Section 4's tones, as a share of Lichen grey's luminance: Sanctuary `#505860` 0.555, Enclosed ground `#283028` 0.29 (see the story's builder notes: read that way, the open court's recesses pass the Sanctuary tone).

## Known faults for the art-director to judge

- The portcullis (02, 07) is now the darkest surface in those frames: about 22 in 255 on its shaded court face, over the never-black floor of 20. Its tile's value (Ochre one step down) is a stand-in for the art-director to rule on; the full Ochre ceiling would be about 10 percent lighter.
- Clay stills; no wall-foot or corner deepening (kit 049); corner seams (kit 041); the walkway's open edge level (kit 044).
- Fine streaks in the soft fall-off of the baked shadows (03 right): `sun_rays`, advisory.
- The sun now reads warmer on sunlit faces (the gatehouse's south face in 01), a result of holding sunlit ground fixed while lifting the sky.

## Earlier submissions (kept as written)

## Story 079 (2026-12-14): stills 06 and 07 retaken

Place pipeline story 079 (ADR-0001 Decision 6 as revised 2026-12-14) changed the mover's shadow tone: each grounded corner now carries its own `sun_keep` in `CUSTOM1`, worked in the shader's light space, and the sun's cut darkens toward it. Gate court was rebaked and all seven stills were redrawn by the same run (`stamp.txt`); only 06 and 07 change in what they show, and they replace the 06 and 07 rows and the caster lines above. Looked at, 2026-12-14:
- **06**: the capsule's shadow on the open court is now a blue-grey strip of the same family as the shaded east wall behind it, no longer a pale grey. The ground in it keeps 0.217, 0.240, 0.302 of the light beside it (83, 89, 98 against 170, 172, 170); the ground's `sun_keep` there is 0.149, 0.1725, 0.2353. Its dark side draws (69, 75, 87).
- **07**: the figure's shadow on the sunlit paving and the rampart's baked shadow beside it now read as one tone, the mover's a little lighter. Measured on 0.5 m patches past both soft edges: mover (68, 75, 84), baked (61, 68, 78): the mover's lighter by 7.3, 6.8, 6.1 in 255, never darker. A full cut at the mover's patch, worked from the bake's `sun_keep` (0.1294, 0.1529, 0.2118), would draw (61.1, 67.4, 77.1), the baked shadow within 1; the remaining 7 in 255 is the engine's soft shadow not reaching full in the core of a 0.5 m figure's shadow (look c). Story 079 criterion 8 (within 4) is therefore open on a lead ruling. The figure's dark side, now drawn at the ground's `sun_keep`, is (63, 69, 82), within 5.5 of the mover's shadow; 1st-percentile luminance 69 in 255.
- `shadow_keep` is now 0.149, 0.1725, 0.2353 (the median `sun_keep` of open ground, was 0.635, 0.671, 0.729); `shade_light` 0.21, 0.231, 0.266 unchanged. The picture test passes 42 checks. Still 07 and `stamp.txt` are also kept in `production/qa/evidence/place-pipeline-story-079-shadow-tone-per-corner/`.

## art-director sign-off

Verdict: NOT SIGNED

Signed: not signed, art-director. Three of the five criteria fail (below); the story stays In Review.

Date: 2026-12-14

Notes (a failed sign-off names the kit story to fix; the story stays In Review):

**How these were judged.** All six PNGs were looked at whole, at 960 by 540, by eye. Figures marked "by eye" are my reading of the stills; the others are the picture test's (`stamp.txt`). These are clay stills: no texture exists yet (story 029 and the kit stories), so every surface is one white under its baked light. I judged light, shade, haze and shape only. Flatness that textured, toned stone and earth will break up is not counted against this story; flatness or faults that come from the light or the geometry are.

**What is right.** The sun's move works: at the arrival (01) the gatehouse is a dark threshold mass against the pale sky with its south face lit, the art bible's Entrance reading. Nothing goes black (lowest 1st percentile 37 in 255, still 04); the bounce lifts the vault (05), the stair's risers (03) and the shaded faces to a dark blue-grey. The near haze is inside Section 2's Near row (0.136 at 30 m). The walls' baked shadows across the court (03) are wide and soft. Still 04 reads as a layer above a layer below. I have no objection to lead rulings 1 to 4.

**1. Baked shade is darkest in recesses and where things meet the ground: FAIL.**
- Deep recesses pass: the passage's vault and jambs (05) are the darkest large area in the frame, dark grey and never black; the passage behind the portcullis (02) and the stair's treads (03) are dark.
- Inner corners fail. In 02 the north-west corner (right of frame, about x 735) is a thin dark vertical seam a few pixels wide, ragged along its length with small dark blobs, while both walls keep their mid-wall value right up to it. It reads as a crack in the model, not as shade gathering into a corner. The far corner in 03 (about x 465) is the same thin seam.
- Where things meet the ground the shade is a line, not a deepening. In 02 and 06 the walls meet the paving with a thin even dark line of centimetres, and each wall is as light at its foot as it is 1 m up. In 01 the gatehouse's shaded front is one flat blue-grey from top to foot. The art bible asks that shading "deepens toward the region's shadow tone in recesses and where things meet the ground" and that forms shade in gradients (Section 1 Principle 3; Section 4, the shadow tone; Section 6, Texture philosophy). A contact line alone does not meet that.
- Where the line is seen up close it is broken. In 05, 7 m from the gatehouse, the feet of the gatehouse and the curtain walls carry a serrated, dashed dark line (small dark ticks) across the whole frame: story 017's teeth made smaller, not gone. In 04 the parapet's foot on the walkway, toward its far end (about x 580 to 700), carries irregular dark blotches.
- Fix and owner. (a) Corner and foot darkening as a soft gradient: kit story 049's cavity term (inner corners darker than mid-wall by `cavity_min`, a wall's foot darker than 1 m up), with gate court rebaked under it. (b) The ragged corner seam: wall ends that meet as one closed joint, a corner built with its larger corner stones, belongs to kit story 041 (the kit contract and ashlar walls); after 041 and 049 a corner must show soft darkening, never a lone dark line. (c) The dashed foot line in 05 and the blotches in 04 are this place's: story 018 finds why the line under the gatehouse breaks into ticks and gives the parapet's foot on the walkway the same `FOOT_ROW` treatment the curtain walls have on the paving, before the stills are retaken. In the kit, a foot row for every piece belongs in story 041's contract (story 044 for the rampart).

**2. No hard-edged designed shadow: PASS.**
- Every baked shadow is a soft patch with no drawn edge and no designed shape: the west wall's shadow over the south-west corner (02, left), the rampart's and east wall's shadows across the court (03, about a metre of fall-off), the parapet's shadow along the walkway (04), the passage floor's shadow (05).
- Advisory, not a fail: in 03 the shadow's edge on the right of the court (about x 800 to 880) carries fine streaks across its fall-off, and the rampart's shadow edge has a small stepped notch (04, about x 480 to 560). They read as bake noise, not as a designed edge, and texture will hide some of it. If they still show over textured paving at story 066's look, the light bake's `sun_rays` (story 008's step) takes it; no kit story.

**3. Joints and tops are not dead straight: FAIL.**
- Passes: the gatehouse's top bows visibly (02) and leans (01); the curtain walls' tops wobble (02, 06).
- Fails: (a) The parapet's top and the walkway's open edge (04) run as ruled, level lines the full length of the frame. The rampart was moved sideways only so the walkway stays level for the walk; the walkway's floor must stay level, but the parapet's top and the outer edge can rise and fall without touching it. Section 3: "No long edge is dead straight and no wall top is dead level." (b) The gatehouse's court face (02) shows two dead-straight vertical creases (about x 430 and x 525) where the bend fades to nothing 1.5 m either side of the passage, so the face reads as three flat panels with ruled joints; small bright specks at the top of both creases look like cracks in the mesh. The same two straight verticals frame the arch in 05 (about x 385 and x 590), and a dashed row of dark dots runs down the gatehouse's left edge in 05 (about x 180). (c) The bend is one slow curve per piece, so at the arrival's range (01) the gatehouse's corners and tops read as straight lines tilted, not as worn. The look test got "crude, not geometric" with slow noise moving every solid vertex by up to about a third of a metre (Section 3).
- Fix and owner. The general rule (walls lean or bulge, no top edge dead straight or level, joints offset) is kit story 041's; the rampart's parapet is kit story 044's. For gate court now, story 018: the parapet's top takes a vertical wobble independent of the walkway's floor; the gatehouse's bend fades without leaving a straight crease; the specks and dots on the gatehouse's edges are found and closed; the bend carries a second, shorter wave so tops and corners read worn at the arrival's range.

**4. The doorway fades into its neighbour's haze without a step: PASS.**
- In 05 there is no line at either mouth on the passage's floor, walls or vault, and none at the inner mouth in 02; the bake's check finds 0.00 in 255 across every edge within 4 m of the passage.
- Said plainly: this passes by construction. Both rooms take the place's haze (story 017 ruling 4), so there is no fade to see, and at 7 to 15 m the haze is only 3 to 8 percent. The case the art bible cares about, a covered space's own dark haze meeting the day's over 4 m without a step (Section 2, "The place owns the light"), is not tested by this still. It must be judged at the first place with a covered room that takes its own haze (story 037's per-place haze; the sunken temple, story 062). For the lead: Section 2 names "a covered part" as enclosed, and a 12 m passage under a gatehouse is one, so the shared-air ruling should be looked at again when story 037 lands. Not a fault of this story.

**5. A figure-sized caster's shadow falls on the baked ground, and its dark side takes the shadow tone, never black: FAIL.**
- Passes: its shadow falls on the baked paving (06) in the capsule's own stretched shape with a soft edge; its dark side is never black (138, 142, 147).
- Fails: neither the shadow nor the dark side takes the place's shadow tone. In 06 the capsule's shadow (142, 146, 150 against 170, 172, 170 beside it) is a pale smudge, while the east wall's baked shade in the same frame, directly behind the figure, is far darker (by eye, about half as light). The capsule's dark side is nearly as light as the paving it stands on and reads as lit by a different light from the wall behind it. In 03 and 04 the walls' baked shadows on the same white paving read, by eye, at roughly 90 to 110 in 255 against about 175 in sun; the mover's shadow keeps about twice the light the baked shadow does. Section 2 ("Only movers move the shadows") asks for a mover's shadow "in the region's shadow tone" and for "one soft shadow language in the frame". This frame carries two.
- The capsule's body is a stand-in drawn through `spatial_env_baked` (ADR-0014's figure shader is not built), so its dark side's look is provisional. The shadow on the ground is not provisional: it is `shadow_keep`, the production path.

**The question asked: is a mover's shadow on the flat court, keeping about two thirds of the light (still 06), dark enough? No.**
- Next to the baked shadows on the same paving (03, 04) it reads at about half their depth. A mover walking out of the rampart's shadow into the sun would carry a shadow far paler than the one it just left, and a figure standing beside a wall's shadow would read as lit by another sun.
- The game leans on this shadow: Combat is carried by "mover shadows crossing still ground", and a held place is lit open "partly for this: open, evenly lit ground shows mover shadows best" (Section 2). A shadow that drops the paving by about 16 percent in display value does not announce anything.
- Story 008's own criterion wanted a mover's full shadow within 0.02 of the baked shadow; the spread warning (0.579) says the flat court misses it by a wide margin. Taking the lightest open-ground ratio of the whole place keeps "never darker than the baked shadow" true by making the shadow wrong almost everywhere else.
- The visual target: on the court, a mover's full shadow lands within a few steps in 255 of a wall's baked shadow on the same ground beside it, never darker, and a figure's dark side sits near the baked shade of the walls around it. How that is met (a ratio that follows the ground the shadow falls on, or one taken from the ground movers walk on) is a technical choice, not mine.
- Owner: not a kit story. It is ADR-0001 Decision 6's rule (lead ruling 5 says so): the technical-director revises it, then a new place-pipeline story changes story 008's `shadow_tones` step, checked against period-rendering story 019's bound. Story 049 cannot take it; its own criterion keeps `shadow_keep` unchanged on open ground. The figure's dark side follows the same fix plus ADR-0014's figure shader.

**Not criteria, noted.** The shaded faces are flat sheets (01); part of that is clay, part is the missing gradient of criterion 1, which story 049 answers. The window glow does not read in daylight; accepted under lead ruling 2.

**To re-submit.** Story 049 and the story 018 fixes under criteria 1 and 3 in, the `shadow_keep` rule revised, gate court rebaked, and all six stills retaken from the same eyes. Add a seventh still: the figure standing half in the rampart's baked shadow and half in sun on the court, so the mover's shadow and the baked shadow are seen side by side on the same paving. That still decides criterion 5.

## art-director sign-off (resubmission)

Verdict: NOT SIGNED

Signed: not signed, art-director. Criterion 2 now fails (the stepped shadow edge on the vault inside the arch, lead ruling 17, seen in 02 and 07). Criteria 1, 3, 4 and 5 pass for this story's share. The story stays In Review.

Date: 2026-12-14

Notes (a failed sign-off names the story to fix; the story stays In Review):

**How these were judged.** All seven PNGs in this folder were looked at whole, at 960 by 540, by eye, as they stand after story 079's rebake. Figures marked "by eye" are my reading of the stills; "measured" figures are the picture test's (`stamp.txt`, the Story 079 note above); figures marked "worked" are mine, worked from the measured ones. These are still clay stills: I judged light, shade, haze and shape, not material. Judged as known and routed by lead rulings, not counted against this story: soft corner and wall-foot darkening (kit story 049, ruling 10), corner seams (kit story 041, ruling 10), the walkway's open edge staying level (kit story 044, ruling 15), clay surfaces.

**What the rework fixed (looked at).** Every fault I sent back as story 018's own is gone. The wall feet in 05 meet the paving in a clean line, with no serrated or dashed ticks. The parapet's foot in 04 meets the walkway without blotches, and its top rises and falls along the whole frame. The gatehouse's court face in 02 is one continuous bent surface: no straight vertical creases beside the arch, no bright specks at the top. Its left edge in 05 (about x 160) is clean and leaning, with no row of dark dots. At the arrival (01) its top dips and rises and its corners lean unevenly, so the block no longer reads as a ruled box tilted. Still 07 was added as asked.

**1. Baked shade is darkest in recesses and where things meet the ground: PASS (this story's share).**
- Recesses: the passage's vault and jambs (05) are the darkest large area in the frame, dark charcoal grey, never black (measured 1st percentile 35 in 255). The passage behind the portcullis (02) is dark. The rampart's shaded court face (03, 07) is dark but not black.
- Where things meet the ground: no broken line, no ticks, no blotches (02, 04, 05, 06, 07). There is also no deepening at all at a wall's foot now, and the inside corners still carry the thin seam (02 about x 730; 06 about x 520, a short dark mark at the east wall's end). Both are known: the soft gradient is kit story 049's and the seam kit story 041's (ruling 10). Said plainly: the criterion as written is met in full only after story 049 lands; what this story could do at the foot, it has done.

**2. No hard-edged designed shadow: FAIL.**
- Passes: the walls' baked shadows on the court (02 left, 03, 07 lower left) and the parapet's on the walkway (04) are wide soft patches with no drawn edge; the passage floor's shadow (05) is soft.
- Fails: the shaded vault inside the arch carries a stepped edge (lead ruling 17). In 02 (inside the arch, from the crown down the left haunch, about x 440 to 500, y 215 to 270) and again in 07 (about x 820 to 875, y 145 to 220), the edge between the vault's lighter and darker parts is a staircase of five or six square steps, each about a hand's width on screen, by eye about 0.5 m on the vault. It is a hard-edged shape, regular and made-looking, and it sits in the arch: the threshold every view of this place composes toward (Section 3, "a lighter shape inside a darker frame"), seen from the court at 7 to 15 m. Section 4 and Section 6 rule that no shadow in the world's baked light has a drawn edge or a designed hard-edged shape, and Section 3 that only a real corner shows as an edge. It was not visible at this strength in the first submission; story 079's darker shade raised its contrast.
- Cause, by my reading (the technical-artist or the lead programmer confirms): the arch ring is close to the vault, so the sun's penumbra there is far narrower than the light bake's split edge (`sun_share_edge` 0.5 m), and `s` steps once per lattice square instead of fading. On open ground the occluder is far away and the penumbra wide, so the same step hides.
- Advisory, same cause by my reading: in 04 the parapet's shadow toward the far end (about x 590 to 700, y 265 to 330) carries a regular row of short dark dashes, one per lattice step, and the fine streaks in 03's shadow fall-off (about x 800 to 900) read more strongly under the darker shade. Neither alone would fail the criterion; they should go with the vault's fix.
- Owner: the light bake's sun split (story 008's steps 5 and 7), through a new place-pipeline story the lead writes: where the baked penumbra is narrower than the split edge, the edge must still be drawn as a soft fade, never in lattice steps (a finer split where `s` changes abruptly, or the sun's spread, is the technical choice). Gate court is then rebaked. It is a shared-bake fault, not this place's geometry; if the lead prefers a local fix first (a finer vault lattice in `place.gd`), that is this story's.

**3. Joints and tops are not dead straight: PASS (this story's share).**
- The gatehouse's top sags and rises (01, 02, 03, 05, 07), its faces bow and its corners lean, and its court face carries no ruled crease (02, 05). The parapet's top rises and falls along its length (04). The curtain walls' tops wobble (02, 06).
- Known, not counted: the walkway's open edge in 04 is still a ruled level line (kit story 044 or a later gate court pass, ruling 15). The right curtain wall's top at the arrival (01, about x 575 to 760) reads nearly straight at that range; it is within the kit's general wall rule (kit story 041), not a fail here.

**4. The doorway fades into its neighbour's haze without a step: PASS.**
- In 05 there is no line at either mouth on the passage's floor, sides or vault, and none at the inner mouth in 02 or 07; the bake's check finds 0.00 in 255 within 4 m of the passage. As before, this passes by construction (one shared haze, story 017 ruling 4); the covered-passage case is looked at again when story 037 lands (ruling 11).

**5. A figure-sized caster's shadow falls on the baked ground, and its dark side takes the shadow tone, never black: PASS.**
- 06: the capsule's shadow lies on the baked paving in its own stretched shape, a blue-grey strip of the same family as the east wall's shade behind it (measured 83, 89, 98 against the wall-side tones around it). It no longer reads as lit by another sun.
- 07: the mover's shadow on the sunlit paving and the rampart's baked shadow beside it read, by eye, as one tone: one soft shadow language in the frame (Section 2, "Only movers move the shadows"). Measured: mover (68, 75, 84) against baked (61, 68, 78), lighter by 6 to 7 in 255, never darker, inside story 079 ruling 1's 8. Side by side on clay, with sunlit paving between them, I cannot reliably see that gap; over textured stone it will not show. I accept ruling 1 and do not ask for the look's filter to be revisited.
- The dark side: measured (63, 69, 82) in 07 and (69, 75, 87) in 06, near the mover's shadow and the walls' shade, 1st percentile 69: never black. By eye the stand-in body reads as one even mid grey without a clear terminator; that is the stand-in drawn through `spatial_env_baked` and stays provisional until ADR-0014's figure shader draws a real figure.

**The proud gatehouse face (lead ruling 14): accepted in kind, not yet right in depth.**
- A gatehouse standing proud of its curtain is right for this world: it makes the threshold a mass and not a painted panel, and it closed the open joint that showed the walls' black ends (05's dots are gone).
- At 0.3 m it does not read as a projection. In 02 (about x 305, y 240 to 290) and 07 (about x 683 to 690, y 185 to 225) the return shows as an intermittent dark blot that stops short of both the foot and the wall's top, the same reading as the corner seam I faulted, not as a narrow face. In 03 (about x 250 to 275) and 05 (about x 790) it reads better, as a thin shaded return. By my reading the cause is that the step (0.3 m) is smaller than the walls' warp (`warp_reach` 0.34 m, `place.gd`), so the wall face bulges up to and past the return and the step comes and goes along its height.
- Direction: let the court face stand proud by about 1 m or more, so the return is wider than both warps together and reads as a continuous shaded face, the gatehouse as one block in front of the wall. Not a criterion fail on its own. Owner: this story (`GATE_PROUD` in `tools/places/gate_court/place.gd`), taken with the criterion 2 rework; if the lead defers it, the later gate court pass of ruling 15.

**The stepped edge of the shaded vault (lead ruling 17).** Judged under criterion 2 above: a fault, the reason this story is not signed. Owner: the light bake's sun split (story 008's steps), through a new place-pipeline story.

**Is the darker place shadow tone right for this world? Right in kind, too dark in depth.**
- Right in kind: one shadow language now holds (06, 07); the shade leans cool under a warm sun, as Section 4 asks of clear weather; the arrival's dark threshold frame (01) and the court's crossing shadows (03, 07) have the weight an entrance and a held place want. Story 079 did what it was asked: the mover now matches the bake. Do not go back to a place-wide 0.64.
- Too dark in depth. The depth is the bake's, not 079's: the bake's open-ground shade keeps only about 0.13 to 0.24 of the sunlit light, and the keep follows it. Worked from the measured 07 patches on clay, the court's full cast shadow sits at about 0.38, 0.40, 0.47 of the sunlit value in display (61, 66, 76 against 162, 164, 161). Section 4's shadow tones, the deepest shade as seen on Lichen grey (`#98A088`), sit at about 0.47 to 0.82 of Lichen grey's value for every open-air region (Sanctuary `#505860` 0.53, 0.55, 0.71; Winter pass `#485870` 0.47, 0.55, 0.82); only Enclosed ground (`#283028`, about 0.26 to 0.30) is darker. So the court's open-ground cast shadow, which Section 4 says shades open surfaces "part of the way", is already darker than any open-air region's deepest shade. On Lichen grey it would draw about (58, 64, 64) (worked), against Sanctuary's (80, 88, 96), and recesses must go deeper still, toward the never-black floor of 20 in 255.
- That is not this world. The held place is "the most evenly and brightly lit ground in its region" (Section 2); the owner's fidelity ruling makes overcast the default sky; the spirit the owner names (Ico, Shadow of the Colossus, Dark Souls 1's open ground) keeps its shade airy and lifted, never inky. The look now is a hard clear-noon photograph.
- Visual target: on open ground in full sun, a full cast shadow at about half to three fifths of the sunlit value in display (on clay, roughly 85 to 100 in 255 against about 162; worked), with the cool lean kept; recesses and wall feet deeper, reaching the region's Section 4 tone at their darkest and never past it. Because the keep is per corner, lifting the baked shade lifts the mover's shadow with it and one language holds.
- Owner: not a fail of this story's criteria and it does not hold the sign-off. It is the sky-to-sun balance of the light bake (`sky_red`, `sky_green`, `sky_blue` 0.30, 0.33, 0.38 against `sun_*` 0.80, 0.76, 0.66, story 008's shared figures), and per place, place-pipeline story 037 (per-place sky and sun, which story 079 names as out of its scope). It must land before textures (story 029, the kit stories), because on textured stone the present depth falls close to the never-black floor.
- The shade patch under cover (story 079 ruling 2): not seen in any still (no figure stands under cover), so judged on figures only. Worked: a full patch at `shadow_keep` (0.149 red) over the passage floor's shade on clay (about 60 in 255) draws about 19 in 255, under the never-black floor, and lower on Lichen grey. The target: under cover the patch is a soft pool darker than the baked shade around it and never under 20 in 255 on the darkest surface. Owner: ADR-0014 Decisions 7 and 9 and ADR-0002 Decision 7's patch term, through a story the technical director writes; not story 018's.

**Remaining faults and owners.**
- Stepped shadow edge on the vault (02, 07), with the dashes in 04 and the streaks in 03: a new place-pipeline story on story 008's sun split; gate court rebaked. Blocks this story (criterion 2).
- The gatehouse's proud return reading as a blot (02, 07): story 018 (`GATE_PROUD`), with the rework; or the later gate court pass of ruling 15.
- No deepening at the walls' feet; corners not darker than mid-wall: kit story 049 (ruling 10).
- Thin dark seams at inside corners (02 about x 730, 06 about x 520): kit story 041 (ruling 10).
- The walkway's open edge level and ruled (04): kit story 044 or a later gate court pass (ruling 15).
- The place's shade too dark for this world (all stills): the light bake's sky-to-sun figures (story 008's) and place-pipeline story 037. Does not block this story.
- The shade patch under cover too dark (not in a still): ADR-0014 and ADR-0002 Decision 7, through the technical director. Does not block this story.
- The stand-in caster's body (06, 07): ADR-0014's figure shader. Provisional; does not block.

**To re-submit.** The vault's stepped edge drawn as a soft fade (the sun split story in, gate court rebaked), the gatehouse's return widened if the lead takes it now, and all seven stills retaken from the same eyes. Criterion 2 is judged again on 02, 04, 05 and 07; criteria 1, 3, 4 and 5 stand as passed here unless the retake changes what they show. If the shade is lifted before then, every still changes and all five criteria are judged again on the new set.

## art-director sign-off (second resubmission)

Verdict:

Signed:

Date:

Notes:

## art-director sign-off (third resubmission)

Verdict: SIGNED

Signed: art-director. All five criteria pass for this story's share. Kit and later stories own the open items (listed below), and lead rulings 10, 11, 15 and 27 already route them, so none blocks this story.

Date: 2026-12-14

Notes:

**How these were judged.** I looked at all seven PNGs whole, at 960 by 540, by eye. Figures marked "by eye" are my reading of the stills. "Measured" figures come from the picture test (`stamp.txt`, the Measured list above). "Worked" figures are mine, worked from the measured ones or from the art bible's hexes. The second resubmission was never judged (ruling 28), and the shade lift changed every still. As my last sign-off said would happen in that case, I judged all five criteria again on this set and did not carry the earlier passes over. These are still clay stand-ins, with one timber tile on the portcullis. I judged shape, light and tone, not texture finish. The following are known, routed by lead rulings and not counted against this story: soft wall-foot and corner darkening (kit story 049, ruling 10), inside-corner seams (kit story 041, ruling 10), the walkway's level open edge (kit story 044, ruling 15), the covered passage's shared haze (story 037, ruling 11) and the gate's outline check (ruling 27).

**1. Baked shade is darkest in recesses and where things meet the ground: PASS (this story's share).**
- Recesses. The passage's vault and jambs in 05 (about x 380 to 610, y 100 to 355) are the darkest large area in the frame: charcoal with a cool lean, never black (measured 1st percentile 35). The shut leaf in 02 and 07 is the darkest surface in those frames, at 22 to 32 in 255, over the floor of 20 (see answer 4). The rampart's shaded face (07 left, x 0 to 470) and the stair side (03 left) are a lifted mid blue-grey and are darker than any open ground near them.
- Where things meet the ground: no ticks, blotches or broken lines in 02, 04, 05, 06 or 07. As before, a wall's foot does not deepen yet, and the inside corners carry a short dark seam (02 about x 730, y 215 to 250; 06 about x 520, y 190 to 235; 07 about x 505, y 165 to 240; 07 about x 683 to 690, y 185 to 225, where the proud return meets the west wall; 03 about x 270, y 235 to 250). These are known and belong to stories 049 and 041. The criterion is fully met only after story 049 lands.
- Advisory, depth. The deepest 1 percent of 05 (0.22 of sunlit paving) is a little past Enclosed ground's share (about 0.26 to 0.30; see answer 3). By eye it reads as charcoal, not a hole. The fix is the passage's own dark haze at the Enclosed tone (story 037, ruling 11), which lifts its darkest surfaces toward that tone. Not a fail here.

**2. No hard-edged designed shadow: PASS.**
- 02 and 07, the reason for the last two refusals: the staircase is gone (answer 1).
- Every baked shadow is a soft patch with no drawn edge. The west wall's shadow in 02 (x 0 to 300, y 200 to 340) is soft. So are the rampart's and east wall's shadows across the court in 03, which are wide with about a metre of fall-off. The parapet's shadow along the walkway in 04 (x 560 to 760) is soft, with smudges that follow its wobbling top and no lattice dashes. The passage floor's shade in 05 is soft, and so is the rampart's shadow under the figure in 07.
- Advisory, not a fail. The fine streaks in 03's fall-off (about x 800 to 900, y 300 to 540) remain (`sun_rays`), as before. Two small patterns read, by eye, as geometry rather than shade, though I have not checked either against the layout: the short pale horizontal lines at the walkway's far end in 04 (about x 583 to 605, y 225 to 250) look like the stair's tread edges, and the serrated strip at the bottom of 03 (about x 245 to 300, y 505 to 540) looks like the stair's nosings under the eye. If either turns out to be shade, it goes with the `sun_rays` advisory.

**3. Joints and tops are not dead straight: PASS (this story's share).**
- The gatehouse's top sags and rises, and its corners lean in 01 (x 425 to 585, y 140 to 275), 02, 03 and 05. Its court face is one bent surface with no ruled crease. The parapet's top rises and falls in 04 (right, x 640 to 960). The curtain walls' tops wobble (02, 06).
- The proud return now reads as a narrow face rather than a blot: 02 about x 303 to 315, foot to near the top; 03 about x 247 to 275, foot to top. In 07 its edge shows only the corner seam noted under criterion 1.
- The new leaf is not warped, but its visible outline is the arch's own. Its head sits 0.05 m inside the vault, and no gap or ruled line shows between them in 01, 02 or 07. A shape check of the outline against the arch is owed to a later pass (ruling 27).
- Known, not counted: the walkway's level open edge in 04 (story 044); the right curtain wall's top reads nearly straight at the arrival in 01 (x 575 to 760, y 190 to 205), which falls under kit story 041's general wall rule.

**4. The doorway fades into its neighbour's haze without a step: PASS.**
- In 05 there is no line at either mouth on the passage's floor, sides or vault, and none at the inner mouth in 02 or 07 (measured: 0.00 in 255 within 4 m). As before, this passes by construction because the two rooms share one haze. The covered-passage case is judged when story 037 lands (ruling 11).

**5. A figure-sized caster's shadow falls on the baked ground, and its dark side takes the shadow tone, never black: PASS.**
- 06: the capsule's shadow (x 365 to 550, y 298 to 308) lies on the baked paving in its own stretched shape, with a soft edge. It is a blue-grey of the same family as the shaded east wall behind it (measured 102, 108, 122 against 168 beside it). The dark side is measured at (93, 101, 117).
- 07: the mover's shadow (x 460 to 610, y 293 to 307) and the rampart's baked shadow read as one lifted tone, one soft shadow language. Measured: mover (87, 95, 107) against baked (82, 89, 103), lighter by 5.6, 6.2 and 4.4, never darker, inside story 079 ruling 1's 8. I cannot see the gap by eye. The dark side is measured at (85, 93, 107), within 2.2 of the mover's shadow. The body stays provisional until ADR-0014's figure shader exists.

**The lead's questions.**

1. **Criterion 2 on stills 02 and 07, after the round head and the timber tile: it passes.**
   - In 02 the shut leaf (about x 437 to 485, y 225 to 310) is a warm dark-brown arched door with faint vertical boards. Its head follows the arch's curve a hand inside the vault, and it has no stepped or square shape.
   - The vault and right jamb beside it (x 485 to 535) keep their cool grey. The diagonal shade on the right haunch (about x 495 to 530, y 215 to 300) is a soft band with no drawn edge.
   - The one hard line is the vertical where the leaf meets the jamb (02 about x 485; 07 about x 870). That is a real object's edge, which Section 3 allows.
   - In 07 the leaf (about x 805 to 870, y 155 to 250) is round-headed with visible boards, and the vault to its right (x 870 to 950) fades softly.
   - At the arrival (01, x 462 to 500, y 220 to 272) the outer face reads at once as an ochre arched door inside the shaded gatehouse. That is a warm made thing at the threshold, where the arrival should pull the eye (Section 4: Ochre is "the colour of made things").
   - Ruling 21's reason holds: the warm hue is what separates timber from shade on clay. It also gives the right reading of state. A shut gate is a dark closed shape inside the sunlit court face (02). A lifted gate is the lit road inside a dark frame (05), Section 3's "lighter shape inside a darker frame".

2. **Ruling 23, the warmer sun on sun-facing walls: accepted.**
   - A clear region is "a warm key over cool shadow", and "the key is only ever a pale tint" (Section 4). By eye the sun-facing faces are a pale cream, never yellow or orange: 01's south face (about x 548 to 583, y 145 to 270), 02's court face, 06's left wall and 07's far wall. The shade against them is clearly cool.
   - Worked roughly from the knobs: a face square to the sun's bearing takes red over blue of about 1.1 to 1.15 in light, about 1.05 to 1.07 in display. That is a tint, not a colour.
   - Holding the sunlit ground neutral at (0.70, 0.71, 0.71) is what makes the walls show the warmth. That is acceptable: the warm-over-cool opposition reads between the walls and the shade.
   - Two things to watch, not faults. (a) At the kit look (story 029 and the kit stories), Mortar is already warm, so it will lean further on sun-facing faces. It must stay a pale cream, never reading as Ochre. (b) If story 037 gives gate court an overcast or other region, the opposition flips (cool key, warm shade) and these figures are retuned there.

3. **Ruling 24, how the region tones are measured, and gate court's region.**
   - **The measure is a share, not an absolute display value.** A shadow tone is "as seen on Lichen grey": it is the display colour a Lichen grey surface takes at that shade when the same surface in the region's full sun displays as Lichen grey `#98A088`. So the tone is measured per channel, in display values, as a share of the same surface's value in full sun on open ground. Samples are taken past the soft edges, as check 9 does.
   - Display values follow close to a power of light, so the share barely depends on albedo. It can be measured on white clay now and still holds on textured stone and timber later. A luminance share, like check 9's 0.553, is a fair summary. The per-channel figures carry the cool lean, so they govern.
   - The shares are: Sanctuary `#505860` 0.53, 0.55, 0.71 (luminance about 0.555); Enclosed ground `#283028` about 0.26, 0.30, 0.29.
   - The one absolute figure is the never-black floor: 20 in 255 on the darkest surface in a frame.
   - **Region: read it as Sanctuary, with the passage as Enclosed ground. The builder's reading is right.** Gate court's light (a clear warm sun over cool sky shade, the sun 30 degrees up) matches only the Sanctuary row: clear, early evening. Section 2 ("The place owns the light") names "a covered part" as an enclosed place whose shade is the Enclosed ground row, and the 12 m passage under the gatehouse is a covered part.
   - Which region gate court stands in on the world's map is for the epic and the owner, not me. If it is placed elsewhere, its sky, sun, haze and tone change through story 037, and these stills are judged again.
   - **A conflict I made, and how I propose to close it.** My resubmission target asked for two things that cannot both hold: a full open-ground cast shadow at "half to three fifths" of sunlit, and open-air recesses deeper than that yet never past the Sanctuary tone, which itself sits at 0.55. Measured now, the cast shadow is at the tone: 0.512, 0.555, 0.658 against 0.53, 0.55, 0.71, within 0.05 per channel. By eye that depth is right for this world, so I would not lift the open shade again (ruling 20).
   - The art bible already records that the shadow-tone hexes "were chosen for flat cast shadow" and "need a look against the first lit scene" (Section 4, Recorded). Gate court is that look. My proposal for the owner, as a Section 4 amendment that I have not made here:
     - In open air, a region's tone is the full cast shadow on open ground.
     - Open-air recesses, wall feet and inside corners go deeper through story 049's cavity term, by about a fifth at most (about 0.45 share for the Sanctuary).
     - Covered parts go toward the Enclosed ground tone at their darkest.
     - Nothing goes under 20 in 255.
   - This sign-off does not depend on that amendment: the story's criteria name no tone figure.

4. **Ruling 26, the gate's shaded court face at about 22 in 255: accept the tile as it is, Ochre one step under its ceiling. Neither fix is needed now.**
   - A lighter timber is not open. Ochre's hex is a ceiling: "surface ramps step down from them, and only Ember and effects may be stronger" (Section 4). Timber lighter than Ochre breaks that rule and drifts toward kept Mortar stone.
   - Ochre at its full ceiling is allowed but buys only about 10 percent, roughly 2 to 3 in 255 on that face. The reading would not change.
   - The low value is albedo, not shade. By the share measure in answer 3, the leaf's shade is the passage's. It is darker than the vault only because white clay stands in for stone. Worked from the hexes, Ochre's relative luminance is about 0.28 and Lichen grey's about 0.34, so on textured stone the vault drops to sit just above the leaf, as the builder notes.
   - By eye it reads as a door, not a hole: warm hue and boards in 02, plain in 07 and 01.
   - It passes the floor of 20 with 2 in 255 to spare, so it is the first surface to watch. If a later light change takes the leaf's shaded face under 20, the first lever is the passage's light: its own dark haze at the Enclosed tone (story 037), or the cover patch (ADR-0014, ruling 19). The second lever is the tile at Ochre's full ceiling. The light changes I mean include story 037's passage haze, the cover patch, and textured stone changing the bounce. A timber lighter than Ochre is never the fix.

**Open items and owners (none blocks this story).**
- No deepening at wall feet; corners not darker than mid-wall: kit story 049 (ruling 10).
- Short dark seams at inside corners (02, 03, 06, 07, listed under criterion 1): kit story 041 (ruling 10).
- The walkway's level open edge (04): kit story 044 or a later gate court pass (ruling 15).
- The passage's deepest 1 percent a little past Enclosed ground's share (05), and the shared haze in a covered passage: story 037 (ruling 11).
- Fine streaks in 03's fall-off: `sun_rays`, advisory.
- The gate's outline checked against the arch: a later pass (ruling 27).
- The stand-in caster's body: ADR-0014's figure shader.
- Section 4's shadow-tone amendment (answer 3): proposed for the owner. Not made here.

Stills replaced 2026-12-14 on story 087's art director sign-off (ruling 35, creative director ruling 57).
Stills 03 and 04 replaced 2026-12-14 on story 088's art director sign-off (story 087 ruling 35).
Still 04 replaced 2026-12-15 on story 054 (lead ruling 9): the walkway's new lever stands in its view. Old and new differ by more than 1 in 255 in 77 pixels, all in the box (615, 213) to (649, 232) around the lever; every other pixel is within 1.

## Re-signed 2026-12-19 (place pipeline story 093, lead ruling 13)

`04-walkway`, `06-figure-caster` and `07-figure-at-shadow-edge` were retaken after the light bake's bury test was fixed. 68, 154 and 46 pixels moved by more than 1 in 255, all along the foot of a wall. The stills they replace are kept in `production/qa/evidence/place-pipeline-story-093-bury-test/before/`.
