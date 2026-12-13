# Story 012: `LightPool` never has more than `fx_lights_max` + 1 lights alive, the party's light always among them, each a shadowless omni light hidden at strength 0

> **Epic**: Period rendering and the render bridge
> **Status**: Complete
> **Layer**: Foundation (`src/render/`)
> **Type**: Logic
> **Estimate**: M
> **Milestone**: 2 (the party's torch in the walk); look lights at 3
> **Manifest Version**: 2026-12-13.2
> **Last Updated**: 2026-12-14

## Context

The game's own count is the only guard on lights (ADR-0002 Decision 4): no more than 8 lights other than the sun are ever alive, so the engine never has to leave one out, which it does unpredictably (joined spike, M2: the left-out light pops in at full strength). The lights are the one the party carries and up to `fx_lights_max` carried by looks. The bridge sets their strengths in its `present` through `LightPool`. This story builds the pool's count and its light settings; the masks by room are story 030 (Blocked).

**GDD**: `design/gdd/combat-presentation-and-feedback.md` rule 10a and formula 9a (through ADR-0002); system 4 has no GDD.
**Requirement**: none of this module's own. Serves `TR-feedback-006` (at most `fx_lights_max` shadowless lights, +1 never above 8) and `TR-feedback-018` ("light follows"), whose stories live in the combat-presentation epic.
*(Requirement text lives in `docs/architecture/tr-registry.yaml`.)*

**ADR Governing Implementation**: ADR-0002: The rendering path
**ADR Decision Summary**: Decision 4: one `OmniLight3D` a carrier plus the party's light, shadow off; at most `fx_lights_max` + 1 visible, `fx_lights_max` + 1 ≤ `max_lights_per_object` (8, kept at the default); a light at strength 0 is hidden and holds no place; a fading light counts until hidden. Key Interfaces (the mapping table): `omni_range` = `light_reach`; `omni_attenuation` 1.0, fixed; `light_color` = `light_colour`; `light_energy` = `light_now`, the strength handed each frame; `dyn_gain` 1.0. Guidelines: the light code asserts every `omni_range` it sets is at most `room_light_reach_max`. File: `src/render/light_pool.gd`.
**ADR Version**: ADR-0002 2026-12-12
**ADR status check**: Accepted. Ready, with lead decisions 1, 11 and 12 (the pool's interface, which light loses when full, and `room_light_reach_max` still null).

**Engine**: Godot 4.7.2 | **Risk**: HIGH (ADR-0002 Knowledge Risk)
**Engine Notes**: `rendering/limits/opengl/max_lights_per_object` default 8, read in 4.7.2 (probe 0002b); the engine's fall-off at `omni_attenuation` 1.0 measured (light spike, `probe`).

**Control Manifest Rules (Foundation, Rendering (ADR-0002))**:
- Required: dynamic lights are `OmniLight3D` with shadow off, `omni_attenuation` 1.0, `omni_range` from `light_reach`, strength handed by the game each frame, hidden at strength 0; the light code asserts every `omni_range` is at most `room_light_reach_max`. (ADR-0002 D4, Key Interfaces, Guidelines)
- Required: at most `fx_lights_max` + 1 lights visible at once, and that sum never above `max_lights_per_object` (8); the game's own count is the only guard. (ADR-0002 D4)
- Forbidden: never an `OmniLight3D` the light code did not make; never rely on what the engine does past `max_lights_per_object`. (ADR-0002 D4, Guidelines)

---

## Acceptance Criteria

*From ADR-0002 Validation 13 (a) and Decision 4:*

- [ ] **GIVEN** `fx_lights_max` 7 and the party's light lit, **WHEN** the pool is asked for `fx_lights_max` + 2 look lights (nine in all), **THEN** no more than 8 lights are alive, the party's light is among them, and the refused ask is answered as lead decision 11 rules; **AND GIVEN** `fx_lights_max` 8 handed to the pool (sum 9 above `max_lights_per_object` 8), **THEN** the pool refuses it at setup with one fault.
- [ ] **GIVEN** a look light handed strength 0.6, reach 6 and colour (1, 0.5, 0.2) this frame, **WHEN** the bridge's `present` runs, **THEN** its `OmniLight3D` has shadow off, `omni_attenuation` 1.0, `omni_range` 6, `light_energy` 0.6 and that colour; handed strength 0 it is hidden and no longer counted; **AND** a reach above `room_light_reach_max` fails the pool's assertion.

---

## Implementation Notes

- The pool's input interface is not in ADR-0002's Key Interfaces (only the file is named), and the record does not say who hands look lights to it (Combat presentation computes `light_now`; the party's light is 11 Spells and schools', not written). Lead decision 1: the technical director rules the interface before `/story-readiness`. The behaviour above holds whatever the method names.
- `fx_lights_max` and the light figures are Combat presentation's knobs; the pool takes `fx_lights_max` as a handed value, never reads that file.
- `room_light_reach_max` is null until 11 Spells and schools gives the party light its reach, and its getter errors while null (story 003). Lead decision 12: the walk's torch needs a value set first; the test sets one.
- Lights are made once (the pool's 8) and reused, hidden when free; never made per frame.
- Where a look's light stands (`light_stand_off`, the ray toward the eye) is Combat presentation's first story, not the pool's.

---

## Out of Scope

- Story 030: each light's `light_cull_mask` by room (Blocked, ADR-0001). The party light's strength and its sun share (11 Spells; R100 point 7). The look light's rise and fade (Combat presentation).

---

## Files

- `src/render/light_pool.gd`, `src/render/render_bridge.gd`
- `tests/unit/render/render_light_pool_test.gd`

---

## QA Test Cases

*N/A: no qa-lead specs at this tier; implement against the Acceptance Criteria above.* (QL-STORY-READY: NOT ASSESSED: the qa-lead could not be reached from the run that wrote this story, a subagent with no Agent tool. Run `/qa-plan period-rendering` before the first `/story-readiness`.)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/render/render_light_pool_test.gd`, must exist and pass under `bash tests/run.sh`.

**Status**: [x] Created, 28 tests passing

---

## Dependencies

- Depends on: `production/epics/period-rendering/story-003-render-knobs-checked-at-load.md`, `story-005-render-bridge-adds-the-global-shader-values.md`
- Unlocks: `production/epics/period-rendering/story-017-dynamic-lights-in-the-shared-light-function.md` (in game), `story-030-light-masks-by-room.md`; Combat presentation's light story (TR-feedback-006).

---

## TD ruling (2026-12-14)

Lead decision 1 is answered by `docs/architecture/adr-0002-rendering-path.md`, "Amendment 2026-12-14: `LightPool`'s interface". Lead decision 11 is applied there. Lead decision 12 stays open; the test sets a value. Status stays **Ready**.

- **Kind and maker.** `LightPool` is a `RefCounted`. The render bridge makes it once in `setup` (Boot stage 10 (b)). It makes 8 `OmniLight3D` (`LIGHTS_MADE`) once in `_init`: shadow off, `omni_attenuation` 1.0, energy 0, hidden. Light 0 is the party's; lights 1 to `fx_lights_max` carry looks.
- **Where the lights live.** Under one `Node3D` named `Lights`, from `lights_node()`. The bridge adds it under `WorldViewport` in `setup`, beside `PlaceRoot`. It stays at the origin, so a light's `position` is its world position.
- **Who hands what.** `RenderBridge.setup` gains `fx_lights_max: int` after `world_picture`, before `logger`; App reads it from Combat presentation's knobs, or hands 0 until that record exists. `RenderBridge.light_pool() -> LightPool`: App hands it at stage 10 (d) to Combat presentation and to the party light's owner, and to nobody else. The bridge's `present` calls `light_pool.present()` after the sun and before the clocks.
- **The calls.**
  - `_init(knobs: RenderKnobs, fx_lights_max: int, logger: Log) -> void`: `fx_lights_max` outside 0 to 7 is one fault and the nearest end is used.
  - `lights_node() -> Node3D`
  - `set_party(position: Vector3, strength: float, reach: float, colour: Color) -> void`: the party's light; never refused, never given back.
  - `ask() -> int`: a look light's handle, or `NO_LIGHT` (-1) and one log line when `look_max()` are held. The newest ask is the one refused; a held light is never taken back.
  - `set_look(handle: int, position: Vector3, strength: float, reach: float, colour: Color) -> void`
  - `give_back(handle: int) -> void`
  - `present() -> void`: the bridge's F6 present only; writes the nodes from the held values.
  - `lend(count: int, position: Vector3, reach: float) -> int` and `end_lend() -> void`: the warm-up only (story 025).
  - `lit_count() -> int`, `looks_held() -> int`, `look_max() -> int`, `teardown() -> void`.
- **Rules.** Look lights are counted by place held, not by strength, so at most `look_max()` + 1 ≤ 8 can ever show. Strength 0 or less, or reach 0 or less, hides a light at the next `present` and drops it from `lit_count()`; it keeps its place until given back. `NO_LIGHT` handed to `set_look` or `give_back` does nothing; a stale handle is one fault. A reach above `room_light_reach_max` is one fault and is drawn at that maximum; while the knob is null, a strength above 0 is one fault and the light stays hidden. No allocation in any call after `_init` (log text excepted). Values are held until handed again.
- **Knobs.** From `RenderKnobs`, once in `_init`: `room_light_reach_max_set` and `room_light_reach_max`. Handed: `fx_lights_max`.
- **Reading the criteria.** "The refused ask is answered as lead decision 11 rules": `ask()` returns `NO_LIGHT` for the 8th and 9th asks at `fx_lights_max` 7, with one log line each, and the 7 held lights and the party's stay. "Handed strength 0 it is hidden and no longer counted": hidden at the next `present`, out of `lit_count()`. "Fails the pool's assertion": one `Log.fault`, and `omni_range` held at `room_light_reach_max`. "Refuses it at setup with one fault": `fx_lights_max` 8 gives one fault and `look_max()` 7.
- **Files this adds to the story.** The setup callers change with the new argument: `tests/integration/render/render_bridge_globals_test.gd`, `tests/integration/render/render_world_viewport_size_test.gd`, `tests/visual/render_world_picture_fill_capture.gd`, and the example comment in `src/render/world_display.gd`.

## Completion Notes (2026-12-14)

Complete: both criteria and every rule of the TD ruling and the amendment of 2026-12-14 are met and tested. App's stage 10 (b) and (d) lines are owed to the boot epic (below); `src/app/` was not edited.

- **Built**: `src/render/light_pool.gd`, `LightPool extends RefCounted`, the amendment's API exactly: `LIGHTS_MADE` 8, `NO_LIGHT` -1, `_init(knobs, fx_lights_max, logger)`, `lights_node()`, `set_party`, `ask`, `set_look`, `give_back`, `present`, `lend`, `end_lend`, `lit_count`, `looks_held`, `look_max`, `teardown` (plus the constant `LIGHTS_NAME`). `_init` makes `Lights` (a `Node3D` at the origin) and 8 `OmniLight3D` children `Light0` to `Light7` (shadow off, `omni_attenuation` 1.0, energy 0, hidden); values are held in packed arrays of 8 made there. A handle is `(use count << 3) | index`, use counts from 1, raised on each `give_back`, so a kept handle is stale even when its light is handed out again. `src/render/render_bridge.gd`: `setup(knobs, view, view_knobs, place, world_viewport, world_picture, fx_lights_max, logger)` makes the pool after `MoverFeet` (the `MoverFeet.new(knobs, _globals, logger)` line kept) and adds `Lights` under `WorldViewport`; `light_pool()`; `present` calls `light_pool.present()` after the viewport sizing (where the sun will go) and before the clocks; `teardown` tears the pool down (takes `Lights` from the viewport and frees it). `tests/support/render_rig.gd` gains `fx_lights_max` (0 unless a test sets it before `set_up`).
- **Callers changed for the new argument**: `tests/integration/render/render_bridge_globals_test.gd`, `tests/integration/render/render_world_viewport_size_test.gd` (two calls, hand 0), `tests/visual/render_world_picture_fill_capture.gd` (0), `tests/picture/run_picture.gd` line 142 (0; edited on the lead's instruction mid-run), the examples in `src/render/world_display.gd` and `src/render/render_bridge.gd`. No caller in `src/app/` yet.
- **Test**: `tests/unit/render/render_light_pool_test.gd`, 28 tests: the 8 lights as made; criterion 1 (nine asks at 7: 7 handles, the 8th and 9th `NO_LIGHT` with one warning each, the 7 and the party's lit, 8 alive); `fx_lights_max` 8 one fault and `look_max` 7; -1 one fault and 0; 0 holds the party light only; the party light lit while every look place is held; an asked light hidden until `set_look`; criterion 2 through `RenderBridge.present` (shadow off, attenuation 1, range 6, energy 0.6, colour (1, 0.5, 0.2), position; nothing written before present); strength 0 hidden at the next present, out of `lit_count`, place kept; reach 0 hidden; values held over presents; reach 12 above 8 one fault over three frames and drawn at 8; a good reach re-arms the fault; null knob one fault per lit light naming the knob, all hidden; null knob at strength 0 raises nothing; stale handle (`set_look`, `give_back`, never asked) one fault each, nothing changes; `NO_LIGHT` does nothing; give back frees a place and the re-asked light is hidden; `lend` lights at once (white, 1, reach, position, every layer) and hides the rest; `present` writes nothing while lent and the play calls still work; `end_lend` hides at once and the next present draws the play lights; `lend` again replaces and clamps (9 to 8, -1 to 0); `lend` with a null knob lights none with one note; `end_lend` not lent does nothing; no object made and no static memory grown over 200 rounds of every hot call; a source scan of every function but `_init`, `teardown` and the `_log_` helpers for allocating constructs; teardown frees `Lights` from its parent and is safe twice; the bridge adds `Lights` under `WorldViewport`, hands `fx_lights_max` on (8 is one fault at setup) and its teardown frees it. Every node a test makes is freed (pools torn down, rigs freed, the test's parent freed in `after_each`).
- **Seen failing first**: `SCRIPT ERROR: Parse Error: Could not find type "LightPool" in the current scope` (suite did not load). Then against a stub with the full API doing nothing (and the bridge wired): 4 passed, 24 failed, e.g. `line 148: ask 1 is granted expected anything but -1`, `line 152: one line for each refusal: [] expected 2, got 0`, `line 167: [] expected 1, got 0` (fx 8), `line 168: the nearest end is used expected 7, got 0`, `line 238: nothing is written before present expected 0, got 8`, `line 243: one light shown expected 1, got 8`, `line 314: one fault, not one a frame: [] expected 1, got 0`, `line 322: never past the maximum expected 8.0 within 0.0001, got 5.0`, `line 352: one for the party's light, one for the look's: [] expected 2, got 0`, `line 386: set_look on a stale handle: one fault expected 1, got 0`, `line 486: hidden at once expected 0, got 8`, `line 115: expected &"Lights", got &""`, `line 127: light 0: energy 0 expected 0.0, got 1.0`. The 4 that passed against the stub were the null-knob-at-0 test, the teardown test (the stub's teardown was real) and the two allocation tests (a stub allocates nothing); each of those was then seen failing by a break below. Then 28 passed.
- **Broken on purpose after green, each caught, then restored (diffed clean)**: `fx_lights_max` clamped to 8 (`line 167: [] expected 1, got 0`, `line 168: expected 7, got 8`, `line 620`); strength ignored in `present` (`line 270: hidden expected 0, got 1`, `line 425`); reach 0 ignored (`line 286: expected 0, got 1`); use count not checked (`line 386: set_look on a stale handle: one fault expected 1, got 0`, `line 389`); reach not clamped (`line 322: never past the maximum expected 8.0 within 0.0001, got 12.0`, `line 339`); the reach fault once a frame (`line 314: ... expected 1, got 3`); null knob drawn (`line 355: expected 0, got 2`); `present` writing while lent (`line 468: the lent light is not overwritten expected Vector3(2, 1.5, -3), got Vector3(0, 1.6, 0)`); `end_lend` not hiding (`line 486: hidden at once expected 0, got 8`); a full count taking back light 1 instead of refusing (`line 150: the 8th ask is refused expected -1, got 17`); a look taking the party's place (`line 352: ... expected 2, got 4`, and the null-knob-at-0 test); a `PackedInt32Array` made in `present` (`line 575: present holds Packed: ...`; the runtime memory check alone does not see a short-lived allocation, which is why the source scan is there); the bridge not calling the pool's present (`line 243: one light shown expected 1, got 0`, `line 269`); the bridge not adding `Lights` (`line 619: Lights sits under WorldViewport`). One break was not a break: dropping the `_looks_held < _look_max` guard in `ask` changes nothing, since the search is bounded by `look_max` anyway (the guard only skips the search).
- **Engine (4.7.2, headless)**: a new `OmniLight3D` already has `shadow_enabled` false and `omni_attenuation` 1.0 (the stub's lights passed those lines); the pool sets both anyway, as the amendment says.
- **Suites (all exit 0)**: `bash tests/run.sh tests/unit/render` 90 passed; `tests/integration/render` 33 passed; `tests/unit` 1318 passed; `tests/integration/app` 90 passed; `bash tests/support/selfcheck.sh` 0; `bash tools/ci/spine_check.sh .` 0 (the render check passes: `OmniLight3D.new(` only in `light_pool.gd`); `bash tests/picture/run_picture.sh` 0 (`PICTURE RUN PASSED: 3 suites`). `godot --headless --path . --import --quit` run; `src/render/light_pool.gd.uid` kept.
- **Run result: N/A**: no shader draws a dynamic light until story 017, and no caller lights one until Combat presentation and the walk's torch.

### App lines owed (boot epic; `src/app/` not edited)

Stage 10 (b), when built (App hands 0 until Combat presentation's knobs record exists):

```gdscript
bridge.setup(render_knobs, keeper, view_knobs, ledger.render_view(),
		services.world_display.world_viewport(), services.world_display.world_picture(),
		0, services.logger)   # fx_lights_max: Combat presentation's knob when its record exists
```

Stage 10 (d): `bridge.light_pool()` handed to Combat presentation and to the party light's owner only.

### Lead ruling needed

1. **`give_back` hides at once.** The amendment says "Gives the light's place back and hides it"; the pool hides the node at once (when not lent) and drops it from `lit_count` then, rather than waiting for the next `present`.
2. **The reach fault needs a strength above 0.** A reach above the maximum handed at strength 0 raises nothing (it is held at the maximum and drawn so once lit, with its one fault then). The amendment says this only for the null knob.
3. **Re-arming.** A look light's reach fault (above the maximum or null knob) is re-armed when it is given back, so its next holder gets its own one fault; the party's light under a null knob faults once for the pool's life.
4. **`lend` edges.** With a null knob the note is written once in the pool's life, not once a call (the warm-up calls `lend` each slice). A lend reach above the maximum is one fault (re-armed by a good lend reach) and lit at the maximum; a lend reach of 0 or less lights none, with no line.
5. **Masks after a lend.** A lent light's `light_cull_mask` is set to every layer and not put back by `end_lend` (the engine default is every layer, so nothing differs today). Story 030 must write the play lights' masks in every `present`, not once.
6. **A bridge handed no viewport** still makes the pool; `Lights` is then in no tree and is freed by teardown.
7. **Node names** `Light0` to `Light7` are the pool's choice (the amendment names only `Lights`).
8. **`tests/picture/run_picture.gd`** was edited (the new argument, 0) on the lead's instruction; it is story 013's file.


## Lead rulings (2026-12-14)

1. **`give_back` hides the light at once** (when not lent) and drops it from `lit_count` then. A light given back has no holder to wait for. Accepted.
2. **A reach above the maximum at strength 0** raises no fault and is held at the maximum. The fault is for a light that would draw. Accepted.
3. **A look light's reach fault re-arms on `give_back`**, so each holder hears its own mistake once; the party light under a null knob faults once for the pool's life. Accepted.
4. **`lend` edge cases** (one note per pool life under a null knob; above the maximum is one fault and lit at the maximum; reach 0 or less lights none, silently): accepted.
5. **`end_lend` does not restore `light_cull_mask`.** Story 030 writes every light's mask in every `present`, so a lent mask never survives a frame of play. Written here for 030.
6. **A bridge with no viewport still makes the pool**; `Lights` sits in no tree and teardown frees it. Accepted.
7. **Node names `Light0` to `Light7`:** accepted.
8. **`tests/picture/run_picture.gd` was edited on the lead's instruction** for the new argument. Accepted.
9. **App lines owed:** stage 10 (b) hands `fx_lights_max` (0 until Combat presentation's knobs exist); stage 10 (d) hands `light_pool()` to Combat presentation and the party light's owner only (ADR-0005 amendment 2026-12-14). They land with the boot story that builds stage 10 (b). Story Complete.
