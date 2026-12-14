# Story 090: A small layered proving place, baked by CI, whose table hides pieces, so the culling check proves something

> **Epic**: Place pipeline
> **Status**: Ready
> **Layer**: Foundation (`tools/places/`, `tools/place/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.7
> **Last Updated**: 2026-12-14 (written by the lead at story 077's close, ruling 10)

## Context

Story 077's same-picture check passes on gate_court at 0 pixels, but gate_court's table hides none of its 9 piece pairs, so the culler hid nothing and the pass proves only the harness. This story adds the smallest real place that exercises the whole layered chain: layers and joins (020), pieces (068), the visibility table (021), the loader's RIDs (076), the culler (022) and the same-picture check (077).

`proving_stack` is a test place, not a place of the kingdom. It is never reached in play and has no lore. It has three layers:
- a walled yard at ground level;
- a vaulted cellar under the yard, reached by a stair through a hatch;
- a closed loft above a gatehouse room, reached by a second stair.

The cellar also has a drop shaft back up to a ledge over the yard, so it holds a loop. Thick floors and walls mean that from most eyes the cellar and the loft cannot see each other.

**GDD**: none; ADR-0001 and ADR-0020 stand in.
**ADR Governing Implementation**: ADR-0001 (how places are made), ADR-0020 (layered places, visibility and activity)
**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

**Control Manifest Rules (Foundation, places)**: two committed sources (a layout and a script); the bake is deterministic; no engine lights in a cell; bake-only figures in `tools/place/data/`.

---

## Acceptance Criteria

- [ ] **GIVEN** `tools/places/proving_stack/`, **WHEN** `tools/bake_all.gd` runs, **THEN** it bakes without a fault. Its report shows 3 layers, the stair and drop joins, 1 loop and the drop as one way. Every layer is reachable from the arrival.
- [ ] **GIVEN** its baked table, **THEN** at least a third of its piece pairs are hidden, and the cellar and the loft do not see each other.
- [ ] **GIVEN** `tools/ci/culling_check.sh`, **THEN** proving_stack passes at 0 pixels over its 501 eyes. The printed count of pieces hidden over those eyes is above zero.
- [ ] **GIVEN** one bit cleared in proving_stack's baked table (a planted miss that hides a piece seen from some eye), **WHEN** the check runs as a whole, **THEN** it exits nonzero and names the place, the eye and the piece.
- [ ] **GIVEN** the gate_court cold bake, **THEN** its budget line is unchanged by this story. proving_stack's own cold bake stays under 15 s of steps.
- [ ] **GIVEN** the game's place catalogue, **THEN** proving_stack is not offered to the player. A place-list check in tests reads it as a test place.

---

## Implementation Notes

- Build it from the same kit as gate_court (story 041 ashlar, story 043 stairs where present), at stand-in quality. Its look is not judged.
- The whole-check planted miss can be a flag on `culling_same_picture.gd` that clears a bit after the load, run by a test that wants exit 1. This mirrors how `run_picture.sh` tests its own planted change.

---

## Out of Scope

- Art and lore. A real layered place is story 058 (hill town), 060 (high burg) or 062 (sunken temple).

---

## Files

- `tools/places/proving_stack/` (layout scene and place script)
- `tests/picture/places/culling_same_picture.gd` (planted-miss flag)
- `tests/unit/places/proving_stack_test.gd`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/unit/places/proving_stack_test.gd` passing under `bash tests/run.sh`, and `bash tools/ci/culling_check.sh` passing with hidden pieces above zero.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: stories 020, 021, 022, 068, 076, 077 (all Done 2026-12-14)
- Unlocks: a meaningful pass of story 077 and of period rendering stories 032 to 034's culling checks
