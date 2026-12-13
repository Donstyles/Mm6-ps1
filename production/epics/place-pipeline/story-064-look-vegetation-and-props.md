# Story 064: Trees, conifers, bare trees, ground cover, fences, headstones, carts, wells and shrines read as the owner's references, and the art-director signs their stills

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Visual/Feel
> **Estimate**: M
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Birch and fir woods in light haze; bare many-branched trees in brown fog; a graveyard path with leaning headstones and a flagstone path; a broken fence, a cart and a well; a shrine in a niche.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0002: The rendering path
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0002: Compatibility; grounded and plain shaders; baked light and haze colour in `CUSTOM0`; one sun; rooms on 18 light layers.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0002 2026-12-12
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** the stills, **THEN** `art-director` signs: foliage reads as cards with soft cut edges and no blended halo, bare trees read as silhouettes, props give scale at the fixed scale-giver sizes, and the overdraw estimate for each view is recorded and within the budget.

---

## Implementation Notes

- Pieces not yet standing in a real place are added to one as dressing by marks the owner can move; the look test uses a figure-sized caster whose dark side takes the shadow tone, never black.

---

## Out of Scope

- None.

---

## Files

- `tests/picture/places_vegetation_picture.gd`
- `production/qa/evidence/place-pipeline-story-064-look-vegetation-props/`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**: retained stills in `production/qa/evidence/place-pipeline-story-064-look-vegetation-props/` with `art-director`'s sign-off in its `evidence.md`; the picture test passing under `bash tests/picture/run_picture.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-058-hill-town-baked-and-walked.md`
- Depends on: `production/epics/place-pipeline/story-060-high-burg-baked-and-walked.md`
- Depends on: `production/epics/place-pipeline/story-032-broadleaf-and-birch-trees.md`
- Depends on: `production/epics/place-pipeline/story-033-conifers-and-bare-trees.md`
- Depends on: `production/epics/place-pipeline/story-034-bushes-grass-reeds-flowers-lily-pads.md`
- Depends on: `production/epics/place-pipeline/story-035-fences-and-headstones.md`
- Depends on: `production/epics/place-pipeline/story-036-carts-wells-crates-and-shrines.md`
- Unlocks: none (a later epic's stories use it)
