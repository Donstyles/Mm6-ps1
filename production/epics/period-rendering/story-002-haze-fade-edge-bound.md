# Story 002: `HazeFormulas.fade_edge_bound` gives the longest edge the bake may leave beside an opening, 0.76 m at 4 m by 4 m and 0.26 m at the start values

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Logic
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

## Context

The haze colour fades from a dark room to a lighter one across an opening (ADR-0002 Decision 7). Beside and above the opening the fade is a product of linear terms, so a triangle's straight fill misses it; the bake must keep edges there no longer than `haze_fade_edge`. `HazeFormulas.fade_edge_bound(blend, side)` works that bound out again for any `haze_blend_side`, and ADR-0007's `RenderSchema` holds the `haze_fade_edge` knob to it at Boot (story 003). It is pure arithmetic and needs no bake.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0002 Key Interfaces, `HazeFormulas` (`src/render/haze_formulas.gd`, static): `fade_edge_bound(blend: float, side: float) -> float` = sqrt(6 x tolerance / (λ x difference)), tolerance 2/255 (Criterion 21), difference 166/255 (asks row 13), λ the largest eigenvalue of the 3 by 3 matrix with 0 on its diagonal, 1/(blend x side) between depth and each side term, and 1/side² between the two side terms. At 4 m and 4 m: 0.76 m (so 0.7 m passes); at side 2 m: 0.46 m; at side 1 m: 0.26 m. ADR-0007: `check_across(_check_haze_edge)` uses it.
**ADR Version**: ADR-0002 2026-12-12; ADR-0007 2026-12-12
**ADR status check**: Accepted, both. The bake that keeps the edge is ADR-0001's (Proposed) and is not built here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW (plain arithmetic)
**Engine Notes**: none; no engine call.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Global: every gameplay value is data; the two constants here (2/255, 166/255) are the record's tolerance and its stated difference, not tuning, and are named constants with their source.

---

## Acceptance Criteria

*From ADR-0002 Key Interfaces (`HazeFormulas`):*

- [ ] **GIVEN** `fade_edge_bound`, **WHEN** it is asked for (4, 4), (4, 2) and (4, 1), **THEN** it answers 0.76, 0.46 and 0.26 m (each within 0.005), so 0.7 m passes at (4, 4) and the start value `haze_fade_edge` 0.26 m passes at (4, 1); **AND** it allocates nothing and touches no engine object.

---

## Implementation Notes

- The matrix [[0, a, a], [a, 0, c], [a, c, 0]] with a = 1/(blend x side) and c = 1/side² has eigenvalues -c and (c ± sqrt(c² + 8a²)) / 2, so λ = (c + sqrt(c² + 8a²)) / 2. Worked out by the story writer and checked against the record's three figures (0.760, 0.461, 0.255); the builder may use the closed form, with a comment citing this note.
- A `blend` or `side` at or below 0 is outside every range the schema allows; answer 0.0 and let the schema's own range report it (no log here).

---

## Out of Scope

- Story 003: holding `haze_fade_edge` to this bound at Boot. Story 031: `haze_colour_at()` (Blocked).

---

## Files

- `src/render/haze_formulas.gd`
- `tests/unit/render/render_haze_formulas_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/render/render_haze_formulas_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created and passing: `tests/unit/render/render_haze_formulas_test.gd` (8 tests).

---

## Dependencies

- Depends on: none in this epic.
- Unlocks: `production/epics/period-rendering/story-003-render-knobs-checked-at-load.md`

---

## Completion Notes (2026-12-13)

In Review, not Complete: one clause of the criterion cannot be met as written (below). The function is built and tested to the record's formula.

- **Built**: `src/render/haze_formulas.gd`, `HazeFormulas` (static, `RefCounted`): `fade_edge_bound(blend, side)` with the closed form of this story's Implementation Notes, cited in its doc comment; named constants `EDGE_TOLERANCE` (2/255, Criterion 21), `COLOUR_DIFFERENCE` (166/255, asks row 13) and `FILL_ERROR_DIVISOR` (the 6 of Decision 7's lambda x L^2 / 6); `blend` or `side` at or below 0 answers 0.0 with no log.
- **Test**: `tests/unit/render/render_haze_formulas_test.gd`, 8 tests: (4, 4) 0.76, (4, 2) 0.46 and (4, 1) 0.255 within 0.005; 0.7 m at most the bound at (4, 4); the bound rises with the side; 0 for zero or negative inputs; 10,000 calls leave static memory and the object count unchanged; and the function's own source (read from the loaded `Script`, no file access) holds no allocating construct.
- **Seen failing first**: `SCRIPT ERROR: Parse Error: Identifier "HazeFormulas" not declared in the current scope.` (exit 3). Broken on purpose after green: with `c = 1 / side`, `line 18: expected 0.76 within 0.005, got 0.50984887500561`, `line 22: ... got 0.3605175968968`, `line 30: expected at most 0.50984887500561, got 0.7`. A short-lived `Array` inside the function was **not** caught by the memory check (static memory usage is current usage, and the array is freed before the second reading), so the source check was added; it then caught the `Array` (`holds [`, `holds Array`) and a `String` local (`holds "`, `holds String`). Restored; 8 pass.
- **Probe**: `OS.get_static_memory_usage()` is tracked in the 4.7.2 build (a kept 1000-element array shows +25,656 bytes; 10,000 calls of the formula show 0).
- **Deviation, Lead ruling needed**: the record's formula gives 0.7605, 0.4601 and **0.2549** m. The criterion asks 0.26 within 0.005 at (4, 1): 0.2549 is 0.00508 from 0.26, just outside. And `haze_fade_edge` 0.26 m does **not** pass at (4, 1): it is above the bound, and an edge of 0.26 m at side 1 m misses the fade by up to 2.08 in 255 at a corner (lambda x L^2 / 6 x 166 with lambda 1.1124), over Criterion 21's 2. ADR-0002 Decision 7 and the knob table say "0.26 m (the bound at 4 m and 1 m)", a figure rounded up. The test checks 0.255, this story's own worked figure. Options for the lead: (a) `haze_fade_edge` starts at 0.25 m (misses by at most 1.92 in 255), which story 003 then writes and ADR-0002's three "0.26" lines follow; or (b) story 003's `check_across` compares with a stated tolerance. Recommended (a). Story 003 should not be built against 0.26 until this is ruled.
- **Run result: N/A**: pure arithmetic with no surface; its first visible effect is the bake's edges (ADR-0001, not built).

## Lead rulings (2026-12-13)

`haze_fade_edge` starts at 0.25 m (ADR-0002 amendment 2026-12-13); the test's 0.255 at (4, 1) is the record's own bound and stands, so the AC is met against the corrected record. Story 003 builds the knob with 0.25.
