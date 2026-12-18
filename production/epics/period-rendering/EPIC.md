# Epic: Period rendering and the render bridge

> **Layer**: Foundation (ADR-0002, the manifest)
> **GDD**: docs/architecture/adr-0002-rendering-path.md (system 4 has no GDD (Not Started); ADR-0002 stands in, Accepted 2026-12-13)
> **Architecture Module**: `src/render/` (render bridge, the one `Camera3D` under `PartyView`, sun, light pool, light masks, `MoverFeet`, `ViewKick`, `PictureView`, `InstanceSlots`, `WarmUpTask`)
> **Milestone**: 2 (The walk): the walk needs a picture
> **Status**: Ready (parts Blocked: ADR-0001, ADR-0014)
> **Unblocked 2026-12-13**: ADR-0002 Accepted
> **Engine Risk**: HIGH
> **Manifest Version**: 2026-12-13.2
> **Stories**: 36 stories written (31, plus 032 to 036 for ADR-0020 added 2026-12-14); see Stories below

## Overview

This epic will build ADR-0002's shaders, lights and the render bridge: the one `Camera3D`, written once a frame last in its `f6_present` step from the party view's drawn pose (ADR-0017), the sun, the party's carried light and the effect lights, light masks, the global shader values, `MoverFeet`, `ViewKick`, `PictureView`, `InstanceSlots`, and the `WarmUpTask` run when a place loads.

**Status: Ready, parts Blocked.** Unblocked 2026-12-13: ADR-0002 Accepted, both its conditions met (the owner's "Yes, smooth enough" on the creature look clip at 20 poses a second, and the measuring program run on the owner's own graphics card). Stories may now be written. The first is ADR-0002's acceptance story (Migration Plan): it sets `project.godot` to `gl_compatibility` (both `renderer/rendering_method` keys, and `config/features`), and the coordinator sets `project.yaml` to `rendering: "Compatibility"` in the same commit; until then both files still say Forward+. What reads a real baked place (ADR-0001) or draws figures (ADR-0014) stays Blocked, below.

It is listed now so the gap is visible: Milestone 2's walk, Milestone 3's fight and the benchmark all need a picture, so ADR-0002's acceptance is on the critical path from Milestone 1 onward.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: The rendering path | Compatibility; shaders in display values through `to_screen()`; one shadowed sun a place and at most eight shadowless omni lights held to rooms by light layers; only movers cast; the shaders' own haze; a 540-line world picture smoothed up; `RenderBridge` the one writer of camera, sun, lights and shader globals | HIGH |
| ADR-0017: The party view | Movement owns the view's values (eye, shown and drawn poses, `ViewLease`); the render bridge alone writes the one `Camera3D`, once a frame in `f6_present` | HIGH |
| ADR-0013: Performance budgets and the reference machine | A 2019 integrated-graphics laptop class at 60 fps and 540 lines; per-system times are proposals until the benchmark runs, counts block now; `FrameTimer` is the one machine clock | HIGH |
| ADR-0020: Layered places, visibility and activity | `PieceCuller` in `f6_present` (place pipeline story 022); `LightPool` leaves hidden lights unlit; a far picture with its own `World3D` and camera, the sky moved into it; the far shader on the held place's haze; compression steps checked by the picture test (stories 032 to 036) | HIGH |

ADR-0002, the record this module rests on, was accepted on 2026-12-13 and now governs it.

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| none | No registered requirement belongs to this module alone; see Requirements served below | not applicable |

**Requirements covered by Accepted ADRs**: 0 / 0

### Untraced Requirements

None.

### Requirements served (stories live in the owning epic)

These cite ADR-0002, which this module implements; each is listed once, in its own system's epic, and its story there depends on this epic's.

TR-ui-001, TR-feedback-004, TR-feedback-006, TR-feedback-008, TR-feedback-009, TR-feedback-014, TR-feedback-018

## Blocked Parts

Marked as `docs/architecture/control-manifest.md` (Manifest Version 2026-12-13.2) marks them. No story is written for these parts until the record is accepted.

- Unblocked 2026-12-13: ADR-0002 Accepted. `src/render/`, the render bridge, camera write, `ViewKick`, `PictureView`, `WarmUpTask`, `LightPool`, `InstanceSlots`, `MoverFeet`, the shaders, render-data knobs and the rendering budget rows are no longer blocked by it.
- The bake side the bridge and shaders read (per-vertex `s` and haze colour, rooms and their layers, `shadow_keep`, the manifest's sun and haze figures): **Blocked until ADR-0001 is accepted** (ADR-0002 "What this record asks of ADR-0001"; manifest). Work against test geometry and the place harness until then.
- Figures' side (`mover_feet` written by Figures, `spatial_char_mover`, `spatial_char_shadow`, Boot stage 10 (d) for Figures): **Blocked until ADR-0014 is accepted** (manifest; ADR-0005 D9). No story is written for the two figure shaders: their design (the form term, the grown copy) is ADR-0014's, still Proposed.

### Owed when ADR-0001 (and for figures, ADR-0014) is accepted

ADR-0002's validation items that need a real baked place, a real figure or the first build. Each is an ADR-0002 check; write them with `/create-stories period-rendering` (it numbers on from 037; 032 to 036 are ADR-0020's) once the record they wait on is accepted.

| Planned story | Validation | Waits on |
|---|---|---|
| The production gorge's views replace the stand-ins in the picture test; a grounded mesh packed with ADR-0001's flags draws as unpacked | V1 (gorge views), V3 re-run, V20 | ADR-0001 |
| Decision 7 in the first place with a floor above a floor: 0 pixels below, the band at a roof's edge no wider than `sun_share_edge`, the shadow under the first real creature's body | V4 | ADR-0001; the creature part also ADR-0014 |
| A figure at 30 m sinks into the same haze as its ground; a figure at five points across a cave mouth matches its floor | V6, V21 (a) | ADR-0001, ADR-0014 |
| Rooms in the first place with rooms: the largest place uses 18 layers or fewer; the street fixture's house 3 dark | V14 (count), V24 | ADR-0001 |
| Dark places by eye: the first dark corridor with and without the torch; the patch under a dark covered part's haze | V16 (c), V18, V21 (b) | ADR-0001 |
| The first build on the owner's machine: frame times over the 60 s gorge walk with the torch on; no frame over 33 ms in the first 10 s after the warm-up; every light drawn; the patch's cost; the same look side by side; steps in the sky; `probe5` and `probe6` on the real card; story 019's dark-bake band (0.3) and whole-pixel line (Decision 7's worked figure + 1) re-measured on the real card (story 019, ruling 8) | V7, V8, V9, V10, V13 (b), V16 (a), V17, V25 | ADR-0001 (the gorge) |

### Owned by other epics (named as dependencies, not built here)

- Placing `WorldDisplay` and `WorldViewport` in the tree at Boot stage 9; App's stage 10 (b) line (`render_bridge.setup`), (f) (`add_child(render_bridge)`), and registering `present` in `f6_present` at stage 12: boot-and-composition-root (lead ruling (a)).
- Wiring 19 (`WorldStructure.place_loaded` to `RenderBridge._on_place_loaded`): events-and-wiring.
- Putting the `WarmUpTask` last in every loading list; `PlaceRenderView` and its fake: world-structure-and-loading.
- `PartyViewSource`, `ViewKnobs`, `FixedPartyView` and the keeper: party-movement-and-view.
- Writing the kick, placing marks, the look lights' strengths and stand-off, making cards: combat-presentation.
- The benchmark and ADR-0013 S5 (the instance-uniform cap on the reference class): measuring-and-budgets.

## Stories

Build order is the numbering; each story depends only on earlier ones, and cross-epic needs are named in each story's Dependencies. Story 001 (ADR-0002's acceptance story) comes first; 002 to 012 build the data, the bridge and its records; 013 is the picture test every shader story adds to; 014 to 024 are the shaders; 025 to 028 the warm-up, the ban check, Mobile and textures; 029 to 031 wait on ADR-0001.

| # | Story | Type | Status | Milestone | ADR |
|---|-------|------|--------|-----------|-----|
| 001 | [The renderer is Compatibility: both renderer keys, the feature tag and `project.yaml` change in one commit, and the running engine reports `gl_compatibility`](story-001-the-renderer-is-compatibility.md) | Integration | Complete | 2 | ADR-0002, ADR-0013 |
| 002 | [`HazeFormulas.fade_edge_bound` gives the longest edge the bake may leave beside an opening](story-002-haze-fade-edge-bound.md) | Logic | Complete | 2 | ADR-0002, ADR-0007 |
| 003 | [The render knobs are one sealed record read at Boot from `render_knobs.json`, and a missing or out-of-range value is handled as ADR-0007 says](story-003-render-knobs-checked-at-load.md) | Logic | Complete (needs App's `RenderSchema` line for a clean suite; see its notes) | 2 | ADR-0002, ADR-0007 |
| 004 | [`MoverFeet` writes at most 16 patches and skirts into the 16 by 4 `mover_feet` texture in the record's row layout](story-004-mover-feet-writes-its-rows.md) | Logic | Complete | 3 | ADR-0002 |
| 005 | [`RenderBridge.setup` makes the bridge and adds every global shader value before any world shader loads](story-005-render-bridge-adds-the-global-shader-values.md) | Integration | Complete (built ahead of 004: `MoverFeet` texture only; see its notes) | 2 | ADR-0002, ADR-0005, ADR-0017 |
| 006 | [`WorldDisplay` holds a 540-line `WorldViewport` as wide as the window's shape asks, drawn across the whole window, sized again on every resize](story-006-world-display-and-world-viewport.md) | UI | Complete (stage 9 App lines and the resize hearing are lead's; see its notes) | 2 | ADR-0002, ADR-0011, ADR-0005 |
| 007 | [The bridge makes `PartyView` with the one `Camera3D`, and `present` writes it last each frame](story-007-the-one-camera-written-last.md) | Integration | Complete | 2 | ADR-0017, ADR-0002, ADR-0004 |
| 008 | [The kick turns only the drawn picture, and `PictureView` places a world point where it is drawn](story-008-view-kick-and-picture-view.md) | Integration | Ready | 3 | ADR-0017, ADR-0002 |
| 009 | [Each `present` writes `world_time`, `stage_time` and `interface_time` from the game's clocks, wrapped](story-009-clock-values-for-shaders.md) | Logic | Complete (built ahead of 005; see its notes) | 2 | ADR-0002, ADR-0004 |
| 010 | [`InstanceSlots` lets each taker hold instance uniforms only within its share and the total](story-010-instance-slots-count-takers.md) | Logic | Complete | 3 | ADR-0002, ADR-0013 |
| 011 | [App builds `InstanceSlots` at Boot stage 9 from the render knobs](story-011-app-builds-instance-slots-at-stage-9.md) | Integration | Complete | 3 | ADR-0005, ADR-0002, ADR-0007 |
| 012 | [`LightPool` never has more than `fx_lights_max` + 1 lights alive, the party's light among them, each shadowless and hidden at 0](story-012-light-pool-holds-the-count.md) | Logic | Complete | 2 | ADR-0002 |
| 013 | [The picture test fails any view more than 2 in 255 off its kept picture, and never passes a view it could not compare](story-013-the-picture-test.md) | Integration | Complete | 2 | ADR-0002, ADR-0013 |
| 014 | [`to_screen()` hands a display value to the screen as it is, and `env_haze` sinks a plain surface into the place's air](story-014-screen-and-haze-includes.md) | Visual/Feel | Complete | 2 | ADR-0002 |
| 015 | [A grounded surface draws the plain picture until something casts on it, and a mover's shadow falls only where the bake found sun](story-015-grounded-surface-and-the-suns-call.md) | Visual/Feel | Complete | 2 | ADR-0002 |
| 016 | [The sun's shadow takes its look from `shadow_look`, and look C gives a 20 to 25 cm edge](story-016-the-suns-shadow-look.md) | Visual/Feel | Complete | 2 | ADR-0002 |
| 017 | [A dynamic light adds its light through the shared `light()`, 127 on a 0.5 grey floor, under the haze and never on it](story-017-dynamic-lights-in-the-shared-light-function.md) | Visual/Feel | Complete | 2 | ADR-0002 |
| 018 | [In shade a figure keeps a soft patch at its feet, in sun a skirt widens its rim, both off reads nothing](story-018-shade-patch-and-skirt.md) | Visual/Feel | Complete | 3 | ADR-0002 |
| 019 | [A mover, its skirt and its patch never take a point below `shadow_keep` of each light's pass, and two broken includes fail](story-019-never-past-the-shadow-tone.md) | Visual/Feel | Complete | 3 | ADR-0002 |
| 020 | [Blended ground, cut-out leaves and facing sprays take a mover's shadow and the torch like the ground](story-020-blend-cutout-and-sprite-surfaces.md) | Visual/Feel | Complete | 2 | ADR-0002 |
| 021 | [Sky, water, falls, mist and glows are plain, show what lies beneath, and draw in their fixed order](story-021-plain-world-shaders-and-their-order.md) | Visual/Feel | Complete | 2 | ADR-0002 |
| 022 | [Fight cards share one priority, draw back to front together, and take the haze by kind](story-022-fight-cards-order-and-haze.md) | Visual/Feel | Complete | 3 | ADR-0002 |
| 023 | [A see-through fight card brightens under the torch in a dark part and does not glow without it](story-023-see-through-card-lit-by-the-torch.md) | Visual/Feel | Complete | 3 | ADR-0002 |
| 024 | [A card's fade on an instance uniform draws as a material per card would, and past the cap a duplicated material draws the same](story-024-card-fade-and-the-cap.md) | Visual/Feel | Complete | 3 | ADR-0002, ADR-0013 |
| 025 | [The `WarmUpTask` draws every listed material behind Loading, a batch a slice, with 0 to 8 lights, done one slice after the last batch](story-025-warm-up-task.md) | Integration | Complete | 2 | ADR-0002, ADR-0004, ADR-0008, ADR-0013 |
| 026 | [The render ban check finds every forbidden line planted in a shader or script, `TIME` among them](story-026-render-ban-checks.md) | Integration | Complete | 2 | ADR-0002, ADR-0017, ADR-0005 |
| 027 | [The same views draw under Mobile with no error and stay within 3 in 255 where no light falls](story-027-the-other-renderer-runs.md) | Integration | Complete (advisory) | 2 | ADR-0002 |
| 028 | [The first imported tile and cut-out draw as the look test's did, and a far crown keeps its outline](story-028-world-texture-import-settings.md) | Visual/Feel | Complete | 2 | ADR-0002 |
| 029 | [On `place_loaded` the bridge records only, and that frame's `present` sets the sun, shadow, `shadow_keep`, haze and clear colour from the manifest](story-029-place-loaded-points-the-sun.md) | Integration | In Review (stills wait on story 007 and wiring 19) | 2 | ADR-0002, ADR-0008, ADR-0006, ADR-0017, ADR-0001 |
| 030 | [Each light's mask holds its room and every room joined by an opening within its reach](story-030-light-masks-by-room.md) | Integration | Complete | 2 | ADR-0002, ADR-0008, ADR-0001 |
| 031 | [`haze_colour_at()` gives the floor's haze colour by the bake's own formula, within 2 in 255 beside a door](story-031-haze-colour-at.md) | Logic | Complete | 2 | ADR-0002, ADR-0001 |
| 032 | [`LightPool` leaves a play light unlit for the frame when its piece is hidden and its reach touches no drawn piece, and its handle stays valid](story-032-light-pool-leaves-hidden-lights-unlit.md) | Integration | Complete | 2 | ADR-0020 (D3), ADR-0002 |
| 033 | [A far picture, a child of `WorldViewport` with its own `World3D`, holds the sky and the far forms, the world's sky mesh shows it at `SCREEN_UV`, and it stops updating when no far form and no open-air piece is in the row](story-033-far-picture-viewport.md) | Integration | Complete | 2 | ADR-0020 (D3, D4), ADR-0002 |
| 034 | [The far camera is written in the same `_write_camera` call as the world camera, with its pose and `fov`, and the world camera's far follows the held place's `view_far`](story-034-far-camera-and-view-far.md) | Integration | Complete | 2 | ADR-0020 (D4), ADR-0017 |
| 035 | [Far forms take the held place's haze by true distance, paler at each layer and never past 92 percent, and the composed frame passes the art director's value checks](story-035-far-shader-one-air.md) | Visual/Feel | Complete | 2 | ADR-0020 (D4, conditions 4 and 5), ADR-0002 |
| 036 | [A compression step passes only when each compressed texture's mean stays within 1 percent a channel of its lossless self and no block edge shows at the near read](story-036-compression-steps-pass-the-picture-test.md) | Visual/Feel | Complete | 2 | ADR-0020 (D10), ADR-0002 |
| 036b | [Compression views are judged over the surface's own pixels, far masses at 30 percent haze, and a leaf card at 1 m](story-036b-compression-views-judge-the-surface-only.md) | Visual/Feel | Complete | 2 | ADR-0020, ADR-0002 |
| 036c | [The place bake refuses compression step 4 for a place whose haze at 100 m is under 30 percent](story-036c-place-bake-refuses-step-four-in-clear-air.md) | Logic | Complete | 2 | ADR-0020 |
| 037 | [The cut-out shader reads its mip levels, and a far crown keeps at least 95 percent of its outline at 30, 60 and 100 m](story-037-cutout-reads-mip-levels.md) | Visual/Feel | Complete | 2 | ADR-0002 |
| 038 | [The warm-up compiles the cards' own-values shaders, so no card compiles a shader in play](story-038-warm-up-takes-card-own-shaders.md) | Integration | Complete | 2 | ADR-0002 |
| 039 | [The render bridge makes the place's Sun, so no light is made outside src/render](story-039-render-bridge-makes-the-sun.md) | Integration | Complete | 2 | ADR-0008, ADR-0002 |
| 040 | [The render bridge holds every listed shader from boot, so no thread-loaded place leaks](story-040-bridge-holds-every-shader-from-boot.md) | Integration | Complete | 2 | ADR-0002, ADR-0008 |

36 stories: 7 Logic, 14 Integration, 1 UI, 14 Visual/Feel; 3 Blocked (029 and 030 Integration, 031 Logic), 33 Ready (027 advisory). Stories 032 to 036 (added 2026-12-14) carry ADR-0020's rendering work and depend on place pipeline stories 022, 071, 072, 074 and 076; `PieceCuller` itself is place pipeline story 022, code in `src/render/`, signed by this epic's lead.

### Notes from story writing (2026-12-13)

Written by the producer under the owner's standing instruction ("You decide"); `/create-stories` run in autonomous form, its recommended option taken where it asks.

- **Loaded**: epic period-rendering; GDD none (ADR-0002 stands in); manifest 2026-12-13.2, "Rendering (ADR-0002)". ADRs: ADR-0002 Accepted, ADR-0017 Accepted, ADR-0013 Accepted, ADR-0004 Accepted, ADR-0005 Accepted, ADR-0006 Accepted, ADR-0007 Accepted, ADR-0008 Accepted, ADR-0011 Accepted, ADR-0001 Proposed, ADR-0014 Proposed.
- **QL-STORY-READY: NOT ASSESSED.** `review_gate` resolves to run, but the qa-lead could not be reached: the run was a subagent with no Agent tool. Each story's QA Test Cases says so; run `/qa-plan period-rendering` before the first `/story-readiness`.
- **Granularity**: `story_granularity` resolves to `fine`; followed as the world-queries epic does, one behaviour a story with one or two criteria where they share code and test. Every criterion is an ADR-0002 (or ADR-0017) Validation item, Key Interfaces line or Decision pass line.
- **Lead rulings applied (2026-12-13)**: (a) this epic builds `WorldDisplay` and `WorldViewport` (story 006); Boot places them in the tree at stage 9; world-queries story 014 depends on story 006. (b) The render-data knobs are this epic's (story 003); data-and-text only checks them at load through the schema list.
- **Blocked stories and Blocked Parts**: an ADR-0002 behaviour whose code is this epic's but whose data is ADR-0001's got a Blocked story (029, 030, 031). Validation items that need a real baked place or the first build are listed above as owed. The figure shaders (ADR-0014's design) get no story.
- **Stand-ins**: every shader story runs on hand-built test geometry whose vertex colour and `CUSTOM0` the fixture writes, as ADR-0002 Validation 1 allows until the gorge exists. No prototype file is copied (Migration Plan).
- **Type choice**: shader stories are Visual/Feel (retained screenshots and a lead sign-off) with their measured figures kept as picture-test suites, since the record says "kept as a test"; story 006 is UI (TR-ui-001's world half); story 001 is Integration with a retained title screenshot, since the change is player-observable.
- **Index**: `production/epics/index.md`'s Stories cell for this epic set to `31 stories`; its Status cell left to the agent editing ADR-0002 status lines.

### Lead decisions needed (numbered as the stories cite them)

1. **`LightPool`'s interface** (story 012): ADR-0002 names only the file; who hands look lights and the party light to it, and by what calls, is not in any record. Technical director, before story 012's `/story-readiness`.
   - **Answered 2026-12-14**: see `docs/architecture/adr-0002-rendering-path.md`, "Amendment 2026-12-14: `LightPool`'s interface".
2. **The clocks' wrap period** (story 009): no record gives it. Proposed: 3600 s for all three clocks, one named constant.
3. **`FeetPatch` and `FeetSkirt`** (story 004): ADR-0002's `MoverFeet.write` names them; ADR-0014 lists them under `src/presentation/figures/`, which is Blocked. Proposed: make them in `src/render/` from ADR-0002's own row layout; ADR-0014 points to them.
4. **Layer**: this epic's header says Core; ADR-0002's Engine Compatibility says Foundation and the manifest lists Rendering under Foundation Layer Rules. Stories say Foundation, as world-queries ruling 4 let the records win; the header line is left for the lead to correct.
5. **Where picture tests live** (story 013): `bash tests/run.sh` is headless and draws nothing. Proposed: `tests/picture/` with its own xvfb runner, beside `tests/perf/`; the manifest's Test Rules and `tests/README.md` gain a line.
6. **Global values before any place** (story 005): proposed no haze (`haze_most` 0) and `shadow_keep` (1, 1, 1), the values that change nothing, until a manifest sets them.
7. **The warm-up's batch size** (story 025): proposed a render knob `warm_up_batch`, 8 to start.
8. **The camera's cull mask and layer 1** (story 007): rooms are 2 to 19; whether the world camera also draws held-back layer 1 waits on ADR-0001 naming the layer of plain surfaces under no room.
9. **The first imported texture** (story 028): proposed the look test's own tile and foliage images, imported as marked stand-ins.
10. **Which plain shaders animate** (story 021; Validation 22's held-world half): 4 Period rendering has no GDD; until it says, none animates.
11. **Which light loses when the count is full** (story 012): proposed: the newest look light is refused; the party's light never is.
12. **`room_light_reach_max` is null** (story 012): its getter errors until 11 Spells and schools gives the party light its reach, so the walk's torch cannot be lit in game until the game designer sets it.
13. **The warm-up's own lights** (stories 025, 026): the Guidelines forbid an `OmniLight3D` "the light code did not make"; the warm-up makes 0 to 8 for a slice. Proposed: allowed by name, or the warm-up borrows them from `LightPool`.
14. **Bases from epics with no stories** (story 005): `PartyViewSource`, `ViewKnobs`, `FixedPartyView` (party-movement-and-view) and `PlaceRenderView`, `FakePlaceRenderView` (world-structure-and-loading). Proposed, as world-queries ruling 7 did for `BearerId`: whichever story is built first creates them as their records give them.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every validation item of the governing records that this module owns is verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/`, `tests/integration/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/` (a lead sign-off too for Visual/Feel)
- Nothing marked Blocked above is built before its record is accepted
- ADR-0002 is Accepted before the first story is written (met 2026-12-13)

## Lead rulings (2026-12-13)

On the story writer's numbered decisions (the stories cite them by these numbers):

1. `LightPool`'s interface: the technical director rules before story 012 is built; 012 waits for that ruling, not for an ADR.
   - **Answered 2026-12-14**: the technical director ruled it in `docs/architecture/adr-0002-rendering-path.md`, "Amendment 2026-12-14: `LightPool`'s interface".
2. Shader clocks wrap every 3600 s.
3. `FeetPatch` and `FeetSkirt` are made in `src/render/` (ADR-0002 names them; ADR-0014's figures use them later).
4. Layer is Foundation; the header is fixed.
5. Picture tests live in `tests/picture/` with their own xvfb runner; the manifest and `tests/README.md` gain a line when story 013 is built.
6. Before any place loads: no haze and `shadow_keep` 1.
7. A new render knob `warm_up_batch`, 8 to start, checked at load like the rest.
8. Whether the camera also draws layer 1 waits on ADR-0001.
9. The first imported textures are the look test's tiles, marked as stand-ins.
10. No plain shader animates until a design says one does.
11. A full light count refuses the newest look light, never the party's own light.
12. `room_light_reach_max` gets a value from the game designer before the torch is lit in game; the torch and spell light are owner asks, so this is owed early (a lead task).
    - Answered 2026-12-14: the lead set it to 12 m in the shipped file (ADR-0002 amendment 2026-12-14, second). 11 Spells and schools may change it later.
13. The warm-up borrows its lights from `LightPool` rather than making its own; the guideline stands.
14. A base owned by an epic with no stories yet (`PartyViewSource`, `ViewKnobs`, `PlaceRenderView` and their fakes) is made by whichever story first needs it, in the folder its owning ADR names, and that story says so.

## Lead rulings (2026-12-14, one air)

1. ADR-0002 is amended for one air (`docs/architecture/adr-0002-amendment-2026-12-14-one-air-haze.md`). The control manifest is 2026-12-14.3.
2. Owed: the warm-up list leaves out the cards' own-values shaders (`spatial_fx_card_*_own`), so the first card past the cap could compile in play (Validation 7). Story 038 adds them to the warm-up list.
3. Story 014's "h 0.93 at 300 m" picture check runs with `haze_end` 0, so it tests only the fog branch. The story 035 rework sets `haze_end` in that check, or adds one that does.

## Lead rulings (2026-12-18, the fall shader)

1. Place-pipeline story 030 edited `spatial_env_fall.gdshader`: a `scroll_speed` uniform (default 0) and the global `world_time` scroll the tile down the sheet. It reads no other clock, and `render_plain_surfaces_picture.gd` asserts that for this shader alone.
