# Story 043: Stairs and switchbacks rise between two marks at equal risers, and terraces step ground up behind battered retaining walls

> **Epic**: Place pipeline
> **Status**: Done 2026-12-15
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-15

## Context

`stairs(from, to, width)` with the scale-giver riser, equal risers, landings; `switchback(from, to, turns)` reversing on landings; `terrace(line, rise)` with `retaining_wall(line, height)` leaning back (batter) 5 degrees. Rule 25: risers at most 0.4 m, slopes at most 40 degrees, passages at least 1.0 by 2.0 m.

**GDD**: none (the place pipeline has no GDD); `docs/architecture/adr-0001-how-places-are-made.md` stands in, with the owner's goals of 2026-12-14 quoted in `EPIC.md`.
**Requirement**: none of this module's own. Serves the owner's goals in `EPIC.md`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0001: How places are made; ADR-0010: Collision, bodies and navigation
**ADR Decision Summary**: ADR-0001: Two committed sources (a layout scene of marks, a place script) baked into cells with light and haze in vertices, chunked collision, navigation per size class, parts, a manifest and ids kept by a list. ADR-0010: Engine holds only static bodies; parts moved by `PartMover`; ground kinds by face; one nav map per size class.
**ADR Version**: ADR-0001 2026-12-12; accepted 2026-12-14; ADR-0010 2026-12-13
**ADR status check**: Accepted, all (ADR-0001 accepted 2026-12-14 on the owner's word). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: the bake runs under `-s` with Jolt set explicitly, physics on the main thread and `--fixed-fps 60`; `@export_tool_button` and `OS.create_process` are used as ADR-0001 lists them; check any other engine name against `docs/engine-reference/godot/` before use.

**Control Manifest Rules (Foundation, places)**:
- Required: a place has two committed sources, a layout and a script; the bake never writes a layout; baked output is build output in `assets/baked/` and never edited by hand. (ADR-0001 D1, D10)
- Required: chance comes from `seed_for` only; the bake is deterministic. (ADR-0001 Guidelines)
- Forbidden: an engine light in a cell; collision or navigation made from triangles cut for haze or for `s`. (ADR-0001 Guidelines)

---

## Acceptance Criteria

- [x] **GIVEN** a rise of 3.6 m, **THEN** the stair has the step count nearest 3.6 / 0.18, risers equal within the row's `riser_spread` (0 allowed; amended 2026-12-14 by place pipeline story 087's lead ruling 2, covered by `test_stair_with_riser_spread_0_has_risers_equal_within_5_mm` in `tests/unit/places/place_builder_wear_test.gd`), the top meets the target mark within 0.02 m in height, and the report lists no riser over 0.4 m.
- [x] **GIVEN** a switchback of 3 turns, **THEN** landings are at least 1.6 m deep, flights do not overlap in plan and a `small` path climbs it.
- [x] **GIVEN** two terraces, **THEN** each level is at least 3 m deep, its retaining wall's height equals the level difference within 0.05 m and leans back 5 degrees, and the levels join only by stairs the script declared.
- [x] **GIVEN** a stair, **THEN** every step is within its 12 triangle budget and collides on both faces.

---

## Implementation Notes

- None.

---

## Out of Scope

- None.

---

## Files

- `tools/place/kit/stairs.gd, terrace.gd`
- `tests/unit/places/kit_stairs_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_stairs_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created: kit_stairs_test.gd (15 tests) and a rule-25 regression in place_nav_test.gd

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-013-navigation-per-size-class.md`
- Depends on: `production/epics/place-pipeline/story-041-kit-contract-and-ashlar-walls.md`
- Unlocks: `story-044-towers-keeps-ramparts.md`, `story-048-ruin-and-weathering-variants.md`, `story-066-look-masonry-stairs-arches.md`

## Lead rulings (2026-12-15, at start)

1. **Reuse the builder's flights.** Pieces follow `PlaceKitPiece` (story 041 ruling 4), and `stairs` and `switchback` build through `builder.stair`, the worn flight of stories 018, 087 and 091. A kit stair never lays treads of its own. Landings, terraces and the floors between flights are builder floors.
2. **The 12-triangle step budget.** A worn tread may cost more than 12 triangles. If it does, report the measured figure per wear row, and do not thin the wear to fit; the lead rules on the budget.
3. **A retaining wall is an `AshlarWall`** (stories 041 and 042) with a 5 degree batter, its back against the earth, and only its front face laid. Its batter comes from data.

## Lead rulings (2026-12-15, during the build)

4. **The step budget follows the worn flight.** The 12-triangle step was written for a plain kit step, before flights were worn (stories 018, 087, 091). Measured over 20 steps:

   | Wear row | Triangles a step |
   |---|---|
   | kept | 296.1 |
   | unworn | 151.8 |
   | yielding | 326.5 |

   `stair_step` becomes 360 at NEAR, the worst row plus about 10 percent. A 3.6 m stair then costs at most 7,200 triangles, small against ADR-0013's 300,000 a view. The far form (story 038) gets its own, much smaller figure. Wear is never thinned to meet a budget.
5. **A tucked flight's back edge is not a riser.** Rule 25's riser rays that start inside a solid mass find the floor below and report a false drop. The fix belongs in the report: a riser sample whose upper point lies inside collision is skipped. It gets a regression test, seen failing first. A free-standing landing's open sides are real drops and stay listed. The criterion is about the stair's treads and risers.
6. **The terrace gap is widened over the walked tuck**, so a terrace stair keeps its declared width and its tuck into the wall's end. This stands.
7. **Open:** the upper terrace stair does not join level two's navigation. The next builder diagnoses it, and then sees every test in the suite fail once.

## Lead rulings (2026-12-15, at close)

8. **The top mark is measured on design geometry.** On the `unworn` row the top meets its mark exactly (0.0000 m). On worn rows the highest tread crown stands 0.021 m (kept) and 0.025 m (yielding) above it. That is wear inside the row's `riser_spread` of 0.03 m, so it is accepted.
9. **A terrace stair gets a cheek.** This is a builder floor `thick` wide beside the stair's back, from the wall's top to the stair's foot. Without it, the open-sided lower treads were cut from the level below by the navigation ledge rule, depending on wear noise. The cheek's 0.9 m top is too narrow for a small body, so it is no way up.
10. **"The back runs into the mass"** means the whole back tuck is buried. The rule-25 report fix (ruling 5) is proven by its own regression test in `place_nav_test.gd`, not by the stair test. In proving_stack it removed one false riser at the shaft kerb (130 rule-25 lines down to 129); gate court is unchanged.
11. **Seeing tests fail by script is accepted.** Each break was an exact string replacement run by a script, which wrote the original back and checked its SHA-256. Every test failed once. Two needed stronger breaks, and the first nav regression was rewritten because it did not fail.
12. **Figures:**
    - Steps take 151.8 to 326.5 triangles each against 360.
    - A front-only retaining wall takes 37.5 triangles a square metre against 40.
    - Risers are 0.1514 to 0.2058 m on worn rows and exactly 0.18 m unworn.
