# Story 013c: The rule-25 report also names gap candidates, ridden tops too small to stand on, and walkable faces with no ground kind

> **Epic**: Place pipeline
> **Status**: Complete
> **Layer**: Foundation (`tools/place/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14

## Context

Story 013 built the rule-25 report for passages, risers and slopes (its Lead ruling 5 is the method). ADR-0001's other rule-25 items are left (story 013, Lead ruling 8). The report only reports: nothing here fails the bake.

## Acceptance Criteria

- [x] **GIVEN** two walkable floors at the same height with a gap between them narrower than the walker's gap width and no floor beneath within the fall-out height, **THEN** the report names one gap candidate with its two edges and its width.
- [x] **GIVEN** a carrying part whose top holds no 1.6 m disc of walkable ground, **THEN** the report names the part's id and the largest disc it holds.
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

## Completion (2026-12-14, after story 014)

`bash tests/run.sh place_nav`: 14 passed. `bash tests/run.sh places`: 182 passed, 16 suites. `bash tests/run.sh world`: 572 passed, 63 suites. `spine_check.sh .`, `render_check.sh .` exit 0; `part_id_check.sh` 0 refused.

Files: `tools/place/bake/rule25_report.gd` (`run` takes `parts: Array[PlacePart] = []`; `_ridden_tops`, `largest_disc`; `_gaps` also starts from a part's walkable edges and finds a part's walkable ground, with reach `PART_GAP_REACH` 4.5 m when a part is on either side), `tools/place/bake/place_bake_steps.gd` (`StepNav` passes `builder.parts()`), `tests/integration/places/place_nav_test.gd` (2 tests).

- Seen failing: with the new tests calling `run(..., parts)`, the suite did not load (`Too many arguments for "run()" call`). With the parameter added and nothing built: `no line holds all of ["ridden top", "1.6 m", "test/lift/small", "box #1", "1.20 m"]` and `line 303: one gap candidate, the part's: [] expected 1, got 0` (12 passed, 2 failed).
- The first build caught a fixture fault: the row of plain floors was 4 m from the part's deck in z, a real part gap, and it was reported. The rows are now 5 m apart.
- Deliberate break 1: the search reach kept at 3.5 m. `test_a_4_m_gap_from_a_parts_top_is_a_gap_candidate_and_4_m_between_two_floors_is_none` failed: `line 303: ... [] expected 1, got 0`. Restored.
- Deliberate break 2: a ridden top reported only under 1.0 m. `test_a_carrying_part_whose_top_holds_no_1_6_m_disc_is_named_with_the_largest_disc_and_one_that_holds_it_is_not` failed: `no line holds all of [...]`. Restored: 14 passed.
- Line shape: `rule 25: ridden top holds no 1.6 m disc: part 'test/lift/small' (box #1) holds at most 1.20 m`.

Lead rulings needed:
- Lead ruling needed: "a carrying part" is every part with a walkable face. A door's 0.1 m top would then be reported. A later filter could use `kind` or a minimum top area; until then a door's top is one warning line.
- Lead ruling needed: the disc is measured in plan over the part's walkable faces, with centres on a 0.05 m grid, so the figure is exact only to 0.05 m. The faces' heights are not compared, so a stepped top counts as one floor.
- Lead ruling needed: ridden tops go between passages and gap candidates in the fixed order (story 013c ruling 3 named no place for them).
- Lead ruling needed: for gaps, each part is a body of its own at rest on layer `1 << 22` (`LAYER_RIDE`) while gaps are sought, made from the builder triangles and freed after. The collision bake's one body of every part (layer 2) is left out.

## Dependencies

- Story 013 (Complete), story 014 (parts) for the ridden-top criterion.

## Lead rulings (2026-12-14)

1. The gap figures are accepted: ADR-0001's 3.5 m reach, ground across within 0.4 m up or down, and nothing walkable down to 1 m under the place's lowest collision. The 4.5 m reach from a part, and the ridden-top criterion, are finished after story 014.
2. A gap counts only when the way across is clear at 0.45 m and 1.0 m above the edge. One line per pair of builder calls and width. Accepted.
3. The fixed line order (mesh, slopes, risers, passages, gaps, faces with no kind) is accepted.
4. The story stays In Progress until story 014 lands. Story 014's builder finishes the ridden-top criterion.

## Lead rulings (2026-12-14, after build)

1. "A carrying part" is every part with a walkable face. A door's thin top is reported as one warning line. Accepted until the place-pipeline story that adds part `kind` filters; the warning is advisory and fails nothing.
2. The disc is measured in plan on a 0.05 m grid over the part's walkable faces, heights not compared. Accepted: the figure is good to 0.05 m, which is finer than the 1.6 m disc it is checked against.
3. Ridden tops print between passages and gap candidates. This extends ruling 3's fixed order.
4. For gaps, each part is its own body at rest on `LAYER_RIDE` (`1 << 22`) while gaps are sought, then freed. Accepted; the collision bake's combined part body stays out of the gap search.

Status: Complete.
