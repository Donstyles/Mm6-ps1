# Story 003: The title's "new game" and "load" entries are Unavailable with a reason, and keep their place and focus

> **Epic**: Title screen
> **Status**: In Progress
> **Layer**: Presentation (`src/ui/screens/title/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

The epic's scope: an entry with nothing behind it yet (starting a game before Milestone 2's place exists, loading before Save and load) is shown Unavailable, which Interface foundation's rule 8 allows: unavailable keeps its place and focus, and its reason shows on the reason line. Quit is the one usable entry (story 005).

**GDD**: `design/gdd/interface-foundation.md` (rule 8, rule 41's refusal cue); `design/gdd/game-flow.md` (Title to Loading "when the player starts or loads a game")
**Requirement**: `TR-title-003`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0011: The interface layer; ADR-0007: Data, configuration and text
**ADR Decision Summary**: ADR-0011 Decision 3: `set_unavailable(reason_key)` keeps place and focus (rule 8), the reason shown on the reason line; Decision 9: words from `Text` keys, checked by `Text.check_keys` at Boot. ADR-0007 Decision 9: every shown word lives in `assets/text/<lang>/<group>.json`.
**ADR Version**: ADR-0011 2026-12-13; ADR-0007 2026-12-12
**ADR status check**: both Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0011 HIGH (see story 002).

**Control Manifest Rules (Presentation, ADR-0011)**:
- Required: words come through Text. (ADR-0011 D9)
- Required: the kit's cues are asked of Sound from the kit step only. (ADR-0012 D5)

---

## Acceptance Criteria

*From Interface foundation rule 8 (its AC-10's shape) applied to the title:*

- [ ] **GIVEN** the title shown with entries "new game", "load" and "quit" in that order, the first two Unavailable, and a `RecordingSoundRequests`, **WHEN** `navigate` down fires from the first entry, **THEN** focus rests on "load" and then on "quit"; **WHEN** focus is on "new game" or "load", **THEN** the reason line shows that entry's reason from its `title.*` text key, and `confirm` asks for the refusal cue once, asks Game flow for nothing and changes no mode; and every word on the screen comes from a key in `assets/text/en/title.json` that passed `Text.check_keys` at Boot.

---

## Implementation Notes

- Keys (group `title`): `title.name` (the game's working title), `title.new_game`, `title.load`, `title.quit`, `title.new_game.unavailable` ("Comes with the first place", or the writer's words), `title.load.unavailable`. Each entry carries a `note` for the writer, as `sys.json` does.
- Starting a game asks `request_loading` when Milestone 2's first place exists; that is a later story of this epic, written with system 35's GDD.

---

## Out of Scope

- Story 004: how the entries look. Story 005: Quit's act.

---

## Files

- `src/ui/screens/title/title_screen.tscn`, `src/ui/screens/title/title_screen.gd`
- `assets/text/en/title.json`
- `tests/integration/title/title_entries_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/title/title_entries_test.gd`, passing under `bash tests/run.sh`.

**Status**: [ ] Partly: `tests/integration/title/title_entries_test.gd`, 5 tests, passing; the reason line is closed (kit 011); the refusal cue on the title and the Boot key check are open

---

## Dependencies

- Depends on: `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`; `production/epics/interface-kit/story-011-unavailable-keeps-place-focus-and-reason.md`
- Unlocks: `production/epics/title-screen/story-004-title-look-follows-the-art-bible.md`

## Completion Notes (2026-12-13)

NOT complete. Parts of the acceptance criterion are met. Three are open, and each depends on something outside this story.

- Met (`tests/integration/title/title_entries_test.gd`, 4 tests, on the real Boot's title): "new game" and "load" are Unavailable through `set_unavailable(true, reason_key)` with `title.new_game.unavailable` and `title.load.unavailable`, and they keep focus. Quit is usable. `navigate` down from "new game" rests on "load" (drawn Unavailable with focus) and then on "quit". `confirm` on an Unavailable entry is the screen's (`TitleScreen._act` returns true), asks Game flow for nothing and changes no mode. Every key the screen shows is in `assets/text/en/title.json` with a `note`, and passes `Text.check_keys` when the test calls it.
- Seen failing first: `BROKEN  res://tests/integration/title/title_entries_test.gd: the suite does not load` (no `TitleScreen` yet).
- Open: (1) the reason line: the kit has no reason line yet. Its home is interface-kit story 011, which is Ready, not done. The screen keeps each entry's reason key (`reason_key_of`). (2) The refusal cue: the kit takes no `SoundRequests` and asks no cue. That is interface-kit story 015, and ADR-0012 D5 says the cue is asked from the kit step only, so the screen does not ask for it. (3) "passed `Text.check_keys` at Boot": no Boot stage calls `Text.check_keys` today, so the test calls it directly. (4) The test drives `navigate` through the kit's `Focus` with a `ScriptedInputActions`, because the real `InputSystem` in a booted App cannot be scripted. A rig with a scripted Input through `kit.step_interface` would test the whole path.

### Lead rulings (2026-12-13)

1. **`TitleOwner` in `Services`:** ADR-0005 G13 wants a field per module. Owed: a `title_owner` field in `services.gd` with the next story that touches it (title 004 or 005).
2. **OverWorld hidden under any sheet on top:** stands. A sheet covers the world by definition.
3. **Kit frees kept screens in predelete:** kept as a safety net, like App's bus cleanup.
4. **`Text.check_keys` at Boot:** yes. Boot stage 10 checks each screen owner's `text_keys()`; owed to the boot epic with the start-up failure screen (boot story 015).
5. **Reason wording:** placeholders are fine; the writer owns the final words.
6. **Stale stage 10 comment:** fixed by the lead.
7. Story 003 stays In Progress until kit 011 (reason line), kit 015 (refusal cue) and the Boot key check land.

### Update (2026-12-13, kit story 011 landed)

Still In Progress (ruling 7).

- Closed: (1) the reason line. `test_the_reason_line_shows_the_focused_entrys_reason_words_and_nothing_on_quit` (real Boot's title): with focus on "new game", then "load", the title's `ReasonLine` shows `title.new_game.unavailable`, then `title.load.unavailable`, in their words from `Text`; on "quit" it is empty. Written after the kit code, so seen failing by removing `_show_reason()` from `Kit.present` on purpose: `FAIL ... test_the_reason_line_shows_the_focused_entrys_reason_words_and_nothing_on_quit`; restored.
- Changed under (2): the kit now asks for the refusal cue itself on `confirm` over an Unavailable piece (kit 011, proven at the kit with `RecordingSoundRequests`), so `TitleScreen._act` never sees that press. Open: a test of the cue on the title itself, which needs a rig with the real title and a recording `SoundRequests` through `kit.step_interface`; and kit 015's other cues.
- Open: (3) the Boot key check (boot story 015). (4) Input's `read_input` is now registered at stage 12 (title story 005), so a scripted Input through the real kit step is possible in a child process; this test still drives `Focus` directly.

### Update (2026-12-13, boot story 015 landed)

Still In Progress (ruling 7): kit story 015's cues are open.

- Closed: (3) the Boot key check (ruling 4). Boot stage 10 ends with `BootStages.stage_10_check_keys`, `Text.check_keys` on each screen owner's `text_keys()` (`TitleOwner.text_keys()`) into Boot's report. Proven by `tests/integration/app/app_start_up_failure_test.gd::test_boot_stage_10_checks_each_screen_owners_text_keys_into_the_report` (one title key dropped from `title.json`: exactly that key is reported, Boot goes on) and `::test_with_the_shipped_text_the_title_keys_raise_no_warning`. Seen failing with the call removed from `App._ready` on purpose (`got Array[String]([])`); restored.
- Open: a test of the refusal cue on the title itself and kit story 015's other cues; (4) a scripted Input through the real kit step (title story 006 now presses Enter in-process through `InputReader.push_event`, so this is possible without a child process).

### Update (2026-12-13, interface kit story 015 partly built)

Still In Progress. The kit's cues for focus, confirm, back, refusal and step are built and tested at the kit (`tests/integration/ui/ui_cues_test.gd`), and the shipped data now defines `ui_refusal` (the real Sound plays it). Open: a test of the refusal cue on the title itself (a rig with the real title, a scripted Input through the real kit step and a recording `SoundRequests`), not written in this pass; and kit 015's remaining cues.
