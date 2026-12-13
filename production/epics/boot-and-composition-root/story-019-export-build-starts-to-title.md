# Story 019: An exported Linux build starts to the title

> **Epic**: Boot, state and the composition root
> **Status**: Ready
> **Layer**: Foundation (Platform; Milestone 1 exit item with no module of its own)
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Milestone 1 ends when a build comes out and starts to the title. Running from the editor hides what export drops: JSON data is not a Godot resource, so an export filter that leaves it out ships a game whose first Boot stops on the failure screen. This story adds the export preset, exports for Linux (the platform the agents' container can run), and proves the exported build loads all data and text and reaches the title. Windows needs a real machine and stays open (ADR-0007 Verification Required).

**GDD**: `design/gdd/game-flow.md` (Title entered from Boot)
**Requirement**: `TR-boot-016`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is the epic's Definition of Done ("an export build for at least one desktop platform starts to the title") with ADR-0007 Validation 16.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text; ADR-0013: Performance budgets and the reference machine
**ADR Decision Summary**: ADR-0007 Guidelines: every export preset must use `export_filter="all_resources"` and include `*.json` in its include filter; Validation 16: once the project has `export_presets.cfg`, export for Linux with those filters and run headless with a flag that loads all data and text and quits. ADR-0013 Decision 9: the game export preset leaves out `src/benchmark/`, `src/debug/` and `assets/data/benchmark/`.
**ADR Version**: ADR-0007 2026-12-12; ADR-0013 2026-12-13
**ADR status check**: both Accepted. ADR-0013's Depends On names ADR-0002 (Accepted 2026-12-13), ADR-0003 and ADR-0014 (Proposed) for its rendering, save and figure rows; the export exclusions (D9) rest on none of them. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0007 measured on its probe that `.json` was exported by the default filter, read and listed, in debug and release without an include filter, and `.txt` was not; the include filter is kept anyway (Guidelines). Export needs the 4.7.2 export templates installed for the exact engine build (4.7.2.stable.official.ed1daf0bf); a release build skips REPORT checks (`ship_build`). Architecture § 19 row 10 stays open until this runs.

**Control Manifest Rules (Foundation)**:
- Required: export presets carry `*.json` and `export_filter="all_resources"`. (ADR-0007 Guidelines)
- Required: the game export preset leaves out `src/benchmark/`, `src/debug/` and `assets/data/benchmark/`. (ADR-0013 D9)
- Forbidden: `load()` of a `.json` under `src/`. (ADR-0007 D3)
- Guardrail: start-up 3 s target, 10 s ceiling. (ADR-0013 D6)

---

## Acceptance Criteria

*From the epic's Definition of Done and ADR-0007 Validation 16:*

- [ ] **GIVEN** an `export_presets.cfg` with a Linux preset using `export_filter="all_resources"`, `*.json` in its include filter, and `src/benchmark/`, `src/debug/` and `assets/data/benchmark/` excluded, **WHEN** the game is exported and the build is run, **THEN** run headless with the load-and-quit flag it loads all data and text with no `STOP` entry and exits 0, and run windowed it reaches the title, with a screenshot of the exported build's title retained in `production/qa/evidence/story-019-export-build-starts-to-title/`.

---

## Implementation Notes

*Derived from ADR-0007 Guidelines and Validation 16, and ADR-0013 Decision 9:*

- The load-and-quit flag is named by ADR-0007 Validation 16 but not specified. A suggested shape, to confirm with the lead programmer when built: a user command-line argument App reads (`OS.get_cmdline_user_args()`, in `src/app/`) that runs stages 1 to 3, leaves the report in the log and quits with 0, or 1 when a `STOP` entry exists.
- Set `commands.build` in `project.yaml` through `/project-settings` once the preset exists, naming the preset as written (`project.yaml`: "never guess a preset name"). Changing `project.yaml` is that skill's job, not this story's code.
- Export with `godot --headless --export-release "<preset>" <path>` (and debug, which shows the development Notice); the check script runs both.
- **Export templates (corrected 2026-12-13)**: the 4.7.2 templates are already installed in the container at `~/.local/share/godot/export_templates/4.7.2.stable`, and `.github/workflows/measure-kit.yml` already exports builds in CI, so no download is needed. Run `godot --version` first and confirm it reads `4.7.2.stable.official.ed1daf0bf`.

---

## Out of Scope

- A Windows or macOS export: needs a real machine (ADR-0007 Verification Required (1)).
- The benchmark export preset: the measuring-and-budgets epic.
- Release packaging, store metadata, signing: `/release-checklist`, later milestones.

---

## Files

- `export_presets.cfg`
- `src/app/app.gd` (the load-and-quit flag)
- `tools/ci/export_check.sh`
- `tests/integration/export/export_build_test.gd` (runs the check script)
- `production/qa/evidence/story-019-export-build-starts-to-title/01-exported-title.png`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/export/export_build_test.gd` (or the check script's logged run) passing; and, since the exported title is player-observable, a retained screenshot in `production/qa/evidence/story-019-export-build-starts-to-title/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-018-whole-game-boot-test.md`
- Unlocks: None (closes the epic's Milestone 1 exit items)
