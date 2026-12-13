# Story 014: Stage 10 builds Sound, the kit and the options handout, and the windowed game shows the title

> **Epic**: Boot, state and the composition root
> **Status**: In Progress
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-13
> **Last Updated**: Not started (set by /dev-story)

## Context

Milestone 1's first exit condition is that the game starts to a title through the real Boot. Story 011 puts Title on top of the mode stack; this story builds the parts of stage 10 that need no Proposed record, so the title is drawn and heard: (c) Sound with its voice pool, output, take loader and App's `ListenerView` adapter, and (f) the kit with the Title owner's `ModeAsker`, then the `OptionsHandout` and `hand_all()`, so every owner holds its options before frame 1. The proof is the game launched windowed, observed, and a retained screenshot of the title.

**GDD**: `design/gdd/game-flow.md` (Title mode: a base mode entered from Boot; rule 11's "Boot to Title")
**Requirement**: `TR-boot-013`
*Registered 2026-12-13 (Platform module, no GDD system of its own); text in `docs/architecture/tr-registry.yaml`. The criterion is the epic's Definition of Done ("the game launches ... windowed to the Title mode through the real Boot, with a retained screenshot") with ADR-0005 Decision 9, stage 10 (c) and (f).*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection; ADR-0011: The interface layer; ADR-0012: Sound; ADR-0015: Settings and the options file
**ADR Decision Summary**: ADR-0005 Decision 9, stage 10: (c) `VoiceBusPool`, `EngineVoiceOutput`, `ResTakeLoader`, App's `ListenerView` adapter, `sound` (setup, add_child); (f) `kit` (`ModeChoices`, input as `InputActions` and `InputRequests`, `sound.requests()`, Hero actions' `HeroPicks`; each screen owner's `ModeAsker` handed with that screen's define); last `options_handout = OptionsHandout(settings as OptionsView, the seven owners' set_options Callables, logger)` and `options_handout.hand_all()`. ADR-0011: the interface is one `CanvasLayer` at the window's resolution, drawn by kit pieces; each screen is bound to one mode and shown from the kit's step in `f2_input`. ADR-0012: Sound is a Node set up by App at stage 10 and added under App.
**ADR Version**: ADR-0005 2026-12-12; ADR-0011 2026-12-13; ADR-0012 2026-12-12; ADR-0015 2026-12-13
**ADR status check**: all Accepted. ADR-0011 names ADR-0002 (Accepted 2026-12-13) for the world picture (`WorldDisplay`, chip placement), which this story does not build; ADR-0015 names ADR-0003 for its write method; ADR-0005 for the save. Stage 10 (a), (b), (d), (e) are left out: their parts resting on ADR-0003 and ADR-0014 are Blocked, and those resting on ADR-0002 (unblocked 2026-12-13) belong to their own stories. Ready (noted in EPIC.md).

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0011 HIGH: 4.5 AccessKit, 4.6 split focus, 4.7 `offset_transform_*` and new stretch defaults. ADR-0012 MEDIUM: 4.7 removes `AudioEffectSpectrumAnalyzer` (check `breaking-changes.md`); the whole-game test runs `EngineVoiceOutput` headless on the Dummy audio driver. Probe P2: Nodes get `setup` before `add_child`.

**Control Manifest Rules**:
- Required (Foundation): adding a module means a `Services` field, its stage line, its append to `built`, its `wire_<module>`, and its ModeAsker where it asks. (ADR-0005 G13)
- Required (Foundation): options reach an owner only through App's `OptionsHandout` calling its `set_options`, which only stores. (ADR-0015 D8)
- Required (Foundation): a capability is an object App hands you; never pass it on, store it elsewhere or make one. (ADR-0005 D4)
- Forbidden (Foundation): an owner holding Settings or `OptionsView`. (ADR-0015 D8, G6)
- Forbidden (Foundation): stage 10 connecting anything (stage 11 does). (ADR-0005 D9)
- Guardrail: start-up 3 s target, 10 s ceiling. (ADR-0013 D6)

---

## Acceptance Criteria

*From the epic's Definition of Done and ADR-0005 Decision 9, stage 10 (c) and (f):*

- [ ] **GIVEN** the real Boot with stage 10's Sound, kit and options handout parts, **WHEN** the game is launched windowed at 1280x720 with `commands.run`, **THEN** the title screen is drawn by the kit and Title is on top, `sound`, `kit` and `options_handout` are set in `Services` and in `built`, `hand_all()` ran once before frame 1 and called every non-null slot, the null slots and stand-ins handed are exactly the owners on `BootStages.NOT_YET_BUILT`, no stand-in is in a `Services` field, no fault is logged, and a screenshot of the title is retained in `production/qa/evidence/story-014-stage-10-sound-and-kit-show-the-title/`.

---

## Implementation Notes

*Derived from ADR-0005 Decision 9 stage 10, ADR-0011 Decisions 1 and 6, ADR-0012, ADR-0015 Decision 8:*

- Order inside stage 10 is ruling 21's: (c) before (f); the `OptionsHandout` is last, then `hand_all()`. `VoiceBusPool` and `VoiceOutput` get no `Services` field: App hands them to Sound and appends them to `built` (Decision 9).
- `settings` goes as `OptionsEditor` only to the options and bindings screens' owner (system 35, not built): not here.
- The Title screen and its owner are the title-screen epic's; this story hands the Title owner its `ModeAsker` with the screen's define (Decision 4's table).
- Screenshot procedure: `.claude/docs/run-and-observe.md` (launch windowed at 1280x720, wait at least 60 frames, capture, `Read` the PNG, retain it under the story's evidence folder).
- **Ruled 2026-12-13 (technical director; dated lines in the review records of ADR-0005, ADR-0011, ADR-0012, ADR-0015)**: Milestone stand-ins, not soft dependencies, so `Kit`, `Sound` and `OptionsHandout`'s callers never see null:
  - `src/app/stand_ins/` holds one null object per missing narrow base: `NoHeroPicks` (`pick` does nothing), `NoWorldQuery` (every query reports no hit and nothing overlapping), `StillListener` (`listener_transform()` is `Transform3D.IDENTITY`, `room_sound_id()` is `&""`; rooms also rest on ADR-0001). Each implements every abstract method of its base, holds nothing, and its doc comment names the owner and epic that replace it.
  - `OptionsHandout` gets `Callable()` for `hud_set`, `feedback_set` and `movement_set`; it hands nothing for a slot whose Callable `is_null()` (the settings-and-options epic builds that, and adds each slug's `from_options` branch with its owner's class).
  - `BootStages.NOT_YET_BUILT` names each absent owner (`hero_actions`, `world_query`, `movement`, `hud`, `combat_presentation`) with its epic. A stand-in is handed only where its owner is on that list (a pre-filled `world_query` is handed instead of `NoWorldQuery`), is never put in a `Services` field, and is deleted by the story that builds its owner. Only `boot_stages.gd` names a stand-in class.

---

## Out of Scope

- The HUD (stage 10 (f)'s `hud`): Milestone 2, the HUD epic.
- Stage 10 (a) Save and load and World structure's file source, (b) the render bridge, (d) Figures and Combat presentation, (e) the world: the parts resting on ADR-0003 and ADR-0014 are Blocked until those records are accepted (control manifest); the parts resting on ADR-0002 ((b), and its parts of (d) and (e)) were unblocked on 2026-12-13 and are left to their own stories.
- Wiring Sound's `top_changed` and the options handout's `options_changed` (stage 11 rows 18 and 12a): the events-and-wiring epic, called from story 011's stage 11.
- The title screen's look and entries: `production/epics/title-screen/EPIC.md`.

---

## Files

- `src/app/boot_stages.gd` (stage 10 (c) and (f))
- `src/app/services.gd` (fields `sound`, `kit`, `options_handout`)
- `src/app/app.gd` (the `WindowSize` and `ReaderState` adapters; the keeper-backed `ListenerView` adapter comes with Movement)
- `src/app/stand_ins/no_hero_picks.gd`, `no_world_query.gd`, `still_listener.gd`
- `tests/integration/app/app_stage_ten_test.gd`
- `production/qa/evidence/story-014-stage-10-sound-and-kit-show-the-title/01-title.png`

---

## QA Test Cases

*Test cases not yet defined: run /qa-plan to generate them.* (QL-STORY-READY: NOT ASSESSED; the qa-lead agent could not be reached from the session that wrote this story.)

---

## Test Evidence

**Story Type**: UI
**Required evidence**: a retained screenshot of the title screen in `production/qa/evidence/story-014-stage-10-sound-and-kit-show-the-title/`; and `tests/integration/app/app_stage_ten_test.gd` for the `Services` and `hand_all` checks, passing under `bash tests/run.sh`.

**Status**: [ ] Partly: tests/integration/app/app_stage_ten_test.gd passes (9 tests); no screenshot of a title exists because no Title screen exists

---

## Dependencies

- Depends on: `production/epics/boot-and-composition-root/story-011-boot-ends-on-title.md`; across epics, the Milestone 1 stories of `production/epics/sound/EPIC.md`, `production/epics/interface-kit/EPIC.md`, `production/epics/settings-and-options/EPIC.md` (`OptionsHandout`) and `production/epics/title-screen/EPIC.md` (none has stories yet)
- Unlocks: `production/epics/boot-and-composition-root/story-018-whole-game-boot-test.md`

## Completion Notes (2026-12-13)

NOT complete: the acceptance criterion's "title screen is drawn by the kit" is open.

- Built: `BootStages.stage_10` (Sound; kit under `InterfaceLayer` layer 10; `OptionsHandout` last, then `hand_all()`), `BootStages.NOT_YET_BUILT`, stage 11 calls `wire_options_handout` (`listen()`) and `wire_sound`, stage 12 adds `kit.step_interface` (f2_input), `kit.present` then `sound.present` (f6_present); `Services` fields `sound`, `kit`, `options_handout`, `world_query` (pre-fillable); `App.RootWindowSize`; `StillListener`; `OptionsHandout.teardown/hand_all_count/empty_slots` and no option query for an empty hud or flow slot.
- Seen failing first: suite did not load (`BROKEN res://tests/integration/app/app_stage_ten_test.gd: the suite does not load`).
- Open: (1) no Title screen or kit screen exists (title-screen stories 002+, interface-kit 009/010), so the real render is a blank grey window: `production/qa/evidence/boot-story-014-stage-10-sound-and-kit-show-the-title/01-blank-window-no-title-screen-yet.png`. The mode stack does put Title on top. (2) `NoHeroPicks` not built: `HeroPicks` exists only in ADRs; `hero_actions` is on `NOT_YET_BUILT` with no stand-in. (3) `flow_set` is empty: no `flow.pause_on_focus_loss` option row ships (and no `hud.aim_mark`), so the empty slots are hud, feedback, flow, movement. (4) Settings' step and Input's `read_input` are not registered at stage 12, so the kit's f2_input step is registered first; later stories must insert theirs ahead of it. (5) The Title owner's `ModeAsker` is not handed (no owner).

### Lead rulings (2026-12-13)

1. **`flow.pause_on_focus_loss`:** the row ships (game-flow GDD Tuning Knobs: player option, default on). Owed to settings story 015 (shipped options files), which then gives the handout's flow slot its builder. `hud.aim_mark` waits for HUD, which is on `NOT_YET_BUILT`.
2. **f2 order:** later stories insert Input's `read_input` and Settings' step ahead of `kit.step_interface`; each such story checks the stage 12 order in its test.
3. **`PARTY_SIZE = 4`:** stays a constant, per ADR-0012 Decision 9.
4. **Bus cleanup in `App._exit_tree`:** kept. Repeated boots in one test process are normal.
5. **Sound's focus and area handlers** only record until their own stories.
6. **Still open here:** a drawn title (title-screen 002 on, kit 009/010), the Title owner's `ModeAsker`, and `NoHeroPicks`. The grey screenshot is retained as evidence of the gap, not of the story.
