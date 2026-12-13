# Story 027: The same views draw under Mobile with no error, and stay within 3 in 255 of Compatibility where no dynamic light falls (advisory)

> **Epic**: Period rendering and the render bridge
> **Status**: Ready (advisory)
> **Layer**: Foundation (`tests/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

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

- [ ] **GIVEN** every view the picture test holds, **WHEN** the picture runner draws them with `--rendering-method mobile` on the container's software Vulkan driver, **THEN** each draws with no error and no warning in the log, and each view with no dynamic light and no additive effect is within a mean of 3 in 255 of its Compatibility picture; views with a light are drawn and not compared; the result is reported as ADVISORY and never turns the Compatibility run red.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-013-the-picture-test.md` and the shader stories whose views it runs (014 to 024)
- Unlocks: none.
