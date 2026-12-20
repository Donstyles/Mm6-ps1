# Story 058: `hill_town`, a real walled town on a hill, is generated, scripted from the kit, baked within budget and walked from gate to temple

> **Epic**: Place pipeline
> **Status**: In Progress
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Integration
> **Estimate**: L
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-20 (pass A done, market built in pass B)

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

**Status**: In progress. The hill town suite covers the gates, house doors, market and the walk to the temple site. The temple door and mark-move checks remain open.

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-017-gate-court-baked-and-walked.md`
- Depends on: `production/epics/place-pipeline/story-039-long-sight-budgets-measured.md`
- Depends on: `production/epics/place-pipeline/story-040-composition-rules-for-place-scripts.md`
- Depends on: `production/epics/place-pipeline/story-057-town-layout-generator.md`
- Unlocks: `story-060-high-burg-baked-and-walked.md`, `story-063-look-terrain-rock-ground-water.md`, `story-064-look-vegetation-and-props.md`, `story-066-look-masonry-stairs-arches.md`, `story-067-look-buildings-bridges-gates.md`

## Lead rulings (2026-12-19, at start)

1. **Three passes, each bake-clean and committed on its own.** A: the layout, the hill, the walls, the gates, the streets and the houses. B: the market, the temple terrace, the graveyard, trees and cover, the sky, haze, far layers and a landmark, and the composition asks. C: the game loads it, the scripted walk, the creature path, the mark-move rebake test, the budget check, and the frames.
2. **The layout is the town generator's output from one fixed seed**, written once by `tools/place/generate/town.gd` and committed. After that the bake never writes it. The seed and the generator's knobs are recorded in the place script's header.
3. **The hill is real ground from the terrain kit:** the town climbs from the lower gate to the temple on the height, at least 15 m of rise, with the road in and out beyond the walls. Each house lot, the market and the temple terrace are levelled ground (a pad or a terrace with a retaining wall), since terrain may not stand inside a room box. Streets are road lines on the terrain.
4. **Walls and gates from the kit.** The town wall follows the generator's wall marks in straight runs stepping with the ground. The two gates are kit gates. The full kit tower does not bake on terrain yet (story 038's follow-up): if a tower on a levelled pad still fails, the wall has no towers in this story and the report says which of the four faults remain.
5. **Houses:** every house is a kit house of the generator's size, fronting its street. At most six are enterable (their doors walked by criterion 2); the rest are shut. "Every house door is reachable" means the navigation reaches the ground in front of every door, and passes the door of each enterable house.
6. **States:** most houses kept, a few yielding, and one swallowed ruin by the graveyard side.
7. **Budgets are the law** (story 039): if the town is over, cut detail by distance or house count, never the budget. Say what was cut.
8. **A proving place stays untouched.** `hill_town` is the ninth place in `bake_all`; no bake-time cap is set for it, and its bake seconds are reported.
9. **Known gaps are worked around in the place script, not papered over in the kit:** where a kit piece fails on this ground, the builder reports the fault with figures and either fixes the kit with a test seen failing, or leaves the piece out and says so. No check is loosened.
10. **Evidence** (pass C, with interim frames from A and B read by the builder): 960x540 frames from the main gate looking in, the market, the temple terrace looking back down over the roofs, and the graveyard, in `production/qa/evidence/place-pipeline-story-058-hill-town/`.
11. **Tests:** `tests/integration/places/hill_town_test.gd` grows with each pass: A asserts the bake is clean, the gates are joined by a `medium` path and every door's forecourt is reached.

## Lead rulings (2026-12-19, pass A closed)

12. **Pass A is closed; the story stays In Progress for passes B and C.** Six builders. The town: seed 5846, 12 cells of 64 m, 42 house marks of which 40 are built (4 entered), a 433 m wall of coursed rubble with block piers on its corners and two ashlar gate runs, 27.9 m of rise from the lower gate to the temple mark, an arrival on a pad 38 m outside the lower gate, sun yaw 120 and pitch 30. The layout was generated three times by `tools/places/hill_town/generate_layout.gd`, then the arrival was added by hand.
13. **`hill_town_test.gd`** reads `assets/baked/hill_town` (or `HILL_TOWN_BAKED`) and bakes nothing. Its three tests pass: the bake is clean with its seven warnings listed and reasoned; each gate is walked through and the two are joined by a `medium` path; every door's forecourt and each entered house's floor is reached from the arrival on `small`. Each was seen failing (an unlisted warning; forecourts raised; a solid in the upper gate: "through the gate ... not round the wall: 385.2 m").
14. **Fixed on the way:** gates raised (`gate_clear` 2.8) so `medium` passes; entered houses seated at the ground before their door when it falls more than 0.2 m below the front's middle (the r63 door was a 0.555 m sill over `agent_max_climb`); shut houses on plinths at their highest ground; streets that meet run as one road; lanes begin 7 m back from the street.
15. **Budget:** worst primitives 154,066 of 300,000 under story 094's per-place sun figures (edge 1.5 m, least 1.5 m, relief reach 0.5 m); draw calls 77 of 1,000; held 16.3 of 512 MB.
16. **Bake time:** `GROUND_SQUARE` 4.0 to 1.0 in `class_routes.gd` took `route_classes` from 299 s to 86 s, the route graphs of all nine places hashing the same. A cold town bake is about 9 to 14 minutes. `bake_limit_seconds` takes a per-place `limits` table (`hill_town` 2400). Hang guards moved as ceilings only: `tests/run.sh` 3600 s, `culling_check.sh` 3600 s, the culling suite's bake 3000 s, CI 120 minutes.
17. **Owed:** two houses (`house_main_b_l19`, `house_main_b_l38`) left out for a kit T-junction at the wall top; no tower trial; entered houses black inside (four listed warnings); shut houses' doors up to 1 m over the street with no step; the place is placeholder in look throughout. The owner judged the frames "very placeholder" on 2026-12-19; a look pass comes next (story 095), ahead of passes B and C.

## Pass B progress, market

The existing 16 m market mark places three timber counters around the fork. The upper gate road takes the fourth corner. Each counter has a pitched awning, a hanging sample and folded cloth. Run `python3 tools/art/market_tiles.py` from the project root to regenerate the linen, madder and woad tiles. Trading and merchants belong to other stories.

The square is cut 0.4 m below the street height at the mark. The temple lane starts 12 m back with a 3.8 m shoulder. This leaves a 25.8 m small-class path uphill to the temple site. A shorter setback sent walkers behind the stalls on a 33 m detour. The first crate stacks produced unsupported navigation polygons, so the counters carry cloth instead.

The Godot 4.7.2 bake took 472.6 s with zero world-measure breaks and seven listed warnings. The three `interim-b` frames in `production/qa/evidence/place-pipeline-story-058-hill-town/` show the approach, the west counters and the view back down the hill. The temple terrace, graveyard, landmark and composition checks remain open in pass B.

All four hill town tests passed. Running the picture check against this bake alone gave identical frames with culling on and off at the arrival and 500 seeded positions. The worst view drew 184,220 primitives and 158 draw calls. The town held 20.9 MB including 1.9 MB of textures.
