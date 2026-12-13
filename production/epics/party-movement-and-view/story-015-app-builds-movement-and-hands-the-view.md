# Story 015: App builds Movement at Boot stage 9, hands its keeper to play as `EyePoseSource` and to the render bridge and listener as `PartyViewSource`, wires its announcements, and registers its two steps

> **Epic**: Party movement and the party view
> **Status**: Ready
> **Layer**: Core (`src/gameplay/movement/`, `src/app/`)
> **Type**: Integration
> **Estimate**: M
> **Milestone**: 2
> **Manifest Version**: 2026-12-14.2
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

ADR-0005 Decision 9 and ADR-0017 Guideline 6: stage 9 builds `movement` last of the play modules (after Hits, Hero actions and Creature behaviour), with the real `WorldQuery`, `MoverRegistry`, `BlockReporter`, `PartyStats`, `InputActions`, knobs and `ClockView`; then `hits.bind_actors(..., movement.push_sink(), ...)` and `bind_view` on Hero actions, the roster and Creature behaviour with the keeper as `EyePoseSource`. Stage 10 (b) hands the keeper to `RenderBridge.setup` as `PartyViewSource` (the bridge's camera write is period-rendering story 007's, not this epic's), and (c) App's `ListenerView` adapter over the keeper's shown pose replaces the `StillListener` stand-in. Stage 11 wiring connects `PartyBodyView`'s signals (Hits: `landed`, `returned`; Creature behaviour: `footfall`, `landed`, `pressed_through`) and the keeper's `_on_mode_changed`; the `OptionsHandout` calls `movement.set_options`. The step goes in `w4_bodies` after the parts' owner; `step_view` last in `f4_stage`. Footfall and landing sounds are asked by whichever F6 step ADR-0012 allows (see Implementation Notes).

**GDD**: `design/gdd/party-movement-and-camera.md`, rules 2, 19, 22; Interactions table; AC-37, AC-38, AC-22 (the body held while the view is away).
**Requirement**: `TR-movement-020`, `TR-movement-015`, `TR-movement-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0005: State and dependency injection (Decision 9, Boot stages); ADR-0017 (Guideline 6, stage 10 order); ADR-0006 (Wiring, one order); ADR-0004 (step registration); ADR-0012: Sound (`ListenerView`, `SoundRequests` from F6 steps only); ADR-0018 (Decision 13, `bind_view`)
**ADR Decision Summary**: No autoloads; App builds every service in stages; only App connects; the keeper is made by Movement at stage 9 and handed at (b); the listener reads the shown pose; `SoundRequests.play` is called only from the kit step and F6 steps before Sound's.
**ADR Version**: ADR-0005 2026-12-12; ADR-0017 2026-12-13; ADR-0006 2026-12-12; ADR-0004 2026-12-12; ADR-0012 2026-12-12; ADR-0018 2026-12-13
**ADR status check**: Accepted. Saved fields (`register_fields`) rest on ADR-0003 and are not built. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `src/render/render_bridge.gd` is another builder's open work: this story calls its existing `setup(knobs, view, view_knobs, ...)` and changes nothing in `src/render/`.

**Control Manifest Rules (Foundation, Composition root; Core, The party view; Feature, Movement)**:
- Required: Movement hands its keeper as `EyePoseSource` to Hero actions, the roster and Creature behaviour. (ADR-0018 D13; ADR-0005 D9)
- Required: `PartyViewSource` under `src/gameplay/` appears only in `src/gameplay/movement/`. (ADR-0017 Guidelines)
- Forbidden: `Camera3D` outside `src/render/`. (ADR-0017 Guidelines)

---

## Acceptance Criteria

- [ ] **GIVEN** App booted headless in a throwaway `user://`, **THEN** `Services` holds Movement, its keeper is the render bridge's `PartyViewSource`, Hero actions, the roster and Creature behaviour each hold it as `EyePoseSource`, `StillListener` is no longer used, Movement's Schemas are registered, and the ban grep finds `PartyViewSource` under `src/gameplay/` only in `src/gameplay/movement/`.
- [ ] **GIVEN** the booted loop and the party walking at full speed, **WHEN** the level goes to Staged and back to Running, **THEN** place and speed are unchanged across the hold; `move` let go during the hold stands it within `stop_time` of the world running; `move` still held when Exploring returns walks it again; **GIVEN** the party in the air, **WHEN** Staged for 2 s, **THEN** it neither falls nor moves; **GIVEN** a staged owner borrowing the view with `move` held, **THEN** the body does not move while the view is away. (AC-37, AC-22)
- [ ] **GIVEN** the party walking over stone and then earth with a recording `VoiceOutput`, **THEN** each footfall asks for the step of that kind, placed at the party; landings at 5 and 15 m/s ask the second louder; **GIVEN** the party turning on the spot, **THEN** the listener's facing is the shown pose's in every frame. (AC-38)
- [ ] **GIVEN** a scripted fall of 3.5 m, **THEN** Hits hears `landed` in `w4_bodies` and charges in `w4_landings` of the same frame, through the real wiring (replacing `ScriptedPartyBody` in that test).

---

## Implementation Notes

- Lead ruling needed: which F6 step asks Sound for footfalls and landings. ADR-0012 allows `SoundRequests.play` only from the kit step and F6 steps before Sound's, so Movement cannot ask from `w4_bodies`. Default: Movement records the frame's footfalls and landings and a small Movement `f6_present` step (before Sound's) asks for them, reading each kind's `footfall` ref (ADR-0010 D7). The technical director may move it to Combat presentation or Sound instead.
- AC-21's dark picture on a return (`return_fade`) is not built here (EPIC.md producer decision 9).

---

## Files

- `src/app/boot_stages.gd`, `src/app/wiring.gd`, `src/app/services.gd`, an App `ListenerView` adapter in `src/app/`; `src/gameplay/movement/movement.gd` (the F6 sound step)
- `tests/integration/app/app_builds_movement_test.gd`; `tests/integration/movement/movement_holds_and_sounds_test.gd`

---

## QA Test Cases

QL-STORY-READY: GAPS accepted (QA lens applied by the producer, 2026-12-14): AC-38 depends on the open ruling above; the test asserts the request's kind, place and loudness order, not which step made it. Edge cases: options handed before frame 1 (no `fov_deg` fault in a booted run); teardown leaves no connection (WeakRef check).

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: both integration tests passing under `bash tests/run.sh`.
**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-005-movement-step-walks-the-body.md`, `story-007-announcements-in-the-order-they-happened.md`, `story-011-safe-ground-returns-and-placing.md`, `story-013-borrowing-and-the-eased-return.md`
- Other epics: world-queries-and-navigation story 014 (real `WorldQuery` handed); `production/epics/period-rendering/story-007-the-one-camera-written-last.md` (the camera write; may land before or after); boot-and-composition-root (stage 9 and 10 order); sound epic (`ListenerView`, recording `VoiceOutput`).
- Unlocks: story 016; input story 033.
