# Story 042: Round arches, arcades and columns are built from seeded voussoirs and drums, and an arch between rooms declares its opening from its clear rectangle

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The art bible: the round arch for every opening wider than a door. `arch(span, rise, thickness)` with voussoirs and a keystone; `arcade(line, bays)`; `column(height, radius)` with base and capital; `arch_opening(room_a, room_b)` returns the `OpeningRect` of the arch's clear area so scripts never hold an opening number.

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

- [ ] **GIVEN** an arch of span 4 m, **THEN** its soffit is a half circle (rise = span / 2 within 1 percent), it has an odd number of voussoirs with a keystone, and the clear height at the springing is at least 2.0 m or the bake warns.
- [ ] **GIVEN** an arcade of 6 bays, **THEN** bay widths agree within 3 percent and columns stand on the ground within 0.05 m.
- [ ] **GIVEN** `arch_opening`, **THEN** its rectangle lies inside the clear area, with unit axes at right angles within 1e-4.
- [ ] **GIVEN** arch, arcade and column, **THEN** each is within budget and collides on both faces.

---

## Implementation Notes

- None.

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/arch.gd, arcade.gd, column.gd`
- `tests/unit/places/kit_arch_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_arch_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-041-kit-contract-and-ashlar-walls.md`
- Unlocks: `story-044-towers-keeps-ramparts.md`, `story-045-bridges-on-piers-and-rope-bridges.md`, `story-046-gates-portcullis-drawbridge-geometry.md`, `story-047-roofs-and-houses-three-sizes.md`, `story-048-ruin-and-weathering-variants.md`
