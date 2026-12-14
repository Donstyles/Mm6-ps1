# Control Manifest

> **Engine**: Godot 4.7.2 (GDScript; Jolt physics). Renderer: Compatibility (`gl_compatibility`), ADR-0002 D1 (Accepted 2026-12-13). `project.godot` and `project.yaml` set it (period rendering story 001, 2026-12-13); a windowed run reports driver `opengl3`.
> **Last Updated**: 2026-12-14
> **Manifest Version**: 2026-12-14.7 (ADR-0010 amendment 2026-12-14 (seventh), place-pipeline story 085: one Required line under "World queries, bodies and navigation (ADR-0010)", the stop rule; earlier: 2026-12-14.6, ADR-0013 amendment 2026-12-14 (d): Decision 4 gains the interval frame (a bounded-rate frame charged to row 14's reserve, judged by S2's 95th percentile); the activity cut moves from named worst frame (i), withdrawn, to interval frame (1), 1.6 ms, in the activity lines and the Performance Budgets rows; earlier: 2026-12-14.5, ADR-0013 amendment 2026-12-14 (c), creature-behaviour story 110 lead ruling 6: an activity job's last frame, the cut, is named worst frame (i) at 1.6 ms, in the activity lines under "Layered places: pieces, visibility and activity (ADR-0020)" and a Performance Budgets row naming the worst frames with a ceiling of their own, (f), (h) and (i); earlier: 2026-12-14.4, ADR-0020 amendments 2026-12-14 (b) and (c), creature-behaviour stories 106, 108 and 109: the creature activity lines under "Layered places: pieces, visibility and activity (ADR-0020)" brought up to date (the sliced recompute and wakes served without a search; the tier cut's five steps; a wake's demotion; the activity step's 0.4 ms in any one frame; the activity knobs' file name corrected to `creatures_activity_knobs.json`); earlier: 2026-12-14.3, ADR-0002 amended 2026-12-14 for one air: the haze line names the one curve and `haze_end`; earlier: 2026-12-14.2, ADR-0003 accepted 2026-12-14: its rules added under "Save store and save file (ADR-0003)", every "Blocked until ADR-0003" lifted, one Test Rules line and one places line (ADR-0001 amendment 2026-12-14 (c), puzzle ids) added; earlier: 2026-12-14.1 (ADR-0020 accepted 2026-12-14: its rules added under "Layered places: pieces, visibility and activity (ADR-0020)", one Performance Budgets row renamed; ADR-0001 accepted 2026-12-14, its blocks lifted; earlier: 2026-12-13.2 (amended the same day after acceptance: the boot epic's rulings, three Required lines, one Forbidden line and two Test Rules lines, marked "boot rulings"; amended again the same day by the technical director: three Required lines from the ADR-0004 and ADR-0005 amendments of 2026-12-13, marked "amendment 2026-12-13"; and again the same day: two Required lines and one Forbidden line from ADR-0011's amendment of 2026-12-13, marked "ADR-0011 amendment 2026-12-13"; version 2026-12-13.2, the same day: ADR-0002 accepted, its rules added under "Rendering (ADR-0002)" and every "Blocked until ADR-0002" lifted; amended the same day by period rendering story 013 under EPIC lead ruling 5: `tests/picture/` in the folder table and one Test Rules line, marked "picture test")))
> **ADRs Covered**: ADR-0002, ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0008, ADR-0009, ADR-0010, ADR-0011, ADR-0012, ADR-0013, ADR-0015, ADR-0017, ADR-0018 (the thirteen Accepted on 2026-12-13, and ADR-0002, Accepted later the same day); ADR-0001 (Accepted 2026-12-14), ADR-0020 (Accepted 2026-12-14) and ADR-0003 (Accepted 2026-12-14)
> **ADRs Left Out**: ADR-0014 (Proposed). No rule here comes from it. ADR-0001 was Accepted on 2026-12-14; its own rules are still to be written into this manifest, and its blocks below are lifted.
> **Status**: Active. Regenerate with `/create-control-manifest update` when an ADR changes status or is revised.
> **Review**: TD-MANIFEST CONCERNS on 2026-12-13 (F1 to F5); regenerate after they are taken.

This is the flat sheet of rules for anyone writing code in `src/` or `tests/`. Each rule cites
its record and Decision (`D3`) or Implementation Guideline (`G3`). The record is the authority;
when a line here and its record differ, the record wins and this sheet is regenerated.
`docs/architecture/architecture.md` and `docs/registry/architecture.yaml` were used only where they
agree with an Accepted record.

**Blocked** marks work that rests on a Proposed record. Do not build it, and do not write a story
for it, until that record is accepted. The full list is in "Blocked Until Accepted" near the end.

---

## Source Folder Layout

One folder per module; files and folders snake_case. Each record's Key Interfaces give exact file names.

| Folder | Holds | Source |
|---|---|---|
| `src/app/` | `app.tscn` (the main scene, App only), `app.gd`, `boot_stages.gd`, `services.gd`, `wiring.gd`, `options_handout.gd`: the composition root | ADR-0005 D1, D9; ADR-0006 D3 |
| `src/core/frame/` | `frame_loop.gd`, `deferrer.gd`, `clock_source.gd`, `frame_timer.gd` | ADR-0004 D1; ADR-0006 D8; ADR-0013 D7 |
| `src/core/clock/` | `clock_view.gd`, `clock_writer.gd` | ADR-0004 D5 |
| `src/core/data/`, `src/core/text/` | data loading, schemas, the catalog; `text.gd` | ADR-0007 D2, D3, D9 |
| `src/core/chance/` | `chance_source.gd`, `seeded_chance.gd`, `chance_streams.gd`, `stable_hash.gd` | ADR-0005 D7 |
| `src/core/log/` | `log.gd`, `log_sink.gd`, `null_log.gd` | ADR-0005 D8 |
| `src/core/world_query/`, `src/core/nav_query/` | `WorldQuery`, `CylinderWalker`, `MoverRegistry`, `PartMover`; `NavQuery`, `PathQueue` | ADR-0010 D2, D12, D13 |
| `src/flow/` | Game flow, mode stack, `LoadingTask`, `ModeAsker`, `ModeRequests`, `ModeChoices` | ADR-0004 D4, D9 |
| `src/input/` | `InputReader` (the only `_input`), `InputSystem`, bindings, vibration | ADR-0009 D2, G1 |
| `src/settings/` (+ `migrations/`) | Settings, `OptionsReader`, `SettingsDisk`, `DisplayHost` | ADR-0015 D1, D5, G1 |
| `src/party/` | Heroes and party: `heroes_and_party.gd`, `party_stats.gd`, `party_pools.gd`, `party_formulas.gd`, `party_rules.gd` | ADR-0018 Key Interfaces |
| `src/gameplay/movement/`, `hero_actions/`, `hits/`, `conditions/`, `creatures/`, `roster/` | the play modules; `movement/` also holds the party view (`eye_pose_source.gd`, `party_view_keeper.gd`, `view_lending.gd`) | ADR-0018 D1; ADR-0017 D1, D2 |
| `src/world/` | World structure (PlaceRoot), place files, cell states, nav maps, the body ledger | ADR-0008 D1, D6 |
| `src/audio/` | `sound.gd`, `sound_requests.gd`, `voice_output.gd`, `voice_bus_pool.gd`, `engine_voice_output.gd` | ADR-0012 D4, G1 |
| `src/ui/kit/`, `src/ui/hud/`, `src/ui/screens/` | the interface kit, the HUD, screens | ADR-0011 D3, D7, G1 |
| `src/render/` | `render_bridge.gd`, `light_pool.gd`, `mover_feet.gd`, `instance_slots.gd`, `haze_formulas.gd`, `view_kick.gd`, `picture_view.gd`; `shaders/` (`screen.gdshaderinc`, `env_haze.gdshaderinc`, `env_ground_light.gdshaderinc` and the production shaders) | ADR-0002 Key Interfaces, Migration Plan; ADR-0017 D6 |
| `src/presentation/combat/` | Combat presentation | ADR-0017 D5 |
| `src/presentation/figures/` | **Blocked until ADR-0014 is accepted** | ADR-0013 D4 row 15 |
| `src/benchmark/`, `src/debug/` | benchmark and overlays; left out of the game export preset | ADR-0013 D7, D9 |
| `src/persistence/` | the world-state store, `FieldWriter`, `SaveFile` and its file-operations object, `migrations/` and the field-table snapshots; save code only | ADR-0003 D9, Key Interfaces; ADR-0005 D6 |
| `assets/data/<slug>/<slug>_<name>.json` | every tuning value and table | ADR-0007 D1 |
| `assets/text/<lang>/<group>.json` | every shown word | ADR-0007 D9 |
| `tests/unit/<slug>/`, `tests/integration/<slug>/`, `tests/harness/`, `tests/support/` (`fakes/`, `factories/`), `tests/fixtures/`, `tests/perf/`, `tests/picture/` (`views/`, `kept/`; picture test) | tests | ADR-0005 D3; ADR-0007 D12; ADR-0008 D12; ADR-0013 D10 |

Data never lives in `src/`. Scenes sit beside the script that owns them. `src/core/` knows no gameplay type.

---

## Foundation Layer Rules

### Frame loop, phases and clocks (ADR-0004)

**Required Patterns**
- `FrameLoop` (`src/core/frame/frame_loop.gd`) is the only node with `_process`; it runs every phase every frame in this order: f0_modes, F1 clocks, f2_input, w1_heroes, w2_creatures, w3_conditions, w4_bodies, w4_shots, w4_landings, f4_stage, f5_end_frame, f6_present, f7_between. (ADR-0004 D1)
- A step is a Callable `func(clocks: ClockView) -> void`, added with `add_step(phase, step)` by App at Boot stage 12 only, in the registration table's order. (ADR-0004 D2)
- A step never awaits and reads time only from its `ClockView`. (ADR-0004 D2)
- In f7_between a module only records (and writes to disk); its own step acts on it in the next frame's F0; `App.close_if_asked` is last in F7. (ADR-0004 D2, D8)
- F0 runs in order: `apply_pending`, drain, `step_loading`, drain. (ADR-0004 D3)
- A `LoadingTask` has `begin` (repeatable), `run_slice` (bounded, never waits) and `abandon`; leave tasks are never retried. (ADR-0004 D4)
- Clocks are written once a frame in F1 by Game flow only, through `ClockWriter`; frame time is capped at `MAX_FRAME_TIME` 1.0 s. (ADR-0004 D5)
- Use `world_running()` and `level_in_force()` for their distinct questions; F0 sees last frame's clock values. (ADR-0004 D5)
- Frame time is the engine's delta only; `project.godot` pins `physics_ticks_per_second=60`, `max_physics_steps_per_frame=60`, `physics_jitter_fix=0`, and a unit test checks their ratio equals `MAX_FRAME_TIME`. (ADR-0004 D6)
- FrameLoop runs with `PROCESS_MODE_ALWAYS`; an `AnimationPlayer` uses the manual callback and is advanced with `advance(step)`. (ADR-0004 D7)
- `auto_accept_quit = false`; `_notification` only sets the AppExit flag; InputReader records `WM_WINDOW_FOCUS_OUT` and `_IN` (not the APPLICATION_FOCUS pair). (ADR-0004 D8)
- `ModeAsker` tokens are compared with `is_same`; `ModeChoices` go only to the interface layer; a mode request may come from any phase but f6_present. (ADR-0004 D9)
- `GameQuit` (`game_flow.game_quit()`) goes only to a system 35 screen owner whose screen has a "Quit" entry (Title's owner now), at stage 10 (f), and is called only from that screen's act in the kit's f2_input step; Game flow's own modes quit through `ModeChoices`. (ADR-0004 amendment 2026-12-13)
- Rule 18's message travels only as `TopState.message_key`: set on the change a Loading failure causes, `&""` on every other `TopState`. (ADR-0004 amendment 2026-12-13)
- f6_present steps call only `ModeRequests.slow`, `SoundRequests` and `VibrationRequests.vibrate` across modules; they may read `WorldQuery` and `MoverRegistry` (Figures, Combat presentation). (ADR-0004 G8)
- A cancelled press is no release. (ADR-0004 G11; ADR-0009 D7)

**Forbidden Approaches**
- Never `_process` outside FrameLoop, and never `_physics_process` anywhere in `src/`. (ADR-0004 D1)
- Never write `SceneTree.paused`, `Engine.time_scale` or another node's `process_mode`; the world stops by its clock. (ADR-0004 D7)
- Never `create_tween`, `Timer`, `SceneTreeTimer`, `AnimatedSprite*`, `AnimatedTexture`, particles or RichTextLabel effects in play; GUI timers in the interface only. (ADR-0004 D7)
- Never read shader `TIME`; never turn on doppler or `NavigationAgent3D` avoidance. (ADR-0004 D7, G4)
- Never `call_deferred` or `set_deferred` outside `src/core/frame/` and `src/app/`; `CONNECT_DEFERRED`, like every `CONNECT_` flag, never in `src/`. (ADR-0004 D7; ADR-0006 D3)
- Never read machine time (`Time.get_ticks_*`, unix, datetime, `get_process_delta_time`, `Engine.get_*frames*`) in game code. (ADR-0004 G4; ADR-0013 D7)
- A handler never asks for a mode itself; it defers a named method that asks. F7 announces nothing a screen shows. (ADR-0004 G8)
- No public name shadows `Object`, `RefCounted`, `Node`, `Resource`, `CanvasItem` or `Control`; never name a class `Logger` (a native class in 4.7.2). (ADR-0004 Key Interfaces note)

**Performance Guardrails**
- FrameLoop, drains and the timer: 0.1 ms a frame. (ADR-0013 D4 row 13)
- Game flow: 0.05 ms. (ADR-0013 D4 row 2)

### Composition root and dependencies (ADR-0005)

**Required Patterns**
- The main scene `src/app/app.tscn` holds only App; App builds everything in Boot stages 1 to 13 into one `Services` record. (ADR-0005 D1, D9)
- A RefCounted takes its dependencies through typed `_init` parameters stored in `_` vars. (ADR-0005 D2)
- A Node takes them in `setup(...)` (or `setup_<base>`) before `add_child`, sets `_set_up` and checks it in `_ready`. (ADR-0005 D2)
- `bind_*` calls are made once, by App; a soft dependency may be null. (ADR-0005 D2)
- Modules receive sealed records, never the catalog, a path or a Dictionary. (ADR-0005 D2; ADR-0007 D7)
- The logging parameter is named `logger`; never name a parameter `log`, `seed`, `name` or `call`. (ADR-0005 D2)
- A base is a narrow `@abstract` class: no state, no `_init` parameters, declares its signals and all its methods. (ADR-0005 D3)
- An adapter holds Callables, never its owner; fakes live in `tests/support/fakes/`. (ADR-0005 D3)
- A capability is an object App hands you; never pass it on, store it elsewhere or make one. (ADR-0005 D4)
- A screen owner may give what it was handed to its own screen root through the root's `setup(parts, ...ports)`; that is not passing it on, and the root passes it no further. (ADR-0005 amendment 2026-12-13)
- One owner per piece of state; injected objects are refilled in place, never replaced. (ADR-0005 D5)
- Randomness comes only from a handed `ChanceSource`; `next_float` is `float(randi()) / 4294967296.0`, not `randf`. (ADR-0005 D7)
- Play uses the play stream; presentation uses the presentation stream. (ADR-0005 D7)
- `StableHash` is FNV-1a 64. (ADR-0005 D7)
- `Log` is injected; faults go through `logger`. (ADR-0005 D8)
- `teardown()` is safe to call twice and emits nothing; tests call it in `after_each`. (ADR-0005 D10)
- `project.godot` sets `debug/gdscript/warnings/untyped_declaration=2`. (ADR-0005 G1)
- Adding a module: a `Services` field, its stage line, append to `built`, `wire_<module>` in `src/app/wiring.gd`, and its writer and ModeAsker where it has them. (ADR-0005 G13)
- One `WorldState` is built at Boot and handed to every holder; each saving module registers in `register_fields(store)`, keeps the `FieldWriter` it returns, and writes continuous values only in its `SaveWriter.write_to` at the collect step. (ADR-0005 D6; ADR-0003 D12, Key Interfaces)
- The master seed is the kept `int` field `master_seed` of `game/chance`, in [0, 2^53 - 1], required: App registers `chance` first with `require`, and its writer goes to the new-game task only; it is written at new game and read at load before any stream is drawn. (ADR-0005 D7, D9 stage 7; ADR-0003 D12)
- Boot stage 9 puts `WorldDisplay` and `WorldViewport` in the tree and builds `instance_slots`; stage 10 (b) is `render_bridge.setup(...)`; stage 10 (f) adds the render bridge. (ADR-0005 D9; ADR-0002 Key Interfaces)
- Boot stage 10 (d) Figures (with `mover_feet`) and the figure part of (e): **Blocked until ADR-0014 is accepted**. (ADR-0005 D9)
- App builds the `Deferrer` at the end of Boot stage 2, after `load_all`, from the core knobs record's `deferred_calls_max`, and only when Boot goes on. (ADR-0005 D9; ADR-0006 D8; boot rulings)
- Until an owner's epic lands, App hands a null object over the narrow base from `src/app/stand_ins/`, or `Callable()` for an `OptionsHandout` slot, and names the owner in `BootStages.NOT_YET_BUILT`; the story that builds the owner deletes the stand-in. (ADR-0005 review record; boot rulings)
- The whole-game Boot test runs Validation 13 in its staged form: every `Services` field set or on a named Blocked or not-yet-built list; the lists only shrink. (ADR-0005 V13; boot rulings)

**Forbidden Approaches**
- Never an `[autoload]` section, `Engine.get_singleton`/`register_singleton`, `get_node` on `/root`, or group lookups; root reach only in `src/app/` and `src/settings/`. (ADR-0005 D1)
- Never `static var`, `set_meta`, `Engine.set_meta` or runtime `ProjectSettings.set_setting`. (ADR-0005 D1)
- A `static func` is pure arithmetic only; a gameplay value is never a `const`. (ADR-0005 D1)
- Never `load`/`preload` a `.gd` by path. (ADR-0005 D1)
- A Node never declares `_init` with parameters. (ADR-0005 D2)
- Never `randf`, `randi`, `randomize`, `seed(`, `RandomNumberGenerator.new`, `.shuffle` or `.pick_random` outside `src/core/chance/`. (ADR-0005 D7)
- Never `print` family outside `src/core/log/`; never a static `Log.` call. (ADR-0005 D8)
- Play code connects named methods only, never lambdas. (ADR-0005 D10; ADR-0006 D3)
- A stand-in is never put in a `Services` field, and no module null-checks for or names one; only `src/app/boot_stages.gd` names a stand-in class. (ADR-0005 review record; boot rulings)

**Performance Guardrails**
- Start-up budgets and the reserve row cover App's work; see Global Performance Budgets. (ADR-0013 D4 row 14, D6)

### Events and the Deferrer (ADR-0006)

**Required Patterns**
- Messages are commands, queries, announcements or answers; a directed tell is a call. (ADR-0006 D1)
- A signal is declared on its owner's narrowest base, named past tense and unique; arguments are built-in types, global enums or global `class_name`s. (ADR-0006 D2)
- An announced record is never changed after the emit. (ADR-0006 D2)
- Only `src/app/wiring.gd` connects, as `signal.connect(handler)` with no flags, at Boot stage 11, in the D4 wiring order. (ADR-0006 D3, D4)
- A handler is a named method `_on_<signal>`. (ADR-0006 D3)
- `teardown()` disconnects the module's incoming connections. (ADR-0006 D3)
- A handler only records or defers a named method. (ADR-0006 D5)
- An owner makes its state final, sets `_announcing`, emits the burst, and refuses every command (one fault) while announcing. (ADR-0006 D6)
- Answers run at the phase-end drain. (ADR-0006 D7)
- Only FrameLoop drains the Deferrer; deferred calls are named methods; `deferred_calls_max` (1000) is data; the defer graph stays acyclic. (ADR-0006 D8)
- The static wire check lives in `app_wiring_test.gd`. (ADR-0006 D10)

**Forbidden Approaches**
- Never a global event bus or string events. (ADR-0006 D1)
- Never an inner class, untyped `Object`, bare `RefCounted`, `Dictionary` or untyped `Array` as a signal argument. (ADR-0006 D2)
- Never `CONNECT_` flags anywhere in `src/`, and never connect after Boot. (ADR-0006 D3)
- Inside `func _on_`: never a command, a Game flow request, `.emit(`, `await`, `call_deferred`, `set_deferred` or a chance draw. (ADR-0006 D5)
- Presentation holds no Deferrer. (ADR-0006 D5; ADR-0011 D6)
- Never `.drain(` or `.enter_phase(` outside `src/core/frame/`; never defer in f6_present or f7_between. (ADR-0006 D8)
- Never `emit_signal(`; announce with `signal.emit(...)`. (ADR-0006 D10, G1)
- Never `await` a signal in game code. (ADR-0006 D5)

**Performance Guardrails**
- Deferred calls per frame are capped by `deferred_calls_max`; overflow is reported through `overflowed`. (ADR-0006 D8)

### Data and text (ADR-0007)

**Required Patterns**
- Every tuning value lives at `res://assets/data/<slug>/<slug>_<name>.json`, carrying a whole `schema`. (ADR-0007 D1)
- One `Schema` subclass per module folder; a refused required file stops Boot. (ADR-0007 D2)
- Another module's rows go in through `extra_rows_file`. (ADR-0007 D2)
- Read through `DataSource` (`FileAccess.get_file_as_string`), parse with `JSON.new().parse`, report line `get_error_line() + 1`, scan for repeated keys with `JsonScan`. (ADR-0007 D3)
- Whole-number rule: range-check the float before `int()`. (ADR-0007 D4)
- Apply the identifier and dotted-name rules; anchor regexes with `\A...\z`. (ADR-0007 D4)
- A bad value is handled as REFUSE_ROW, CLAMP, REPORT or REFUSE_FILE; defaults are stated rules or other knobs, never a literal tuning value in code. (ADR-0007 D5)
- Records are typed and sealed by `from_row`; a setter refuses after seal; lists are typed read-only `Array`s. (ADR-0007 D7)
- Every shown word goes through `Text.line`, `count_line` or `number`, from `res://assets/text/<lang>/<group>.json`, and every English entry has a note. (ADR-0007 D9)
- Kit Controls set `auto_translate_mode` off. (ADR-0007 D9; ADR-0011 D3)
- Tests use factories in `tests/support/factories/` and `MemoryDataSource`; only `tests/integration/data/` reads `res://assets/`. (ADR-0007 D12)
- `tools/data/write_schema_docs.gd` writes `src/<module>/schema.md`. (ADR-0007 D13)
- Export presets carry `*.json` and `export_filter="all_resources"`. (ADR-0007 Guidelines)
- Render-data knobs live in `assets/data/render/render_knobs.json`, checked by `RenderSchema`, sealed as `RenderKnobs` after Boot. (ADR-0007 Enables row; ADR-0002 Key Interfaces, Data)

**Forbidden Approaches**
- Never `has`, `in`, `find` or a dictionary key on an unconverted JSON number. (ADR-0007 D4)
- No migration for shipped data. (ADR-0007 D2)
- Never packed arrays in a sealed record; never a public field that shadows an `Object`, `RefCounted`, `Node` or `Resource` member (no `name`). (ADR-0007 D7)
- Never touch `_sealed` outside the record's own file; App never converts `records()`. (ADR-0007 D7)
- Never `JSON.parse_string`, `JSON.to_native`, `tr(`, `TranslationServer`, CSV or PO, or `load()` of a `.json` under `src/`. (ADR-0007 D3, D9, Guidelines)
- Play code never reads a data Dictionary, a data path or the catalog. (ADR-0007 D7)

**Performance Guardrails**
- Every row limit is a literal or a knob; rows past it are refused. (ADR-0007 D5)

### Settings and the options file (ADR-0015)

**Required Patterns**
- Two files: `user://settings.json` and `user://bindings.json`; `use_custom_user_dir` with `folded_kingdom`. (ADR-0015 D1)
- An option is a row of its owner's `<slug>_options.json` (via `extra_rows_file`); its default lives only in that row. (ADR-0015 D2)
- `OptionsReader` parses with `JSON.new().parse` and applies the whole-number rule. (ADR-0015 D3)
- Migrations live in `src/settings/migrations/`, each with a fixture in `tests/fixtures/settings/`. (ADR-0015 D5, G8)
- `store_step` runs in f7_between after Save and load; `write_delay` is 0.5 s. (ADR-0015 D7)
- Options reach an owner only through App's `OptionsHandout` calling its `set_options`, which only stores. (ADR-0015 D8)
- Only `step_settings` emits `options_changed`. (ADR-0015 D8)
- `window_mode` and vsync go through `DisplayHost`. (ADR-0015 D9)
- Every rename's `Error` is checked. (ADR-0015 G3)
- Settings files are written by ADR-0003's method (`.tmp`, read back, `.bak` by rename, every rename checked), and `src/settings/` names none of ADR-0003 D9's barred readers. (ADR-0015 D6; ADR-0003 D8, D9)

**Forbidden Approaches**
- Only `src/settings/` touches files, through `SettingsDisk`. (ADR-0015 G1)
- Never `OS.get_user_data_dir`, `globalize_path` or an absolute path in logs. (ADR-0015 G1)
- `src/persistence/` never names Settings or OptionsView; `src/settings/` never names WorldState or SaveFile. (ADR-0015 G5)
- No owner holds Settings or OptionsView; `OptionsEditor`, `Settings` and `DisplayServer.window_set_*` appear only in `src/settings/`, `src/app/` and the options-screen factory. (ADR-0015 D8, G6)
- Never `ConfigFile`, `ProjectSettings.set_setting`/`save_custom` or `DirAccess.copy`. (ADR-0015 Alternatives)

**Performance Guardrails**
- One settings write at most once per `write_delay` after a change, carried in the 1.0 ms reserve. (ADR-0013 D4 row 14; ADR-0015 D7)

### Save store and save file (ADR-0003)

**Required Patterns**
- State is keyed by id: placed `<place>/<rest>`, made `<maker>#<what>#<n>` through `make()`, game-wide `game/<rest>`; made-ness is told by `#`, never by kind. (ADR-0003 D1, D5)
- One `WorldState` from Boot to quit: a read fills it in place through a scratch store, `clear()` empties it in place, and a failed read leaves it as it was. (ADR-0003 D12)
- Every saved field is registered with a class (KEPT, REST, UNLOAD) and one of six types: `bool`; `int` within plus or minus 2^53 or its registered range; `float` as base64 of its 8 bytes; `String`; `StringName`; `Vector3`. `set_field` checks and never converts. A list is records made with `make()` and an `order` field. (ADR-0003 D2, D3)
- Each owner writes only through the `FieldWriter` that `register` returned. (ADR-0003 Key Interfaces)
- The load re-runs the bake's id check on every manifest and reconciles from the manifests alone; a record is applied whole or set aside whole, keyed by (id, kind); every set-aside, restoration and drop has a report line. (ADR-0003 D4, D6)
- The file is `user://saves/<slot>.save`: a header line (`magic`, `format`, `codec`, `length`, `sha256`), then a JSON body with sorted keys. A write makes `.tmp`, reads it back, then rotates by checked renames (good main to `.bak`, damaged to `.damaged`, newer to `.from-format-<N>`). A read tries main, `.bak`, `.bak.old`, never `.tmp`. (ADR-0003 D7, D8)
- `SaveFile.write` runs only after the collect step; the collect covers every creature whatever its tier, from its owner's state. (ADR-0003 D12)
- A field-table change updates the current snapshot in the same commit (an addition) or comes with a new format, a step with frozen tables, a committed old save and its test. (ADR-0003 D10)
- A saved string that names content is an id or a name looked up in a fixed table; a name the data no longer has is its owner's rule, with one report line. (ADR-0003 D9)

**Forbidden Approaches**
- Never an id built from a node's name, path, tree order, position, `unique_id`, `BearerId`, RID or placement number. (ADR-0003 D1, D11)
- Never save a creature's tier, piece, wake requests, timers, `RouteGates` count, visibility rows, route answers or `PathQueue` entries. (ADR-0003 D11; ADR-0020 D5)
- In `src/persistence/`, only the engine members of D9's table; never `get_var`, `bytes_to_var`, `decode_var`, `base64_to_variant`, `str_to_var`, `to_native`, `dict_to_inst`, `ConfigFile`, `ResourceLoader`, `load(`, `PackedScene`, `ClassDB`, `Expression`, `set_script`, `instantiate`, `call(`, `callv`, `call_deferred`, `Callable(`, `set_meta`, `execute`, `get_node` or the rest of D9's list. (ADR-0003 D9)
- Never remove a main, a `.bak` or a save from a newer build; never call a newer save damaged; never make `.bak` by copying. (ADR-0003 D8)
- No system writes another system's fields. (ADR-0003 Guidelines)

**Performance Guardrails**
- A file over 64 MiB is refused before it is read; one write at a time; size and time in Performance Budgets. (ADR-0003 D7; ADR-0013 D6)

### Measuring (ADR-0013)

**Required Patterns**
- `FrameTimer` (`src/core/frame/frame_timer.gd`) is the only caller of `Time.get_ticks_usec`; only `src/benchmark/` and `src/debug/frame_overlay.gd` read it. (ADR-0013 D7)
- The game export preset leaves out `src/benchmark/`, `src/debug/` and `assets/data/benchmark/`. (ADR-0013 D9)

**Forbidden Approaches**
- Never branch play on a measured time. (ADR-0013 Guidelines)
- Never waive a count ceiling for one story; a ceiling changes only by revising ADR-0013. (ADR-0013 D3)

**Performance Guardrails**
- See Global Performance Budgets.

### Rendering (ADR-0002)

**Required Patterns**
- The renderer is Compatibility (`gl_compatibility`); its acceptance story sets `renderer/rendering_method` and `renderer/rendering_method.mobile` to `gl_compatibility` and `config/features` to "GL Compatibility", and `project.yaml` to `rendering: "Compatibility"` in the same commit. (ADR-0002 D1, Migration Plan)
- Every shader drawn into the world picture ends `ALBEDO = to_screen(...)` from `src/render/shaders/screen.gdshaderinc`; a share that scales a dynamic light's added light uses `engine_light()`; the sun's split into `v_lit` and `v_base` keeps `to_light()`. (ADR-0002 D2, Key Interfaces, Guidelines)
- A world material is a `ShaderMaterial` on one of the project's shaders, each one Grounded or Plain as Decision 5's table lists. (ADR-0002 D5, Guidelines)
- A grounded shader switches off ambient light and highlights (`ambient_light_disabled`, `specular_disabled`) and takes its light only through the shared `light()` in `env_ground_light.gdshaderinc`; the bake and the haze are added in the sun's call of `light()`, the shade patch in `light()`. (ADR-0002 D5, D7, Guidelines)
- Every place has exactly one `DirectionalLight3D`, shadow on, its direction from the place's manifest; its shadow settings come from `shadow_look` (`c` to start: 2048 map, soft high, reach 40 m, one split, `shadow_normal_bias` 0, `light_angular_distance` 0), set at run time through `RenderingServer`. (ADR-0002 D4, D11, Key Interfaces)
- Dynamic lights are `OmniLight3D` with shadow off, `omni_attenuation` 1.0, `omni_range` from `light_reach`, strength handed by the game each frame, hidden at strength 0; the light code asserts every `omni_range` is at most `room_light_reach_max`. (ADR-0002 D4, Key Interfaces, Guidelines)
- At most `fx_lights_max` + 1 lights visible at once, and that sum never above `max_lights_per_object` (8, the default); the game's own count is the only guard. (ADR-0002 D4, Guidelines)
- Light layers: 1 and 20 held back, rooms on 2 to 19; a light's `light_cull_mask` is its room's layer plus every room joined to it by an opening within its reach, set from `room_at()` as it moves; a mover's `layers` is its room's; the sun's mask is all layers. (ADR-0002 D12, Key Interfaces, Guidelines)
- A cell's mesh and a baked-style part's mesh cast nothing; a mover-style part's mesh casts; a figure casts only through its `spatial_char_shadow` copy; a shot, thrown or dropped thing casts only if its smallest width is at least `shadow_min`. (ADR-0002 D6, Guidelines)
- Every shader in the world picture but the sky's, and the far shader in the far picture, applies `env_haze`; every haze share is `haze_amount(dist)` there (one curve: near curve to a 0.60 knee, even climb to min(`haze_most`, 0.92) at `haze_end`; `haze_end` 0 for a fog place or no place held), twin `HazeFormulas.haze_amount`, and no shader or script holds another curve. An additive surface multiplies by (1 - h), a see-through card mixes toward the haze colour. Haze distance figures, `haze_end` among them, are global shader values added at Boot before any world shader loads and set by RenderBridge (`haze_end` from `far_far`, else `view_far`, else the knob's); the haze colour comes from the surface's room (per vertex on world meshes, `haze_colour_at()` as an instance uniform on movers, figures, travelling parts and cards, or an ordinary uniform under `HAZE_FROM_UNIFORM` on a card past `instance_uniform_max`). The camera clears to the place's far haze colour. (ADR-0002 D7, D9, Guidelines; amendment 2026-12-14 one air)
- The world is drawn into `WorldViewport` at `world_lines` (540) high, as wide as the window's shape asks, never capped, 4x MSAA and no other anti-aliasing, sized by code on every resize. (ADR-0002 D8)
- A blended surface is plain (a see-through fight card excepted), `blend_mix` or `blend_add`, `depth_draw_never`, in the fixed `render_priority` order: water, falls, mist, glows, then all fight cards at one priority. A card's fade is `instance uniform float fade` on its kind's one shared material. Cut-outs use `ALPHA_SCISSOR_THRESHOLD`. (ADR-0002 D10, Key Interfaces, Guidelines)
- Instance uniforms are taken through `InstanceSlots.take` and returned with `give_back`, within `instance_uniform_max` (200) and `instance_slot_shares` (figures 24, parts 16, cards 96); past it, a duplicated material, and a debug build warns naming the caller. (ADR-0002 Key Interfaces, Guidelines)
- `RenderBridge` is the one writer of the world's camera, sun, dynamic lights (through `LightPool`) and global shader values; it records `place_loaded` only, and in its `f6_present` step (after Combat presentation and Sound) points the sun, sets lights and masks, the clocks' globals, and last the camera. (ADR-0002 Key Interfaces; ADR-0004 D2)
- `MoverFeet` writes the 16 by 4 `mover_feet` texture once a frame from Figures; only casting figures are written; the patch loop stops at `mover_count` and reads nothing when `shade_patch` and `shadow_skirt` are off. (ADR-0002 Key Interfaces, Guidelines)
- An animated shader takes its time from `world_time`, `stage_time` or `interface_time`, wrapped modulo a whole multiple of its cycle. (ADR-0002 Key Interfaces, Guidelines)
- Every place change runs the `WarmUpTask`; no material is first drawn in a play frame. (ADR-0002 Key Interfaces, Guidelines)
- World textures are imported files with mipmaps generated, lossless, `detect_3d/compress_to` off, `fix_alpha_border` on for cut-outs; filtering is chosen in the shader (`filter_linear_mipmap` for world tiles). (ADR-0002 Guidelines)
- Every shader file starts with a comment naming what it draws, its texture reads and which surfaces use it. (ADR-0002 Guidelines)
- The bake side (per-vertex `s` and haze colour, rooms and their layers, `shadow_keep`, the manifest's sun and haze figures): unblocked, ADR-0001 Accepted 2026-12-14 (was: blocked until ADR-0001 is accepted). (ADR-0002 "What this record asks of ADR-0001")

**Forbidden Approaches**
- Never `source_color` on a colour, and never `ALBEDO` without `to_screen()`, in a world-picture shader. (ADR-0002 D2, Guidelines)
- Never test the renderer anywhere but in `screen.gdshaderinc`, and there only with `#if`. (ADR-0002 D3, Guidelines)
- Never a `StandardMaterial3D` in the world picture. (ADR-0002 Guidelines)
- Never `TIME` in a shader; never `render_mode vertex_lighting`; never the bake or haze through `EMISSION`, nor the patch on `ALBEDO`. (ADR-0002 Key Interfaces, Guidelines)
- Never a `SpotLight3D`, a second `DirectionalLight3D`, an `OmniLight3D` the light code did not make, a dynamic light with a shadow, per-vertex lighting, or a `WorldEnvironment` setting fog, glow, ambient light or tone mapping. (ADR-0002 D4, D9, Guidelines)
- Never rely on what the engine does past `max_lights_per_object`, and never cut lit meshes into pieces for the lights' sake. (ADR-0002 D4)
- Never type `shadow_keep` into a scene or knob, and never darken a point past it. (ADR-0002 Guidelines)
- Never two or more shadow splits; never count on `shadow_blur` or `shadow_bias` under Compatibility. (ADR-0002 D11, Guidelines)
- Never switch a haze colour when the eye moves; never a haze colour instance uniform on a world mesh; never a material's own copy of the haze distance figures. (ADR-0002 D9, Guidelines)
- Never fight cards as a MultiMesh or particles; never blend a cut-out. (ADR-0002 D10, Guidelines)
- Never an orthographic world camera without first checking the sun's shadow under it. (ADR-0002 Guidelines)
- Never hide anything in the world picture by distance unless the art bible's rule allows it. (ADR-0002 Guidelines)

**Performance Guardrails**
- Rendering: 9.5 ms main thread and 14 ms GPU a frame at 60 (proposals, advisory); at most 1,000 draw calls and 300,000 primitives in a place's worst view (blocking counts, the sun's shadow pass recorded separately). (ADR-0013 D4 row 16, D5; ADR-0002 Performance Implications)
- One shadow map of 2048 by 2048; per pixel at most 8 lights and, with patch and skirt on, 64 texel reads. (ADR-0002 Performance Implications)
- Rollback order if the class misses the floor: `fx_lights_max` 0, then `shade_patch` and `shadow_skirt` off, then Mobile; `world_lines` 540 is never a step. (ADR-0002 Migration Plan)

---

## Core Layer Rules

### Places and loading (ADR-0008)

**Required Patterns**
- `PlaceRoot` (World structure, a Node3D) holds one `Place` and swaps it. (ADR-0008 D1)
- A whole place loads behind Loading. (ADR-0008 D2)
- World bodies are server bodies made with `PhysicsServer3D`, each RID in the ledger; free with `free_rid` by hand, shape after body. (ADR-0008 D6)
- Place nodes are freed with `free()`. (ADR-0008 D6)
- Teardown leaves `live_rid_count` at 0. (ADR-0008 D6)
- Navigation maps are active and async iteration is off. (ADR-0008 D5)
- `PlaceFiles`: `use_sub_threads` false; call `load_threaded_get` only after the status has left IN_PROGRESS. (ADR-0008 D7, G5)
- Leaving a place is collect, `area_left`, free, in one call. (ADR-0008 D8)
- `area_left` answers announce nothing and do not query the world. (ADR-0008 D8)
- Place tests use `tests/harness/place_harness.gd` and `MemoryPlaceFiles`, one physics tick per stepped frame for navigation. (ADR-0008 D12)
- Server calls are made on the main thread only. (ADR-0008 Guidelines)
- Baked chunks, manifests and loading a baked place: unblocked, ADR-0001 Accepted 2026-12-14 (was: blocked until ADR-0001 is accepted). (ADR-0008 D3, D11)
- Every loading list runs `RenderBridge.warm_up_task()` (`&"render_warm_up"`) after the creature task and `figures_task`; the render bridge hears `place_loaded` and only records it. (ADR-0008 D4; ADR-0002 Key Interfaces)
- The store hears of a cell only at `LoadPlaceTask` `DONE` (`cell_loaded`) and at a told free (`cell_unloaded`); a record's `place` is moved only by its owner, `set_place(id, kind, place)` on its own `FieldWriter`; World structure writes `game/world.place`. (ADR-0008 D4, D9; ADR-0003 D3, Key Interfaces)
- A puzzle declaration takes a listed placed id `<place_name>/puzzle/<name>` of kind `puzzle`, in a form the part id check accepts; the bake counts it present, and `tools/ci/part_id_check.sh` checks `puzzle(` as it checks `part(`. (ADR-0001 amendment 2026-12-14 (c); ADR-0003 D4)

**Forbidden Approaches**
- Never `change_scene_to_file` or `change_scene_to_packed`. (ADR-0008 D1)
- Never `queue_free` anything under PlaceRoot. (ADR-0008 D6)
- Never do work in tree callbacks under a Place. (ADR-0008 D6)
- Never `NavigationServer3D.map_force_update`. (ADR-0008 Guidelines)

**Performance Guardrails**
- Place load 5 s or less; longest F0 slice 8 ms or less; `load_steps_per_slice` starts at 1; no frame over 50 ms in the first 10 s. (ADR-0013 D6)

### Layered places: pieces, visibility and activity (ADR-0020)

**Required Patterns**
- The bake writes the pieces, the table, the route graph and the far forms on every bake, and reuses the table only when Decision 2's hash is unchanged. (ADR-0020 G1; D1, D2)
- `piece_at` gives -1 in no room box; every caller keeps its last piece. (ADR-0020 D1)
- Only `PieceCuller` (render bridge, `f6_present`) shows or hides a cell mesh or a part picture, through `RenderingServer.instance_set_visible` on the RIDs the loader keeps in `PlaceRenderView`. (ADR-0020 D3, G2)
- Play reads `PieceTable`, from the party's own piece, through `CreatureActivity`. (ADR-0020 G3)
- `CreatureActivity.step_activity` runs first in `w2_creatures`. A wake (harm, a cry, a push) is served in the next `w2_creatures` with no search. The interval, a change of the party's piece and a gate change start a recompute job, or restart the running one from the party's piece now; the job settles at most `activity_settle_max` pieces a frame and lists, ranks and cuts in its last frame (ADR-0013 interval frame (1)); the last cut's tiers hold until then. Only the working set is touched: no pass over every placed creature. (ADR-0020 D6, amendment 2026-12-14 (b))
- The tier cut is `ActivityRules.cut_tiers`, five steps over the rank order: (1) targets (`target_tiers`); (2) down, only a quiet creature ranked below its tier for `demote_delay`; (3) up at once into a free slot, Still creatures first, then Dormant ones, each pass in rank order; (4) `hold_still`: while Still is over `creatures_still_max`, its lowest-ranked quiet creature whose target is Dormant goes Dormant at once; (5) while Still is still over its cap, a creature step 2 moved down from Active this cut goes back to Active, highest-ranked first, its clock kept due. Nobody is taken to Dormant to make room. Still holds at most `creatures_still_max` after every cut; Active never ends a cut larger than the larger of `creatures_active_max` and its size at the cut's start. (ADR-0020 D6, amendments 2026-12-14 (b) and (c))
- A wake into a full Active tier (`ActivityRules.serve_wake`) demotes the lowest-ranked quiet Active creature to Still only through `hold_still`. A woken Still creature gives its own Still slot to it (one move: Still does not grow, nobody is let go); a wake from Dormant demotes it only when step 4 lets another Still creature go, never the one demoted. Else the woken creature takes a slot past `creatures_active_max` up to `creatures_active_ceiling` (ADR-0013 named worst frame (g)), and at the ceiling it waits, marked not quiet. (ADR-0020 D7, amendments 2026-12-14 (b) and (c))
- The parts' owner calls `RouteGates.changed()` in the step a gated way opens or closes. (ADR-0020 D7)
- Harm makes a Still creature Hunting in the frame of the harm; it joins the ring in the next `w2_creatures`. (ADR-0020 D7)
- The ranking's order, the quiet rule and the bake's spiral are fixed in code; every other figure is data. (ADR-0020 D11)
- Knobs: `assets/data/world/world_visibility_knobs.json` (`VisibilityKnobs`, Schema at Boot) holds only figures the game reads; bake-only figures are in `tools/place/data/visibility_knobs.json`; activity knobs in `assets/data/creatures/creatures_activity_knobs.json` (`ActivityKnobs`). (ADR-0020 D11; place-pipeline rulings 15, 21)
- Textures stay lossless under `place_textures_max`; past it, compression follows Decision 10's order, least seen texel first. (ADR-0020 D10)

**Forbidden Approaches**
- Never `Node3D.visible` on a cell mesh or a part picture. (ADR-0020 G2)
- Game rules never read `PieceCuller`. (ADR-0020 G3)
- Never demote a creature that is not quiet; a Still or Dormant creature never counts time, thinks, moves, probes or asks for a path. (ADR-0020 D5, G4)
- Never take a creature to Dormant to make room in Still unless it is quiet and its target is Dormant; never grow Active past `creatures_active_max` in a cut, nor past it outside a wake. (ADR-0020 amendments 2026-12-14 (b) and (c))
- Never cull sound by the table. (ADR-0020 D3, G5)
- No `OccluderInstance3D` and no `visibility_range_*` on world meshes. (ADR-0020 D3)
- Never compress figure sheets, the sky or interface pictures; never DXT1 on a near tile, a cut-out or a figure. (ADR-0020 D10)
- No bake-only file under `assets/data/`; every file there is claimed by a Schema registered at Boot. (ADR-0001 amendment 2026-12-14 (b))

**Performance Guardrails**
- Creatures: `creatures_active_max` 24 (up to `creatures_active_ceiling` 32 by harm or a cry), `creatures_still_max` 24 at the end of every frame, `creatures_placed_max` 256 a place; so at most 48 bodies in the `MoverRegistry` outside named worst frame (g). (ADR-0020 D5, D8, amendments 2026-12-14 (b) and (c))
- Bake-blocking counts: `place_pieces_max` 4,096; `far_forms_max` 16 at 20,000 triangles each; far picture 100,000 primitives and 32 draw calls; `view_far` 300 to 4,000 m; `place_collision_triangles_max` 1,000,000; `place_textures_max` 192 MiB. Every count is checked by the bake or a unit test; none is waived for one place. (ADR-0020 D8, G6)
- Draw calls and primitives (1,000 / 300,000) are counted with culling on, the far picture included. (ADR-0020 D8)
- Proposed times: activity step 0.1 ms a frame mean, at most 0.4 ms in any one frame, a job's slice included; a job's last frame, the cut, is ADR-0013 interval frame (1): at most 1.6 ms, at most once a job (a job is at least ceil(pieces / `activity_settle_max`) frames), its mean excess over 0.4 ms charged to the 1.0 ms reserve; `PieceCuller` 0.02 ms, 0.3 ms in a piece-change frame. (ADR-0020 D8; ADR-0013 D4, amendments 2026-12-14 (c) and (d))
- `PieceCuller`, `CreatureActivity` and the bake's table step allocate nothing per frame after first use. (ADR-0020 G7)

### Input (ADR-0009)

**Required Patterns**
- The game has its own action layer over raw events. (ADR-0009 D1)
- `InputReader` is the only `_input`; it buffers events and marks them handled, except Text entry's pass-through. (ADR-0009 D2)
- `InputSystem.read_input` runs first in f2_input and is the only emitter of `InputActions` signals. (ADR-0009 D3)
- The device comes from the event's class. (ADR-0009 D4)
- Every number comes from `InputTuning` or `InputOptions`, except formula 6's 0.001. (ADR-0009 D5)
- Contexts and overlays follow D6; rule 17 cancels. (ADR-0009 D6)
- A CANCELLED press is no release. (ADR-0009 D7)
- `mouse_mode` is written only from `src/input/`, through `InputHost`. (ADR-0009 D12)
- `Input` and `DisplayServer` input calls appear only in `EngineInputHost`. (ADR-0009 Guidelines)
- Readers copy the `ActionEvent` and read events, not `is_down`. (ADR-0009 Guidelines)
- Readers' tests use `ScriptedInputActions`. (ADR-0009 Guidelines)
- `Input.parse_input_event` appears only in engine-driven integration tests. (ADR-0009 Guidelines)
- Data lives in `assets/data/input/`. (ADR-0009 D10)

**Forbidden Approaches**
- Never `InputMap`, `Input.is_action_*`, `get_vector`, `get_axis` or `action_press`; never touch the `ui_*` actions. (ADR-0009 D1)
- Never `flush_buffered_events` or `use_accumulated_input`. (ADR-0009 D2)
- Never `_unhandled_input`, `_unhandled_key_input`, `_shortcut_input` or `_gui_input` outside InputReader. (ADR-0009 Guidelines)
- Never `event.device == 0` to tell keyboard or mouse. (ADR-0009 D4)

**Performance Guardrails**
- Input: 0.2 ms a frame. (ADR-0013 D4 row 1)

### World queries, bodies and navigation (ADR-0010)

**Required Patterns**
- Layers: 1 cell chunks, 2 parts, 3 body-only walls. (ADR-0010 D1)
- Masks: `MASK_WORLD` (1|2) for every ray, `MASK_BODY` (1|2|3) for every body move, `MASK_PARTS` (2) for a creature's path walk. (ADR-0010 D1)
- `WorldQuery` is the one way to ask the world; NOT_LOADED counts as a wall. (ADR-0010 D2)
- The party's body moves by `CylinderWalker` in pieces (3 slides, 4 rounds). (ADR-0010 D3)
- Never leave a body at a cast's exact safe fraction: every lift or wall stop ends `skin` (1 mm, collision knobs data) clear of what stopped it, backed up along the cast just made, the backed-up length added to the rest of the motion (the stop rule). Jolt's cast ignores a body the shape starts touching, and a baked chunk is one body. (ADR-0010 amendment 2026-12-14 (seventh), place-pipeline story 085)
- A part's body is moved only by its owner, through `PartMover.move_part`. (ADR-0010 D6)
- The party and creatures live in `MoverRegistry` as cylinders and never block rays. (ADR-0010 D8)
- Sight, aim, shots and the read cast rays from `EyePoseSource.eye_pose`, never the shown pose or the camera. (ADR-0010 D10; ADR-0017 D2)
- `StrikeIssuer.answered` only records. (ADR-0010 D11)
- Paths come from `NavQuery` within the 3x3 cell window. (ADR-0010 D12)
- `PathQueue` is FIFO and `PathQueue.serve` runs first in w2_creatures. (ADR-0010 D13)
- Knobs live in `assets/data/world/world_collision_knobs.json`. (ADR-0010 D14)
- `project.godot` sets Jolt, `enable_ray_cast_face_index` on, nav async off, `backface_collision` on. (ADR-0010 D15)
- Only an overlap test asks about overlap. (ADR-0010 Guidelines)
- Movement registers its saved fields with `WorldState.register(...)` and writes them only through the returned `FieldWriter`. (ADR-0010 G5; ADR-0003 Key Interfaces)
- Real-place stories and bake data: unblocked, ADR-0001 Accepted 2026-12-14 (was: blocked until ADR-0001 is accepted). (ADR-0010 Depends On, Guidelines)

**Forbidden Approaches**
- Never `CharacterBody3D`/`move_and_slide`, kinematic or `AnimatableBody3D` bodies, `NavigationAgent3D`, `map_get_path`, async path queries or capsules. (ADR-0010 Alternatives)
- Never keep a `PhysicsDirectSpaceState3D` across frames. (ADR-0010 Guidelines)
- Never name `PhysicsServer3D`, `NavigationServer3D` or `PhysicsDirectSpaceState3D` outside `src/core/world_query/`, `src/core/nav_query/` and `src/world/`. (ADR-0010 Guidelines)
- Never move a part by changing its layer or as a kinematic body. (ADR-0010 D6)

**Performance Guardrails**
- Probe rays capped at 12; at most 1 path a frame; at most 24 creatures awake. (ADR-0010 D9; ADR-0013 D8)
- Query results are written into caller-owned `out` records; no allocation in the query hot path. (ADR-0010 D2; architecture.md section 12)

### Sound (ADR-0012)

**Required Patterns**
- Voice buses are built in code at Boot, prefix `snd_`, limiter on `<p>out`. (ADR-0012 D1, D2)
- Groups are not buses. (ADR-0012 D3)
- `Sound` (`src/audio/sound.gd`) decides and touches no engine audio API; `VoiceOutput` is the device. (ADR-0012 D4)
- Sound runs `PROCESS_MODE_ALWAYS`. (ADR-0012 D4)
- `SoundRequests.play`, `stop` and `place` are called only from the kit step and from F6 steps before Sound's. (ADR-0012 D5; ADR-0004 D2)
- Standstill is a pause; `pitch_scale` is never 0. (ADR-0012 D7)
- A voice's end is read by Sound, never from `finished`. (ADR-0012 D8)
- Takes come from `sound.takes`. (ADR-0012 D8)
- Walls use one `MASK_WORLD` ray each, `wall_rays_max` 8. (ADR-0012 D10)
- Data lives in `assets/data/sound/`. (ADR-0012 D13)
- Tests run on the Dummy driver and remove prefix buses in `after_each`. (ADR-0012 D16)
- Loudness is set with `volume_linear`. (ADR-0012 Guidelines)

**Forbidden Approaches**
- Only `EngineVoiceOutput` and `VoiceBusPool` name `AudioServer`, `AudioStreamPlayer` or an `AudioEffect`. (ADR-0012 G1)
- Never `default_bus_layout.tres` or `set_bus_layout`; never hold a bus index. (ADR-0012 D2, Guidelines)
- Never bypass or toggle effects on the Room bus. (ADR-0012 Guidelines)
- Never connect `finished`. (ADR-0012 D8)
- Never `AudioStreamPlayer3D`, `AudioStreamPolyphonic`, `AudioStreamGenerator`, `AudioEffectLimiter` or a Tween on audio. (ADR-0012 Alternatives)
- Tests never assert on the peak meter, `playing` or playback position. (ADR-0012 D16)

**Performance Guardrails**
- Sound: 0.5 ms a frame, 44 voices. (ADR-0013 D4 row 12)

### The party view (ADR-0017)

**Required Patterns**
- Movement owns the view's values through the pure `PartyViewKeeper`. (ADR-0017 D1)
- Play code is typed on `EyePoseSource` only. (ADR-0017 D2)
- Yaw is radians in [0, 2π), 0 looks along -Z, positive turns left; there is no roll. (ADR-0017 D2)
- A borrower takes the view through a `ViewLending` lease. (ADR-0017 D3)
- The return runs on the stage clock with ease 3s²-2s³. (ADR-0017 D4)
- `step_view` is last in f4_stage and emits and defers nothing. (ADR-0017 D8)
- `set_eyes` is called every frame. (ADR-0017 Guidelines)
- View knobs live in `assets/data/movement/movement_view.json` with `check_across`; options come through the handout. (ADR-0017 D9)
- `PartyViewSource` under `src/gameplay/` appears only in `src/gameplay/movement/`. (ADR-0017 Guidelines; ADR-0005 G1)
- The render bridge makes `ViewKick` and `PictureView` in `setup` and alone writes the camera, last in its `present`. (ADR-0017 D5, D6; ADR-0002 Key Interfaces)

**Forbidden Approaches**
- Never read the shown or kicked view in play. (ADR-0017 D2)
- Never `Camera3D` attributes, environment or compositor, `h_offset`/`v_offset`/`frustum_offset`, or a Tween on the camera. (ADR-0017 Alternatives)

**Performance Guardrails**
- `step_view` sits in Movement's 0.5 ms row. (ADR-0013 D4 row 7)

### Play module contracts (ADR-0018, shared by every play module)

**Required Patterns**
- Rule code is a `static func` in `<slug>_formulas.gd` or `<slug>_rules.gd`, taking plain values, records, sealed rows and, where it draws, a `ChanceSource`. (ADR-0018 D1, G1)
- A step reads the world step once and passes `dt` down. (ADR-0018 D1)
- A module's state lives in its one store and only the module writes it. (ADR-0018 D1, G2)
- Records crossing an edge are global `class_name` RefCounteds with typed vars. (ADR-0018 D2)
- The caller owns `out` records and reuses them; the callee clears before filling and never keeps one. (ADR-0018 D2, G4)
- Every cross-edge array is built typed (`var a: Array[ModifierChange] = []`), and every caller of a base runs through that base's fake in a unit test with arrays made by the caller's own code. (ADR-0018 G3)
- Every override of a typed method returns explicitly (4.7 change). (ADR-0018 G11)
- Save-touching parts (`PartyBuildTask` from a save, Conditions restore, saved H&P fields, `register_fields`, `save_writer`) follow ADR-0003: a hero is `game/party/hero/<slot>`, a condition a record made with `make()` and ordered by `order`, final values never saved. (ADR-0018 D9; ADR-0003 D2, D11)
- Creature view fields for Figures (`CreaturesView.look_of`): **Blocked until ADR-0014 is accepted**. (ADR-0018 D11)

**Forbidden Approaches**
- A rule never holds a module, `ClockView`, `Deferrer` or `Log`, and never makes an engine call. (ADR-0018 D1, G1)
- Rules never call other modules. (ADR-0018 D1)
- No `Dictionary` crosses an edge, except the typed stat bases. (ADR-0018 D2)
- Never untyped `Array`/`Dictionary` in a signature, variadic parameters, defaults on abstract methods, or inner classes for records that cross an edge. (ADR-0018 Engine Compatibility)
- A handed-over or announced record is never reused. (ADR-0018 D2)

**Performance Guardrails**
- Each play module stays inside its row; see Global Performance Budgets. (ADR-0013 D4)

---

## Feature Layer Rules

### Heroes and party (`src/party/`, ADR-0018)

**Required Patterns**
- Callers use `PartyStats` and `PartyPools`; an `apply` is all or none. (ADR-0018 D3)
- `register_stats` once per module's stats file at stage 9, then `close_catalogue()`. (ADR-0018 Key Interfaces; ADR-0005 D9)
- Build parts are bound in order: modifier sources, Conditions, granting systems. (ADR-0018 D9, G9)
- A `ModifierChange` names a text key label; an empty label is refused. (ADR-0018 G7)
- `end_frame` is the step in f5_end_frame. (ADR-0004 D2)

**Forbidden Approaches**
- Never `change_health(` outside `hits/`, `hero_actions/` and the hero receiver adapter; only Hits passes a negative amount. (ADR-0018 G5)

**Performance Guardrails**
- Heroes and party: 0.5 ms. (ADR-0013 D4 row 3)

### Hits (`src/gameplay/hits/`, ADR-0018 and ADR-0010)

**Required Patterns**
- A `Strike` is handed over and Hits owns it from the call; a reused Strike is a `strike_reused` fault. (ADR-0018 D2, D5)
- `HitsRules.strike_fault` is also the Boot row check. (ADR-0018 D5)
- Chance draws run in order: hero pick, quality, harm; `pick_hero` draws even when one candidate. (ADR-0018 D5)
- Only Hits draws chance among the play modules. (ADR-0018 D1)
- Harm reaches a bearer only through the `HarmReceivers` router App builds at stage 9. (ADR-0018 D4)
- `Hits.bind_actors` is called once at stage 9, after Movement. (ADR-0018 D6; ADR-0005 D9)
- Kinds of harm are rows of `hits_kinds.json`; a new kind is an `extra_rows_file` row plus its two `ward_<id>` stats rows. (ADR-0018 D7, G8)
- Steps: `step_shots` in w4_shots, `charge_landings` in w4_landings. (ADR-0004 D2)

**Forbidden Approaches**
- Never a command while `_striking`. (ADR-0006 D6)

**Performance Guardrails**
- Hits: 0.5 ms; at most 64 shots (`max_shots`). (ADR-0013 D4 row 5, D8)

### Conditions (`src/gameplay/conditions/`, ADR-0018)

**Required Patterns**
- Readers use `ConditionsView`; layers and cures go through `ConditionLayer`. (ADR-0018 D8)
- Answer words are the GDD words as snake_case ids. (ADR-0018 D8)
- `_on_party_rested` is written and left unwired. (ADR-0018 D8)
- Immunity grants follow the building step's order. (ADR-0018 D9)
- `step_conditions` runs in w3_conditions. (ADR-0004 D2)

**Performance Guardrails**
- Conditions: 0.2 ms. (ADR-0013 D4 row 6)

### Hero actions (`src/gameplay/hero_actions/`, ADR-0018)

**Required Patterns**
- The HUD asks `press_check` and `act_aim` on `HeroHandsView`. (ADR-0018 D10)
- `HeroPicks` only records the pick for the next w1 step. (ADR-0018 D10)
- `HeroUses` is held only by the combat room's pause screen owner. (ADR-0018 D10)
- `bind_view` takes `EyePoseSource` at stage 9, after Movement. (ADR-0018 D13)
- `step_hands` runs in w1_heroes. (ADR-0004 D2)

**Performance Guardrails**
- Hero actions: 0.1 ms. (ADR-0013 D4 row 4)

### Creatures and the roster (`src/gameplay/creatures/`, `src/gameplay/roster/`, ADR-0018 and ADR-0010)

**Required Patterns**
- Creature behaviour is the only caller of `add_creature_bearer` and `remove_creature_bearer`, and the only holder of `CreatureMaker`. (ADR-0018 D3, D12, G6)
- `Roster.step_read` runs last in w4_bodies with at most 24 `MASK_WORLD` rays a frame. (ADR-0018 D13)
- The read never casts more rays than candidates and stops at the first clear one. (ADR-0018 G10)
- Thinks are spread on a ring. (ADR-0010 D13)
- `step_creatures` runs in w2_creatures after `PathQueue.serve`. (ADR-0004 D2; ADR-0010 D13)

**Forbidden Approaches**
- Never `add_creature_bearer` or `remove_creature_bearer` outside `src/gameplay/creatures/`. (ADR-0018 G6)

**Performance Guardrails**
- Creature behaviour: 1.5 ms with 24 awake; 1 path a frame; 12 probe rays. (ADR-0013 D4 row 8, D8)

### Movement (`src/gameplay/movement/`, ADR-0010 and ADR-0017)

**Required Patterns**
- Movement steps in w4_bodies after the parts' owner. (ADR-0004 D2; ADR-0010 D6)
- `step_view` is its second step, last in f4_stage. (ADR-0017 D8)
- Movement hands its keeper as `EyePoseSource` to Hero actions, the roster and Creature behaviour. (ADR-0018 D13; ADR-0005 D9)

**Performance Guardrails**
- Movement: 0.5 ms. (ADR-0013 D4 row 7)

---

## Presentation Layer Rules

### Interface kit, screens and HUD (ADR-0011)

**Required Patterns**
- `InterfaceLayer` is a CanvasLayer at 10; `FailureLayer` at 100. (ADR-0011 D1)
- The kit multiplies its own sizes by `ui_scale`; the engine scales nothing (`display/window/stretch/mode="disabled"`, `content_scale_factor` 1). (ADR-0011 D2)
- Every piece is a `KitPiece` (`@tool` Control), focus mode ACCESSIBILITY or NONE, `MOUSE_FILTER_IGNORE`, `auto_translate_mode` off, minimum size zero, set up by `setup_piece`. (ADR-0011 D3)
- The look comes from `ui_look.json` through the catalog as `KitLook`. (ADR-0011 D3)
- `Focus` is the only writer of focus and the only caller of `grab_focus` (plus `KitField.edit()`). (ADR-0011 D4)
- The pointer is `KitPointer`, a Node2D. (ADR-0011 D5)
- Screens are built once. (ADR-0011 D6)
- `Notices.post` is called from a step or an answer only. (ADR-0011 D6)
- The HUD reads only and writes nothing. (ADR-0011 D7)
- Words come through Text; typed text uses the guarded `KitField`. (ADR-0011 D9)
- Tests live in `tests/unit/ui/`; screenshots are taken at the listed resolutions and kept in `production/qa/evidence/`. (ADR-0011 D10; ADR-0013 D11)
- `project.godot` pins `gui/common/show_focus_state_on_pointer_event=0`. (ADR-0011 Engine Compatibility)
- Position and size are set only in `lay_out`. (ADR-0011 Guidelines)
- One `queue_redraw` per change. (ADR-0011 Guidelines)
- Textures use mipmaps with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`. (ADR-0011 Guidelines)
- Debug overlays live in `src/debug/overlays/`. (ADR-0011 Guidelines)
- App sets `Window.min_size` once, at the end of Boot stage 2 and only when Boot goes on (`BootStages.stage_2_window`), to `UiFormulas.window_floor(KitKnobs.min_window, usable rect)`; a usable rect with no area (headless 0x0) is no limit. Never at stage 1, never a size in code. (ADR-0011 D2 rule 6; ADR-0011 amendment 2026-12-13)
- `OverWorld`, `Screens` and `Notices` are plain `KitPiece`s filling the canvas, `anchor_to` `PARENT`; only the kit writes their `place_u`. (ADR-0011 D1; ADR-0011 amendment 2026-12-13)
- `WorldDisplay` (`CanvasLayer` 0) holds `WorldViewport` (`SubViewport`) and the `TextureRect` that draws it across the whole window, linear filter, no bars; a world point maps to the window by `UiUnits.world_to_window`. (ADR-0011 D1; ADR-0002 D8)

**Forbidden Approaches**
- The kit and HUD emit no signal and hold no Deferrer. (ADR-0011 D6)
- A kit piece connects no engine signal and has no `_gui_input`. (ADR-0011 D3)
- Never `.connect(` in `src/ui/`. (ADR-0011 Guidelines)
- Never a Container, Theme resource or Label in a kit piece. (ADR-0011 D2, D3)
- Never root stretch, `content_scale_factor`, `oversampling_override`, MSDF fonts, `gui_disable_input` or erasing `ui_*` actions. (ADR-0011 Alternatives)
- Never write `scale`, `rotation` or anchors. (ADR-0011 Guidelines)
- A type, enum or constant declared in a `KitPiece` subclass never reuses an enum or constant name of `Control`, `CanvasItem`, `Node` or `Object` (hence `KitPiece.AnchorTo`, not `Anchor`). (ADR-0011 Key Interfaces; ADR-0011 amendment 2026-12-13)
- Interface code never reads the camera. (ADR-0011; registry `interface_reading_camera`)

**Performance Guardrails**
- HUD: 0.5 ms; opening a screen: 33.3 ms or less. (ADR-0013 D4 row 10, D6)

### Combat presentation and the camera (ADR-0017, ADR-0004)

**Required Patterns**
- Combat presentation's step in f6_present comes before Sound's. (ADR-0004 D2)
- Combat presentation writes the kick's two angles every frame, before `picture_point`. (ADR-0017 D5, Guidelines)
- Camera3D and `get_camera_3d` appear only under `src/render/`; `Camera3D.new()` only in `render_bridge.gd`. (ADR-0017 Guidelines)
- The one `Camera3D` is written once a frame, through `_write_camera` in the render bridge. (ADR-0017 D6; ADR-0002 Key Interfaces)

**Forbidden Approaches**
- `ViewKick` and `PictureView` appear only in `src/render/`, `src/presentation/combat/` and `src/app/`. (ADR-0017 Guidelines)

**Performance Guardrails**
- Combat presentation: 1.0 ms, 96 pieces. (ADR-0013 D4 row 11)

---

## Global Rules

### Naming Conventions

| Element | Convention | Example |
|---|---|---|
| Classes | PascalCase | `PartyViewKeeper` |
| Variables, functions | snake_case | `step_shots` |
| Private members | leading `_` | `_announcing` |
| Constants | SCREAMING_SNAKE (never a gameplay value) | `MAX_FRAME_TIME` |
| Signals | past tense, unique | `area_left`, `strike_resolved` |
| Handlers | `_on_<signal>` | `_on_area_left` |
| Files, folders, scenes | snake_case | `frame_loop.gd`, `hud.tscn` |
| Data files | `<slug>_<name>.json` in `assets/data/<slug>/` | `world_collision_knobs.json` |
| Rule files | `<slug>_formulas.gd`, `<slug>_rules.gd` | `party_formulas.gd` |

Sources: `project.yaml` naming; ADR-0006 D2, D3; ADR-0007 D1; ADR-0018 D1.

### Performance Budgets

| Target | Value | Source |
|---|---|---|
| Reference machine | a class: 2019 laptop, UHD 620 or Vega 8 | ADR-0013 D1 |
| Target | 60 fps; p95 16.67 ms or less, p99 25 ms or less | ADR-0013 D2 |
| Floor | 30 fps; p99 33.3 ms or less | ADR-0013 D2 |
| Game code total | 7.15 ms (rows 1 to 15) plus a 1.0 ms reserve inside it | ADR-0013 D4 |
| One step in a named worst frame | up to 4 times its row | ADR-0013 D4 |
| Named worst frames with a ceiling of their own (rare frames) | (f) the party's walker at its bound, 2.2 ms; (h) the busy frame, 36 bearers changed, 2.0 ms (proposed, advisory); (i) withdrawn | ADR-0013 Revision 2026-12-14, amendments 2026-12-14 (b) and (d) |
| Interval frame (recurs at a stated rate bound) | at most 4 times its step's one-frame line; its mean excess over that line at x 1.5 charged to the 1.0 ms reserve, charges added where two can share a frame; judged by S2's p95 on the class | ADR-0013 D4, amendment 2026-12-14 (d) |
| Interval frame (1), the activity cut | at most once a job; 1.6 ms ceiling; charge 0.43 ms of the reserve on the container fixture (proposed, advisory) | ADR-0013 amendment 2026-12-14 (d) |
| Proposed times | advisory, never block | ADR-0013 D3 |
| Counts | blocking | ADR-0013 D3 |
| Creatures Active (`creatures_active_max`, was `creatures_awake_max`) / paths a frame / probe rays / shots | 24 / 1 / 12 / 64 | ADR-0013 D8; ADR-0020 D8 |
| Place load / longest F0 slice / first 10 s | 5 s / 8 ms / no frame over 50 ms | ADR-0013 D6 |
| Start-up | 3 s target, 10 s ceiling | ADR-0013 D6 |
| Memory ceiling | 2048 MB | ADR-0013 D12 |
| Rendering row | 9.5 ms main thread, 14 ms GPU (proposed, advisory) | ADR-0013 D4 row 16, D5 |
| Draw calls / primitives in a place's worst view | 1,000 / 300,000 (blocking counts) | ADR-0013 D5 |
| Instance uniforms | `instance_uniform_max` 200: figures 24, parts 16, cards 96 | ADR-0013 D5; ADR-0002 Key Interfaces |
| Figures row (0.5 ms) and figure caps | **Blocked until ADR-0014 is accepted** | ADR-0013 D4 row 15, D8 |
| Save size and time | 2 MB, written in 500 ms or less on the reference class, never in a play frame; measured with every place at ADR-0020's counts | ADR-0013 D6; ADR-0003 Performance |
| Benchmark run | waits for ADR-0002's acceptance story to set `gl_compatibility` (its precondition); flags any other method | ADR-0013 D9; ADR-0002 Performance Implications |

Vsync is on in play. (ADR-0013 D2)

### Approved Libraries and Addons

- None approved. The test runner in `tests/` is the project's own (it stands in for gdUnit4). Adding a library needs a record.

### Forbidden APIs (Godot 4.7.2)

Removed or changed in the pinned engine (from `docs/engine-reference/godot/`), plus those the records ban:

- `yield`: use `await` (and never `await` inside a step or on a signal, ADR-0004 D2, ADR-0006 D5).
- String `connect("signal", obj, "method")` and `emit_signal(`: use `signal.connect(handler)` in wiring only, `signal.emit(...)`.
- `instance()`: use `instantiate()`.
- `get_world()`: use `get_world_3d()`.
- `OS.get_ticks_msec` and every `Time.get_ticks_*` outside FrameTimer (ADR-0013 D7).
- `duplicate()` for nested data: use `duplicate_deep()`.
- `RichTextLabel.UPDATE_WIDTH_IN_PERCENT` and `width_in_percent`: use `UPDATE_WIDTH_UNIT` and `width_unit` (4.7).
- `DisplayServer.AccessibilityLiveMode`: moved to `AccessibilityServer`.
- `AudioEffectSpectrumAnalyzer.tap_back_pos`: removed.
- `NavigationServer3D.map_force_update` (ADR-0008 Guidelines).
- `event.device == 0` to tell keyboard or mouse (ADR-0009 D4).
- Untyped `Array` or `Dictionary` in any signature (ADR-0018).
- `$NodePath` lookups in a hot path; reach nodes through `setup` references (ADR-0005 D2).
- 4.7 behaviour to code for: an override of a typed method returns explicitly; writing an element of a packed array no longer calls the setter; `AudioStreamPlayer2D/3D.area_mask` defaults to 0; `LookAtModifier3D.relative` defaults to false, so set it; Jolt `WorldBoundaryShape3D` plane sign is flipped; `FileAccess.store_*` returns bool. Lambdas capture locals by value.

### Cross-Cutting Constraints

- Doc comments on every public API. (coding-standards)
- Every gameplay value is data; no hardcoded tuning numbers. (ADR-0007 D1, D5; ADR-0013 Guidelines)
- Every shown word comes from Text. (ADR-0007 D9)
- Time comes only from `ClockView`; randomness only from a handed `ChanceSource`. (ADR-0004 D5; ADR-0005 D7)
- Nothing is found by lookup; everything is handed by App. (ADR-0005 D1)
- Commits use Conventional Commits and name the story or task ID. (coding-standards)
- The CI ban check `tools/ci/spine_check.sh` fails the build on the greps the records list. (ADR-0005 G1; ADR-0004 G4)

---

## Test Rules

- Run everything with `bash tests/run.sh` (headless, `--fixed-fps 60`); exit 0 pass, 1 fail, 2 none found, 3 script error or leak, 124 timeout. (tests/README.md)
- Unit suites: `tests/unit/<system>/<system>_<feature>_test.gd`, extending `"res://tests/support/test_case.gd"`. (tests/README.md; test-standards)
- Integration suites go in `tests/integration/<system>/`; the place harness in `tests/harness/`. (tests/README.md; ADR-0008 D12)
- Test names are `test_<scenario>_<expected>`, written arrange, act, assert, with `before_each`/`after_each`. (test-standards)
- Tests are deterministic: no machine time, no unseeded chance. (coding-standards; ADR-0004 D10; ADR-0005 D7)
- Drive the loop with `ManualClockSource`, `FrameLoop.setup(driven_by_engine = false)` and `run_frames`. (ADR-0004 D10)
- Unit tests do no file or network I/O: use `MemoryDataSource`, `MemoryPlaceFiles` and factories in `tests/support/factories/`. (ADR-0007 D12; ADR-0008 D12)
- Every base a play module holds has a fake in `tests/support/fakes/`, as named in ADR-0018 G11. (ADR-0005 D3; ADR-0018 G11)
- Call `teardown()` in `after_each`; a WeakRef test checks a clean end. (ADR-0005 D10)
- `tests/run.sh` gives each run a throwaway `user://` (`XDG_DATA_HOME`); a test that boots App checks it runs there, headless, and never touches real user files. (ADR-0005 review record; boot rulings)
- A test that must see a real `quit()` runs App in a child engine process (`OS.get_executable_path()`) and reads its output and exit code; no quit seam is added to App. (ADR-0005 D10; boot rulings)
- A fault logged in a test fails it. (ADR-0006 D5)
- Blocking suites assert work done, never time taken; `tests/perf/run_perf.sh` is advisory and never part of `tests/run.sh`. (ADR-0013 D10)
- Picture tests live in `tests/picture/` and run with `bash tests/picture/run_picture.sh` under xvfb, never in `tests/run.sh`; a view passes at a mean difference under 2 in 255 with under 0.1% of pixels off by more than 12 against `tests/picture/kept/<view>.png`, a view it could not compare (no kept picture, blank, not `gl_compatibility` on llvmpipe) is NOT RUN and never passed, and a kept picture is replaced only with `--keep <view> --reason "..."`, which logs it in `tests/picture/kept/REPLACED.md`. (ADR-0002 Validation 1; period rendering lead ruling 5; picture test)
- Save tests drive `SaveFile` through its injected file-operations object (stopped writes, failing renames); each format step has a committed old save and a frozen fixture world; CI runs D9's barred-call text check over `src/persistence/` and the field-table snapshot check. (ADR-0003 D8, D9, D10; Validation 6, 8, 9)
- A regression test is watched failing before the fix. (test-standards)
- Player-visible stories keep a screenshot in `production/qa/evidence/`. (coding-standards; ADR-0013 D11)

---

## Blocked Until Accepted

| Part | Rests on | Where |
|---|---|---|
| Baked chunks, manifests, baked-place loading, real-place stories | ADR-0001 | ADR-0008 D3, D11; ADR-0010 |
| Figures row, figure caps | ADR-0014 | ADR-0013 D4 row 15, D8 |
| Creature view fields for Figures | ADR-0014 | ADR-0018 D11 |
| App Boot stage 10 (d) Figures and its `mover_feet`, (e) the world's figures node | ADR-0014 | ADR-0005 D9 |
| Wiring 16 (Figures: area_left) | ADR-0014 | ADR-0006 D4 |
| f6_present step of Figures | ADR-0014 | ADR-0004 D2 |
| Room sound through LoadedPlace.room_sound_view (rooms come from the baked manifest) | ADR-0001 | ADR-0012 D9, D14; ADR-0008 Key Interfaces |
| The bake side of rendering: per-vertex `s` and haze colour, rooms and layers, `shadow_keep`, the manifest's sun and haze figures | ADR-0001 | ADR-0002 "What this record asks of ADR-0001" |

Unblocked 2026-12-14 (ADR-0003 Accepted): `src/persistence/`, the store and `FieldWriter`, the collect step, the master seed through a save, store calls and `set_place`, Movement's saved fields, the Settings write method and barred list, the save budget, and ADR-0018's save-touching parts.

Unblocked 2026-12-13 (ADR-0002 Accepted): `src/render/`, `WarmUpTask`, the render bridge on `place_loaded` (wiring 19) and its `f6_present` step, `WorldDisplay` and the world picture, the camera write, `ViewKick`, `PictureView`, render-data knobs, the rendering budget rows and the benchmark's renderer precondition, Boot stage 10 (b) and Combat presentation's `view_kick` and `picture_view` at (d), and the party view node at (e).
