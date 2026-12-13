# Story 060: `high_burg`, a real tiered burg, is generated, built from the kit, baked within budget and walked up through a shortcut that opens from the far side

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

The owner's large-scale, vertical, interconnected place (working name). Its gorge has a waterfall, a rope bridge and a pond with lily pads; its tiers carry stone bridges, ramparts and towers; far layers and a far ruin close the views. Built from the kit stories; the first place that uses layers and far-side gates.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0008: Scene management and area loading; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0008: A whole place loads behind Loading; chunks, probes and manifests read once at Boot; every RID in one ledger.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0008 2026-12-13; ADR-0013 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** the layout and script, **THEN** the bake passes, the puzzle solver passes, and the budget check holds in the worst view of its route (the whole place resident).
- [ ] **GIVEN** the baked place, **THEN** a scripted walk climbs from the arrival to the top tier by the main ascent, drops to a lower tier, then opens a far-side gate and returns by the shortcut, with every part moved by the stand-in owner.
- [ ] **GIVEN** the stacked tiers, **THEN** a count of draw calls and primitives from a lower tier's eye is recorded for story 022 to compare when it is built.
- [ ] **GIVEN** frames from each tier's overlook, **THEN** they are retained in `production/qa/evidence/place-pipeline-story-060-high-burg/`.

---

## Implementation Notes

- Whether the place's size fits ADR-0013's 512 MB held place is read from story 039's report; if not, the place is shrunk or split (EPIC).

---

## Out of Scope

- None.

---

## Files

- `assets/places/high_burg/layout.tscn, ids.txt`
- `tools/places/high_burg/place.gd`
- `tests/integration/places/high_burg_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/high_burg_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-027-water-ponds-rivers-deep-water.md`
- Depends on: `production/epics/place-pipeline/story-030-waterfall-sheet-and-mist-card.md`
- Depends on: `production/epics/place-pipeline/story-033-conifers-and-bare-trees.md`
- Depends on: `production/epics/place-pipeline/story-034-bushes-grass-reeds-flowers-lily-pads.md`
- Depends on: `production/epics/place-pipeline/story-045-bridges-on-piers-and-rope-bridges.md`
- Depends on: `production/epics/place-pipeline/story-054-puzzle-state-drives-parts.md`
- Depends on: `production/epics/place-pipeline/story-058-hill-town-baked-and-walked.md`
- Depends on: `production/epics/place-pipeline/story-059-vertical-burg-route-generator.md`
- Unlocks: `story-063-look-terrain-rock-ground-water.md`, `story-064-look-vegetation-and-props.md`, `story-065-look-sky-distance-composition.md`, `story-066-look-masonry-stairs-arches.md`, `story-067-look-buildings-bridges-gates.md`
