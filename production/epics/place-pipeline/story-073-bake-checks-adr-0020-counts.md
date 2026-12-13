# Story 073: The bake refuses a place past ADR-0020's counts: creature placements, far forms and the far picture, collision triangles, and it reports the estimated load frames

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0020 Decision 8 re-cuts ADR-0013's budgets for layered places. `creatures_placed_max` (256) replaces ADR-0001's check against 24 (story 015's placement check against `creatures_awake_max`); `place_pieces_max` is story 068's; textures are story 074's. Each figure is read from data, and none is waived for one place.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` and `docs/architecture/adr-0020-layered-places-visibility-and-activity.md` stand in, with the owner's goals of 2026-12-14 quoted in `EPIC.md` ("Probably needs system to run smoothly to not draw every enemy above or below you").
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0020: Layered places, Decision 8; ADR-0013 (amended 2026-12-14)
**ADR Decision Summary**: ADR-0020 Decision 8: counts block (ADR-0013 Decision 3): `creatures_active_max` 24, `creatures_active_ceiling` 32, `creatures_still_max` 24, `creatures_placed_max` 256, `place_pieces_max` 4,096, `far_forms_max` 16, 20,000 triangles a far form, 100,000 primitives and 32 draw calls in the far picture, `view_far` 300 to 4,000 m, `place_collision_triangles_max` 1,000,000, `place_textures_max` 192 MiB; times proposed: the activity step 0.1 ms mean, 0.4 ms in a recompute frame; `PieceCuller` 0.02 ms, 0.3 ms on a piece change.
**ADR Version**: ADR-0020 2026-12-14 (Accepted 2026-12-14); ADR-0013 amended 2026-12-14
**ADR status check**: Accepted, all (ADR-0020 accepted 2026-12-14 by the technical director on the owner's explicit confirmation; ADR-0001 accepted 2026-12-14). Ready.

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; every engine name ADR-0020 uses was found in the 4.7.2 class reference (its Engine Compatibility); check any other name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places; ADR-0020 Guidelines until the manifest carries them)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Required: every count of Decision 8 is checked by the bake or by a unit test; none is waived for one place. (ADR-0020 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** a place with 257 creature placements, **WHEN** baked, **THEN** the bake fails naming the count and `creatures_placed_max`; with 256, or with 25 (which failed before), it passes.
- [ ] **GIVEN** FAR-layer far forms and the sky summing past 100,000 primitives or 32 draw calls, **THEN** the bake fails naming the largest form.
- [ ] **GIVEN** a place over 1,000,000 collision triangles (`place_collision_triangles_max`), **THEN** the bake fails naming the count; **AND** every bake reports the estimated load frames at `load_steps_per_slice` 1 and warns over 300.
- [ ] **GIVEN** a place script that tries to set any of these figures for itself, **THEN** the bake fails: the checks read only the shared data.

---

## Implementation Notes

- **Lead ruling needed:** story 015's placement check ("more than `creatures_awake_max` fails") is superseded by this story's 256. Default: 015 keeps its leash warning and drops the 24 check when this story lands.

---

## Out of Scope

- Pieces (068), far-form triangles a form (070), textures (074), the worst view's draw calls with culling on (077).

---

## Files

- `tools/place/bake/adr0020_checks.gd`
- `tests/unit/places/place_adr0020_checks_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED: written by the producer as a subagent with no Agent tool, so the qa-lead was not asked; run /qa-plan before the first /story-readiness.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/place_adr0020_checks_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-012-collision-chunks-kinds-probes-bound.md`
- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Depends on: `production/epics/place-pipeline/story-070-kingdom-layout-and-far-forms.md`
- Unlocks: creature behaviour story 106
