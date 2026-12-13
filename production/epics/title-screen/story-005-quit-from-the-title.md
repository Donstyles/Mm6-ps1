# Story 005: Quit on the title ends the game through Game flow's closing

> **Epic**: Title screen
> **Status**: Complete
> **Layer**: Presentation (`src/ui/screens/title/`)
> **Type**: Integration
> **Estimate**: S
> **Milestone**: 1
> **Manifest Version**: 2026-12-13
> **Last Updated**: 2026-12-13

## Context

The epic says "Quit works." ADR-0004 Decision 8: beginning to close is step 1a (the window's close) or `quit_game()` from a screen's "Quit": Game flow emits `closing_began`, abandons Loading's begun tasks, and calls `AppExit.exit_after_frame()`; App's last `f7_between` step tears down and quits. The pause panel and Game flow's notices reach it through `ModeChoices`; the title's owner is system 35, so it has no handed capability that reaches `quit_game()`.

**Ruling** (technical director, 2026-12-13; ADR-0004 and ADR-0005 amendments of that date): Game flow gets a third narrow base, `GameQuit` (`src/flow/game_quit.gd`, one method `quit_game()`), answered by an adapter that `GameFlow.game_quit()` returns, made once in `_init` and holding only `quit_game`'s Callable (ADR-0005 Decision 3 rule 4). App hands it to `TitleOwner` at stage 10 (f) with the define; the owner gives it to its screen root through the root's `setup(parts, ...ports)`. Title keeps no `choices` (story 001 stands) and the owner is still not handed `ModeChoices` (story 002 stands). This was the producer's recommendation; the other routes and why they were not chosen are in ADR-0004's amendment.

**GDD**: `design/gdd/game-flow.md` (rule 19, closing never refused); epic scope
**Requirement**: `TR-title-005`
*Registered 2026-12-13 by this run; text in `docs/architecture/tr-registry.yaml`.*

**ADR Governing Implementation**: ADR-0004: Frame order, modes and clocks; ADR-0005: State management and dependency injection; ADR-0011: The interface layer
**ADR Decision Summary**: ADR-0004 Decision 8: `quit_game()` from F2 emits `closing_began`, abandons begun tasks, records the exit; F3 to F7 run; App tears down and quits after the frame. ADR-0004 amendment 2026-12-13 (A): a system 35 screen's "Quit" reaches it through `GameQuit`, called only from the screen's act in the kit's f2_input step. ADR-0005 Decision 4 and its amendment: a capability is an object App hands you; `GameQuit` goes to Title's owner at stage 10 (f).
**ADR Version**: ADR-0004 2026-12-12, amended 2026-12-13; ADR-0005 2026-12-12, amended 2026-12-13; ADR-0011 2026-12-13
**ADR status check**: all Accepted; the route is ADR-0004's amendment of 2026-12-13 (A). Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0004 P5: `get_tree().quit()` inside `_process` lets that `_process` finish. A test that must see a real quit runs App in a child engine process (boot rulings).

**Control Manifest Rules (Foundation, ADR-0005)**:
- Required: a capability is an object App hands you; never pass it on, store it elsewhere or make one. (ADR-0005 D4)
- Required: a test that must see a real `quit()` runs App in a child engine process; no quit seam is added to App. (boot rulings)
- Required: `GameQuit` goes only to a system 35 screen owner whose screen has a "Quit" entry, at stage 10 (f), and is called only from that screen's act in the kit's f2_input step. (ADR-0004 amendment 2026-12-13)
- Required: a screen owner may give what it was handed to its own screen root through the root's `setup`; the root passes it no further. (ADR-0005 amendment 2026-12-13)
- Required: an adapter holds Callables, never its owner; fakes live in `tests/support/fakes/`. (ADR-0005 D3)

---

## Acceptance Criteria

*From ADR-0004 Decision 8 applied to the title's Quit:*

- [ ] **GIVEN** the real game on the title in a child engine process, **WHEN** focus is moved to "quit" and `confirm` is pressed (scripted), **THEN** the confirm cue is asked for once, `closing_began` is emitted in that frame, the process exits after that frame with exit code 0, teardown ran once, and no fault is logged.

---

## Implementation Notes

- The screen's act for "quit" (`_act`, called by the kit from its `f2_input` step) calls `GameQuit.quit_game()`, never from a handler.
- `src/flow/game_quit.gd`: the `@abstract` base exactly as ADR-0004's amendment gives it. In `GameFlow`: a private inner adapter class holding `Callable(self, "quit_game")`, made once in `_init`, returned by `game_quit()`; it checks `is_valid()` and logs one fault if Game flow is gone (as story 031's `ModeChoicesAdapter` and App's `AppExitAdapter` do).
- `tests/support/fakes/recording_game_quit.gd`: `RecordingGameQuit`, counting calls, for the owner's own tests.
- ADR-0004 amendment Validation 8a is a unit test of the adapter: `game_quit()` returns the same object twice; its `quit_game()` emits `closing_began` once and calls `exit_after_frame` once; with Game flow gone, one fault and nothing else.
- Stage 10 (f): App hands `services.game_flow.game_quit()` to `TitleOwner` with its `ModeAsker` and the define. The owner is not handed `ModeChoices`.
- Sequencing: this story adds an accessor and an inner class to `src/flow/game_flow.gd`; start it only once no other builder has that file open.

---

## Out of Scope

- The window's close button (step 1a): frame-loop story 014.

---

## Files

- `src/flow/game_quit.gd` (new base), `src/flow/game_flow.gd` (`game_quit()` and its adapter)
- `src/ui/screens/title/title_owner.gd`, `src/ui/screens/title/title_screen.gd` (the act), `src/app/boot_stages.gd` (stage 10 (f) handout)
- `tests/support/fakes/recording_game_quit.gd`
- `tests/integration/title/title_quit_test.gd`, `tests/unit/flow/flow_game_quit_test.gd`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/title/title_quit_test.gd` and `tests/unit/flow/flow_game_quit_test.gd`, passing under `bash tests/run.sh`.

**Status**: [x] `tests/integration/title/title_quit_test.gd` (3 tests) and `tests/unit/flow/flow_game_quit_test.gd` (3 tests), passing; the confirm cue plays in the real game and the exit leaks nothing (`tests/integration/sound/sound_teardown_leak_test.gd`)

---

## Dependencies

- Depends on: `production/epics/title-screen/story-002-title-screen-built-once-and-bound-to-title.md`; `production/epics/title-screen/story-003-title-entries-unavailable-with-reasons.md`; `production/epics/boot-and-composition-root/story-014-stage-10-sound-and-kit-show-the-title.md` (the stage 10 line this story extends); `production/epics/frame-loop-and-modes/story-014-closing-begins-in-any-mode.md`; `production/epics/boot-and-composition-root/story-012-closing-tears-down-in-the-last-frame.md`
- Unlocks: None

## Completion Notes (2026-12-13)

NOT complete: one clause of the criterion is open. Everything else is met.

- Met (`tests/integration/title/title_quit_test.gd`, child engine process on `title_quit_probe.tscn`, the real `app.tscn`): on the title, focus moved to "quit" (scripted `Focus.move_to`) and one press of Enter sent into the real Input through `InputReader.push_event`; `closing_began` is heard in that frame, no frame runs after it, a marker module's `teardown` ran once in that frame, the process exits with code 0, no `ERROR:` or `[FAULT]` line. In process: `TitleScreen._act` calls `GameQuit.quit_game()` once for "quit", never for an Unavailable entry or for `back` (`RecordingGameQuit`). Validation 8a (`tests/unit/flow/flow_game_quit_test.gd`): `game_quit()` is the same object twice; `quit_game()` twice gives one `closing_began` and one `exit_after_frame`; with Game flow gone, one fault and no exit.
- Seen failing first: `BROKEN  res://tests/unit/flow/flow_game_quit_test.gd: the suite does not load` and `BROKEN  res://tests/integration/title/title_quit_test.gd: the suite does not load`. The first real run then failed with Enter never acting: Input's live context was `exploring`, because Input's `read_input` was not registered at stage 12 (boot story 014's open item 4). With the quit act disabled on purpose: `FAIL ... test_quit_on_the_title_closes_the_game_after_that_frame_with_code_zero`; restored.
- Built: `src/flow/game_quit.gd` (the ADR's base, exactly); `GameFlow._Quit` holding only `quit_game`'s Callable and the logger, made once in `_init`, returned by `game_quit()`; `tests/support/fakes/recording_game_quit.gd`; `TitleOwner.build(parts, screens, asker, quit)`; `TitleScreen.setup(parts, quit)` and its act; Boot stage 10 (f) hands `services.game_flow.game_quit()` and sets the new `Services.title_owner` (story 003 ruling 1); stage 12 registers `services.input.read_input` first in `f2_input`, ahead of the kit's step (boot story 014 ruling 2), checked by `test_stage_12_registers_input_read_input_before_the_kit_step_in_f2_input`.
- Open: "the confirm cue is asked for once" in the real game. The kit asks `ui_confirm` for the press (proven at the kit in `ui_unavailable_test.gd`), but the shipped `sound_defs` hold no `ui_confirm` (or any kit cue) definition, so Sound answers it REFUSED and nothing observable plays. Needs the sound epic's kit-cue rows; then the probe can watch `Sound.levels` after Sound's `f6_present` step.
- Not done (outside this story's criterion): ADR-0005's amendment also hands Title's owner `game_flow` as `ModeRequests` (for rule 18's message); left to title story 006.

### Lead rulings (2026-12-13)

1. **Input's `read_input` first in `f2_input`:** stands (boot 014 ruling 2). Owed: a runtime order check in place of the source-text read.
2. **Confirm cue now:** fine; the rest of rule 41 stays with kit story 015.
3. **Reason line as a piece each screen places:** stands; the kit finds the first one.
4. **Unavailable confirm stops at the kit:** stands; the title's fallback branch may stay.
5. **Probe pressing Enter through `InputReader.push_event`:** fine.
6. **Title owner's `ModeRequests`:** goes with title story 006.
- **Open:** the confirm cue cannot play in the real game until the sound data ships kit-cue rows (`ui_confirm`, `ui_refusal`). Owed to the sound epic's shipped data.

### Update (2026-12-13, interface kit story 015's builder)

NOT complete (reopened in the same pass). The cue clause is met, but it breaks the quit test: now that `ui_confirm` really plays, `tests/integration/title/title_quit_test.gd::test_quit_on_the_title_closes_the_game_after_that_frame_with_code_zero` fails with `WARNING: 2 ObjectDB instances were leaked at exit` (the cue's voice started in the closing frame is not freed before exit; likely Sound or `VoiceBusPool` teardown in `src/audio/`, not touched here). Open: that leak. The kit's ten cue definitions ship as `assets/data/ui/ui_sounds.json`, declared by `KitLookSchema` as `extra_rows_file(&"ui_sounds", 1, false, &"sound_defs")` (ADR-0012 Decision 13), each on the existing stand-in take `assets/audio/stand_in/<id>.wav` (no new audio made). In the real booted game Sound now plays `ui_confirm` and `ui_refusal` instead of refusing them: `tests/integration/title/title_entries_test.gd::test_in_the_real_game_sound_plays_the_kits_confirm_and_refusal_cues`.
- Seen failing first: `line 159: ui_confirm refused expected anything but 0` and the same for `ui_refusal`.
- The child-process probe does not watch `Sound.levels`; the cue is proven asked (kit, `ui_unavailable_test.gd`, `ui_cues_test.gd`) and played by the real Sound (above). A lead may want the probe check too.

### Update (2026-12-13, exit leak fixed)

Complete: the leak was the only open clause.
- Cause: `EngineVoiceOutput.teardown` stopped and freed the players, but the engine does not release a stopped voice at once. The audio thread fades the playback out on its next mix and only then drops the `AudioServer`'s hold. When the game exits in the frame the voice began (the Quit press asks `ui_confirm` and App tears down and quits that frame), the `AudioStreamPlaybackWAV` and its `AudioStreamWAV` (`assets/audio/stand_in/ui_confirm.wav`) were still held at exit: `2 ObjectDB instances were leaked`, `1 resources still in use`. Not the pool, the loader or App's order; clearing `player.stream` did not help, a wait for a mix did.
- Fix: `EngineVoiceOutput.teardown` (`src/audio/engine_voice_output.gd`) notes whether any player was playing and, if so, waits `_MIX_SETTLE_MSEC` (150) after freeing them. A teardown with nothing playing waits for nothing. The cue is still asked and played in the closing frame.
- Seen failing first: new test `tests/integration/sound/sound_teardown_leak_test.gd` (probe `sound_teardown_probe.tscn`: real game, `ui_confirm`-class cue asked, `quit_game()` the same frame) against the unfixed code: `WARNING: 2 ObjectDB instances were leaked at exit` and `ERROR: 1 resources still in use at exit`. Passes 8 of 8 runs with the fix (50 ms passed 2 of 3, so 150).
- Note: the wait is a fixed settle, not an observed event; the engine exposes no call that says the audio thread has dropped a playback.
