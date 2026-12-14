# Story 070: The kingdom layout places every place, and each place shown across a fold is baked as a far form from its open-air exterior, simplified on a distance grid and put in the world picture or the far picture

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Pillar 1's regions are separate places, so what is seen across a fold of another place is not loaded; it is shown by that place's far form. `assets/places/kingdom.tscn` (committed, moved by the owner like any layout) holds one anchor a place: where its origin stands in the kingdom and its turn about the vertical. Each layout root lists the places it shows in `far_places`. The far form is the other place's opaque open-air builder triangles, welded and simplified by vertex clustering. The art director's five conditions govern how it looks: conditions 1 to 3 are story 071's, 4 and 5 period rendering story 035's.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 4 (the kingdom layout, what a far form is, the two layers, budgets); ADR-0008 amendment 2026-12-14
**ADR Decision Summary**: ADR-0020 Decision 4: the held place is drawn whole to its baked `view_far` (longest step-3 ray plus 5 percent, 300 to 4,000 m); other places are far forms, placed by `assets/places/kingdom.tscn` and each layout root's `far_places`, simplified by vertex clustering on `far_form_grid`, at most `far_form_triangles_max` (20,000) each and `far_forms_max` (16) a place, under the art director's five conditions; a form nearer than the held `view_far` is drawn in the world picture, else in a second far picture with its own `World3D`, camera and depth range, at most `far_reach` (8,000 m).
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14)
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; every engine name ADR-0020 uses was found in the 4.7.2 class reference (its Engine Compatibility); check any other name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places; ADR-0020 Guidelines until the manifest carries them)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Required: the bake writes the pieces, the table, the route graph and the far forms on every bake, and reuses the table only when Decision 2's hash is unchanged. (ADR-0020 Guidelines)
- Required: every count of Decision 8 is checked by the bake or by a unit test; none is waived for one place. (ADR-0020 Guidelines)
- Required: a far form has no visibility range; only the table hides it. (ADR-0020 D4)

---

## Acceptance Criteria

- [ ] **GIVEN** `kingdom.tscn` with three anchors, **WHEN** the bake reads it, **THEN** each place's transform in the kingdom is read by name, a place in `far_places` with no anchor fails the bake naming it, and the bake never writes `kingdom.tscn`.
- [ ] **GIVEN** place A listing B in `far_places` and B not listing A, **THEN** the bake warns naming both ("Sightlines run both ways").
- [ ] **GIVEN** a source exterior, **THEN** the far form holds only its opaque open-air triangles, welded and clustered on `far_form_grid` (2 m at 1,000 m, growing with distance at two pixels of the 540-line picture) and never coarser than the tallest anchored landmark's height divided by 20, carries one plain far shader, no texture, no collision, no navigation and no light layer but the open air's.
- [ ] **GIVEN** a far form over `far_form_triangles_max` (20,000), or a place with more than `far_forms_max` (16), **THEN** the bake fails naming the place and the figure.
- [ ] **GIVEN** a far form whose nearest distance from any eye sample is under the held place's `view_far` (given as the fixture's input), **THEN** it is written in the WORLD layer with its own column in the table; otherwise in the FAR layer; `far_forms` records file, transform in the held place's space and layer.
- [ ] **GIVEN** the same sources baked twice, **THEN** the far-form bytes are identical (ADR-0020 Validation 3).

---

## Implementation Notes

- **Lead ruling needed:** story 038 (far ridges, landmark far forms at `detail = far` in rim cells, written before ADR-0020) overlaps this story. ADR-0002's amendment answers its open ask: inside the held place nothing is far ground; other places are far forms. Default: 038's `far_layer` ridges stay for land that belongs to no place, and 038's landmark far forms are replaced by this story's; 038 is re-read against Decision 4 before `/story-readiness`.
- `view_far` itself is story 072's; this story takes it as an input so the two can be built in either order.

---

## Out of Scope

- Silhouette, treeline and colour conditions: story 071.
- The far viewport, camera and far shader: period rendering stories 033 to 035.
- Loading far forms: story 076.

---

## Files

- `tools/place/bake/far_forms.gd`
- `tools/place/kingdom_reader.gd`
- `assets/places/kingdom.tscn`
- `src/world/place_data/far_form.gd`
- `src/world/place_data/place_manifest.gd (field `far_forms`)`
- `tests/unit/places/place_far_forms_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_far_forms_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-004-layout-nodes-and-reader.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Depends on: `production/epics/place-pipeline/story-021-room-visibility-table.md`
- Depends on: `production/epics/place-pipeline/story-038-far-forms-layers-and-landmarks.md`
- Unlocks: `story-071-far-forms-keep-profile-treeline-colour.md`, `story-072-view-far-baked-per-place.md`, `story-073-bake-checks-adr-0020-counts.md`, `story-076-loader-records-piece-rids.md`; period rendering story 033

---

## Lead ruling (2026-12-14, night): criterion taken from story 076

- [ ] **GIVEN** a place with one WORLD-layer and two FAR-layer far forms, **THEN** `LoadPlaceTask` puts the first under `Place` and the others in the far world, none with collision or navigation, each in its own loading step. **AND** after leaving the place, the ledger's count is back to its count before the load. (Moved from story 076 ruling 2.)
