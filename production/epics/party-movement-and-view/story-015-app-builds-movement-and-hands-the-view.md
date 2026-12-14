# Story 015: App builds Movement at Boot stage 9, hands its keeper to play as `EyePoseSource` and to the render bridge and listener as `PartyViewSource`, wires its announcements, and registers its two steps

> **Epic**: Party movement and the party view
> **Status**: Complete (lead rulings 2026-12-14, after build)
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
**Status**: [x] Movement suite created and passing; the App suite held until the lead's `src/app/` change (see Completion notes)

---

## Dependencies

- Depends on: `production/epics/party-movement-and-view/story-005-movement-step-walks-the-body.md`, `story-007-announcements-in-the-order-they-happened.md`, `story-011-safe-ground-returns-and-placing.md`, `story-013-borrowing-and-the-eased-return.md`
- Other epics: world-queries-and-navigation story 014 (real `WorldQuery` handed); `production/epics/period-rendering/story-007-the-one-camera-written-last.md` (the camera write; may land before or after); boot-and-composition-root (stage 9 and 10 order); sound epic (`ListenerView`, recording `VoiceOutput`).
- Unlocks: story 016; input story 033.

---

## Completion notes (2026-12-14, gameplay-programmer)

Built (outside `src/app/`): `src/gameplay/movement/party_footfalls.gd` (`PartyFootfalls`: each step's footfalls recorded with the kind's `footfall` ref and the feet, asked once from `f6_present`, dropped at every step's start), `src/gameplay/movement/party_listener.gd` (`PartyListener extends ListenerView`: the keeper's shown pose as a transform, no room yet), `src/gameplay/movement/movement_stat_values.gd` (`MovementStatValues`: `base_of(party_walk_speed)` is `walk_speed_base`; `stat_value` the rows' base held to their limits, the stand-in for `PartyStats`), `src/gameplay/movement/movement.gd` (`bind_sound`, `present_sounds`, footfalls noted in `_say_footfalls`, cleared at the step's start; `teardown` also disconnects the keeper's incoming connections), `tests/support/factories/movement_rig.gd` (optional `kinds`). `.uid` files kept.

Tests: `tests/integration/movement/movement_holds_and_sounds_test.gd` (10: AC-37's hold, move let go, move held, the 2 s air hold; AC-22's body held while the view is lent; AC-38's footfalls by kind placed at the feet, none for a kind naming none, none piled up, none held; the listener on the shown pose turning and lent); `tests/unit/movement/movement_stat_values_test.gd` (4). App suite held at `/tmp/claude-0/s/486740622801/scratchpad/held/app_builds_movement_test.gd` (7), proved green in a scratch copy with the change below.

- Seen failing: both suites did not load before the build (`Identifier "PartyListener" not declared`, exit 3).
- Breaks, each restored: footfalls placed at the origin failed `test_each_footfall_over_stone_then_earth_asks_its_kinds_step_placed_at_the_party`; no clear at the step's start failed `test_the_first_ask_after_unasked_frames_asks_only_its_own_frames_footfall`; the listener on the eye pose failed `test_the_listener_hears_from_the_borrowers_pose_and_the_body_stays_with_move_held`; no clamp in `stat_value` failed `test_a_base_above_the_highest_is_held_to_it_and_the_base_is_not` and `test_a_base_below_the_lowest_is_held_to_it`. In the scratch copy: `StillListener` kept failed `app_builds_movement_test.gd::test_sound_hears_from_the_keepers_shown_pose_and_no_still_listener_is_used` and `test_a_party_placed_on_a_prefilled_floor_stands_and_the_listener_is_at_its_eyes`; no `movement_from_options` failed `test_options_are_handed_before_frame_one_so_the_view_reads_its_fov_with_no_fault`; Movement's teardown leaving the keeper's wire failed `app_wiring_test.gd::test_after_teardown_of_every_built_module_no_catalogue_signal_has_a_connection` (fixed in `movement.gd`).
- After (real tree): `bash tests/run.sh movement` 243 passed, 19 suites, exit 0; `bash tests/run.sh app` 152 passed, 22 suites, exit 0; `spine_check.sh` exit 0; `render_check.sh` exit 0. Scratch copy with the app change: `app` 159 passed (152 + the 7 held), exit 0.
- Not met here: AC-1's render bridge, Hero actions, roster and Creature behaviour hand-overs and AC-4's real `landed` wiring to Hits (none is built by App yet); AC-38's landing loudness (no API). See the ruling lines.

Lead ruling needed: apply the `src/app/` change in `/tmp/claude-0/s/486740622801/scratchpad/held/story-015-app-change.diff` (diff against the tree of 2026-12-14): `services.gd` adds `var movement: Movement`; `boot_stages.gd` drops `&"movement"` from `NOT_YET_BUILT`, adds `_build_movement` (called last in `stage_9`) and `_world_query` (one shared `NoWorldQuery`, named once in `stand_ins_handed`), `_build_sound` hands `PartyListener.new(services.movement.view_keeper())` in place of `StillListener`, `stage_10` calls `services.movement.bind_sound(services.sound.requests())` after Sound and fills the handout's movement slot (`services.movement.set_options`, `movement_from_options = ViewOptions.from_options`), `stage_11` calls `wiring.wire_party_view_keeper(keeper, game_flow)`, `stage_12` adds `movement.step` in `w4_bodies`, `keeper.step_view` in `f4_stage` after `count_stage`, and `movement.present_sounds` in `f6_present` before `sound.present`; `wiring.gd` adds `wire_party_view_keeper` (`modes.mode_changed.connect(keeper._on_mode_changed)`); `wiring_catalogue.gd` drops `[&"mode_changed", "party view keeper"]` from `NOT_YET_WIRED`; and three App tests change: `app_wiring_test.gd` (`"party view keeper"` in `_listeners`, `&"movement"` in `HOLDER_FIELDS`), `app_boot_stage_one_test.gd` (`services.movement` before `services.save_and_load` in the built order), `app_stage_ten_test.gd` (empty slots `[hud, feedback]`, `NOT_YET_BUILT.size()` 4, no `movement` in `_SLOT_OWNER`). Then move the held `app_builds_movement_test.gd` into `tests/integration/app/`.
Lead ruling needed: landings are not asked. `GroundKind` has only a `footfall` ref (ADR-0010 D7) and `SoundRequest` has no loudness (ADR-0012 D5), so "a landing by the kind of ground, louder with `landing_speed`" (GDD Visual/Audio table, AC-38) has no sound name, no level and no formula. Needs a `landing` ref (or a rule reusing `footfall`), a request level or a choice among named takes, and a GDD formula with knobs from `landing_speed`; then `PartyFootfalls` records landings too.
Lead ruling needed: `MovementStatValues.stat_value` is a stand-in for `PartyStats` living in `src/gameplay/movement/` (not `src/app/stand_ins/`, the lead's folder). Keep it there until Heroes and party exists, or move the `stat_value` half to `src/app/stand_ins/` with a `NOT_YET_BUILT` row for Heroes and party. `base_of` stays as `walk_speed_base`'s source.
Lead ruling needed: the story names an App `ListenerView` adapter in `src/app/`; built as `PartyListener` in `src/gameplay/movement/` (outside the lead's folder, and inside the only `src/gameplay/` folder allowed to name `PartyViewSource`). Keep, or move it into `src/app/` (ADR-0005 D3).
Lead ruling needed: the keeper is not handed to `RenderBridge.setup` (stage 10 (b)): App does not build the render bridge yet. That line belongs with the story that builds the bridge into App (period rendering).
Lead ruling needed: AC-4 (`landed` heard by Hits in `w4_bodies`, charged in `w4_landings`) and `hits.bind_actors(..., movement.push_sink(), ...)` wait on App building Hits (`wire_hits`); the `bind_view` lines wait on Hero actions, the roster and Creature behaviour. `ScriptedPartyBody` stays until then.
Lead ruling needed: `Movement.teardown` now disconnects its keeper's incoming connections too (the keeper has no `teardown()` and is not in `built`). Accept, or give the keeper its own `teardown()` and append it to `built`.
Lead ruling needed: every `footfall` in `assets/data/world/world_ground_kinds.json` is null and no step sound is defined, so a booted game asks no footfall yet. The rows and sound definitions are sound and world data owners' work.
Lead ruling needed: with no place loaded, Movement over the `NoWorldQuery` stand-in finds no ground and falls without end (`fall_out_height` is -INF) while Exploring runs. Harmless until World structure places the party with `place_at`; say if Movement should be held until a placing.

## Lead rulings (2026-12-14, after build)

1. The `src/app/` change is applied as held, and `app_builds_movement_test.gd` is landed in `tests/integration/app/`. `bash tests/run.sh app`: 159 passed, 23 suites, exit 0.
2. Landing sounds are not in this story. They go to a new story 015b, written once Sound's `SoundRequest` has a level (or named takes) and the GDD has a landing-loudness formula with knobs. AC-38's landing half moves there; the footfall half is met here.
3. `MovementStatValues` stays in `src/gameplay/movement/` until Heroes and party builds `PartyStats`. No `NOT_YET_BUILT` row; the class doc says it is a stand-in.
4. `PartyListener` stays in `src/gameplay/movement/`. It adapts Movement's own keeper and holds no App state, so ADR-0005 Decision 3 is met by App choosing it at stage 10.
5. The render bridge hand-over (stage 10 (b)) moves to the story that builds the bridge into App. AC-1 is met here for play and the listener.
6. AC-4 (`hits.bind_actors(..., movement.push_sink(), ...)`) and the `bind_view` lines wait for App building Hits, Hero actions, the roster and Creature behaviour. Each of those stories carries its line. `ScriptedPartyBody` stays until then.
7. `Movement.teardown` disconnecting the keeper's incoming connections is accepted. The keeper is Movement's and is torn down with it.
8. No `footfall` is filled in `world_ground_kinds.json` yet. That is sound and world data work, not this story's.
9. Movement falling with no place loaded is accepted. World structure places the party with `place_at` when it loads a place; no hold is added.

Status: Complete. The open halves (landing loudness, the bridge hand-over, AC-4) are owned by the stories named above.
