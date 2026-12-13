# Story 013: The picture test draws fixed views under Compatibility on llvmpipe and fails any view more than 2 in 255 off its kept picture, and never passes a view it could not compare

> **Epic**: Period rendering and the render bridge
> **Status**: Ready
> **Layer**: Foundation (`tests/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: Not started (set by /dev-story)

## Context

ADR-0002 Validation 1 keeps the look true: a fixed set of views drawn in the agents' container under Compatibility on llvmpipe and compared with pictures kept from that same driver. The shader stories (014 onward) each add their views and their measured checks to it. Until the production gorge exists, stand-in views on hand-built geometry are used (the record names the look test's views and the light spike's corridor as the stand-ins). The headless runner (`bash tests/run.sh`) draws nothing, so the picture test has its own runner under xvfb.

**GDD**: none (system 4 Period rendering has no GDD); `docs/architecture/adr-0002-rendering-path.md` stands in.
**Requirement**: none of this module's own.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: Validation 1: views drawn in the container under Compatibility on llvmpipe, compared with pictures kept from that driver; pass at a mean difference under 2 in 255 and under 0.1% of pixels off by more than 12; views with a torch and a shot's light among them; kept pictures replaced only with a written reason; the look test's views and the light spike's corridor stand in until the production gorge exists. ADR-0013 Decision 10: blocking suites assert work done, never time.
**ADR Version**: ADR-0002 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: Accepted, both. The gorge views (Blocked, ADR-0001) are not built here. Ready, with lead decision 5 (where the picture suites live).

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: xvfb with Mesa llvmpipe under `gl_compatibility` (driver `opengl3`) is how every earlier screenshot in `production/qa/evidence/` was taken. Read the frame with `get_viewport().get_texture().get_image()` after `RenderingServer.frame_post_draw`.

**Control Manifest Rules (Test Rules)**:
- Tests are deterministic: no machine time, no unseeded chance. (coding-standards)
- Player-visible stories keep a screenshot in `production/qa/evidence/`. (coding-standards; ADR-0013 D11)
- Blocking suites assert work done, never time taken. (ADR-0013 D10)

---

## Acceptance Criteria

*From ADR-0002 Validation 1 (the comparison and its rule for kept pictures):*

- [ ] **GIVEN** a view scene and its kept picture, **WHEN** the picture runner draws it under xvfb, **THEN** it prints the view's mean difference and its share of pixels off by more than 12, passes at under 2 and under 0.1%, and a planted change (one quad's colour moved by 20 in 255 over 1% of the picture) fails, naming the view; the runner exits 0 only when every view passed.
- [ ] **GIVEN** a view with no kept picture, or a run whose method is not `gl_compatibility` or whose driver is not llvmpipe, **WHEN** the runner reaches it, **THEN** it reports that view NOT RUN with the reason and exits non-zero, never as passed; **AND** a kept picture is replaced only through a flag that writes the view, the date and a reason line into the kept pictures' log.

---

## Implementation Notes

- Lead decision 5: the suites live in `tests/picture/` with their own runner `tests/picture/run_picture.sh` (xvfb-run, `--rendering-method gl_compatibility` checked, not forced), beside `tests/perf/`, and not under `tests/integration/`, because `bash tests/run.sh` is headless and would find them there.
- Kept pictures in `tests/picture/kept/`, their log in `tests/picture/kept/REPLACED.md`. A suite may also write named screenshots into `production/qa/evidence/<story folder>/` for its story's evidence.
- Stand-in geometry is hand-built in `tests/fixtures/render/` (a floor and walls with vertex colours and `CUSTOM0` written by the fixture, a corridor, a box caster). No prototype file is copied (Migration Plan). The look test's figures (yardstick mean 0.000, max 1) are the numbers the first kept pictures are checked against before they are kept.
- One measuring helper (mean, share over 12, the ratio of one region to another) in `tests/support/picture_measure.gd`, so each shader story's own figures (0.679, 127 in 255 and so on) come from the same code.

---

## Out of Scope

- The gorge views and their pictures (Blocked, ADR-0001; listed in EPIC.md). Mobile's run (story 027). Any shader (014 onward).

---

## Files

- `tests/picture/run_picture.sh`, `tests/picture/run_picture.gd`, `tests/picture/kept/REPLACED.md`
- `tests/support/picture_measure.gd`
- `tests/picture/picture_runner_selfcheck.gd` (the planted change and the NOT RUN cases)
- `tests/fixtures/render/` (the first stand-in scene)

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/picture/picture_runner_selfcheck.gd` passing under `bash tests/picture/run_picture.sh`, watched failing on the planted change and on a view with no kept picture.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-001-the-renderer-is-compatibility.md`, `story-006-world-display-and-world-viewport.md` (views draw through `WorldViewport` at 960 by 540)
- Unlocks: stories 014 to 024, 027 and 028 of this epic.
