# Story 006: The title shows Loading's failure message when a failed launch lands on it

> **Epic**: Title screen
> **Status**: Complete
> **Layer**: Presentation (`src/ui/screens/title/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

GDD rule 18: when a launch task fails, Game flow puts Title on top "with the failing task's message". Frame-loop story 029 builds Game flow's half: Title on top in the next frame, with `TopState.message_key` set to the failing task's Text key, or the fallback `sys.flow.load_failed` when the task gave none (ADR-0004 Amendment 2026-12-13, B). This story is the title's half: the player reads that message.

**Ruling** (technical director, 2026-12-13): Title's owner reads `top().message_key` when its screen opens. App hands Title's owner `ModeRequests` at Boot stage 10 (f) (ADR-0005 Amendment 2026-12-13); the owner needs it anyway to ask for Loading later.

**Placement** (lead, 2026-12-13; system 35 has no GDD): the message is shown as an interface-kit notice over the title sheet, in the kit's notice look. One press answers it, then focus returns to the title's first available entry. An empty `message_key` shows nothing.

**GDD**: `design/gdd/game-flow.md` (rule 18); `design/gdd/interface-foundation.md` (notices)
**Requirement**: `TR-title-003` (entries keep place and focus), epic scope. No new TR id.

**ADR Governing Implementation**: ADR-0004 (Amendment 2026-12-13, B); ADR-0005 (Amendment 2026-12-13); ADR-0011
**ADR Version**: ADR-0004 2026-12-12, amended 2026-12-13; ADR-0005 2026-12-12, amended 2026-12-13; ADR-0011 2026-12-13
**ADR status check**: all Accepted. Ready.

**Engine**: Godot 4.7.2 | **Risk**: LOW

**Control Manifest Rules**:
- Required: a capability is an object App hands you; never pass it on, store it elsewhere or make one. (ADR-0005 D4)
- Required: `message_key` is set only on the change a Loading failure causes and is empty on every other `TopState`. (ADR-0004 amendment 2026-12-13)

---

## Acceptance Criteria

- [x] When Title comes on top with a non-empty `message_key`, the title shows one kit notice whose text is that key's text, in the frame the title screen opens.
- [x] A missing key shows the Text system's missing-key fallback, never a blank notice.
- [x] One press of the notice's answer closes it and puts focus on the title's first available entry.
- [x] When Title comes on top with an empty `message_key` (a normal start), no notice is shown.
- [x] A second time Title comes on top from a normal path, the old message is not shown again.

---

## Implementation Notes

- Read `top().message_key` once, when the title screen opens; do not keep it.
- Use the kit's notice queue (interface-kit stories 021 and 022); do not build a second notice.

---

## Out of Scope

- Game flow setting `message_key`: frame-loop stories 029 and 030.
- The look of notices: interface-kit stories.

---

## Files

- `src/ui/screens/title/title_owner.gd`, `src/ui/screens/title/title_screen.gd`
- `src/app/boot_stages.gd` (stage 10 (f): `ModeRequests` to Title's owner)
- `tests/integration/title/title_failure_message_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/title/title_failure_message_test.gd`, passing under `bash tests/run.sh`.

**Status**: [x] `tests/integration/title/title_failure_message_test.gd`, 6 tests, passing; screenshot in `production/qa/evidence/title-story-006-loading-failure-notice/`

---

## Dependencies

- Depends on: `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`; `production/epics/frame-loop-and-modes/story-029-failed-task-title-or-try-again.md`; `production/epics/interface-kit/story-021-notices-are-checked-and-queued.md`; `production/epics/interface-kit/story-022-notices-answered-and-focus-returns.md`
- Unlocks: None

---

## Completion Notes (2026-12-13)

Complete: every criterion is met by `tests/integration/title/title_failure_message_test.gd` (real Boot over a memory copy of the shipped data; a launch whose `FailingOnceLoadingTask` fails puts Title on top again through real Game flow; Enter pressed through `InputReader.push_event`, title story 005 ruling 5).

- Seen failing first: `BROKEN  res://tests/integration/title/title_failure_message_test.gd: the suite does not load` (no `KitNotice`, `Notices`, `NoticeRequest`, `kit.notices()`). With the post in `TitleScreen._opened()` removed on purpose: `FAIL ... test_a_failed_launch_shows_one_notice_of_the_tasks_words_in_the_frame_the_title_opens` (and the missing-key, no-key and one-press tests), `2 passed, 4 failed`; restored, 6 passed.
- Built: `TitleScreen._opened()` reads `top().message_key` once (not kept) and, when set, posts `NoticeRequest.ok(key)` to the kit's queue. `TitleOwner.build(parts, screens, asker, quit, modes, notices)`: Boot stage 10 (f) hands it `game_flow` as `ModeRequests` (title story 005 ruling 6; ADR-0005 amendment 2026-12-13) and `kit.notices()`; the owner gives both to its root's `setup` only. `ui.notice.ok` ("OK") added to `assets/text/en/ui.json` with a note.
- **The kit had no notice.** Built only the smallest part story 006 needs, as the first piece of kit stories 021 and 022 (not a second notice): `src/ui/kit/notice_request.gd`, `notice_ticket.gd`, `notices.gd` (queue capped by `notice_queue_max`, a refused request is one fault and a dropped ticket), `kit_notice.gd` (panel, words, one choice per answer, built in code); `Kit.notices()`; `Kit.step_interface` shows the queue's head on the `Notices` layer right after applying the mode changes (so a notice posted from `_opened()` shows in the frame the screen opens), covers the screen beneath, opens a focus layer on the safe choice, takes no answer in the frame first shown, then one `confirm` (focused choice, confirm cue) or `back` (safe choice) answers it, pops the layer and reopens the screen with its focus; a mode change beneath drops it `closed_from_outside`.
- Left for kit stories 021 to 024: the Notice **mode** (`request(&"notice", kit_asker)` and `leave`; Kit.setup has no `kit_asker` port yet), so a kit notice stops no clock and changes no context; the fault for `post` from a handler, F6 or F7; Game flow's notices; any-input; `answers_press`; `args` in the drawn words; the notice scene and look.
- Real render (1280x720, xvfb, gl_compatibility): `production/qa/evidence/title-story-006-loading-failure-notice/01-notice-over-the-title.png`, captured by `tests/integration/title/title_failure_message_shot.tscn` (a launch with a failing task, no key: `sys.flow.load_failed`'s words, "OK" focused with the brass hand).

### For the lead

1. **Timing against ADR-0011 Decision 6.** The criterion "in the frame the title screen opens" holds only because this kit notice does not enter the Notice mode. Once kit story 021/022 asks `request(&"notice", kit_asker)`, the notice can show at the earliest one frame later (requests apply at the next F0). Rule which gives way: the criterion (one frame later), or kit notices posted from `_opened()` shown before their mode applies.
2. **Look.** No `notice` look row exists; the panel uses the `plate` row, the same parchment as the title's sheet, so in the screenshot the notice reads as part of the sheet (it covers "New game" and "Load"). Owed to kit story 022 (notice scene and look) or the art director.
3. **"First available entry."** Read as the title's first entry, "New game", which is Unavailable but keeps its focus (rule 8): focus returns where it was, `TitleScreen.FIRST_ENTRY`. If "available" means usable, focus would go to "Quit"; please rule.
4. Wiring owed: none (the owner and root are wired to no signal).

### Lead rulings (2026-12-13)

1. **Timing against ADR-0011 Decision 6:** the criterion gives way. When kit 021/022 makes a kit notice enter the Notice mode, it may show one frame after the title opens; kit 022 updates this story's test then.
2. **Notice look:** the parchment-on-parchment panel is a stand-in. Owed: a `notice` look row (kit 022, art director), darker or framed so it reads as on top of the sheet.
3. **"First available entry":** focus returns to where it was (rule 8), so New game is right.
4. **Log path (boot 015):** owed, a `LogSink` path method in `src/core/log/`.
5. **Evidence folder name:** fine.
6. **`ui_cancel` on the failure screen:** with boot story 016.
