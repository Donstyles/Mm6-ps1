# The Folded Kingdom: Master Architecture

## Document Status

| Field | Value |
|---|---|
| Version | 6 |
| Last Updated | 2026-12-13 |
| Status | Versions 2 and 3 (2026-12-12) answered the technical director's and lead programmer's reviews; versions 4 and 5 (2026-12-13) made the document cite the records written then; version 6 (2026-12-13) is amended for ADR-0015, ADR-0017 and ADR-0018, the older records' second passes and the review's rulings 1 to 33 (`docs/architecture/review-rulings-2026-12-13.md`). § 21 gives each change |
| Engine | Godot 4.7.2 (pinned 2026-10-17), GDScript |
| GDDs Covered | All 13 approved GDDs as of commit `3a1929e` (after ruling R91): input-and-bindings, party-movement-and-camera, game-flow, heroes-and-party, hero-actions, hits-damage-and-defence, conditions, creature-behaviour, creature-roster-and-threat-reading, interface-foundation, hud, combat-presentation-and-feedback, sound-playback-and-mix |
| ADRs Referenced | ADR-0001 to ADR-0015, ADR-0017 and ADR-0018: seventeen records; on 2026-12-13 the owner accepted thirteen (ADR-0004 to ADR-0013, ADR-0015, ADR-0017, ADR-0018) and ADR-0001, ADR-0002, ADR-0003 and ADR-0014 stay Proposed; § 15 gives each one's state. Every one is cited here as the source of what it owns. ADR-0016 (localisation) and ADR-0019 (store platform) are not written |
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
the lead programmer probed in 4.7.2 (LP review) are marked "(LP probe)"; the probes are kept in
`prototypes/adr-probes/lp-review/`.

| Domain | Risk | What changed that matters here | How this architecture deals with it |
|---|---|---|---|
| Rendering | HIGH | 4.6 glow before tonemap; 4.7 HDR output, AreaLight3D, CanvasItem lines lose antialiasing; new projects default stretch `canvas_items`/`expand` | ADR-0002 settles the path (Compatibility, own shaders, no WorldEnvironment effects, no StandardMaterial3D). `engine.rendering` stays "Forward+" until ADR-0002's acceptance story sets the method (§ 4.3). The interface draws no antialiased lines it relies on. Stretch is set explicitly (§ 6.3), not left to the default |
| Physics | HIGH | Jolt default since 4.6; 4.7 `WorldBoundaryShape3D` sign flipped under Jolt; SoftBody changes | No physics body moves by simulation in play. The game's own registry holds the party's and creatures' cylinders (§ 6.6). The engine holds only static bodies: loaded cells, and parts made through the physics server and moved with `body_set_state`. No `WorldBoundaryShape3D`, no soft bodies. `physics/3d/run_on_separate_thread` is set off explicitly |
| Input | HIGH | 4.5 SDL3 gamepads; 4.6 mouse focus split from keyboard/gamepad focus; 4.7 `DEVICE_ID_MOUSE`/`DEVICE_ID_KEYBOARD` | Our own action layer over raw `InputEvent`s (ADR-0009, Foundation). Device taken from the event's class and the 4.7 constants, never from `device == 0` |
| UI | HIGH | 4.5 recursive Control disable, FoldableContainer, AccessKit; 4.6 dual focus; 4.7 `Control.offset_transform_*`, `RichTextLabel` image units | Kit pieces take no engine input (§ 6.9); all action comes through Input in F2. One focus is ours. A screen reader follows the engine's focus owner, so while a reader is on the kit mirrors its focus into the engine with hidden focus (ADR-0011 Decision 4; `prototypes/ui-focus-spike/REPORT.md`) |
| Audio | MEDIUM (HIGH for how a lean sounds, which no one has heard yet) | 4.7 `AudioStreamPlayer3D.area_mask` defaults to 0; `AudioEffectSpectrumAnalyzer.tap_back_pos` removed | Placement arithmetic (distance, lean, wall) is ours. `AudioStreamPlayer` has no pan (MEASURED); ADR-0012 Decision 1 confirms the spike's pick, a pool of voice buses each with a panner (§ 4.3). Every sound figure is a headless measurement; nothing has been heard by ear |
| Navigation | MEDIUM by the reference; HIGH in ADR-0008 and ADR-0010 for what it does not cover | 4.5 dedicated 2D nav server (3D unchanged in the reference) | `NavigationServer3D` path queries only; one map per size class, each path limited to the 3 x 3 cells round the creature (ADR-0010 Decision 12, § 6.7) |
| Scripting | HIGH | 4.5 variadic args, `@abstract`; 4.7 typed-return overrides need an explicit return; packed-array element writes no longer call the setter | `@abstract` for every faked dependency (works in 4.7.2, LP probe). No public name shadows `Object`, `RefCounted`, `Node` or `Resource` (§ 13.1; a redefined `get` is a parse error, LP probe). Every overriding typed function returns explicitly |
| Animation | MEDIUM | none listed for 4.5 to 4.7 that we use | `AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL`, `AnimationPlayer.advance` exist in 4.7.2 (LP probe) and hold animation to our clocks (ADR-0014 Decision 3, § 6.9); no `Tween` is used (ADR-0004, ADR-0011) |
| Tooling | MEDIUM | `--check-only -s` fails on autoload identifiers; fresh clone needs `--import` | No autoloads (§ 6.1), so the parse check stays usable. CI imports first; `tests/run.sh` should import on its own (a story, § 21) |

Low-risk domains used: `JSON`, `FileAccess`, `DirAccess`, `Callable`/signals, `RefCounted`,
`SubViewport`, `CanvasLayer`, `Camera3D`, `DirectionalLight3D`/`OmniLight3D` (as ADR-0002
measured them).

---

## 2. Technical Requirements Baseline (summary)

The full list is `docs/architecture/requirements-baseline.md` (241 requirements). Every ID is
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
| 12 Creature behaviour | Minds, hands, notice meters, turn book, the think ring, paths held; makes and removes the creatures (ADR-0018 Decision 12) | `step_creatures` step (timing, then thinks), the push by parts and the walk in `w4_bodies`; `creature_task()`; `open_source()`, `push_sink()`; `CreaturesView` (Figures' state, ADR-0014); rule-39 announcements | Roster through `CreatureMaker` and `RosterView`; `PartyStats` (makes the `add_creature_bearer` and `remove_creature_bearer` calls); `ConditionLayer` (the roster's immunity grants); `EyePoseSource`; `StrikeSink`; `WorldQuery`, `CylinderWalker`, `PathQueue`, `MoverRegistry`, `BlockReporter`, `Deferrer` | via queries |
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
ADR-0003 7, ADR-0004 40, ADR-0005 5, ADR-0006 8, ADR-0007 12, ADR-0008 6, ADR-0009 20,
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
| PRESENTATION  29 kit pieces . 30 HUD . Figures . 31 Combat presentation .|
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
|               28 Settings (two files, read at Boot; App's handout)       |
+--------------------------------------------------------------------------+
| PLATFORM      frame loop . deferrer . clocks . data catalogue . text .   |
| (no system #) chance . log . world query . mover registry . nav query .  |
|               path queue . frame timer . save file I/O                   |
+--------------------------------------------------------------------------+
| GODOT 4.7.2   SceneTree . Compatibility renderer . Jolt (static queries) |
|               NavigationServer3D . AudioServer . JSON . FileAccess       |
+--------------------------------------------------------------------------+
  src/app/ (composition root) sits beside the stack: exempt, builds all of it.
  29 is split: its rules are Foundation; its kit pieces are drawn in Presentation.
  Only the kit's Presentation half calls Sound (for the kit's cues, rule 41).
  Figures has no system number: ADR-0014 Decision 1 makes it a module of its own.
  The renderer is Compatibility once ADR-0002 is accepted (§ 1).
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
| 28 | Settings | Foundation | `src/settings/` | The options and bindings files, read at Boot, written between frames; App's handout gives owners their options | Provisional (ADR-0015 stands in) |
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
| 28 Settings | Core | Foundation | It is read at Boot before Input and the kit; Input takes its options at stage 6, every other owner through App's handout (TD A3, ruling 24). It depends on nothing above Foundation in code: other systems register their options' schemas with it. |
| 9 Hits | Core (hard dep on 30 HUD) | Feature | The index's dependency on 30 is "showing which hero a blow fell on". In code Hits announces; the HUD listens. No upward call. |
| 29 Interface foundation | Core | Foundation + Presentation | Its text, units and focus rules are used by everything; its pieces are drawn last. It calls `SoundRequests` from its `f2_input` step and its `f6_present` step only (ADR-0004 Decision 2). |
| 2, 3, 4 cycle | Core | Core | Broken by interfaces: 2 asks a `WorldQuery` (filled by 3's loaded cells and mover registry); 4 reads 2's view from a value handed over each frame. |
| 37 Music | Feature | Presentation | It only listens and asks Sound for named sounds. |

Conditions calls Hits, one direct strike per tick (Conditions rule 12). Hits calls nothing on
Conditions: whoever issued a strike lays the condition it carries, from the strike's answer
(Conditions rule 6; ADR-0018 amendment 2026-12-14). Conditions holds a `StrikeSink`
(`@abstract`, one method `strike`), bound once at Boot (`bind_strike_sink`, asserted to run
once). The issuers hold a `ConditionLayer` (`@abstract`, one method `lay` added to
`ConditionsView`'s read side, § 13.4); Hits does not. The calls cannot loop: a tick's strike is
direct and carries no condition, `lay` never strikes, and Hits refuses a strike handed back to
it during a strike. A unit test asserts that refusal (`tests/unit/hits/hits_condition_layer_test.gd`).

World structure (3) and Save and load (27) call each other too: 27 asks 3 for the place tasks of
a load, and 3 asks 27 to collect before a place unloads. **Neither holds the other's concrete
class**: World structure takes a `CollectStep` (ADR-0005) in its `setup`, implemented by Save and
load; Save and load is bound to World structure's `PlaceTasks` adapter by `bind_places`
(ADR-0005 Decision 9 stage 10, ADR-0008 Key Interfaces). `collect()` only runs each
`SaveWriter.write_to(store)` in order and never loads or unloads, so the calls cannot loop.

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
| `src/app/` (Node, exempt) | The composition root; Boot stages and the `Services` record (ADR-0005 Decision 9); the wiring (ADR-0006 Decision 3); the Boot behaviour check (§ 6.6); the `AppExit` adapter and the closing step `close_if_asked` (ADR-0004 Decision 8, ADR-0005 Decision 10); the start-up failure screen (ADR-0007 Decision 8) | Nothing to game code | Every service | `Node`, `NOTIFICATION_WM_CLOSE_REQUEST` with `auto_accept_quit` off (LOW, ADR-0004 P6) |
| `core/frame` (Node) | The phase list, the drain points | `FrameLoop`, the only `_process` in game code (ADR-0004 Key Interfaces) | `Deferrer`, `ClockSource`, steps registered by App | `_process(delta)` (LOW) |
| `core/frame` | The deferred-call queue | `Deferrer` (ADR-0006 Decision 8, Key Interfaces) | `Log` | none |
| `core/frame` | Step, phase and frame times while on | `FrameTimer`, FrameLoop's optional collaborator, the only reader of machine time (ADR-0013 Decision 7) | none | `Time.get_ticks_usec`, `Engine.get_physics_frames` (LOW) |
| `core/clock` | Nothing (values are Game flow's) | `ClockView`, `ClockWriter` (Game flow only) (ADR-0004 Key Interfaces) | none | none |
| `core/data` | The loaded data, read-only after Boot | `DataCatalog.records(table_id)`, `knobs(file_id)`, `Schema`, `ValidationReport` (ADR-0007 Key Interfaces) | a `DataSource` | `JSON.new().parse`, `get_error_line`, `get_error_message` (LOW) |
| `core/text` | Loaded text tables | `Text.line`, `count_line`, `number`, `load_language(lang, report)`, `language_changed` (ADR-0007 Decision 9) | a `DataSource` (text is not under `assets/data/`), `Log` | none (LOW) |
| `core/chance` | Stream states | `ChanceSource`; `ChanceStreams.play_stream`, `presentation_stream`, `reseed` (ADR-0005 Decision 7) | none | `RandomNumberGenerator` with explicit seed and state (LOW) |
| `core/log` | Log lines and a sink | `Log` instance: `info`, `warn`, `fault` (ADR-0005 Decision 8) | an injected `LogSink` | `print`, `push_error` (LOW) |
| `core/world_query` | Nothing (asks the engine and the registry) | `WorldQuery` (`ray`, `sweep`, `overlap`, `ground_at`, `cell_state`), `CylinderWalker` (ADR-0010 Decisions 2 to 5, Key Interfaces) | the `WorldViewport`'s world (§ 6.6), `MoverRegistry` (to tell a part's RID), cell states, `GroundKinds` | `PhysicsDirectSpaceState3D` rays and shape casts (HIGH; measured safe from `_process` with Jolt on the main thread, § 6.6) |
| `core/world_query` | Bodies' cylinders (party, creatures) and each body's last ground hit; each part's id, body RID and transforms | `MoverRegistry` and its narrow views `PartRegistrar`, `BlockReporter`, `BodyGroundView`, and the one `PartMover` (ADR-0010 Decisions 6 and 8; § 13.3) | written by the owners of bodies in `w4_bodies` (2, 12), parts by their owner (14) | none for bodies (our cylinder arithmetic); parts' bodies moved with `PhysicsServer3D.body_set_state` through `PartMover` (MEASURED timing, § 6.6) |
| `core/nav_query` | The path queue's requests and held answers | `NavQuery.path`, `class_for`; `PathQueue` (ADR-0010 Decisions 12 and 13) | World structure's `NavMaps` (`region_of`), `CellStates` | `NavigationServer3D.query_path` with `included_regions` (MEDIUM; ADR-0010 P10, P11) |

### 4.2 Foundation

| Module | Owns | Exposes | Consumes | Engine APIs (risk) |
|---|---|---|---|---|
| 1 Input (`src/input/`, reader is a Node) | Bindings, contexts' live state, active device, capture, Text entry's key list | `InputActions` and its ten signals, `VibrationRequests`; tests use `ScriptedInputActions` (ADR-0009 Key Interfaces) | `ClockView`, `top_changed` (recorded), `InputOptions` and the saved binding rows from Settings at stage 6 (ADR-0015) | `Node._input`, raw `InputEvent`s as codes, SDL3 pads, vibration (HIGH; ADR-0009) |
| 6 Game flow (`src/flow/`) | Mode stack, phases, pause levels, slow requests, play time, Loading's tasks, the three clocks' values | `ModeRequests` (to each asker with its `ModeAsker`), `ModeChoices` (the interface layer only), `ClockView`, the mode signals and `closing_began` (ADR-0004 Key Interfaces) | Frame time (as `ClockSource`); `AppExit`; Input's focus and controller signals; "party down" | none (pure) |
| 26 World state (`src/persistence/world_state/`) | ADR-0003's field store | ADR-0003's calls; each owner writes through the `FieldWriter` that `register` returns; filled in place on load (§ 6.8) | none | ADR-0003's allowed members only |
| 28 Settings (`src/settings/`) | `user://settings.json` and `user://bindings.json` (ruling 22), each with its version and migrations | `OptionsView`, `OptionsEditor` (the options screens' owner only); `options_changed(owner)`; steps `step_settings` and `store_step` (ADR-0015 Key Interfaces) | `settings_options` rows of each owner's `<slug>_options.json`; ADR-0007's `check_text` for the bindings file only and `JsonScan`; its own `OptionsReader` for the options file (rulings 27, 28). Options reach an owner only through App's `OptionsHandout`, which calls the owner's `set_options` (ruling 24) | `FileAccess`, `DirAccess` through `SettingsDisk`; window mode and vsync through `DisplayHost` (LOW) |
| 29 Interface foundation rules (`src/ui/kit/`) | Units, canvas, frames, the one focus, screen stack on display, notices, message line, the one guarded `LineEdit` for Text entry | `KitPiece`, `Focus`, `Screens.define(...) -> ScreenHandle` (open, close and swap are on the handle), `Notices.post` (ADR-0011 Key Interfaces) | `InputActions` and `InputRequests`, `ModeRequests` and `ModeChoices`, `Text`, options through `Kit.set_options` (App's handout) | `Control`, `CanvasLayer`; no `Window.content_scale_*`: the kit scales its own units (HIGH: 4.6 focus; ADR-0011 Decision 2) |

### 4.3 Core

| Module | Owns | Exposes | Consumes | Engine APIs (risk) |
|---|---|---|---|---|
| 7 Heroes and party (`src/party/`) | Hero records, stat catalogue, modifiers, pools, Standing/Down, building step | `PartyStats`, `PartyPools` (`party_pools()`), heroes' `HarmReceivers` (`hero_receivers()`), the `PartyBuildTask` (ADR-0018 Decisions 3, 4, 9); rule-19 announcements; `end_frame` step | `Deferrer`, `DataCatalog`, `Log`, the `PartyBuildPart`s of Hits and Conditions | none |
| 2 Party movement (`src/gameplay/movement/`) | Party body position, facing, fall, push, safe ground; the party view's values in its `PartyViewKeeper` (ADR-0017) | `w4_bodies` step and `step_view` (last in `f4_stage`); `push_sink()`; `place_at(arrival)`; `view_keeper()`, handed on as `EyePoseSource` (play modules) or `PartyViewSource` (the render bridge, the HUD, App's adapters), and its `ViewLending` (ruling 26); `set_options(ViewOptions)`; `landed` | Input `move`/`look`, `walk_speed`, `WorldQuery` and `CylinderWalker`, `MoverRegistry` (writes the party's cylinder), `BlockReporter`, `ClockView` | via `WorldQuery` only |
| 3 World structure (`src/world/`, `PlaceRoot` is its Node) | The held place, `CellStates`, `NavMaps`, the RID ledger, parts' bodies (entered through `PartRegistrar`), the record `game/world` | `PlaceTasks` (`leave_place_task`, `load_place_task`), arrival points, `LoadedPlace`'s read views `GroundKinds`, `RoomSounds`, `ChunkLightView` and `PlaceRenderView`; announces `place_change_began`, `area_left`, `cell_loaded`, `cell_unloaded`, `place_loaded` (ADR-0008 Key Interfaces) | ADR-0001 baked files through `PlaceFiles`, `WorldState`, `CollectStep` | `ResourceLoader` threaded load, `PhysicsServer3D` and `NavigationServer3D` RIDs freed by hand (MEASURED, ADR-0008 Decision 6) |
| 4 Period rendering (`src/render/`, `RenderBridge` Node) | Shaders, sun, light pool, light masks, global shader values; the one `Camera3D` under the `PartyView` node, written once a frame, last in its F6 step; `MoverFeet`, `ViewKick`, `PictureView`, `InstanceSlots`; the `WarmUpTask` | `present` step; `party_view_node()`, `mover_feet()`, `view_kick()`, `picture_view()`, `warm_up_task()` (ADR-0002 Key Interfaces; ADR-0017 Decisions 5, 6). Set up at stage 10 (b) | `PartyViewSource`, `ViewKnobs`, lights from 31, clocks; the held place through ADR-0008's `PlaceRenderView`, never the world node; `place_loaded` (recorded) | ADR-0002's list (HIGH) |
| 36 Sound (`src/audio/`, Node, the AudioRoot) | Definitions, voices, holds, room sound, the mix, the budget | `SoundRequests` (`play`, `stop`, `place`, `sound_requested`); `present` step; `levels(out)` for tests (ADR-0012 Key Interfaces) | `ClockView`; `top_changed`, focus and `area_left`, recorded (App wires them, ADR-0012 Decision 15); `ListenerView` (App's adapter over `PartyViewSource.shown_pose`); `SoundOptions` through `set_options`; `WorldQuery` for walls; `ChanceSource`; a `VoiceOutput` | Only through `EngineVoiceOutput` and `VoiceBusPool`: `AudioStreamPlayer`, `AudioServer` buses, `AudioEffectPanner`, `AudioEffectReverb`, `AudioEffectHardLimiter` (MEASURED, ADR-0012) |
| 27 Save and load | Slots, the pending save, the collect order | `CollectStep.collect()`; save and load requests | `WorldState`, `SaveFile`, `ModeRequests`, `PlaceTasks`, every saving module's `SaveWriter` in order (ADR-0005 Decision 6) | ADR-0003 |

**Sound** (ADR-0012 owns the detail): who may ask and when is § 6.5's rule (ADR-0004 Decision 2).
Sound touches no engine audio API; it pushes each voice's state to a `VoiceOutput`, and
`VoiceBusPool` makes every bus in code at stage 10 under App's prefix, never changed in play
(Decisions 1 to 4, 8). **Departures ADR-0012 asks of this document, made here**: the limiter and
mono switch sit on Sound's own `<prefix>out` bus, Master keeps no effects, and the pool adds
fade-spare and music voices (Decision 2). Walls are one `MASK_WORLD` ray per start plus at most
`wall_rays_max` rechecks a frame (Decision 10). A caption recorded in frame N is drawn in N+1
(Decision 5). Nothing has been heard by ear (§ 19 rows 20, 24, 25).

**Rendering** (ADR-0002 owns the detail): the foot patch and skirt are for figures only; the
instance-uniform slots are counted by `InstanceSlots` and shared by ADR-0013 Decision 5 (ruling 3);
world textures have mipmaps. The world picture always fills the window, never barred or capped
(Interface foundation rules 3 and 5; ruling 33). The renderer is Compatibility, set by ADR-0002's
acceptance story; until then `project.yaml`'s `engine.rendering` is unchanged.

### 4.4 Feature (designed)

| Module | Owns | Exposes | Consumes | Engine APIs |
|---|---|---|---|---|
| 8 Hero actions | Four hands, remembered press, who is up | `act_hands` step; `HeroHandsView`, `HeroPicks`, `HeroUses`, `cover_source()` (ADR-0018 Decision 10); rule-28 announcements | Input actions, `PartyStats`, `StrikeSink`, Conditions marks, `EyePoseSource` (`bind_view`), `Deferrer` | none |
| 9 Hits | Shots in flight, the account of a blow (last 32) | `StrikeSink.strike(blow) -> void`; `step_shots`, `charge_landings` steps; rule-26 announcements; each strike's reply through its `StrikeIssuer.answered` (ADR-0010 Decision 11) | `HarmReceivers` (App's `Receivers` router over heroes and creatures, ADR-0018 Decision 4), `CoverSource`, `OpenSource`, both `PushSink`s, `WorldQuery`, `MoverRegistry` (`bodies_along`), `ChanceSource` `hits`, `Deferrer` | via `WorldQuery` |
| 10 Conditions | Conditions per bearer, marks | `ConditionLayer.lay(request, out)`; `step_conditions` step; `cure`; `list`; rule-21 announcements | `PartyStats` (modifiers), `PartyPools`, `HarmReceivers`, `StrikeSink` (ticks), `Deferrer`; a `PartyBuildPart` (ADR-0018 Decisions 8, 9) | none |
| 12 Creature behaviour | Minds, hands, notice meters, turn book, the think ring, paths held | `step_creatures` step (timing, then thinks), the push by parts and the walk in `w4_bodies`; `PushSink.push`; rule-39 announcements; the state view Figures reads (ADR-0014) | Roster, `PartyStats` bearers, `StrikeSink`, Conditions marks, `WorldQuery`, `CylinderWalker`, `PathQueue`, `MoverRegistry`, `BlockReporter`, `Deferrer` | via queries |
| 13 Roster | Creatures, kinds, hurt states, standing, the read | `CreatureMaker.make_creature(kind_id, placement, out)` (adapter `creature_maker()`), creatures' `HarmReceivers` (`creature_receivers()`), `RosterView` queries, the `step_read` step, last in `w4_bodies` (ADR-0018 Decisions 4, 11 to 13); rule-23 announcements | `PartyStats` (reads `max_health`), `WorldQuery`, `MoverRegistry`, `EyePoseSource`, `ClockView`, `DataCatalog`, `Deferrer` | via `WorldQuery` |

### 4.5 Presentation (designed)

| Module | Owns | Exposes | Consumes | Engine APIs |
|---|---|---|---|---|
| 30 HUD (`Hud extends KitPiece`, under the kit's OverWorld) | Drawn pieces only (no figure of its own, rule 2) | `present` step; `describe(out)` for tests (rule 40) | Announcements of 7, 8, 9, 10, 13 (recorded, never answered); the owners' read-only views; `PartyViewSource` (the aim mark only while `at_eyes()`, ruling 18); its options, `aim_mark` among them, through `set_options` (ruling 24); `KitLayers`; `Text`; `SoundRequests`. No `Kit`, no `ModeRequests` (ADR-0011 Decision 7) | kit pieces |
| Figures (`src/presentation/figures/`, Node3D; no system number) | Every creature's and townsperson's figure: its nodes, pose, shown light, shadow copy, foot patch and skirt (ADR-0014 Decision 1) | `present` step; `figures_task` (a `LoadingTask`); `FigureLightView` (shown light and footfalls) | `FigureStateSource`, `GroundLightSource` and `FigureEyeSource` (App's adapters: the last ground hit from ADR-0010's `BodyGroundView`; the eye point is `PartyViewSource.shown_pose().origin`), `InstanceSlots`, `MoverFeet`, `ClockView`; `area_left` only, recorded, wired by App. Figures casts no ray of its own: the source's rare ray, for a figure with no ground hit kept, goes through `WorldQuery.ground_at` | Manual `AnimationPlayer` and `Skeleton3D` modifier mode, `set_instance_shader_parameter` (HIGH: post-cutoff, ADR-0014 P4, P6) |
| 31 Combat presentation (Node; its marks are kit pieces under `Marks`) | Effect pieces (at most 96), fx lights' strengths (at most `fx_lights_max`), slowed-moment requests | `present` step | Announcements of 7, 8, 9, 10, 12, 13; `FigureLightView` (cards' light, footfalls); `SoundRequests`; `ModeRequests.slow`; `VibrationRequests.vibrate`; `ViewKick` (written every frame), `PictureView`, `EyePoseSource`, `InstanceSlots`; `FeedbackOptions` through `set_options` | Pooled `MeshInstance3D` (LOW), `OmniLight3D` via the bridge |

The HUD, Figures and Combat presentation **read and never write**: they hold play owners only through
read-only query interfaces, record announcements into their own state when emitted, and draw
in F6.

---

## 5. Data Flow

### 5.1 Boot to the first frame of play (initialisation order)

**Source: ADR-0005 Decision 9** (stages and the `Services` record), ADR-0004 Decisions 4 and 5
(launch, frame 1), ADR-0007 Decision 8 (a stop at start). `App._ready()` runs `BootStages` into
one `Services` record; a stage builds a field only if it is still null, and a whole-game test may
pre-fill the fields typed on a narrow base. Every service Node is created in code by App, never
placed in `app.tscn`, and `setup()` runs before `add_child`. In short:

```
Stage 1  log, AppExit adapter, auto_accept_quit off, clocks, ChanceStreams;
         the physics behaviour check (§ 6.6), every RID of it freed
Stage 2  DataCatalog.load_all; a refused required file stops Boot after stage 3; when Boot
         goes on, the Deferrer, its cap from the core knobs (ADR-0005 D9 and ADR-0006 D8,
         amended 2026-12-13), then the window's min_size from the kit's min_window
         (ADR-0011 D2 rule 6, amended 2026-12-13)
Stage 3  Text.load_language(lang, report) (the failure screen's words)
Stage 4  Settings built; both files loaded (ADR-0015)     Stage 5  Game flow
Stage 6  InputReader; InputSystem with its saved binding rows and InputOptions;
         settings.bind_bindings
Stage 7  WorldState, SaveFile; App registers `chance`; World structure's catalog, cell
         states, nav maps and the LoadedPlace ledger (ADR-0008)
Stage 8  Heroes and party
Stage 9  WorldDisplay and WorldViewport in the tree; MoverRegistry (App takes its
         PartMover), WorldQuery, NavQuery, PathQueue, InstanceSlots; stats registered;
         then roster, receivers, conditions, hits, hero_actions, creatures, movement
         (ADR-0018's order), then the binds; fields registered
Stage 10 (a) file source, ModeAskers, Save and load; (b) the render bridge (PartyView and
         its camera, MoverFeet, ViewKick, PictureView); (c) the voice pool and Sound;
         (d) Figures and Combat presentation, not yet added; (e) World structure adds
         Figures, the party view and the Effects node under PlaceRoot, bind_places; (f) the render bridge
         added, the kit, the HUD; last the OptionsHandout and hand_all() (ruling 21)
Stage 11 Wiring in ADR-0006's order: every connection, place_loaded to the render bridge
         included; wire_figures connects only area_left
Stage 12 FrameLoop.setup (an ADR-0013 FrameTimer, or null), every step in ADR-0004
         Decision 2's order, close_if_asked last
Stage 13 GameFlow.start(&"boot", launch_tasks, &"exploring"): start-up is done
```

**A stop at start** (a required data file refused) stops Boot after stage 3, before frame 1: App shows
its own failure screen with Try again and Quit, never calls `GameFlow.start`, and no FrameLoop
runs. That is Game flow rule 18's offer one step earlier, not rule 17 (ADR-0007 Decision 8).

**Frame 1** (ADR-0004 Decision 5): F0 applies Boot's pending entry and, since start-up is done,
leaves Boot for Title, or in the combat room for Loading with the launch tasks (new-game task:
clear, master seed, reseed; then build party, the place, the creatures, `place_at`,
`figures_task`, `WarmUpTask`; ADR-0008 Decision 4). F1 gives world and stage steps of 0; **the interface clock runs on frame 1**. Nothing
draws from a play stream before the new-game task reseeds it (ADR-0005 Decision 7).

### 5.2 Frame update path

See § 6.5 for the order; this is the data path in one picture:

```
OS events -> InputReader (Node._input appends to a buffer; nothing else)
FrameLoop._process(delta)
  F0  GameFlow.apply_pending -> announcements [drain]; GameFlow.step_loading [drain]
  F1  ClockSource.advance(delta) -> ClockView
  F2  InputSystem.read_input (stamps, Input's signals) -> Kit.step_interface
      -> Settings.step_settings (options_changed -> the handout)              [drain]
  F3  WORLD: W1 Hero actions -> StrikeSink.strike -> PartyPools / Roster / ConditionLayer [drain]
             W2 PathQueue.serve; Creatures (timing, then thinks) -> StrikeSink.strike [drain]
             W3 Conditions (ticks -> StrikeSink.strike)                                [drain]
             W4 parts, party, pushed creatures, parts settle, creatures walk,
                the roster's read [drain]
                -> shots step and resolve [drain] -> landings [drain]
  F4  stage work; Movement.step_view last (the shown pose)                  [drain]
  F5  Heroes and party end_frame -> "party down"? -> Game flow requests Defeat [drain]
  F6  PRESENT: Kit, HUD, Figures, Combat presentation, Music, Sound, RenderBridge
      (camera last) (no drain)
  F7  between frames: Save and load; Settings.store_step; the benchmark's step in
      benchmark builds; close_if_asked
Godot draws the frame
```

### 5.3 Save and load path

**Sources**: ADR-0004 Decision 4 (Loading's two lists: `leave_tasks` run once, `tasks` re-run by
"try again"), ADR-0008 Decisions 4 and 8 (the place tasks and the order collect, `area_left`,
free), ADR-0005 Decision 6 (the collect), ADR-0003 Decision 12 (the read fills the store in place).

```
SAVE   frame N    a screen asks Save and load to save: it records the pending save and
                  asks Game flow for the Saving overlay (Stopped)
       frame N+1  F0 applies Saving; F6 presents the overlay; Godot draws it
       frame N+2  F0..F6 run with the world stopped
                  F7: collect() (writers in order: Game flow, Movement, Hero actions,
                      Conditions, Creature behaviour, Roster, Heroes and party; the three
                      with nothing saved yet have no writer, ADR-0005 Decision 6)
                  F7: SaveFile.write; Save and load asks to leave Saving (applied at N+3)
LOAD   Loading, leave_tasks: leave_place_task(&"")
              tasks: read (fills the store in place) -> reseed -> build party
                     (PartyBuildTask) -> load_place_task(&"") -> creatures ->
                     place_at(saved) -> figures_task -> warm-up    -> Exploring
CROSSING  Loading, leave_tasks: leave_place_task(B)
              tasks: load_place_task(B) -> creatures -> place_at(arrival) ->
                     figures_task -> warm-up
LEAVE A PLACE (LeavePlaceTask, ADR-0008 Decision 4; only a place that was played)
         slice 1  place_change_began(from, to); travellers move their records at the drain
         slice 2  in one call: collect() -> area_left(from) -> free everything held ->
                  WorldState.cell_unloaded per cell (the last unloads the place)
```

On a LOAD the collect writes values the read then replaces; that is harmless and keeps a failed
read from losing them (ADR-0008 Decision 8).

### 5.4 Event and signal communication: see § 7.

---

## 6. The Spine

### 6.1 No autoloads

**Decision: the game has no autoloads** (ADR-0005 Decision 1). The main scene `src/app/app.tscn`
holds only `App`, the composition root, which builds every service once and hands each one, by
constructor or by `setup()`, to whatever needs it. Only `src/app/` and `src/settings/` may reach the
root as a lookup; a ban check enforces it (ADR-0005 Guideline 1).

Why: dependency injection makes every public method unit-testable; `--check-only -s` fails on
autoload identifiers; ADR-0003 requires `WorldState` to be injected; and one frame order needs one
owner of "what runs when", while autoloads each get their own `_process`.

What pays the costs: Boot stages (§ 5.1); a wiring test that builds the whole root and checks every
field and every connection against ADR-0006's catalogue; harness scenes with their own small roots
and fakes (`tests/harness/hud_harness.tscn`, `kit_harness.tscn`, `combat_room_harness.tscn`;
ADR-0008 Decision 12 for a place).

### 6.2 How a system gets its dependencies

**Source: ADR-0005 Decisions 2, 3 and 10.**

| Kind of class | How it receives dependencies |
|---|---|
| `RefCounted` system or service | `_init(...)` with typed parameters; stored in `var`s set once |
| `Node` (reader, views, HUD, sound, place root) | Created in code; `setup(...)` (or `setup_<base>` on a kit piece, ADR-0011) called by its creator **before** `add_child`; it only stores references |
| Pure arithmetic (formulas) | `static func` on a `*_formulas.gd` class; data passed in as arguments |
| Two modules that call each other | Narrow `@abstract` bases handed over once at Boot (§ 3.3): Hits and Conditions by `bind_*`; World structure gets a `CollectStep`; Save and load gets `PlaceTasks` by `bind_places` |
| A second role of one owner | An adapter that holds only Callables of the owner's methods (ADR-0005 Decision 3) |

Rules:
- No root lookup outside `src/app/` and `src/settings/`, no group lookup, no engine singleton for
  our objects, no static mutable state (ADR-0005 Decision 1).
- `Log` is injected like every other service (ADR-0005 Decision 8); no static `Log.` call.
- A capability is an object a module was handed, never a name it may type (ADR-0005 Decision 4):
  `ModeRequests` with its `ModeAsker`, `ModeChoices` only to the interface layer, `FieldWriter` only
  to the module that registered.
- What tests fake is injected by a narrow `@abstract` base (§ 11.2); everything else is the real
  owner built with injected data (§ 8.3).
- Every module with a connection, a stored `Callable`, a bound partner, a queue or engine objects
  outside the tree has `teardown()`, safe twice, emitting nothing. At quit App calls them in reverse
  Boot order from `close_if_asked`, the last `f7_between` step, never from `_exit_tree`; tests call
  them in `after_each` (ADR-0005 Decision 10). The voice pool removes its own buses by name prefix.
- **A signal lives on the narrowest base its listeners are typed on** (ADR-0006 Decision 2). The
  owner inherits it from the base; ADR-0006's catalogue (`src/app/wiring_catalogue.gd`) says which
  base declares which signal.

### 6.3 The scene tree, from title to a place to a fight

**Sources: ADR-0011 Decision 1** (the layers), **ADR-0008 Decision 1** (the place), ADR-0002 Key
Interfaces (`WorldDisplay`, `WorldViewport`, the render bridge), ADR-0014 Decision 1 (Figures),
ADR-0017 Decision 6 (the camera) and ruling 21 (who adds what under `PlaceRoot`).

```
App (Node, app.gd)                    composition root; the only node of app.tscn
 +- FrameLoop (Node)                  the only _process in game code
 +- InputReader (Node)                the only _input; buffers every event (ADR-0009)
 +- WorldDisplay (CanvasLayer 0)      the world SubViewport, sized by code, drawn by a
 |   |                                TextureRect with a linear filter (ADR-0002); stage 9
 |   +- WorldViewport (SubViewport)
 |       +- Lights (Node3D)         LightPool's 8 shadowless omni lights, made once by the
 |       |                        render bridge at stage 10 (b); light 0 is the party's
 |       |                        (ADR-0002 amendment 2026-12-14)
 |       +- PlaceRoot (WorldStructure, Node3D)
 |           +- Place (Node3D)        one at a time; none at Title or before the first load
 |           |   +- Sun, Cells (cell scenes, meshes only), Parts (one picture per part)
 |           +- Figures (Node3D)   one Figure a creature or townsperson, each with its shadow
 |           |                    copy and manual player; Figures draws, 12 and 13 own the
 |           |                    creature, 31 reads the light (ADR-0014); built at stage 10
 |           +- PartyView (Node3D)  made by the render bridge; holds the one Camera3D,
 |           |                    which the render bridge alone writes (ADR-0017)
 |           +- Effects            Combat presentation's node; Figures, PartyView and
 |                                Effects are added by World structure at stage 10 (e)
 +- RenderBridge (Node)               added at stage 10 (f)
 +- InterfaceLayer (CanvasLayer 10, scale 1, window pixels)
 |   +- Kit (KitPiece): OverWorld (Marks, Hud), Screens, Notices
 |   +- Pointer (KitPointer, Node2D)
 +- FailureLayer (CanvasLayer 100)    App's start-up failure screen (ADR-0007 Decision 8)
 +- Sound (Node, the AudioRoot)       one AudioStreamPlayer a voice bus, added by
                                      EngineVoiceOutput (ADR-0012 Decisions 2, 4)
```

Nothing stretches: no stretching container, no engine content scale; the kit scales its own units
(ADR-0011 Decision 2). Cell and part collision are server bodies and navigation regions are server
regions, none of them a node (ADR-0008 Decision 6). All children of App are created in code.

- **Title** (system 35, provisional): Boot then Title; no `Place`; only the interface and sound are
  busy. In the combat room Boot hands straight to Loading (Game flow rule 11).
- **A place** is built whole behind Loading by `LoadPlaceTask` (ADR-0008 Decisions 2 and 4); the
  `Place` node goes under `PlaceRoot` last. Nothing streams during play.
- **A fight** is not a mode (Game flow rule 13) and changes nothing in the tree.

A place change frees one `Place` and adds another, never `change_scene_to_*`, so App and every
service survive.

### 6.4 Modes and clocks: who owns and hands them out

**Source: ADR-0004 Decisions 5, 6 and 9.** Game flow owns the mode stack, phases, pause levels,
slow requests and the values of the three clocks. Game flow holds the only `ClockWriter`, written
once a frame in F1; every other module holds the same read-only `ClockView`. FrameLoop holds Game
flow only as a `ClockSource`.

| Clock | Runs when | Step each frame | Read by |
|---|---|---|---|
| world | level in force is Running | `world_step = min(frame_time, max_world_step) x world_speed x world_running` | 2, 8, 9, 10, 12, 13, 31 (world effects), 36 (world sounds) |
| stage | Running or Staged | `stage_step = min(frame_time, max_world_step) x stage_running` | Defeat watching, 39 staged entrances, 36 (stage sounds) |
| interface | always | `frame_time` (real) | 1, 29, 30, 31 (screen effects), 36 (interface sounds), slow-request timing |

- `frame_time` is the `delta` given to `FrameLoop._process`, real time up to 1.0 s
  (`max_play_step`); the only read of machine time in game code. `Engine.time_scale` stays 1.
- **Physics pins** (ADR-0004 Decision 6): `physics_ticks_per_second = 60` and
  `max_physics_steps_per_frame = 60`, so the engine cuts a delta at the same 1.0 s; a unit test
  reads `project.godot` and checks the ratio. `physics_jitter_fix = 0`; interpolation off.
- `ClockView.world_running()` is formula 2's `world_running` (the world's rules read it);
  `level_in_force()` is the level itself (ADR-0004 Decision 5).
- Mode change: a request is answered at once and applied at F0 of the next frame, one change per
  frame (Game flow rules 8 and 9). Who may ask is a `ModeAsker`; a mode Game flow owns is answered
  through `ModeChoices` (ADR-0004 Decision 9).
- Engine-driven time is held to our clocks by § 6.9.

### 6.5 One frame order

This is the order every GDD citation must fit. Numbers in brackets are GDD rules
(system/rule). `[drain]` marks the drain points of the deferrer (§ 7.3).

```
FRAME N   FrameLoop._process(delta)
F0  GameFlow.apply_pending (ADR-0004 Decision 3): a close request first; then the change
      accepted last frame (on frame 1, Boot's), with rule 20's announcements (6/8, 6/9, 6/20);
      listeners record, answers are deferred                                     [drain]
    GameFlow.step_loading: while Loading is the base mode, the current task does one
      bounded slice (6/18; ADR-0004 Decision 4); a leave task's slice 2 collects, announces
      area_left and frees the place (ADR-0008 Decision 8)                        [drain]
F1  ClockSource.advance(delta): clocks from delta (6/5, 6/6, 6/7);
      slow requests expire on the interface clock
F2  InputSystem.read_input: drain the buffer in arrival order; stamp each press, release
      and cancel with interface_time and an order (1/16); Input's signals (ADR-0009
      Decision 3); focus loss delivered here (ADR-0004 Decision 8)
    Kit.step_interface: interface actions to the focused screen or piece (29/16); screens
      shown; menus act here. Play actions wait for Hero actions in W1
      (mode requests made here take effect at F0 of N+1)
    Settings.step_settings: engine options, then options_changed, heard by App's
      OptionsHandout, which hands the owner its options (ADR-0015 Decision 8)  [drain]
F3  WORLD PHASE: runs every frame; with world_step 0 nothing advances (8/26, 6/14)
  W1 Hero actions: clocks; releases due, in slot order; holds end; recoveries end;
       then the queued presses in Input's delivery order (8/29). Play presses delivered
       while the level in force is not Running are dropped, not carried forward (6/14)
       -> StrikeSink.strike resolves at once, in issue order (9/27)              [drain]
  W2 PathQueue.serve first: up to paths_per_frame_max paths from the queue's head (ADR-0010
       Decision 13); then Creatures, in roster order: tells ending this frame release
       even if broken or killed earlier in the frame (12/3, 12/30-31); recoveries;
       then thinks due this frame (12/2-3)
       -> StrikeSink.strike                                                      [drain]
  W3 Conditions: heroes in slot order, then creatures in roster order; each bearer's
       conditions in the order laid; laid this frame does not count down (10/24)
       -> ticks give StrikeSink.strike (10/12)                                   [drain]
  W4 Bodies, in ADR-0010 Decision 6's order: the parts' owner moves its parts; Movement
       (2/24); creatures pushed by parts; the owner settles blocked parts; creatures walk
       (12/36-37). Each writes its cylinders to the MoverRegistry. Roster.step_read
       last: the read, at most one MASK_WORLD ray a candidate (ADR-0018 Decision 13) [drain]
       -> Hits step_shots: shots step and resolve (9/8, 9/27)                    [drain]
       -> Hits charge_landings: fall and return harm (9/23, 2/11)                [drain]
F4  STAGE PHASE (stage_step): Defeat Watching count (6/11b), staged performers (39);
      Movement.step_view last: the return and the shown pose (ADR-0017 Decision 8) [drain]
F5  Heroes and party end_frame: count who is Standing; "party down" once (7/10)
      always, even with the world stopped, after every call of the frame
      -> Game flow (listener) defers request(Defeat) (6/11b), drained here, applied at
         F0 of N+1                                                               [drain]
F6  PRESENT (no state changes in play systems; defer() here is an error):
      Kit.present, then HUD present (30/3: after every announcement of the frame)
      Figures present (ADR-0014): poses, instance uniforms, then MoverFeet.write
        (ADR-0002) once
      Combat presentation present (31/3); may call ModeRequests.slow (31/48), effective
        N+1, and VibrationRequests.vibrate
      Music (37, when written); Sound present, the last presentation step, so a sound asked
        for in F6 starts this frame
      RenderBridge present (light strengths and masks, global times; the camera last,
        the shown pose plus this frame's kick, ADR-0017 Decision 6)
F7  BETWEEN FRAMES: a module only records (and writes to disk): Save and load when a save is
      due (§ 5.3); Settings.store_step writes a dirty file (ADR-0015 Decision 7); in
      benchmark builds the benchmark's step; App.close_if_asked last (ruling 16)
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
- **F0's order** (ADR-0004 Decision 3): the change is applied before any slice, so a leave
  task's collect sees this frame's level (Loading in force, the world stopped), and the drain
  between `apply_pending` and `step_loading` keeps an answer from running against a world a
  slice has just refilled. A pending deferred call at `step_loading` is a fault.
- **Who may ask Sound** (ADR-0004 Decision 2): `SoundRequests` is called only from
  `Kit.step_interface` in F2 and from presentation steps in F6 before Sound's step; never from a
  handler or a play system.
- **Frame 1** (ADR-0004 Decision 5): § 5.1.

Open point (§ 19 row 16, ADR-0004 Decision 11): W2 reads "timing, then thinks"; Creature
behaviour's owner decides, and only that step's inner order would move.

### 6.6 Bodies, movers and the world

**Source: ADR-0010** (collision, bodies and navigation; its Key Interfaces govern every
signature). **Decision: no engine physics body moves by simulation in play.** In short:

- **Three collision layers, three masks** (Decision 1): layer 1 cell chunks (deep water's surface
  included), layer 2 parts, layer 3 body-only walls. `MASK_WORLD` (1 | 2) for every ray: sight,
  sound's walls, shots, aim, the read; `MASK_BODY` (1 | 2 | 3) for every body move (`MASK_WORLD` on a part); `MASK_PARTS`
  (2) for a creature's path walk. A part is told by its body's RID, never by layer.
- **`WorldQuery` is the one way to ask the world** (Decision 2): `ray`, `sweep`, `overlap`,
  `ground_at`, `cell_state`, with the start rule for a ray that begins on a surface. A cell that
  is not `QUERYABLE` answers `NOT_LOADED`, a wall to bodies and a hit to rays; in play it is a
  fault path only, since a whole place loads behind Loading.
- **The party is moved by `CylinderWalker` in pieces** (Decisions 3 to 5): parts first, then the
  flat move cut into pieces of at most `ground_probe_step`, each an up cast, a lifted sweep with
  at most 3 slides and a ground ray on the middle line with the gap rule; in the air, an exact
  fall. The same walker moves every pushed, lunging or falling creature.
- **Deep water is closed by a body-only wall** (Decision 7): `deep_water` faces on layer 1 and
  edge walls on layer 3 where the depth passes `wade_depth`, both left out of navigation. Bodies
  stop at the edge; rays pass the walls. Ground kinds are `GroundKind` rows read through
  `GroundKinds` from the face index.
- **Parts push and are blocked** (Decision 6): a part is a server static body on layer 2, moved
  only by its owner through the one `PartMover` (`body_set_state` in the same call). In
  `w4_bodies` the owner moves its parts, Movement carries and is pushed, creatures are pushed,
  every block is told through `BlockReporter`, and the owner puts a blocked part back. No frame
  ends with a body inside a part or a wall.
- **Bodies live in the registry with their own arithmetic** (Decision 8): the party and every
  creature are cylinders in `MoverRegistry` (a 4 m grid), written only by their owners in
  `w4_bodies`; `clip_move`, `bodies_along` and `bodies_near` test them. No body is in the
  engine, so bodies never block rays (Hits rule 11). Each body's last ground hit is kept and read
  through `BodyGroundView` (Figures, ADR-0014).
- **Creatures** (Decision 9): a path walk probes ground per piece with `MASK_PARTS` for a closed
  door; pushes and lunges use the walker; `probe_rays_max` caps a creature's ground rays a frame.
- **Shots, aim and sight** (Decision 10): a shot steps once a frame in `w4_shots`, one `ray` with
  `MASK_WORLD` plus one `bodies_along`, after `w4_bodies`, so it sees parts where they settled.
  Sight, aim, the read and sound's walls are each one `MASK_WORLD` ray.
- **The strike's reply path** (Decision 11; ADR-0006 Decision 11): every issuer hands Hits a
  `StrikeIssuer`; Hits calls `StrikeIssuer.answered` once per strike, and that adapter only
  records. A shot's answer comes in `w4_shots`, and what it lays waits for the issuer's next step.
  A push is `PushSink.push`, applied at the owner's next `w4_bodies` step.

**Engine settings are part of the architecture** (ADR-0010 Decision 15). `project.godot` names Jolt
explicitly (`physics/3d/physics_engine = "Jolt Physics"`; unset, it reads `DEFAULT`, LP probe),
keeps physics on the main thread (`physics/3d/run_on_separate_thread` off), turns on
`physics/jolt_physics_3d/queries/use_enhanced_internal_edge_removal` and
`enable_ray_cast_face_index`, and turns both navigation async iterations off. Every cell and part
shape has `backface_collision` on (ADR-0001 Decision 14). A settings check cannot see which engine
really runs, so **in every build Boot stage 1 runs a behaviour check** in a scratch space never
activated, on the spike's Q7 geometry (LP-V4): a server static floor and a 0.3 m step added shape
first and rayed in the same call (a hit); the cylinder 1 cm up cast along +x into the step, its
contact read with `get_rest_info` at margin 0.02 (normal (-1, 0, 0); without edge removal it
reads the floor's); a ray at the floor carries a `face_index` of 0 or more; the floor freed and
rayed again (a miss). Every RID of the check is freed before stage 9. On any difference Boot stops
before frame 1 on ADR-0007 Decision 8's failure screen, naming the check.

Measured (world-query spike, Jolt, main thread, queries from `_process`; ADR-0008 P1, P2):

| Change made in `_process` | Seen by a ray or shape query |
|---|---|
| Static body (box or trimesh) added, by node or server, shape first | in the same call, at every frame rate tried |
| Server static body moved with `body_set_state(TRANSFORM)` | in the same call |
| `StaticBody3D` node moved by its transform | at the next callback, or in the same call after `force_update_transform()` |
| Kinematic body (`AnimatableBody3D`, server kinematic) moved | only after one physics step; cannot be forced |
| Body removed by `free()`, `remove_child()`, `free_rid`, shape disabled, layer change | in the same call |
| Body removed by `queue_free()` | from the next callback |
| Node freed while its server body lives | the server body stays in the space (ADR-0008 P2): server RIDs are freed by hand |

**When a space exists.** `SubViewport.world_3d` is `null` for a viewport with no world of its own;
`find_world_3d()` returns the world once the viewport is in the tree (LP probe). So Boot stage 9
adds `WorldDisplay` and its `WorldViewport` to the tree first, then builds the registry and
`PhysicsWorldQuery`, which takes the viewport (ADR-0005 Decision 9, LP-S6).

**Cells and places** (ADR-0008 Decisions 4 to 6 own the detail): each chunk's body is built in a
scratch space, moved to the world space, and the cell's probe ray, parts excluded, must hit one of
this cell's bodies within 0.01 m of the baked point before the cell is `QUERYABLE`; a miss fails
the load (`sys.loading.cell_probe_failed`). A place is removed only inside a Loading or at
teardown, in one call: cells `NOT_LOADED`, bodies and regions `free_rid`, parts out of the
registry, `Place` freed with `free()`. `Movement.place_at` runs after `LoadPlaceTask` is `DONE`.
Tests query right after adding a body (§ 11).

Fallbacks, against an engine upgrade breaking the measured behaviour (the Boot check and the cell
probe would catch it): (1) our own queries over the baked triangles of loaded cells and parts;
(2) FrameLoop from `_physics_process` at the display rate, which breaks Movement rule 24 and needs
the owner's word.

### 6.7 Navigation

**Source: ADR-0010 Decisions 12 and 13.** One map per size class (the classes are
`world_nav_classes.json`), every cell's region on it (ADR-0008 Decision 5; ready before Exploring).
Each path is searched only in the 3 x 3 cells round the creature's cell (`included_regions`,
through `NavMaps.region_of`). A goal outside them is not refused: the path to the window's point
nearest it is answered `NEAREST`, and a far goal is walked in legs, the window moving with the
creature. `NavQuery.path` gives four answers: `REACHED`, `NEAREST`, `NONE`, and `NOT_READY` (a wait)
when a square the path touches is not navigation-ready. A path that makes no progress counts as no
path, and the GDD's own rules cover it. Requests go to a first-in first-out `PathQueue`, served
`paths_per_frame_max` a frame first in `w2_creatures`; a queued request is a wait. Ground under a
creature comes from `WorldQuery.ground_at`, not the map; a closed door is a blocked step
(Creature behaviour rule 25).

### 6.8 Injected objects are refilled in place, never replaced

**One principle: an object handed out at Boot lives until quit. When its contents must change
(new game, load, Try again), its state is refilled in place; no holder ever receives a new
instance.** What each owner does on new game, load and "Try again" is ADR-0005 Decision 5's table.

| Object | Refilled by | When |
|---|---|---|
| `ChanceStreams` and every play stream it handed out | `reseed(master_seed)` in place (ADR-0005 Decision 7) | the new-game task; after a load's read; "Try again" (its task list starts with the new-game task) |
| `WorldState` | `SaveFile.read(slot, manifests, store)` fills the store it is given (ADR-0003 Decision 12); `clear()` empties it in place and emits `loaded` | load; new game |
| Heroes and party, Conditions, Roster | their building steps (H&P rule 20, Conditions rule 25) | new game; load; Try again |
| `MoverRegistry`, `CellStates`, the RID ledger | World structure, when a place loads or is freed (ADR-0008 Decision 6) | place change |
| The voice bus pool (§ 4.3) | never refilled; made once at Boot, removed only by `teardown()` | quit; end of a test |
| Movement's `PartyViewKeeper` | back to the eyes, no lease (ADR-0017, ADR-0005 Decision 5) | new game; load; Try again |

**How play state reaches the store** (ADR-0005 Decision 6, ADR-0003). Every write goes through the
per-owner `FieldWriter` that `WorldState.register` returns; a module writes only kinds it
registered, and whole numbers stay whole (ADR-0003's `int` rule).

| Who | Writes | When |
|---|---|---|
| World structure | cell loaded and unloaded; `game/world.place` | holds the store all the time; at `LoadPlaceTask` `DONE` and in the leave task's slice 2 |
| App | `game/chance.master_seed` (kind `chance`, registered at stage 7) | the new-game task only |
| Each owner of a thing that changes place | its record's `place`, by `set_place` (ADR-0008 Decision 9) | write-through, when it moves |
| Roster and creature population (47); 14, 23, 38 (provisional) | one-off facts | write-through, inside the owner's step |
| Game flow, Movement, Conditions, Heroes and party (Hero actions, Creature behaviour and Roster save nothing yet) | continuous values | **at the collect step**: each implements `SaveWriter.write_to(store)` |

The collect runs the writers in the fixed order **Game flow, Movement, Hero actions, Conditions,
Creature behaviour, Roster, Heroes and party**, passing only those that exist. It runs at two
points and nowhere else: before a save, in F7 with the world stopped by Saving; and before a place
unloads, as the first call of the leave task's slice 2, before `area_left` (ADR-0008 Decision 8).
Positions are never written every frame.

### 6.9 Engine processing next to one `_process`

Nothing reaches a play system from outside the phase order. **Sources: ADR-0004 Decisions 7 and 8**
(the full table), ADR-0011 Decisions 3, 8 and 9 (the kit), ADR-0009 Decision 2 (input), ADR-0012
(sound), ADR-0013 Decision 7 (the frame timer), ADR-0014 Decision 3 (figures). In short:

| Engine source | Rule |
|---|---|
| Input events | `InputReader._input` buffers every event and marks it handled; F2 reads the buffer |
| Kit pieces (`Control`) | Take no engine input: `focus_mode` `FOCUS_ACCESSIBILITY` on a piece that takes focus (rule 6), else `FOCUS_NONE`; `MOUSE_FILTER_IGNORE`; `auto_translate_mode` off; no engine signal connected. Every act comes through Input in F2 |
| The guarded `LineEdit` (Text entry) | The one engine field, owned by the kit (ADR-0011 Decision 9). While Text entry is live, InputReader leaves unhandled every key not bound to `confirm` or `back` and not a navigation key (ADR-0009 Decision 2's list), so the field gets IME, caret and paste; its text is read on `confirm` |
| The field's caret timer, tooltips | Allowed: the engine's own GUI timers, interface only, never a rule's timing |
| `NOTIFICATION_ACCESSIBILITY_UPDATE` | A piece only sends its own state to the screen reader (ADR-0011 Decision 8) |
| The audio engine (ADR-0012) | Mixes on its own thread, ramping volume and stepping the pan once a mix block (Decision 1). Sound is `PROCESS_MODE_ALWAYS`, writes players only in its F6 step, and connects no player signal: a voice's end is reckoned on our clock (Decision 8) |
| `AnimationPlayer`, `Skeleton3D` modifiers (ADR-0014) | One player a figure, player and skeleton in manual mode; only `Figures.present` advances or seeks them, from the clocks. No `AnimationTree`. `MoverFeet.write` uploads its image once a frame |
| `Tween` | Not used: ADR-0004 (0f0e88a) removed the kit's helper and the kit makes none (ADR-0011) |
| `Timer`, `SceneTreeTimer`, animated sprites and textures, particles, `RichTextLabel` effects | Not used; a frame or motion is chosen by a step from a clock |
| `call_deferred`, `set_deferred` | Not in `src/` outside `src/core/frame/` and `src/app/`: they run after F7, outside the phases. No `CONNECT_` flag anywhere in `src/` (§ 7.2) |
| `NOTIFICATION_WM_CLOSE_REQUEST` | `auto_accept_quit` off; App's `AppExit` adapter records it; Game flow reads it first in F0 |
| Window focus (`NOTIFICATION_WM_WINDOW_FOCUS_OUT` / `_IN`) | InputReader records it in its buffer; F2 delivers it: held actions released and cancelled, the loss announced; Game flow's answer asks for Pause at F2's drain (ADR-0004 Decision 8) |
| `ResourceLoader` threaded loads | Polled by a `LoadingTask` slice in F0, never awaited (ADR-0008 Decision 7) |
| Shader `TIME` | Not used. Shaders read global uniforms set by the render bridge, each wrapped per use |
| Machine time | Only `FrameTimer` (`frame_timer.gd`) calls `Time.get_ticks_usec`; FrameLoop takes it as `setup`'s optional trailing `timer: FrameTimer = null` (ADR-0004), off by default. Its `last_frame_*` and `mark_usec` readers are called only under `src/benchmark/` and in `src/debug/frame_overlay.gd`, left out of release exports (ADR-0013 Decision 7) |

A CI grep enforces the bans: `func _process` and `func _physics_process` outside
`src/core/frame/`; `_input` outside `src/input/input_reader.gd`; `Time.get_ticks`,
`OS.get_ticks`, `create_timer`, `Timer.new`, `create_tween`, particles, `call_deferred` and
`set_deferred` in `src/` (save the two folders named above, and `Time.get_ticks`
in `frame_timer.gd` alone, ADR-0013's exception); the frame timer's readers outside
`src/benchmark/` and the overlay; ADR-0012's (`AudioServer`, `AudioStreamPlayer` or an
`AudioEffect` named outside `EngineVoiceOutput` and `VoiceBusPool`; a player's signal connected); `\bTIME\b` in
`*.gdshader`, `*.gdshaderinc`, `*.tres` and `*.tscn`, and VisualShader time inputs;
`CONNECT_` anywhere in `src/`; `.drain(` and `.enter_phase(` outside `src/core/frame/`; `grab_focus` outside `Focus`, `KitField`
and App's failure screen.

---

## 7. How Systems Talk

### 7.1 The rule

**Source: ADR-0006** (event architecture). Its **announcement catalogue**, `src/app/wiring_catalogue.gd`
(the source since 2026-12-13; ADR-0006's Appendix points to it), holds every
signal, its base, phase, listeners (record or defer) and what each answer may emit. This document
does not repeat its rows.

| What | How | Example |
|---|---|---|
| A **command** (change state) | A direct call on the owner's method, through the narrow base the caller holds, from a step or a drained answer; never from a handler | `pools.change_health(slot, -6, &"blow", answer)` |
| A **query** | A direct call returning a value or filling an `out` record | `stats.stat_value(bearer, &"haste")` |
| An **announcement** | A typed, past-tense signal on the owner's narrowest base, emitted in a burst | `health_changed(slot, old, new, applied, reason)` |
| An **answer** | `_deferrer.defer(named_method)`; runs at the next drain point | Conditions ending what rule 18 ends when a hero goes Down |

**Decision: no global event bus.** A bus hides who owns a fact and loses the owners' fixed orders.
A handler, named `_on_<signal>`, only **records** into its own module's state or **defers** a named
method; it never commands, asks for a mode, emits or awaits (ADR-0006 Decision 5). Presentation
only records. The calls presentation makes on a play owner's object are in F6 only:
`ModeRequests.slow` (31/48, effective next frame) and `VibrationRequests.vibrate` (ADR-0009, the
motors start inside the call; it changes no play state).

### 7.2 Signal rules

Owned by ADR-0006 Decisions 2 to 6 and 10. The points code meets first:
- Signals live on the narrowest base their listeners are typed on; arguments are built-in types,
  global enums or global `class_name`s, never an inner class or a dictionary.
- **Only App connects**, in `src/app/wiring.gd` at Boot stage 11, with **no flag**
  (`signal.connect(handler)`; `CONNECT_` must not appear in `src/`). No connect after Boot.
- **Listener order is connection order** (ADR-0006 Decision 4, probed); one wiring order, checked
  by the wiring test against the catalogue.
- Each owner emits in its GDD's fixed order, in bursts, after its own state is final (Decision 6).
- The static wire check (Decision 10) and `app_wiring_test.gd` fail a wire the catalogue does not
  list, a type mismatch, or a cycle in the defer graph.

### 7.3 The deferrer

**Source: ADR-0006 Decisions 7 and 8** (the nine rules, decided) and its Key Interfaces. H&P rule 19
and Conditions rule 21 ("the change in hand") are settled there: an answer runs at the drain
FrameLoop makes after the phase of the announcement, never inside the announcing step, and re-reads
every bearer it names before it acts (ruling R97 for the sleeper). The rules in short:
- One `Deferrer`, made at the end of stage 2 (amended 2026-12-13: its cap is data), owned by FrameLoop; each holder keeps it in `_deferrer`.
- `defer` always queues, named methods only: a null callable, an empty method name or a name
  beginning with `<` (a lambda) is refused with one fault, nothing queued; a `bind()` is allowed.
- Only FrameLoop drains, and only FrameLoop calls `enter_phase`; `defer` in `f6_present` or
  `f7_between` is a fault, and a non-empty queue at `f6_present` is a fault.
- FIFO, calls queued during a drain join it.
- **The cap**: a drain past `deferred_calls_max` (1,000) stops, **drops the rest**, faults and emits
  `overflowed`; Game flow treats it as a failed leave task at the next F0, so play cannot go on
  (ADR-0004 Decision 4). What bounds a drain in practice is that the **defer graph is acyclic**,
  checked from the catalogue (one self-edge, `asker_told`, exempt by name).
- `is_announcing()` on each announcing owner, for tests and debug asserts only.

**Holders of the `Deferrer`**: Game flow, Heroes and party, Movement, Hero actions, Hits,
Conditions, Creature behaviour, the roster, World structure, Save and load, and App's data report
notice (ADR-0006 Decision 8, rule 1). Input and presentation do not hold it.

### 7.4 Four flows end to end

**(a) A hero's act: press, hit, HUD and sound**

```
F2  read_input: key down -> action act_1 for slot 2, stamped interface_time and an order
W1  Hero actions reads InputActions' events: hand 2 Ready -> Winding up; reads haste
      signal act_began(slot 2, act)        -> 31 records; HUD records
    ... frames later, W1: release due (slot order)
      StrikeSink.strike(blow): reach test against creature cylinders in the registry
        quality from ChanceSource "hits"; harm formula 5
        HarmReceivers (the roster's) take_harm -> hurt_state_changed / creature_died
        ConditionLayer.lay(...) if the act carries one -> laid / not_laid
        signal strike_resolved(account)    -> 31 records (hit effect, blow sound, edge mark)
        Creature behaviour (rule 10) defers "becomes Hunting"
      signal act_released(slot 2, act, whiffed) after the strike -> 31 records (arc)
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
        HarmReceivers (the heroes') take_harm -> health_changed, band_changed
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
      -> Input records the context, Sound holds world sounds, the view keeper records it,
         HUD shows plates (TopState.plates_wanted, ruling 1)
F4 (N+1 ...) the stage clock counts party_down_hold, 1.5 s
F0 (later) Game flow moves Defeat to its Menu phase -> bare screen (kit)
```

**(d) Entering and leaving a mode (Pause)**

```
F2  read_input: open_system_menu -> system_menu_pressed; Game flow's handler defers a
      named method, which asks for Pause at F2's drain (ADR-0004 Decision 2)
F0 (N+1) apply: stack Exploring | Pause; level Stopped
      announce: what changed -> level changed -> top mode Pause + context + reason
      Input records the context; Sound marks world and stage sounds held (fade hold_fade in
      its present); the kit shows the pause screen in its next step
      F1 of this frame gives world_step = stage_step = 0
F2 (later) the kit in the Pause context: back -> ModeChoices.choose(&"pause", &"resume")
F0 (next) apply: stack Exploring; level Running; announcements in the same order
      the world clock resumes after resume_delay (6/7); sounds resume from their place
```

---

## 8. Data

**Source: ADR-0007** (data, configuration and text). This section keeps the shape in short.

### 8.1 Where tuning knobs live, and in what format

JSON under `res://assets/data/<slug>/<slug>_<name>.json`, with a whole-number `schema` version and
one of two shapes (ADR-0007 Decision 1): a **knobs file** `{"schema": 1, "knobs": {...}}` or a
**table** `{"schema": 1, "rows": [{"id": ...}, ...]}`. Each module's `Schema` is code in its folder
and names its files, which are required, every field's kind, range, unit, owner and bad-value
outcome (Decision 2); a test writes the documented schema from it.

| What | File |
|---|---|
| A system's tuning knobs | `assets/data/<slug>/<slug>_knobs.json` |
| Definitions (acts, kinds of condition, creature kinds, modes, actions, stats, ...) | `assets/data/<slug>/<slug>_<table>.json`; a second owner adds rows with its own file (Decision 2) |
| The deferrer's cap | `deferred_calls_max` (1000) in the core knobs file |
| Rendering knobs | `assets/data/render/render_knobs.json`, a required knobs file; its keys are ADR-0002's Key Interfaces, its schema ADR-0007's |
| Collision, navigation, ground kinds | `world_collision_knobs.json`, `world_nav_classes.json`, `world_ground_kinds.json` under `assets/data/world/` (ADR-0010 Decisions 7, 12, 14) |
| Figures | `figures_kinds.json`, `figures_knobs.json` (ADR-0014 Decision 10) |
| Player options and bindings (28) | `user://settings.json`, read by Settings' own lenient `OptionsReader`; `user://bindings.json`, by `check_text` (ADR-0015 Decisions 1 to 3; ruling 28). Each option is a row of its owner's `<slug>_options.json`, whose row holds its one default (ruling 25) |
| Places | ADR-0001's files (manifests are `Resource`s, not this loader's) |
| Saves | ADR-0003 |

A file id begins with its module's slug and `_` (ADR-0007 Decision 2). Gameplay values are never
written in code. A knob's registry entry names its file and key.

### 8.2 Loading and validation at start

- `DataCatalog.load_all` reads through a `DataSource`, in ADR-0007 Decision 6's order (files, knobs
  in dependency order, tables, references, cross-file checks, records). Every error names the file,
  the key path, what was expected and what was found.
- **Whole numbers** are judged by value, since JSON numbers arrive as `float` (Decision 4).
- **A bad value** (Decision 5): `REFUSE_ROW`, `CLAMP` (right kind only, never a wrong kind),
  `REPORT` (kept, reported; not run in a release build: roster rule 15 is report, not refuse) or
  `REFUSE_FILE`. Duplicate ids: the second row is refused.
- **A refused required file stops Boot before frame 1**: App's own failure screen with Try again
  and Quit, Game flow rule 18's offer one step earlier, not rule 17 (Decision 8; § 5.1).
- **The development Notice** (debug builds only): when anything was refused, held or reported,
  one Notice with the counts goes over the first base mode after Boot (Title, or Loading in the
  combat room), never over Boot or Exploring. App's `data_report_notice.gd` raises it through the
  kit's `Notices.post` from a drain (Decision 8).
- After Boot, records are typed `RefCounted` classes, sealed, in typed read-only arrays:
  `DataCatalog.records(table_id)` and `knobs(file_id)` (Decision 7). Play code never reads a
  dictionary.

### 8.3 How a test injects its own data

Every module takes its definitions as typed records, never a path. Tests build records with
factories, or give `DataCatalog` a `MemoryDataSource` (ADR-0007 Decision 12). No unit test reads
`assets/data/`; one integration test per file checks the shipped data passes its schema.

### 8.4 Text keys

**Source: ADR-0007 Decision 9.** Text tables are JSON at `res://assets/text/<lang>/<group>.json`,
one file per Interface rule 32 group, `{"schema", "language", "group", "entries"}`, each entry
`words` or plural `forms` (rule 33 asks for them) and a `note`. `Text` takes a `DataSource` (text is
not under `assets/data/` and never required; text never stops Boot). `load_language(lang, report)`
loads English, then the language; `line(key, args)` applies rule 34's fallback and logs a miss once;
`count_line` and `number` give rule 33's plural forms and number marks. The engine's
`TranslationServer` is not used; kit pieces set `auto_translate_mode` off. Whether `.json` under
`res://` exports as is stays open until the project's first export (§ 19 row 10).

---

## 9. Random Numbers

**Source: ADR-0005 Decision 7.** Every random number comes from a `ChanceSource` handed to its
user; only `src/core/chance/` uses `RandomNumberGenerator` (ban check).

| Stream | Kind | Owner | GDD |
|---|---|---|---|
| `hits` | play: unseeded until `reseed`, refilled in place | Hits | Hits rule 25 |
| `sound.takes` | presentation: seeded at once from a knobs constant, never reseeded | Sound | Sound rule 15 |
| `hud.idle.1` to `hud.idle.4` | presentation: seed value the slot | HUD | HUD rule 11a |
| `fx` | presentation: a knobs constant | Combat presentation | look only |
| `place.<name>` | bake tool only | ADR-0001 | ADR-0001 |

- `play_stream(stream_name)` and `presentation_stream(stream_name, seed_value)` are two calls, so a
  forgotten seed cannot make a presentation stream that `reseed` moves. Both cache by name.
- A stream's seed is `StableHash.stream_seed(seed_value, stream_name)` (FNV-1a 64; `String.hash()`
  is not promised stable). A draw from an unseeded play stream is a fault.
- The master seed is a kept `int` in [0, 2^53 - 1], field `master_seed` of `game/chance`, written
  by App's `chance` writer in the new-game task.
- **After a load every play stream restarts from the master seed** (the answer in force). Whether
  play should instead resume each stream where it was saved is a question for the game-designer
  (§ 20).
- Tests pass `FixedChance` or a `SeededChance`.

---

## 10. Saving, Loading and Places

### 10.1 How ADR-0001 and ADR-0008 fit the spine

- Tools (`tools/bake_place.gd`, `tools/bake_all.sh`) run headless, outside the frame loop. The
  runtime never runs a place script.
- **A whole place loads behind Loading; nothing streams in play** (ADR-0008 Decision 2). World
  structure hands Loading two tasks through `PlaceTasks`: `LeavePlaceTask` (run once: tell
  travellers, then in one slice collect, `area_left`, free everything by hand) and `LoadPlaceTask`
  (re-run by "try again": threaded requests, then bounded main-thread steps a slice, done when
  every class map has synced). The task lists for new game, load, crossing, the combat room's
  launch and "Try again" are ADR-0008 Decision 4's, each ending "creatures; `place_at`;
  `figures_task`; `WarmUpTask`" so the warm-up sees every figure. The party is built by one
  `PartyBuildTask` (`&"build_party"`, ADR-0018 Decision 9, ruling 30); the creatures by Creature
  behaviour's `creature_task()` (ADR-0018 Decision 12). Launch and "Try again" begin with the
  new-game task (clear, master seed, reseed), so Hits never draws unseeded.
- `area_left` is emitted in F0 in the leave task's slice 2; its answers announce nothing
  (ADR-0008 Decision 8's table).
- Cell collision is cut into chunks by the bake (`PlaceCell.chunks`, `CellChunk` with its own
  ground-kind face table; ADR-0001 Decision 14, ADR-0008 Decision 3). The bake computes light
  first and writes each chunk's `face_light` and the manifest's `shade_light` and derived
  `shadow_keep` (ADR-0001, ADR-0014's asks). Deep water is a `deep_water` surface plus `body_only`
  wall chunks on layer 3 (ADR-0001, ADR-0010 Decision 7). The bake refuses a place with more
  creature placements than `creatures_awake_max` (ADR-0013 Decision 8). Parts go to the engine as
  static bodies of their own, entered through `PartRegistrar` (§ 6.6).
- Read views handed out by World structure: `GroundKinds` (`ground_kind(body, face_index)`, for
  `WorldQuery`) and `RoomSounds` (`room_sound_at(point)`, for Sound through App's `ListenerView`).
- World structure is torn down from App's closing step, never from a place task (ADR-0008
  Decision 6). Streaming in play would be an amendment of ADR-0008 reusing `CellJob`, if its
  Validation 16 check passes (`prototypes/threaded-load-spike/REPORT.md`).

### 10.2 How ADR-0003 fits the spine

- `WorldState` is built by App at stage 7 and never replaced (§ 6.8). Each module that keeps a
  field registers it once and keeps the `FieldWriter` that `register` returns; every store write
  goes through that writer (ADR-0003 Key Interfaces, ADR-0005 Decision 6). `clear()` empties the
  store in place and emits `loaded`.
- Who writes through and who writes at the collect step is § 6.8's table.
- Saving happens at F7 of frame N+2 (§ 5.3): one pass, main thread, after the Saving overlay has
  been drawn, because ADR-0003 measured 119 to 143 ms for a large save.
- A save is refused during Loading; nothing is written on the way out of a closing Loading
  (ADR-0008's assumptions of system 27).

### 10.3 Assumptions about systems 3, 26 and 27 (not yet designed)

ADR-0001 ("What this record assumes of systems 3, 26 and 27") and ADR-0008 (its own table of the
same name) now hold these assumptions; this document adds none. In short: places are a fixed set
baked offline and loaded whole; ground kinds come from the face table and room sounds from the
rooms, both in the manifest; World structure owns `game/world` and holds `WorldState` all the
time; Save and load owns slots, the collect order and its modes; the bake writes light first, then
the chunks with their face light, and deep water's walls (§ 10.1). If those systems' documents say
otherwise, the records change first and this document follows.

---

## 11. Testing Shape

### 11.1 The runner

The project's own runner (`tests/run.sh`, `tests/run_tests.gd`, `tests/support/test_case.gd`) is
kept. gdUnit4 is not used: its repository is refused by the agents' network. The gdUnit4 lines in
`.claude/rules/test-standards.md` and `.claude/docs/coding-standards.md` then disagree with the
project; aligning them is a task for whoever owns those files.

What this document relies on:
- Every suite writes `extends "res://tests/support/test_case.gd"` (the file has no `class_name`).
  A test method may be a coroutine; the runner awaits it.
- **The loop without engine frames** (ADR-0004 Decision 10): `FrameLoop.setup(...,
  driven_by_engine = false)`; `setup` stores the flag and `_ready` applies it; then
  `run_frames(n, frame_time)`. One step alone: a `ClockView` and `ClockWriter`, `write(...)`, call
  the step.
- `await frames(n)` and `await physics_frames(n)` let the tree process and physics step. World
  queries need no await: a body added while the tree runs is queried right after it is added.
  Tests run with `--fixed-fps` and never with the separate physics thread.
- `scene_root` is a node in the tree for one test, freed after it.
- `debug/gdscript/warnings/untyped_declaration` is an error, with `exclude_addons` left on, so an
  untyped declaration is refused at parse outside `addons/` (ADR-0005; ADR-0018's probe
  `prototypes/adr-probes/adr-0018/p2/`).
- **A clean end is proved** by `WeakRef`s, the orphan node count and `AudioServer.bus_count`
  after `teardown()` (ADR-0005 Decision 10). Asks of the runner's owner: fail a run whose output
  holds "ObjectDB instances were leaked" (ADR-0005) or "RID allocations of type" (ADR-0008).

### 11.2 What is faked, and how

**Source: ADR-0005 Decision 3** (the table of narrow bases, their owners, their fakes, and the
rules for a base: no state, every signal and every method a holder uses declared on it, a second
role as an adapter). The fakes live in `tests/support/fakes/`. Among them: `ManualClockSource`,
`ScriptedLoadingTask`, `RecordingModeRequests`, `MemoryDataSource`, `FixedChance`,
`RecordingLogSink`, `RecordingSaveWriter`, `RecordingCollectStep`, `RecordingPlaceTasks`,
`MemoryPlaceFiles`, `FakeWorldQuery`, `FakeNavQuery`, `FakeParty`, `RecordingStrikeSink`,
`RecordingConditionLayer`, `RecordingSoundRequests`, `RecordingVoiceOutput`, `FixedWindowSize`, `FakeReaderState`,
`RecordingHeroPicks`, and `ScriptedInputActions` for Input's readers (ADR-0009 Key Interfaces).
Everything not faked (Roster, `Deferrer`, `DataCatalog`, `WorldState`, `MoverRegistry`) is built for
real with injected data.

### 11.3 Kinds of test

| Kind | What | How | Where |
|---|---|---|---|
| Unit (no tree) | Every formula; every state machine; announcement order per owner; data schemas and load errors; the deferrer's rules; clocks read-only; chance streams; text fallback; name checks; the physics pins | test case, fakes | `tests/unit/<slug>/` |
| Integration (in the tree) | FrameLoop over real modules; the flows of § 7.4; save round trip; collect before a place unloads; shipped data passes schemas; a place through ADR-0008 Decision 12's harness; Sound's lean, send, pool and hold rules read back from the engine under `run.sh`; the wiring test against ADR-0006's catalogue | `scene_root`, `await frames(n)` | `tests/integration/<slug>/` |
| Heard-level sound | An `AudioEffectCapture` reads real levels only in movie mode under Xvfb (`--headless` gave 0 samples); `run.sh` has no Xvfb step, so these are run by hand until one exists | separate script | `tests/integration/sound/heard/` |
| Screenshot evidence | HUD, kit screens, combat presentation, rendering looks | windowed harness and a capture script; retained in `production/qa/evidence/` | evidence only |
| Playtest | Feel | documented playtest | `production/qa/` |

Seams that exist only for tests are part of the design: `describe(out)` on every kit piece (HUD
rule 40, ADR-0011 Decision 8), Sound's request log, Hits' account of a blow, `run_frames`,
`is_announcing()`, `Wiring`'s recorded arguments (ADR-0006 Decision 10).

**The name check** (§ 13.1) is a unit test: for each script in
`ProjectSettings.get_global_class_list()` it compares the script's method, property and signal
lists with `ClassDB`'s lists of its native base and of Object, RefCounted, Node, Resource,
CanvasItem and Control. Parameter names are not in those lists; a CI grep covers them.

---

## 12. Source Tree

Names follow `project.yaml`: files and folders snake_case, classes PascalCase, constants
SCREAMING_SNAKE, signals past tense. One folder per module.

```
src/
  app/              app.tscn, app.gd, boot_stages.gd, services.gd, wiring.gd,
                    data_report_notice.gd, options_handout.gd (composition root, exempt)
  core/             generic only: knows no gameplay type (engine-code rule)
    frame/          frame_loop.gd, deferrer.gd, clock_source.gd, frame_timer.gd (ADR-0013)
    clock/          clock_view.gd, clock_writer.gd
    data/           data_source.gd, res_data_source.gd, data_catalog.gd, schema.gd, ...
    text/           text.gd
    chance/         chance_source.gd, seeded_chance.gd, chance_streams.gd, stable_hash.gd
    log/            log.gd, log_sink.gd, null_log.gd
    world_query/    world_query.gd (@abstract), physics_world_query.gd, cylinder_walker.gd,
                    mover_registry.gd, part_mover.gd, the records         (ADR-0010)
    nav_query/      nav_query.gd (@abstract), server_nav_query.gd, path_queue.gd
  input/            input_reader.gd (Node), input_system.gd, input_actions.gd, bindings.gd,
                    input_code.gd, vibration_requests.gd, ...          (ADR-0009)
  flow/             game_flow.gd, mode_requests.gd, mode_choices.gd, mode_asker.gd,
                    loading_task.gd, ...                                (ADR-0004)
  settings/         settings.gd, options_view.gd, options_editor.gd, options_reader.gd,
                    settings_disk.gd, display_host.gd, migrations/, ...  (ADR-0015)
  party/            heroes_and_party.gd, party_stats.gd, party_pools.gd (@abstract),
                    hero_record.gd, stat_catalogue.gd, modifier.gd, party_formulas.gd
  gameplay/
    movement/  hero_actions/  hits/  conditions/  creatures/  roster/  (ADR-0018)
               movement/ also holds the party view: eye_pose_source.gd,
               party_view_source.gd, party_view_keeper.gd, view_lending.gd, ... (ADR-0017)
    interaction/ spells/ mechanisms/ rest/ ...  (one per Feature system, when designed)
  world/            world_structure.gd (PlaceRoot), world_place_tasks.gd, place_files.gd,
                    place_catalog.gd, cell_states.gd, nav_maps.gd, cell_job.gd,
                    loaded_place.gd, ...  atmosphere/                   (ADR-0008)
  render/           render_bridge.gd (Node), light_pool.gd, mover_feet.gd, instance_slots.gd,
                    view_kick.gd, picture_view.gd, shaders/        (ADR-0002, ADR-0017)
  audio/            sound.gd (Node), sound_requests.gd (@abstract), voice_output.gd,
                    voice_bus_pool.gd, engine_voice_output.gd, ...  music/  (ADR-0012)
  persistence/      world_state/ (ADR-0003), save/ (SaveFile, slots, save_and_load.gd)
  ui/
    kit/            kit_piece.gd, ui_units.gd, ui_formulas.gd, focus.gd, screens.gd,
                    screen_handle.gd, kit_field.gd, kit_pointer.gd, ...  (ADR-0011)
    hud/
    screens/        title/ hero/ map/ conversation/ journal/
  presentation/
    figures/        figures.gd (Node3D), figure.gd, figure_animator.gd, ...  (ADR-0014)
    combat/
  benchmark/        the benchmark's report, facts and calibration       (ADR-0013)
  debug/            frame_overlay.gd (left out of release exports)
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
gameplay code") holds for everything under `src/core/`. Each record's Key Interfaces give
its files' exact names. Hot paths in `src/core/`
do not allocate: `WorldQuery` and `NavQuery` fill records the caller owns and reuses (`out`
parameters), and FrameLoop's phase lists are built once at Boot.

Scenes live beside the script that owns them (`src/ui/hud/hud.tscn`). Data never lives in
`src/`.

---

## 13. API Boundaries

**One source.** Where a record owns an interface, its Key Interfaces section is the signature and
this section only says what the class is for and who holds it. Code blocks remain only for
interfaces no closed record owns yet, each naming the record that will.

### 13.1 Name rule

**No public name (method, property or signal) may shadow or redefine a member of `Object`,
`RefCounted`, `Node` or `Resource`**, nor of `CanvasItem`/`Control` for classes that extend them.
Traps: `get`, `set`, `call`, `free`, `connect`, `emit_signal`, `to_string`, `name`, `show`, `hide`,
`draw`, `changed`, `ready`. Parameters named `name`, `call` or `log` are not used either (hence
`logger`, `blow`, `stat_name`, `sound_name`). A unit test checks members (§ 11.3); a CI grep checks
parameters.

### 13.2 FrameLoop and the clocks

| Class | For, and who holds it | Full interface |
|---|---|---|
| `FrameLoop` (Node) | The only `_process`; runs the phases of § 6.5, calls `enter_phase` and drains; `driven_by_engine` applied in `_ready`; `deferrer()` for the wiring test; `run_frames` for tests. Held by App | ADR-0004 Key Interfaces; the step order is ADR-0004 Decision 2 |
| `ClockSource` | One method, `advance(frame_time)`; Game flow's adapter; `ManualClockSource` in tests | ADR-0004 Key Interfaces |
| `ClockView` | Read-only clocks of this frame, including `level_in_force()` and `world_running()`; held by every module | ADR-0004 Key Interfaces, Decision 5 |
| `ClockWriter` | Game flow only; writes steps, speed, level and `world_running`, adds each step to its time, increments `frame_index` | ADR-0004 Key Interfaces |
| `AppExit` | The close request and the way out; App's adapter; Game flow holds it | ADR-0004 Key Interfaces, Decision 8 |
| `LoadingTask` | One task of a Loading: `begin`, `run_slice`, `abandon`, `failure_text_key` | ADR-0004 Key Interfaces, Decision 4 |

**Every step has one signature: `func(clocks: ClockView) -> void`**; method names vary by phase,
the signature does not.

### 13.3 Platform interfaces

| Class | For, and who holds it | Full interface |
|---|---|---|
| `Deferrer` | Holds answers until FrameLoop drains; `overflowed` | ADR-0006 Key Interfaces, Decision 8 |
| `ChanceSource`, `ChanceStreams`, `SeededChance`, `StableHash` | Named streams, play and presentation | ADR-0005 Key Interfaces, Decision 7 |
| `Log`, `LogSink`, `NullLog` | Injected logging | ADR-0005 Key Interfaces, Decision 8 |
| `DataSource`, `DataCatalog`, `Schema`, `ValidationReport` | Data at Boot | ADR-0007 Key Interfaces |
| `Text` | Text tables, rule 34's fallback, `language_changed` | ADR-0007 Key Interfaces, Decision 9 |
| `Services`, `App` | The composition root's record and stages | ADR-0005 Key Interfaces, Decision 9 |
| `Wiring` | Every connection, at stage 11 | ADR-0006 Key Interfaces, Decision 3 |
| `SaveWriter`, `CollectStep`, `PlaceTasks` | The collect and the place tasks' seam | ADR-0005 Key Interfaces; ADR-0008 for `PlaceTasks`' adapter |
| `PlaceFiles`, `PlaceCatalog`, `CellStates`, `NavMaps`, `GroundKinds`, `RoomSounds` | World structure's parts and read views | ADR-0008 Key Interfaces |

| `WorldQuery`, `PhysicsWorldQuery`, `RayHit`, `SweepHit`, `GroundHit`, `CollisionKnobs` | The one way to ask the world; built at stage 9 (ADR-0005 Decisions 3, 4 and 9) and handed to Movement, Creature behaviour, Hits, Hero actions, Sound and App's `GroundLightSource` | ADR-0010, Key Interfaces |
| `CylinderWalker` | One body's move for one world step; used by Movement and Creature behaviour | ADR-0010, Key Interfaces |
| `MoverRegistry` | Bodies' cylinders, parts' motion, last ground hits; built at stage 9, held as its concrete class | ADR-0010, Key Interfaces |
| `NavQuery`, `ServerNavQuery`, `PathQueue` | Paths in the 3 x 3 window and the queue; built at stage 9; Creature behaviour holds them | ADR-0010, Key Interfaces |

Full interface: ADR-0010, Key Interfaces. Its narrow views, each made once and handed by App at
Boot (ADR-0005 Decisions 3 and 4):

| View | Who holds it |
|---|---|
| `PartRegistrar` | World structure's loader and `free_all` only |
| `BlockReporter` | Movement and the creature push only |
| `BodyGroundView` | App's `GroundLightSource` adapter, for Figures (ADR-0014) |
| `PartMover` | The parts' owner only (14; a test-only owner until it exists); App takes it at stage 9 |
| `StrikeIssuer` | Each issuer's adapter, carried on its `Strike` to Hits |
| `PushSink` | Implemented by Movement and Creature behaviour; Hits calls it |

### 13.4 Owners

| Class | For, and who holds it | Full interface |
|---|---|---|
| `ModeRequests` | Game flow's requests (`request`, `request_loading`, `leave`, `swap`, `next_phase`, `slow`, `top`), each with the asker's `ModeAsker`; signals `mode_changed`, `level_changed`, `top_changed`, `asker_told`, `closing_began` | ADR-0004 Key Interfaces |
| `ModeAsker` | A token per module that may ask, made by App | ADR-0004 Decision 9 |
| `ModeChoices` | The player's choice on a mode Game flow owns; handed only to the interface layer | ADR-0004 Decision 9 |
| `GameFlow` | `_init(...)` at stage 5, `start(boot_mode, launch_tasks, then_mode)` at stage 13; steps `apply_pending`, `step_loading`, `count_stage` | ADR-0004 Key Interfaces |
| `TopState` | The top of the stack, with `base_mode_id`, `notice_kind` and `choices` | ADR-0004 Appendix |
| `InputActions`, `InputSystem`, `InputReader`, `VibrationRequests`, `ScriptedInputActions` | Input; its ten signals in F2 | ADR-0009 Key Interfaces |
| `KitPiece`, `Focus`, `Screens`, `ScreenHandle`, `Notices`, `KitField`, `KitLayers`, `UiUnits` | The interface layer | ADR-0011 Key Interfaces |
| `Hud` | `extends KitPiece`; handed the owners' read-only views, `PartyViewSource`, `KitLayers`, `Text` and `SoundRequests`; no `Kit`, no `ModeRequests` | ADR-0011 Decision 7 |
| `HeroHandsView`, `CreaturesView`, `RosterView`, `PartyBodyView` | Read-only views that carry their owners' signals and `is_announcing()` | ADR-0006 Key Interfaces |

**The play modules' bases are ADR-0018's** (their signals are in ADR-0006's catalogue, `src/app/wiring_catalogue.gd`). This document
restates none of their signatures:

| Base or view | Owner module | Defined by |
|---|---|---|
| `PartyStats`, `PartyPools` (`HeroesAndParty.party_pools()`), `PartyBuildPart`, `PartyBuildTask` | Heroes and party | ADR-0018 Decisions 3, 9 |
| `HarmReceivers` and App's `Receivers` router | Heroes and party, the roster (adapters); App | ADR-0018 Decision 4 |
| `StrikeSink` | Hits | ADR-0018 Decision 5 |
| `CoverSource`, `OpenSource` | Hero actions, Creature behaviour | ADR-0018 Decision 6 |
| `ConditionsView`, `ConditionLayer` | Conditions | ADR-0018 Decisions 8, 9 |
| `HeroHandsView`, `HeroPicks`, `HeroUses` | Hero actions | ADR-0018 Decision 10 |
| `CreaturesView`, `RosterView` | Creature behaviour, the roster | ADR-0018 Decision 11 |
| `CreatureMaker` | The roster | ADR-0018 Decision 12 |
| `EyePoseSource`, `PartyViewSource`, `ViewLending` | Movement | ADR-0017 Decisions 2, 3 |
| `OptionsView`, `OptionsEditor`, `OptionsHandout` | Settings; App | ADR-0015 Decision 8 |

Health and mana are whole numbers (`int`, H&P rules 7 and 8); stats are `float`.

| Class | For, and who holds it | Full interface |
|---|---|---|
| `Sound`, `SoundRequests`, `VoiceOutput`, `VoiceBusPool`, `ListenerView` | Sound (`setup`, `present`, `levels(out)`); `SoundRequests` (`play`, `stop`, `place`) to the kit and presentation; App wires `top_changed`, focus and `area_left`, so Sound is not handed `ModeRequests` | ADR-0012 Key Interfaces |
| `Figures`, `FigureStateSource`, `GroundLightSource`, `FigureEyeSource`, `FigureLightView` | Figures (`setup`, `present`, `figures_task`, `_on_area_left`); the three sources are App's adapters; Combat presentation holds `FigureLightView` | ADR-0014 Key Interfaces |
| `RenderBridge`, `MoverFeet`, `WarmUpTask` | The render bridge's step and the warm-up task; Figures holds `MoverFeet` | ADR-0002 Key Interfaces |
| `FrameTimer` | FrameLoop's optional collaborator; the benchmark and the overlay read it | ADR-0013 Key Interfaces |
| `Settings`, `OptionsHandout`, `SettingsDisk`, `DisplayHost`, `BindingsSource` | Settings; App hands each owner its options through its `set_options` | ADR-0015 Key Interfaces |
| `PartyViewKeeper`, `ViewKick`, `PictureView` | Movement's keeper; the render bridge's kick (written by Combat presentation) and picture view | ADR-0017 Key Interfaces |

### 13.5 Every type named in a signature

| Type | Owning record |
|---|---|
| `BearerId` | here (ADR-0018 keeps it unchanged): a value record (`kind`, `slot`, `creature`), compared with `equals()`, cached per bearer. **Invariant** (ADR-0006 Decision 5): a creature number is never given to a second creature within one place visit, creatures made in play included; the roster's test pins it |
| `RayHit`, `SweepHit`, `GroundHit`, `ClipResult`, `PartMotion`, `BodyKnobs`, `WalkerState`, `WalkEvent`, `CollisionKnobs`, `Strike` (shape fields), `StrikeAnswer` | ADR-0010 (`SweepHit` has no `started_inside`: overlap is asked with `overlap()`) |
| `PartShape` | ADR-0001 (the part's baked collision, handed to the physics server as its own body's shape) |
| `ModeChange`, `TopState`, `RequestAnswer`, `ModeRow`, `FlowTuning`, `LoadingTask`, `ModeAsker` | ADR-0004 |
| `Services`, `SaveWriter`, `CollectStep`, `PlaceTasks`, `LogSink`, `ChanceSource` | ADR-0005 |
| `DataSource`, `DataCatalog`, `Schema`, `RowSpec`, `FieldSpec`, `ValidationReport`, `Text` | ADR-0007 |
| `WorldState`, `SaveFile`, `FieldWriter` | ADR-0003 |
| `PlaceCell`, `CellChunk`, `Placement`, the manifest | ADR-0001 |
| `LeavePlaceTask`, `LoadPlaceTask`, `PlaceFiles`, `CellStates`, `GroundKinds`, `RoomSounds`, `ChunkLightView`, `PlaceRenderView` | ADR-0008 |
| `ActionEvent`, `InputCode`, `LookValue`, `PointerState`, `RebindResult`, `CaptureState` | ADR-0009 |
| `PieceState`, `KitParts`, `ScreenDef`, `ScreenHandle`, `NoticeRequest`, `WindowSize`, `ReaderState`, `HeroPicks` | ADR-0011 |
| `HeroHandsView`, `CreaturesView`, `RosterView`, `PartyBodyView` | ADR-0006 (signals); ADR-0018 (queries and commands) |
| `ModifierChange`, `LayRequest`, `LayAnswer`, `ConditionState`, `BlowAccount`, `Strike`'s harm fields, `Receivers`, `HarmReceivers`, `CoverSource`, `OpenSource`, `PartyBuildPart`, `PartyBuildTask`, `HeroUses`, `CreatureMaker`, `NewCreature`, `HitResult`, `CreatureLook`, `ReadState` | ADR-0018 |
| `EyePoseSource`, `PartyViewSource`, `PartyViewKeeper`, `ViewLending`, `ViewLease`, `ViewKick`, `PictureView`, `ViewKnobs`, `ViewOptions` | ADR-0017 |
| `OptionsView`, `OptionsEditor`, `OptionsReader`, `OptionsHandout`, `SettingsDisk`, `DisplayHost`, `BindingsSource` | ADR-0015 |
| `InstanceSlots` | ADR-0002 |
| `SoundRequest`, `SoundHandle`, `SoundDef`, `SoundAnnouncement`, `VoiceLevel`, `SoundOptions` | ADR-0012 |
| `FigureState`, `FigureKind`, `FiguresKnobs`, `FigureModels`, `GroundLightHit`, `Footfall`, `FeetPatch`, `FeetSkirt`, `FigureEyeSource` | ADR-0014 |
| `MachineFacts`, `BenchmarkReport` | ADR-0013 |

---

## 14. ADR Audit

### 14.1 Existing records

| ADR | State (2026-12-13) | This document's asks of it |
|---|---|---|
| ADR-0001, 0003, 0004, 0005, 0007 | Proposed; reviews closed | Met. ADR-0001 carries ADR-0010's and ADR-0014's asks (light first, `face_light`, deep water, the creature cap) |
| ADR-0006, 0008, 0009, 0011, 0012, 0013, 0014 | Proposed; approved by their technical-director reviews | Met; their asks of this document are made in versions 4 to 6 (§ 21) |
| ADR-0015, 0017, 0018 | Proposed; reviewed by the technical director, confirming look APPROVE | Met in version 6 (§ 4, § 5.1, § 6.5, § 13.4, § 13.5) |
| ADR-0010 | Proposed; review approved at its closing look (2026-12-13), the look's six texts applied | Met (§ 6.6, § 6.7, § 13.3) |
| ADR-0002 | Proposed; revised after the technical director's check (301c9ae). Stays Proposed until a real graphics card is measured and the owner has seen the creature look test | Met: `render_knobs.json`, no shader `TIME` |

Every older record took a second pass on 2026-12-13 for the three new records and the review's
rulings; this document follows them. (2026-12-13, later: the owner accepted thirteen records;
the table above keeps the review states as they stood, and § 15 gives the current status.)
Stories resting on a Proposed record are Blocked until the
owner accepts it (the template's rule).

### 14.2 Traceability (241 provisional TRs)

| Coverage | Rows | Note |
|---|---|---|
| Name an existing ADR (0001 to 0003) | 21 | all Proposed, so none is decided yet |
| Name only existing ADRs | 10 | |
| Name a later ADR (0004 to 0014), now written | 162 | |
| Settled by this document alone ("arch") | 68 | 2 more rows are "arch" plus a record |
| Not covered | 0 | every TR names a record or this document |

178 of 241 rest on records that are still Proposed: coverage is written, not yet accepted
(TD gate check 1).

---

## 15. Required ADRs

Numbers are kept as version 1 gave them, but for the store platform (ADR-0019, ruling 17). Seventeen records are written. **Milestone-1 coding
starts only when ADR-0001, ADR-0003, ADR-0004 to ADR-0009 and ADR-0011 are Accepted, and the
record a story rests on (ADR-0002 for any rendering story).**

| ADR | Title | State (2026-12-13) | Depends on |
|---|---|---|---|
| ADR-0001 | How places are made | Proposed, review closed | 0002 |
| ADR-0002 | Rendering path | Proposed, revised; stays Proposed until a real card is measured and the owner has seen the look test | none |
| ADR-0003 | What a save can identify | Proposed, review closed | 0001 |
| ADR-0004 | Frame order, modes and clocks | Accepted 2026-12-13 by the owner; was Proposed, review closed | the world-query spike |
| ADR-0005 | State management and dependency injection | Accepted 2026-12-13 by the owner; was Proposed, review closed | 0004, 0003 |
| ADR-0006 | Event architecture | Accepted 2026-12-13 by the owner; was Proposed, approved | 0004, 0005 |
| ADR-0007 | Data, configuration and text | Accepted 2026-12-13 by the owner; was Proposed, review closed | 0005 |
| ADR-0008 | Scene management and area loading | Accepted 2026-12-13 by the owner; was Proposed, approved | 0004, 0007, 0001, 0003 |
| ADR-0009 | Input | Accepted 2026-12-13 by the owner; was Proposed, approved | 0004, 0007 |
| ADR-0011 | The interface layer | Accepted 2026-12-13 by the owner; was Proposed, approved | 0004, 0006, 0009, 0002 |
| ADR-0010 | Collision, bodies and navigation | Accepted 2026-12-13 by the owner; was Proposed; review approved at its closing look (2026-12-13) | 0004, 0001, 0008 |
| ADR-0012 | Sound | Accepted 2026-12-13 by the owner; was Proposed, approved | 0004, 0010 |
| ADR-0013 | Performance budgets and the reference machine | Accepted 2026-12-13 by the owner; was Proposed, approved. **Ordering, a departure** (its Status): written alongside ADR-0010, not after its benchmark; it is not Accepted before ADR-0010 carries its Decision 8 numbers | 0002, 0004, 0010 |
| ADR-0014 | Figures: light, shadow and animation | Proposed, approved | 0001, 0002, 0004 to 0008 |
| ADR-0015 | Settings and the options file | Accepted 2026-12-13 by the owner; was Proposed, approved | 0003 to 0007, 0009, 0011 to 0013 |
| ADR-0016 | Localisation pipeline (43) | Not written; when 43 is designed | 0007 |
| ADR-0017 | The party view | Accepted 2026-12-13 by the owner; was Proposed, approved | 0002, 0004 to 0010, 0015 |
| ADR-0018 | The play modules' contracts | Accepted 2026-12-13 by the owner; was Proposed, approved | 0003 to 0008, 0010, 0011, 0013, 0014, 0017 |
| ADR-0019 | Store platform interface (44) | Not written; Full Vision | none |

The GDD requirements each record covers are in `docs/architecture/requirements-baseline.md` and in
each record's "GDD Requirements Addressed".

---

## 16. Architecture Principles

1. **One frame order, one owner.** Only `FrameLoop` has `_process` in game code. Every play
   module is a step it runs in § 6.5's order. Nothing reaches a play system from outside the
   phase order (§ 6.9).
2. **Owners write, others ask.** Each fact has one owning module (only H&P writes a pool; only
   Game flow writes the clocks). Others call its commands from inside a step, or listen.
3. **Time comes from Game flow's clocks.** No machine time outside `FrameLoop` and its `FrameTimer`; no shader
   `TIME`; no engine timer, tween, particle or animation runs on its own time (§ 6.9).
4. **Chance comes from injected sources.**
5. **Answers wait.** A handler records or defers; only FrameLoop drains (§ 7.3, ADR-0006).
6. **Presentation listens and decides nothing.** With slowed moments off, removing 30 and 31
   changes no outcome (Combat presentation rule 2); an integration test runs a recorded fight
   with and without them.
7. **Data outside code; read-only after Boot; refused or clamped by the GDD's rule.**
8. **No autoloads, no service lookup, nothing replaced.** Dependencies come in through `_init`
   or `setup`; injected objects are refilled in place (§ 6.8).
9. **Engine at the edges.** Gameplay modules touch no engine API but through `WorldQuery`,
   `NavQuery`, the `MoverRegistry` and the render bridge, so they run without a tree in unit
   tests.
10. **A signal lives on the narrowest base its listeners are typed on** (ADR-0006 Decision 2).
11. **One source.** A rule or an interface a record owns is written once, in the record; this
   document cites it (§ 13).

The CI greps that enforce 1, 3, 4 and 5 are listed in § 6.9 and § 9.

---

## 17. Performance Budgets

**Source: ADR-0013** (Decision 4's frame budget table, Decision 5's rendering counts, Decision 8's
creature and query counts). In short:
- 60 frames a second on the reference class (ADR-0013 Decision 2), with a floor of 30.
- Times are proposed until the benchmark (Decision 9) runs on the class, and never block; counts
  (draw calls, primitives, creatures, paths, probe rays, figures, shots) block now (Decision 3).
- `project.yaml`'s `performance` block holds the four gate figures, with `enforce: warn`.
- Its rows cover the roster's read, `step_view`, the camera write and Settings' steps, and its
  benchmark includes a settings write (ADR-0013 Decisions 4, 8, 9).

---

## 18. What Cannot Be Built Exactly As Written

| Where | What the GDD says | What the engine gives (per reference, a probe, or not covered) | Proposed reading, and who decides |
|---|---|---|---|
| Input rule 16 | "Every press carries its time, so a system can measure a hold without depending on frame rate" | An `InputEvent` carries no time. Events are read once a frame | Settled by ADR-0009 Decision 3: one stamp per frame and an order inside it; a hold is measured to within one frame. An amendment for the Input GDD's owner |
| Party movement rule 24 with engine physics | No separate fixed step; same ground at 30, 60 and 144 fps | Jolt steps on the physics tick, but with Jolt on the main thread a static body added, removed or moved by the server is seen by a query from `_process` in the same call (world-query spike, MEASURED) | Buildable as written: the registry for bodies, static cells and parts' server static bodies queried from `_process`, the Boot behaviour check (§ 6.6). Fallbacks stay only against an engine upgrade |
| Combat presentation rule 2 ("never what they do or their order on the world clock") | Slowed moments change wall-clock timing only | With a variable `world_step`, a slowed world takes more, smaller steps. Thinks fall on frame boundaries, and Movement is the same only within AC-26's limits | True exactly with `slowed_moments` Off (the sentence the rule tests); with it On, "the same within Movement AC-26's limits and one frame of think timing". A note for the GDD's owner |
| Creature behaviour rule 23 with ADR-0001 | Paths per body size | One map per size class | Met: ADR-0001 Decision 15 bakes one mesh per class; the classes are ADR-0010 Decision 12's (§ 6.7) |
| Sound rules 10, 13 and 14 with formula 4 | A lean for each voice and a room send at each sound's heard level | `AudioStreamPlayer` has volume, pitch and one bus, and no pan (TD B6) | Settled by ADR-0012 Decisions 1 and 2: a pool of voice buses, each with a panner, sending to Room or Dry (MEASURED headless). Still open (§ 19 rows 20, 24, 25): whether the stepped lean is heard, the room figures, the lean's loudness |

Nothing else found in the 13 GDDs is unbuildable; the open questions below are about cost and
engine detail, not about the rules.

---

## 19. Open Questions

NOT SOURCEABLE items are where `docs/engine-reference/godot/` is silent. Each has an owner and a
time.

| # | Question | Kind | Owner | When |
|---|---|---|---|---|
| 1 | Not covered by `modules/physics.md`: when a `StaticBody3D` added in `_process` answers queries under Jolt, and whether that can be forced | Answered by the world-query spike (MEASURED): same call on the main thread; see § 6.6 | none | Closed 2026-12-12 |
| 2 | Not covered by `modules/physics.md`: shape casts against a trimesh, their normals, cylinder against capsule, the cost of one query | Answered on test geometry by the world-query spike and ADR-0010 (Decisions 2, 3, 15; its probes P1 to P11). Real baked places are not yet measured: ADR-0010's Validation 20 | ADR-0010 | Before the first story that runs on a real place |
| 3 to 5 | Event flushes per frame, the printed letter of a physical key, `use_accumulated_input` | Answered by ADR-0009's probes (Decision 2: events flushed once before `_process`; `flush_buffered_events` banned). A non-US printed letter is not yet measured (its Validation 22) | ADR-0009 | Closed 2026-12-13 |
| 6 | Background loading with progress (`ResourceLoader.load_threaded_*`) | Answered by the threaded-load spike (`prototypes/threaded-load-spike/REPORT.md`): a whole place loads behind Loading with threaded requests polled once a slice (ADR-0008 Decisions 2 and 7). Streaming in play waits on ADR-0008's Validation 16 | ADR-0008 | Closed 2026-12-13 |
| 7 | `AnimationPlayer` manual callback under our clocks (exact, ADR-0004 P2) | Answered by ADR-0014 Decision 3 (P4, P6: manual player, `seek` and `advance` from the clocks) | ADR-0014 | Closed 2026-12-13 |
| 8 | `AudioEffectHardLimiter` in 4.7.2 | Answered by the sound-voice spike (MEASURED): it exists; at `ceiling_db` -1 on Master four in-phase voices peaked at -1.00 dB | none | Closed 2026-12-12 |
| 9 | NOT SOURCEABLE: holding and resuming one sound at its place with a fade (`stream_paused` with a volume ramp) is not covered by `modules/audio.md` | Answered by ADR-0012 Decision 6 (MEASURED) | ADR-0012 | Closed 2026-12-13 |
| 10 | Export of `.json` files under `res://`: a release export with the default filter was measured (ADR-0007 Validation 4); the project's own export is not yet made | Export smoke | ADR-0007 | Stays open until the project's first export |
| 11 | One focus over 4.6's split mouse and keyboard focus | Answered (`prototypes/ui-focus-spike/REPORT.md`; ADR-0011 Decision 4) | ADR-0011 | Closed 2026-12-13 |
| 12 | Fractional interface scale over the world picture | Answered (`prototypes/ui-scale-spike/REPORT.md`; ADR-0011 Decision 2: the kit multiplies its own units, the engine scales nothing) | ADR-0011 | Closed 2026-12-13 |
| 13 | NOT SOURCEABLE: `NavigationServer3D` maps per agent size, baked offline per cell, beyond `query_path` | Answered by ADR-0010 Decision 12 (probes P10, P11): one map per class with every region, each path limited by `included_regions` | ADR-0010 | Closed 2026-12-13 |
| 14 | No reference machine; every budget is advisory | Answered in part: ADR-0013 names the reference class; its times stay proposed until the benchmark runs | Owner, via ADR-0013 | Closes when ADR-0013 is accepted |
| 15 | How many creatures may think in one place, and the share of instance uniforms | Settled as counts by ADR-0013 (Decision 8: the creature, path and probe caps; Decision 5: the instance-uniform shares). Its times wait for the benchmark. ADR-0013 was written alongside ADR-0010, not after it (its ordering departure, § 15) | ADR-0013 | Closed as counts 2026-12-13 |
| 16 | Creature behaviour rule 3: is "timing, then thinks" the intended order inside W2 | GDD reading; ADR-0004 Decision 11 states the reading in force | Creature behaviour's owner (game-designer) | Before Creature behaviour's first story |
| 17 | How a figure takes baked light | Answered by ADR-0014 Decision 2 (the ground's baked light under the feet) | ADR-0014 | Closed 2026-12-13 |
| 18 | Conditions' open question (no scripting page in the reference for data-driven kinds) | Closed here | none | Kinds are data rows read by our code; no script in data |
| 19 | How a screen reader learns our focus | Answered (`prototypes/ui-focus-spike/REPORT.md`; ADR-0011 Decisions 4 and 8): the kit mirrors its focus into the engine with hidden focus while a reader is on | ADR-0011 | Closed 2026-12-13 |
| 20 | The panner changes the lean once per mix block (about 11 ms), unsmoothed (MEASURED). Is that heard as zipper noise when the party turns? If heard: the 2D player fallback behind `VoiceOutput` | Listening test (ADR-0012 Validation 18) | ADR-0012, audio owner | Before Sound's first story is closed |
| 21 | `Geometry3D` ray and segment tests for parts' triangles | Moot for parts: parts are engine bodies queried by the engine (TD-S2, § 6.6). Kept only for fallback 1 of § 6.6 | ADR-0010, if the fallback is ever taken | Closed 2026-12-12 |
| 22 | `NOTIFICATION_WM_CLOSE_REQUEST` with `auto_accept_quit` off | Answered by ADR-0004's probes (Decision 8; P5, P6) | ADR-0004 | Closed 2026-12-13 |
| 23 | "The change in hand" in H&P rule 19 and Conditions rule 21 | Settled by ADR-0006 Decision 7 (answers at the drain after the phase; the bearer rule; ruling R97) | ADR-0006 | Closed 2026-12-13 |
| 24 | Mapping the Sound GDD's room figures (rule 14: `wet_db`, `decay_s`, `damping`) to `AudioEffectReverb`'s `wet`, `room_size` and `damping`: `wet` is not a calibrated dB (MEASURED) and its steps are not ramped | Tuning by ear | ADR-0012, audio owner | Before the room-sound story |
| 25 | The panner's law is linear (MEASURED). Keeping loudness level across the lean is ADR-0012's knob `keep_level_across_lean`, default off; whether it is wanted is a reading for the Sound GDD's owner | GDD reading | Sound GDD's owner | Before Sound's first story is closed |
| 26 | Navigation readiness | Answered by the threaded-load spike and ADR-0008 Decision 5: every cell ready before Exploring. A path touching a square not ready answers `NOT_READY`, a wait (ADR-0010 Decision 12) | ADR-0008, ADR-0010 | Closed 2026-12-13 |
| 27 | Creature ground-probe cost (LP-S14): rays a frame for 24 awake creatures, fast creatures and a long frame; the per-creature cap and what a creature does past it | Answered by ADR-0010 Decision 9 (`probe_rays_max`, gap rays counted; past it the move ends at its last probed piece) and ADR-0013 Decision 8 (the count). ADR-0013 was written alongside ADR-0010 (§ 15) | ADR-0010, ADR-0013 | Closed as a count 2026-12-13 |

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
| Signals on owners, no bus; handlers record or defer; one deferrer drained only by FrameLoop (now ADR-0006's) | § 7 |
| Injected objects are refilled in place, never replaced | § 6.8 |
| Continuous values reach the save store at a collect step, run before a save and before a place unloads; discrete facts write through (now ADR-0005's) | § 6.8, § 5.3 |
| `render.cfg` becomes JSON (an ask of ADR-0002) | § 8 |
| **For the game-designer** (ADR-0005 Decision 7): after a load, should play resume each chance stream where it was saved, or restart it from the master seed? In force: restart from the master seed | § 9 |
| Settings moved to Foundation | § 3.3 |
| Hits and Conditions bound to each other's narrow interface at Boot | § 3.3 |
| ADR numbers kept; Input and the interface layer in the Foundation tier | § 15 |
| Frame target 60 fps; creature and query budgets (now ADR-0013's) | § 17 |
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
| LP-S9 | Tween, `create_tween`, `TIME` | No `Tween` is made; the grep for `create_tween` refuses one, and `\bTIME\b` is grepped (§ 6.9) |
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
| **Version 4, 2026-12-13: amended for the closed records** | Make the document true for ADR-0001, 0003 to 0009 and 0011, using each record's asks of this document; one source: cite a record where it owns an interface or a rule | § 1 UI row; § 2 the baseline moved to `docs/architecture/requirements-baseline.md`; § 3.3 the `CollectStep` and `PlaceTasks` pair; § 4 rows for App, core, Input, Game flow, Settings, the kit, World structure, Save and load, HUD, Combat presentation; § 5.1 to § 5.3 from ADR-0005 Decision 9, ADR-0004 Decisions 4 and 5, ADR-0007 Decision 8, ADR-0008 Decisions 4 and 8; § 6.1 to § 6.3 from ADR-0005 and ADR-0011 Decision 1 with ADR-0008 Decision 1; § 6.4 and § 6.5 from ADR-0004 Decisions 2, 3, 5, 6; § 6.6 and § 6.7 from ADR-0001 Decision 14 and ADR-0008 Decisions 3, 5, 6; § 6.8 from ADR-0005 Decision 6 and ADR-0003's `FieldWriter`; § 6.9 from ADR-0004 Decisions 7, 8 and ADR-0011; § 7 cites ADR-0006 and its catalogue; § 8 from ADR-0007; § 9 from ADR-0005 Decision 7; § 10 from ADR-0008; § 11 from ADR-0004 Decision 10 and ADR-0005 Decision 3; § 13 turned into pointers, with code kept only for ADR-0010's future interfaces and the party, strike and condition bases; § 14.1, § 15 states as of 2026-12-13; § 19 rows 3 to 6, 11, 12, 19, 22, 23 and 26 closed; § 20. Not amended for ADR-0002, 0010, 0012, 0013, 0014 |
| **Version 5, 2026-12-13: amended for ADR-0002 (revised), 0010, 0012, 0013, 0014** | Make the document true for the five records and what the older records took from them; add Figures | Status, § 1, § 2, § 3.1, § 4 (Figures row; Sound per ADR-0012 with its two departures; Rendering), § 5.1, § 5.2, § 6.3, § 6.5 (W2, W4, F6), § 6.6 and § 6.7 rewritten from ADR-0010, § 6.9, § 8.1, § 10, § 12, § 13.3 to § 13.5, § 14 to § 17, § 18, § 19 (row 16 stays open), § 20. Tween closed by ADR-0004 (0f0e88a) |
| **Version 6, 2026-12-13: amended for ADR-0015, 0017, 0018, the second passes and rulings 1 to 33** | Make the document true for all seventeen records by citing them | Status; § 1 (navigation risk, LP probes' folder); § 3; § 4 (Settings, Movement and the party view, the render bridge, the play modules, Figures, HUD, Combat presentation); § 5.1 to § 5.3 (ADR-0005 Decision 9, ADR-0004 Decision 2, `PartyBuildTask`); § 6.3; § 6.5; § 6.9 (`CONNECT_`); § 7; § 8.1; § 10.1; § 11.1; § 12; § 13.4 code block replaced by ADR-0018's table; § 13.5; § 14; § 15 (ADR-0019 for the store, ruling 17); § 17; LP-S9 row |
