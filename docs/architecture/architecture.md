# The Folded Kingdom: Master Architecture

## Document Status

| Field | Value |
|---|---|
| Version | 3 |
| Last Updated | 2026-12-12 |
| Status | Version 2 revised 2026-12-12 after TD-ARCHITECTURE (REJECT, 6 blocking) and LP-FEASIBILITY (CONCERNS, 5 blocking). Version 3 revised 2026-12-12 after the second looks of the same date: TD-ARCHITECTURE CONCERNS (2 blocking for later records) and LP-FEASIBILITY CONCERNS (1 blocking); this revision answers them (§ 21). The confirming read is the coordinator's. |
| Engine | Godot 4.7.2 (pinned 2026-10-17), GDScript |
| GDDs Covered | All 13 approved GDDs as of commit `3a1929e` (after ruling R91): input-and-bindings, party-movement-and-camera, game-flow, heroes-and-party, hero-actions, hits-damage-and-defence, conditions, creature-behaviour, creature-roster-and-threat-reading, interface-foundation, hud, combat-presentation-and-feedback, sound-playback-and-mix |
| ADRs Referenced | ADR-0001 How places are made (Proposed); ADR-0002 Rendering path (Proposed, third form, with the haze-by-room change of 2026-12-12); ADR-0003 What a save can identify (Proposed) |
| Workflow / density | `modes.rigor: full`, so workflow `full` and density `thorough` |
| Technical Director Sign-Off (TD-ARCHITECTURE) | version 1: REJECT; version 2: CONCERNS (second look, 2026-12-12); version 3: **APPROVE** (third look, 2026-12-12): both blocking findings closed, all advisory findings made, nothing blocks writing ADR-0004 to ADR-0009 or ADR-0011; ADR-0011 is not to be Accepted before its three Wave 0b spikes report. Two advisory edits asked at the third look are made (§ 14.1) |
| Lead Programmer Feasibility (LP-FEASIBILITY) | version 1: CONCERNS; version 2: CONCERNS (second look, 2026-12-12); version 3: **FEASIBLE** (third look, 2026-12-12), LP-S1 closed, five advisories V1 to V5 made in this pass (and the small V6) |

How this document was made: the `create-architecture` skill, phases 0 to 7, run without
questions under the owner's standing words ("Stop asking so many questions man. You have free
reign. You know what I want." and "You decide on the approach. I want a full solid game.").
Where the skill asks the owner to choose, the choice is made here, marked **Decision**, with
its reason, and listed in § 20 so a reviewer can overrule it in one place. Version 2 also
carries the coordinator's decisions D1 to D9 on the two reviews; § 21 records every review
point and what changed.

Words used here as the GDDs use them: a **system** is one of the 47 in
`design/gdd/systems-index.md`; a **module** is the code that builds a system (one folder);
a **service** is an object the composition root makes once and hands out; an
**announcement** is a past-tense signal; a **frame** is one drawn frame; a **step** is a
callable that `FrameLoop` runs in a phase; a **drain** is `FrameLoop` running the deferred
calls (§ 7.3).

---

## 1. Engine Knowledge Gap Summary

The model's training stops at about Godot 4.3. 4.5, 4.6 and 4.7 are past it (VERSION.md).
Every engine call named in this document was checked against `docs/engine-reference/godot/`.
Where the reference is silent the text says **NOT SOURCEABLE** and the item is in § 19. Facts
the lead programmer probed in 4.7.2 (LP review) are marked "(LP probe)".

| Domain | Risk | What changed that matters here | How this architecture deals with it |
|---|---|---|---|
| Rendering | HIGH | 4.6 glow before tonemap; 4.7 HDR output, AreaLight3D, CanvasItem lines lose antialiasing; new projects default stretch `canvas_items`/`expand` | ADR-0002 settles the path (Compatibility, own shaders, no WorldEnvironment effects, no StandardMaterial3D). The interface draws no antialiased lines it relies on. Stretch is set explicitly (§ 6.3), not left to the default |
| Physics | HIGH | Jolt default since 4.6; 4.7 `WorldBoundaryShape3D` sign flipped under Jolt; SoftBody changes | No physics body moves by simulation in play. The game's own registry holds the party's and creatures' cylinders (§ 6.6). The engine holds only static bodies: loaded cells, and parts made through the physics server and moved with `body_set_state`. No `WorldBoundaryShape3D`, no soft bodies. `physics/3d/run_on_separate_thread` is set off explicitly |
| Input | HIGH | 4.5 SDL3 gamepads; 4.6 mouse focus split from keyboard/gamepad focus; 4.7 `DEVICE_ID_MOUSE`/`DEVICE_ID_KEYBOARD` | Our own action layer over raw `InputEvent`s (ADR-0009, Foundation). Device taken from the event's class and the 4.7 constants, never from `device == 0` |
| UI | HIGH | 4.5 recursive Control disable, FoldableContainer, AccessKit; 4.6 dual focus; 4.7 `Control.offset_transform_*`, `RichTextLabel` image units | Kit Controls are display-only (§ 6.9); all action comes through Input in F2. One focus is ours (ADR-0011, Foundation). AccessKit follows engine focus, so how a screen reader learns our focus is an open question (§ 19 row 19) |
| Audio | MEDIUM (HIGH for how a lean sounds, which no one has heard yet) | 4.7 `AudioStreamPlayer3D.area_mask` defaults to 0; `AudioEffectSpectrumAnalyzer.tap_back_pos` removed | Placement arithmetic (distance, lean, wall) is ours. `AudioStreamPlayer` has no pan (MEASURED); the sound-voice spike's pick, a pool of voice buses each with a panner, is the working assumption for ADR-0012 (§ 4.3, § 18). Every sound figure is a headless measurement; nothing has been heard by ear |
| Navigation | MEDIUM | 4.5 dedicated 2D nav server (3D unchanged in the reference) | `NavigationServer3D` path queries only; one map per body-size class (§ 6.7) |
| Scripting | HIGH | 4.5 variadic args, `@abstract`; 4.7 typed-return overrides need an explicit return; packed-array element writes no longer call the setter | `@abstract` for every faked dependency (works in 4.7.2, LP probe). No public name shadows `Object`, `RefCounted`, `Node` or `Resource` (§ 13.1; a redefined `get` is a parse error, LP probe). Every overriding typed function returns explicitly |
| Animation | MEDIUM | none listed for 4.5 to 4.7 that we use | `AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL`, `AnimationPlayer.advance` and `Tween.custom_step` exist in 4.7.2 (LP probe); used to hold animation to our clocks (§ 6.9) |
| Tooling | MEDIUM | `--check-only -s` fails on autoload identifiers; fresh clone needs `--import` | No autoloads (§ 6.1), so the parse check stays usable. CI imports first; `tests/run.sh` should import on its own (a story, § 21) |

Low-risk domains used: `JSON`, `FileAccess`, `DirAccess`, `Callable`/signals, `RefCounted`,
`SubViewport`, `CanvasLayer`, `Camera3D`, `DirectionalLight3D`/`OmniLight3D` (as ADR-0002
measured them).

---

## 2. Technical Requirements Baseline (summary)

The full list is at `/tmp/claude-0/s/486740622801/scratchpad/arch/tr-baseline.md`
(241 requirements, revised with this version: six coverage cells corrected). Every ID is
**provisional**: `docs/architecture/tr-registry.yaml` is empty, so IDs start at 001 for each
slug. `/architecture-review` makes them permanent. No GDD is left out.

| System | Slug | TRs |
|---|---|---|
| 1 Input and bindings | input | 18 |
| 2 Party movement and camera | movement | 18 |
| 6 Game flow | flow | 18 |
| 7 Heroes and party | party | 16 |
| 8 Hero actions | actions | 19 |
| 9 Hits, damage and defence | hits | 19 |
| 10 Conditions | conditions | 18 |
| 12 Creature behaviour | behaviour | 20 |
| 13 Creature roster and threat reading | roster | 14 |
| 29 Interface foundation | ui | 18 |
| 30 HUD | hud | 21 |
| 31 Combat presentation and feedback | feedback | 22 |
| 36 Sound playback and mix | sound | 20 |
| **Total** | | **241** |

By domain (a TR with two domains counts in both, so the column sums to 281):

| Domain | Count | | Domain | Count |
|---|---|---|---|---|
| LOOP (frame order, clocks, modes) | 81 | | REND | 13 |
| UI | 40 | | SAVE | 9 |
| DATA | 32 | | SCENE | 7 |
| PHYS | 25 | | TEST | 6 |
| AUDIO | 23 | | RNG | 4 |
| INPUT | 21 | | NAV | 3 |
| PERF | 14 | | TEXT | 3 |

LOOP dominates: most of what the GDDs ask of code is order and timing, which is why the frame
loop is the spine (§ 6) and its ADR is written first.

Coverage by record (a TR naming two records counts under each): ADR-0001 4, ADR-0002 10,
ADR-0003 7; planned ADR-0004 40, ADR-0005 5, ADR-0006 8, ADR-0007 12, ADR-0008 6, ADR-0009 20,
ADR-0010 26, ADR-0011 26, ADR-0012 18, ADR-0013 12, ADR-0014 2. "arch" (settled by this
document): 68 rows alone, 2 more shared with a record.

Slug, source folder and test folder, once (LP 3). `tests/unit/<slug>/` means the slug column.

| Slug | Source folder | Test folders |
|---|---|---|
| input | `src/input/` | `tests/unit/input/`, `tests/integration/input/` |
| movement | `src/gameplay/movement/` | `tests/unit/movement/`, `tests/integration/movement/` |
| flow | `src/flow/` | `tests/unit/flow/`, `tests/integration/flow/` |
| party | `src/party/` | `tests/unit/party/` |
| actions | `src/gameplay/hero_actions/` | `tests/unit/actions/` |
| hits | `src/gameplay/hits/` | `tests/unit/hits/`, `tests/integration/hits/` |
| conditions | `src/gameplay/conditions/` | `tests/unit/conditions/` |
| behaviour | `src/gameplay/creatures/` | `tests/unit/behaviour/`, `tests/integration/behaviour/` |
| roster | `src/gameplay/roster/` | `tests/unit/roster/` |
| ui | `src/ui/kit/` | `tests/unit/ui/`, `tests/integration/ui/` |
| hud | `src/ui/hud/` | `tests/unit/hud/`, `tests/integration/hud/` |
| feedback | `src/presentation/combat/` | `tests/unit/feedback/`, `tests/integration/feedback/` |
| sound | `src/audio/` | `tests/unit/sound/`, `tests/integration/sound/` |
| core, app (no GDD) | `src/core/<part>/`, `src/app/` | `tests/unit/core/`, `tests/integration/app/` |

---

## 3. System Layer Map

### 3.1 Code layers

The index's layers are a **design order** (what must be written first). Code layers are a
**dependency rule**: a module may call down, never up; it may listen to anything it is given.
The two differ in a few places, named in § 3.3. One module is exempt: `src/app/`, the
composition root, builds everything and so depends on everything; nothing depends on it.

```
+--------------------------------------------------------------------------+
| POLISH        41 Onboarding . 42 Accessibility . 43 Localisation .       |
|               44 Store platform                                          |
+--------------------------------------------------------------------------+
| PRESENTATION  29 kit pieces . 30 HUD . 31 Combat presentation .          |
| (listens;     32 Hero menus . 33 Map . 34 Conversation screens .         |
|  never        35 Title/system menus . 40 Journal . 37 Music              |
|  decides)                                                                |
+--------------------------------------------------------------------------+
| FEATURE       8 Hero actions . 9 Hits . 10 Conditions . 12 Creature      |
| (rules of     behaviour . 13 Roster . 5 Interaction . 11 Spells .        |
|  play)        14 Shortcuts . 15 Rest/defeat . 16 Sanctuary . 17 Villains|
|               18 Skills . 19 Party creation . 20 Danger . 21 Sealed heart|
|               22 Items . 23 Rewards . 24 Attrition . 25 Trade .          |
|               38 People . 39 Staged entrances . 46 Stealth .             |
|               47 Population                                              |
+--------------------------------------------------------------------------+
| CORE          7 Heroes and party . 2 Party movement . 3 World structure .|
| (the world    4 Period rendering . 36 Sound playback . 45 Atmosphere .   |
|  and party)   27 Save and load                                           |
+--------------------------------------------------------------------------+
| FOUNDATION    6 Game flow (modes, clocks) . 1 Input . 26 World state .   |
|               29 Interface foundation rules (units, focus, text) .       |
|               28 Settings (options file, read at Boot)                   |
+--------------------------------------------------------------------------+
| PLATFORM      frame loop . deferrer . clocks . data catalogue . text .   |
| (no system #) chance . log . world query . mover registry . nav query .  |
|               save file I/O                                              |
+--------------------------------------------------------------------------+
| GODOT 4.7.2   SceneTree . Compatibility renderer . Jolt (static queries) |
|               NavigationServer3D . AudioServer . JSON . FileAccess       |
+--------------------------------------------------------------------------+
  src/app/ (composition root) sits beside the stack: exempt, builds all of it.
  29 is split: its rules are Foundation; its kit pieces are drawn in Presentation.
  Only the kit's Presentation half calls Sound (for the kit's cues, rule 41).
```

### 3.2 All 47 systems

"Designed" rows have an approved GDD. Every other row: **interface provisional until its
document is written.** The folder is where its module will live (§ 12).

| # | System | Code layer | Module folder | One-line responsibility | Status |
|---|---|---|---|---|---|
| 1 | Input and bindings | Foundation | `src/input/` | Turns device events into actions in contexts, stamped on the interface clock | Designed |
| 2 | Party movement and camera | Core | `src/gameplay/movement/` | Moves the party body one `world_step` a frame; owns the view | Designed |
| 3 | World structure and area loading | Core | `src/world/` | Loads baked places by cell; mover registry; arrival points; tells others an area is left | Provisional |
| 4 | Period rendering | Core | `src/render/` | ADR-0002's shaders, lights and the render bridge | Provisional (ADR-0002 stands in) |
| 5 | Interaction | Feature | `src/gameplay/interaction/` | Use, open, read in the world | Provisional |
| 6 | Game flow | Foundation | `src/flow/` | Mode stack, pause levels, the three clocks, loading tasks | Designed |
| 7 | Heroes and party | Core | `src/party/` | Hero records, stats, modifiers, pools, Standing/Down, party down | Designed |
| 8 | Hero actions | Feature | `src/gameplay/hero_actions/` | Four hands: presses, wind-ups, releases, recoveries | Designed |
| 9 | Hits, damage and defence | Feature | `src/gameplay/hits/` | Strikes, shapes, shots, harm, pushes, falls, the account of a blow | Designed |
| 10 | Conditions | Feature | `src/gameplay/conditions/` | Laying, ticking, marks, ends, cures | Designed |
| 11 | Spells and schools | Feature | `src/gameplay/spells/` | Spell acts as act rows; schools | Provisional |
| 12 | Creature behaviour | Feature | `src/gameplay/creatures/` | Minds, senses, paths, hands, turn book | Designed |
| 13 | Creature roster and threat reading | Feature | `src/gameplay/roster/` | Kinds, creatures, hurt states, standing, the read | Designed |
| 14 | Shortcuts and mechanisms | Feature | `src/gameplay/mechanisms/` | Doors, lifts, levers; moves ADR-0001 parts in the mover registry | Provisional |
| 15 | Rest shrines, defeat and return | Feature | `src/gameplay/rest/` | Shrines, the real Defeat, return | Provisional |
| 16 | The sanctuary | Feature | `src/gameplay/sanctuary/` | The safe hub's services | Provisional |
| 17 | Villain encounters | Feature | `src/gameplay/villains/` | Villain fights and their moments | Provisional |
| 18 | Skills and masters | Feature | `src/gameplay/skills/` | Skill ranks, training | Provisional |
| 19 | Party creation | Feature | `src/gameplay/party_creation/` | Builds the four heroes for a new game | Provisional |
| 20 | Danger gradient and encounter placement | Feature | `tools/places/` + data | Placement rules at bake time; runtime reads only | Provisional |
| 21 | The sealed heart | Feature | `src/gameplay/sealed_heart/` | The end goal's state | Provisional |
| 22 | Items, equipment and inventory | Feature | `src/gameplay/items/` | Items as data; equipping adds modifiers | Provisional |
| 23 | Placed rewards and loot | Feature | `src/gameplay/loot/` | Placed and dropped rewards | Provisional |
| 24 | Attrition and supplies | Feature | `src/gameplay/supplies/` | Supplies spent over time | Provisional |
| 25 | Trade and services | Feature | `src/gameplay/trade/` | Buying, selling, services | Provisional |
| 26 | World state and object identity | Foundation | `src/persistence/world_state/` | ADR-0003's `WorldState` | Provisional (ADR-0003 stands in) |
| 27 | Save and load | Core | `src/persistence/save/` | Slots, save and load modes, the collect step, ADR-0003's `SaveFile` | Provisional (ADR-0003 stands in) |
| 28 | Settings | Foundation | `src/settings/` | Player options file, read at Boot; hands option values to owners | Provisional |
| 29 | Interface foundation | Foundation + Presentation | `src/ui/kit/` | Units, canvas, frames, kit pieces, focus, screens, notices, text | Designed |
| 30 | HUD | Presentation | `src/ui/hud/` | Plates, yoke, marks, say line, read | Designed |
| 31 | Combat presentation and feedback | Presentation | `src/presentation/combat/` | Arcs, hit effects, cries, view kick, slowed moments, fx lights | Designed |
| 32 | Hero menus | Presentation | `src/ui/screens/hero/` | Sheets for heroes, spells, items | Provisional |
| 33 | Map | Presentation | `src/ui/screens/map/` | Map sheet and the HUD's map corner | Provisional |
| 34 | Conversation and service screens | Presentation | `src/ui/screens/conversation/` | Talk and service sheets | Provisional |
| 35 | Title and system menus | Presentation | `src/ui/screens/title/` | Title, load/save slots, options | Provisional |
| 36 | Sound playback and mix | Core | `src/audio/` | Named sounds, clocks, voices, mix, limiter | Designed |
| 37 | Music and signature sounds | Presentation | `src/audio/music/` | Music choice by place and moment | Provisional |
| 38 | People and conversation | Feature | `src/gameplay/people/` | People, talk trees | Provisional |
| 39 | Staged entrances | Feature | `src/gameplay/staging/` | Staged moments on the stage clock | Provisional |
| 40 | Journal | Presentation | `src/ui/screens/journal/` | Notes kept by the party | Provisional |
| 41 | Onboarding | Polish | `src/polish/onboarding/` | First-time teaching | Provisional |
| 42 | Accessibility options | Polish | `src/settings/` (options) | Options owned by other systems, gathered | Provisional |
| 43 | Localisation readiness | Polish | `assets/text/` + `tools/text/` | Text tables per language; checks | Provisional |
| 44 | Store platform integration | Polish | `src/platform/` | Store APIs behind one interface | Provisional |
| 45 | Region atmosphere and weather | Core | `src/world/atmosphere/` | Haze, weather, place light changes | Provisional |
| 46 | Set-piece stealth | Feature | `src/gameplay/stealth/` | Stealth set pieces over creature senses | Provisional |
| 47 | Creature population | Feature | `src/gameplay/population/` | Which creatures exist where; respawn rules | Provisional |

### 3.3 Where code layers differ from the index's design layers

| System | Index layer | Code layer | Why |
|---|---|---|---|
| 7 Heroes and party | Foundation | Core | It needs the deferrer and FrameLoop's end-of-frame step (Platform). It calls nothing above. |
| 6 Game flow | Core (R91) | Foundation | Its only hard design dependency is 1 Input. In code, Input listens to Game flow for its context, and Game flow listens to Input's focus-loss announcement; neither calls the other's commands directly. Clocks must exist before any Core module. |
| 28 Settings | Core | Foundation | It is read at Boot before Input and the kit; Input and the kit take option values from it (TD A3). It depends on nothing above Foundation in code: other systems register their options' schemas with it. |
| 9 Hits | Core (hard dep on 30 HUD) | Feature | The index's dependency on 30 is "showing which hero a blow fell on". In code Hits announces; the HUD listens. No upward call. |
| 29 Interface foundation | Core | Foundation + Presentation | Its text, units and focus rules are used by everything; its pieces are drawn last. Only the Presentation half calls Sound. |
| 2, 3, 4 cycle | Core | Core | Broken by interfaces: 2 asks a `WorldQuery` (filled by 3's loaded cells and mover registry); 4 reads 2's view from a value handed over each frame. |
| 37 Music | Feature | Presentation | It only listens and asks Sound for named sounds. |

Hits and Conditions call each other (Hits lays a condition a strike carries; Conditions gives
Hits one direct strike per tick, Conditions rule 12). **Neither holds the other**: Hits holds
a `ConditionLayer` (`@abstract`, one method `lay` added to `ConditionsView`'s read side, § 13.4), Conditions holds a `StrikeSink`
(`@abstract`, one method `strike`). App builds both, then binds each to the other's narrow
interface once at Boot (`bind_*`, asserted to run once). At run time the calls cannot loop: a
tick's strike is direct, carries no condition and so never calls `lay`; `lay` never strikes.
A unit test per side asserts it (a fake records any re-entry and fails).

World structure (3) and Save and load (27) call each other too (LP-V2): 27 asks 3 to load a
place (`load_place`, § 5.3 LOAD step 4), and 3 asks 27 to collect before a place unloads (§ 6.8).
**Neither holds the other's concrete class**: World structure takes a `CollectStep` (`@abstract`,
one method `collect()`) in its `setup`, implemented by Save and load; App hands it over at Boot
stage 10. `collect()` only calls each `SaveWriter.write_to(store)` in the fixed order and never
loads or unloads, so the calls cannot loop.

---

## 4. Module Ownership

Each row: what it owns (state nobody else writes), what it exposes, what it consumes, the
engine APIs it touches and their risk. Systems in `src/gameplay/**`, `src/party/`,
`src/flow/`, `src/persistence/` are plain `RefCounted` objects with no node, so they run in
unit tests without a scene tree. Only the modules marked **Node** live in the tree. Every
module that changes play state in answer to an announcement holds the `Deferrer` (§ 7.3).

### 4.1 Platform

| Module | Owns | Exposes | Consumes | Engine APIs (risk) |
|---|---|---|---|---|
| `src/app/` (Node, exempt) | The composition root; Boot stages; the voice bus pool's creation; the Boot behaviour check (§ 6.6); recording the close request | Nothing to game code | Every service | `Node`, `NOTIFICATION_WM_CLOSE_REQUEST` with `auto_accept_quit` off (LOW; check, § 19) |
| `core/frame` (Node) | The phase list, the drain points | `FrameLoop` (§ 13.2), the only `_process` in game code | `Deferrer`, `ClockSource`, steps registered by App | `_process(delta)` (LOW) |
| `core/frame` | The deferred-call queue | `Deferrer.defer(answer)`; drained only by FrameLoop | `Log` | none |
| `core/clock` | Nothing (values are Game flow's) | `ClockView` (read-only getters), `ClockWriter` (held by Game flow only) | none | none |
| `core/data` | The loaded data, read-only after Boot | `DataCatalog.rows(file_id)`, `Schema`, `ValidationReport` | `FileAccess`, `JSON` | `JSON.new().parse`, `get_error_line`, `get_error_message` (LOW) |
| `core/text` | Loaded text tables | `Text.line(key, args)`, missing-key log | `DataCatalog`, `Log` | none (LOW) |
| `core/chance` | Stream states | `ChanceSource`, `ChanceStreams.stream(stream_name)` (cached), `reseed(master_seed)` | none | `RandomNumberGenerator` with explicit seed and state (LOW) |
| `core/log` | Log lines and a sink | `Log` instance: `info`, `warn`, `fault` | an injected `LogSink` | `print`, `push_error` (LOW) |
| `core/world_query` | Nothing (asks the engine and the registry) | `WorldQuery` (§ 13.3) | the `WorldViewport` (its world found once in the tree, § 6.6), `MoverRegistry` (to tell a part's RID), cell states | `PhysicsDirectSpaceState3D` rays and shape casts (HIGH; measured safe from `_process` with Jolt on the main thread, § 6.6) |
| `core/world_query` | Bodies' cylinders (party, creatures, shots); each part's id, body RID and transform | `MoverRegistry` | written by owners of movers (14, 12, 2, 9) in their steps | none for bodies (our cylinder arithmetic); parts' bodies are moved with `PhysicsServer3D.body_set_state` by their owner (MEASURED timing, § 6.6) |
| `core/nav_query` | none | `NavQuery.path(size_class, from, to, out)` | baked nav per size | `NavigationServer3D.query_path` (MEDIUM) |

### 4.2 Foundation

| Module | Owns | Exposes | Consumes | Engine APIs (risk) |
|---|---|---|---|---|
| 1 Input (`src/input/`, reader is a Node) | Bindings, contexts' live state, active device, capture | `actions(out)`, `move()`, `look()`, signals `context_changed`, `device_changed`, `focus_lost`, `controller_lost`, rebinding calls | `ClockView`, Game flow's announcements, option values from Settings | `Node._input`, `InputEventKey.physical_keycode`, `InputEventJoypad*`, printed key label (NOT SOURCEABLE), vibration (HIGH) |
| 6 Game flow (`src/flow/`) | Mode stack, phases, pause levels, slow requests, play time, loading task list, the three clocks' values | `ModeRequests` (`request`, `leave`, `slow`), `level_in_force()`, `ClockView`, signals `mode_changed`, `level_changed`, `top_changed`, `loading_progressed` | Frame time from FrameLoop (as `ClockSource`); "party down"; focus loss | none (pure) |
| 26 World state (`src/persistence/world_state/`) | ADR-0003's field store | ADR-0003's calls; filled in place on load (§ 6.8) | none | ADR-0003's allowed members only |
| 28 Settings (`src/settings/`) | `user://settings.json` | `option(option_name)`, `set_option`, `options_changed` | `DataCatalog` schemas | `FileAccess` (LOW) |
| 29 Interface foundation rules (`src/ui/kit/`) | Units, canvas, frames, the one focus, screen stack on display, notices, message line | `Kit` factory, `Focus`, `Screens.open/close/swap`, `Notices.post` | Input actions, Game flow, `Text`, option values | `Control`, `CanvasLayer`, `Window.content_scale_*` (HIGH: 4.6 focus, 4.7 defaults) |

### 4.3 Core

| Module | Owns | Exposes | Consumes | Engine APIs (risk) |
|---|---|---|---|---|
| 7 Heroes and party (`src/party/`) | Hero records, stat catalogue, modifiers, pools, Standing/Down, building step | `PartyStats` and `PartyPools` interfaces; rule-19 announcements; `end_frame` step | `Deferrer`, `DataCatalog`, `Log` | none |
| 2 Party movement (`src/gameplay/movement/`) | Party body position, facing, fall, push, safe ground, view | `move_bodies` step, `push(...)`, `place_at(arrival)`, rule-22 queries, `landed` | Input `move`/`look`, `walk_speed`, `WorldQuery`, `MoverRegistry` (writes the party's cylinder) | via `WorldQuery` only |
| 3 World structure (`src/world/`, Node for the place root) | Loaded place, cell states, parts' static bodies and their entries in the mover registry; calls the collect step before a place unloads (§ 6.8) | `load_place(place_name) -> LoadingTask`, `cell_loaded`, `cell_unloaded`, `area_left`, arrival points | ADR-0001 baked files, `WorldState` (held all the time, § 6.8), Save and load's collect | `ResourceLoader` threaded load (NOT SOURCEABLE), `PackedScene.instantiate` (LOW), `PhysicsServer3D` body creation and `body_set_state` (MEASURED, § 6.6) |
| 4 Period rendering (`src/render/`, Node) | Shaders, sun, light pool, light masks, global shader values | `present` step | Positions of bodies, lights from 31, view from 2, clocks | ADR-0002's list (HIGH) |
| 36 Sound (`src/audio/`, Node) | Definitions, voices, holds, room sound, the mix | `SoundRequests` (`play`, `stop`); `present` step; `levels()` for tests | `ClockView`, `ModeRequests` (its mode signals), listener from 2, `WorldQuery` for walls, `ChanceSource` | `AudioStreamPlayer`, `AudioServer` buses, `AudioEffectPanner`, `AudioEffectReverb`, `AudioEffectHardLimiter` (all MEASURED in 4.7.2 by the sound-voice spike; § 4.3 below) |
| 27 Save and load | Slots, the pending save, the collect order | `save(slot)`, `load(slot) -> LoadingTask` | `WorldState`, `SaveFile`, `ModeRequests`, every saving module's `SaveWriter` | ADR-0003 |

**The sound layer's voices** (the sound-voice spike's pick; the working assumption until
ADR-0012 decides; `prototypes/sound-voice-spike/`):
- A **pool of voice buses**, `max_voices` + `interface_voices` of them (32 + 6 at the Sound
  GDD's starting values; `max_voices` 16 to 64, `interface_voices` 2 to 8), read from data at
  Boot; a changed knob takes effect at the next start (TD-R5). Each has one `AudioEffectPanner`
  and one `AudioStreamPlayer`.
- **Loudness** goes on the player's `volume_db`, which the engine smooths over one mix block
  (MEASURED). The **lean** goes on the panner, set from formula 4 or the slot pan (MEASURED: the
  panner's law is linear, L = (1 - pan) x, R = (1 + pan) x).
- Each voice bus **sends** to one of two shared buses, Room (one `AudioEffectReverb`, dry 1) or
  Dry, chosen per voice by its group and switched with `set_bus_send` (MEASURED to apply at once).
  The send is after the voice's own loudness, so the room is fed at the sound's heard level
  (Sound rule 14). Interface voices go to Dry while the level is Stopped.
- **Master** carries `AudioEffectHardLimiter` at `output_ceiling` (MEASURED: four in-phase 0.5
  voices peaked at -1.00 dB).
- **The pool is made once by the composition root at Boot and never added to or removed from
  while the game is in play.** Bus indices shift when any bus is removed (MEASURED); Sound refers
  to buses by name. Every bus name carries a prefix the composition root gives (`AudioServer` is
  global to the process, and a duplicate name is silently renamed, LP probe); tests pass their
  own prefix. `teardown()` removes exactly its own buses by name, looked up fresh each time
  (LP-S10).
- **A voice's end is reckoned by Sound** from its stream length and pitch on its own clock. A
  voice past its reckoned end is free for the budget (Sound rule 18's steal), whatever `playing`
  or a late `finished` says (TD-R6).
- **Fallback**: `AudioStreamPlayer2D` placed by the game's own figures, whose lean the engine
  smooths, if a listening test finds the panner's stepped lean audible (§ 19).
- Cost: 32 voices about 2.5% of one core in the mixer and under 0.1 ms of GDScript a frame for
  `play()` and all updates (MEASURED on the cloud container's CPU, relative only).
- Nothing in the sound layer has been heard by ear: every figure above is a headless or
  movie-mode measurement.

### 4.4 Feature (designed)

| Module | Owns | Exposes | Consumes | Engine APIs |
|---|---|---|---|---|
| 8 Hero actions | Four hands, remembered press, who is up | `act_hands` step; rule-28 announcements; rule-30 state | Input actions, `PartyStats`, `StrikeSink`, Conditions marks, Movement feet, `Deferrer` | none |
| 9 Hits | Shots in flight, the account of a blow (last 32) | `StrikeSink.strike(blow) -> void`; `step_shots`, `charge_landings` steps; rule-26 announcements | `PartyPools`, roster harm, `ConditionLayer`, `WorldQuery`, `MoverRegistry` (bodies), `ChanceSource` `hits`, `Deferrer` | via `WorldQuery` |
| 10 Conditions | Conditions per bearer, marks | `ConditionLayer.lay(request, out)`; `step_conditions` step; `cure`; `list`; rule-21 announcements | `PartyStats` (modifiers), `StrikeSink` (ticks), `Deferrer` | none |
| 12 Creature behaviour | Minds, hands, notice meters, turn book, paths | `step_creatures` step (timing, then thinks), `move_creatures` (part of `move_bodies`); rule-39 announcements | Roster, `PartyStats` bearers, `StrikeSink`, Conditions marks, `WorldQuery`, `NavQuery`, `MoverRegistry`, `Deferrer` | via queries |
| 13 Roster | Creatures, kinds, hurt states, standing | `make(kind_id, placement)`, `harm(...)`, `read(creature)`, roster order; rule-23 announcements | `PartyStats` creature bearers, `DataCatalog`, `Deferrer` | none |

### 4.5 Presentation (designed)

| Module | Owns | Exposes | Consumes | Engine APIs |
|---|---|---|---|---|
| 30 HUD (a `Control` tree under `InterfaceLayer`, root `Hud extends Control`) | Drawn pieces only (no figure of its own, rule 2) | `present` step; `describe(out)` for tests (rule 40) | Announcements of 6, 7, 8, 9, 10, 13 (recorded, never answered); read-only queries on the same owners; Kit; `Text` | `Control` via the kit |
| 31 Combat presentation (Node) | Effect pieces (at most 96), fx lights' strengths (at most `fx_lights_max`), slowed-moment requests | `present` step | Announcements of 7, 8, 9, 10, 12, 13; `SoundRequests`; `ModeRequests.slow`; render bridge | `MultiMeshInstance3D` or pooled `MeshInstance3D` (LOW), `OmniLight3D` via the bridge |

The HUD and Combat presentation **read and never write**: they hold play owners only through
read-only query interfaces, record announcements into their own state when emitted, and draw
in F6.

---

## 5. Data Flow

### 5.1 Boot to the first frame of play (initialisation order)

`App._ready()` runs the stages in `src/app/boot_stages.gd`, each a short function (the 40-line
rule). Every service Node is created in code by App, never placed in `app.tscn` (TD A2), so
`setup()` always runs before `add_child` and `_ready`. Each stage takes and fills one `Services`
record (a plain `RefCounted` of typed fields, one per service); a stage builds a service only if
its field is still empty. A test passes a pre-filled record (a fake `WorldQuery`, `NavQuery` or
`ClockSource`) and runs the real rest (LP-S16).

```
Stage 1  LogSink, Log, ChanceStreams (play streams unseeded; presentation streams seeded at
           creation, § 9), ClockWriter/ClockView, Deferrer
             Physics behaviour check in a scratch space, floor and 0.3 m step (§ 6.6); a
           difference stops Boot by rule 17; every RID of the check freed
Stage 2  DataCatalog.load_all("res://assets/data/") -> ValidationReport
Stage 3  Text.load(lang)                                 (assets/text/<lang>/)
Stage 4  Settings.load()                                 (user://settings.json)
Stage 5  Game flow (mode table from data, holds ClockWriter)
Stage 6  Input (bindings from data, option values from Settings)
Stage 7  WorldState (ADR-0003); SaveFile(dir, fileops)
Stage 8  Heroes and party (stat catalogue opens)
Stage 9  Roster, Conditions, Hits, Hero actions, Creature behaviour, Movement
           each registers its stats (catalogue closes after stage 9, H&P rule 12)
           each registers its saved fields with WorldState
           bind_condition_layer / bind_strike_sink (once, § 3.3)
Stage 10 WorldLayer and WorldViewport added to the tree first (so a 3D world exists, § 6.6);
           then MoverRegistry, PhysicsWorldQuery(world_viewport), NavQuery; the voice bus
           pool (max_voices + interface_voices, with the root's name prefix, § 4.3);
           World structure, RenderBridge, Sound, Kit, HUD, Combat presentation
           (Nodes: new(), setup(...), add_child)
Stage 11 connect_listeners(): one function per listening module (§ 7.2)
Stage 12 FrameLoop.setup(...); App registers every step in § 6.5's order; add_child(FrameLoop)
Stage 13 Game flow gets Boot as its pending entry; Boot's task reports validation; a refused
           required file stops play by Game flow rule 17
Frame 1  F0 applies the pending Boot entry (the stack is empty until then, so the level in
           force is Stopped and every clock step is 0 for that frame's F1); Boot is on the
           stack from frame 1's F2 on (TD-C4 iii)
Stage 14 Combat room: Loading (tasks: new game seed -> ChanceStreams.reseed -> build party ->
           load place -> make creatures) -> Exploring
```

Drawing from an unseeded chance stream is an error (D1): nothing draws before stage 14.

### 5.2 Frame update path

See § 6.5 for the order; this is the data path in one picture:

```
OS events -> InputReader (Node._input appends to a buffer; nothing else)
FrameLoop._process(delta)
  F0  Game flow: apply the pending mode change -> announcements   [drain]
      loading tasks poll (ResourceLoader status)
  F1  ClockSource.advance(delta) -> ClockView
  F2  Input: actions stamped with interface_time -> UI screens (interface work)
                                                  -> Hero actions queue      [drain]
  F3  WORLD: W1 Hero actions -> StrikeSink.strike -> PartyPools / Roster / ConditionLayer [drain]
             W2 Creatures (timing, then thinks) -> StrikeSink.strike                   [drain]
             W3 Conditions (ticks -> StrikeSink.strike)                                [drain]
             W4 bodies move [drain] -> shots step and resolve [drain] -> landings [drain]
  F4  stage work                                                              [drain]
  F5  Heroes and party end_frame -> "party down"? -> Game flow requests Defeat [drain]
  F6  PRESENT: HUD, Combat presentation, Sound, RenderBridge (no drain; queue must be empty)
  F7  between frames: a due save is collected and written
Godot draws the frame
```

### 5.3 Save and load path

```
SAVE   frame N    UI (35) -> SaveAndLoad.save(slot): records the pending save;
                  asks Game flow for the Saving overlay (Stopped)
       frame N+1  F0 applies Saving; F6 presents the overlay; Godot draws it
       frame N+2  F0..F6 run with the world stopped (nothing in play changes)
                  F7: SaveAndLoad.collect(): each SaveWriter writes its continuous values
                      to WorldState, in this fixed order: Movement, Hero actions,
                      Conditions, Creature behaviour, Roster, Heroes and party
                  F7: SaveFile.write(slot, world_state) (ADR-0003: main thread, one pass)
                  SaveAndLoad asks Game flow to leave Saving (applied at F0 of N+3)
LOAD   SaveAndLoad.load(slot) -> Game flow Loading, task list:
         0 if a place is loaded: World structure unloads it as in PLACE CHANGE below
           (collect, area_left, cells out); the values it collects are then replaced by step 1
         1 SaveFile.read(slot, manifests, world_state): fills the existing store in place
           (ADR-0003 Decision 12), signal loaded(report)
         2 ChanceStreams.reseed(world_state master seed)
         3 H&P building step (rule 20); Conditions rebuild (rule 25), no announcements
         4 World structure.load_place(saved place) -> cells -> cell_loaded
         5 Roster and creatures made from placements and WorldState fields
         6 Movement.place_at(saved position), after the arrival cell is queryable (§ 6.6)
       -> Exploring
PLACE CHANGE (in play, or the last cell of a place unloading; TD-S1)
         1 SaveAndLoad.collect(): every SaveWriter writes its continuous values, as at a save
         2 World structure announces area_left (Hits rule 29, Conditions rule 27)
         3 its cells are marked not ready and their bodies freed in one call (§ 6.6);
           lost-on-unload state cleared (ADR-0003 Decision 3)
         4 the next place loads as in LOAD steps 4 to 6
```

### 5.4 Event and signal communication: see § 7.

---

## 6. The Spine

### 6.1 No autoloads

**Decision: the game has no autoloads.** The main scene `src/app/app.tscn` holds only `App`,
the composition root. It builds every service once and hands each one, by constructor or by
`setup()`, to whatever needs it.

Why:
- The coding standards ask for dependency injection over singletons and for every public
  method to be unit-testable. A global cannot be swapped per test.
- The reference notes that `--check-only -s` fails on autoload identifiers; the project's parse
  check would stop working on every file that named one.
- ADR-0003 already requires `WorldState` to be an injected instance, never a global.
- One frame order (§ 6.5) needs one owner of "what runs when". Autoloads each get their own
  `_process` and run in tree order, which is the thing to avoid.

Costs, and what pays them:
- The composition root is long. It is split into Boot stages (§ 5.1), and a wiring test
  (`tests/integration/app/app_wiring_test.gd`) builds the whole root under `scene_root` and
  checks every service is set and every listener is connected in the stated order (§ 11).
- No scene other than `app.tscn` runs alone with services. Harness scenes give the HUD, the kit
  and the combat room their own small roots with fakes: `tests/harness/hud_harness.tscn`,
  `kit_harness.tscn`, `combat_room_harness.tscn` (TD A2).

### 6.2 How a system gets its dependencies

| Kind of class | How it receives dependencies |
|---|---|
| `RefCounted` system or service | `_init(...)` with typed parameters; stored in `var`s set once |
| `Node` (reader, views, HUD, sound, place root) | Created in code; `setup(...)` called by its creator **before** `add_child`; `setup` only stores references (children made with `@onready` exist only after `add_child`); `_ready` asserts `setup` ran |
| Pure arithmetic (formulas) | `static func` on a `*_formulas.gd` class; data passed in as arguments |
| Two modules that call each other | Narrow `@abstract` interfaces handed over once at Boot (§ 3.3): Hits and Conditions by `bind_*`; World structure gets Save and load as a `CollectStep` in its `setup` |

Rules:
- No `get_node("/root/...")`, no `get_tree().get_first_node_in_group(...)` to find a service,
  no `Engine.get_singleton` for game services, no static mutable state.
- **`Log` is injected like every other service** (D9). There is no static `Log.` call anywhere,
  which also keeps ADR-0003 Decision 9's CI check on `src/persistence/` passing. A module that
  is given no log gets a `NullLog`.
- A dependency that is not always present (a soft dependency in a GDD) is passed as `null` and
  checked once in `_init`/`setup`; the module states what it does without it.
- **What tests fake is injected by a narrow `@abstract` base, not the concrete system** (D7).
  The list is in § 11.2. Everything else is injected as the real owner, built in tests with
  injected data (§ 8.3).
- Every module with listeners or a stored `Callable` has `teardown()`, which disconnects what
  it connected and clears its queues, so `RefCounted` cycles are broken. App calls them in
  reverse Boot order on quit; tests call them in `after_each` (LP 12). The voice bus pool's
  `teardown()` removes its buses by their name prefix, never by index (indices shift when a bus
  is removed; § 4.3), so a test that builds a pool leaves `AudioServer.bus_count` as it found it.
- **A signal lives on the narrowest base its listeners are typed on** (LP-S1). A module that is
  handed a narrow base (`ModeRequests`, `PartyStats`, `StrikeSink`, `ConditionsView`) connects
  only to signals declared on that base, so a fake of the base can emit them. The owner inherits
  them from the base; a signal no narrow reader needs stays on the owner only. § 13.3 lists
  which base declares which signals.

### 6.3 The scene tree, from title to a place to a fight

```
root (Window)   stretch mode set explicitly in project.godot (4.7 defaults changed);
 |              the world and interface are fitted separately (Interface rule 1)
 +- App (Node, app.gd)                          composition root; the only child of app.tscn
     +- FrameLoop (Node)                         the only _process in game code
     +- InputReader (Node)                       _input / _unhandled_input -> buffer only
     +- WorldLayer (SubViewportContainer, stretch on)
     |   +- WorldViewport (SubViewport, 540 lines, MSAA 4x, linear upscale: ADR-0002)
     |       +- PlaceRoot (Node3D, owned by 3)   empty at Title; one place at a time
     |           +- Sun (DirectionalLight3D, from the manifest)
     |           +- Cells (Node3D): cell_<x>_<z> = cell.scn + StaticBody3D(collision.res)
     |           |                  + NavigationRegion3D per size class
     |           +- Parts (Node3D): parts/<id>.scn pictures; each part's collision is a
     |           |                  static body of its own made through PhysicsServer3D in the
     |           |                  place's space (no node), moved by body_set_state (§ 6.6)
     |           +- Figures (Node3D): creature figures (31 draws, 13 owns the creature)
     |           +- PartyView (Node3D): Camera3D, party OmniLight3D
     |           +- Effects (Node3D): effect pieces, fx OmniLight3D pool (at most 7)
     +- InterfaceLayer (CanvasLayer, layer 10, native resolution)
     |   +- UiRoot (Control): Hud, Screens, Notices, MessageLine, Pointer
     +- AudioRoot (Node): the voice pool, max_voices + interface_voices voice buses made at
                          Boot from data (38 at the Sound GDD's defaults; § 4.3; ADR-0012)
```

All children of App are created in code by App (§ 5.1, stage 10 and 12).

- **Title** (system 35, provisional): App boots, Game flow enters Boot then Title; PlaceRoot is
  empty; only InterfaceLayer and AudioRoot are busy. In the combat room there is no Title:
  Boot hands straight to Loading (Game flow rule 11).
- **A place**: Loading's tasks ask 3 to load a place. PlaceRoot's children are built from
  `assets/baked/<place>/` (ADR-0001); cells near the party are instanced; each cell becomes
  queryable before anything may query it (§ 6.6); materials are warmed up behind the loading
  screen (ADR-0002). Exploring follows.
- **A fight** is not a mode (Game flow rule 13) and changes nothing in the tree. Creatures exist
  from placement; their figures are already under Figures; hunting is a state of their minds.

Places are swapped by 3 replacing PlaceRoot's children, never by `change_scene_to_*`, so App
and every service survive.

### 6.4 Modes and clocks: who owns and hands them out

Game flow owns the mode stack, phases, pause levels, slow requests and the values of the three
clocks. Nobody else writes them. Game flow holds the only `ClockWriter`; every other module
holds the same `ClockView`, whose values are read-only getters over fields only the writer
sets (TD A4, LP 1). FrameLoop holds Game flow only as a `ClockSource` (one method,
`advance(frame_time)`).

| Clock | Runs when | Step each frame | Read by |
|---|---|---|---|
| world | level in force is Running | `world_step = min(frame_time, max_world_step) x world_speed x world_running` | 2, 8, 9, 10, 12, 13, 31 (world effects), 36 (world sounds) |
| stage | Running or Staged | `stage_step = min(frame_time, max_world_step) x stage_running` | Defeat watching, 39 staged entrances, 36 (stage sounds) |
| interface | always | `frame_time` (real) | 1, 29, 30, 31 (screen effects), 36 (interface sounds), slow-request timing |

- `frame_time` is the `delta` given to `FrameLoop._process`. That is the **only** read of
  machine time in game code. `Engine.time_scale` stays 1.
- Mode change: a request is answered in the frame it is made; the change is applied at the
  start of the next frame, one change per frame (Game flow rules 8 and 9). Announcement order
  is rule 20's.
- Engine-driven time is held to our clocks by § 6.9.

### 6.5 One frame order

This is the order every GDD citation must fit. Numbers in brackets are GDD rules
(system/rule). `[drain]` marks the drain points of the deferrer (§ 7.3).

```
FRAME N   FrameLoop._process(delta)
F0  Game flow: apply the pending mode change, if any (6/8, 6/9)
      -> announce: what changed; level if changed; top mode+phase+context+reason (6/20)
      -> listeners record; answers are deferred (Input context 1/17, Sound holds 36/6,
         HUD shows/hides 30/7)
    Then, in order (steps run in the order added, § 13.2):
      1. Game flow applies the pending entry above (on frame 1, Boot's)
      2. World structure's loading step: a place change that is due runs first, as the
         first slice of its Loading task (collect, area_left, free; § 5.3); then every
         other Loading task does one bounded slice and reports progress (6/18)  [drain]
F1  ClockSource.advance(delta): clocks from delta (6/5, 6/6, 6/7);
      slow requests expire on the interface clock
F2  Input: drain the event buffer in arrival order; stamp each press and release with
      interface_time (1/16); deliver every press and release, even both in one frame
      -> interface-context actions to the focused screen or kit piece (29/16); menus act here
      -> play actions queued for Hero actions, in delivery order
      (mode requests made here take effect at F0 of N+1)                         [drain]
F3  WORLD PHASE: runs every frame; with world_step 0 nothing advances (8/26, 6/14)
  W1 Hero actions: clocks; releases due, in slot order; holds end; recoveries end;
       then the queued presses in Input's delivery order (8/29). Play presses delivered
       while the level in force is not Running are dropped, not carried forward (6/14)
       -> StrikeSink.strike resolves at once, in issue order (9/27)              [drain]
  W2 Creatures, in roster order: tells ending this frame release even if broken or killed
       earlier in the frame (12/3, 12/30-31); recoveries; then thinks due this frame (12/2-3)
       -> StrikeSink.strike                                                      [drain]
  W3 Conditions: heroes in slot order, then creatures in roster order; each bearer's
       conditions in the order laid; laid this frame does not count down (10/24)
       -> ticks give StrikeSink.strike (10/12)                                   [drain]
  W4 Movement: bodies move (party, pushes, lunges, creature walking, falls) (2/24, 12/36-37)
       and write their cylinders to the MoverRegistry                            [drain]
       -> Hits step_shots: shots step and resolve (9/8, 9/27)                    [drain]
       -> Hits charge_landings: fall and return harm (9/23, 2/11)                [drain]
F4  STAGE PHASE (stage_step): Defeat Watching count (6/11b), staged performers (39) [drain]
F5  Heroes and party end_frame: count who is Standing; "party down" once (7/10)
      always, even with the world stopped, after every call of the frame
      -> Game flow (listener) defers request(Defeat) (6/11b), drained here, applied at
         F0 of N+1                                                               [drain]
F6  PRESENT (no state changes in play systems; defer() here is an error):
      HUD present (30/3: after every announcement of the frame)
      Combat presentation present (31/3); may call ModeRequests.slow (31/48), effective N+1
      Sound present (positions, holds, voice budget, room sound; lean and send set once for
        every live voice; voice ends polled, never the frame of `finished`)
      RenderBridge present (camera, mover_feet, light strengths and masks, global times)
F7  BETWEEN FRAMES: only when a save is due (§ 5.3): collect, then write
Godot then renders the frame.
```

Rules that make the order hold:
- **Announcements are synchronous** inside a step. Listeners record at once; any change a
  listener makes to play state in answer is deferred and runs at the next drain point, so
  H&P rule 19 and Conditions rule 21 hold (§ 7.3).
- **A module never relies on its own answer having run.** Within a step it reads owners'
  current state: Hits asks `PartyStats` whether a receiver is Down when it resolves; Hero
  actions asks whether its hero is Down before a release.
- **Strikes in one frame are tested against that frame's bodies** (9/27): W1 to W3 run before
  W4 moves anything. A receiver Down earlier in the frame is touched for 0; a striker Down
  earlier still strikes.
- **The end-of-frame count** at F5 is after every gameplay and interface call of the frame and
  after the drain of F4, so a heal and a killing blow in one frame give the same result in
  either order (7/10).
- **HUD rule 3**: F6 is after every announcement, so a change shows in the frame it is
  announced.
- **Loading work is sliced** (TD-C4, proposal for ADR-0004 to decide): a `LoadingTask` does one
  bounded slice of its work per frame in F0 (instance some cells, poll a threaded load, warm a
  set of materials) and reports its progress after each slice, so the loading screen is drawn
  every frame and the interface clock keeps running. A task never blocks F0 for a whole place.
- **Order inside F0** (LP-V5, a proposal for ADR-0004): the mode change is applied and
  announced first, then World structure's one loading step: a due place change first, then each
  task's slice in the order the tasks were made. So the unload's collect sees the level the
  mode change of this frame set (Loading in force, the world stopped, so collected values cannot
  move before the write). The answers deferred by the mode change run at F0's one drain, after
  the loading step. A place change requested in this F0 waits for the next frame's F0.
- **Frame 1** (TD-C4): F0 of the first frame applies Boot's pending entry (§ 5.1); before it the
  stack is empty and nothing in play runs.
- **The world-query spike, a precondition of ADR-0004** (TD B1), is met: with Jolt on the main
  thread, queries from `_process` are safe and see static geometry at once, so the loop stays on
  `_process` (§ 6.6).

Open point for ADR-0004 (§ 19 row 16): Creature behaviour rule 3 says a release happens in the
frame its tell ends and that thinks are separate; it does not say whether thinks come before
or after timing inside a frame. This document reads "timing, then thinks". If the GDD's owner
reads it otherwise, only W2's inner order moves.

### 6.6 Bodies, movers and the world

**Decision: no engine physics body moves by simulation in play.** The engine's space holds only
static bodies: the collision of loaded cells and of parts (lifts, gates, doors). The game's own
`MoverRegistry` (`src/core/world_query/`) holds the bodies that are not in the engine's space and
the parts' ids and transforms (D2, TD B5, TD-S2):

| Entry | Shape | Where its collision lives | Written by | Read by |
|---|---|---|---|---|
| The party | cylinder, flat at both ends (Hits rule 2's table; Movement rule 1, by ruling R96) | `MoverRegistry` only, tested by the game's own cylinder arithmetic | Movement, in W4 | Hits, Creature behaviour (sight to the party, nearness) |
| Each creature | cylinder (Creature behaviour rule 1) | `MoverRegistry` only | Creature behaviour, in W4 | Hits, other creatures (room, barring) |
| Shots in flight | point or small sphere swept per step | `MoverRegistry` only | Hits, in W4 | Hits |
| Parts that move (lifts, gates, doors) | ADR-0001 Decision 8's own baked collision of the part, at full baked shape | **the engine**: a static body of its own in the place's space, made through the physics server, moved only with `body_set_state` in its owner's step; never kinematic, never a node moved by its transform. The registry keeps the part's id, its body's RID and its transform | 14 Shortcuts and mechanisms (provisional), in its step | `WorldQuery` (every call), Movement (riding, from `GroundHit.part_id`) |

Parts keep ADR-0001's guarantee that "the picture, the collision and the navigation cannot
disagree": the collision is the part's own baked geometry, not a box. If a simpler shape is ever
wanted for cost, the bake must check it against the part's triangles, and ADR-0001 must say so
(an ask, § 14.1).

`WorldQuery` answers every call (`ray`, `sweep`, `ground_at`) against **static cells plus
parts**, through the same engine queries; it tells a cell's hit from a part's by the collider's
RID, looked up in the registry. Bodies (cylinders) are tested by Hits and Creature behaviour
against the registry directly, because Hits rule 11 says bodies never block sight. So a closed
door blocks sight rays, sound wall rays, shots and the party's sweep; a lift is ground the party
can ride (`ground_at` returns the part's id).

**Engine settings are part of the architecture.** `project.godot` names Jolt explicitly
(`physics/3d/physics_engine = "Jolt Physics"`; unset, it reads `DEFAULT`, LP probe), not left to
the default, keeps physics on the main thread (`physics/3d/run_on_separate_thread` off), and turns
on `physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal`. The measured behaviour
below holds only on the main thread; edge-removal normals hold only under Jolt (the spike's
GodotPhysics3D run gave the same timing for shape-first adds, server static moves and every
removal). Because a settings check cannot see which engine is really running (a custom template or
`override.cfg` can differ, and `PhysicsServer3D.get_class()` does not name the engine), **in every
build Boot runs a behaviour check** in a scratch space that is never activated (shown to answer
queries by the spike, Q9), with the geometry of the spike's Q7 (LP-V4): it adds a server static
floor and a 0.3 m step block standing on it, shape first, and rays the floor in the same call
(expects a hit); places the party cylinder 1 cm above the floor, casts it along +x into the
step's side, and reads the contact with `get_rest_info` at the safe transform with margin 0.02,
expecting the normal (-1, 0, 0) (without edge removal that read gave the floor's normal, (0, 1,
0), so the check fails when edge removal is missing); then frees the floor and rays again
expecting a miss. Every body, shape and the scratch space itself are freed with `free_rid`
before stage 10, so no RID outlives the check. On any difference Boot stops by Game flow rule 17, naming the check. The
read of the two settings stays as a debug message.

Measured by the world-query spike (Godot 4.7.2, Jolt, main thread, queries from `_process`;
`prototypes/world-query-spike/README.md`):

| Change made in `_process` | Seen by a ray or shape query |
|---|---|
| Static body (box or trimesh) added, by node or server, shape first | in the same call, at every frame rate tried |
| Server static body moved with `body_set_state(TRANSFORM)` | in the same call |
| `StaticBody3D` node moved by its transform | at the next callback, or in the same call after `force_update_transform()` |
| Kinematic body (`AnimatableBody3D`, server kinematic) moved | only after one physics step; cannot be forced |
| Body removed by `free()`, `remove_child()`, `free_rid`, shape disabled, layer change | in the same call |
| Body removed by `queue_free()` | from the next callback |

A body was never seen at both places, nor at neither. Queries from `_process` on the main thread
never failed (300 of 300); on a separate physics thread they fail or race. The one-tick lag that
ADR-0001 recorded belongs to GodotPhysics3D or a separate physics thread, not to this setup.

**When a space exists.** `SubViewport.world_3d` is `null` for a viewport with no world of its own;
`find_world_3d()` returns the world once the viewport is in the tree (LP probe). So Boot stage 10
adds `WorldLayer` and its `WorldViewport` to the tree first, then builds `PhysicsWorldQuery`,
which takes the viewport and reads `find_world_3d()` on its first query (LP-S6).

**What follows for cells and parts:**
- **Adding a cell.** The loader adds the cell's collision (shape before the body enters the
  space) in its F0 task; it is queryable in the same call (MEASURED). A probe ray per cell stays,
  as a guard, no longer as a wait: the cell is marked `QUERYABLE` and `cell_loaded` is announced
  when its probe against a point the bake records for that cell hits **and the hit's collider RID
  is the cell's own body** (a neighbour's geometry does not count), which is measured to be the
  same call. If the probe misses, the load fails loudly, naming the cell: in a shipped build that
  is Loading's failure path (Game flow rule 18), which fails again on retry; acceptable only for a
  broken build. It costs one ray (about 1.5 µs). Its purpose is to catch an engine upgrade that
  changes the behaviour.
- **A cell that is not `QUERYABLE` is closed.** `ray`, `sweep` and `ground_at` walk the cell grid
  along the segment (for a sweep, the swept volume's box), cut it at the first cell that is not
  `QUERYABLE`, run the engine query on the shorter segment, and return kind `NOT_LOADED` at the
  border if nothing nearer hit (LP-S13). `ground_at` answering `NOT_LOADED` is a wall to Movement
  and creatures, never a fall.
- **Removing a cell.** Engine rays hit every body in the space, so a cell's bodies are never left
  in the space while it is marked not ready (TD-R3). In one call, with no query between: the cell
  is marked not ready in the game's own tables, its bodies are put on a layer outside every query
  mask, then `remove_child()` and `free()` (all measured as seen in the same call). Never
  `queue_free()` alone.
- **Parts.** Made by the loader through the physics server as static bodies of their own, shape
  first, and moved only with `body_set_state` in their owner's step. What is MEASURED is the
  timing: a server static body moved with `body_set_state` is seen in the same call and never at
  two places (Q2, Q4, Q9). What ADR-0010 still confirms is the use for a part the party stands on
  (riding) and a part that pushes the party.
- At Loading to Exploring, `Movement.place_at` runs only after the arrival cell is `QUERYABLE`.
- **Party sweeps.** An engine shape cast gives a safe fraction only; a slide also needs the
  contact normal, a second query (`get_rest_info` at the safe transform, margin about 0.02).
  `get_rest_info` gives **one contact only** (one wall in an inner corner; the floor when it is
  within the margin), so the slide iterates: it re-sweeps along the slid motion a fixed small
  number of times (3 proposed) (TD-R8, LP-S14). `cast_motion` does not report a start inside a
  wall; `intersect_shape` checks that once per move, not per slide step. Baked trimeshes are
  single-sided (Q7: a cast or a ray from behind a wall passes through), so the bake sets
  `backface_collision` on or builds closed meshes (an ask of ADR-0001, § 14.1). The party's body
  is the cylinder (Movement rule 1 and Hits rule 2, by ruling R96). Input to ADR-0010, MEASURED
  on generated geometry: the cylinder (r 0.4, h 1.8) gave correct fractions at floor, wall, step,
  step edges, inner corner and a 100 m motion, and no false stop in 3,000 slide steps across cell
  seams; the capsule snagged at zero clearance; normals are right only with query edge removal on;
  keep a 1 mm skin above the floor. How the engine sweeps the cylinder, the skin, edge removal and
  the slide's iteration count stay ADR-0010's.
- **Ground.** `ground_at` is one downward ray of length `max_drop` plus, for a step, one step-up
  ray: not a ray every `probe_step` (LP-S14). Creature behaviour rule 37's `ground_probe_step` is
  the spacing of probe points along a creature's move, each one such query; the count is in § 17
  and § 19.
- **Tests** query right after adding a body; the runner starts tests only after the first frame,
  so even bodies added in a SceneTree script's `_init` or `_initialize` are queryable by then
  (§ 11).

Fallbacks, kept in case an engine upgrade breaks the measured behaviour (the Boot behaviour check
and the cell probe would catch it):
1. **Our own queries over the baked collision triangles** of loaded cells and parts, with a grid
   per cell. Keeps Movement rule 24; costs GDScript time, including a cylinder sweep against
   triangles that no measurement has sized.
2. Run FrameLoop from `_physics_process` with `physics_ticks_per_second` matched to the display
   rate. Breaks Movement rule 24's "no separate fixed step" and needs the owner's word.

### 6.7 Navigation

One navigation mesh per **body-size class** per cell, baked by ADR-0001's tool, one
`NavigationServer3D` map per size class. Creatures ask `NavQuery.path(size_class, from, to,
out)` at most once per think (Creature behaviour rule 23). Ground under a creature is found
through `WorldQuery.ground_at` (§ 6.6), not by the nav mesh. ADR-0001 bakes one `nav.res` per
cell today; it needs one per size class, and its own risk at cell borders (ADR-0001 Risks)
carries over to each class (an ask, § 14.1). Doors that close are not in the nav mesh: a
creature's path step that meets a closed part is a blocked step, handled by Creature behaviour
rule 25's barring.

Navigation readiness was not measured (TD-R7): whether a `NavigationRegion3D` added in a call
answers `query_path` in that call, before a navigation map sync, is in neither spike nor the
reference (§ 19 row 26). Until it is measured, **creatures treat a cell whose navigation has not
answered as closed**: a path through it is not taken.

### 6.8 Injected objects are refilled in place, never replaced

**One principle (D1): an object handed out at Boot lives until quit. When its contents must
change (new game, load, Try again), its state is refilled in place; no holder ever receives a
new instance.** Every holder keeps its reference from Boot.

| Object | Refilled by | When |
|---|---|---|
| `ChanceStreams` and every `ChanceSource` it handed out | `reseed(master_seed)`: every named stream's seed and state reset in place | new game; after a load fills `WorldState`; Game flow's "Try again" |
| `WorldState` | `SaveFile.read(slot, manifests, store)` fills the store it is given (ADR-0003 Decision 12: met); new game clears it in place | load; new game |
| Heroes and party, Conditions, Roster | their building steps (H&P rule 20, Conditions rule 25) | new game; load; Try again |
| `MoverRegistry`, cell states | World structure, when a place loads or unloads | place change |
| The voice bus pool (§ 4.3) | never refilled; made once at Boot, removed only by `teardown()` | quit; end of a test |

**How play state reaches the store** (D1, TD B4, TD-S1):

| Who | Writes to `WorldState` | When |
|---|---|---|
| World structure (cell loader) | cell loaded/unloaded, a record's place | **holds the store all the time**: it must know what changed in a cell |
| Roster and creature population (47) | a creature's death, discrete facts | write-through, at the moment of the fact, inside its step |
| Shortcuts and mechanisms (14), loot (23), people (38) (provisional) | a door opened, a chest emptied | write-through |
| Movement, Hero actions, Conditions, Creature behaviour, Roster (hurt states), Heroes and party (rule-2 record) | continuous values | **at a save, and before a place unloads**: each implements `SaveWriter.write_to(store)`, called by Save and load's collect step |

The collect step runs in the fixed order: Movement, Hero actions, Conditions, Creature
behaviour, Roster, Heroes and party. It runs at two points:
- **At a save**: at F7 of the frame after the Saving overlay was first presented (§ 5.3), after
  `present`, never inside a phase. The world is stopped by the Saving mode, so the values do not
  move between collect and write.
- **Before a place unloads** (TD-S1): World structure calls `CollectStep.collect()` (Save and
  load's collect, handed over at Boot, § 3.3) before it
  announces `area_left` and unloads a place (a Loading change of place, or the last cell of a
  place unloading, ADR-0003 Decision 3). The collect writes every saving module's values, as at a
  save, so kept and reset-on-rest fields of things in that place (hurt states, creature
  positions if kept, the party's position) are not lost. It runs inside World structure's F0 task,
  before any of the place's objects go. Write-through costs one type-checked `set_field`
per discrete fact, which is rare; positions are never written every frame.

### 6.9 Engine processing next to one `_process`

Nothing reaches a play system from outside the phase order. Each engine-side source is either
read in a phase or queued by its receiver (D4, LP 9, TD A7):

| Engine source | Rule |
|---|---|
| Input events | `InputReader._input` appends to a buffer; F2 reads it |
| Controls (`_gui_input`, focus, `Button.pressed`) | Kit Controls are display-only: `focus_mode = FOCUS_NONE`, `mouse_filter = MOUSE_FILTER_IGNORE`, no `pressed` connected, `auto_translate_mode` off; every act comes through Input in F2 |
| `AudioStreamPlayer.finished` | Never connected. Sound reckons a voice's end on its own clock from the stream's length and the voice's pitch (TD-R6), and frees the voice in its `present` (F6) when that time is reached. `finished` was measured 1 to 2 frames late, so no rule may depend on it (Sound rule 22) |
| `AnimationPlayer`, `AnimationTree` | Callback mode `ANIMATION_CALLBACK_MODE_PROCESS_MANUAL`; `advance(step)` from the owning step with the right clock |
| `Tween` | Only for interface things, made by the kit's one helper, which calls `pause()` straight after `create_tween()` (an unpaused tween runs on the engine's own time from the next frame, LP-S9), then stepped by `custom_step(interface_step)` in F6; never for world or stage things |
| `NOTIFICATION_WM_CLOSE_REQUEST` | `get_tree().auto_accept_quit` is false; App records the request in a flag (TD-C4). Game flow reads it at F0 and handles it as its quit request (Game flow's quit rules); nothing quits from the notification |
| Window focus lost or regained (`NOTIFICATION_APPLICATION_FOCUS_OUT` / `_IN`) | InputReader records it in its buffer as an event (TD-C4). F2 delivers it: Input releases every held action, and Game flow reads it at F0 of the next frame for its pause-on-focus-loss rule, if its GDD keeps one |
| `Timer`, `SceneTree.create_timer` | Not used in game code |
| `GPUParticles3D`, `CPUParticles3D` | Not used for world effects (Combat presentation's pieces are ours); if ever used, `speed_scale` follows the clock each frame and an ADR says so |
| `VideoStreamPlayer` | Not used in play; if used in menus, on the interface clock only |
| `ResourceLoader` threaded loads | Status polled by a `LoadingTask` at F0, never awaited |
| Shader `TIME` | Not used in any shader. Shaders read global uniforms `world_time`, `stage_time`, `interface_time` set by the render bridge, each wrapped modulo a period per use (a 32-bit float loses precision after hours) |

A CI grep enforces the bans: `func _process` and `func _physics_process` outside
`src/core/frame/`; `_input` outside `src/input/input_reader.gd`; `Time.get_ticks`,
`OS.get_ticks`, `create_timer`, `Timer.new`, `GPUParticles3D`, `CPUParticles3D` in `src/`;
`\bTIME\b` in `*.gdshader` and `*.gdshaderinc` (a word match, so `world_time` passes);
`create_tween` outside the kit's tween helper; `.drain(`, `.enter_phase(` outside
`src/core/frame/`.

---

## 7. How Systems Talk

### 7.1 The rule

| What | How | Example |
|---|---|---|
| A **command** (change state) | A direct call on an injected object, owner's method, from inside a step | `pools.change_health(slot, -6, &"blow")` |
| A **query** | A direct call returning a value or filling a caller's record | `stats.stat_value(bearer, &"haste")` |
| An **announcement** (something happened) | A typed, past-tense signal on the owning object | `health_changed(slot, old, new, applied, reason)` |
| An **answer** to an announcement that changes play state | `deferrer.defer(answer)`; runs at the next drain point | Conditions ending what rule 18 ends when a hero goes Down |

**Decision: no global event bus.** Each announcement lives on the system that owns the fact.
Listeners are connected once, in App's `connect_listeners()` functions (one per listening
module), so every wire can be read in one place. Why: a bus hides who owns an event and makes
the fixed announcement orders of the GDDs hard to read from code; signals on the owner keep
the owner's order (emission is synchronous).

A listener's handler does one of two things: **record** into its own module's state (every
presentation handler, and play handlers that only note a fact), or **defer** an answer. It never
calls another module's command directly. Presentation modules (30, 31, Sound's listening side,
the render bridge) only record and read. The one call they make on a play owner is Combat
presentation's `ModeRequests.slow` (31/48), made in F6 and effective next frame.

### 7.2 Signal rules

- Names are past tense (`project.yaml`): `health_changed`, `act_released`, `mode_changed`.
- Arguments are typed; records are small `RefCounted` classes (§ 13.4), not dictionaries.
- Each owner emits in the fixed order its GDD gives (H&P rule 19, Hero actions rule 28,
  Game flow rule 20, roster rule 23, Conditions rule 21). A unit test per owner checks the
  order with a recording listener.
- No listener may hold up an emission (no `await` in a handler).
- Listeners connect with `CONNECT_DEFAULT` (synchronous); never `CONNECT_DEFERRED` (that would
  move work to Godot's idle time, outside our frame order).
- **Listener order.** The reference does not promise that listeners run in connection order
  (TD A6). Two things depend on it: the order of answers deferred from one emission, and nothing
  else. `app_wiring_test.gd` pins it: it connects three recording listeners in a known order and
  fails if they run in another, so an engine change is caught. No outcome may depend on the
  order in which presentation listeners record.

### 7.3 The deferrer

H&P rule 19: "A listener may answer an announcement with a call of its own. That call waits
until the change in hand has finished and announced, and then runs. Calls made this way run in
the order they were made." Conditions rule 21 says the same and cites it. **Reading used here:
the change in hand is the step during which the announcement was made** (TD B3). An answer
therefore runs at the next drain point after that step returns, which is after the change and
all its announcements, and in the same frame. A hero going Down in the middle of `Hits.strike`
has its answers run after W2 ends, after the strike's own lay and announcements.

Rules (D4, LP 5):

| # | Rule | Assertion a test can fail |
|---|---|---|
| 1 | One `Deferrer`, made by App at Boot stage 1, owned by FrameLoop, injected into every holder | Wiring test: every holder's `_deferrer` field (read by name with `get("_deferrer")`; GDScript does not hide it) `is_same` as `frame_loop.deferrer()` (a read-only accessor, § 13.2) |
| 2 | `defer(answer)` **always queues**; it never runs the call at once, whoever calls and whenever. `answer` must be a named method: `defer` refuses it when `answer.is_null()`, when `get_method()` is empty, or when the method name begins with `<` (in 4.7.2 a lambda's `get_object()` is its defining object and its `get_method()` is `"<anonymous lambda>"`, so the object test alone lets it through; LP probe). On refusal it records one fault naming the caller's object and the refused method name, queues nothing and returns; play goes on. `bind()` results keep their method name and are allowed (LP-S8, LP-V1) | Unit: call `defer` outside any drain; the callable's flag is still false; it becomes true only after `FrameLoop` drains. Unit: `defer(func(): pass)` records one fault containing `<anonymous lambda>` and `pending()` stays 0; `defer(obj.m.bind(1))` is queued |
| 3 | Only FrameLoop drains, at the `[drain]` points of § 6.5 | CI grep: `.drain(` outside `src/core/frame/` fails; unit: a recording FrameLoop with fake steps asserts drains happen after exactly the named steps |
| 4 | A drain runs calls first in, first out; calls queued during a drain run in the same drain, after those already waiting | Unit: queue A, B; A queues C; drain; order is A, B, C |
| 5 | A drain that runs more than `deferred_calls_max` calls (data, 1,000) stops with a fault naming the last call's object and method | Unit: a callable that re-queues itself; drain stops at 1,000; the fault text contains its method name |
| 6 | A queued call whose target was freed (`not answer.is_valid()`) is skipped and logged | Unit: queue a call on a freed object; drain; no error raised; one log line |
| 7 | The queue is empty at the start of F6; `defer` during F6 or F7 is a fault. The Deferrer knows the phase because FrameLoop, and only FrameLoop, calls `deferrer.enter_phase(phase)` at the start of every phase (§ 13.2); `defer` faults while the phase is `f6_present` or `f7_between` | Unit: FrameLoop with a step that defers in F6 reports the fault; unit: `enter_phase(&"f6_present")` then `defer` faults and queues nothing |
| 8 | An answer never runs inside an emission (H&P 19, Conditions 21) | Per owner: a listener that defers an answer which checks `owner.is_announcing()` and fails if true. `is_announcing() -> bool` is declared on every announcing owner and on the narrow bases that carry signals (§ 13.3, § 13.4); it is true only while the owner is emitting. Only tests and debug asserts call it; no play rule may branch on it |
| 9 | Hero down in mid-strike: the strike's lay and announcements come first, then the answers, FIFO | Integration: a creature strike that downs a hero and lays a condition; the recorded order is strike announcements, laid, then Hero actions' and Conditions' answers |

No `begin`/`end` pair exists for callers to forget.

**Holders of the `Deferrer`** (every module whose handlers answer with play changes): Game flow
(6), Input (1), Heroes and party (7), Movement (2), Hero actions (8), Hits (9), Conditions (10),
Creature behaviour (12), Roster (13), World structure (3), Save and load (27). Presentation
modules (29 kit, 30, 31, 36, 4) do not hold it.

### 7.4 Four flows end to end

**(a) A hero's act: press, hit, HUD and sound**

```
F2  Input: key down (physical position) -> action act_1 for slot 2, stamped interface_time
    -> queued for Hero actions                                              [drain]
W1  Hero actions: hand 2 Ready -> Winding up; reads haste from PartyStats
      signal act_began(slot 2, act)        -> 31 records; HUD records
    ... frames later, W1: release due (slot order)
      signal act_released(slot 2, act)     -> 31 records (arc)
      StrikeSink.strike(blow): reach test against creature cylinders in the registry
        quality from ChanceSource "hits"; harm formula 5
        Roster.harm(creature, amount, kind) -> hurt_state_changed / creature_died
        ConditionLayer.lay(...) if the act carries one -> laid / not_laid
        signal strike_resolved(account)    -> 31 records (hit effect, blow sound, edge mark)
        Creature behaviour (rule 10) defers "becomes Hunting"
      hand 2 -> Recovering; signal hand_changed -> HUD records             [drain]
        Creature behaviour's answer runs: the creature is Hunting this frame
F6  HUD present; Combat presentation present: plays the wind-up or blow sound through
    SoundRequests, may call ModeRequests.slow(open_slow); Sound present starts voices
```

**(b) A creature's tell, then its blow**

```
W2  (think due) Creature behaviour: mind Hunting, in reach; turn book allows (tells_at_once,
      release_gap); hand Free -> Telling
      signal tell_began(creature, act)     -> 31 records (figure tell, wind-up sound, light dim)
    ... frames later, W2: the tell ends this frame -> release (even if broken or killed
      earlier this frame)
      StrikeSink.strike(blow): which hero takes it (formula 2, lean), quality, harm
        PartyPools.change_health(slot, -n, reason) -> health_changed, band_changed
        Hits: stagger? -> signal staggered -> Hero actions defers "break the act"
      signal strike_resolved(account)      -> HUD and 31 record                 [drain]
        Hero actions' answer runs: the act is broken, act_broken announced
F6  presentation
```

**(c) A hero going Down, then Defeat**

```
W2  PartyPools.change_health -> health 0 -> signal hero_down(slot)
      listeners: Hero actions defers (hand cleared), Conditions defers (rule 18),
                 HUD records the plate, 31 records the fall cue           [drain after W2]
F5  H&P end_frame: no hero Standing -> signal party_down (once)
      Game flow (listener) defers request(Defeat, "asked by its owner")   [drain after F5]
      the request is answered in this frame (6/11b)
F0 (N+1)  Game flow applies Defeat (overlay, Staged, phase Watching)
      -> mode_changed; level Staged: world clock stops, stage clock runs
      -> Input context of Defeat (no press acts), Sound holds world sounds, HUD shows plates
F4 (N+1 ...) the stage clock counts party_down_hold, 1.5 s
F0 (later) Game flow moves Defeat to its Menu phase -> bare screen (kit)
```

**(d) Entering and leaving a mode (Pause)**

```
F2  Input: pause in the Exploring context -> ModeRequests.request(Pause), answered now
F0 (N+1) apply: stack Exploring | Pause; level Stopped
      announce: what changed -> level changed -> top mode Pause + context + reason
      answers drained at F0: Input context Pause; Sound marks world and stage sounds held
      (fade hold_fade in its present); Kit opens the pause screen
      F1 of this frame gives world_step = stage_step = 0
F2 (later) Input in the Pause context: back -> Pause's owner calls ModeRequests.leave(Pause)
F0 (next) apply: stack Exploring; level Running; announcements in the same order
      the world clock resumes after resume_delay (6/7); sounds resume from their place
```

---

## 8. Data

### 8.1 Where tuning knobs live, and in what format

**Decision: JSON**, one file per table, at `assets/data/<system_slug>/<system_slug>_<name>.json`
(the repository's data-files rule), snake_case keys, each file with a `schema` version field.
Why JSON: the rules already name it; it is diffable; it needs no import step. Each file's schema
is a `Schema` class in the owning module, and a test generates `<module>/schema.md` from it so
the documented schema the data-files rule asks for cannot drift from code (LP 10).

| What | File |
|---|---|
| Tuning knobs of a system (every knob in a GDD's Tuning Knobs) | `assets/data/<slug>/<slug>_knobs.json` |
| Definitions (acts, kinds of condition, creature kinds, profiles, sounds, modes, actions, bindings, stats, callings) | `assets/data/<slug>/<slug>_<table>.json`: `{"schema": n, "rows": [ {"id": "...", ...}, ... ]}`, one row per definition |
| The deferrer's cap | `assets/data/core/core_knobs.json` (`deferred_calls_max`: 1000) |
| Rendering knobs | `assets/data/render/render_knobs.json` (**Decision**: ADR-0002's `render.cfg` becomes this file; an ask of ADR-0002) |
| Player options (system 28) | `user://settings.json`, JSON with its own `Schema` (one loader for both) |
| Places | ADR-0001's own files (`.tscn`, `place.gd`, baked output) |

Gameplay values are never written in code. A knob's registry entry (`design/registry/entities.yaml`)
names its file and key once the module exists.

### 8.2 Loading and validation at start

- Each module's `Schema` names its **required files**. Boot reads those through `DataCatalog`;
  a required file that is missing is a fault that stops play by Game flow rule 17. A file under
  `assets/data/` that no schema claims is a warning.
- Files are parsed with `JSON.new().parse(text)`, so a syntax error carries its line and
  message (`get_error_line`, `get_error_message`).
- Every load error prints **the file, the key path, what was expected and what was found**,
  for example: `assets/data/conditions/conditions_kinds.json: rows[3].rank_time[1]: expected
  number 0.1 to 60.0, found "fast"`.
- **Whole numbers.** JSON numbers arrive as `float`. A field the schema declares `int` is read
  by this rule, not by what the parser returns: the value must be a number with no fractional
  part (`x == floor(x)`), within the field's range and within plus or minus 2^53, and is then
  converted with `int()`. `3.5` for an `int` field is refused, with the message above.
- Identifiers are strings converted to `StringName`; enums are strings checked against the
  schema's list. Rows are array elements with an `id` field; a duplicate `id` in one file is
  refused (the second row), so the last-key-wins behaviour of JSON objects never arises.
- Each owning module supplies the GDD's rule for a bad value: **refuse the row** (the kind is
  absent: Conditions rule 2, roster rule 15, Creature behaviour rule 41 for act rows) or
  **clamp the field** (profiles, knobs). Cross-file checks (Game flow's `think_interval >=
  max_world_step`, roster rank rules 9 to 14) run after every file is read.
- The `ValidationReport` lists every refusal and clamp; non-release builds show it as a Notice.
- After Boot, data is read-only. Definitions are turned into typed `RefCounted` records
  (`ActDef`, `ConditionKind`, `CreatureKind`, `ModeRow`, ...) once; play code never reads a
  dictionary.

### 8.3 How a test injects its own data

Every module takes its definitions as typed records in `_init`, never a path. Tests build
records with factories in `tests/support/factories/` (for example
`ActDefs.reach_strike(0.6)`) or parse an inline dictionary through the same `Schema`, so the
schema is tested too. No unit test reads `assets/data/`; one integration test per file checks
the shipped data passes its schema.

### 8.4 Text keys

- **Decision**: text tables are JSON too, at `assets/text/<lang>/<group>.json`,
  `{"key": "text"}`, one file per group owner (Interface rule 32: keys are grouped by the system
  that owns them, for example `cond.<id>.name`, `hero.`, `stat.`).
- `Text.line(key, args)` applies rule 34: the player's language, then English, then `[key]`,
  and logs each missing key once. Values inside words (rule 33) are named placeholders filled by
  `Text`. (Renamed from `get`, which would redefine `Object.get` and is a parse error in 4.7.2,
  LP probe.)
- Godot's `TranslationServer` and CSV import are not used: rule 34's fallback and logging are
  ours. Kit Controls set `auto_translate_mode` off so no text passes through an empty
  translation lookup. Plural forms (4.6 CSV plurals) are not needed by any approved GDD; system
  43 may revisit.
- That `.json` files under `res://` are exported as is is not in the reference: **NOT
  SOURCEABLE** (§ 19); the export smoke test checks it.

---

## 9. Random Numbers

**Rule: every random number comes from a `ChanceSource` handed to the module that uses it.**
No `randf()`, `randi()`, `randomize()`, global `seed()`, or `RandomNumberGenerator.new()`
outside `src/core/chance/`. A CI grep enforces it.

| Stream | Owner | Seeded from | GDD |
|---|---|---|---|
| `hits` | Hits | game master seed | Hits rule 25 (one chance source, injectable) |
| `sound.takes` | Sound | a fixed constant, at creation; never reseeded | Sound rule 15 (takes and spread, fixable by tests) |
| `hud.idle.<slot>` | HUD | the slot number, at creation; never reseeded | HUD rule 11a |
| `fx` | Combat presentation | a fixed constant, at creation; never reseeded | look only; never feeds play |
| `place.<name>` | bake tool | the place name (ADR-0001) | ADR-0001 |
| none | Creature behaviour | none | Creature behaviour rule 4 (no chance) |

- `ChanceStreams.stream(stream_name)` creates a stream on first ask and caches it; the same
  name always returns the same instance (LP 4).
- `next_int(lo, hi)` is inclusive at both ends (as `randi_range`); `next_float()` is in [0, 1).
- `ChanceStreams` is made unseeded at Boot. `reseed(master_seed)` refills every stream in place
  (§ 6.8): seed = `stable_hash(master_seed, stream_name)` with our own FNV-1a (`String.hash()`
  is not promised stable across engine versions), state reset. Drawing from a stream before the
  first `reseed` is a fault. **Only play streams (`hits`) start unseeded and are reseeded.**
  Presentation streams (`sound.takes`, `fx`, `hud.idle.<slot>`) are seeded at creation from a
  fixed constant and never reseeded (LP-S7): they draw from the first frame (the title's sounds,
  the HUD's idle looks), and a reseed must not change what play gives. `ChanceStreams` keeps the
  two lists apart: `stream(name, presentation_seed := -1)` seeds a presentation stream at once;
  `reseed` touches only streams made without one. Test: draw from `sound.takes` before any
  `reseed`, then `reseed(7)`; no fault, and the sound stream's next value is the one it would
  have given without the reseed; `hits` drawn before `reseed` faults.
- The master seed is made at new game as an `int` in [0, 2^53), so ADR-0003's `set_field`
  accepts it, and stored as the game-wide field `game/chance/master_seed`.
- Stream positions are not saved, so reloading a save can give different dice (Hits' quality
  rolls). That is a design consequence, not settled here: it is listed in § 20 for the
  game-designer (TD A9).
- Tests pass `FixedChance([0.1, 0.9, ...])` or a `SeededChance(42)`; the same test gives the
  same result every run.

---

## 10. Saving, Loading and Places

### 10.1 How ADR-0001 fits the spine

- Tools (`tools/bake_place.gd`, `tools/bake_all.sh`) run headless and are outside the game's
  frame loop. The runtime never runs a place script.
- World structure (3) loads `assets/baked/<place>/manifest` and instances cells as Loading tasks
  report progress (Game flow rule 18). Each cell becomes queryable before anything may query it
  (§ 6.6). Cell loading near the party during Exploring is a task that does not stop play;
  whether `ResourceLoader`'s threaded loading can do it with progress is **NOT SOURCEABLE**
  (§ 19) until the threaded-load spike (Wave 0b) measures it; the fallback is to load a whole
  place behind Loading.
- Parts' collision goes to the engine as static bodies of their own, made through the physics
  server and moved with `body_set_state` by their owner's step; the `MoverRegistry` keeps each
  part's id, body RID and transform (§ 6.6, TD-S2).
- `cell_loaded` and `cell_unloaded` go to WorldState (ADR-0003) and to the nav and query
  services.
- ADR-0008 (scene management and area loading) is the "ADR on area loading and streaming" that
  ADR-0001 names under Enables, and the record ADR-0003 leaves "not decided here" (when a place
  unloads; who moves a record's `place`). It also carries the readiness rule of § 6.6 and the
  collect before a place unloads (§ 5.3, § 6.8, TD-S1). Its floor is "a whole place loads behind
  Loading"; streaming during play waits on the threaded-load spike (Wave 0b, § 15).

### 10.2 How ADR-0003 fits the spine

- `WorldState` is built by App and injected into every module that keeps a field; each registers
  its fields at Boot stage 9. It is never replaced (§ 6.8).
- Which modules write through and which write only at the collect step (at a save and before a
  place unloads) is § 6.8's table.
- Saving happens at F7 of frame N+2 (§ 5.3): one pass, main thread, after the Saving overlay has
  been drawn, because ADR-0003 measured 119 to 143 ms for a large save.
- Loading runs as Game flow Loading tasks (§ 5.3). H&P's building step and Conditions' rebuild
  run without announcements; the HUD reads the built state on entering Exploring.
- Closing the game (Game flow rule 19, close never waits): App sets `auto_accept_quit` off and
  handles `NOTIFICATION_WM_CLOSE_REQUEST` by asking Game flow to close; Game flow's rule decides.

### 10.3 Assumptions about systems 3, 26 and 27 (not yet designed)

| System | Assumed here |
|---|---|
| 3 World structure | Places are ADR-0001 baked cells; it owns PlaceRoot, cell states and parts in the `MoverRegistry`; it gives arrival points, ground kinds and room sounds from the manifest; it announces `area_left` (Hits rule 29, Conditions rule 27) before unloading; it holds `WorldState` all the time |
| 26 World state | ADR-0003's `WorldState`, filled in place on load; Foundation; depends on nothing but its own types |
| 27 Save and load | Uses ADR-0003's `SaveFile`; owns slots, the collect order and the save/load modes it adds to Game flow's table; a save is refused during Loading |

If the documents for 3, 26 or 27 say otherwise, § 5.3, § 6.3, § 6.8 and § 10 change with them.

---

## 11. Testing Shape

### 11.1 The runner

The project's own runner (`tests/run.sh`, `tests/run_tests.gd`, `tests/support/test_case.gd`)
is kept and is being extended now by another agent (D7). gdUnit4 is not used: its repository
is refused by the agents' network, and the runner is about 200 lines the project controls. The
gdUnit4 lines in `.claude/rules/test-standards.md` and `.claude/docs/coding-standards.md` then
disagree with the project; aligning them is a task for whoever owns those files (§ 21, LP 3).

What this document relies on, after the extension:
- Every suite writes `extends "res://tests/support/test_case.gd"`. `test_case.gd` has no
  `class_name` (LP-S5), so no suite or game class can collide with it in the global class list.
  A test method may be a coroutine; the runner awaits it.
- **FrameLoop driven or stepped** (LP-S3): `FrameLoop.setup(..., driven_by_engine := true)`
  calls `set_process(driven_by_engine)`. App passes true. A test that calls `run_frames` passes
  false, so the engine's `_process` never runs a second frame beside the test's own.
- `await frames(n)` and `await physics_frames(n)` let the tree process and physics step.
- World queries need no await (world-query spike, MEASURED): a body added while the tree runs is
  queried right after it is added. Bodies added in a SceneTree script's `_init` or `_initialize`
  are not in the tree until the first frame starts, so a test awaits one frame
  (`await physics_frames(1)`) before querying them. Tests always run with `--fixed-fps` (one
  physics tick per frame from frame 1) and never with the separate physics thread.
- `scene_root` is a node in the tree for one test and freed after it; integration tests add
  App, a harness or a cell under it.
- The engine runs with a fixed frame step, so frame counts and `frame_time` are the same on
  every run.
- A test that does not end within its frame limit fails.

### 11.2 What is faked, and how

Faked dependencies are injected by a narrow `@abstract` base (works in 4.7.2, LP probe), never
as the concrete system:

| Interface | Implemented by | Fake in `tests/support/fakes/` |
|---|---|---|
| `ClockSource` | Game flow | `ManualClockSource` (tests set steps through a real `ClockWriter`) |
| `ChanceSource` | `SeededChance` | `FixedChance` |
| `WorldQuery` | `PhysicsWorldQuery` | `FakeWorldQuery` (planes, boxes, scripted hits) |
| `NavQuery` | `ServerNavQuery` | `FakeNavQuery` (scripted paths) |
| `PartyStats`, `PartyPools` | Heroes and party | `FakeParty` |
| `StrikeSink` | Hits | `RecordingStrikeSink` |
| `ConditionLayer` | Conditions | `RecordingConditionLayer` |
| `ModeRequests` | Game flow | `RecordingModeRequests` |
| `SoundRequests` | Sound | `RecordingSoundRequests` |
| `SaveWriter` | each saving module | real modules, real `WorldState` |
| `CollectStep` | Save and load | `RecordingCollectStep` (counts calls, so a World structure test asserts one collect before `area_left`) |
| `LogSink` | file/console sink | `RecordingLogSink` |

Everything else (Roster, Conditions' own tests, the `Deferrer`, `DataCatalog`) is built for
real with injected data (§ 8.3).

### 11.3 Kinds of test

| Kind | What | How | Where |
|---|---|---|---|
| Unit (no tree) | Every formula; every state machine (hands, minds, modes, conditions); announcement order per owner; data schemas and load errors; the deferrer's nine rules (§ 7.3); clocks read-only; chance reseed; text fallback; name checks | `TestCase`, fakes above | `tests/unit/<slug>/` |
| Integration (in the tree) | FrameLoop over real modules with recorded input; the four flows of § 7.4; save round trip (collect, write, read in place; collect before a place unloads); shipped data passes schemas; world queries against a baked test cell, queried right after adding it with no await (one frame only for bodies added in a SceneTree script's `_init` or `_initialize`); Sound's lean, send, pool and hold rules, asserted by reading state back (`AudioEffectPanner.pan` on the voice's bus, `AudioServer.get_bus_send`, `AudioServer.bus_count` before and after `teardown()`, the player's `volume_db`) under `run.sh`; the wiring test (§ 6.1) | `TestCase` with `scene_root`, `await frames(n)` | `tests/integration/<slug>/` |
| Heard-level sound (capture rig) | What a voice sounds like at the ears: an `AudioEffectCapture` reads real left and right levels. Under `--headless --fixed-fps 60`, 30 frames gave 0 captured samples (LP-S11, MEASURED), so these run only in movie mode under Xvfb (`xvfb-run -a godot --rendering-driver opengl3 --write-movie ... --fixed-fps 60`), which the spike measured exact to the sample; headless `--write-movie` crashes. `run.sh` and `.github/workflows/tests.yml` have no Xvfb step, so these tests are **run by hand until** a script and a workflow step exist | separate script, by hand | `tests/integration/sound/heard/` |
| Screenshot evidence (windowed) | HUD, kit screens, combat presentation, rendering looks | `godot --path . --windowed --resolution 1280x720` with a harness scene and a capture script; retained in `production/qa/evidence/` | evidence only |
| Playtest | Feel (GDD Game Feel sections) | documented playtest | `production/qa/` |

Seams that exist only for tests are part of the design: `Hud.describe(out)` (HUD rule 40),
Sound's `levels()` and request log, Hits' account of a blow (rule 25),
`FrameLoop.run_frames(n, frame_time)` for stepping without the engine's `_process`, owners'
`is_announcing()` query (tests and debug asserts only).

**The name check** (§ 13.1, LP-S12) is a unit test: it reads
`ProjectSettings.get_global_class_list()`, and for each game script compares its
`get_script_method_list()`, `get_script_property_list()` and `get_script_signal_list()` with
`ClassDB.class_get_method_list()`, `class_get_property_list()` and `class_get_signal_list()` of
its native base (and of Object, RefCounted, Node, Resource, CanvasItem and Control, the bases the
rule names). A match fails the test with the script, the member and the base. Parameter names
(the `log` and `strike` cases) are not in those lists, so the CI grep of § 13.1 covers them.

---

## 12. Source Tree

Names follow `project.yaml`: files and folders snake_case, classes PascalCase, constants
SCREAMING_SNAKE, signals past tense. One folder per module.

```
src/
  app/              app.tscn, app.gd, boot_stages.gd, listeners.gd   (composition root, exempt)
  core/             generic only: knows no gameplay type (engine-code rule)
    frame/          frame_loop.gd, deferrer.gd, clock_source.gd
    clock/          clock_view.gd, clock_writer.gd
    data/           data_catalog.gd, schema.gd, validation_report.gd
    text/           text.gd
    chance/         chance_source.gd, seeded_chance.gd, chance_streams.gd, stable_hash.gd
    log/            log.gd, log_sink.gd, null_log.gd
    world_query/    world_query.gd (@abstract), physics_world_query.gd, mover_registry.gd,
                    ray_hit.gd, sweep_hit.gd, ground_hit.gd
    nav_query/      nav_query.gd (@abstract), server_nav_query.gd
  input/            input_reader.gd (Node), input_actions.gd, bindings.gd, contexts.gd
  flow/             game_flow.gd, mode_requests.gd (@abstract), mode_row.gd, mode_stack.gd,
                    loading_task.gd
  settings/         settings.gd
  party/            heroes_and_party.gd, party_stats.gd, party_pools.gd (@abstract),
                    hero_record.gd, stat_catalogue.gd, modifier.gd, party_formulas.gd
  gameplay/
    movement/  hero_actions/  hits/  conditions/  creatures/  roster/
    interaction/ spells/ mechanisms/ rest/ ...  (one per Feature system, when designed)
  world/            place_root.gd (Node), place_loader.gd, cell.gd, atmosphere/
  render/           render_bridge.gd (Node), light_pool.gd, shaders/ (ADR-0002's files)
  audio/            sound.gd (Node), sound_requests.gd (@abstract), sound_def.gd, mix.gd, music/
  persistence/      world_state/ (ADR-0003), save/ (SaveFile, slots, save_and_load.gd)
  ui/
    kit/            units.gd, canvas.gd, focus.gd, screens.gd, notices.gd, pieces/
    hud/
    screens/        title/ hero/ map/ conversation/ journal/
  presentation/
    combat/
  platform/         (44, later)
assets/
  data/<slug>/<slug>_<name>.json
  text/<lang>/<group>.json
  places/<place>/   (ADR-0001 sources)
  baked/<place>/    (ADR-0001 output, git-ignored)
  art/  audio/
tests/
  unit/<slug>/  integration/<slug>/  harness/  support/ (test_case.gd, fakes/, factories/)
tools/
  bake_place.gd  bake_all.sh  apply_marks.gd  places/<place>/place.gd  ci/
```

`src/app/` is outside `src/core/` so the engine-code rule ("engine code must never depend on
gameplay code") holds for everything under `src/core/` (D9, LP 11). Hot paths in `src/core/`
do not allocate: `WorldQuery` and `NavQuery` fill records the caller owns and reuses (`out`
parameters), and FrameLoop's phase lists are built once at Boot.

Scenes live beside the script that owns them (`src/ui/hud/hud.tscn`). Data never lives in
`src/`.

---

## 13. API Boundaries

Signatures are what modules may rely on; bodies are the module's. GDScript 4.7 typing; every
public method gets a doc comment in code.

### 13.1 Name rule

**No public name (method, property or signal) may shadow or redefine a member of `Object`,
`RefCounted`, `Node` or `Resource`**, nor of `CanvasItem`/`Control` for classes that extend
them (D6). Traps: `get`, `set`, `call`, `free`, `connect`, `emit_signal`, `to_string`, `name`,
`show`, `hide`, `draw`, `changed`, `ready`. Parameters named `name`, `call` or `log` (the global `log()` function) are not used
either. Every public name in this document was checked against those classes (§ 21):
`Text.get` became `Text.line`; `Notices.show` became `Notices.post`; `Deferrer.defer(call)`
became `defer(answer)`; `Sound.play(name, ...)` became `play(sound_name, ...)`;
`HeroesAndParty.stat(bearer, name)` became `stat_value(bearer, stat_name)`. A unit test
(`tests/unit/core/name_check_test.gd`) walks every `class_name` under `src/` with `ClassDB`
and fails on a clash; its recipe is in § 11.3 (LP-S12). It cannot see parameter names, so a CI
grep fails on a parameter named `name`, `call` or `log` in `src/`.

### 13.2 FrameLoop: the full contract

```gdscript
# core/frame/clock_source.gd
@abstract class_name ClockSource extends RefCounted
## Advances the three clocks by one drawn frame. Called once a frame by FrameLoop, after F0.
@abstract func advance(frame_time: float) -> void

# core/frame/frame_loop.gd
class_name FrameLoop extends Node
## Phases, in order. FrameLoop knows no gameplay type: it runs Callables.
## F1 is not a phase: it is the one call clock_source.advance(delta) between f0 and f2, and no
## step can be added to it.
const PHASES: Array[StringName] = [&"f0_modes", &"f2_input", &"w1_heroes",
    &"w2_creatures", &"w3_conditions", &"w4_bodies", &"w4_shots", &"w4_landings",
    &"f4_stage", &"f5_end_frame", &"f6_present", &"f7_between"]
## driven_by_engine: App passes true; a test that calls run_frames passes false. Calls
## set_process(driven_by_engine).
func setup(deferrer: Deferrer, clock_source: ClockSource, clocks: ClockView, logger: Log,
    driven_by_engine: bool = true) -> void
## Adds a step to a phase. Steps in one phase run in the order added. Boot only.
## A phase not in PHASES records one fault naming it and adds nothing.
func add_step(phase: StringName, step: Callable) -> void
## The one Deferrer, read-only, for the wiring test (§ 7.3 rule 1).
func deferrer() -> Deferrer
## Runs n frames of frame_time each, as _process would. For tests and harnesses.
func run_frames(n: int, frame_time: float) -> void
func _process(delta: float) -> void   # one frame: f0, clock_source.advance(delta), f2 ... f7
```

At the start of every phase FrameLoop calls `deferrer.enter_phase(phase)` (§ 7.3 rule 7), runs
the phase's steps, then drains unless the phase is `f6_present` or `f7_between`.

- **Every step has one signature: `func(clocks: ClockView) -> void`.** Modules read
  `clocks.world_step()` (or the clock their GDD names) from it; no step takes a step length or a
  "frame" argument (LP 1). Method names vary by phase (`act_hands`, `step_creatures`,
  `step_conditions`, `move_bodies`, `step_shots`, `charge_landings`, `end_frame`, `present`);
  the signature does not.
- Drains: after every phase except `f6_present` and `f7_between` (§ 6.5, § 7.3).
- Sound's `present` (in `f6_present`) sets the lean (panner) and the send (Room or Dry) once a
  frame for every live voice: measured under 0.1 ms for 32 voices on the cloud container. A
  `finished` signal arrives 1 to 2 frames late (MEASURED), so no rule depends on the frame a sound
  ends (§ 6.9).
- `f6_present`: steps may read anything and call only `ModeRequests.slow` and `SoundRequests`;
  `defer` is a fault.
- `f7_between`: Save and load's step only; runs its work only when a save is due.
- Steps in one phase run in the order `add_step` was called. Who registers what, in order: App
  (`src/app/boot_stages.gd`, stage 12) registers Game flow (f0 first, `apply_pending`; f4
  Defeat count), World structure's one loading step (f0, after Game flow: a due place change,
  then the tasks' slices, § 6.5), Input (f2), the kit (f2), Hero
  actions (w1), Creature behaviour (w2, and its walking in w4_bodies after Movement), Conditions
  (w3), Movement (w4_bodies), Hits (w4_shots, w4_landings), staged entrances when designed (f4),
  Heroes and party (f5), HUD, Combat presentation, Sound, RenderBridge (f6, in that order), Save
  and load (f7).

### 13.3 Platform interfaces

```gdscript
# core/clock/clock_view.gd: read-only getters over fields only ClockWriter sets
class_name ClockView extends RefCounted
func world_step() -> float
func stage_step() -> float
func interface_step() -> float
func world_time() -> float
func stage_time() -> float
func interface_time() -> float
func world_speed() -> float          # set by Game flow from slow requests (rule 7)
func frame_index() -> int

# core/clock/clock_writer.gd: held by Game flow only
class_name ClockWriter extends RefCounted
func _init(view: ClockView) -> void
## Sets the three steps and world_speed, adds each step to its time (world_time += world_step,
## and so on) and increments frame_index by one (LP-S4).
func write(world_step: float, stage_step: float, interface_step: float, world_speed: float) -> void

# core/frame/deferrer.gd
class_name Deferrer extends RefCounted
func _init(deferred_calls_max: int, logger: Log) -> void
func defer(answer: Callable) -> void        # always queues; named methods only, a lambda is refused (§ 7.3 rule 2)
func drain() -> void                        # FrameLoop only (CI grep)
func enter_phase(phase: StringName) -> void # FrameLoop only (CI grep); defer faults in f6, f7
func pending() -> int

# core/chance/chance_source.gd
@abstract class_name ChanceSource extends RefCounted
@abstract func next_float() -> float          # [0, 1)
@abstract func next_int(lo: int, hi: int) -> int   # lo..hi inclusive

# core/chance/chance_streams.gd
class_name ChanceStreams extends RefCounted
## Cached per name. presentation_seed >= 0 makes a presentation stream, seeded at once and
## never reseeded (§ 9); otherwise a play stream, unseeded until reseed.
func stream(stream_name: StringName, presentation_seed: int = -1) -> ChanceSource
func reseed(master_seed: int) -> void                  # refills every play stream in place

# core/world_query/world_query.gd
@abstract class_name WorldQuery extends RefCounted
enum HitKind { STATIC, PART, NOT_LOADED }          # LP-S13: two enums, never one int
enum CellState { NOT_LOADED, LOADING, QUERYABLE }
## Static cells and parts, both in the engine's space (§ 6.6); closest wins. The kind is told
## from the collider's RID: a part's body RID is in the MoverRegistry. A ray or sweep that
## reaches a cell that is not QUERYABLE stops at its border with kind NOT_LOADED.
@abstract func ray(from: Vector3, to: Vector3, mask: int, out: RayHit) -> bool
## Sweeps the party's cylinder (§ 6.6). Fills fraction, point, normal and kind; two engine
## queries (cast, rest info) per call. The caller's start-inside check (one intersect_shape
## per move) and the slide's iterations (about 3) are separate calls. `kind`, `normal` and
## `part_id` are the first contact only (get_rest_info gives one); when the floor is within the
## margin it may name the floor, so the slide loop re-sweeps and reads the next contact (LP-V6).
@abstract func sweep(from: Vector3, motion: Vector3, radius: float, height: float, out: SweepHit) -> bool
## Ground under `at`: one down ray of length max_drop, plus one step-up ray when step_up > 0.
## NOT_LOADED is a wall, never a fall.
@abstract func ground_at(at: Vector3, step_up: float, max_drop: float, out: GroundHit) -> bool
@abstract func cell_state(at: Vector3) -> CellState

# core/world_query/mover_registry.gd
class_name MoverRegistry extends RefCounted
func set_body(id: BearerId, centre: Vector3, radius: float, height: float) -> void
func remove_body(id: BearerId) -> void
## A part's body is made by World structure through PhysicsServer3D (a static body of its own,
## shape from PartShape); the registry keeps its id, RID and transform (TD-S2).
func add_part(part_id: StringName, body: RID, xform: Transform3D) -> void
func remove_part(part_id: StringName) -> void
## Called only by the part's owner, in its step: records xform and sets it on the body with
## PhysicsServer3D.body_set_state(body, BODY_STATE_TRANSFORM, xform), so the two never differ.
func move_part(part_id: StringName, xform: Transform3D) -> void
func part_of(body: RID) -> StringName          # &"" when the RID is not a part's
func bodies_in(centre: Vector3, reach: float, out: Array[BearerId]) -> void

# core/nav_query/nav_query.gd
@abstract class_name NavQuery extends RefCounted
@abstract func path(size_class: int, from: Vector3, to: Vector3, out: PackedVector3Array) -> bool

# core/text/text.gd
class_name Text extends RefCounted
func line(key: StringName, args: Dictionary = {}) -> String

# core/log/log.gd
class_name Log extends RefCounted
func _init(sink: LogSink) -> void
func info(tag: StringName, text: String) -> void
func warn(tag: StringName, text: String) -> void
func fault(tag: StringName, text: String) -> void
```

### 13.4 Owners

```gdscript
# flow/mode_requests.gd
## Signals on the base (LP-S1): Sound, HUD, Input and the kit are typed on ModeRequests.
@abstract class_name ModeRequests extends RefCounted
signal mode_changed(change: ModeChange)       # rule 20, first
signal level_changed(level: int)              # rule 20, second, only if changed
signal top_changed(top: TopState)             # rule 20, third
@abstract func is_announcing() -> bool        # tests and debug asserts only (§ 7.3 rule 8)
@abstract func request(mode: StringName, reason: StringName) -> RequestAnswer
@abstract func leave(mode: StringName) -> void           # owner only
@abstract func slow(speed: float, duration: float) -> void

# flow/game_flow.gd
class_name GameFlow extends ModeRequests    # also implements ClockSource by a small adapter
func level_in_force() -> int
func clock_source() -> ClockSource
func apply_pending(clocks: ClockView) -> void  # step, f0
func count_stage(clocks: ClockView) -> void    # step, f4

# party/party_stats.gd and party_pools.gd
## Signals on the base (LP-S1): HUD, Conditions, Hits, Hero actions and Creature behaviour
## are typed on PartyStats and listen to rule 19's announcements.
@abstract class_name PartyStats extends RefCounted
signal attribute_raised(slot: int, attribute: StringName, old: int, new: int, reason: StringName)
signal stat_changed(bearer: BearerId, stat_name: StringName, old: float, new: float)
signal health_changed(slot: int, old: int, new: int, applied: int, reason: StringName)
signal mana_changed(slot: int, old: int, new: int, applied: int, reason: StringName)
signal band_changed(slot: int, old: int, new: int)
signal hero_down(slot: int, reason: StringName)
signal hero_raised(slot: int, reason: StringName)
signal party_down()
signal party_ready()
@abstract func is_announcing() -> bool
@abstract func stat_value(bearer: BearerId, stat_name: StringName) -> float
@abstract func is_down(slot: int) -> bool
@abstract func apply(changes: Array[ModifierChange]) -> void   # rule 16, taken whole
@abstract func add_creature_bearer(id: BearerId, bases: Dictionary) -> void
@abstract func remove_creature_bearer(id: BearerId) -> void
@abstract class_name PartyPools extends RefCounted
@abstract func change_health(slot: int, amount: int, reason: StringName) -> void
@abstract func change_mana(slot: int, amount: int, reason: StringName) -> void
@abstract func spend_mana(slot: int, amount: int, reason: StringName) -> bool

# party/heroes_and_party.gd: implements both (pools via an adapter object)
class_name HeroesAndParty extends PartyStats   # emits the signals it inherits
func pools() -> PartyPools
func end_frame(clocks: ClockView) -> void       # step, f5
```

Health and mana are whole numbers everywhere (`int`, H&P rules 7 and 8); stats are `float`
(their whole-number tiers are rounded by H&P's formula 1, not by the caller).

```gdscript
# gameplay/hits/strike_sink.gd and hits.gd
## Signals on the base (LP-S1): Conditions, Combat presentation and Sound are typed on
## StrikeSink.
@abstract class_name StrikeSink extends RefCounted
signal strike_resolved(account: BlowAccount)
signal whiffed(blow: Strike)
signal staggered(receiver: BearerId)
@abstract func is_announcing() -> bool
@abstract func strike(blow: Strike) -> void      # resolves at once (rule 27); result is announced
class_name Hits extends StrikeSink
func bind_condition_layer(layer: ConditionLayer) -> void   # once, at Boot
func step_shots(clocks: ClockView) -> void                  # step, w4_shots
func charge_landings(clocks: ClockView) -> void             # step, w4_landings
func last_accounts(out: Array[BlowAccount]) -> void         # up to account_keep

# gameplay/conditions/condition_layer.gd and conditions.gd
## Signals live once, on ConditionsView (LP-V3): it is the narrowest base every listener is
## typed on (HUD, Combat presentation). ConditionLayer extends it and adds only `lay`, for Hits.
## Conditions extends ConditionLayer, so it is both, and emits each signal once, with one hop.
@abstract class_name ConditionsView extends RefCounted
signal laid(bearer: BearerId, kind_id: StringName, rank: int, time: float)
signal renewed(bearer: BearerId, kind_id: StringName, old_left: float, new_left: float)
signal replaced(bearer: BearerId, kind_id: StringName, old_rank: int, new_rank: int)
signal not_laid(bearer: BearerId, kind_id: StringName, rank: int, why: StringName)
signal ended(bearer: BearerId, kind_id: StringName, rank: int, why: StringName)
signal ticked(bearer: BearerId, kind_id: StringName, harm: int, mana: int)
signal mark_gained(bearer: BearerId, mark: StringName)
signal mark_lost(bearer: BearerId, mark: StringName)
signal face_changed(slot: int, old: StringName, new: StringName)
@abstract func is_announcing() -> bool
@abstract func list(bearer: BearerId, out: Array[ConditionState]) -> void   # rule 20
@abstract class_name ConditionLayer extends ConditionsView
@abstract func lay(request: LayRequest, out: LayAnswer) -> void
class_name Conditions extends ConditionLayer
func bind_strike_sink(sink: StrikeSink) -> void              # once, at Boot
func step_conditions(clocks: ClockView) -> void              # step, w3
func list(bearer: BearerId, out: Array[ConditionState]) -> void

# audio/sound_requests.gd and sound.gd
@abstract class_name SoundRequests extends RefCounted
@abstract func play(sound_name: StringName, request: SoundRequest) -> SoundHandle
@abstract func stop(handle: SoundHandle) -> void
class_name Sound extends Node
func setup(clocks: ClockView, modes: ModeRequests, defs: Array[SoundDef], query: WorldQuery,
    chance: ChanceSource, logger: Log) -> void
func requests() -> SoundRequests
func present(clocks: ClockView) -> void           # step, f6
func levels() -> Dictionary                        # tests

# ui/hud/hud.gd: the root of a Control tree under InterfaceLayer
class_name Hud extends Control
func setup(kit: Kit, text: Text, modes: ModeRequests, stats: PartyStats, hands: HeroHandsView,
    conditions: ConditionsView, roster: RosterView, logger: Log) -> void
func present(clocks: ClockView) -> void           # step, f6
func describe(out: Array[PieceState]) -> void     # tests, rule 40
```

The HUD is handed read-only views (`HeroHandsView`, `ConditionsView`, `RosterView`, and
`PartyStats` used for queries only) and records announcements; it writes nothing (D5). Hero
actions, Creature behaviour, the roster, Movement and Input follow the same shape: typed
signals for their GDD's announcement lists, one step per phase they own, read-only views for
"what others can read". Their full signatures are their ADRs'. Two rules bind them all
(LP-S1): every signal a module typed on a narrow base or view listens to is declared on that
base or view, never only on the concrete owner; and every announcing owner (these, plus the
Roster and Hero actions) has `is_announcing() -> bool`, called only by tests and debug asserts.
`app_wiring_test.gd` fails if a `connect_listeners()` function connects to a signal its
parameter's declared type does not have.

### 13.5 Every type named in a signature

| Type | Defined | Fields or note |
|---|---|---|
| `BearerId` | here | `RefCounted` value record: `kind: int` (0 hero, 1 creature), `slot: int` (hero 0 to 3, else -1), `creature: int` (roster number, else -1); compared with `equals()`; cached per bearer, never built per call |
| `RayHit` | here | `hit: bool`, `kind: WorldQuery.HitKind`, `point: Vector3`, `normal: Vector3`, `part_id: StringName`, `fraction: float`; caller-owned, reused; never a shared static "none" |
| `SweepHit` | here | `hit: bool`, `kind: WorldQuery.HitKind`, `fraction: float` (safe), `point: Vector3`, `normal: Vector3`, `part_id: StringName`, `started_inside: bool` |
| `GroundHit` | here | `found: bool`, `kind: WorldQuery.HitKind`, `height: float`, `normal: Vector3`, `ground_kind: StringName`, `part_id: StringName` |
| `PartShape` | ADR-0001 (what the bake writes), ADR-0010 (how it is used) | the part's baked collision, which World structure hands to `PhysicsServer3D` as the shape of the part's own static body (§ 6.6, § 14.1 ask 2); the registry never holds it |
| `ModeChange`, `TopState`, `RequestAnswer`, `ModeRow`, `LoadingTask` | ADR-0004 | Game flow rules 2, 8, 18, 20 |
| `Strike`, `BlowAccount` | ADR-0010 for shape fields; Hits' stories for the rest | Hits rules 5 to 18, 25 |
| `ModifierChange` | H&P stories | H&P rules 13 to 16 |
| `LayRequest`, `LayAnswer`, `ConditionState` | Conditions stories | Conditions rules 5 to 9, 20 |
| `SoundRequest`, `SoundHandle`, `SoundDef` | ADR-0012 | Sound rules 1a, 2 |
| `PieceState`, `Kit`, `Focus`, `Screens`, `Notices` | ADR-0011 | Interface rules 6 to 24; HUD rule 40 |
| `HeroHandsView`, `RosterView` | the owners' stories | read-only queries of Hero actions rule 30, roster rule 23 |
| `ConditionsView` | here (§ 13.4) | Conditions rule 20's read-only `list`, and the rule-21 signals, declared only here; `ConditionLayer` extends it |
| `SaveWriter` | ADR-0005 | `@abstract func write_to(store: WorldState) -> void` |
| `CollectStep` | ADR-0005 | `@abstract func collect() -> void`: runs every `SaveWriter.write_to` in the fixed order (§ 6.8); implemented by Save and load, handed to World structure at Boot (§ 3.3, LP-V2) |
| `DataCatalog`, `Schema`, `ValidationReport` | ADR-0007 | § 8 |
| `LogSink` | ADR-0005 | `@abstract func write(level: int, tag: StringName, text: String) -> void` |
| `WorldState`, `SaveFile` | ADR-0003 | with the asks of § 14.1 |

---

## 14. ADR Audit

### 14.1 Existing records

| ADR | Engine compat. section | Version recorded | GDD linkage | Conflicts and asks | Valid |
|---|---|---|---|---|---|
| ADR-0001 How places are made | yes | yes, 4.7.2 | yes | Asks: (1) nav per body-size class, with its cell-border risk per class; (2) the bake writes each part's collision as a shape the loader hands to the physics server as a static body of its own, at the full baked shape (a simpler one only if the bake checks it), with the part's id recoverable from the body (TD-S2); (3) a probe point per cell in the manifest for the readiness check; (4) baked trimeshes are single-sided, so the bake sets `backface_collision` on or builds closed meshes (§ 6.6), and a test shows that Jolt honours `backface_collision` in 4.7.2 before the bake relies on it; (5) its own note: carry ADR-0002's 8 asks and ADR-0003's 10 asks | Proposed |
| ADR-0002 Rendering path | yes | yes, 4.7.2, post-cutoff APIs listed | yes | Asks: (1) `render.cfg` as JSON at `assets/data/render/render_knobs.json`; (2) no shader `TIME`; global time uniforms wrapped per use; `project.yaml` still says Forward+ until accepted. The third form is written and does not yet carry these two asks (its Data part still names `assets/data/render.cfg`); they are sent to its author | Proposed |
| ADR-0003 What a save can identify | yes | yes, 4.7.2 | yes | Asks (1) to (3) **met** by Decision 12 (TD-C1): `SaveFile.read(slot, manifests, store)` fills the store in place; the kept `int` field `master_seed` of the record `game/chance`; the collect step and the write-through split are stated, the collect answered as system 27's. Ask (4), from TD-S1, **met** the same day: its Decisions 1 and 12 now say continuous values reach the store at a collect step run before a save and before a place unloads | Proposed |

All three are Proposed. Stories resting on them are Blocked until the owner accepts them
(their own status rule). None conflicts with the spine once the open asks (ADR-0001's, ADR-0002's,
ADR-0003's ask 4) are taken.

### 14.2 Traceability (241 provisional TRs)

| Coverage | Rows | Note |
|---|---|---|
| Name an existing ADR (0001 to 0003) | 21 | all Proposed, so none is decided yet |
| Name only existing ADRs | 10 | |
| Name a planned ADR (0004 to 0014) | 162 | |
| Settled by this document alone ("arch") | 68 | 2 more rows are "arch" plus a record |
| Not covered | 0 | every TR names a record or this document |

178 of 241 rest on records that are Proposed or unwritten: coverage is planned, not decided,
which is normal at this point (TD gate check 1).

---

## 15. Required ADRs

Numbers are kept as version 1 gave them, because both reviews and the coordinator's decisions
cite them. Writing order is given by the waves below, not by number.

**Milestone-1 coding starts only when ADR-0001, ADR-0003, ADR-0004 to ADR-0009 and ADR-0011
are Accepted, and ADR-0002 too for any rendering story** (TD B2, D3). The world-query spike,
ADR-0004's precondition (TD B1), is met: its result is read into § 6.6 (2026-12-12).

### Foundation tier: must be Accepted before any code

| ADR | Title | The question | GDD requirements | Depends on |
|---|---|---|---|---|
| **ADR-0004** | Frame order, modes and clocks | Does FrameLoop's phase list (§ 6.5, § 13.2), Game flow owning the clocks, machine time banned elsewhere and engine time held to our clocks (§ 6.9) satisfy every order rule in the GDDs, including the end-of-frame count while the world is stopped? Also to decide: the order inside F0 (proposal: Game flow's mode change, then World structure's loading step with a due place change first, § 6.5, LP-V5); the `LoadingTask` proposal (one bounded slice of work per task per frame in F0, progress reported after each slice, § 6.5, TD-C4); what F0 sees on frame 1 (Boot's pending entry, § 5.1); the close request and focus loss recorded and read at F0 or F2 (§ 6.9). Precondition met: the world-query spike kept the loop on `_process` (§ 6.6) | TR-flow-001 to 016, TR-actions-006/014/017, TR-behaviour-002/011, TR-conditions-007/014, TR-hits-013/017, TR-party-006, TR-hud-003/010/017, TR-feedback-002/017/020, TR-input-003/013, TR-movement-002/006, TR-ui-015, TR-sound-004/018 | the spike (met) |
| **ADR-0005** | State management and dependency injection | No autoloads; composition root in `src/app/`; `_init`/`setup` injection; narrow `@abstract` bases for what tests fake (§ 11.2); objects refilled in place (§ 6.8); chance streams and `reseed`; collect step and write-through; `Log` injected; `teardown` | TR-party-015, TR-conditions-015, TR-hits-015, TR-sound-010, TR-hud-007 | 0004, 0003 |
| **ADR-0006** | Event architecture | Signals on owners, no bus, handlers record or defer, the `Deferrer`'s nine rules and their tests (§ 7.3), listener order pinned, presentation only reads | TR-party-014, TR-actions-016, TR-hits-016, TR-conditions-011, TR-behaviour-016, TR-roster-013, TR-flow-014, TR-feedback-001 | 0004, 0005 |
| **ADR-0007** | Data, configuration and text | JSON tables (§ 8), schemas naming required files, load-error text, the whole-number rule, duplicate ids, refuse/clamp at Boot, typed records, test injection, text tables and rule 34's fallback, export of `.json` | TR-flow-017, TR-party-002/008, TR-actions-003, TR-conditions-001/017, TR-behaviour-018, TR-roster-001/007/008, TR-ui-011, TR-feedback-019 | 0005 |
| **ADR-0008** | Scene management and area loading | The tree (§ 6.3), places swapped inside PlaceRoot, Loading tasks and progress, cell readiness before queries (§ 6.6), navigation readiness (§ 6.7, § 19 row 26), when a place unloads and who moves a record's `place` (ADR-0003's open item), the collect of continuous values before a place unloads, called by World structure before `area_left` (§ 5.3, § 6.8, TD-S1), parts made as server static bodies (§ 6.6), harness scenes. **May be drafted with "a whole place loads behind Loading" as its floor; streaming cells in play waits on the threaded-load spike (Wave 0b)** | TR-flow-012/013, TR-movement-013, TR-hits-018, TR-conditions-016, TR-behaviour-017 | 0004, 0007, 0001, 0003 |
| **ADR-0009** | Input | Own action layer over raw events; physical keys; printed labels; device from event class (4.7 IDs); stamps on the interface clock and their one-frame resolution; rebinding and capture; SDL3 controllers; vibration; Kit Controls display-only | TR-input-001 to 016, TR-actions-004, TR-ui-010, TR-feedback-012 | 0004, 0007 |
| **ADR-0011** | The interface layer | Two layers (world SubViewport, interface CanvasLayer at native resolution); units and fractional `ui_scale`; one focus over 4.6's split focus, and how AccessKit learns it; the game's pointer; kit pieces; screens and modes; the HUD as a `Control` tree that reads only; `describe()` | TR-ui-001 to 010/012/013/016 to 018, TR-hud-001/004 to 006/008/011/013/015/019, TR-feedback-010, TR-input-007 | 0004, 0006, 0009, 0002 |

### Before the system that needs it is built

| ADR | Title | The question | GDD requirements | Depends on |
|---|---|---|---|---|
| **ADR-0010** | Collision, bodies and navigation | The `MoverRegistry` (bodies' cylinders, and each part's id, RID and transform); parts in the engine as server static bodies moved with `body_set_state` (timing MEASURED; ADR-0010 confirms riding and a part that pushes the party, § 6.6, TD-S2); the custom kinematic party body (step, slope, slide at any step length, iterated about 3 times because one query gives one contact); `WorldQuery` over static cells and parts, kind told by RID; the party is a cylinder (ruling R96); how the engine sweeps it, its normals, the skin and edge removal; nav per size class and what a creature does while a cell's navigation has not answered (§ 19 row 26); ground probing and its cost for creatures (§ 19 row 27); swept shots and ray cost. Takes the spike's measurements as input: cylinder against capsule for the sweep, edge removal, the 1 mm skin. Before ADR-0010 is accepted, a throwaway benchmark of N creatures thinking feeds ADR-0013 | TR-movement-001/005 to 012, TR-hits-002 to 005/007/012, TR-behaviour-001/004/007 to 009/013/014, TR-actions-007, TR-roster-011, TR-sound-008 | 0004, 0001, the spike (met) |
| **ADR-0012** | Sound | Confirm or overrule the spike's pick (voice buses with a panner, loudness on the player, send to Room or Dry, hard limiter on Master; fallback `AudioStreamPlayer2D`), carrying its four cautions (stepped lean, linear panner law, reverb set by ear, pool fixed at Boot). Inputs: `/tmp/claude-0/s/486740622801/scratchpad/arch/sound-voice-report.md` and `prototypes/sound-voice-spike/`; hold/resume by clock; `follows_world_speed` by pitch; groups as buses; the limiter; room sound; the voice budget sized against the bus count; dummy-driver tests and readable levels | TR-sound-001 to 017/019, TR-feedback-007/011/015 | 0004, 0010 (walls ray) |
| **ADR-0013** | Performance budgets and the reference machine | Name the reference machine; frame target (proposal 60 fps); § 17's budgets as measured numbers, including creature behaviour and the query budget; the creature cap. The creature cap plus the cards with a fade sit under `instance_uniform_max` (ADR-0002, Decision 7), whose real value is measured on the reference machine | TR-*-budget rows, TR-behaviour-020, TR-hits-004 | 0004, 0002, 0010's benchmark |
| **ADR-0014** | Figures: baked light and animation on our clocks | ADR-0001's open question (figures under baked light), and how figure animation runs on our clocks (`AnimationPlayer` manual mode, § 6.9), moved out of ADR-0004 (TD A13) | TR-roster-012, TR-feedback-005 | 0001, 0002, 0004 (before Milestone 3) |

### Can wait until the system is designed

| ADR | Title | When |
|---|---|---|
| ADR-0015 | Settings and the options file (28, 42) | when 28 is designed |
| ADR-0016 | Localisation pipeline (43) | when 43 is designed |
| ADR-0017 | Store platform interface (44) | Full Vision |

### Writing order and what can run in parallel

```
Wave 0  done: world-query spike (read into § 6.6), sound-voice spike (read into § 4.3, § 18)
Wave 0b four spikes, in parallel with waves 1 to 3 (TD-C2):
          threaded load with progress, for ADR-0008's streaming (§ 10.1)
          § 19 rows 11, 12 and 19, for ADR-0011
        ADR-0008 may be drafted before its spike ends, with a whole place behind Loading as
        its floor; ADR-0011 is not Accepted before its three spikes report
Wave 1  ADR-0004
Wave 2  ADR-0005                           (ADR-0003 and ADR-0001 amendments in parallel)
Wave 3  ADR-0006  |  ADR-0007              (parallel: both need only 0004 and 0005)
Wave 4  ADR-0008  |  ADR-0009              (parallel: both need 0007)
Wave 5  ADR-0011                           (needs 0006 and 0009)
Wave 6  ADR-0010  |  ADR-0012  |  ADR-0014 (parallel; 0012 needs 0010 only for the walls ray,
                                            which can be stubbed)
Wave 7  ADR-0013                           (needs 0010's benchmark and a reference machine)
```

---

## 16. Architecture Principles

1. **One frame order, one owner.** Only `FrameLoop` has `_process` in game code. Every play
   module is a step it runs in § 6.5's order. Nothing reaches a play system from outside the
   phase order (§ 6.9).
2. **Owners write, others ask.** Each fact has one owning module (only H&P writes a pool; only
   Game flow writes the clocks). Others call its commands from inside a step, or listen.
3. **Time comes from Game flow's clocks.** No machine time outside `FrameLoop`; no shader
   `TIME`; no engine timer, tween, particle or animation runs on its own time (§ 6.9).
4. **Chance comes from injected sources.**
5. **Answers wait.** A handler records or defers; only FrameLoop drains (§ 7.3).
6. **Presentation listens and decides nothing.** With slowed moments off, removing 30 and 31
   changes no outcome (Combat presentation rule 2); an integration test runs a recorded fight
   with and without them.
7. **Data outside code; read-only after Boot; refused or clamped by the GDD's rule.**
8. **No autoloads, no service lookup, nothing replaced.** Dependencies come in through `_init`
   or `setup`; injected objects are refilled in place (§ 6.8).
9. **Engine at the edges.** Gameplay modules touch no engine API but through `WorldQuery`,
   `NavQuery`, the `MoverRegistry` and the render bridge, so they run without a tree in unit
   tests.
10. **A signal lives on the narrowest base its listeners are typed on** (LP-S1). A listener
   typed on a narrow base or view connects only to signals that base declares, so its fake can
   emit them (§ 6.2, § 13.4).

The CI greps that enforce 1, 3, 4 and 5 are listed in § 6.9 and § 9.

---

## 17. Performance Budgets (proposals, to be measured)

No reference machine is named (§ 19). Until ADR-0013 names one, these are **advisory**. Frame
target proposal: 60 frames a second (16.7 ms).

| System | Budget per frame | Source |
|---|---|---|
| Input | 0.2 ms | Input GDD |
| Game flow | 0.05 ms | Game flow GDD |
| Heroes and party | 0.5 ms | H&P GDD |
| Hero actions | 0.1 ms | Hero actions GDD |
| Hits (with `max_shots` 64) | 0.5 ms | Hits GDD |
| Conditions | 0.2 ms (rule 24's 1 ms is the ceiling) | Conditions GDD |
| Movement | 0.5 ms | Movement GDD |
| Creature behaviour | 1.5 ms (proposal: 24 creatures awake in a place, at most 3 thinks a frame, each one path query and one sight ray) | this document; to be set from a benchmark before ADR-0010 is accepted |
| Instances with instance uniforms | The creature cap plus the cards with a fade sit under `instance_uniform_max` (ADR-0002, Decision 7: 200 in the render data, against 255 measured on the cloud container's driver), whose real value is measured on the reference machine | ADR-0002 |
| World queries (all callers) | 0.6 ms, at most 140 engine queries a frame (LP-S14 recount): party move 1 start check (`intersect_shape`) + up to 4 sweeps (about 3 slide iterations and a step-up) x 2 queries (cast, rest info) = 9, + 2 ground rays; sight rays 1 per think (3); sound wall rays at most 8 a frame, voices taken in turn; shots at most 64 rays; creature ground probes up to 48 rays (next row); the rest spare. Measured cost, on the llvmpipe cloud container's CPU and not the reference machine: a ray about 1.5 µs, a cylinder cast 24 to 42 µs (growing with triangle count), so the party's 9 shape queries about 0.22 to 0.38 ms and about 125 rays about 0.19 ms | this document; costs from the world-query spike |
| Creature ground probes (inside the query row) | 24 creatures awake and walking: one down ray per probe point (plus a step-up ray at a step), one point every `ground_probe_step` along each creature's move this frame. At walking speeds a move is under one step a frame, so about 24 to 48 rays, about 0.04 to 0.07 ms on the container. A fast creature or a long frame (`max_world_step`) adds points; the cap per creature per frame is ADR-0010's (§ 19 row 27) | Creature behaviour rule 37; this document |
| HUD | 0.5 ms | HUD rule 41 |
| Combat presentation | 1.0 ms, 96 pieces | rule 47 |
| Sound | 0.5 ms | Sound GDD |
| Press to response | 50 ms | Input / Hero actions |

The listed CPU rows sum to about 6 ms. GDScript is interpreted, and per-call records and typed
signals cost time the rows do not show; records are reused (`out` parameters) to keep that
small. The rest of the frame is rendering (ADR-0002's measured cost) and the engine.

---

## 18. What Cannot Be Built Exactly As Written

| Where | What the GDD says | What the engine gives (per reference, a probe, or not covered) | Proposed reading, and who decides |
|---|---|---|---|
| Input rule 16 | "Every press carries its time, so a system can measure a hold without depending on frame rate" | An `InputEvent` carries no time (TD agrees). Events are read at the start of a frame, so all presses of one frame share one interface time | **An amendment for the Input GDD's owner**: stamps are the interface time of the frame that delivered them; a hold is measured to within one frame. ADR-0009 records it |
| Party movement rule 24 with engine physics | No separate fixed step; same ground at 30, 60 and 144 fps | Jolt steps on the physics tick, but with Jolt on the main thread a static body added, removed or moved by the server is seen by a query from `_process` in the same call (world-query spike, MEASURED) | Buildable as written: the registry for bodies, static cells and parts' server static bodies queried from `_process`, the Boot behaviour check (§ 6.6). Fallbacks stay only against an engine upgrade |
| Combat presentation rule 2 ("never what they do or their order on the world clock") | Slowed moments change wall-clock timing only | With a variable `world_step`, a slowed world takes more, smaller steps. Thinks fall on frame boundaries, and Movement is the same only within AC-26's limits | True exactly with `slowed_moments` Off (the sentence the rule tests); with it On, "the same within Movement AC-26's limits and one frame of think timing". A note for the GDD's owner |
| Creature behaviour rule 23 with ADR-0001 | Paths per body size | ADR-0001 bakes one `nav.res` per cell | Bake one per size class (§ 6.7); an ask of ADR-0001 |
| Sound rules 10, 13 and 14 with formula 4 | A lean for each voice (`pan = clamp(sin(angle) x pan_width, -1, 1)`, `slot_pan`) and a room send at each sound's heard level | `AudioStreamPlayer` has volume, pitch and one bus, and no pan (TD B6) | Answered as far as a headless measurement can (sound-voice spike): a pool of voice buses (`max_voices` + `interface_voices`, from data), each with a panner, gives each voice a lean set by the game (MEASURED); a bus send to a shared Room or Dry bus gives the route to the one room sound at the heard level (MEASURED); `AudioEffectHardLimiter` exists and holds the ceiling (MEASURED). Own mixer on `AudioStreamGenerator` rejected (main-thread mix, 40 to 60 ms latency, INFERRED); `AudioStreamPolyphonic` ignores its bus (MEASURED). ADR-0012 decides (§ 4.3). Still open (§ 19 rows 20, 24, 25): whether the stepped lean is heard, the room figures, the lean's loudness |

Nothing else found in the 13 GDDs is unbuildable; the open questions below are about cost and
engine detail, not about the rules.

---

## 19. Open Questions

NOT SOURCEABLE items are where `docs/engine-reference/godot/` is silent. Each has an owner and a
time.

| # | Question | Kind | Owner | When |
|---|---|---|---|---|
| 1 | Not covered by `modules/physics.md`: when a `StaticBody3D` added in `_process` answers queries under Jolt, and whether that can be forced | Answered by the world-query spike (MEASURED): same call on the main thread; see § 6.6 | none | Closed 2026-12-12 |
| 2 | Not covered by `modules/physics.md`: shape casts against a trimesh, their normals, cylinder against capsule, the cost of one query | Answered by the world-query spike on generated geometry (§ 6.6, § 17); real level trimeshes (slopes, seams, T-junctions) not yet measured | ADR-0010 | Before Movement's first story |
| 3 | NOT SOURCEABLE: more than one event flush per frame is not covered by `modules/input.md` | Check | ADR-0009 | Before Input's first story |
| 4 | NOT SOURCEABLE: the printed letter of a physical key is not covered by `modules/input.md` | Check in 4.7.2 | ADR-0009 | Same |
| 5 | NOT SOURCEABLE: `use_accumulated_input` and its default are not covered by `modules/input.md` | Check | ADR-0009 | Same |
| 6 | NOT SOURCEABLE: background loading with progress (`ResourceLoader.load_threaded_*`) is not covered by the reference | Spike | ADR-0008 | Before 3's first story |
| 7 | `AnimationPlayer` manual callback and `Tween.custom_step` exist in 4.7.2 (LP probe); their behaviour under our clocks needs a check, not a spike | Check | ADR-0014 | Before the first figure animation |
| 8 | `AudioEffectHardLimiter` in 4.7.2 | Answered by the sound-voice spike (MEASURED): it exists; at `ceiling_db` -1 on Master four in-phase voices peaked at -1.00 dB | none | Closed 2026-12-12 |
| 9 | NOT SOURCEABLE: holding and resuming one sound at its place with a fade (`stream_paused` with a volume ramp) is not covered by `modules/audio.md` | Check | ADR-0012 | Same |
| 10 | NOT SOURCEABLE: export of `.json` files under `res://` is not covered by the reference | Export smoke | ADR-0007 | First export |
| 11 | NOT SOURCEABLE: one focus over 4.6's split mouse/keyboard focus; the reference names the split, not how to unify it | Spike | ADR-0011 | Before the kit's focus story |
| 12 | NOT SOURCEABLE: fractional interface scale with a native-resolution `CanvasLayer` over a 540-line `SubViewport` is not covered by `modules/ui.md` | Spike | ADR-0011 | Same |
| 13 | NOT SOURCEABLE: `NavigationServer3D` maps per agent size, baked offline per cell, beyond `query_path` | Check | ADR-0010 | Before Creature behaviour's path story |
| 14 | No reference machine; every budget is advisory | Decision | Owner, via ADR-0013 | Before Milestone 2's performance gate |
| 15 | How many creatures may think in one place. The creature cap plus the cards with a fade sit under `instance_uniform_max` (ADR-0002, Decision 7), whose real value is measured on the reference machine | Benchmark | ADR-0010, then ADR-0013 | Before ADR-0010 is Accepted |
| 16 | Creature behaviour rule 3: is "timing, then thinks" the intended order inside W2 | GDD reading | Creature behaviour's owner (game-designer) | ADR-0004 |
| 17 | How a figure takes baked light | ADR | ADR-0014 | Before Milestone 3 |
| 18 | Conditions' open question (no scripting page in the reference for data-driven kinds) | Closed here | none | Kinds are data rows read by our code; no script in data |
| 19 | NOT SOURCEABLE: how AccessKit (4.5) learns our own focus when kit Controls take no engine focus is not covered by `modules/ui.md` | Spike | ADR-0011 with system 42's owner | Before the kit's focus story |
| 20 | The panner changes the lean once per mix block (about 11 ms), unsmoothed (MEASURED). Is that heard as zipper noise when the party turns? Needs a real machine and ears. If heard: the 2D player fallback, or split L and R players (INFERRED) | Listening test | ADR-0012, audio owner | Before Sound's first story is closed |
| 21 | `Geometry3D` ray and segment tests for parts' triangles | Moot for parts: parts are engine bodies queried by the engine (TD-S2, § 6.6). Kept only for fallback 1 of § 6.6 | ADR-0010, if the fallback is ever taken | Closed 2026-12-12 |
| 22 | NOT SOURCEABLE: `NOTIFICATION_WM_CLOSE_REQUEST` with `auto_accept_quit` off is not covered by the reference; App records it and Game flow reads it at F0 (§ 6.9) | Check | ADR-0004 | Before closing the game is built |
| 23 | Is "answers run at the next drain point after the step" (§ 7.3) the reading H&P rule 19 and Conditions rule 21 mean | GDD reading | H&P and Conditions owners | ADR-0006 |
| 24 | Mapping the Sound GDD's room figures (rule 14: `wet_db`, `decay_s`, `damping`) to `AudioEffectReverb`'s `wet`, `room_size` and `damping`: `wet` is not a calibrated dB (MEASURED) and its steps are not ramped | Tuning by ear | ADR-0012, audio owner | Before the room-sound story |
| 25 | The panner's law is linear: loudness rises +2.3 dB at a lean of 0.8 (MEASURED). The Sound GDD states the lean value (formula 4) and "never fully to one ear" (rule 13), which the panner meets as written; it states no law for loudness across the field. Keeping loudness level is a gain correction on the player's `volume_db`, which the game can apply. Whether it is wanted is a reading for the Sound GDD's owner | GDD reading | Sound GDD's owner, then ADR-0012 | ADR-0012 |
| 26 | Navigation readiness (TD-R7): does a `NavigationRegion3D` added in a call answer `NavigationServer3D` path queries in that call, or only after the map syncs (and how many frames)? Until measured, creatures treat a cell whose navigation has not answered as closed (§ 6.7) | Check | ADR-0008 and ADR-0010 | Before Creature behaviour's path story |
| 27 | Creature ground-probe cost (LP-S14): rays a frame for 24 awake creatures at `ground_probe_step` spacing, including fast creatures and a long frame; the per-creature cap and what a creature does past it | Benchmark (with row 15's) | ADR-0010, then ADR-0013 | Before ADR-0010 is Accepted |

---

## 20. Decisions a Reviewer May Overrule

Each was made under the owner's standing instruction, or by the coordinator (D1 to D9). One line
each, with its section.

| Decision | Section |
|---|---|
| No autoloads; one composition root in `src/app/`, every node built in code | § 6.1, § 5.1 |
| One FrameLoop of named phases running Callables of one signature | § 6.5, § 13.2 |
| No engine physics body moves by simulation in play; the party's and creatures' cylinders live in the game's registry and are tested by the game's own arithmetic | § 6.6 |
| The engine holds parts as static bodies of their own, made through the physics server at full baked shape and moved only with `body_set_state` in their owner's step; the registry keeps each part's id, RID and transform | § 6.6 |
| Cells are closed to queries until a probe ray answers with the cell's own collider; a behaviour check of the engine runs at every Boot | § 6.6 |
| Signals on owners, no bus; handlers record or defer; one deferrer drained only by FrameLoop | § 7 |
| "The change in hand" read as the step in which the announcement was made | § 7.3 |
| Injected objects are refilled in place, never replaced | § 6.8 |
| Continuous values reach the save store at a collect step, run at a save (F7) and before a place unloads; discrete facts write through | § 6.8, § 5.3 |
| A signal lives on the narrowest base its listeners are typed on | § 6.2, § 13.4 |
| Presentation chance streams are seeded at creation and never reseeded | § 9 |
| JSON for data, options and text; `render.cfg` becomes JSON; no `TranslationServer` | § 8 |
| Chance streams named, cached and reseeded in place; stream positions not saved, so a reload can reroll outcomes (**for the game-designer**) | § 9 |
| Settings moved to Foundation | § 3.3 |
| Hits and Conditions bound to each other's narrow interface at Boot | § 3.3 |
| ADR numbers kept; Input and the interface layer in the Foundation tier | § 15 |
| Frame target proposal 60 fps; creature and query budgets as proposals | § 17 |
| Project's own extended test runner, not gdUnit4 | § 11 |

---

## 21. Review Record

Version 1 was reviewed on 2026-12-12 by the technical director (TD-ARCHITECTURE: REJECT, 6
blocking, 15 advisory) and the lead programmer (LP-FEASIBILITY: CONCERNS, 5 blocking, 9
advisory). Section numbers are unchanged; § 6.8, § 6.9, § 13.1 to § 13.5 and § 21 are new.

| Point | What it asked | What changed, where |
|---|---|---|
| TD B1 | The query spike decides where the loop runs; cell readiness; tests ticking physics; a fallback that keeps rule 24 | Spike made a precondition of ADR-0004 (§ 6.5, § 15, § 19 rows 1 and 2); `run_on_separate_thread` set off (§ 1, § 6.6); readiness rule, closed cells, `place_at` waits (§ 6.6); tests `await physics_frames(n)` (§ 6.6, § 11); fallback 1 over baked triangles added (§ 6.6) |
| TD B2 | Foundation records before code | ADR-0009 and ADR-0011 moved to the Foundation tier; the start rule for Milestone-1 coding stated (§ 15) |
| TD B3 | Deferrer: re-entrant drain, run-now case, scope, holders, order | Rewritten to D4: always queues, only FrameLoop drains at named points, nested calls join the same drain, cap, freed targets, scope defined by H&P rule 19, full list of holders, nine tests (§ 7.3, § 6.5) |
| TD B4 | How state reaches the store; in-place load | Collect step and write-through table, who holds the store, the frame of the snapshot, in-place fill (§ 6.8, § 5.3, § 10.2); ask of ADR-0003 (§ 14.1) |
| TD B5 | Movers as boxes contradict ADR-0001; WorldQuery must include movers | Parts keep their baked collision in the game's registry; `WorldQuery` covers static cells plus parts on every call (§ 6.6, § 13.3); ask of ADR-0001 (§ 14.1) |
| TD B6 | No lean on plain players | § 1 and § 4.3 reworded; three candidates in § 18; ADR-0012 decides after a probe (§ 15, § 19 row 20); removed from § 20's settled list |
| TD A1 | `Text.get`; static `Log` | `Text.line` (§ 8.4, § 13.3); `Log` injected (§ 6.2) |
| TD A2 | `.tscn` children and `_ready`; harness scenes | Every node built in code by App (§ 5.1, § 6.3); harness scenes (§ 6.1) |
| TD A3 | Hits/Conditions cycle; Input and kit calling up | Narrow interfaces bound at Boot, no run-time loop (§ 3.3); Settings in Foundation; only the kit's Presentation half calls Sound (§ 3.1, § 3.3) |
| TD A4 | `ClockView` writable | Getters over fields set by `ClockWriter` (§ 6.4, § 13.3) |
| TD A5 | Signature conflicts | One signature each: `strike -> void`; `WorldQuery.sweep`, `ground_at(at, probe_step, max_drop, out)`; `Hud extends Control` (§ 4, § 13) |
| TD A6 | Listener order not sourced | Pinned by the wiring test; no outcome depends on presentation order (§ 7.2) |
| TD A7 | Particles, AnimationTree, video; shader folder rule | § 6.9 table; `TIME` banned in every shader, so no folder rule is needed |
| TD A8 | Save timing three ways; close request | One slot: F7 of frame N+2 (§ 5.3, § 6.5, § 10.2); close handled by App (§ 10.2, § 19 row 22) |
| TD A9 | Seed range; rerolls | Seed in [0, 2^53); rerolls routed to the game-designer (§ 9, § 20) |
| TD A10 | § 18 readings | Input rule 16 made an amendment for its owner; limiter a ClassDB check (§ 19 row 8); nav border risk in the ask (§ 6.7, § 14.1) |
| TD A11 | AccessKit | § 1 and § 19 row 19 |
| TD A12 | Traceability mismatches | Baseline corrected (six cells); § 2 and § 14.2 recounted: 68 arch alone, 2 shared |
| TD A13 | Area-loading record; figure animation; query budget | ADR-0008 named as the area-loading record with ADR-0003's open item (§ 10.1, § 15); animation moved to ADR-0014; query budget row (§ 17) |
| TD A14 | Cylinder sweeps under Jolt | In the spike's questions; `SweepHit` carries normal; two queries counted (§ 6.6, § 13.5, § 17) |
| TD A15 | Presses while stopped | Dropped, not carried forward (§ 6.5 W1) |
| LP 1 | FrameLoop contract; step signatures; `ClockWriter`; undefined types; HUD | § 13.2 (phases, `add_step`, one step signature), § 13.3, § 13.5 (every type defined or assigned to a record), HUD setup and read-only views (§ 13.4) |
| LP 2 | `Text.get` does not compile; name check | Renamed; § 13.1 rule; every public name and parameter in this document checked against `Object`, `RefCounted`, `Node`, `Resource`, `CanvasItem` and `Control`: renamed `get`, `show`, and `name`, `call` and `log` parameters (`log` shadows the global `log()`, so it is `logger`); a test does the same on code |
| LP 3 | Integration tests cannot run on the runner; three documents disagree; slug mapping | § 11 written against the extended runner (D7); the gdUnit4 lines in `.claude/` files are not this document's to change, noted in § 11.1 for their owner; slug table in § 2 |
| LP 4 | Seeding before the seed exists | Unseeded at Boot, `reseed` in place, cached streams, inclusive bounds (§ 5.1, § 6.8, § 9, § 13.3) |
| LP 5 | Deferrer contradictions | As TD B3 (§ 7.3); no begin/end pair; freed targets; empty-queue check at F6 |
| LP 6 | `Log` global | Injected instance with `NullLog` (§ 6.2, § 13.3) |
| LP 7 | Concrete systems injected | Narrow `@abstract` bases for faked systems (§ 6.2, § 11.2, § 13.4) |
| LP 8 | `WorldQuery` for sweeps and movers; `World3D`; shared `RayHit.none` | `SweepHit` fields, two queries, registry for movers, caller-owned records (§ 6.6, § 13.3, § 13.5); `PhysicsWorldQuery` takes the WorldViewport's `World3D` in `_init` (ADR-0010) |
| LP 9 | Engine processing next to one `_process` | § 6.9 table and greps |
| LP 10 | Data loading detail | `JSON.new().parse`, error text, whole-number rule, ids and duplicates, required files, generated `schema.md` (§ 8) |
| LP 11 | Source tree against rules | `src/app/` outside `src/core/`, exempt from layers; Boot split into stages; `out` records for zero allocation (§ 3.1, § 5.1, § 12). `tests/run.sh` doing `--import` itself is a story, not this document's file |
| LP 12 | `RefCounted` cycles | `teardown()` per module, called by App and tests (§ 6.2) |
| LP 13 | No creature budget | Row added as a proposal; benchmark before ADR-0010 (§ 17, § 15) |
| LP 14 | Smaller items | `ClockWriter` in § 13.3; health `int`, stats `float` (§ 13.4); Settings JSON (§ 8.1); `auto_translate_mode` off (§ 6.9, § 8.4); `project.godot` renderer, stretch and main scene are a story, not a document change |
| World-query spike read in, 2026-12-12 | Settle every sentence that waited on the spike | § 6.6: engine settings (Jolt named, main thread) with a start-up check; measured table; cell probe kept as a guard, a miss fails the load; cells removed by marking not ready then `free()`; moving parts that need engine bodies are server static bodies moved with `body_set_state` (INFERRED); sweep measurements recorded as input to ADR-0010. § 6.5 and § 15: ADR-0004's precondition met, wave 0 keeps the sound probe only. § 11: no await for world queries, one frame for bodies added in `_init`/`_initialize`. § 17: query costs (container CPU). § 18: loop row settled; new row on the party's shape (Movement says rounded ends, Hits says cylinder). § 19 rows 1 and 2 closed or narrowed. § 4.1 and § 13.3 notes updated |
| Ruling R96 and ADR-0002's instance cap, 2026-12-12 | Carry R96 (the party is a plain cylinder) and ADR-0002 Decision 7's `instance_uniform_max` | § 6.6 bodies table and sweep note: the party is a cylinder by R96, citing Hits rule 2's table; § 15 ADR-0010 row: shape settled, engine sweep, skin and edge removal stay its own; § 18: the shape-disagreement row removed, settled by R96; § 15 ADR-0013 row, § 17 (new row) and § 19 row 15: the creature cap plus cards with a fade sit under `instance_uniform_max`, measured on the reference machine |
| Sound-voice spike read in, 2026-12-12 | Read the spike's pick and cautions into the document | § 1 audio row; § 4.3 Sound row and a new paragraph on the voice pool (pick as the working assumption, MEASURED and INFERRED marked, nothing heard by ear, pool made once at Boot and never changed, fallback the 2D player); § 6.3 AudioRoot; § 6.9 `finished` 1 to 2 frames late; § 6.5 and § 13.2 lean and send set once a frame in Sound's present; § 11 capture-rig tests and their drivers; § 15 ADR-0012 row and wave 0 done; § 18 sound row answered; § 19 row 8 closed, row 20 rewritten, rows 24 and 25 added |
| **Second looks, 2026-12-12** | TD-ARCHITECTURE: CONCERNS (S1, S2 blocking for ADR-0005, ADR-0008 and the ADR-0001 amendment; R1 to R8, C1 to C4 advisory). LP-FEASIBILITY: CONCERNS (S1 blocking; S2 to S16 advisory) | Version 3, rows below. Every finding taken as worded except where a row says otherwise |
| TD-S1 | Continuous values lost when a place unloads | Collect runs at a save and before a place unloads: World structure calls Save and load's collect before `area_left` and the unload, in its F0 task (§ 6.8, § 5.3 PLACE CHANGE and LOAD step 0, § 6.5 F0, § 15 ADR-0008, § 20). Placement differs from "before step 4": on LOAD the old place is unloaded (and collected) at step 0, before the store is filled, because a collect after the fill would overwrite the loaded values. Ask (4) of ADR-0003: its line 180 says "only at the collect step just before a save" (§ 14.1) |
| TD-S2, LP-S15 | Parts' collision decided two ways; parts as engine bodies is simpler | One decision: each part is a static body of its own made through the physics server, moved only with `body_set_state` in its owner's step, never kinematic, never a node moved by its transform; the registry keeps bodies' cylinders and each part's id, RID and transform; `WorldQuery` tells a part by RID (§ 6.3, § 6.6, § 10.1, § 13.3 `add_part(part_id, body, xform)`, `move_part`, `part_of`, § 13.5 `PartShape`, § 14.1 ADR-0001 ask 2 in the wording given, § 15 ADR-0010, § 20). § 19 row 21 closed as moot |
| TD-R1 | Start-up check overstated and too weak | Behaviour check in every build at Boot stage 1, in a scratch space; any difference stops Boot by rule 17; settings read kept as a debug message; "only on the main thread; edge-removal normals only under Jolt" (§ 6.6, § 5.1, § 4.1 App) |
| TD-R2 | The cell probe can pass on a neighbour | Passes only on the cell's own collider RID; a miss is Loading's failure path, written down (§ 6.6) |
| TD-R3 | "Queries skip it" cannot be done for engine rays | Mark not ready, move to an out-of-mask layer, `remove_child()` and `free()` in one call with no query between (§ 6.6, § 5.3) |
| TD-R4 | INFERRED label on parts | Timing marked MEASURED (Q2, Q4, Q9); ADR-0010 confirms riding and pushing (§ 6.6) |
| TD-R5 | Pool size from data | `max_voices` + `interface_voices`, read at Boot (§ 4.3, § 5.1, § 6.3) |
| TD-R6 | Late `finished` and the voice budget | Sound reckons a voice's end from stream length and pitch on its own clock (§ 4.3, § 6.9) |
| TD-R7 | Navigation readiness not measured | § 6.7 rule (a cell whose navigation has not answered is closed to paths) and § 19 row 26 |
| TD-R8 | One contact from `get_rest_info` | The slide iterates (about 3); start check once per move; counts in § 13.3 and § 17 (§ 6.6) |
| TD-C1 | Met preconditions not marked | ADR-0003 asks (1) to (3) marked met by Decision 12, ask 3 as system 27's (§ 14.1, § 6.8) |
| TD-C2 | Unlisted spikes | Wave 0b: threaded load (ADR-0008) and § 19 rows 11, 12, 19 (ADR-0011); ADR-0008 may be drafted on the whole-place floor (§ 15, § 10.1) |
| TD-C3 | Placement right | No change |
| TD-C4 | What an ADR-0004 author would guess | (i) `LoadingTask` slices in F0 as a proposal (§ 6.5, § 15); (ii) close request and focus loss rows (§ 6.9; § 19 row 22 moved to ADR-0004); (iii) frame 1 (§ 5.1, § 6.5) |
| LP-S1 | Signals on concrete classes, listeners on bases | Signals moved to `ModeRequests`, `PartyStats`, `StrikeSink`, `ConditionLayer`; `Sound.setup` and `Hud.setup` take `ModeRequests`; rule stated (§ 6.2, § 13.3, § 13.4, § 16 principle 10, § 20); wiring test checks it. `ModeRequests` chosen over a new `ModeAnnouncements` base |
| § 7.3 rules 7 and 8 | The deferrer cannot know the phase; `is_announcing` not declared | `Deferrer.enter_phase(phase)`, FrameLoop only, CI grep (§ 7.3, § 13.2, § 13.3); `is_announcing()` on the bases and every announcing owner, for tests and debug asserts only (§ 7.3, § 13.4). `enter_phase` chosen over LP-S8's `close()`/`open()`: one call per phase also serves the fault text |
| LP-S2 | Unknown phase | One fault, nothing added; F1 comment (§ 13.2) |
| LP-S3 | Who drives FrameLoop in tests | `driven_by_engine` argument (§ 13.2, § 11.1) |
| LP-S4 | `ClockWriter.write` | Accumulates times, increments `frame_index` (§ 13.3) |
| LP-S5 | `TestCase` has no class name | Suites extend the path (§ 11.1) |
| LP-S6 | `world_3d` is null | `find_world_3d()` after the viewport is in the tree; stage 10 order (§ 6.6, § 5.1) |
| LP-S7 | Presentation streams unseeded at Title | Seeded at creation, never reseeded; only `hits` starts unseeded; test (§ 9, § 5.1, § 13.3) |
| LP-S8 | Deferrer test hooks; lambdas | `deferrer()` accessor plus the holders' private field; named methods only, lambda refused with a test (§ 7.3, § 13.2, § 13.3). The lambda part closed by LP-V1 below |
| LP-S9 | Tween, `create_tween`, `TIME` | `pause()` straight after `create_tween()`; greps for `create_tween` and `\bTIME\b` (§ 6.9) |
| LP-S10 | Bus pool and test isolation | Name prefix, `teardown()` by name, "while the game is in play", `bus_count` test (§ 4.3, § 6.2, § 6.8) |
| LP-S11 | Capture rig and `run.sh` | State read-back under `run.sh`; heard-level tests in movie mode under Xvfb, run by hand until a script and workflow step exist (§ 11.3) |
| LP-S12 | Name-check recipe | Recipe in § 11.3; parameter names by CI grep (§ 13.1) |
| LP-S13 | Not-ready cells and enums | Grid walk and border (§ 6.6); `HitKind` and `CellState` enums (§ 13.3, § 13.5) |
| LP-S14 | Sweeps and rays against Q7; probe cost | Three queries per move start, about 3 slide iterations, `ground_at(at, step_up, max_drop, out)`; § 17 recount (140 queries, 0.6 ms) and creature ground-probe row; § 19 row 27 |
| LP-S16 | No seam for a fake in a whole-root test | `Services` record per stage (§ 5.1) |
| **Third looks, 2026-12-12** | TD-ARCHITECTURE: APPROVE (both blocking findings closed, nothing blocks writing ADRs). LP-FEASIBILITY: FEASIBLE (LP-S1 closed; advisories V1 to V6) | Status block; rows below |
| LP-V1 | A lambda passes "object not null, method not empty" | `defer` refuses a null callable, an empty method name, or one beginning with `<`; one fault, nothing queued; test updated (§ 7.3 rule 2, § 13.3) |
| LP-V2 | World structure and Save and load call each other | `CollectStep` base, implemented by Save and load, handed to World structure at Boot (§ 3.3, § 6.2, § 6.8, § 11.2, § 13.5) |
| LP-V3 | `ConditionsView` repeats `ConditionLayer`'s signals | Signals declared once, on `ConditionsView`, the narrowest base every listener is typed on; `ConditionLayer` extends it and adds `lay` (§ 13.4, § 13.5, § 6.2) |
| LP-V4 | A lone box cannot fail the behaviour check | Q7's geometry written into the check (floor, 0.3 m step, cylinder 1 cm up, `get_rest_info` with margin 0.02); every RID freed before stage 10 (§ 6.6, § 5.1) |
| LP-V5 | Order inside F0 | Mode change first, then World structure's loading step (due place change first, then slices); the unload sees the new level; proposal named in ADR-0004's row (§ 6.5, § 13.2, § 15) |
| LP-V6 | `sweep`'s single contact | First contact only; the slide re-sweeps (§ 13.3) |
