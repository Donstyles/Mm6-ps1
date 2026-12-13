# Story 038: Far ridges and mountains are layered silhouettes each paler than the nearer, and every landmark has a cheap far form with its own top profile

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: L
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Huge scale inside the budgets: `far_layer(name, profile, distance, height)` builds a ridge or mountain silhouette as one cheap mesh or card at the place's rim, tinted by the haze at its distance; `landmark` marks get a far form: the same kit piece built at `detail = far` (at most 10 percent of its triangles). Art bible: a landmark is never hidden by distance; each owns one top profile no other shares; landmarks lean or are broken. ADR-0002 leaves 'which meshes are far ground' to this record; no separate streaming (see EPIC).

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** four layers, **THEN** each layer's mean haze luminance is greater than the nearer layer's by at least `layer_step` (6 in 255) and each layer is within 600 triangles.
- [ ] **GIVEN** a landmark and its far form, **THEN** the far form has at most 10 percent of the triangles and its silhouette area is within 10 percent of the full piece seen from the vista anchor.
- [ ] **GIVEN** two landmarks, **THEN** their top profiles differ by more than a set silhouette distance or the bake warns naming both.
- [ ] **GIVEN** a landmark mark, **THEN** from each `overlook` anchor naming it, a ray to its top is unobstructed by cell geometry or the bake fails naming anchor and landmark.

---

## Implementation Notes

- Lead ruling needed: far versions of cells (an ask of ADR-0008 that it still leaves open). Default: none; the place is wholly resident (ADR-0008 Decision 2), far forms are ordinary meshes in the rim cells, and streaming is a later amendment.

---

## Out of Scope

- Budget measurement (039).

---

## Files

- `tools/place/kit/far_layer.gd, landmark.gd`
- `tests/unit/places/kit_far_forms_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_far_forms_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-010-haze-colour-and-opening-cuts.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Depends on: `production/epics/place-pipeline/story-037-painted-sky-and-per-place-haze.md`
- Unlocks: `story-039-long-sight-budgets-measured.md`, `story-040-composition-rules-for-place-scripts.md`, `story-044-towers-keeps-ramparts.md`, `story-059-vertical-burg-route-generator.md`, `story-065-look-sky-distance-composition.md`
