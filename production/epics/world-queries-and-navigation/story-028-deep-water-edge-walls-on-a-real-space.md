# Story 028: Deep water on a real space: wading stops at the edge wall, a fall onto it returns `cannot_stand` with no landing, and a bridge deck or a carrying part is not blocked

> **Epic**: World queries, bodies and navigation
> **Status**: Ready
> **Layer**: Core (`src/core/world_query/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

Probe P9 and Validation 8 as tests, on geometry shaped as ADR-0001's bake makes it: a shelving bed of a `wade` kind, `deep_water` surface faces on layer 1 over the deep part, body-only edge walls on layer 3 along the `wade_depth` line from the bed to 2 m above the surface, cut 0.01 m under a bridge deck where it spans the line. Was Blocked on ADR-0001; that record was accepted 2026-12-14, so this story is Ready. Party movement story 008 waits on this story.

**GDD**: `docs/architecture/architecture.md` (§ 6.6). Platform module, no system GDD; movement rule 13 ("Deeper water is closed. Its edge is a wall") and creature-behaviour rule 37.
**Requirement**: none of this module's own. Serves `TR-movement-008`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0010: Collision, bodies and navigation; ADR-0001: How places are made
**ADR Decision Summary**: ADR-0010 Decision 7: deep water is (a) top faces at the surface on layer 1, kind `deep_water` (`cannot_stand`), (b) edge walls on layer 3 along the line where the depth passes `wade_depth`, from the bed to 2 m above the surface; where walkable ground spans the edge line, the wall's top there is the lower of 2 m above the surface and that ground's lowest face less 0.01 m. A body on a part moves with `MASK_WORLD` and never meets an edge wall; stepping off a part onto deep water is refused by `cannot_stand`. Decision 4: a fall onto deep water is no landing, returned `cannot_stand`. Validation 8: wading in at wade depths 0.5 and 0.3 stops at the edge; pressed along the edge, never in; a fall onto the surface: no `landed`, returned `cannot_stand`; a pushed creature stops at the edge; a party walking a baked bridge 0.5 m above deep water across the edge line: no block; a part carrying the party across: not blocked; a body wading under that bridge: stopped at the edge; the first `returned(cannot_stand)` falls in the same step-length-independent time within one step. ADR-0001: chunks marked `body_only` load on layer 3; the bake adds the walls.
**ADR Version**: ADR-0010 2026-12-13 (amendments to the sixth, 2026-12-14); ADR-0001 2026-12-12 (accepted 2026-12-14)
**ADR status check**: Accepted, both (ADR-0001 on 2026-12-14). Test geometry only. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: as story 025. Ground kinds by face through `StandInGroundKinds` (story 013's support fake).

**Control Manifest Rules (Core, World queries)**:
- Required: layers 1 cell chunks, 2 parts, 3 body-only walls; `MASK_BODY` for every body move, `MASK_WORLD` for a body on a part. (ADR-0010 D1, D7)
- Required: real-place stories and bake data: unblocked, ADR-0001 Accepted 2026-12-14. (ADR-0010 Depends On)

---

## Acceptance Criteria

*From ADR-0010 Validation 8 and P9. Step lengths 1/240, 1/60, 1/30, 0.1, 0.2 s; `wade_depth` 0.5 and 0.3.*

- [ ] **GIVEN** a bed shelving down at 10 degrees into deep water, the edge wall on the `wade_depth` line, **WHEN** the party wades straight in at 5 m/s, **THEN** at both wade depths and every step length it stops at the wall, the end places agree within 0.0002 m, and no step ends with the body past the wall; **WHEN** it presses along the edge at 27 degrees, **THEN** it slides along the wall and never passes it.
- [ ] **GIVEN** a fall from 3 m onto the deep surface, **THEN** no `LANDED` and one `CANNOT_STAND` at every step length; **GIVEN** the party walking off a ledge over deep water at 3 m/s, **THEN** the time from the walk's start to `CANNOT_STAND` agrees across step lengths within one step of the longest.
- [ ] **GIVEN** a creature pushed toward the edge (walker with r 0.375, h 2.0, `MASK_BODY`), **THEN** it stops at the wall.
- [ ] **GIVEN** a bridge deck 0.5 m above the surface crossing the edge line with the wall cut 0.01 m under its lowest face there, **THEN** the party walks the deck across the line with 0 undone pieces; **GIVEN** a deck 1.8 m above the surface, **WHEN** the party wades under it toward the deep part, **THEN** it is stopped at the edge; **GIVEN** a part carrying the party across the edge line (`ON_MOVER`, `MASK_WORLD`), **THEN** no block is reported.
- [ ] **GIVEN** a `MASK_WORLD` ray across the edge line above the surface, **THEN** it passes the wall and stops at the surface where it meets it (sight and shots pass, the surface is solid to rays).

---

## Implementation Notes

- Build the water from `ScratchSpace` trimeshes in `walker_scenes.gd`: the wall on layer 3, the surface on layer 1 with its faces' kind `deep_water`, the bed `wade`. The shapes follow ADR-0001's description; the baked version (place pipeline story 027) is walked in party movement story 016, not here.
- Level design's rule (ADR-0010 Guideline 9: a carrying part is boarded on the land side) is the scene's, not code.

---

## Out of Scope

- The bake that makes edge walls: place pipeline story 027. Movement's return to safe ground: party movement stories 008 and 011. A creature at rest on deep water dying: Creature behaviour.

---

## Files

- `tests/integration/world_query/world_query_walker_deep_water_test.gd` (new)
- `tests/support/factories/walker_scenes.gd`

---

## QA Test Cases

QL-STORY-READY: ADEQUATE (QA lens applied by the producer, no agent spawned, 2026-12-14). Gap accepted from P9: the first return's time was not shown independent of step length; this story's second criterion is its first measure, and a failure is reported, not worked round. Edge cases the criteria cover: two wade depths, a glancing press, both deck heights, a part crossing.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/world_query/world_query_walker_deep_water_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/world-queries-and-navigation/story-027-p2-parts-and-doors-on-creatures.md`, `production/epics/world-queries-and-navigation/story-013-ground-kinds-and-the-fall-out-height.md` (Complete)
- Unlocks: party movement story 008; `production/epics/world-queries-and-navigation/EPIC.md` owed story 033 (real bake)
