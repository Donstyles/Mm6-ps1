# Story 058: `hill_town`, a real walled town on a hill, is generated, scripted from the kit, baked within budget and walked from gate to temple

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

A real kept place (working name; the owner or the narrative lead names it): the town generator's output as the layout the owner then edits, a place script that builds terrain, walls, gates, houses, the market, the temple terrace and a graveyard with headstones and a broken fence on the outskirts, a road in and out. First use of the town kit at scale.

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

- [ ] **GIVEN** the generated layout and the script, **THEN** the bake passes with no unlisted warning, 18 layers or fewer, and the budget check of story 039 passes.
- [ ] **GIVEN** the baked place loaded through World structure, **THEN** a scripted walk goes gate to market to temple door, a `medium` creature path exists between the gates, and every house door is reachable.
- [ ] **GIVEN** a mark moved by 6 m and a rebake, **THEN** only what that mark touches changes and every id survives.
- [ ] **GIVEN** a frame from the main gate, **THEN** it is retained in `production/qa/evidence/place-pipeline-story-058-hill-town/`.

---

## Implementation Notes

- Not a throwaway: the layout is committed and the owner moves marks in it.

---

## Out of Scope

- Its creatures and shops: other epics.

---

## Files

- `assets/places/hill_town/layout.tscn, ids.txt`
- `tools/places/hill_town/place.gd`
- `tests/integration/places/hill_town_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/places/hill_town_test.gd`, must exist and pass under `bash tests/run.sh`; a retained frame in `production/qa/evidence/` where a criterion says so (a parse check is not a run).

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-017-gate-court-baked-and-walked.md`
- Depends on: `production/epics/place-pipeline/story-039-long-sight-budgets-measured.md`
- Depends on: `production/epics/place-pipeline/story-040-composition-rules-for-place-scripts.md`
- Depends on: `production/epics/place-pipeline/story-057-town-layout-generator.md`
- Unlocks: `story-060-high-burg-baked-and-walked.md`, `story-063-look-terrain-rock-ground-water.md`, `story-064-look-vegetation-and-props.md`, `story-066-look-masonry-stairs-arches.md`, `story-067-look-buildings-bridges-gates.md`
