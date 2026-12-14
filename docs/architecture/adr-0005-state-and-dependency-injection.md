# ADR-0005: State management and dependency injection

## Status

Accepted

> Accepted on 2026-12-13 by the owner's own word, set by the coordinating agent (the
> template's rule). Asked whether to mark thirteen records accepted (ADR-0004 to ADR-0013,
> ADR-0015, ADR-0017 and ADR-0018, holding back ADR-0014 while a new way of making creatures
> is tried), the owner answered "Yes". The reviews are in this record's Review record.
> The gate on acceptance is met: ADR-0004 was accepted the same day with the names this
> record uses (`ModeAsker`, `ModeChoices`, `GameFlow._init`, `start`).

## Date

2026-12-12

## Last Verified

2026-12-12 (both forms), against Godot 4.7.2.stable.official.ed1daf0bf, Linux, headless, in the
agents' cloud container. Probes are kept in `prototypes/adr-probes/adr-0005/` (the reviewer's in its
`review/` folder). Each ran
as `godot --headless --path <folder> -s <probe>.gd` after `--import` (P7, P8: a main scene, `--fixed-fps 60`).

| Probe | What it showed (all MEASURED) |
|---|---|
| P1 `@abstract` (`p1_*.gd`, `--check-only`) | `Base.new()` in code: parse error. A subclass missing an override: parse error when it loads. A base may declare signals; a fake inherits and emits them; a variable typed on the base takes fake and real. **`load("base.gd").new()` makes an abstract instance with no error; its abstract method runs nothing and returns `null`.** A subclass with no `_init` inherits the base's `_init` parameters |
| P2 nodes (`p2_nodes.gd`) | A `Node` with `_init(p)` works in code; in a packed scene `instantiate()` errors and returns a plain `Node` **without the script**. With `setup` before `add_child`: `_init`, `setup` (not in tree, `@onready` null), `_enter_tree`, `_ready` (child set); the same for a scene root from `instantiate()`. With `setup` after `add_child`, `_ready` runs first |
| P2b nested (`p2b_nested.gd`: `Root/Panel/Piece` and a sub-scene `Root/Sub` with child `Inner`) | After `instantiate()`, before `add_child`: `get_node("Panel/Piece")`, `%Piece` and `find_children("*", "NestedPiece")` reach descendants (the last also finds `Inner` inside the sub-scene). `%Inner` is not reachable from the outer root; the sub-scene's root reaches it. Order: `Piece.setup`, `Inner.setup` (by the sub-scene root), then `_ready` of `Piece`, `Inner`, `SubRoot`, `Root`, each seeing its `setup` done |
| P3 refill | In place: same instance, new values seen, connection kept. Replaced: the holder reads the old object; the new one has no connection |
| P4 lifetimes (`p4_teardown.gd`) | No cycle: a plain method connection; a stored method `Callable`. A leak until `teardown`: `method.bind(self)`, a lambda using members, a `var` back. After `teardown` all freed (`WeakRef`). `OBJECT_ORPHAN_NODE_COUNT` and `Node.get_orphan_node_ids()` count orphans. Leaks print "ObjectDB instances were leaked" at exit |
| P5 static state, ban check (`spine_grep.sh`) | A `static var` keeps its value across instances. A `const` container is read-only. The ban check found all 26 planted lines and nothing in a clean tree where App and Settings reach the root and an input reader calls `get_viewport().set_input_as_handled()` and `gui_get_focus_owner()` (re-run 2026-12-13 after narrowing) |
| P6 RNG | `int` multiply wraps modulo 2^64; FNV-1a 64 gave the published values. `seed` reads back exactly (0, 1, 2^53 - 1, -1, -2^63) and resets the state on the same object. A restored `state` repeats the sequence. Two generators do not disturb each other |
| P7, P8 quit | After `quit()` in `_process` the frame finishes; children get `_exit_tree` last first, still in the tree; then `App._exit_tree`, where children are out of the tree (`get_tree()` null). `teardown` before `quit()` runs with them in the tree |
| The review's probe (`review/p.gd`) | `float(2^32 - 1) / 4294967296.0` is 0.99999999976716936, below 1; `randi() / 4294967296` (an `int` divisor) is always 0. JSON: `9007199254740991` parses as a `float` whose `int()` is exact; that `float` stringified without `full_precision` gives `9007199254740991.0`, which does not come back equal |

No name this record adds is a member of `Object`, `RefCounted`, `Node`, `Resource`, `CanvasItem`
or `Control` in the 4.7.2 class reference (`godot --doctool`).

Not measured: Windows or macOS; release builds; the cost of a whole Boot.

## Decision Makers

The coordinating agent of the architecture work, and the agent who wrote this record (the
lead-programmer role). The owner has delegated design and technical decisions to the agents and
may overrule any of them. Reviews are listed in the Review record.

## Summary

The game has no autoloads and no service lookup: `App` in `src/app/` builds every service once, in
Boot stages, into a typed `Services` record, and hands each on. A `RefCounted` takes its
dependencies in `_init`; a `Node` in `setup()`, called before `add_child`, and a scene root's
`setup` hands on to its own descendants; two modules that need each other are joined once by
`bind_*`. Faked dependencies are typed by narrow `@abstract` bases with no state; a capability
(asking for a mode, writing the clocks) is an object handed out at Boot, never a name. Objects live
from Boot to quit and are refilled in place; continuous values reach the store only through
`SaveWriter`s at Save and load's `collect()`, facts are written through. Chance comes from named
streams seeded by FNV-1a 64 of the 53-bit master seed. Every module with links has `teardown()`,
which App runs after the last frame and before it quits.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (GDScript construction, object lifetime, scene tree entry and exit order, random numbers) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (`@abstract` is 4.5, past the model's knowledge; `VERSION.md`) |
| **References Consulted** | `VERSION.md`, `breaking-changes.md`, `current-best-practices.md`, `deprecated-apis.md`; none covers construction order, nested `setup`, lifetimes, `static var`, exit order or RNG state (NOT SOURCEABLE), so each is probed. The 4.7.2 class reference was searched for every API and added name |
| **Post-Cutoff APIs Used** | `@abstract` (4.5; P1). `Node.get_orphan_node_ids()` (in the 4.7.2 reference; P4). Nothing else newer than 4.4 |
| **Avoided** | Autoloads; engine singletons for our objects; root and group lookups; `static var`; loading a script by path; global random functions; `RandomNumberGenerator.randf()` for `next_float`; `String.hash()` for seeds; `assert` as a guard (stripped from release builds, from memory, not verified) |
| **Verification Required** | On every engine upgrade: P1 (a missing override stays a parse error; `load(...).new()` of an abstract script), P2b, P4, P6 (FNV vectors, `seed`/`state`), P8 |

> Knowledge Risk is HIGH. This record must be validated again if the project moves to another
> engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004 (Accepted), ADR-0003 (Proposed: what a save holds; the part resting on it stays blocked until it is accepted) |
| **Enables** | ADR-0015, ADR-0017, ADR-0018 (Boot stages, bases, capabilities); ADR-0006 (listeners wired by App's `Wiring.wire_<module>()` and undone by `teardown()`); ADR-0007 (its A1 to A5, confirmed in Decision 2); ADR-0008 (World structure a `Node` set up with a `CollectStep`; it implements this record's `PlaceTasks`, given to Save and load by `bind_places`); ADR-0009, ADR-0010, ADR-0011, ADR-0012 (their modules take this record's shape) |
| **Blocks** | Every Milestone-1 story. First: `Log`, `ChanceStreams`, `Services`, `App` stages 1 to 5, the ban check |
| **Ordering Note** | ADR-0004 gives the step signature, `FrameLoop`, `ClockView`/`ClockWriter`, `ClockSource`, `AppExit`, `LoadingTask`, `ModeRequests`, `ModeAsker`, `ModeChoices` and `GameFlow.start`; this record decides who builds and holds each, in which stage. ADR-0003 gives `WorldState` and `SaveFile`; this record decides who holds the store and who writes to it when. ADR-0003's encoding of a whole number (an `int` stored, read and written back as an `int`) is what keeps the master seed exact through save and load (Decision 8) |

## Context

### Problem Statement

Forty-seven systems need each other's services; the coding standards ask for injection over
singletons and for every public method to be unit-testable; a load must reach every holder of the
store, the streams and the party without rewiring. Every constructor and test double in the game
takes the shape decided here, so "where does this state live, who may write it, how does a test
replace it" needs one answer.

### Current State

No game code exists. The architecture document (version 3) sketches it in § 5.1, § 6.1, § 6.2,
§ 6.8, § 9, § 11.2 and § 13. It leaves the rules, `SaveWriter`, `CollectStep` and `LogSink`, and
how teardown is proved, to this record.

### Constraints

- GDScript has single inheritance: a module that extends a narrow base cannot also extend another.
- Gameplay systems are plain `RefCounted` objects that run in unit tests without a tree (§ 4).
- ADR-0003: one store from Boot to quit; a failed read leaves it as it was; `master_seed` in
  [0, 2^53 - 1]. ADR-0004: one `_process`; steps `func(clocks: ClockView) -> void`.
- ADR-0007: a module is handed its own sealed records, never the catalog.

### Requirements

- A programmer can write App, any constructor and its test from this record.
- Every piece of play state has one owner and one way a test replaces it.
- Holders keep their references across new game, load and "Try again".
- A test leaves nothing behind and can prove it.

## Decision

### Decision 1: no autoloads, no lookup, no global state; one composition root

`project.godot` has no `[autoload]` section. The main scene `src/app/app.tscn` holds only `App`
(`extends Node`). No code in `src/` finds a service by name or place: no engine singletons for our
objects, no `/root` path, no group lookup. Only `src/app/` and `src/settings/` may reach the root as a
lookup (`get_tree().root`, `Engine.get_main_loop()`, or `get_viewport()` / `get_window()` followed
by `get_node`, `get_child`, `find_child` and the like), for window size and mode. A bare
`get_viewport()` for an engine service is allowed anywhere (ADR-0009's
`get_viewport().set_input_as_handled()`, a screen's `gui_get_focus_owner()`). No global state: no `static var` (P5: it leaks from one test into the next),
no `set_meta`, `Engine.set_meta` or `ProjectSettings.set_setting` at run time. `static func` only
for pure arithmetic (`*_formulas.gd`, `StableHash`, ADR-0007's `from_row`). `const` containers are
allowed (read-only, P5), but a gameplay value is data, never a `const`. A class is built only by its
`class_name`; no script is loaded by path (P1: an abstract script built that way does nothing,
silently). `App` is exempt from the layer rule; nothing depends on it.

The ban check (Guideline 1) enforces what text can show. It cannot see a script held in a variable
and constructed, or global state reached some other way; code review covers those.

### Decision 2: how a class receives its dependencies

| Kind of class | How |
|---|---|
| `RefCounted` module or service | `_init(...)`, typed. Stored once in `_`-prefixed `var`s, never reassigned. `GameFlow` too (ADR-0004's fix pass took this ask; ADR-0004 is Proposed) |
| `Node` (FrameLoop, InputReader, World structure, RenderBridge, Sound, the kit, HUD, Combat presentation) | `setup(...)`, typed, called by its creator **before** `add_child`. A `Node` never has `_init` parameters (P2: a scene cannot pass them and drops the script) |
| A scene's root | `instantiate()`, `setup(...)`, `add_child` (P2) |
| A Node base class whose subclasses have their own `setup(...)` | Its setter is `setup_<base>` (the kit's: `setup_piece(parts)`); GDScript refuses an override with other parameters (ADR-0011's probe). It is a `setup` in every rule: called by the root's `setup` before `add_child`, with the `_set_up` guard |
| A node nested in a scene | **Default: it takes no service.** It is display only; its scene's root pushes values to it (a text, a size, a picture) from the root's own step or handlers. **Where it needs what the root was handed** (a kit piece needing the units, `Text` and the focus owner; ADR-0011 says which): the root's `setup` calls the descendant's `setup` (or `setup_<base>`) before `add_child`, passing on only what the root was given. It finds the descendant by a relative path or a `%UniqueName` of its own scene (P2b). The root of an instanced sub-scene is set up by the enclosing root like any descendant, and its own `setup` then sets up its own descendants; a root never reaches past a sub-scene's root (P2b: `%` names stop there, `find_children` does not, so it is not used for this) |
| `App` | `setup(prefilled: Services)` is optional (Decision 10) |
| Pure arithmetic | `static func`, data as arguments |
| Two modules that call each other | Each built with what it can take, then joined once by `bind_*(narrow_base)` from App |

Rules:
- **`setup` stores references and calls `setup` on its own descendants; nothing else of theirs.**
  In every rule and check, `setup` includes `setup_<base>`.
  It does not touch the tree or `@onready` members. Every `Node` that takes `setup` keeps a
  `_set_up` flag, and its `_ready` logs a fault and wires nothing if it is false. P2b: children get
  `_ready` before their parent, each seeing its `setup` done.
- **`bind_*`** is called once by App at Boot; a second call logs a fault and changes nothing.
  Before it, a method that needs the partner logs one fault and does nothing. A test of one side
  binds the other side's recording fake (a Hits test binds a `RecordingConditionLayer`). The pairs:
  Hits and Conditions (§ 3.3); Save and load and World structure
  (`SaveAndLoad.bind_places(places: PlaceTasks)`, the base declared here and implemented by World
  structure's adapter, ADR-0008; World structure is a `Node`, so this
  pair is no reference-count cycle).
- **Hits and Conditions hold each other in a `var` and form a real cycle** (P4). It is kept on
  purpose: removing it means a `ConditionLayer` adapter that inherits `ConditionsView`'s nine
  signals and never emits them, so a listener wired to the adapter by mistake would hear nothing,
  silently. A cycle that `teardown` breaks, with a test proving it (Validation 12), is the smaller
  risk.
- **A soft dependency** is passed as `null`, checked once, and its doc comment says what the module
  does without it.
- **Data** (ADR-0007, confirmed): A1, App builds one `DataCatalog` (stage 2) and one `Text`
  (stage 3), never replaced, `Text` refilled in place on a change of language. A2, a module is
  handed its own sealed records in `_init`/`setup`, never the catalog, a path or a dictionary; the
  only holders of the catalog are App and `Settings`, which uses `DataCatalog.check_text` for the
  options file (ADR-0007 Decision 11). A3, App constructs each module's `Schema` with no arguments
  and passes them all to `load_all` at stage 2. A4, `Log` is injected (Decision 9). A5, `Text` is
  handed by `setup` to every Node that shows words.
- **Parameter names**: the log is `logger`; no parameter is named `log`, `seed`, `name` or `call`.

### Decision 3: narrow `@abstract` bases, and adapters for a second role

What a test fakes is held, everywhere, as a narrow `@abstract` base:

| Base | Implemented by | Fake (`tests/support/fakes/`) | Declared in |
|---|---|---|---|
| `ClockSource` | Game flow (adapter) | `ManualClockSource` | ADR-0004 |
| `AppExit` | App (adapter) | `RecordingAppExit` | ADR-0004 |
| `LoadingTask` | each task | `ScriptedLoadingTask` | ADR-0004 |
| `ModeRequests`, `ModeChoices` | Game flow | `RecordingModeRequests` | ADR-0004 |
| `DataSource` | `ResDataSource` | `MemoryDataSource` | ADR-0007 |
| `WindowSize`, `KitLayers` | App's adapter over the root window; the kit (adapter) | `FixedWindowSize`; a recording layers view | ADR-0011 |
| `PlaceTasks` | World structure (adapter, ADR-0008) | `RecordingPlaceTasks` | here |
| World structure's file source (a `Services` field ADR-0008 adds) | its threaded loader | its synchronous loader | ADR-0008 |
| `ChanceSource` | `SeededChance` | `FixedChance` | here |
| `LogSink` | `ConsoleLogSink` | `RecordingLogSink` | here |
| `SaveWriter` | each saving module (adapter) | `RecordingSaveWriter` | here |
| `CollectStep` | Save and load | `RecordingCollectStep` | here |
| `WorldQuery`, `NavQuery` | `PhysicsWorldQuery`, `ServerNavQuery` | `FakeWorldQuery`, `FakeNavQuery` | § 13.3; ADR-0010 |
| `PartyStats`, `PartyPools` | Heroes and party | `FakeParty` | ADR-0018 |
| `StrikeSink` | Hits | `RecordingStrikeSink` | ADR-0018 |
| `ConditionsView`, `ConditionLayer` | Conditions | `FakeConditionsView`; `RecordingConditionLayer` | ADR-0018 |
| `HarmReceivers` | App's `Receivers` router over two adapters | `RecordingReceivers` | ADR-0018 |
| `CoverSource`, `OpenSource` | Hero actions; Creature behaviour (adapters) | `FixedCover`; `FixedOpen` | ADR-0018 |
| `PartyBuildPart` | Hits, Conditions (adapters) | `RecordingBuildPart` | ADR-0018 |
| `HeroUses`, `CreatureMaker` | Hero actions; the roster (adapters) | `RecordingHeroUses`; `RecordingCreatureMaker` | ADR-0018 |
| `EyePoseSource`, `PartyViewSource` | Movement's `PartyViewKeeper` | `FixedPartyView` | ADR-0017 |
| `PlaceRenderView` | the `LoadedPlace` ledger (view) | `FakePlaceRenderView` | ADR-0008 |
| `OptionsView`, `OptionsEditor` | `Settings` | `FixedOptions`; `RecordingOptionsEditor` | ADR-0015 |
| `SettingsDisk`, `DisplayHost`, `BindingsSource` | `UserSettingsDisk`; `EngineDisplayHost`; App (adapter) | `MemorySettingsDisk`; `RecordingDisplayHost`; `RecordingBindingsSource` | ADR-0015 |
| `FigureEyeSource` | App (adapter: `PartyViewSource.shown_pose(out).origin`) | a fixed eye point | ADR-0014 |
| `InputActions`, `InputHost`, `VibrationRequests`, `InputRequests` | `InputSystem`; `EngineInputHost`; the adapter `InputSystem.vibration()` hands out; `InputSystem.requests()` | `ScriptedInputActions`; `FakeInputHost`; `RecordingVibration`; `RecordingInputRequests` | ADR-0009 |
| `SoundRequests` | Sound | `RecordingSoundRequests` | ADR-0012 |
| `VoiceOutput`, `ListenerView`, `TakeLoader` | `EngineVoiceOutput`; App (adapter); `ResTakeLoader` | `RecordingVoiceOutput`; a fixed listener view; `ToneTakeLoader` | ADR-0012 |
| `ReaderState`, `HeroPicks` | App (adapter); Hero actions (adapter) | `FakeReaderState`; `RecordingHeroPicks` | ADR-0011 |
| `PartRegistrar`, `BlockReporter`, `BodyGroundView` | `MoverRegistry` (views) | a recording registry view | ADR-0010 |
| `StrikeIssuer` | each issuer (adapter) | a recording issuer | ADR-0010 |
| `FigureStateSource`, `GroundLightSource` | App (adapters, made once, handed to Figures) | fakes in Figures' tests | ADR-0014 |

`FigureLightView` is a concrete read view the other way round: Figures makes it, and Combat
presentation reads it (`figures.light_view()`, handed at stage 10); Figures reads nothing of Combat
presentation. `CollisionKnobs`, `NavClass` and `GroundKind` are data read at stage 2 (ADR-0010).

Rules for a base:
1. **No state, no `_init` parameters** (P1: a subclass inherits the base's `_init` parameters).
2. **It declares every signal its listeners connect to** (LP-S1); fakes emit them (P1).
3. **Every method a holder calls is on the base**; a fake missing one does not load (P1).
4. **A second role is an adapter.** A module whose class already extends a base hands out a small
   object for the other role (`HeroesAndParty.party_pools()`, every `save_writer()`, `App.app_exit()`),
   made once in `_init` (or `setup`) and kept, so every holder gets the same one. **The adapter
   holds `Callable`s of the owner's methods, never the owner in a `var`** (P4: a stored method
   `Callable` keeps nothing alive; a `var` back is a cycle). It checks `is_valid()` and logs a
   fault if the owner is gone.
5. Every type that travels in a signal is a global `class_name` (ADR-0006): no record of this
   record's is an inner class, and the adapters, which never travel in a signal, may be.
6. Everything not faked (Roster, `Deferrer`, `DataCatalog`, `WorldState`, `MoverRegistry`) is held
   as its concrete class and built for real in tests with injected data.

### Decision 4: a capability is an object you were handed, never a name you may type

A right to change what one owner guards is an object App hands out at Boot; the owner checks the
object's identity. Who holds which, now:

| Capability | Made by | Handed to | Stage |
|---|---|---|---|
| `ModeAsker` (ADR-0004), one each | App | Save and load (Saving, a load's Loading); World structure (Crossing and Loading of a place change); the kit, one per screen owner (35 Title, 32 to 34 when designed); Game flow keeps its own private one | 10 (Game flow's: 5) |
| `ModeChoices` (ADR-0004) | Game flow | The interface layer only (the kit and its screens) | 10 |
| `ModeRequests` without a token | Game flow | Listeners (Input, the kit, World structure), and Combat presentation for `slow`, which takes no asker; Sound hears only `top_changed`, connected by App | 6 to 11 |
| `ClockWriter` | App | Game flow only (a test's `ManualClockSource` in a test) | 1 |
| `FieldWriter` (ADR-0003) | `WorldState.register` | The registering module; the `chance` writer to the new-game task only | 7, 9, 10 |
| `ViewLending` (ADR-0017) | Movement's keeper (`lending()`) | Staged-mode owners only (39, when built; tests) | 10 |
| `OptionsEditor` (ADR-0015) | `Settings` | The options and bindings screens' owner only (35, when built) | 10 |
| `InstanceSlots` (ADR-0002) | App | Figures, the parts' owner, Combat presentation | 9 |
| `PartMover` (ADR-0010) | `MoverRegistry`; App takes it when it builds the registry | The parts' owner only (system 14, when built); App holds it until then | 9 |
| `PartRegistrar`, `BlockReporter` (ADR-0010) | `MoverRegistry` | World structure's loader and `free_all` only; Movement and Creature behaviour's push only | 9, 10 |

Rest shrines (15), People (38), Staged entrances (39) and Title (35) get a `ModeAsker` each when
designed. A module never passes on, stores another's, or makes a capability. The launch is no
request: App calls `GameFlow.start(...)` (ADR-0004), so App needs no `ModeAsker`.

`WorldState.register` returns a per-owner `FieldWriter` (ADR-0003 Key Interfaces); every store
write goes through it, and it refuses kinds not registered through it. ADR-0010's `PartMover` is the
parts' write capability. A unit test per writing module checks it sets only kinds it registered
(Validation 8).

### Decision 5: one owner per piece of state, and what each does on new game, load, "Try again"

The owner is the only writer; others read through a view or a narrow base, ask by a command inside
a step, or listen. A holder keeps a reference, never a copy of another owner's value across a
frame. No module assigns another module's `var`, array or store field.

Every object App builds lives until quit. When its contents must change, the owner refills it in
place; no holder ever receives a new instance (P3: a holder of a replaced object reads the old one
and hears nothing from the new). Refill methods are the owner's (names in its stories), called only
from a `LoadingTask` slice or the owner's own handler, and announce only what its GDD says.

| Owner | Saved by | New game | Load | "Try again" (combat room) | A test replaces it by |
|---|---|---|---|---|---|
| Game flow (6): modes, clocks, play time | `SaveWriter` (play time) | play time 0 on `WorldState.loaded` | play time from the store on `loaded` | as new game | `RecordingModeRequests`, `ManualClockSource` |
| `ChanceStreams` | not saved | `reseed(fresh seed)` | `reseed(saved seed)` | `reseed(fresh seed)` | `FixedChance`, `SeededChance` |
| `WorldState` | is the save | `clear()` in place (emits `loaded` with an empty report), then the master seed through the `chance` writer | `SaveFile.read`: checked in a scratch store, **copied into the one store in place** on success (ADR-0003 Decision 12) | as new game | the real one |
| Heroes and party (7) | `SaveWriter` (rule-2 record only) | building step, first party (rule 22) | building step from the store (rule 20) | building step, first party | `FakeParty` |
| Movement (2) | `SaveWriter` (rule 23; its area is World structure's) | `place_at(arrival)` | `place_at(saved)` | `place_at(arrival)` | real, `FakeWorldQuery` |
| Hero actions (8) | nothing (rule 30) | rebuilt from the party (rule 30) | same | same | real |
| Hits (9) | nothing (rule 28) | shots spent on `area_left`; accounts emptied on `party_ready` | same | same | real, `FixedChance` |
| Conditions (10) | `SaveWriter` (rule 25) | rebuilt empty in the building step | rebuilt from the store (rule 25) | rebuilt empty | `RecordingConditionLayer`, or real |
| Creature behaviour (12) | nothing this pass (rule 40) | made from placements | same | same | real, `FakeNavQuery` |
| Roster (13) | nothing this pass (rule 24) | made from placements | same | same | real, records |
| World structure (3), `MoverRegistry`, cell states | writes through `game/world.place`, cells (ADR-0008) | leave and load place tasks | same | same | a test place, the synchronous loader (ADR-0008) |
| Save and load (27): slots, pending save | the file | builds the list | builds the list | none | `RecordingCollectStep` (for World structure) |
| Input, Settings, `Text`, `DataCatalog`, Sound | not play state | untouched | untouched | untouched | recorded input, memory sources, `RecordingSoundRequests` |
| HUD (30), Combat presentation (31) | nothing (HUD 42, CP 54) | pieces dropped on `area_left`; HUD redraws on `party_ready` | same | same | harness scenes |

A new game, a load and "Try again" each end in a building step whose last announcement is
`party_ready`, so every holder that keeps a picture redraws from queries then.

### Decision 6: the save store, write-through and the collect step

**Who holds `WorldState`**: World structure (all the time, ADR-0008), Save and load, Game flow (to
read back its one field on `loaded`), the new-game and load tasks, and later the write-through
owners (14, 23, 38, 47). A module that saves only continuous values does not hold it; it keeps its
`FieldWriter` and gets the store as the argument of `write_to`, for reads only.

**Registration**: every module that keeps a saved field has `register_fields(store: WorldState)`,
called once by App at stage 9 (World structure's and Game flow's at their own stage). It keeps the
`FieldWriter` that `store.register` returns (further fields and kinds through
`FieldWriter.register`) and no reference to the store. A module writes only kinds it registered;
its writer refuses any other.

**Write-through**: a one-off fact is written with its writer's `set_field` at the moment it happens, inside the
owner's step. A continuous value is never written every frame.

**Collect**: a continuous value reaches the store only through its owner's `SaveWriter`:
- `write_to(store)` writes the module's continuous values with its own `FieldWriter.set_field`;
  `store` is read only. It emits nothing,
  defers nothing, calls no other module, changes no state, writes only its own kinds.
- `SaveAndLoad extends CollectStep`. App hands it the writers as an `Array[SaveWriter]` in the fixed
  order: **Game flow, Movement, Hero actions, Conditions, Creature behaviour, Roster, Heroes and
  party**. `collect()` calls each `write_to(store)` in that order and does nothing else.
- **This narrows § 6.8**: its list has six slots and no Game flow. In this pass Hero actions (rule
  30), Creature behaviour (rule 40) and Roster (rule 24) save nothing, so three slots are empty:
  they register no field and have no writer, and App passes only the writers that exist, in order.
  Game flow's play time (rule 21) is added first. The writers now: Game flow, Movement, Conditions,
  Heroes and party. Roster is not handed the store. § 6.8's table is to be amended to match.

**When collect runs**, and nowhere else: before a save, in `f7_between` with the world stopped by
Saving, then `SaveFile.write` (§ 5.3); and before a place unloads, as the first call of the slice
that frees the place, before `area_left` (ADR-0008 Decisions 4 and 8).
That is ADR-0003 Decision 12's first choice: the values are in the store before anything goes.
The task lists for new game, load, crossing and "Try again" are ADR-0008's Decision 4.

**A failed read** returns `FAILED` from the read task and follows Game flow rule 18's failure path,
never back into play; the store is as it was (ADR-0003).

### Decision 7: chance streams, seeds and `reseed`

- Every random number comes from a `ChanceSource` handed to its user. Only `src/core/chance/` uses
  `RandomNumberGenerator`; nothing in `src/` calls the global random functions, `shuffle` or
  `pick_random` (the ban check).
- `ChanceStreams` is built at stage 1, held by App and the tasks that reseed. App asks it for each
  module's stream and hands on the `ChanceSource`. **`play_stream(stream_name)`** makes a play
  stream (unseeded until `reseed`); **`presentation_stream(stream_name, seed_value)`** makes one
  seeded at once and never reseeded. Both cache by name; asking for a name already made as the
  other kind logs a fault and returns the existing stream. Two calls, so a forgotten seed cannot
  turn a presentation stream into one that `reseed` moves.
- **A stream's seed** is `StableHash.stream_seed(seed_value, stream_name)`: FNV-1a 64 over the 8
  bytes of `seed_value` (`PackedByteArray.encode_s64`) then the name's UTF-8 bytes, a signed 64-bit
  `int`. Every bit of a 53-bit seed enters the hash and `RandomNumberGenerator.seed` takes the
  result exactly (P6). The hash is ours because `String.hash()` is not promised stable (§ 9).
- **`reseed(master_seed)`** sets every play stream's `seed` on the same objects (P6), and touches no
  presentation stream. A seed outside [0, 2^53 - 1] logs a fault and changes nothing. A draw from an
  unseeded play stream logs a fault and returns `0.0` (or `lo`).
- **`next_float()` is `float(rng.randi()) / 4294967296.0`**, never `randf()` (the review's probe: at
  most 0.99999999976716936, so always in [0, 1); an `int` divisor would give 0). `next_int(lo, hi)`
  is `rng.randi_range(lo, hi)`, inclusive (P6).
- **`fresh_master_seed()`** draws from a generator that called `randomize()` (the only call of it):
  `master_seed_from(rng.randi(), rng.randi())`, 21 high bits and 32 low bits, in [0, 2^53 - 1].
  Tests check the pure `master_seed_from` on fixed inputs and pass a fixed master seed to the
  new-game task.
- **The streams now**: `hits` (play; Hits rule 25); `sound.takes` (presentation, seed value a
  constant in Sound's knobs data; Sound rule 15); `hud.idle.1` to `hud.idle.4` (presentation, seed
  value the slot, 1 to 4: "seeded with the slot" in HUD rule 11a is read as
  `stream_seed(slot, "hud.idle.<slot>")`, not `seed = slot`); `fx` (presentation, a knobs constant).
  Creature behaviour and Conditions use none (their rule 4 and "it uses no chance").
- **After a load every play stream restarts from the master seed**, so the same save loaded twice
  gives the same draws, and they are the game's opening draws again. The question for the
  game-designer (§ 20) is: **after a load, should play resume each stream where it was saved, or
  restart it from the master seed?** The answer in force is "restart from the master seed". To
  resume, `SeededChance` would expose its `state` (P6: exact) as kept `int` fields of `game/chance`.
- **The master seed through a save** depends on ADR-0003's encoding of an `int` field (stored as an
  `int`, decoded with `int()`, written back from the `int`): the review's probe shows a `float`
  written back without full precision would change it. Validation 16 checks it.

### Decision 8: `Log` is injected

`Log` (`info`, `warn`, `fault`) is built at stage 1 over a `LogSink` and handed in every constructor
as `logger`. No static `Log.` call; no `print` outside `src/core/log/`. Tests use
`RecordingLogSink` and assert faults by count; `NullLog` discards. ADR-0007's sealed records call
`push_error` in a setter (they hold no logger): allowed.

### Decision 9: the composition root, its record and the Boot stages

`App._ready()` runs `BootStages` into one `Services` record. A stage builds a field only if it is
still null. Every module that has `teardown()` is appended to `Services.built` as it is built. A device
handed to one module only (Sound's `VoiceBusPool` and `VoiceOutput`) gets no `Services` field: App
hands it to that module and appends it to `built`.

**What a test may pre-fill.** Only fields typed on a narrow base whose concrete owner App never
calls beyond that base: `log_sink`, `app_exit`, `clock_source`, `data_source`, World structure's file source (a field ADR-0008 adds),
`world_query`, `nav_query`. The rest are concrete because App registers their steps, binds them or
starts them (`game_flow`, `heroes`, `conditions`, ...). So a test that wants a fake for one module
does not go through App: it builds the two or three objects it needs by hand (Implementation
Guidelines, the example). App with pre-filled fields is for the few whole-game tests (the wiring
test, the combat room harness). `RecordingVoiceOutput` has no field: it is for Sound's own tests,
built by hand as in the example; whole-game tests run `EngineVoiceOutput` headless on the Dummy
audio driver (ADR-0012 measures on it).

```
Stage 1  log_sink (ConsoleLogSink), logger; app_exit (App's adapter);
         get_tree().auto_accept_quit = false; clock_view, then clock_writer(view);
         chance (ChanceStreams); physics behaviour check (§ 6.6)
Stage 2  data_source; data (DataCatalog), load_all(root, schemas), each Schema made with no
         arguments. A refused required file stops Boot after stage 3 (Text, for the failure
         screen's words; ADR-0007 Decision 8); GameFlow.start is never called. Then, only
         when Boot goes on: deferrer (its deferred_calls_max from the core knobs record)
Stage 3  text (Text.load_language)
Stage 4  settings = Settings(defs, knobs, data, disk, display, SettingsMigrations.shipped(),
         bindings_spec, logger); settings.load_files() (ADR-0015)
Stage 5  game_flow = GameFlow._init(modes, tuning, clock_writer, clock_view, app_exit, deferrer,
         logger); clock_source = game_flow.clock_source() if still null;
         game_flow.register_fields comes at stage 7
Stage 6  input_reader (setup, add_child); input = InputSystem(defs, tuning,
         InputOptions.from_options(settings), settings.saved_binding_rows(), input_reader, host,
         logger) (ADR-0009; Input alone takes its options in _init, ruling 31);
         settings.bind_bindings(App's BindingsSource adapter)
Stage 7  world_state; save_file; App registers `chance` (`master_seed`, kept, `TYPE_INT`,
         `[0, ChanceStreams.MASTER_SEED_MAX]`) and `require(&"game/chance", "master_seed")`, and
         keeps that writer for the new-game task only; World structure's catalog, cell states,
         nav maps and the `LoadedPlace` ledger (made once, refilled in place; ADR-0008);
         game_flow.register_fields(world_state)
Stage 8  heroes (stat catalogue opens)
Stage 9  WorldDisplay and WorldViewport in the tree; mover_registry (App takes its PartMover);
         world_query (setup takes loaded_place.ground_view()), nav_query; path_queue =
         PathQueue(nav_query, paths_per_frame_max); instance_slots (ADR-0002);
         heroes.register_stats(rows) once per module's stats file, then close_catalogue().
         Then, in this order (ADR-0018): roster; receivers = Receivers.new(
         heroes.hero_receivers(), roster.creature_receivers(), logger); conditions (stats,
         heroes.party_pools(), receivers); hits (receivers, the hits play stream);
         bind_condition_layer, bind_strike_sink; hero_actions; creatures
         (roster.creature_maker(), path_queue, the BlockReporter); movement (its keeper made in
         its _init, read as movement.view_keeper(), ADR-0017). After movement:
         hits.bind_actors(hero_actions.cover_source(), creatures.open_source(),
         movement.push_sink(), creatures.push_sink());
         hero_actions.bind_view, roster.bind_view, creatures.bind_view, each handed the keeper as
         EyePoseSource; heroes.bind_build_parts([hits.build_part(), conditions.build_part()]);
         register_fields(world_state) for each saving module
Stage 10 (a) World structure's file source (ADR-0008); ModeAskers made (Decision 4);
         save_and_load = SaveAndLoad(world_state, save_file, writers in order, game_flow, asker,
         logger).
         (b) render_bridge.setup(render_knobs, keeper as PartyViewSource, view_knobs,
         loaded_place.render_view(), WorldDisplay's SubViewport and TextureRect, logger)
         (ADR-0002); it makes PartyView with its camera, MoverFeet, ViewKick, PictureView.
         (c) VoiceBusPool, EngineVoiceOutput, ResTakeLoader, App's ListenerView adapter (reads
         the keeper's shown_pose, ADR-0012 Decision 14); sound (setup, add_child).
         (d) Without add_child: figures (kinds, knobs, App's FigureStateSource,
         GroundLightSource and FigureEyeSource adapters, render_bridge.mover_feet(), FigureModels,
         instance_slots, logger; ADR-0014's order); combat_presentation (figures.light_view(),
         instance_slots, sound.requests(), render_bridge.view_kick(),
         render_bridge.picture_view(), the keeper as EyePoseSource; its Effects node).
         (e) world (ADR-0008) setup(..., collect_step = save_and_load, figures,
         render_bridge.party_view_node(), the Effects node, ...), which adds the three under
         PlaceRoot; world.register_fields(world_state); App add_child(world);
         save_and_load.bind_places(world.place_tasks()).
         (f) add_child(render_bridge); kit (ModeChoices, input as InputActions and
         InputRequests, sound.requests(), Hero actions' HeroPicks; each screen owner's ModeAsker
         handed with that screen's define); hud (kit.layers(), kit.messages(), the keeper as
         PartyViewSource for at_eyes(), sound.requests(); no PictureView). Last:
         options_handout = OptionsHandout(settings as OptionsView, the seven owners' set_options
         Callables: input, kit, hud, sound, combat_presentation, game_flow, movement, logger);
         options_handout.hand_all(), so every owner holds its options before frame 1 (ruling 31).
         settings goes as OptionsEditor only to the options and bindings screens' owner (system
         35, when built)
Stage 11 Wiring.wire_<module>() in ADR-0006's wiring order, the only place App connects (... 6
         Movement, 6a the keeper: mode_changed to _on_mode_changed R; ... 12 Settings, 12a the
         options handout: options_changed to _on_options_changed R; 13a the settings notice:
         top_changed D; ... 15 HUD, 16 Figures, 17 Combat presentation, 18 Sound, 19 the render
         bridge). wire_figures connects only WorldStructure.area_left to Figures._on_area_left;
         Figures hears no roster signal. WorldStructure.place_loaded goes to the parts' owner D
         (wired straight after World structure) and then render_bridge._on_place_loaded R (19);
         stage 10 connects nothing. Sound's wire connects ModeRequests.top_changed to
         Sound._on_top_changed; Sound is not handed ModeRequests
Stage 12 frame_loop.setup(deferrer, clock_source, clock_view, logger, true, timer), timer an
         ADR-0013 FrameTimer in the benchmark and timing watch, else null; every step in
         ADR-0004 Decision 2's order (PathQueue.serve first in w2_creatures), then App.close_if_asked
         last in f7_between; add_child
Stage 13 game_flow.start(&"boot", launch_tasks, &"exploring"). Start-up is done when this call
         returns, the last statement of App._ready (ADR-0004 Decision 4, Launch)
```

Each stage was walked once against the constructors of ADR-0002, ADR-0008, ADR-0010, ADR-0011,
ADR-0012, ADR-0014, ADR-0015, ADR-0017 and ADR-0018 as they stand: no object is handed before the
stage line that makes it. Stage 9's order is ADR-0018's as asked. Stage 10 is ruling 21's (a) to
(f), then the handout; the keeper (stage 9) and the ledger's views (stage 7) are the only earlier
objects the render bridge takes.

### Decision 10: `teardown()`, and when it runs

Every module that connects a signal, stores a `Callable`, holds a `bind_*` partner, keeps a queue,
or makes engine objects outside the tree has `teardown() -> void`, safe to call twice, which
disconnects what it connected, clears queues and stored callables, sets its partner to null, and
frees what it made outside the tree (the voice bus pool removes its buses by name prefix, § 4.3).
**`teardown()` emits no signal** (a listener may already be torn down).

**At quit.** P8: in `App._exit_tree()` every child is already out of the tree and its `get_tree()`
is null. So App tears down while everything is still in it:
- App's `AppExit` adapter records `exit_after_frame()` and does not quit at once.
- `App.close_if_asked(clocks)` is the last step of `f7_between`, after Save and load. If an exit
  was asked, it calls `teardown()` on `Services.built` in reverse order, **FrameLoop excepted** (it
  is running this step; a Node the engine frees at quit, whose method `Callable`s hold no
  reference, P4), then `get_tree().quit()`. As ADR-0004's P5 measured, nothing runs
  after that frame.
- `App._exit_tree()` is only a report: it does no real work, because P8 showed that work there runs
  out of the tree and prints engine errors (`get_tree()` is null). If `close_if_asked` did not tear
  down, it logs one fault through `Log` (seen in debug and failed by tests) and nothing else.

This changes ADR-0004 Decision 8's "App: `get_tree().quit()`" in `exit_after_frame` to "App records
it; its last `f7_between` step tears down and quits"; the frame is the same (an ask of ADR-0004).

**Tests** call `teardown()` in `after_each`. **A clean end is proved** by `WeakRef`s to everything
built, all empty after `teardown` and dropping references (P4); the orphan node count as before
(`Performance.OBJECT_ORPHAN_NODE_COUNT` or `Node.get_orphan_node_ids()`, P4);
`AudioServer.bus_count` as before. Play code connects named methods only, since `bind` of an object
and lambdas using members make cycles (P4).

### Architecture Diagram

```
App (Node) --Boot stages 1..13--> Services (typed fields; built[] for teardown)
  |  RefCounted: _init(...)        Node: setup(...) before add_child; a root sets up its own
  |                                 descendants (path or %Name), a sub-scene root its own
  |  bind_* once: Hits <-> Conditions (cycle, broken by teardown); SaveAndLoad -> PlaceTasks
  |  capabilities: ClockWriter -> Game flow; ModeAsker -> each asker; ModeChoices -> the kit
  v
owners (one writer each) -- views / narrow bases --> readers
  | facts: set_field now                  continuous values: SaveWriter.write_to
  v                                                    ^
WorldState (one; read copies into it in place) <-- SaveAndLoad.collect(): Game flow, Movement,
  ^                                                  (Hero actions), Conditions, (Creatures),
  |                                                  (Roster), Heroes and party
  | collect runs: f7_between before a save; the slice that frees a place, before area_left
ChanceStreams.reseed(master_seed) refills play streams in place
quit: f7_between last step: teardown (reverse, FrameLoop excepted) -> quit; _exit_tree: report only
```

### Key Interfaces

```gdscript
# src/app/services.gd
## Every service built at Boot, null until its stage builds it. A whole-game test may pre-fill
## only the fields typed on a narrow base (Decision 9).
class_name Services extends RefCounted
var log_sink: LogSink                # pre-fillable
var logger: Log
var app_exit: AppExit                # pre-fillable
var clock_view: ClockView
var clock_writer: ClockWriter
var clock_source: ClockSource        # pre-fillable; stage 12 reads it
var deferrer: Deferrer
var chance: ChanceStreams
var data_source: DataSource          # pre-fillable
var data: DataCatalog
var text: Text
var settings: Settings
var game_flow: GameFlow
var input_reader: InputReader
var input: InputSystem
var world_state: WorldState
var save_file: SaveFile
var loaded_place: LoadedPlace        # ADR-0008's ledger, stage 7
var place_catalog: PlaceCatalog      # ADR-0008, stage 7
var nav_maps: NavMaps                # ADR-0008, stage 7
var cells: CellStates                # ADR-0008, stage 7
## World structure's file source (the last pre-fillable) gets a field typed by ADR-0008.
var heroes: HeroesAndParty
var roster: Roster
var conditions: Conditions
var hits: Hits
var hero_actions: HeroActions
var creatures: CreatureBehaviour
var movement: Movement
var mover_registry: MoverRegistry
var world_query: WorldQuery          # pre-fillable
var nav_query: NavQuery              # pre-fillable
var path_queue: PathQueue
var instance_slots: InstanceSlots
var save_and_load: SaveAndLoad
var world: Node                      # World structure's root; ADR-0008 types it
var render_bridge: RenderBridge
var sound: Sound
var kit: Kit
var hud: Hud
var figures: Figures
var party_view: Node3D               # render_bridge.party_view_node()
var combat_presentation: CombatPresentation
var receivers: Receivers
var options_handout: OptionsHandout
var frame_loop: FrameLoop
## Every module with teardown(), in the order built.
var built: Array[Object] = []

# src/app/app.gd
## The composition root: the only node of app.tscn.
class_name App extends Node
## Optional, before add_child: a record with some pre-fillable fields set.
func setup(prefilled: Services) -> void
## Stages 1 to 13; game_flow.start(...) is its last statement.
func _ready() -> void
## The AppExit adapter: close_requested() reads the flag _notification sets; exit_after_frame()
## records the wish. Made at stage 1; holds Callables of App's methods only.
func app_exit() -> AppExit
## Step, last in f7_between: if an exit was asked, teardown in reverse (FrameLoop excepted), quit.
func close_if_asked(clocks: ClockView) -> void
## Report only: one Log fault if close_if_asked did not tear down; no other work.
func _exit_tree() -> void
## For the wiring test.
func services() -> Services

# src/core/log/log_sink.gd
@abstract class_name LogSink extends RefCounted
## level is a Log.Level value (an int here, as § 13.5 has it).
@abstract func write(level: int, tag: StringName, text: String) -> void

# src/core/log/log.gd
class_name Log extends RefCounted
enum Level { INFO, WARN, FAULT }
func _init(sink: LogSink) -> void
func info(tag: StringName, text: String) -> void
func warn(tag: StringName, text: String) -> void
## A broken rule or a misuse; tests assert the count.
func fault(tag: StringName, text: String) -> void
func fault_count() -> int

# src/core/log/null_log.gd: discards everything; _init() calls super with a discarding sink
class_name NullLog extends Log
func _init() -> void

# src/core/chance/chance_source.gd (§ 13.3, unchanged)
@abstract class_name ChanceSource extends RefCounted
@abstract func next_float() -> float                 # [0, 1)
@abstract func next_int(lo: int, hi: int) -> int     # lo..hi inclusive

# src/core/chance/seeded_chance.gd
## Over one RandomNumberGenerator. next_float = float(randi()) / 4294967296.0.
class_name SeededChance extends ChanceSource
func _init(logger: Log) -> void
## ChanceStreams only: sets the seed in place.
func refill(stream_seed: int) -> void
func is_seeded() -> bool

# src/core/chance/stable_hash.gd (pure)
class_name StableHash extends RefCounted
static func fnv1a64(bytes: PackedByteArray) -> int
## FNV-1a 64 of seed_value's 8 bytes (encode_s64), then the name's UTF-8 bytes.
static func stream_seed(seed_value: int, stream_name: StringName) -> int

# src/core/chance/chance_streams.gd
class_name ChanceStreams extends RefCounted
const MASTER_SEED_MAX: int = 9007199254740991    # 2^53 - 1 (ADR-0003 Decision 12)
func _init(logger: Log) -> void
## Unseeded until reseed; cached by name.
func play_stream(stream_name: StringName) -> ChanceSource
## Seeded now from stream_seed(seed_value, stream_name); never reseeded; cached by name.
func presentation_stream(stream_name: StringName, seed_value: int) -> ChanceSource
## Every play stream refilled in place; outside 0..MASTER_SEED_MAX: one fault, no change.
func reseed(master_seed: int) -> void
## master_seed_from(randi(), randi()) on a randomize()d generator; not unit-tested.
func fresh_master_seed() -> int
## Pure: ((high & 0x1FFFFF) << 32) | (low & 0xFFFFFFFF), in 0..MASTER_SEED_MAX.
static func master_seed_from(high: int, low: int) -> int

# src/persistence/save/save_writer.gd
## One module's continuous values, written at the collect step through the owner's FieldWriter;
## store is for reads. Emits nothing, defers nothing, calls no other module, changes no state.
@abstract class_name SaveWriter extends RefCounted
@abstract func write_to(store: WorldState) -> void

# src/persistence/save/collect_step.gd
@abstract class_name CollectStep extends RefCounted
@abstract func collect() -> void

# src/world/place_tasks.gd (this record's seam; World structure implements it, ADR-0008)
## The narrow base Save and load, Title's owner and App's launch are given (bind_places).
@abstract class_name PlaceTasks extends RefCounted
## Always safe to pass in leave_tasks: does nothing when no place is held.
## to_place is told to place_change_began; &"" when not known yet (a load).
@abstract func leave_place_task(to_place: StringName) -> LoadingTask
## &"" means the place named by the store's game/world record, read at begin().
@abstract func load_place_task(place_name: StringName) -> LoadingTask

# src/persistence/save/save_and_load.gd (the rest is system 27's and ADR-0008's)
class_name SaveAndLoad extends CollectStep
## writers in the fixed order, empty slots left out.
func _init(store: WorldState, save_file: SaveFile, writers: Array[SaveWriter],
    modes: ModeRequests, asker: ModeAsker, logger: Log) -> void
## Once, at stage 10. A second call, or null, logs one fault and binds nothing.
func bind_places(places: PlaceTasks) -> void
## True once bind_places has kept a partner (tests; system 27's guards). Asking changes nothing.
func places_bound() -> bool
func collect() -> void
func teardown() -> void

# tests/support/fakes/recording_save_writer.gd
class_name RecordingSaveWriter extends SaveWriter
func _init(label: StringName, journal: Array[StringName]) -> void   # appends label on write_to

# The complete example: Conditions (Movement, Heroes and party and Game flow take the same shape)
# src/gameplay/conditions/conditions.gd
class_name Conditions extends ConditionLayer
## kinds and tuning are its sealed records (ADR-0007). It uses no chance (its own rule).
func _init(kinds: Array[ConditionKind], tuning: ConditionsTuning, stats: PartyStats,
    pools: PartyPools, receivers: HarmReceivers, deferrer: Deferrer, logger: Log) -> void
## Once, at stage 9. Before it, step_conditions logs one fault per call and does nothing.
func bind_strike_sink(sink: StrikeSink) -> void
## Stage 9: registers its kinds and fields; keeps the FieldWriter register returns, never the store.
func register_fields(store: WorldState) -> void
## The adapter made in _init; holds Callable(self, "_write_to") only; _write_to writes through the kept FieldWriter.
func save_writer() -> SaveWriter
func step_conditions(clocks: ClockView) -> void      # step, w3_conditions
## Disconnects, clears the bound sink, empties its queues. Emits nothing.
func teardown() -> void
```

The example's test, whole, as every module's unit test is set up (no App, no tree):

```gdscript
extends "res://tests/support/test_case.gd"
var _log_sink: RecordingLogSink
var _party: FakeParty
var _sink: RecordingStrikeSink
var _conditions: Conditions
var _deferrer: Deferrer
var _view: ClockView
var _writer: ClockWriter

func before_each() -> void:
	_log_sink = RecordingLogSink.new()
	var logger := Log.new(_log_sink)
	_party = FakeParty.new()
	_sink = RecordingStrikeSink.new()
	_deferrer = Deferrer.new(CoreKnobsFactory.defaults().deferred_calls_max, logger)
	_conditions = Conditions.new(ConditionKindsFactory.roster(), ConditionsTuningFactory.defaults(),
		_party, _party, RecordingReceivers.new(), _deferrer, logger)
	_conditions.bind_strike_sink(_sink)
	_view = ClockView.new()
	_writer = ClockWriter.new(_view)

func after_each() -> void:
	_conditions.teardown()
	_deferrer.teardown()

func test_step_before_any_condition_strikes_nothing() -> void:
	_writer.write(0.1, 0.1, 0.1, 1.0, ClockView.Level.RUNNING, true)
	_conditions.step_conditions(_view)
	assert_eq(_sink.strikes().size(), 0)
	assert_eq(_log_sink.fault_count(), 0)
```

`ConditionKind`, `ConditionsTuning` and the factories are ADR-0007's and the module's stories'
names. `ModeAsker`, `ModeChoices`, `GameFlow._init` and `start` are ADR-0004's; `DataSource` is
ADR-0007's. Every other name is the architecture document's or this record's; ADR-0008 adds the
`Services` fields for World structure's parts and the stage 10 lines, and implements `PlaceTasks`.

### Implementation Guidelines

1. CI must run `tools/ci/spine_check.sh` (from the probe's `spine_grep.sh`, P5) and fail on: an
   `[autoload]` section; in `src/`: `Engine.(get_singleton|register_singleton|has_singleton)(`;
   `get_node(` or `get_node_or_null(` with `"/root`, `'/root` or `^"/root`; `$/root`, `$"/root`;
   `.get_first_node_in_group(`, `.get_nodes_in_group(`; outside `src/app/` and `src/settings/`:
   `get_tree().root`, `get_tree().get_root()`, `get_tree().current_scene`, `Engine.get_main_loop(`,
   and `get_viewport().` or `get_window().` followed by `get_node(`, `get_node_or_null(`,
   `get_child(`, `get_children(`, `find_child(`, `find_children(`, `get_parent(` (a bare
   `get_viewport()` call is allowed); `static var`, `set_meta(`, `Engine.set_meta(`,
   `ProjectSettings.set_setting(`; `load("...gd"` and `preload("...gd"`; `Log.info(`, `Log.warn(`,
   `Log.fault(`; the `print` family outside `src/core/log/`; outside `src/core/chance/`: `randf`,
   `randi`, `randf_range`, `randi_range`, `randfn`, `randomize`, `seed(`, `rand_from_seed(`,
   `RandomNumberGenerator.new(`, `.shuffle(`, `.pick_random(`; `ClockWriter.new(` outside
   `src/app/`; `OptionsEditor`, `\bSettings\b` and `DisplayServer.window_set_` outside
   `src/settings/`, `src/app/` and the options screens' owner's factory file (ADR-0015);
   `PartyViewSource` outside `src/render/`, `src/ui/hud/`, `src/app/` and
   `src/gameplay/movement/` (ruling 26). It also fails when `project.godot` lacks
   `debug/gdscript/warnings/untyped_declaration=2`: that setting makes `var a = []` a parse
   error (ADR-0018's probe, `prototypes/adr-probes/adr-0018/p2/`); `exclude_addons` stays on (the
   test addon is not ours to type), and `src/` and `tests/` both comply. It is a text check: a match in a string or comment fails too and the line is
   rewritten. What it cannot see (a script in a variable constructed, other global state) is
   review's.
2. A `RefCounted` module must take every dependency in `_init`. A `Node` must take them in
   `setup` (a base class's setter: `setup_<base>`, treated as `setup` everywhere), called before
   `add_child`; `setup` must only store references and call `setup` on the node's own descendants (by relative path or `%UniqueName`, never past a sub-scene's root).
3. A `Node` must never declare `_init` with parameters. A nested node takes no service unless its
   scene's root hands it on in `setup`. Every `Node` with `setup` must check `_set_up` in `_ready`
   and log a fault if false.
4. A faked dependency must be held as its narrow base. A narrow base must have no `_init`
   parameters and no stored state.
5. An adapter must hold its owner through method `Callable`s only.
6. Before `bind_*`, a method that needs the partner must log one fault and do nothing.
7. A module must never construct, replace or reassign a service it was handed, nor write another
   module's state or store fields. Refill methods must fill the existing object and run only from a
   `LoadingTask` slice or the owner's own handler.
8. A module that keeps saved fields must register them in `register_fields` and keep the
   `FieldWriter` it returns; every store write must go through that writer; facts must be written
   through at once; continuous values only in `write_to`, which must not emit, defer, call another
   module or change state.
9. A capability must come from App; a module must never pass it on, store another's or make one.
10. Every random number must come from a handed `ChanceSource`; presentation streams must be made
    with `presentation_stream`; `next_float` must not use `randf()`.
11. Every module with links must have `teardown()`, safe twice, emitting nothing; play code must
    connect named methods only.
12. Every module's unit test must call `teardown()` in `after_each`; one test per module must prove
    a clean end with `WeakRef`s.
13. Adding a module means: a `Services` field, its stage line, its append to `built`, its
    `wire_<module>` in `src/app/wiring.gd`, its writer in the array if it collects, its `ModeAsker` if it
    asks. The wiring test (Validation 13) catches each one missed.
14. No public name shadows a member of `Object`, `RefCounted`, `Node`, `Resource` (§ 13.1).

## Alternatives Considered

1. **Autoloads.** Rejected: not swappable per test, state carried between tests, `_process` in
   tree order (against ADR-0004), `--check-only -s` fails on their names, ADR-0003 forbids a
   global store.
2. **A service locator by name.** Rejected: dependencies hidden, a missing one fails at run time,
   a typed name is the spoofable form Decision 4 rejects.
3. **Services in scenes, wired by `@export`.** Rejected: systems need a tree in tests; order is
   tree order (P2: a late `setup` comes after `_ready`).
4. **Replace objects on load.** Rejected: a missed holder reads the old object (P3).
5. **One global generator.** Rejected: a sound's take would change the next blow's roll, and one
   system's numbers could not be fixed in a test (P6).

## Consequences

### Positive

- Dependencies are in signatures; a wrong type fails at parse; a fake missing a method does not load (P1).
- New game, load and "Try again" rewire nothing.
- A test proves it left nothing behind; quit tears down inside the tree.
- Who may ask for a mode or write the clocks is visible in one file.

### Negative

- App and `BootStages` are long; the wiring test is their price.
- Saving modules carry an adapter and `register_fields`.
- Long constructors (World structure's `setup` takes sixteen). Kept: honest.
- Only seven `Services` fields can be pre-filled; a test that fakes one module builds by hand.
- Hits and Conditions keep a cycle that only `teardown` breaks.

### Neutral

- `exit_after_frame` quits at the end of the frame rather than when called.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| A script built from a variable is an abstract instance doing nothing (P1) | A silent system; the ban check cannot see it | Review; a debug check in `_init` of each base-holding module that `get_script().is_abstract()` is false for what it was handed |
| A module forgets `teardown` | Its clean-end test; the leak line at exit (Validation 17) | Fix in the module |
| A nested node is set up twice (by its root and by a walk) | A second `setup` call logged | `setup` on a nested node logs a fault on a second call; roots never use `find_children` for this |
| `Services` grows past what a reader follows | Review | Split by layer; stages unchanged |
| ADR-0004 renames a type this record uses | Its Accepted text | Rename here (the gate in Status) |
| The game-designer wants play to resume streams after a load | Their answer to Decision 7's question | Save each stream's `state` (P6: exact) |

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| heroes-and-party.md | TR-party-015, rules 20, 21: building step; save holds the rule-2 record | Decision 5 (refill in place, ends in `party_ready`); Decision 6 (its writer) |
| conditions.md | TR-conditions-015, rule 25: saved per hero; rebuilt silently | Decision 6 (its writer); Decision 5 (rebuilt in place) |
| hits-damage-and-defence.md | TR-hits-015, rule 25: injectable chance; accounts kept | Decision 7 (`hits` play stream; `FixedChance` in tests); Decision 5 (accounts) |
| sound-playback-and-mix.md | TR-sound-010, rule 15: takes from a fixable chance source | Decision 7 (`sound.takes` presentation stream) |
| hud.md | TR-hud-007, rule 11a, formula 10: each plate seeded with its slot once | Decision 7 (`hud.idle.<slot>` presentation streams, stage 10) |

Ownership rows in the baseline:

| Id | Covered by |
|---|---|
| TR-party-005 (only H&P writes a pool) | Decision 5 |
| TR-party-013 (no clock of its own) | Decision 5 (clocks Game flow's, read through `ClockView`) |
| TR-movement-004 (`walk_speed` from H&P) | Decision 3 (`PartyStats` handed to Movement) |
| TR-movement-016 (saved) | Decision 6 (Movement's writer; its area is World structure's `game/world`) |
| TR-roster-014, TR-actions-018, TR-hits-018, TR-behaviour-017 (nothing saved this pass) | Decision 6 (empty slots, no fields); leaving an area is ADR-0008's |
| TR-hud-002, TR-hud-021, TR-feedback-022 (no figure of its own; nothing saved) | Decision 5 |
| TR-flow-008 (only the owner leaves its mode) | Decision 4 (`ModeAsker` identity) |
| TR-behaviour-003 (no chance) | Decision 7 (no stream handed) |

None is left uncovered.

## Performance Implications

- **CPU**: per frame, one flag test (`close_if_asked`). Boot builds about 40 objects once.
  `collect()` is one `FieldWriter.set_field` per value, inside ADR-0003's measured save. Not measured here.
- **Memory**: one adapter per saving module; one generator per stream (eight now).
- **Load Time**, **Network**: none.

## Migration Plan

None: no code exists yet. The first story builds `Log`, `LogSink`, `NullLog`, `RecordingLogSink`,
`StableHash`, `SeededChance`, `ChanceStreams`, `FixedChance`, `Services`, `App` with stage 1 and
`close_if_asked`, and `tools/ci/spine_check.sh` with its CI step, with Validation 1 to 7. Each later
module story adds its constructor, `teardown`, clean-end test and stage lines.

**Rollback plan**: a rule changed here changes with the ban check; construction changes only in App.

## Validation Criteria

Unit tests (the project's runner, no tree):

1. `StableHash.fnv1a64` gives cbf29ce484222325, af63dc4c8601ec8c, 85944171f73967e8 (as signed
   `int`s) for `""`, `"a"`, `"foobar"`; `stream_seed` differs for seeds 2^53 - 1 and 2^53 - 2, and
   for names `hits` and `hits2`.
2. `ChanceStreams`: same name, same instance; a play stream drawn before `reseed` faults once;
   `reseed(7)` twice gives the same `hits` sequence; a presentation stream drawn before and after
   `reseed(7)` is unchanged; `reseed(-1)` and `reseed(2^53)` fault and change nothing; a
   name asked as both kinds faults; a holder's reference survives `reseed`.
3. 10 draws from `hits` are the same with draws from `fx` between.
4. A `SeededChance` refilled with 12345: `next_float()` over 1,000,000 draws stays in [0, 1);
   `next_int(1, 3)` gives 1 and 3; `master_seed_from(0xFFFFFFFF, 0xFFFFFFFF)` is 2^53 - 1,
   `master_seed_from(0x100000, 0)` is 2^52, `master_seed_from(0, 0)` is 0.
5. `Log` with `RecordingLogSink`: levels, order, `fault_count`; `NullLog` discards.
6. The ban check finds each planted line and nothing in a clean tree that holds ADR-0009's
   `get_viewport().set_input_as_handled()` (P5, as a test of `tools/ci/spine_check.sh`).
7. Every narrow base: `is_abstract()` true; no `_init` with parameters; no `var`.
8. Per saving module: its `FieldWriter`'s `set_field` of another module's kind is refused; `write_to` writes only its registered kinds (`ids_by_kind` of every other kind
   unchanged), emits nothing (recording listeners), defers nothing (`pending()` unchanged).
9. `collect()` with `RecordingSaveWriter`s calls each once, in the fixed order.
10. Before `bind_*`, a call that needs the partner logs one fault; a second `bind_*` logs a fault.
11. Per module, clean end: build, connect, `teardown`, drop; every `WeakRef` empty (P4).
12. Hits and Conditions bound: without `teardown` the `WeakRef`s stay set; with it they clear.

Integration tests (in the tree, `tests/run.sh`):

13. The wiring test: App with pre-filled `FakeWorldQuery`, `FakeNavQuery`, `ManualClockSource`,
    `MemoryDataSource` and World structure's synchronous file source builds the rest (runs once ADR-0008 is Accepted). It walks `Services.get_property_list()`:
    every object field is set; every object with `teardown` is in `built`; every module whose
    `register_fields` registered a collected kind has its writer in Save and load's array, in order;
    every `ModeAsker` is distinct. After a closing frame through the real adapter, `teardown` ran with every node still in the tree, every `WeakRef` is empty,
    the orphan count and `AudioServer.bus_count` are as before.
14. A scene with a nested node and a nested sub-scene, set up as Decision 2 says: every `_ready`
    sees its `setup` (P2b); a node whose `setup` is skipped logs its fault.
15. Load in place: references to `WorldState`, `ChanceStreams`, Heroes and party and Conditions
    taken at Boot equal those after a load; the HUD redraws on `party_ready`; a failed read goes to
    Loading's failure path and the store's dump is unchanged.
16. Save, load, save, load with `master_seed` 2^53 - 1: the master seed read back equals it each
    time and `hits` gives the same draws after each load.
17. `run.sh` fails a run whose output holds "ObjectDB instances were leaked" (an ask of the
    runner's owner; until then this test greps its own run's log).

On a real machine: none needed.

## Related

- `docs/architecture/architecture.md` §§ 3 to 6, 8, 9, 11 to 13, 16, 20
- ADR-0003 (Decisions 2, 12), ADR-0004 (Decisions 2, 4, 8, 9; Key Interfaces), ADR-0007 (A1 to A5,
  Decisions 7, 8, 11), ADR-0008 (Decisions 4, 6, 8, 9; it implements `PlaceTasks`)
- The GDDs in the table above, and roster, hero-actions, creature-behaviour, party-movement, game-flow
- `tests/README.md`

### Asks of other documents

| Document | Ask |
|---|---|
| Architecture § 6.8, § 5.3 | Collect order: Game flow, Movement, Hero actions, Conditions, Creature behaviour, Roster, Heroes and party; three slots empty this pass; Roster not handed the store; § 5.1's stage list as Decision 9 |
| Architecture § 9, § 13.3, § 20 | `play_stream`/`presentation_stream` in place of `stream(name, presentation_seed)`; § 20's question worded as Decision 7 |
| ADR-0003 | `clear()` emits `loaded`; a per-owner field writer from `register`. Met (ADR-0003, 15f742d and 23e23b8) |
| ADR-0004 | Decision 8: App's `exit_after_frame` records; `App.close_if_asked` is the last `f7_between` step (add to Decision 2's table) |
| ADR-0008 | Its assumption "App's `_exit_tree()` calls `teardown()`" becomes Decision 10's closing step; the launch and "Try again" lists begin with the new-game task (clear, master seed, reseed), or Hits draws unseeded |
| ADR-0010 | A per-part handle for `move_part`. Met (`PartMover`) |
| ADR-0017 | Name Movement's accessors for its `PartyViewKeeper` and its `PushSink` (stages 9 and 10 use both) |
| `tests/run.sh` owner | Fail on "ObjectDB instances were leaked" |

## Review record

Written 2026-12-12; reviewed the same day by `technical-director` (CONCERNS, 3 blocking, 14
advisory; the shape stands). This form closes every finding:

1. BLOCKING, Roster: no writer, field or store; an empty slot (Decision 6).
2. BLOCKING, nested nodes: display only, or set up by their root; P2b (Decision 2; Guidelines 2, 3).
3. BLOCKING, App: `app_exit()`, `clock_source`, seven pre-fillable fields (Decision 9).
4. `bind_*` faults before binding; the Hits and Conditions cycle kept, with the reason (Decision 2).
5. New game, load and "Try again" per owner; "copied into the one store in place" (Decision 5).
6. Play time has Game flow's writer; the area is World structure's (Decision 6).
7. The question restated; "restart from the master seed" stays (Decision 7).
8. ADR-0003's `int` encoding; Validation 16; the master seed's bits (Decision 7).
9. `next_float` is `float(randi()) / 4294967296.0` (Decision 7).
10. Ban check extended; root lookups only (C1); blind spots named (Guideline 1).
11. Exit order probed (P8); teardown in the last `f7_between` step (Decision 10).
12. The wiring test walks `Services` (Validation 13).
13. `RecordingSaveWriter` (Decision 3).
14. `play_stream`, `presentation_stream`; the HUD seed (Decision 7).
15. Conditions as a whole example with its test (Key Interfaces).
16. A1 to A5 confirmed (Decision 2).
17. Restated design detail cut; tables merged into Decision 5.

Also folded in: ADR-0004's revision (`ModeAsker`, `ModeChoices`, `GameFlow._init`, `start`),
ADR-0008's asks, `PlaceTasks` as this record's seam, ADR-0006's signal-type rule.

Confirming look (2026-12-13; CONCERNS, 1 blocking): C1 the root ban narrowed to lookups, ADR-0009's
line in Validation 6's clean tree, re-run 26 of 26 and clean; C2 ADR-0008's names replaced by
descriptions; C3 `_exit_tree` reports only; C4 ADR-0004 called Proposed; C5 the example tears down
its `Deferrer` and asserts on the sink; C6 Validation 4 fixed (`master_seed_from`).

2026-12-13, later: ADR-0003's `FieldWriter` folded in (the 14 edits of its diff check; `chance`
registered by App at stage 7); ADR-0011's and ADR-0012's stage 10 and fakes asks met; Sound's
device is handed to Sound only, not a `Services` field.

2026-12-13, asks of later records: ADR-0014 (Figures at stage 10, `wire_figures`, its adapters,
`FigureLightView` read by Combat presentation), ADR-0010 (its capabilities and views; the registry
and queries moved to stage 9, before Movement), ADR-0006's wiring order and `Wiring`, `WorldDisplay`,
ADR-0013's optional `FrameTimer` at stage 12.

2026-12-13: amended after the architecture review (items Name 9, B1-3 kept, B1-11, B1-14, B1-16,
B2-12, and the ADR-0015, ADR-0017, ADR-0018 citations).

2026-12-13, second pass (rulings in `docs/architecture/review-rulings-2026-12-13.md`): stage 10 as
ruling 21 with the `OptionsHandout` last (rulings 24, 31) and the walk stated; Settings at stages 4
and 6 (ADR-0015); stage 9 as ADR-0018 asked; `place_loaded` and wiring places 6a, 12a, 13a at
stage 11 (ADR-0006); `FigureEyeSource` (ADR-0014); the bases and capabilities of ADR-0008,
ADR-0015, ADR-0017, ADR-0018; `untyped_declaration` at Error; § 13.4 citations point to ADR-0018.

2026-12-13, integration look by the technical director over the seventeen records (APPROVE, eight
advisory faults, all taken by the coordinator in the reviewer's words): F1 stage 10 (d) lists Figures' arguments in ADR-0014's order.

2026-12-13, after acceptance, rulings by the technical director on the boot epic's stories (no decision's substance changes):
(1) the `deferrer` line moves from stage 1 to the end of stage 2, after `load_all` and only when Boot goes on, because its `deferred_calls_max` is data and the walk's rule is that no object is handed before the line that makes it; nothing holds the Deferrer before stage 5, and the failure screen runs before any FrameLoop.
(2) Milestone stand-ins: until an owner's epic lands, a stage line that needs an object of that owner gets a null object over the narrow base from `src/app/stand_ins/` (`HeroPicks`, `WorldQuery`, `ListenerView`), and an `OptionsHandout` slot gets `Callable()`. A stand-in is never put in a `Services` field, is named in `BootStages.NOT_YET_BUILT` with its epic, and is deleted by the story that builds the owner. Decision 2's soft-dependency rule is not used for these: the receiving modules never see null.
(3) Validation 13 runs in a staged form until ADR-0002, ADR-0003 and ADR-0014 are accepted and every owner is built: every field is either set or on one of two named lists (Blocked, with its record; not yet built, with its epic), a field on neither fails, and the lists only shrink. With both lists empty it is Validation 13 as written.
(4) The pre-fill list is not widened: `SettingsDisk`, `DisplayHost` and `InputHost` are devices handed to one module, like `VoiceOutput`. Tests that boot App run headless under `tests/run.sh`, which gives each run a throwaway `user://` by `XDG_DATA_HOME` (probed on 4.7.2); such a test fails if `OS.get_user_data_dir()` is outside it.
(5) A real `quit()` (Decision 10, Validation 13's closing frame) is observed in a child engine process, `OS.get_executable_path()` on a test scene, as probes P7 and P8 ran; no quit seam is added to App.

2026-12-13, after acceptance: the Amendment below (`GameQuit`; Title's owner holds `ModeRequests`), with ADR-0004's amendment of the same date; ruled by the technical director.

2026-12-13, after acceptance: the second Amendment below (stage 2 ends with the window floor), with ADR-0011's amendment of the same date; ruled by the technical director. No decision's substance changes.

## Amendment 2026-12-13: `GameQuit`, and what Title's owner is handed

Ruled by the technical director on 2026-12-13 with ADR-0004's amendment of the same date (asked by
title-screen story 005 and frame-loop story 029). Decisions 3, 4 and 9 stand; these rows add to
them. Where this section and the text above differ, this section is the later word.

- Decision 3's table gains a row: `GameQuit` | Game flow (adapter, `game_quit()`) |
  `RecordingGameQuit` | ADR-0004 (amendment 2026-12-13).
- Decision 4's table gains a row: `GameQuit` (ADR-0004) | Game flow | a system 35 screen owner
  whose screen has a "Quit" entry: Title's owner now | 10 (f).
- Decision 4's row "`ModeRequests` without a token" adds Title's owner (35): it reads `top()` for
  rule 18's message when its screen opens, and asks for Loading with its `ModeAsker` later
  (ADR-0004 Decision 4, Launch). It is wired to no signal.
- Decision 9, stage 10 (f): with its `ModeAsker` and the title's define, Title's owner is also
  handed `game_flow.game_quit()` and `game_flow` as `ModeRequests`. It is not handed
  `ModeChoices`.
- A screen owner gives what it was handed to its own screen root through the root's
  `setup(parts, ...ports)` (ADR-0011 Decision 6 rule 1). The root is part of the owner's module,
  so this is not "passing it on" in Decision 4's sense; the root never passes it further.

## Amendment 2026-12-13 (second): the window floor ends stage 2

Ruled by the technical director on 2026-12-13 with ADR-0011's amendment of the same date (part B,
asked by interface-kit story 006). Decision 9 stands; this adds one line to its stage list. Where
this section and the text above differ, this section is the later word.

- Decision 9, stage 2 gains a last line, after the Deferrer and likewise only when Boot goes on:
  `stage_2_window(services, root window, DisplayServer.screen_get_usable_rect())` sets
  `Window.min_size` to `UiFormulas.window_floor(KitKnobs.min_window, usable)` (ADR-0011 Decision 2
  rule 6, as amended). A missing `ui_knobs` record is one fault and no floor.
- It is a separate `BootStages` method so `stage_2`'s signature stays as it is; App calls it right
  after `stage_2` returns a report that does not stop Boot. Stage 1 sets no window size.

## Amendment 2026-12-13 (third): `next_int(lo, lo)` is still one draw

Found by Hits story 006 (AC-60, ruling R99 point 14) and probed by the lead on 4.7.2:
`RandomNumberGenerator.randi_range(a, a)` returns `a` without moving the generator, while
`randi_range(0, 1)` and `randf_range(a, a)` move it. A stream's place would then hang on how many
choices there were (one standing hero against two). Decision: `SeededChance.next_int(lo, hi)` with
`lo == hi` calls `rng.randi()` once and returns `lo`; otherwise it is `rng.randi_range(lo, hi)` as
above. Ranges of 1 and 2 are always one draw. A wider range of n is `randi_range`'s rejection
loop, which takes a second draw with odds of (2^32 mod n) / 2^32 (under 1 in 700 million for n up to
6); accepted as it stands, and named here so no test claims more.
Test: `tests/unit/chance/chance_seeded_chance_test.gd`
`test_next_int_with_lo_equal_to_hi_still_moves_the_stream_by_one_draw`.

## Amendment 2026-12-14: Stage 10 hands the light pool

Follows ADR-0002's amendment of 2026-12-14 (`LightPool`'s interface), ruled by the technical
director. Decision 9 changes in two lines:
- Stage 10 (b): `render_bridge.setup(render_knobs, keeper as PartyViewSource, view_knobs,
  loaded_place.render_view(), WorldDisplay's SubViewport and TextureRect, fx_lights_max, logger)`.
  `fx_lights_max` is read from Combat presentation's knobs; App hands 0 (the party's light only)
  until that record exists. The bridge makes the one `LightPool` and adds its `Lights` node under
  `WorldViewport`.
- Stage 10 (d): `render_bridge.light_pool()` is handed to Combat presentation and to the party
  light's owner (system 11, Spells and schools, or the Milestone 2 torch story until it is built),
  and to nobody else.

## Revision (2026-12-14)

- Key Interfaces gains `SaveAndLoad.places_bound() -> bool`, a read that is true once
  `bind_places` has kept a partner, for Validation 10's second-bind test and system 27's later
  guards; `bind_places`' comment states that a second call or a null logs one fault and binds
  nothing (Decision 2's `bind_*` rule). Save-and-load story 001, ruled at its default (save-and-load
  EPIC lead rulings: the listing owed at this record's next revision).

## Amendment 2026-12-14 (second): the clock pair travels with a pre-filled clock source

Ruled by the technical director on 2026-12-14, from boot story 018's lead ruling 5 (asked by its
builder notes, decision 6 and question 4). Decision 9 stands; this widens its pre-fill list by two
fields under one rule. Where this section and the text above differ, this section is the later word.

- Decision 9, "What a test may pre-fill": `clock_view` and `clock_writer` may be pre-filled, but only
  together with `clock_source`: all three or none. A `ManualClockSource` writes through the
  `ClockWriter` it is given in `_init`, and Game flow (stage 5) and the frame loop (stage 12) read
  the record's `clock_view`. A source pre-filled over a writer of its own, while stage 1 builds
  another pair, would drive clocks that nothing reads. So the test makes the view, the writer over
  that view and the source over that writer, and hands the three in.
- The two are concrete (ADR-0004 Decision 5), not narrow bases. They are admitted as the clock
  source's partners, not under the narrow-base rule, which is unchanged for every other field.
  Stage 1 already builds each only if it is null, so no stage line changes, and App adds no check
  that the three match: a test that pre-fills them apart sees clocks that never move, and its own
  assertions fail.
- Key Interfaces: in `src/app/services.gd`, `clock_view` and `clock_writer` read
  `# pre-fillable, with clock_source only`.
- Validation 13: the pre-filled `ManualClockSource` comes with its `clock_view` and `clock_writer`.
  Tests: `tests/integration/app/app_whole_game_boot_test.gd`; `app_closing_probe.gd` and
  `app_boot_stages_two_to_six_test.gd` in the same folder already pre-fill the three this way.
