# Story 015: A refused required data file stops Boot on the start-up failure screen

> **Epic**: Boot, state and the composition root
> **Status**: Ready
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

If a data file the game needs is missing or refused at start, there is no mode table to enter and no kit to draw with, since either may be what failed. Game flow rule 18 still promises the player is never left stuck: the game says what is wrong and offers to try again or quit. ADR-0007 Decision 8 puts that one step before the modes: App checks the data report after stage 2, runs stage 3 (`Text`, for the screen's words) and nothing after, and draws its own screen from plain engine `Control`s. This is the epic's one registered requirement.

**GDD**: `design/gdd/game-flow.md` (rule 18, "Data that cannot be read at start")
**Requirement**: `TR-flow-020`
*Requirement text lives in `docs/architecture/tr-registry.yaml`, read fresh at review time.*

**ADR Governing Implementation**: ADR-0007: Data, configuration and text; ADR-0005: State management and dependency injection; ADR-0004: Frame order, modes and clocks
**ADR Decision Summary**: ADR-0007 Decision 8: App checks `report.stops_boot()` after stage 2; if true it runs stage 3 and nothing after it (no Settings, Game flow or world; ADR-0004's frame 1 never comes) and shows the start-up failure screen: engine `Control`s in the engine's default font and theme, their own focus and `pressed` signals; a line that the data is damaged, the first `STOP` entry, the log's path; Try again and Quit. Focus starts on Quit; `back` is the engine's `ui_cancel` with its built-in defaults. Words from `Text` (`sys.boot.failed.title`, `.body`, `.try_again`, `.quit`); if the English `sys` table fails too, App's four English lines in code. ADR-0004 Decision 4: on a start-up failure App never calls `start` and no FrameLoop runs.
**ADR Version**: ADR-0007 2026-12-12; ADR-0005 2026-12-12; ADR-0004 2026-12-12
**ADR status check**: all Accepted. ADR-0007 depends on ADR-0004 and ADR-0005 (Accepted); ADR-0005's ADR-0003 dependency covers the save only. The epic's requirements table also lists ADR-0011 (Accepted; its ADR-0002 part is the world picture, untouched): the failure screen is outside the kit and the modes and uses neither (ADR-0007 D8). Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: ADR-0007 Knowledge Risk is LOW for the APIs used (file reading, JSON, text); the engine as a whole is HIGH. The screen uses engine `Control`s, their default theme, focus and `ui_cancel`; check focus behaviour against 4.6's split focus (ADR-0011's Engine Notes) before relying on `grab_focus` defaults.

**Control Manifest Rules (Foundation)**:
- Required: one `Schema` subclass per module folder; a refused required file stops Boot. (ADR-0007 D2)
- Required: every shown word goes through `Text.line`, except App's last-resort lines. (ADR-0007 D9, Guidelines)
- Forbidden: `tr(`, `TranslationServer`. (ADR-0007 D9)
- Forbidden: `_process` outside FrameLoop (the screen reacts to its own `pressed` signals, not to a polling step). (ADR-0004 D1)
- Forbidden: an absolute path in logs; the log's path shown is the one the log reports. (ADR-0015 G1, for paths in general)
- Guardrail: none.

---

## Acceptance Criteria

*From Game flow rule 18 ("Data that cannot be read at start") and ADR-0007 Decision 8 and Validation 15:*

- [ ] **GIVEN** a `MemoryDataSource` in which one required file is broken, **WHEN** the game starts, **THEN** Boot stops after stage 3, no mode is entered (`GameFlow.start` is never called and no `FrameLoop` exists), and the start-up failure screen shows the damaged-data line, the first `STOP` entry and the log's path, with Try again and Quit, focus on Quit; and a screenshot of the screen, launched windowed with a broken file, is retained in `production/qa/evidence/story-015-start-up-failure-screen/`.

---

## Implementation Notes

*Derived from ADR-0007 Decision 8 and Guidelines:*

- The screen lives in `src/app/` (architecture § 4.1's App row: "the start-up failure screen (ADR-0007 Decision 8)"). It is built in code by App, like every App-made Node; it is not a kit screen and not a mode.
- "Accepted as off-style": the engine's default font and theme, because the kit or the fonts may be what failed.
- `back` is `ui_cancel` with the engine's built-in defaults, because Input's bindings may be the failed file.
- Words: `sys.boot.failed.title`, `.body`, `.try_again`, `.quit` from `Text`; only if the English `sys` table also fails, App's four English lines in code (the only words in the game not from a table). Add the four keys with English notes to the `sys` table (ADR-0007 D9: every English entry has a note).
- The first `STOP` entry comes from `ValidationReport`; the log's path is what the log reports, never `OS.get_user_data_dir` or `globalize_path`.
- For the screenshot, start the game with a broken file reachable from a launch argument or a test scene (run-and-observe step 2), never by breaking a shipped data file in the repository.
- **Gap to note**: game-flow.md has no acceptance criterion of its own for rule 18's start-up case (AC-20 covers a failed Loading only), so this criterion is taken from the rule's text and ADR-0007 Validation 15. Ruled 2026-12-13 (technical director): one criterion is owed, for rule 18's start-up case (the next free AC number). The game-designer writes it as a revision of the Approved GDD, with the owner's approval; this story's criterion stands until then and is checked against it when it lands.

---

## Out of Scope

- Story 016: what Try again and Quit do.
- Story 017: the physics behaviour check, whose failure uses this same screen, naming the check.
- The development data report Notice (TR-flow-021): a separate Notice over the first base mode, not this screen.
- `DataCatalog`, `ValidationReport`, `Text`: the data-and-text epic.

---

## Files

- `src/app/start_up_failure_screen.gd`
- `src/app/boot_stages.gd` (the stop after stage 3)
- `assets/text/en/sys.json` (the four `sys.boot.failed.*` keys, if the data-and-text epic has not added them)
- `tests/integration/app/app_start_up_failure_test.gd`
- `production/qa/evidence/story-015-start-up-failure-screen/01-failure-screen.png`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: a retained screenshot of the start-up failure screen in `production/qa/evidence/story-015-start-up-failure-screen/`; and `tests/integration/app/app_start_up_failure_test.gd` for the stop, passing under `bash tests/run.sh`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`; across epics, the `DataCatalog`, `ValidationReport` and `Text` stories of `production/epics/data-and-text/EPIC.md` (no stories yet)
- Unlocks: `production/epics/boot-and-composition-root/story-016-failure-screen-try-again-and-quit.md`, `production/epics/boot-and-composition-root/story-017-physics-behaviour-check.md`
