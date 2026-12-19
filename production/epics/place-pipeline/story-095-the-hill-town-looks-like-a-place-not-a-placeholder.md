# Story 095: The hill town looks like a place, not a placeholder

> **Epic**: Place pipeline
> **Status**: Done
> **Layer**: Foundation (`tools/place/`, `tools/art/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-19

## Context

The owner on 2026-12-19, of `hill_town`'s frames: "These last two Screenshots Look like very placeholder." They are right. The town wall's rubble runs draw as flat grey slabs; the houses are plain white boxes on blank plinths, black inside; the hill is a smooth green dome with nothing on it; the sky is flat and the light even. The first pass of story 058 built structure only. This story brings the look forward, ahead of 058's passes B and C, so the owner sees a place.

Art bible: dark fantasy, worn and weathered, one masonry in many seasons, haze and distance doing the mood. The town must stay original: no recreation of any existing game's look.

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path.

---

## Acceptance Criteria

- [x] **GIVEN** the town wall seen from the road at 20 m, **THEN** its coursed stones and mortar joints read, not a flat slab, and its top is not a ruler line.
- [x] **GIVEN** a street inside, **THEN** the house walls read as weathered plaster or stone with timber, varied in tone from house to house, and no house stands on a blank plinth taller than a step without a visible stair or stone base.
- [x] **GIVEN** the hill outside and inside the wall, **THEN** it carries trees, rocks and ground cover in clusters, never on a road, a lot or in a gate.
- [x] **GIVEN** any of the frames, **THEN** the sky and haze set a mood (a preset other than the flat default), with far ridge layers behind the town.
- [x] **GIVEN** the bake, **THEN** it is clean, `hill_town_test.gd` passes, and the worst eye stays within 220,000 primitives.

---

## Lead rulings (2026-12-19, at start)

1. **One builder, a hard cap**, by the owner's word on usage. What is not done by the cap is listed, not rushed.
2. **Biggest win first:** (a) wall and house surfaces, (b) haze preset, sky and far layers, (c) trees, rocks and cover, (d) plinths. Stop after the step the cap reaches.
3. **Textures are drawn by scripts in `tools/art/`**, never fetched. A new plaster or wall-stone tile follows `ground_tiles.py`'s way.
4. **Kit changes keep every other place's bytes** unless the change is a texture or material swap the place did not opt into; a kit-wide look change is allowed only if every existing test and kept picture still passes, and any picture that moves is named with the reason, not re-pinned silently.
5. **Mood:** pick from the haze presets by frame, and say why. Original look only.
6. **Evidence:** four 960x540 frames in `production/qa/evidence/place-pipeline-story-095-hill-town-look/`: the lower gate from the road, a street inside, over the town from the hill above, and the wall's foot outside. Each before (from story 058's interim frames) and after. The builder reads them and says plainly what still looks placeholder.

## Lead rulings (2026-12-19, at close)

7. **Surfaces:** `tools/art/wall_tiles.py` draws five tiles (rubble wall, three plasters, roof slab). The wall reads as coursed stone with merlons along its top. Houses take one of three plasters by lot. `house.gd` takes an optional `slab_tile`; a place that does not pass it lays the same bytes as before, so no other place moved.
8. **Mood:** `lilac_valley`, picked because its cool lilac haze softens the far ridges into layers and keeps the dark-fantasy tone without going grey-flat. Four far layers in `look.far_layers`; `east_peaks` sits at 820 m, since at 900 m it reached 924 m, past the sky's 861 m dome.
9. **Trees are broadleaf only.** Birch is left out for the known birch bark-mark crack (two iron-tiled bark quads 5 mm apart); it is a follow-up, not hidden.
10. **Rocks are boulders, and a rock whose top stands less than `rock_clear` above the ground around it is skipped**, so the world measure finds no riser from rocks on slopes.
11. **Evidence:** before (story 058's interim frames) and after, in `production/qa/evidence/place-pipeline-story-095-hill-town-look/`.
12. **What still looks placeholder, plainly:** the growth is sparse; the slopes outside the wall and the lawns inside read as bare grass. Ground cover is barely visible. The street's far end is empty. These go to the look stories 063 to 067, not this one.
13. **Primitives:** the verify's culling check reads the worst eye at 183,104 of the 220,000 this story allows (154 draw calls). Full verify: 4598 tests, all checks 0.
