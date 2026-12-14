# Story 082: A figure in the passage: the shade patch under cover draws at least 20 in 255, checked in a gate court picture before anything changes

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, the gate court picture test)
> **Type**: Visual/Feel
> **Estimate**: S (M if the patch is under 20 and the light under cover must change)
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: Not started (written by the producer 2026-12-14 from the technical director's rulings)

## Context

Follow-up to story 018 lead ruling 19, ruled in ADR-0002 amendment 2026-12-14 (fourth), "The floor under cover". The art-director worked the shade patch under cover on gate court's passage floor at about 19 in 255 (a full patch at `shadow_keep` over the passage floor's shade on clay; `evidence.md` of story 018, "not seen in any still (no figure stands under cover), so judged on figures only"), under the art bible's never-black floor of 20.

The technical director ruled:
- The floor binds the patch as it binds every pixel. **No clamp in the shader**. ADR-0014 Decisions 7 and 9 stand: under cover the patch is darker than the baked shade on purpose.
- The 19 was worked before story 018's shade lift (ruling 23: sky times 1.33, `shadow_keep` up to 0.26, 0.31, 0.43). Worked again: the same patch now draws about 24 (if the passage's light is mostly the bounce) to 28 (if it is sky). **It is measured again, by a picture check of a figure standing in the passage (1st percentile of the patch, at least 20), before anything changes.**
- Where it is under 20, the order is the art-director's (story 018 ruling 32): **the light under cover first** (story 037's per-place presets, or the bake's light in that room), **then the tile's value** (for the portcullis's timber, Ochre at its full value `#B88838`, never a lighter timber); never a lighter patch by hand.

Story 018 is signed; this story adds an eighth eye and a check. It changes the look only if the check fails.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in. The visual target is the art bible's Section 4 never-black floor (20 in 255, the one absolute figure; story 018 ruling 30).
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path, Decision 7, amendment 2026-12-14 (fourth); ADR-0001 Decision 6 and amendment 2026-12-14 (d); ADR-0014 Decisions 7 and 9 (cited only; Proposed, nothing of it is built here)
**ADR Decision Summary**: The patch under cover multiplies by `shadow_keep`, darker than the baked shade on purpose, with no clamp; the never-black floor of 20 binds it; it is measured by a picture check of a figure in the passage; if under 20, light under cover first, then the tile's value.
**ADR Version**: ADR-0002 amended 2026-12-14 (fourth); ADR-0001 accepted 2026-12-14, amended 2026-12-14 (d)
**ADR status check**: ADR-0002 and ADR-0001 Accepted. The check uses the stand-in figure and the `mover_feet` patch already in the ground shader (story 018, story 079), not ADR-0014's figure shader. Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: stills under `xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . -s tests/picture/places_gate_court_picture.gd -- --stills`, as story 018's third rework ran them; Compatibility renderer.

**Control Manifest Rules (Foundation, places; Rendering (ADR-0002))**:
- Forbidden: never darken a point past its keep (the patch and skirt included). (ADR-0002 Guidelines)
- Required: `shadow_keep` is never typed into a scene or a knob. (ADR-0002 Guidelines)
- Required: baked output is never edited by hand. (ADR-0001 D10)

---

## Acceptance Criteria

- [ ] **GIVEN** gate court and the stand-in figure standing on the passage floor (under cover, `s` 0), its feet in `mover_feet` so the ground shader draws its full patch, **WHEN** an eighth still is drawn at 960 by 540, **THEN** it is retained, and the picture check reads the 1st-percentile display luminance of the patch's full core (past its soft edge) and records it with the patch's mean and the baked shade beside it.
- [ ] **GIVEN** that figure, **THEN** the check passes when the 1st percentile is at least 20 in 255, and is seen failing first on a planted fault (for example the patch drawn at half `shadow_keep`), naming the still and the value.
- [ ] **GIVEN** the 1st percentile at least 20, **THEN** nothing else changes: story 018's seven stills are untouched and the art-director looks at the eighth still and signs it in this story's `evidence.md`.
- [ ] **GIVEN** the 1st percentile under 20, **THEN** the fix follows the art-director's order, recorded step by step: first the light under cover (story 037's per-place preset for gate court, or the bake's light in the passage room), re-measured; only if still under 20, the tile's value (the timber at Ochre's full `#B88838`, never a lighter timber); never a lighter patch, a clamp or a hand edit. The seven stills are retaken and the art-director re-signs them with the eighth.
- [ ] **GIVEN** story 081's report line for gate court's passage (the floor under cover on paper), **THEN** the measured figure and the paper figure are recorded side by side; if they disagree by more than 2 in 255 the builder names why.

---

## Implementation Notes

- The stand-in figure, `_figure(feet)` and `_patch_mean` already exist in `tests/picture/places_gate_court_picture.gd` (stories 018, 079). The passage's width is the layout knob `passage_width`.
- The patch is `mix(vec3(1.0), shadow_keep, v_patch)` in `src/render/shaders/env_ground_light.gdshaderinc` (ADR-0002 amendment (fourth): only the sun's cut reads the corner's keep; the patch keeps `shadow_keep`).
- The portcullis leaf drew about 22 in 255 on its shaded court face (story 018 third rework); ruling 32 makes it "the first surface to watch". Any light change here must keep it at or over 20.
- The second lever, the tile, applies to tiled surfaces only. If the darkest patch is on untiled clay and the light change is not enough, stop and return it to the art-director; do not invent a third lever.

---

## Out of Scope

- ADR-0014's figure shader and its form term (story 083, Blocked).
- A clamp in the shader (ruled out).
- Other places (story 081's report line warns for them on paper).

---

## Files

- `tests/picture/places_gate_court_picture.gd` (the eighth eye and its check)
- `production/qa/evidence/place-pipeline-story-082-figure-in-the-passage/` (the eighth still, `stamp.txt`, `evidence.md` with the art-director's sign-off)
- only if under 20: `tools/places/gate_court/` or story 037's preset data, and `assets/art/world/tiles/timber.png`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: the eighth still retained in `production/qa/evidence/place-pipeline-story-082-figure-in-the-passage/` with the art-director's sign-off in its `evidence.md`; `bash tests/picture/run_picture.sh places_gate_court` passing with the new check, seen failing on the planted fault.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-018-gate-court-look-signed-off.md` (Done), `story-079-shadow-tone-per-corner.md` (Complete)
- Depends on (the comparison criterion only): `production/epics/place-pipeline/story-081-report-route-reach-job-frames-and-floor-under-cover.md`
- Depends on (only if under 20 and the preset is the lever): `production/epics/place-pipeline/story-037-painted-sky-and-per-place-haze.md` (Ready, not built)
- Unlocks: none

## Lead note from story 081 (2026-12-14)

Story 081's floor-under-cover line now reports gate court's passage floor under cover at **2.6 in 255 darkest** (red, at (40.00, 0.00, 29.00)), median 8.5, over 294 corners, against ADR-0020's worked 24 to 28. The bake gives the passage floor about a tenth to a quarter of the sky's light. Read this first, and bring it to the technical director and art director with this story's picture before anything changes. This story also takes 081's ruling 4: leave out corners under another solid walkable surface (the ground under the paving), which clears the `outside` warning at 1.3 in 255. Then take both floor warnings out of `gate_court_walk_test.gd`'s `LISTED_WARNINGS` if they clear.
