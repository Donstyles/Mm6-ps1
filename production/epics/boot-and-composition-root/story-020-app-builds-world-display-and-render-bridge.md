# Story 020: App builds the world display at stage 9 and the render bridge at stage 10 (b), hands the bridge the party view keeper as `PartyViewSource`, and runs its `present` last in `f6_present`

> **Epic**: Boot, state and the composition root
> **Status**: Complete
> **Layer**: Foundation (Platform; `src/app/` is exempt from the layer rule)
> **Type**: Integration
> **Estimate**: M (1.5 to 2.5 days; expected 2)
> **Milestone**: 2 (The walk): the walk needs a picture
> **Manifest Version**: 2026-12-14.3
> **Last Updated**: 2026-12-14 (written by the producer)

## Context

The render side is built and tested on its own, but the real game does not build it. Period-rendering story 006 is Complete except its stage 9 App lines and the resize hearing, which its lead ruling 1 says is `present` comparing the window each frame, so it works only once App runs `present` in `f6_present`. Stories 005, 009 and 012 hand their stage 10 (b), (f), stage 12 and teardown lines to this epic. Party-movement story 015, lead ruling 5, moves the keeper's hand-over to the bridge (stage 10 (b)) to the story that builds the bridge into App. This is that story.

After Boot, `WorldDisplay` (with `WorldViewport` and `WorldPicture`) is in App's tree at stage 9, after `InputReader` and before `InterfaceLayer`. The `RenderBridge` is made at stage 10 (b) with its handed pieces, added under App at (f), torn down in reverse Boot order, and its `present` is the last `f6_present` step. World-structure story 013 (App builds World structure and loads `gate_court`) then adds World structure under this `WorldViewport` and wires `place_loaded` to this bridge (wiring 19).

**GDD**: `design/gdd/game-flow.md` (Boot mode); `docs/architecture/adr-0002-rendering-path.md` stands in for system 4, which has no GDD.
**Requirement**: none new. In the booted game this serves `TR-ui-001`, its world-picture half (the world picture reaches all four edges, no bars), which period-rendering story 006 met in its own test.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0005: State management and dependency injection; ADR-0004: Frame order, modes and clocks; ADR-0002: The rendering path; ADR-0017: The party view; ADR-0011: The interface layer
**ADR Decision Summary**: ADR-0005 Decision 9: stage 7 makes World structure's `LoadedPlace` ledger once (refilled in place); stage 9 puts `WorldDisplay` and `WorldViewport` in the tree first; stage 10 (b) `render_bridge.setup(render_knobs, keeper as PartyViewSource, view_knobs, loaded_place.render_view(), WorldDisplay's SubViewport and TextureRect, logger)`; (f) `add_child(render_bridge)` before the kit; "the keeper (stage 9) and the ledger's views (stage 7) are the only earlier objects the render bridge takes"; every module with `teardown()` is appended to `built`. Decision 10: `teardown()` in reverse order from `close_if_asked`, safe twice; a clean end is proved by `WeakRef`s. ADR-0004 Decision 2: in `f6_present` the render bridge comes after Sound, the last step of the phase. ADR-0002 Key Interfaces and its 2026-12-14 `LightPool` amendment: `setup` takes `fx_lights_max` after `world_picture`; set up before `add_child`. ADR-0017 Decision 6: the bridge alone writes the one camera. ADR-0011 Decision 1: `WorldDisplay` (`CanvasLayer` 0) sits under App after `InputReader`, before `InterfaceLayer` (10).
**ADR Version**: ADR-0005 2026-12-12 (amended 2026-12-13 and 2026-12-14); ADR-0004 2026-12-12; ADR-0002 accepted 2026-12-13 (amended 2026-12-14); ADR-0017 2026-12-13; ADR-0011 2026-12-13
**ADR status check**: all Accepted. Stage 10 (d) (Figures, Blocked on ADR-0014; Combat presentation, on `NOT_YET_BUILT`) and (e) (World structure, world-structure story 013) are not built here. Ready.

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Probe P2: a Node gets `setup` before `add_child`. Story 006's 4.7.2 probes: a headless root window resize moves a full-rect `Control` under a `CanvasLayer` in the same call; a `SubViewport` with no world of its own has `world_3d` null and `find_world_3d()` gives the root's `World3D` once it is in the tree. `RenderingServer` global shader values are engine-wide, so a second Boot in the same process must find them removed (the bridge's `teardown`), or the engine errors on the second add. `setup` loads every shader in `WarmUpSource.SHADERS` on the main thread (story 040), which is new start-up work: measure it against ADR-0013 D6's 3 s target.

**Control Manifest Rules (Foundation: Composition root; Rendering (ADR-0002))**:
- Required: adding a module means a `Services` field, its stage line, its append to `built`, its `wire_<module>` where it listens, and its ModeAsker where it asks. (ADR-0005 G13)
- Required: a Node is set up before `add_child`. (ADR-0005 D2)
- Required: the render bridge alone writes the cameras, the sun, the lights and the shader globals, once a frame in `f6_present`. (ADR-0002; ADR-0017)
- Required: `WorldViewport` is sized by code on every resize, never by a stretching container. (ADR-0002 D8)
- Forbidden: stage 10 connecting anything (stage 11 does). (ADR-0005 D9)
- Forbidden: `Camera3D` or `DirectionalLight3D` made outside `src/render/` (`render_check.sh`). (ADR-0017; period-rendering story 026)
- Guardrail: start-up 3 s target, 10 s ceiling. (ADR-0013 D6)

---

## Acceptance Criteria

*From ADR-0005 Decisions 9 and 10, ADR-0004 Decision 2, ADR-0002 Decision 8 and Key Interfaces, period-rendering stories 005, 006 and 012 (their App lines owed), and party-movement story 015 lead ruling 5:*

- [ ] **AC-1 Stage 7 ledger and stage 9 display.** **GIVEN** the real App booted headless on the shipped data in a throwaway `user://`, **THEN** `services.loaded_place` is a `LoadedPlace` made once at stage 7, also when the store was pre-filled, and not in `built`; `services.world_display` is a `WorldDisplay` set up from the render knobs (layer 0, `WorldViewport` with `msaa_3d` from the `msaa` knob), a child of App after `InputReader` and before `Sound`, `RenderBridge` and `InterfaceLayer`, with `world_viewport().find_world_3d()` not null; **AND GIVEN** `stage_9(services)` called with no parent (the existing call sites), **THEN** no display is built and no fault is logged for it; **AND GIVEN** the render knobs record missing, **WHEN** `stage_9(services, parent)` runs, **THEN** neither the display nor `InstanceSlots` is built and exactly one fault names the record.
- [ ] **AC-2 Stage 10 (b) and (f) bridge.** **GIVEN** that boot, **THEN** `services.render_bridge` is a `RenderBridge` made with App's `RootWindowSize`, set up once before it entered the tree. It was handed the render knobs, `movement.view_keeper()` as its `PartyViewSource` (`is_same`), the view knobs, `loaded_place.render_view()` (`is_same`), the display's `world_viewport()` and `world_picture()`, `fx_lights_max` 0 (`BootStages.NO_FX_LIGHTS`) and App's logger. It is App's child after `Sound` and before `InterfaceLayer`, in `built` after `save_and_load` and before Sound's pieces, and its `light_pool().lights_node()` is a child of `WorldViewport`. `WorldViewport.size` is `RenderBridge.world_picture_size(get_window().size, world_lines)`. `BootStages.NOT_YET_BUILT` is unchanged (4 entries), `stand_ins_handed` names nothing for the bridge, and no fault is logged; **AND GIVEN** Movement not built (its view knobs record missing), **THEN** stage 10 (b) builds no bridge and logs one fault naming the missing piece, and stage 12 registers no bridge step.
- [ ] **AC-3 Frame-loop step and resize.** **GIVEN** that boot, **THEN** `frame_loop.step_labels()` holds the bridge's `present` exactly once, as the last `f6_present` step (after `Sound.present`, before `close_if_asked`); **AND WHEN** the root window is resized to 1440 by 1080 and one frame runs, **THEN** `WorldViewport` is 720 by 540 in that frame and `WorldPicture`'s rect is the window's; **AND WHEN** further frames run with no resize, **THEN** the size does not change and no fault is logged.
- [ ] **AC-4 Wiring rows.** **GIVEN** that boot, **THEN** the wire check (`app_wiring_test.gd`, with `"render bridge": services.render_bridge` added to `_listeners`) passes. This story lands no `WiringCatalogue` row: the bridge's only row, `WorldStructure.place_loaded` (wiring 19), stays on `NOT_YET_WIRED` as `[&"place_loaded", "render bridge"]`, no `wire_render_bridge` is added to `Wiring`, and no catalogue signal is connected to the bridge. World-structure story 013 lands that row and removes the stale `BLOCKED` entry.
- [ ] **AC-5 Teardown, no RID leak.** **GIVEN** the booted game closing through `close_if_asked`, **THEN** the bridge's `teardown()` runs once, after the kit's and Sound's and before `save_and_load`'s and Movement's, with every node still in the tree. Afterwards `light_pool()` is null, `held_shaders()` is empty and `Lights` is no longer under `WorldViewport`. In the child engine process (`app_closing_probe.tscn`, stories 012 and 013) the exit code is 0, the `WeakRef`s to `world_display`, `render_bridge` and `loaded_place` are empty once App is freed, the orphan node count is as before Boot, and the output holds no `RID allocations of type`, `ObjectDB instances were leaked` or `ERROR:` line; **AND GIVEN** two Boots in one test process, each torn down, **THEN** the second sets up its bridge with no engine error and no fault (the global shader values were removed and added again).
- [ ] **AC-6 Retained windowed screenshot.** **GIVEN** the game launched windowed at 1280 by 720 with `commands.run` through the real Boot, **WHEN** at least 60 frames have run, **THEN** the title is drawn over the world picture with no bar or black band at any edge. The run prints the renderer (`gl_compatibility`), App's child order (`InputReader`, `WorldDisplay`, `Sound`, `RenderBridge`, `InterfaceLayer`, `FrameLoop`), `WorldViewport` 960 by 540, and the Boot time (under the 10 s ceiling; the 3 s target is reported, not failed). **AND WHEN** the window is resized to 1440 by 1080, **THEN** the next frame prints `WorldViewport` 720 by 540. Both screenshots are retained in `production/qa/evidence/boot-story-020-world-display-and-render-bridge/` and each is `Read` back before the story closes.

---

## Implementation Notes

*Derived from ADR-0005 Decision 9 (stages 7, 9, 10 (b) and (f), 12), period-rendering stories 006 and 012 ("App lines owed") and story 005's notes:*

Order of work: tests first (see Test Evidence), then the App lines below, in Boot order. Nothing in `src/render/`, `src/world/` or `src/gameplay/` changes. Every line is in `src/app/`, the lead's folder.

**`src/app/services.gd`: three fields.** None is pre-fillable (ADR-0005 D9: all are concrete, and App calls past any base).
```gdscript
## World structure's ledger of the held place (stage 7; ADR-0008 Decision 6): made once, refilled in
## place, never replaced. Its views are handed out: `render_view()` to the render bridge (stage 10 (b)).
var loaded_place: LoadedPlace
## The world picture's layer, `WorldViewport` and `WorldPicture` (stage 9; ADR-0002 Decision 8).
var world_display: WorldDisplay
## The one writer of the camera, sun, lights and shader globals (stage 10 (b), added at (f); ADR-0002).
var render_bridge: RenderBridge
```

**`BootStages.stage_7`: the ledger.** It goes *before* the pre-filled-store early return, so a test with a pre-filled store still gets a ledger. `LoadedPlace` has no `teardown()`, so it does not go into `built`.
```gdscript
if services.loaded_place == null:
	services.loaded_place = LoadedPlace.new()
```
This takes the `loaded_place` line from world-structure story 013 (decision 1 below). Story 013 keeps the catalog, `cells` and `nav_maps`.

**`BootStages.stage_9(services, parent: Node = null)`: the display first.** Read the render knobs once at the top and hand them to both render helpers, so a missing record is one fault:
```gdscript
var render_knobs: RenderKnobs = services.data.knobs(&"render_knobs") as RenderKnobs
if render_knobs == null:
	services.logger.fault(&"app", "stage 9: the render knobs record is missing")
if parent != null and render_knobs != null:
	_build_world_display(services, parent, render_knobs)
var mover: PartMover = _build_mover_registry(services)
_build_instance_slots(services, render_knobs)   # its own fault line moves up into stage_9
_build_movement(services)
return mover

func _build_world_display(services: Services, parent: Node, knobs: RenderKnobs) -> void:
	if services.world_display != null:
		return
	var display: WorldDisplay = WorldDisplay.new()
	display.setup(knobs)
	parent.add_child(display)   # after InputReader (stage 6), before Sound and InterfaceLayer (stage 10)
	services.world_display = display
```
`WorldDisplay` has no `teardown()`. It is App's child and is freed with App, so it goes in no `built` entry. World-queries story 014 later reads `display.world_viewport().find_world_3d()` straight after this line. That line is not this story's.

**`App._boot`**: `_part_mover = stages.stage_9(_services, self)`.

**`BootStages.stage_10`, (b) straight after `_build_save_and_load(services)` and before the Settings, Input and Game flow guard** (the bridge needs none of them):
```gdscript
## Combat presentation's `fx_lights_max`, handed as a value while `combat_presentation` is on
## `NOT_YET_BUILT` and its knobs record does not exist (period-rendering story 012, ruling 9).
## Deleted by the story that builds Combat presentation, which hands its knob instead.
const NO_FX_LIGHTS: int = 0

# Stage 10 (b) (ADR-0005 Decision 9; ADR-0002 Key Interfaces): the bridge over the render knobs, the
# keeper as PartyViewSource, the view knobs, the ledger's render view, the display's viewport and
# picture, and App's logger; set up before (f) adds it. Built only once and only with every piece.
func _build_render_bridge(services: Services, window: WindowSize) -> void:
	if services.render_bridge != null:
		return
	var knobs: RenderKnobs = services.data.knobs(&"render_knobs") as RenderKnobs
	var view_knobs: ViewKnobs = services.data.knobs(MovementSchema.VIEW_FILE_ID) as ViewKnobs
	if knobs == null or view_knobs == null or services.movement == null \
			or services.loaded_place == null or services.world_display == null:
		services.logger.fault(&"app", "stage 10 (b): <name the missing piece(s)>, so the render bridge is not built")
		return
	var keeper: PartyViewSource = services.movement.view_keeper()
	var bridge: RenderBridge = RenderBridge.new(null, window)
	bridge.setup(knobs, keeper, view_knobs, services.loaded_place.render_view(),
			services.world_display.world_viewport(), services.world_display.world_picture(),
			NO_FX_LIGHTS, services.logger)
	services.render_bridge = bridge
	_append_built(services, [bridge])
```
`stage_10` gets the `window` it already takes (App's `RootWindowSize`). That is the same object kind the kit reads, so the bridge and the kit find a resize the same way (story 006 ruling 1). The stage 10 (b) fault names the missing piece or pieces. The test asserts one fault, whatever the words.

**(f), in `stage_10` straight before `_build_kit`**: `if services.render_bridge != null: parent.add_child(services.render_bridge)`. The bridge has no `_process` and no `_ready` work. Being a child of App only puts it in the tree, the way ADR-0005 (f) orders it.

**`BootStages.stage_12`: the last `f6_present` step**, straight after the `sound.present` line:
```gdscript
if services.render_bridge != null:
	# ADR-0004 Decision 2: the render bridge is the last presentation step, after Sound.
	loop.add_step(&"f6_present", services.render_bridge.present)
```
This is also the resize hearing. Story 006, lead ruling 1: `present` compares `WindowSize.pixels()` each frame and sizes `WorldViewport` in the frame it finds a change. App adds no `size_changed` wire.

**Teardown.** No new App code. `close_if_asked` and `teardown_modules()` walk `built` in reverse. Built order: `movement` (9), `save_and_load` (10 (a)), `render_bridge` (10 (b)), Sound's pieces (10 (c)), the kit, `options_handout`. So the bridge is torn down after everything presented over it and before the keeper's owner. That matches story 004, ruling 3: Figures (10 (d), built later) stops before the bridge goes. It also matches story 005, note 5: World structure (10 (e), built later) frees world materials before the bridge removes the globals.

**Story 007 (the camera).** Story 007 is Ready, not built. Until it lands, the bridge makes no `PartyView` and `_write_camera` returns at once, so `WorldViewport` draws its clear colour under the title. Story 007 adds `party_view_node()` inside `setup`. This story's `setup` call does not change, and story 013 hands `party_view_node()` to World structure at (e).

**Tests that change with the App lines** (run `bash tests/run.sh app` whole):
- `app_wiring_test.gd`: `_listeners` gains `"render bridge": services.render_bridge`.
- `app_boot_stage_one_test.gd`: `services.render_bridge` goes after `services.save_and_load` and before Sound's pieces in the expected built order.
- `app_clean_end_test.gd`: the probe's `PROBE weak` lines grow by the three fields. Its `assert_ge(weak_lines, 10, ...)` stands.
- `app_builds_instance_slots_test.gd`: its missing-knobs case keeps one fault (the line moved into `stage_9`, words unchanged).
- `app_stage_nine_test.gd` and `app_builds_instance_slots_test.gd` call `stage_9(services)` and are unchanged (no parent, no display).

---

## Out of Scope

- Stage 10 (d): `light_pool()` to Combat presentation and the party light's owner, `mover_feet()` to Figures, `view_kick()` and `picture_view()` (Combat presentation on `NOT_YET_BUILT`; Figures Blocked on ADR-0014; period-rendering story 008).
- Stage 10 (e) and wiring 19: World structure under `WorldViewport`, `render_bridge.make_sun` handed as `sun_maker`, `party_view_node()` handed, `wire_render_bridge`, the stale `BLOCKED` entry, `warm_up_task()` last in the launch list (world-structure story 013).
- `PhysicsWorldQuery` over `find_world_3d()` and dropping `world_query` from `NOT_YET_BUILT` (world-queries story 014).
- `hand_far_row_source` and `light_pool().hand_drawn_pieces` (wiring item 20, place pipeline story 022's `PieceCuller`).
- The camera itself (period-rendering story 007).

---

## Files

- `src/app/services.gd` (fields `loaded_place`, `world_display`, `render_bridge`)
- `src/app/boot_stages.gd` (stage 7 ledger; `stage_9(services, parent = null)`, `_build_world_display`; `NO_FX_LIGHTS`, `_build_render_bridge`, the (f) `add_child`; the stage 12 step)
- `src/app/app.gd` (`stage_9(_services, self)`)
- `tests/integration/app/app_builds_world_display_and_render_bridge_test.gd` (new: AC-1 to AC-4, the two-Boot half of AC-5)
- `tests/integration/app/app_closing_probe.gd` and `tests/integration/app/app_clean_end_test.gd` (AC-5: bridge torn down in order, the three `WeakRef`s, no `RID allocations of type` line)
- `tests/integration/app/app_wiring_test.gd`, `tests/integration/app/app_boot_stage_one_test.gd` (the lines above)
- `tests/integration/app/world_display_shot.gd`, `.tscn` (AC-6's windowed capture, as story 015's `start_up_failure_shot`)
- `production/qa/evidence/boot-story-020-world-display-and-render-bridge/01-title-over-world-1280x720.png`, `02-resized-1440x1080.png`

---

## QA Test Cases

QL-STORY-READY: the producer applied the QA lens (2026-12-14). The qa-lead agent was not run, per the coordinator's brief. Run `/qa-plan` before `/story-readiness` if a fuller set is wanted.

- **TC-1 (AC-1)**: boot App. Assert `loaded_place` set and not in `built`. Assert `world_display` is App's child at an index above `InputReader`'s and below `Sound`'s, `RenderBridge`'s and `InterfaceLayer`'s, with `layer == 0` and `find_world_3d()` not null. Second case: `stage_9(services)` with no parent leaves `world_display` null with 0 faults. Third: a `MemoryDataSource` without `render_knobs` and `stage_9(services, parent)` gives no display, no slots and `fault_count() == 1`. Edge: a pre-filled `world_state` still gets a ledger at stage 7.
- **TC-2 (AC-2)**: boot App. Assert `is_same(bridge._view, services.movement.view_keeper())` and `is_same(bridge._place, services.loaded_place.render_view())`, through a test-only read or the fields as story 005's tests read them. Assert the bridge's child index is between `Sound` and `InterfaceLayer`, and its `built` index is `save_and_load + 1`. Assert `light_pool().lights_node().get_parent() == world_viewport()`, the viewport size is the formula's for `get_window().size`, `NOT_YET_BUILT.size() == 4` and no fault. Missing piece: drop `movement_view` from the data and assert one stage 10 (b) fault, a null `render_bridge` and no bridge label in `step_labels()`.
- **TC-3 (AC-3)**: boot App. Assert the last `f6_present` label is the bridge's `present`, and it appears exactly once. Set `get_window().size = Vector2i(1440, 1080)`, run `frame_loop.run_frames(1, 1.0 / 60.0)`, assert the viewport is (720, 540) and `world_picture().get_global_rect().size` is the window's. Run 3 more frames and assert the size is unchanged with no fault. Restore the window size in `after_each`.
- **TC-4 (AC-4)**: the existing `test_the_booted_game_wires_match_the_catalogue_one_to_one_in_order` with the new `_listeners` entry. Plus: `[&"place_loaded", "render bridge"]` is in `NOT_YET_WIRED`; `Wiring` has no `wire_render_bridge`; no catalogue owner's signal lists the bridge in `get_signal_connection_list`.
- **TC-5 (AC-5)**: child process (`ProbeRun.run`): the order line shows the bridge torn down between the kit's and `save_and_load`'s teardowns; exit 0; the three `PROBE weak` lines `alive=false`; orphans as before; no `RID allocations of type`, `ObjectDB instances were leaked` or `ERROR:` line. In process: boot, `teardown_modules()`, free App, boot again, and assert no fault and no engine error printed (gdUnit's error monitor).
- **TC-6 (AC-6)**: windowed run under xvfb at 1280 by 720 (`.claude/docs/run-and-observe.md`). Capture after at least 60 frames, resize, capture again. `Read` both PNGs. The printed lines go into the story's completion notes.
- **Seen failing first**: TC-1 to TC-3 fail before the App lines (`world_display` null; no bridge label). Break on purpose after green and restore each: (a) add the bridge's step before `sound.present`, and TC-3 fails; (b) skip `_append_built` for the bridge, and TC-5 fails (`ERROR:` from a second global add, or the `WeakRef` alive); (c) add the display after the kit, and TC-1 fails on the child order.

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/app/app_builds_world_display_and_render_bridge_test.gd` and the extended `app_clean_end_test.gd` passing under `bash tests/run.sh app`; `tools/ci/spine_check.sh .` and `tools/ci/render_check.sh` exit 0. The change is player-observable: a full-window layer is added under the title, and the viewport is now sized to the window. So the two windowed screenshots in `production/qa/evidence/boot-story-020-world-display-and-render-bridge/` are required too. A parse check is not a run.

**Status**: [x] Created (2026-12-14; see Builder notes)

---

## Dependencies

- Depends on (this epic): `story-011-boot-ends-on-title.md` (stages 11 to 13), `story-014-stage-10-sound-and-kit-show-the-title.md` (stage 10's (c) and (f), `RootWindowSize`), `story-012-closing-tears-down-in-the-last-frame.md` and `story-013-clean-end-after-teardown.md` (the closing probe)
- Depends on (other epics): `production/epics/period-rendering/story-005-render-bridge-adds-the-global-shader-values.md`, `story-006-world-display-and-world-viewport.md`, `story-012-light-pool-holds-the-count.md`, `story-040-bridge-holds-every-shader-from-boot.md` (all Complete); `production/epics/party-movement-and-view/story-015-app-builds-movement-and-hands-the-view.md` (Complete; lead ruling 5 hands the keeper's stage 10 (b) hand-over to this story); `production/epics/world-structure-and-loading/story-005-loaded-place-ledger-and-views.md` (`LoadedPlace.render_view()`)
- May land before or after: `production/epics/period-rendering/story-007-the-one-camera-written-last.md` (no change to this story's lines)
- Unlocks: `production/epics/world-structure-and-loading/story-013-app-builds-world-structure-and-loads-gate-court.md`; `production/epics/world-queries-and-navigation/story-014-app-hands-the-physics-world-query.md` (its `World3D` from this `WorldViewport`); period-rendering story 029's no-black-frame stills (with 007 and 013)

---

## Producer decisions (2026-12-14, under the owner's standing leave)

1. **The ledger moves here from story 013.** `setup` stores the `PlaceRenderView` once and has no later hand-over, and ADR-0005 Decision 9 says the ledger's views are made at stage 7, before the bridge. So the stage 7 `loaded_place` line lands with the bridge. Story 013 keeps the catalog, `cells` and `nav_maps`, and its criterion 1 still finds `loaded_place` set. Story 013's Dependencies say so.
2. **No catalogue row lands here.** The bridge's only row is `WorldStructure.place_loaded` (wiring 19). It needs World structure built, and a `wire_render_bridge` with no wired row would fail `test_every_wire_the_catalogue_names_for_a_wired_listener_is_a_wire_method`. Wiring 19 and the stale `BLOCKED` entry stay with story 013, as its criterion 5 already says.
3. **`fx_lights_max` is the named constant `BootStages.NO_FX_LIGHTS` (0)**, not a stand-in object and not a `NOT_YET_BUILT` row. It is a value, period-rendering story 012 ruling 9 sets it, and `combat_presentation` is already on `NOT_YET_BUILT`. Combat presentation's App story deletes it.
4. **`stage_9` takes an optional `parent`.** The existing `stage_9(services)` test call sites build no display, so they stay as they are. One read of the render knobs serves the display and `InstanceSlots`, so a missing record stays one fault.
5. **The bridge's (b) is placed before stage 10's Settings, Input and Game flow guard.** It needs none of them. This keeps ADR-0005's (a) to (f) order, and a run that is missing those still gets a picture.
6. **`WorldDisplay` and `LoadedPlace` are not in `built`.** Neither has `teardown()`. The display is freed with App's tree and the ledger with the record (`WeakRef`s prove both, AC-5).
7. **Type Integration, with a screenshot criterion.** The story is App lines across stages 7 to 12. AC-6 is there because the change is player-observable (CLAUDE.md, "a parse check is not a run").

---

## Builder notes (2026-12-14, engine-programmer, under the owner's standing leave)

**Built.** `src/app/services.gd` (fields `loaded_place`, `world_display`, `render_bridge`); `src/app/boot_stages.gd` (stage 7 ledger before the prefilled-store return; `stage_9(services, parent = null)` with one render-knobs read and `_build_world_display`; `NO_FX_LIGHTS`; `_build_render_bridge` at (b) straight after `_build_save_and_load`; `_add_render_bridge` at (f) before the kit; the stage 12 step after `sound.present`); `src/app/app.gd` (`stage_9(_services, self)`, and decision 3 below). Tests: new `tests/integration/app/app_builds_world_display_and_render_bridge_test.gd` (13 tests); `app_closing_probe.gd` and `app_clean_end_test.gd` (AC-5); `app_wiring_test.gd` and `app_boot_stage_one_test.gd` (the lines the story names); new `world_display_shot.gd` / `.tscn` (AC-6).

**Decisions.**
1. **No display, no bridge, no fault.** `_build_render_bridge` returns silently when `world_display` is null. Without that, the existing `app_stage_ten_save_and_load_test` (which calls `stage_10` with no data catalogue and asserts 0 faults) crashed on `services.data.knobs`, and every stage-by-stage test would gain a stage 10 (b) fault. A null display means stage 9 ran with no parent (the test call sites, the same rule as AC-1's second case) or its render knobs were missing, which stage 9 has already faulted. Any other missing piece (render knobs, view knobs, Movement, the ledger) is one fault naming all the missing pieces: `stage 10 (b): <pieces> missing, so the render bridge is not built`.
2. **(f) also runs on stage 10's early return.** If Settings, Input or Game flow is missing, or Sound is already built, stage 10 returns before the kit. The bridge is a Node and has been set up by then, so `_add_render_bridge` adds it before that return. Otherwise it would be left outside the tree as an orphan. On the normal path it is added after Sound and before `InterfaceLayer`. `_add_render_bridge` adds it only once (`get_parent() == null`).
3. **App's `_exit_tree` also tears down the `RenderBridge` (deviation: an App line the Implementation Notes do not name; lead ruling 1 below).** The first `bash tests/run.sh app` run with the story's lines printed 686 `ERROR: Condition "global_shader_variables.has(p_name)" is true.` lines and failed. Many existing Boot tests (`app_boot_stage_one_test`, `app_wiring_test`, the title suites, ...) free App without `teardown_modules()`, so the global shader values stayed in the engine and the next Boot's `setup` added them again. `_exit_tree` already takes the `VoiceBusPool`'s buses out for the same reason (engine state, not tree state), so the bridge joins that loop. Its `teardown()` needs no tree and is safe twice. On a `close_if_asked` close it has already run, and the second call returns at once (`_set_up` false), so AC-5's "runs once" holds for the real work.
4. **AC-5's order is proved by watchers.** The probe puts a `BridgeWatch` on each side of the bridge in `built`. Each prints the bridge's pool, its held shaders, whether `Lights` is under `WorldViewport` and whether the nodes are in the tree. It also prints the bridge's neighbours in `built` (`SaveAndLoad` before, `VoiceBusPool` after). The teardown order follows from the `built` order, and the existing probe asserts the kit's and Sound's places.
5. **AC-2's "missing piece" case runs the stages one by one**, with every schema but Movement's. `movement_view` is a required file, so dropping it from the data stops Boot at stage 2 and stage 10 never runs. The case asserts one `stage 10 (b)` fault naming Movement, a null bridge, and no `RenderBridge.present` label in stage 12.
6. **AC-6's shot closes through the real path.** It sends the window's close request, so `close_if_asked` tears down and quits. A first version called `teardown_modules()` from the scene itself, and FrameLoop then ran one more frame on torn-down modules (`InputSystem.read_input` on null, bridge clock writes to removed globals). That was a fault in the shot script, not in App. The "next frame" size is printed at `RenderingServer.frame_pre_draw`, which comes after that frame's `f6_present`. `process_frame` comes before it and printed the old 960 by 540.

**Seen failing.** Before the App lines, the app run failed (no display, no bridge). Before decision 3, it failed with 686 `ERROR:` lines. Each break below was made on purpose and then restored (diff clean): (a) the bridge's step placed before `sound.present` fails `test_the_bridges_present_is_the_last_f6_present_step_once_after_sound`; (b) no `_append_built` for the bridge fails `test_the_bridge_is_torn_down_between_sound_and_save_and_load_with_every_node_in_the_tree`; (c) the display moved after the kit fails `test_boot_puts_the_world_display_after_input_reader_and_before_sound_bridge_and_interface` (before Sound, before the bridge, before InterfaceLayer).

**AC-6 run** (`production/qa/evidence/boot-story-020-world-display-and-render-bridge/`, `run-log.txt` has the lines; command `xvfb-run -a -s "-screen 0 1920x1200x24" godot --path . --windowed --resolution 1280x720 --audio-driver Dummy res://tests/integration/app/world_display_shot.tscn -- --shot-dir=<dir>`, exit 0, no `ERROR:` line):
- `renderer=gl_compatibility` (llvmpipe); App's children: `InputReader, WorldDisplay, Sound, RenderBridge, InterfaceLayer, FrameLoop`; Boot 154.3 ms (inside the 3 s target and the 10 s ceiling, `setup`'s shader loads included).
- `01-title-over-world-1280x720.png` (read back): the title sheet (The Folded Kingdom; New game and Load struck through, Quit, "Comes with the first place") on the kit's brown ground. That ground covers the whole 1280 by 720 window, so the world picture (960 by 540, drawn across 1280 by 720) is under it and cannot be seen. All four corners are `5c3e24`. No bar or black band.
- After the resize, the next frame printed `WorldViewport` 720 by 540.
- `02-resized-1440x1080.png` (read back): the same title. The kit's brown ground now covers the top 1440 by 810 (16:9 at the window's width). Below it, the world picture's clear colour (`4d4d4d`, grey) runs to the bottom, left and right edges. `WorldPicture`'s rect is 1440 by 1080. No black band anywhere. No camera exists until period-rendering story 007, so the world picture is only its clear colour.

**Lead rulings wanted.**
1. Confirm decision 3: the `RenderBridge` line in `App._exit_tree`, beside `VoiceBusPool`. The other way is a `teardown_modules()` in the `after_each` of every suite that boots App, across app/ and title/.
2. For the interface owner, not this story: at 4:3 the kit's title ground covers only the top 16:9 band (shot 02). Is that the sheet frame's intended placement? It is the kit's layout, not the world picture's.

## Lead rulings (2026-12-14, after build)

1. The `App._exit_tree` call to `RenderBridge.teardown()`, beside the `VoiceBusPool` line, is accepted. The bridge's teardown is safe twice, and adding `teardown_modules()` to every Boot suite's `after_each` would spread one rule across many files.
2. The builder's decisions 1, 2, 4 and 5 are accepted as recorded in Builder notes.
3. Shot 02 shows the title kit's ground covering only the top 16:9 band at 4:3, with the world's grey clear colour below. That is an interface defect, not this story's: the title's ground must fill the window at any aspect. The interface epic takes it as its next story.
4. The lead looked at shot 02: title sheet on the brown ground, grey world clear colour below, no black band. Matches the builder's description.

Status: Complete.
