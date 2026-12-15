# Story 051: Pressure plates, levers and counterweights are placements and parts that name what they drive, and a bad name fails the bake

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/place/`, `src/world/place_data/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 4
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

Kinds `plate` (sinks 0.05 m under weight, mode `hold`), `lever` (a part at hand height with the ring, mode `toggle` or `latch`) and `counterweight` (a block part that falls as its partner rises). Each has `settings` `{drives: [part ids], mode, ...}` in its placement.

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

- [ ] **GIVEN** a trigger whose `drives` names a part that does not exist, or a pose it does not have, **THEN** the bake fails naming both.
- [ ] **GIVEN** a lever, **THEN** its ring is at 1.1 m and it is reachable: a 0.4 by 1.8 m cylinder fits at its operating spot (`use_spot` anchor).
- [ ] **GIVEN** a counterweight and a lift, **THEN** their paired poses sum to the same height within 0.01 m.
- [ ] **GIVEN** a plate, **THEN** its part has kind `plate` and a ground kind that is walkable, never `cannot_stand`.

---

## Implementation Notes

- None.

---

## Out of Scope

- What they do together: story 052.

---

## Files

- `tools/place/kit/plate.gd, lever.gd, counterweight.gd`
- `tests/unit/places/kit_triggers_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: skipped; gate skipped: run by the lead programmer under the owner's standing instruction.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/places/kit_triggers_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/place-pipeline/story-015-snapping-manifest-and-report.md`
- Depends on: `production/epics/place-pipeline/story-050-lifts-doors-rotating-bridges.md`
- Unlocks: `story-052-puzzle-declaration-in-the-place-script.md`, `story-054-puzzle-state-drives-parts.md`

## Lead rulings (2026-12-15, at start)

1. **Three kit pieces on the 050 pattern** (`tools/place/kit/plate.gd`, `lever.gd`, `counterweight.gd`): each is a part with poses (a plate `rest` and `down` 0.05 m; a lever `off`/`on`; a counterweight its heights) and a placement whose `settings` carry `{drives: [part ids], mode, ...}`. Modes: plate `hold`; lever `toggle` or `latch`. Knobs in `place_kit_mechanism_knobs.json`, budgets in `place_kit_budgets.json`, crack and light tests in `kit_open_edges_test.gd`.
2. **The bake checks every trigger's `drives`** in a step after parts are baked: a part id that does not exist, or a pose a driven part does not have, fails the bake naming the trigger, the part and the pose. Who moves what at run time is story 054's.
3. **A lever's ring is 1.1 m over its ground** and it has a `use_spot` anchor where Movement's body (`body_radius`, `body_height` from `movement_tuning.json`, never typed) fits against the cells' collision; the bake checks the fit.
4. **A counterweight names its partner** (a lift); their paired poses sum to the same height within 0.01 m, checked at bake.
5. **A plate's part kind is `plate`** and its ground kind walkable, never `cannot_stand`.
6. **Story 050's follow-up lands here:** `part_id_scan.gd` (and `tools/ci/part_id_check.sh` if it lists calls) learns `lift`, `door`, `rotating_bridge`, `plate`, `lever` and `counterweight`, so their ids are checked like `part(`'s.
7. Prove in-process (builder, part bake, the new checks) as story 050 did; no new baked place.
