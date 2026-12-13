# Story 018: In a development build the data report Notice is asked for once, over the first base mode after Boot

> **Epic**: Data catalogue and text
> **Status**: Ready
> **Layer**: Foundation (Platform; the helper lives in `src/app/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

A refused or held value that does not stop Boot must still reach a developer: in a build where `OS.is_debug_build()` is true, one Notice shows the counts by outcome and "the full list is in the log". Never over Boot, never over Exploring (Interface rule 24): over Title, or Loading in the combat room (ADR-0007 Decision 8).

**GDD**: `design/gdd/game-flow.md` (Boot; rule 18's offer), `design/gdd/interface-foundation.md` (rule 24)
**Requirement**: `TR-flow-021`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text; ADR-0006: Event architecture; ADR-0011: The interface layer; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: At Boot stage 11 App connects `src/app/data_report_notice.gd` (not in a release build) to `ModeRequests.top_changed(top)`; the first time the top is a base mode other than Boot, the handler sets `_posted` and defers `_post_report` (no `CONNECT_ONE_SHOT`); `_post_report`, run from the drain, disconnects and calls the kit's `Notices.post`; a refused request or Loading ending into Exploring first only logs (ADR-0007 Decision 8; ADR-0006 Decision 5).
**ADR Version**: ADR-0007 2026-12-12; ADR-0006 2026-12-12; ADR-0011 2026-12-13; ADR-0004 2026-12-12
**ADR status check**: all Accepted. ADR-0011 names ADR-0002 (Accepted 2026-12-13) for its world picture only, not used here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: `OS.is_debug_build()` read by App only; the helper takes the flag at construction.

**Control Manifest Rules (Foundation)**:
- Required: handlers only record or defer one named method (ADR-0006 D5); no `CONNECT_ONE_SHOT`. (ADR-0006 Avoided)
- Required: every shown word through `Text`. (ADR-0007 D9)

---

## Acceptance Criteria

*From ADR-0007 Validation 15 (the Notice half; TR-flow-021):*

- [ ] **GIVEN** a stepped App boot with a refused optional value in the data (one `REFUSED` entry) and the debug flag true, **WHEN** frames run through Boot into Title, **THEN** `Notices.post` is called exactly once, in the drain of the frame that first has Title on top, with the counts by outcome; no request is made while Boot is on top; with the same data and the flag false no helper is built and no request is made; and with no non-`STOP` entry no request is made.

---

## Implementation Notes

- File `src/app/data_report_notice.gd`; built and connected by App at stage 11 only when `OS.is_debug_build()` is true; it holds `_deferrer` as ADR-0006 Decision 8's holders do.
- Text keys for the Notice in `assets/text/en/sys.json` (`sys.data.report.*`), with notes.
- Continue is the kit's (it leaves the Notice itself); Game flow's `ModeChoices` is not told.
- The case "Loading ends into Exploring before the Notice opens": only a log line, never asked again (test it with a scripted top sequence Boot, Loading, Exploring).

---

## Out of Scope

- Boot story 015: the stop after stage 3 and the failure screen (the other half of Validation 15).
- The kit's `Notices` itself: the interface-kit epic.

---

## Files

- `src/app/data_report_notice.gd`
- `src/app/boot_stages.gd` (stage 11 line)
- `assets/text/en/sys.json` (Notice keys)
- `tests/integration/data/data_report_notice_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/data/data_report_notice_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/data-and-text/story-016-shipped-data-and-text-load-clean.md`; `production/epics/boot-and-composition-root/story-011-boot-ends-on-title.md`; across epics, the `Deferrer` (events-and-wiring), `ModeRequests.top_changed` (frame-loop-and-modes) and the kit's `Notices.post` (interface-kit, no stories yet)
- Unlocks: None
