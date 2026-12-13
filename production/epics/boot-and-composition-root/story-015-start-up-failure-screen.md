# Story 015: A refused required data file stops Boot on the start-up failure screen

> **Epic**: Boot, state and the composition root
> **Status**: Complete
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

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

- [x] **GIVEN** a `MemoryDataSource` in which one required file is broken, **WHEN** the game starts, **THEN** Boot stops after stage 3, no mode is entered (`GameFlow.start` is never called and no `FrameLoop` exists), and the start-up failure screen shows the damaged-data line, the first `STOP` entry and the log's path, with Try again and Quit, focus on Quit; and a screenshot of the screen, launched windowed with a broken file, is retained in `production/qa/evidence/story-015-start-up-failure-screen/`.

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

**Status**: [x] `tests/integration/app/app_start_up_failure_test.gd`, 5 tests, passing; screenshot `production/qa/evidence/boot-story-015-start-up-failure-screen/01-failure-screen.png`

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-010-boot-stages-2-to-6-in-order.md`; across epics, the `DataCatalog`, `ValidationReport` and `Text` stories of `production/epics/data-and-text/EPIC.md` (no stories yet)
- Unlocks: `production/epics/boot-and-composition-root/story-016-failure-screen-try-again-and-quit.md`, `production/epics/boot-and-composition-root/story-017-physics-behaviour-check.md`

---

## Completion Notes (2026-12-13)

Complete: the criterion is met by `tests/integration/app/app_start_up_failure_test.gd` (the real App over a memory copy of the shipped data with `flow/flow_modes.json` replaced by text that is not JSON): the report stops Boot, `Text` is built, Settings, Game flow, the kit and the FrameLoop are not (no FrameLoop anywhere in the tree, so `GameFlow.start` is never called); the screen, under App, shows `sys.boot.failed.title` and `.body` through `Text`, the first `STOP` entry's line, the log's path, Try again and Quit in their `Text` words, focus on Quit. With `en/sys.json` broken too, App's four English lines are shown.

- Seen failing first: `BROKEN  res://tests/integration/app/app_start_up_failure_test.gd: the suite does not load` (no `StartUpFailureScreen`, `Services.start_up_failure`, `App.boot_report`). With `_quit.grab_focus()` removed on purpose: `FAIL ... test_the_failure_screen_shows_its_words_the_first_stop_and_the_log_path_focus_on_quit` (`line 99: focus starts on Quit`); restored.
- Built: `src/app/start_up_failure_screen.gd` (`StartUpFailureScreen`, engine `Label`s and `Button`s in the default theme, no `_process`; buttons not connected: story 016); `BootStages.stage_3_failure(services, parent, report)`; `App._ready` calls it after stage 3 when the report stops Boot; `Services.start_up_failure`; `App.boot_report()` (a test seam). The four `sys.boot.failed.*` keys were already in `assets/text/en/sys.json` with notes.
- Folded in, title story 003 ruling 4: `BootStages.stage_10_check_keys(services, report)`, called by App right after stage 10, runs `Text.check_keys` on each screen owner's `text_keys()` (`TitleOwner.text_keys()`, new) into Boot's report. Test: `test_boot_stage_10_checks_each_screen_owners_text_keys_into_the_report` (title.json without `title.load`: exactly one `title.*` WARNING, `title.load`; Boot goes on) and `test_with_the_shipped_text_the_title_keys_raise_no_warning`. Seen failing with the call removed from `App._ready` on purpose: `FAIL ... line 130: the title's one key with no words is reported expected Array[String](["title.load"]), got Array[String]([])`; restored.
- Real render (1280x720, xvfb, gl_compatibility, windowed): `production/qa/evidence/boot-story-015-start-up-failure-screen/01-failure-screen.png`, launched through `tests/integration/app/start_up_failure_shot.tscn` (a test scene that breaks the file in memory, never in the repository): the four lines, `user://logs/godot.log`, Try again and Quit with Quit's focus frame.

### For the lead

1. **The log's path.** `Log` and `LogSink` report no path, and `src/core/log/` is outside this story's files, so the screen shows the engine's file log setting, `ProjectSettings` `debug/file_logging/log_path` (`user://logs/godot.log`, never absolute). Owed: a path reported by the log itself (a `LogSink` method), then the screen shows that.
2. **Evidence folder.** The story names `production/qa/evidence/story-015-start-up-failure-screen/`; the screenshot is in `production/qa/evidence/boot-story-015-start-up-failure-screen/` as the build brief asked. Rename either if one name is wanted.
3. **`ui_cancel`** with the engine defaults (`back`) is not handled yet: it has no act until story 016 gives Try again and Quit theirs.
4. GDD gap stands: game-flow.md has no criterion for rule 18's start-up case (ruled 2026-12-13, owed to the game-designer).
