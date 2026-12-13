# Story 027: The same views draw under Mobile with no error, and stay within 3 in 255 of Compatibility where no dynamic light falls (advisory)

> **Epic**: Period rendering and the render bridge
> **Status**: Complete (advisory)
> **Layer**: Foundation (`tests/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.1
> **Last Updated**: 2026-12-13 (built)

## Context

Compatibility is the target; Mobile and Forward+ run the same shaders and are not promised to look the same (ADR-0002 Decision 3). Nothing in the production shaders may fail to compile or run under them, so a later move of renderer (the Migration Plan's last rollback step) changes settings and strengths, never shaders. Validation 2 checks it, advisory until a build machine runs it.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 3: nothing in the production shaders may fail to compile or run under Mobile or Forward+, and no shader tests the renderer except in `screen.gdshaderinc`; the pictures differ by the measured amounts and no work is spent closing them. Validation 2: the picture test's views under Mobile on the container's software Vulkan driver draw with no error and no warning; views with no dynamic light stay within a mean of 3 in 255 of the Compatibility pictures, additive effects left out; views with a light are not compared. ADVISORY until a build machine runs it.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready (advisory).

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: Mobile on llvmpipe's Vulkan (lavapipe) was what the spikes used (Vulkan 1.4). `shadow_blur` 0.7 under Mobile and Forward+ matches Compatibility's edge (Decision 3); the runner sets it for the Mobile run only.

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Forbidden: never test the renderer anywhere but in `screen.gdshaderinc`. (ADR-0002 D3)

---

## Acceptance Criteria

*From ADR-0002 Validation 2:*

- [x] **GIVEN** every view the picture test holds, **WHEN** the picture runner draws them with `--rendering-method mobile` on the container's software Vulkan driver, **THEN** each draws with no error and no warning in the log, and each view with no dynamic light and no additive effect is within a mean of 3 in 255 of its Compatibility picture; views with a light are drawn and not compared; the result is reported as ADVISORY and never turns the Compatibility run red.

---

## Implementation Notes

- A `--renderer mobile` switch on `tests/picture/run_picture.sh`, comparing against the Compatibility kept pictures; no Mobile pictures are kept.
- Forward+ is compiled and drawn once in the same run (Decision 3 names it); not compared.
- A view marked "has a dynamic light" or "has an additive effect" in its scene is skipped from comparison by that mark, and the report lists it as not compared, by name.

---

## Out of Scope

- Moving to Mobile (the Migration Plan's rollback; a new record if ever shipped).

---

## Files

- `tests/picture/run_picture.sh`, `tests/picture/run_picture.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Integration (advisory gate)
**Required evidence**: the Mobile run's report (`bash tests/picture/run_picture.sh --renderer mobile`), kept as `production/qa/evidence/period-rendering-story-027-mobile-runs/report.md`, with every view drawn and every compared view within its line.

**Status**: [x] Created: `production/qa/evidence/period-rendering-story-027-mobile-runs/report.md` (`bash tests/picture/run_picture.sh --renderer mobile`, exit 0, 26 runs, no error or warning). The judging code has unit tests in `tests/unit/render/render_picture_measure_test.gd` (9 new, 26 in the suite).

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-013-the-picture-test.md` and the shader stories whose views it runs (014 to 024)
- Unlocks: none.

## Completion Notes

Built 2026-12-13. Status **Complete (advisory)**: the one criterion has a passing run, kept as the report. It stays ADVISORY until a build machine runs it (ADR-0002 Validation 2).

### What was built

- `PictureMeasure` (`tests/support/picture_measure.gd`): `judge_other()` (mean under `OTHER_MEAN_LIMIT` 3 in 255 against the Compatibility kept picture, no share line; every line says ADVISORY; a blank drawing is NOT RUN even for a marked view), `view_marks()` (reads `HAS_DYNAMIC_LIGHT` and `HAS_ADDITIVE_EFFECT` from a view script's constants), and the status `NOT_COMPARED`.
- `tests/picture/run_picture.gd`: `--other METHOD`. It checks that the engine runs that method, sets `shadow_blur` 0.7 on every sun a view makes, compares unmarked views under Mobile, and draws without comparing under Forward+. It keeps nothing.
- `tests/picture/run_picture.sh`: `--renderer mobile [filter]` runs the views under Mobile (compared) and under Forward+ (drawn), then every shader story's suite under Mobile and under Forward+. In this mode a WARNING line fails a run. The default run is unchanged and never calls it.
- `tests/picture/views/torch_corridor_view.gd`: marked `HAS_DYNAMIC_LIGHT`.

### Test, seen failing first

`bash tests/run.sh tests/unit/render/render_picture_measure_test.gd`: `SCRIPT ERROR: Parse Error: Static function "judge_other()" not found in base "PictureMeasure".` (and `NOT_COMPARED`, `view_marks()`), exit 3.

### Deliberate break, caught and restored

The torch view's mark set false: `PICTURE FAIL view torch_corridor: (ADVISORY, mobile against gl_compatibility) mean 37.759 in 255 (under 3.000 to pass)`, `PICTURE ADVISORY RUN FAILED: exit 1`. The mark was restored and the run passed.

### Figures

`stand_in_corridor` under Mobile against Compatibility: mean 0.360, worst 29, 0.070% over 12. `torch_corridor`: drawn, not compared.

Lead ruling needed: "every view the picture test holds" was read as the views folder (compared) plus every shader story's suite, under Mobile and under Forward+ (drawn only), so every production shader is compiled under both. The two views alone use fixture shaders, so they would not have compiled a production shader. Say whether running all 12 suites twice (about 2.5 minutes) is wanted, or only under Mobile.
Lead ruling needed: no view yet carries `HAS_ADDITIVE_EFFECT`; the mark is read but nothing sets it. A view with a glow or an added card sets it when one is added.

## Lead rulings (2026-12-14)

1. "Every view the picture test holds" means the views folder plus every shader story's suite, run under both Mobile and Forward+. About 2.5 minutes is accepted: this mode runs only on request, never in the normal Compatibility run.
2. The additive-effect mark is read but not yet used by any view. Combat presentation's first view with a glow or an added card sets it.
