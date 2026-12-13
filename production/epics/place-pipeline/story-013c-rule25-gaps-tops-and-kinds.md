# Story 013c: The rule-25 report also names gap candidates, ridden tops too small to stand on, and walkable faces with no ground kind

> **Epic**: Place pipeline
> **Status**: In Progress (3 of 4 criteria done; the ridden-top criterion waits on story 014, parts)
> **Layer**: Foundation (`tools/place/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-13

## Context

Story 013 built the rule-25 report for passages, risers and slopes (its Lead ruling 5 is the method). ADR-0001's other rule-25 items are left (story 013, Lead ruling 8). The report only reports: nothing here fails the bake.

## Acceptance Criteria

- [x] **GIVEN** two walkable floors at the same height with a gap between them narrower than the walker's gap width and no floor beneath within the fall-out height, **THEN** the report names one gap candidate with its two edges and its width.
- [ ] (Open: story 014, parts, is not built, so there is no carrying part to test. Left for after 014.) **GIVEN** a carrying part whose top holds no 1.6 m disc of walkable ground, **THEN** the report names the part's id and the largest disc it holds.
- [x] **GIVEN** a walkable collision face with no ground kind, **THEN** the report names the builder call that made it.
- [x] **GIVEN** the fixture court, **THEN** the report's lines are the same on two bakes and in a fixed order.

## Files

- `tools/place/bake/rule25_report.gd`, `tests/integration/places/place_nav_test.gd`

## Test Evidence

**Status**: [~] Three criteria passing, 2026-12-13, Godot 4.7.2 headless; the ridden-top criterion is open (story 014)

Files changed: `tools/place/bake/rule25_report.gd` (`_gaps`, `_no_kind`, the fixed order), `tests/integration/places/place_nav_test.gd` (3 tests; `_rule25_place` split into `_rule25_into`), `tests/integration/places/place_bake_nav_step_test.gd` (the court's rule-25 lines compared between the two bakes).

- Seen failing (tests first): `line 257: one gap candidate: [] expected 1, got 0`; `no line holds all of ["no ground kind", "quad #1"]`; `line 297: each kind of line once, in the fixed order` (9 passed, 3 failed).
- The first passing run then caught a fixture fault: the fixture's rows were themselves 2 m apart, a real gap, and were reported. The rows were moved more than 3.5 m apart.
- Deliberate break: `_gaps` without the floor-beneath test (`if blocked:` only). The gap test failed: `line 257: one gap candidate: [...quad #1 ... quad #2..., ...quad #3 ...]` with two lines. Restored: 12 passed.
- Report line shape: `rule 25: gap candidate 2.00 m wide, nothing below: quad #1 edge (4.00, 0.00, 0.00)-(4.00, 0.00, 4.00) to quad #2 edge (6.00, 0.00, 0.00)-(6.00, 0.00, 4.00)`; `rule 25: no ground kind on a walkable face: quad #1 at ...`.
- `bash tests/run.sh places`: 170 passed, 0 failed, 15 suites. `bash tools/ci/part_id_check.sh`: 0 refused.

Lead rulings needed (each was chosen to keep going):
- Lead ruling needed: 1. "The walker's gap width" and "the fall-out height" have no figure the bake can read. Chosen: ADR-0001 Decision 15's 3.5 m reach (`GAP_REACH`), with ground across within `step_height` (0.4 m) up or down of the edge. "Nothing below" means no walkable ground below the gap's middle down to 1 m under the place's lowest collision, which is below any fall-out height the manifest can give. The 4.5 m reach from a part waits on story 014.
- Lead ruling needed: 2. A gap candidate needs the way across clear at 0.45 m and 1.0 m above the edge, so floors on either side of a wall are not reported. It is one line per pair of builder calls and width, and the first edge found (builder order) names it.
- Lead ruling needed: 3. The fixed order is the mesh line, slopes, risers (builder order), passages (by place), gap candidates (sorted by text), then faces with no kind (builder order).

## Dependencies

- Story 013 (Complete), story 014 (parts) for the ridden-top criterion.

## Lead rulings (2026-12-14)

1. The gap figures are accepted: ADR-0001's 3.5 m reach, ground across within 0.4 m up or down, and nothing walkable down to 1 m under the place's lowest collision. The 4.5 m reach from a part, and the ridden-top criterion, are finished after story 014.
2. A gap counts only when the way across is clear at 0.45 m and 1.0 m above the edge. One line per pair of builder calls and width. Accepted.
3. The fixed line order (mesh, slopes, risers, passages, gaps, faces with no kind) is accepted.
4. The story stays In Progress until story 014 lands. Story 014's builder finishes the ridden-top criterion.
