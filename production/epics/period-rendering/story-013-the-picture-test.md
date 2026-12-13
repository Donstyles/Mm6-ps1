# Story 013: The picture test draws fixed views under Compatibility on llvmpipe and fails any view more than 2 in 255 off its kept picture, and never passes a view it could not compare

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`tests/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a view scene and its kept picture, **WHEN** the picture runner draws it under xvfb, **THEN** it prints the view's mean difference and its share of pixels off by more than 12, passes at under 2 and under 0.1%, and a planted change (one quad's colour moved by 20 in 255 over 1% of the picture) fails, naming the view; the runner exits 0 only when every view passed.
- [x] **GIVEN** a view with no kept picture, or a run whose method is not `gl_compatibility` or whose driver is not llvmpipe, **WHEN** the runner reaches it, **THEN** it reports that view NOT RUN with the reason and exits non-zero, never as passed; **AND** a kept picture is replaced only through a flag that writes the view, the date and a reason line into the kept pictures' log.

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

**Status**: [x] Created: `tests/unit/render/render_picture_measure_test.gd` (17 tests, headless) and `tests/picture/picture_runner_selfcheck.gd` (11 checks, under `bash tests/picture/run_picture.sh`), both passing; the kept picture is copied to `production/qa/evidence/period-rendering-story-013-picture-test/stand_in_corridor_kept.png`.

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-001-the-renderer-is-compatibility.md`, `story-006-world-display-and-world-viewport.md` (views draw through `WorldViewport` at 960 by 540)
- Unlocks: stories 014 to 024, 027 and 028 of this epic.

---

## Completion Notes (2026-12-13)

Built by the technical artist under the lead's authority.

**What was built**
- `tests/support/picture_measure.gd` (`PictureMeasure`): the one measuring helper. `compare` (mean over every pixel and the three RGB channels in 8-bit steps, share of pixels whose largest channel difference is over 12, the worst pixel with its kept and drawn colours), `judge` (PASS, FAIL or NOT RUN, with a line naming the view, the figures and the worst pixel), `renderer_problem`, `is_blank`, `region_mean`, `region_ratio`.
- `tests/picture/run_picture.gd`: draws each `tests/picture/views/*_view.gd` through `WorldDisplay`'s `WorldViewport`, sized 960 by 540 by the real `RenderBridge` from a 1920 by 1080 `FixedWindowSize`, and judges it against `tests/picture/kept/<view>.png`. Exit 0 all passed, 1 a fail, 2 NOT RUN. `--keep <view> --reason "..."` is the only way a kept picture is written.
- `tests/picture/run_picture.sh`: story 014's minimal runner replaced (its filter and `-- extra engine args` kept). Runs every `*_picture.gd` (so `run_picture.gd` and story 014's suite) and the selfcheck; the `--keep` form; exit 2 for NOT RUN; time limit per suite raised from 180 to 300 s.
- `tests/picture/picture_runner_selfcheck.gd`: the runner in child processes: the kept views pass; the planted change fails naming `planted` (seen: mean 0.211, 1.056% over 12, worst pixel (347, 233) off by 20: kept 140,120,90 drawn 160,140,110); no kept picture is NOT RUN; a headless run is NOT RUN ("the driver is '', not llvmpipe"); `--keep` with no reason is refused and writes nothing; `--keep` with a reason writes the picture and the log line, and the view then passes.
- Stand-in: `tests/fixtures/render/stand_in_corridor.gd` (hand-built corridor, tiled floor, shaded walls, end wall, box, patch quad of about 1.06% of the picture; vertex colours and `CUSTOM0`), `tests/fixtures/render/spatial_test_vertex_colour.gdshader`, `tests/picture/views/stand_in_corridor_view.gd`, `tests/fixtures/render/picture_planted/planted_view.gd`.
- Kept pictures: `tests/picture/kept/stand_in_corridor.png`, the log `tests/picture/kept/REPLACED.md`, and `.gdignore` so the engine never imports them. First kept with `bash tests/picture/run_picture.sh --keep stand_in_corridor --reason "..."`: two draws, mean 0.000, worst 0 (the look test's yardstick, mean 0.000 and max 1, held). The builder looked at it: the corridor, the box and the patch quad, as built; a lead look is still owed.
- `tests/README.md` gained "Picture tests"; `docs/architecture/control-manifest.md` gained `tests/picture/` in the folder table and one Test Rules line (EPIC ruling 5, marked "picture test").

**Seen failing first** (stub `PictureMeasure` that passed everything; `bash tests/run.sh unit/render/render_picture_measure`, exit 1, 2 passed, 15 failed):
- `test_view_off_by_3_fails_naming_view_and_worst_pixel`: `line 60: PICTURE PASS view stand_in_test expected "FAIL", got "PASS"`; `line 65: expected Vector2i(17, 23), got Vector2i(0, 0)`
- `test_view_off_by_1_and_2_passes`: `line 45: expected 1.5 within 0.001, got 0.0`
- `test_missing_kept_picture_is_not_run_never_passed`: `line 99: ... expected "NOT RUN", got "PASS"`; `line 100: expected false`
- `test_empty_kept_picture_is_not_run`: `line 106: ... expected "NOT RUN", got "PASS"`
- `test_wrong_size_picture_fails_naming_both_sizes`: `line 114: ... expected "FAIL", got "PASS"`; `line 115: expected false`
- `test_blank_drawn_picture_is_not_run_even_against_a_blank_kept_one`: `line 129: ... expected "NOT RUN", got "PASS"`
- `test_no_drawn_picture_is_not_run`: `line 121: ... expected "NOT RUN", got "PASS"`
- `test_no_renderer_is_not_run`: `line 136: ... expected "NOT RUN", got "PASS"`
- `test_mobile_renderer_is_not_run`: `line 143`; `test_driver_not_llvmpipe_is_not_run`: `line 148`; both `expected "NOT RUN", got "PASS"`
- `test_one_percent_moved_by_20_fails_on_the_share_over_12`: `line 78: ... expected "FAIL", got "PASS"`; `test_share_over_12_at_a_tenth_of_a_percent_fails`: `line 94`; `test_mean_exactly_2_fails_as_the_record_says_under_2`: `line 71`
- `test_compare_reports_mean_share_and_worst`: `line 155: expected 2.0 within 0.001, got 0.0`; `test_region_ratio_divides_one_region_mean_by_another`: `line 164: expected 100.0 within 0.001, got 0.0`
- Passing against the stub, as a stub that says PASS must: `test_identical_view_passes_with_mean_0`, `test_share_over_12_under_a_tenth_of_a_percent_passes`.
The selfcheck was written with the runner, so its first failures were seen through breaks 1b and 3 below.

**Deliberate breaks** (each applied with sed, seen caught, restored; `cmp` with the backup confirmed each restore):
1. Share over 12 ignored (`ok` on the mean alone): unit exit 1, `test_one_percent_moved_by_20_fails_on_the_share_over_12` and `test_share_over_12_at_a_tenth_of_a_percent_fails` fail. 1b, the same break through the runner: selfcheck exit 1, `the planted change fails, naming the view: exit 0 (wanted 1), no line 'PICTURE FAIL view planted'`.
2. A missing kept picture judged PASS: unit exit 1, the two missing and empty kept tests fail.
3. The runner exits 0 when a view is NOT RUN: selfcheck exit 1, the no-kept and the headless cases fail (`exit 0 (wanted 2)`).
4. Renderer and driver never checked: unit exit 1, the no-renderer, Mobile and not-llvmpipe tests fail. (Headless, the runner would still say NOT RUN, as the dummy renderer draws a blank picture.)
5. Mean divided by pixels, not by pixels times channels: unit exit 1 (`got 6.0`, `got 4.5`).
6. Worst pixel always (0, 0): unit exit 1, `expected Vector2i(17, 23), got Vector2i(0, 0)`.

**Runs** (each exit 0): `bash tests/run.sh tests/unit/render` 62 tests; `bash tests/run.sh tests/integration/render` 33; `bash tests/run.sh tests/unit` 1290; `bash tests/support/selfcheck.sh`; `bash tools/ci/spine_check.sh .`; `bash tests/picture/run_picture.sh` (3 suites: story 014's 63 checks, 1 view passed, selfcheck 11 checks); `bash tests/picture/run_picture.sh render_screen_and_haze` prints `PICTURE PASS render_screen_and_haze: 63 checks`.

**Lead ruling needed:**
1. A mean of exactly 2.0 fails: ADR-0002 says "under 2", the story title says "more than 2". The record was followed; `test_mean_exactly_2_fails_as_the_record_says_under_2` pins it.
2. A picture of the wrong size is FAIL (a compared result), not NOT RUN; a drawn picture of one colour is NOT RUN as blank (a view always has structure).
3. The driver is checked by the adapter name containing "llvmpipe" (`RenderingServer.get_video_adapter_name()`); the method must be `gl_compatibility`. The driver name (`opengl3`) is printed, not checked.
4. Views draw through `WorldDisplay` and `RenderBridge` with the start render knobs from `RenderDataFactory` (the test factory) and a fixed 1920 by 1080 window, not through Boot and the shipped knobs. A change to the start `msaa` knob changes every kept picture.
5. The only view is the hand-built corridor, unlit (vertex colours through `to_screen`). The torch and shot-light views ADR-0002 asks for come with stories 017 and 023, when a light shader exists; the look test's views are not ported (no prototype file copied).
6. `--keep` refuses unless two draws agree within 1 step, and writes the date from the machine clock (a keep tool, never a test). It appends to `REPLACED.md`; the reviewer reads the new picture before commit.
7. The stand-in is a script (`stand_in_corridor.gd`), not a `.tscn`, so the planted view can extend it.
8. Manifest version line not bumped: the amendment is recorded in the version note as the earlier same-day amendments were. Bump to 2026-12-13.3 if the lead wants Ready stories re-checked against it.
9. `tests/picture/kept/.gdignore` keeps the kept PNGs out of the engine's import, so the files are read by absolute path.


## Lead rulings (2026-12-14)

1. **A mean of exactly 2.0 fails.** ADR-0002's "under 2" is the record; the title's "more than 2" is loose wording. Accepted.
2. **A wrong-size picture is a FAIL; a one-colour drawn picture is NOT RUN** (blank). Accepted.
3. **Driver check:** "llvmpipe" in the adapter name and the method `gl_compatibility`, both checked; the driver name is printed only. Accepted: the kept pictures are only promised on that software path.
4. **Views use the test factory's start knobs**, not Boot's shipped knobs. Accepted: a change to the start `msaa` knob re-keeps every picture on purpose, with a reason in `REPLACED.md`.
5. **The only view is the stand-in corridor.** The torch and shot-light views come with stories 017 and 023. The look test's views are not ported: they are a prototype.
6. **`--keep`** needs two draws within 1 step and dates its log line from the machine clock. Accepted: it is a tool, never a test.
7. **The stand-in is a script**, so the planted view can extend it. Accepted.
8. **No manifest version bump.** The picture-test line is test infrastructure and changes no Ready story's rules.
9. **Kept pictures are read by absolute path** because `.gdignore` hides them from the import. Accepted.
10. **Story 014's suite no longer rewrites its stills** on a normal run (lead fix, 2026-12-14): it writes them only with `-- --stills`, so a test run never changes signed-off evidence. The signed-off stills were restored from git.
11. The lead looked at `tests/picture/kept/stand_in_corridor.png`: the corridor, the box and the patch drew as built. Story Complete.
