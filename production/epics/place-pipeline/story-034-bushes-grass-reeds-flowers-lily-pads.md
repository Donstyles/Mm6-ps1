# Story 034: Bushes, grass, reed and flower cards and lily pads are placed by the ground and water under them, within the card and overdraw budgets

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

`bush`, `grass_clump`, `reed_bed`, `flowers` and `lily_pads` take a region and a density. Grass stands only on grass-kind faces under 35 degrees; reeds along a shore where the water is shallower than 0.4 m; lily pads lie on a pond's surface at its height, apart from each other. All are cutout cards or plain discs.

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

- [ ] **GIVEN** a road strip through grass, **THEN** no grass card stands on a road or flagstone face or on ground over 35 degrees.
- [ ] **GIVEN** a pond, **THEN** reeds stand only where depth is between 0 and 0.4 m, and every lily pad is at the surface height within 0.01 m with no two closer than their radii.
- [ ] **GIVEN** a region at the density's maximum, **THEN** the cell's card count and the overdraw estimate pass the budgets, and a denser one fails the bake naming the region.

---

## Implementation Notes

- None.

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/ground_cover.gd, lily_pads.gd`
- `tests/unit/places/kit_ground_cover_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_ground_cover_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-027-water-ponds-rivers-deep-water.md`
- Depends on: `production/epics/place-pipeline/story-029-ground-blends-and-photo-textures.md`
- Depends on: `production/epics/place-pipeline/story-031-vegetation-contract-and-budgets.md`
- Unlocks: `story-040-composition-rules-for-place-scripts.md`, `story-060-high-burg-baked-and-walked.md`, `story-064-look-vegetation-and-props.md`
