# ADR-0005: State management and dependency injection

## Status

Proposed

> Moved to `Accepted` only by the owner, or by `technical-director` on the owner's explicit
> confirmation (the template's rule). Until then stories that rest on it are `Blocked`.

## Date

2026-12-12

## Last Verified

2026-12-12, against Godot 4.7.2 (4.7.2.stable.official.ed1daf0bf) in the agents' cloud container,
Linux, headless. Probes are outside the repository, in
`/tmp/claude-0/s/486740622801/scratchpad/arch/probe-0005/` (a scratch folder that a reboot can
clear; the results below are copied from their output). Each ran with
`timeout 20 godot --headless --path <probe folder> -s <probe>.gd`, after `--import` had built
the class cache.

| Probe | How | What it showed (all MEASURED) |
|---|---|---|
| P1 `p1_abstract.gd`, `p1_static_new.gd`, `p1_call_abstract.gd`, `--check-only` on `incomplete_sink.gd` | An `@abstract class_name BaseSink extends RefCounted` with a signal and one `@abstract func`; a real and a fake subclass; a subclass that leaves the method out; an abstract base with `_init(p_label)` | `BaseSink.new()` written in code is a **parse error** ("Cannot construct abstract class"). A subclass missing an override is a **parse error when its script loads** ("must implement ... or be marked as @abstract"), so an incomplete fake never runs. An abstract base may declare signals; a fake inherits them, and a holder typed on the base connects to them and hears the fake emit. A variable typed `BaseSink` takes the fake and the real class alike. **But `load("res://base_sink.gd").new()` makes an instance of the abstract class with no error**, and calling its abstract method on it runs nothing and returns `null`, silently. A subclass that declares no `_init` inherits the base's parameters: `Sub.new()` is a parse error and `load(...).new()` a run-time error |
| P2 `p2_nodes.gd` | A `Node` with `_init(p_dep)`; a `Node` with `setup(dep)`, an `@onready` child and a guard in `_ready`; built in code and from a `PackedScene`; `setup` before and after `add_child`, run after the first frame | `NodeWithInit.new("x")` works in code. A packed scene whose root's `_init` has a required parameter: `instantiate()` prints "Method expected 1 argument(s), but called with 0" and returns a plain `Node` **without the script**. With `setup` before `add_child`, the order is `_init`, `setup` (not in the tree, `@onready` child null), `_enter_tree`, `_ready` (child set); the same for a node made by `instantiate()`. With `setup` after `add_child`, `_ready` runs first and the guard fires |
| P3 `p3_refill.gd` | A store with a signal and a holder that keeps it from "Boot"; the store refilled, cleared, and in a third case replaced by a new one | Refilled in place: same instance id, the holder sees the new values, its one connection still there and heard. Cleared in place: the holder sees the cleared values. Replaced: the holder still reads the old store, does not hear the new one's signal, and the new store has 0 connections |
| P4 `p4_teardown.gd` | An owner with a signal and a listener that holds the owner, connected five ways; references dropped, then `WeakRef.get_ref()` checked; orphan nodes counted | **No cycle** (both freed without `teardown`): a plain method connection (`told.connect(on_told)`), and a `Callable` to the listener's method kept in the owner's array. **A cycle that leaks** until `teardown` disconnects or clears it: a connection to `on_told.bind(self)`, a lambda that uses the listener's members, and an owner that holds the listener in a `var`. After `teardown`, all five pairs were freed. `Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)` and `Node.get_orphan_node_ids()` (static, in the 4.7.2 class reference) both counted one orphan node and went back to 0 after `free()`; a child removed from its parent and not freed counted as an orphan. The three leaked pairs were reported at exit as "ObjectDB instances were leaked" |
| P5 `p5_static.gd`, `spine_grep.sh` | A `static var` counted across instances; a `const` typed `Array` and a `const Dictionary` written through an alias; the ban check run on a tree with 14 planted faults and on a clean tree | A `static var` keeps its value across instances (one per test, so one test leaks into the next). A `const` array and dictionary are read-only: `is_read_only()` true, a write through an alias is refused with an engine error, a direct write is a parse error. The ban check found all 14 planted lines and nothing in the clean tree |
| P6 `p6_rng.gd` | `RandomNumberGenerator` `seed` and `state`; an FNV-1a 64 hash in GDScript | GDScript `int` multiplication wraps modulo 2^64: the hash gave the published FNV-1a 64 values for `""`, `"a"` and `"foobar"` (cbf29ce484222325, af63dc4c8601ec8c, 85944171f73967e8). `seed` reads back exactly what was set for 0, 1, 2^53 - 1, -1 and -2^63. Setting `seed` resets the state to that of a fresh generator with the same seed, on the same object. `state` saved and set back gives the same next five numbers; another generator given only that `state` continues the same sequence. Two generators do not disturb each other (the same ten draws with another stream drawn between). A fresh generator's seed is different each time (the class reference's "default 0" is not what a new one has). `randi_range(1, 3)` gave both ends |
| P7 `p7_app.tscn` | A main-scene `Node` that calls `get_tree().quit()` in its third `_process` | `_exit_tree` then runs once, still inside the tree, and `NOTIFICATION_PREDELETE` follows |

The names this record adds (`setup`, `teardown`, `collect`, `write_to`, `reseed`, `stream`,
`services`, `save_writer`) were searched in the 4.7.2 class reference printed by
`godot --doctool` for `Object`, `RefCounted`, `Node`, `Resource`, `CanvasItem` and `Control`: none
is a member there, and no native class is named `Log`, `Services`, `SaveWriter` or `CollectStep`.

Not measured: anything on Windows or macOS (nothing here is expected to differ); the cost of a
whole Boot; `next_float()` as `randi() / 2^32` being below 1 (from memory, not verified; Validation
4 tests it); release builds (only debug, headless).

## Decision Makers

The coordinating agent of the architecture work, and the agent who wrote this record (the
lead-programmer role). The owner has delegated design and technical decisions to the agents and
may overrule any of them. Reviews are listed in the Review record.

## Summary

The game has no autoloads and no service lookup: `App` in `src/app/` is the one composition root,
builds every service once in Boot stages into a typed `Services` record, and hands each one on.
A `RefCounted` class takes its dependencies in `_init`; a `Node` in `setup()`, called by its
creator before `add_child`; two modules that need each other are joined once by `bind_*`.
What a test fakes is typed by a narrow `@abstract` base with no state and no `_init` parameters;
a capability (asking for a mode, writing the clocks) is an object a module was handed, never a
name it may type. Objects handed out at Boot live until quit and are refilled in place; play
state lives in exactly one owner, continuous values reach the save store only through each
owner's `SaveWriter` at Save and load's `collect()`, and one-off facts are written through at
once. Chance comes from named streams seeded from the 53-bit master seed by FNV-1a 64; every
module with a connection or a stored callable has `teardown()`.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (GDScript classes and construction, object lifetime, scene tree entry order, random numbers) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (`@abstract` is 4.5, past the model's knowledge; `VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md` (the `@abstract` row), `current-best-practices.md` (abstract classes; the `--check-only` autoload note), `deprecated-apis.md`. None covers construction order, `setup` timing, lifetimes, orphan counting, `static var` or `RandomNumberGenerator` state: NOT SOURCEABLE there, so each is probed (Last Verified). The 4.7.2 class reference from `godot --doctool` was searched for `Node.get_orphan_node_ids`, `Performance.OBJECT_ORPHAN_NODE_COUNT`, `RandomNumberGenerator.seed`/`state`, and every name this record adds |
| **Post-Cutoff APIs Used** | `@abstract` on classes and methods (4.5; P1). `Node.get_orphan_node_ids()` (in the 4.7.2 class reference; P4); its first version is not recorded here. Nothing else used is newer than 4.4 |
| **Avoided** | Autoloads; `Engine.register_singleton`/`get_singleton` for our objects; `get_node("/root/...")`, `get_tree().root`, groups as lookup; `static var`; constructing a class from a loaded script (`load(...).new()`, P1); global `randf`/`randi`/`seed`/`randomize`; `String.hash()` for seeds (not promised stable, architecture § 9); `assert` as a guard (stripped from release builds, from memory, not verified: guards here log a fault instead) |
| **Verification Required** | On every engine upgrade: P1 (in particular that a missing override stays a parse error and what `load(...).new()` of an abstract script does), P4 (which connections keep objects alive), P6 (the FNV vectors and `seed`/`state` round trips) |

> Knowledge Risk is HIGH. This record must be validated again if the project moves to another
> engine version.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004, ADR-0003 |
| **Enables** | ADR-0006 (it may assume every listener is wired by App's `connect_listeners()` and undone by `teardown()`; it owns the signal and deferral rules). ADR-0007 (it may assume its A1 to A5: App builds one `DataCatalog` and one `Text` at stages 2 and 3, a module is handed its own typed records in `_init`/`setup` and never the catalog, a path or a dictionary; this record keeps to them). ADR-0008 (it may assume World structure is a `Node` set up with a `CollectStep`, the `WorldState` and the `MoverRegistry`, and that Save and load is bound to it once by `bind_places`; it owns the place tasks and when a place unloads). ADR-0009, ADR-0010, ADR-0011, ADR-0012 (each builds its modules in this record's shape: constructor or `setup`, the narrow bases of Decision 3, `teardown`) |
| **Blocks** | Every Milestone-1 story: no module's constructor, no test double and no Boot stage can be written before this record is Accepted. First: `Log`/`LogSink`, `ChanceStreams`, `Services`, `App` and `BootStages` stages 1 to 5 |
| **Ordering Note** | ADR-0004 (Proposed, under review) gives the step signature, `FrameLoop.setup`, `ClockView`/`ClockWriter`, `AppExit`, `LoadingTask`, `ModeRequests`, the asker token and the launch call; this record decides who builds and holds each and in which Boot stage. ADR-0003 (Proposed) gives `WorldState` and `SaveFile`; this record decides who holds the store, who writes through and when collect runs. Neither must be Accepted before this record is written; both must be before it is Accepted |

## Context

### Problem Statement

Forty-seven systems need each other's services. The coding standards ask for dependency
injection over singletons and for every public method to be unit-testable. Saving needs every
holder of the store, the chance streams and the party to see a load without being rewired. Six
Foundation records and every story will build constructors in one shape. Without one answer to
"where does this state live, who may write it, how does a test replace it", each module would
answer it its own way.

### Current State

No game code exists. The architecture document (version 3) sketches the answer: no autoloads
(§ 6.1), the injection table (§ 6.2), Boot stages (§ 5.1), refilled-in-place objects (§ 6.8),
chance (§ 9), fakes (§ 11.2) and the bases (§ 13.3 to § 13.5). It leaves to this record the
exact rules, the `SaveWriter`, `CollectStep` and `LogSink` types, and how teardown is proved.

### Constraints

- Godot 4.7.2, GDScript, single inheritance. A class has one base, so a module that already
  extends a narrow base (Conditions extends `ConditionLayer`) cannot also extend `SaveWriter`.
- Systems in `src/gameplay/**`, `src/party/`, `src/flow/`, `src/persistence/` are plain
  `RefCounted` objects that run in unit tests without a tree (§ 4).
- ADR-0003: one store from Boot to quit; a read fills it in place or leaves it untouched; a new
  game clears it in place; `master_seed` in [0, 2^53 - 1].
- ADR-0004: one `_process`; steps `func(clocks: ClockView) -> void`; Game flow alone holds the
  `ClockWriter`; requests name their asker.
- ADR-0007 (written in parallel): a module gets its typed records, never the catalog.

### Requirements

- A programmer can write App, any constructor and any test double from this record alone.
- Every piece of play state has one owner and one way a test replaces it.
- Holders keep their references across new game, load and "Try again".
- A test leaves no live object, orphan node or audio bus behind, and can prove it.
- Chance is reproducible per stream, and presentation never changes what play gives.

## Decision

### Decision 1: no autoloads, no lookup, no static state; one composition root

`project.godot` has no `[autoload]` section. The main scene `src/app/app.tscn` holds only `App`
(`extends Node`), which builds every service and hands it on. No code in `src/` finds a service
by name or place: no `Engine.get_singleton` or `register_singleton` for our objects, no
`get_node("/root/...")` or `$/root`, no `get_tree().root`, `get_root()` or `current_scene`, no
group lookup (`get_first_node_in_group`, `get_nodes_in_group`). No `static var` anywhere in `src/`:
P5 showed it keeps its value from one test into the next. `static func` is allowed only for pure
arithmetic over its arguments (the `*_formulas.gd` classes, `StableHash`, ADR-0007's `from_row`).
`const` is allowed for containers: they are read-only (P5); gameplay values still never live in a
`const` (they are data, ADR-0007). A class is constructed only by its `class_name` (`Hits.new(...)`),
never from a loaded script (`load(path).new()`, `preload(path).new()`): P1 showed that this way an
abstract class is made without error and its methods silently do nothing.

`App` is the only module exempt from the layer rule. Nothing depends on it.

Why: a global cannot be swapped per test; the reference notes that `--check-only -s` fails on
autoload names; one frame order needs one owner of construction too. The check that enforces it
is a CI script (Implementation Guidelines 1), measured on planted faults (P5).

### Decision 2: how a class receives its dependencies

| Kind of class | How | Rules |
|---|---|---|
| `RefCounted` system or service | `_init(...)` with typed parameters | Stored in `var`s set once, prefixed `_`. Never reassigned after `_init`. **ADR-0004's `GameFlow.setup(...)` becomes `_init(...)` with the same parameters** (an ask of ADR-0004: `ModeRequests` takes no `_init` parameters, so nothing stops it) |
| `Node` (FrameLoop, InputReader, World structure's place root, RenderBridge, Sound, the kit, HUD, Combat presentation) | `setup(...)` with typed parameters, called by its creator **before** `add_child` | `setup` only stores references: it may not touch the tree, `@onready` members or children (P2: they are null until `_ready`). `_ready` checks a `_set_up` flag and, if false, logs a fault through a `NullLog`-safe path and returns without wiring anything. A `Node` never has an `_init` with parameters: a scene's `instantiate()` cannot pass them and returns a bare `Node` without the script (P2) |
| A `Node` from a scene (`hud.tscn`) | `instantiate()`, then `setup(...)`, then `add_child` | The same order as one built in code (P2) |
| `App` | `setup(prefilled: Services)` is optional | The only `Node` whose `setup` may be skipped: the main scene runs `_ready` with an empty record; a test calls `setup` with a part-filled one before `add_child` |
| Pure arithmetic | `static func` on a `*_formulas.gd` class | Data passed in as arguments |
| Two modules that call each other | Each built with what it can take, then joined once by `bind_*(narrow_base)` | `bind_*` is called once, by App, at Boot; a second call logs a fault and changes nothing. The pairs: Hits and Conditions (`bind_condition_layer`, `bind_strike_sink`, § 3.3), and Save and load with World structure (`SaveAndLoad.bind_places(...)`, below) |

- **A soft dependency** (a GDD's soft dependency) is passed as `null`, checked once in
  `_init`/`setup`, and the module states in its doc comment what it does without it.
- **Data**: a module is handed its own typed, sealed records (ADR-0007, Decision 7) in its
  constructor. It never receives the `DataCatalog`, a path or a `Dictionary` (ADR-0007's A2).
  Only App (stages 2 and 3), `Text` and `Settings` touch the catalog.
- **The `logger` parameter** comes last but one before optional flags, and is never named `log`
  (the global function, § 13.1).
- **Save and load and World structure** call each other (§ 3.3, LP-V2). World structure (a `Node`)
  takes Save and load as a `CollectStep` in its `setup`; Save and load (a `RefCounted`, built first)
  is then bound to World structure once with `bind_places(...)`, typed on the narrow base
  ADR-0008 names for "give me the tasks that load or unload a place". Since World structure is a
  `Node`, the pair is no reference-count cycle.

Why: the constructor is where a test hands in a fake, and a dependency set once cannot be swapped
behind a holder's back. `setup` before `add_child` is the only order in which `_ready` can rely on
it (P2).

### Decision 3: narrow `@abstract` bases for what tests fake, and adapters for a second role

What a test fakes is typed, everywhere it is held, by a narrow `@abstract` base, never by the
concrete owner. The list is § 11.2's, plus the ones later records add:

| Base | Implemented by | Fake (`tests/support/fakes/`) | Declared in |
|---|---|---|---|
| `ClockSource` | Game flow (adapter) | `ManualClockSource` | ADR-0004 |
| `AppExit` | App | `RecordingAppExit` | ADR-0004 |
| `LoadingTask` | each task | `ScriptedLoadingTask` | ADR-0004 |
| `ModeRequests` | Game flow | `RecordingModeRequests` | ADR-0004 |
| `ChanceSource` | `SeededChance` | `FixedChance` | here |
| `LogSink` | `ConsoleLogSink` | `RecordingLogSink` | here |
| `SaveWriter` | each saving module (adapter) | none: real modules with a real `WorldState` | here |
| `CollectStep` | Save and load | `RecordingCollectStep` | here |
| `WorldQuery`, `NavQuery` | `PhysicsWorldQuery`, `ServerNavQuery` | `FakeWorldQuery`, `FakeNavQuery` | architecture § 13.3; ADR-0010 |
| `PartyStats`, `PartyPools` | Heroes and party | `FakeParty` | architecture § 13.4 |
| `StrikeSink` | Hits | `RecordingStrikeSink` | architecture § 13.4 |
| `ConditionsView`, `ConditionLayer` | Conditions | `RecordingConditionLayer` | architecture § 13.4 |
| `SoundRequests` | Sound | `RecordingSoundRequests` | architecture § 13.4; ADR-0012 |

Rules for a base:
1. **No state and no `_init` parameters.** P1 showed a subclass that declares no `_init` inherits
   the base's parameters, so every fake would have to pass them. A base holds signals and
   `@abstract func`s, and at most small concrete helpers that use only other methods of the base.
2. **It declares every signal a listener typed on it connects to** (LP-S1, principle 10). The
   fake inherits them and emits them (P1).
3. **Every method a holder calls is on the base.** A fake missing one does not load (P1, a parse
   error), so a fake is complete or the run fails (`run.sh` exit 3).
4. **Single inheritance: a second role is an adapter object.** A module whose class already
   extends a base hands out a small inner object for the second role: `HeroesAndParty.pools() ->
   PartyPools` (§ 13.4), and `save_writer() -> SaveWriter` for each saving module (Decision 7).
   The owner makes the adapter once in `_init` and keeps it, so every holder gets the same one.
   **The adapter holds `Callable`s of the owner's methods, never the owner in a `var`**: P4 showed
   a stored method `Callable` keeps no reference, while a `var` back to the owner makes a cycle
   that leaks without `teardown`. The adapter checks `is_valid()` on its callable and logs a fault
   if the owner is gone.
5. Everything not faked (Roster, the `Deferrer`, `DataCatalog`, `WorldState`, `MoverRegistry`) is
   held as its concrete class and built for real in tests with injected data (ADR-0007, § 12).

### Decision 4: a capability is an object you were handed, never a name you may type

A right to change something that one owner guards is an **object handed out at Boot**, and the
owner checks the object's identity, never a name a caller writes. This is the rule; three things
already are, or become, instances of it:

1. **Asking for a mode.** ADR-0004 (being amended) defines a small `RefCounted` asker token, made
   only for App, and Game flow checks the token's identity on `request`, `request_loading`,
   `leave`, `swap`, `next_phase` (and `slow`, if ADR-0004 puts it under the token). App gets one
   token per asking module, in the Boot stage that builds that module, and hands it in that
   module's constructor. A module never passes its token to another, never stores another's, and
   never makes one. Who is handed one now:

   | Module | Why it asks | Stage |
   |---|---|---|
   | Save and load (27) | Saving overlay; Loading for a load; a new game's Loading | 10 |
   | World structure (3) | Loading for a place change (a task, ADR-0004 Decision 3) | 10 |
   | The kit's screens (29; 35, 32 to 34 when designed) | Pause menu, Title choices, sheets | 10 |
   | Combat presentation (31) | `slow`, if ADR-0004 guards it | 10 |
   | App | The launch call at stage 13 (ADR-0004) | 13 |

   Game flow asks itself (Defeat on "party down", Pause on focus loss) through its own code and
   needs no token. Rest shrines (15), People (38) and Staged entrances (39) get one each when
   designed. Tests make tokens through the same call App uses.
2. **Writing the clocks.** The `ClockWriter` is already this pattern: it is the capability, App
   makes exactly one at stage 1 and hands it only to Game flow. A CI grep allows `ClockWriter.new`
   only in `src/app/` and `tests/`. No token is added.
3. **Writing through to the store and moving a part.** Both should follow the rule, and neither
   is this record's interface: `WorldState.register` could return a per-owner field writer, so
   that "a system never writes another system's fields" (ADR-0003, Guidelines) is checked by
   identity rather than trust; and the `MoverRegistry` could hand each part's owner a handle per
   part at load, so that `move_part` is callable only by the part's owner (§ 13.3). **Asks** of
   ADR-0003's revision (or system 26's document) and of ADR-0010. Until they decide, a unit test
   per writing module asserts it sets only fields of kinds it registered (Validation 9).

Why: a name can be typed by any module, so a check on a name tests nothing; an object can only be
held by whoever was given it, and who was given what is visible in one place, App.

### Decision 5: every piece of play state has one owner

The owner is the only writer. Others read through a read-only view or a narrow base, ask by a
command inside a step, or listen. The table is the single answer for the designed systems and the
platform; a provisional system takes the same shape when its document is written.

| State | Owner (only writer) | Read by, through | Saved | Refilled by | A test replaces it by |
|---|---|---|---|---|---|
| The three clocks | Game flow, through its one `ClockWriter` | All, `ClockView` (step argument) | no (`play_time` is Game flow's to save) | written each frame | a real `ClockWriter` the test writes |
| Mode stack, phases, levels, slow requests, Loading's tasks | Game flow (6) | `ModeRequests` signals and `top()`; `ClockView.level_in_force()` | no | Boot's entry | `RecordingModeRequests` |
| Deferred calls | the `Deferrer` (queue); FrameLoop drains | modules `defer` | no | drained each phase | the real one |
| Chance stream states | `ChanceStreams` | each owner holds its `ChanceSource` | no (§ 9) | `reseed(master_seed)` | `FixedChance` or `SeededChance` |
| Loaded tables | `DataCatalog`, sealed after Boot | App only; modules get records (ADR-0007) | no | never (Boot) | records from factories |
| Text tables | `Text` | Nodes that show words, `setup` | no | `load_language` in place | the real one over a memory source |
| Options | Settings (28) | owners, given values at Boot | its own file | `set_option` | the real one over a memory source |
| Bindings, contexts, device | Input (1) | `actions(out)`, signals | options only | Boot | recorded input |
| Hero records, modifiers, pools, Standing/Down | Heroes and party (7): only it writes a pool | `PartyStats`, `PartyPools` | rule-2 record, collect | building step (rule 20) | `FakeParty` |
| Party body, facing, safe ground, view | Movement (2) | `MoverRegistry` cylinder; view value | rule 23, collect | `place_at` | real, with `FakeWorldQuery` |
| Hands, remembered press, who is up | Hero actions (8) | `HeroHandsView` | nothing (rule 30) | building step | real, with fakes |
| Shots, accounts of blows (last `account_keep`) | Hits (9) | `last_accounts(out)`; `StrikeSink` signals | nothing (rule 28) | shots spent on `area_left` | real, with `FixedChance` |
| Conditions per bearer, marks | Conditions (10) | `ConditionsView` | rule 25, collect | rebuild in the building step | `RecordingConditionLayer`, or real |
| Minds, notice, turn book, paths | Creature behaviour (12) | its signals | nothing this pass (rule 40) | from placements | real, with `FakeNavQuery` |
| Creatures, hurt states, standing | Roster (13) | `RosterView` | rule 24: a death written through, hurt states collected | made from placements and the store | real, with records |
| Loaded place, cell states, parts' bodies | World structure (3) | `WorldQuery`, `MoverRegistry`, its signals | cell loaded/unloaded, a record's place: written through | place change | a baked test cell |
| Bodies' cylinders, parts' transforms | `MoverRegistry`: each body by its mover's owner, parts by World structure and the part's owner | `WorldQuery` | no | place change | the real one |
| Saved fields | `WorldState`, each field by the system that registered it | owners (their own fields) | is the save | `SaveFile.read`, `clear()` | the real one |
| Slots, pending save, collect order | Save and load (27) | UI through its commands | the file | never | `RecordingCollectStep` for World structure |
| Voices, holds, mix, bus pool | Sound (36) | `SoundRequests`; `levels()` | no | never | `RecordingSoundRequests` |
| Drawn pieces, idle gaps | HUD (30): no figure of its own (rule 2) | `describe(out)` | nothing (rule 42) | dropped when put away | harness scene with fakes |
| Effect pieces, fx lights, slowed moments | Combat presentation (31) | nothing | nothing (rule 54) | dropped | harness scene |
| Log lines | `LogSink` | tests through `RecordingLogSink` | no | never | `RecordingLogSink` |

Two rules bind every row: **a holder keeps a reference, never a copy of another owner's value
across a frame** (a cached number goes stale on a load); and **no module writes a field, a `var`
or an array of another module**, even when GDScript would let it (a public `var` of another
module is read, never assigned).

### Decision 6: objects handed out at Boot are refilled in place, never replaced

Every object App builds lives until quit. When its contents must change (new game, load, "Try
again", a change of language), the owner refills it; no holder ever receives a new instance, and
no module calls `.new()` on a service it was handed. P3 showed why: a holder of a replaced object
still reads the old one and hears nothing from the new one.

| Object | Refilled by | When | Called from |
|---|---|---|---|
| `ChanceStreams` and every `ChanceSource` it handed out | `reseed(master_seed)` (Decision 8) | new game; after a read; "Try again" | the new-game, load or launch task |
| `WorldState` | `SaveFile.read(slot, manifests, store)`: into a scratch store, swapped in only on success (ADR-0003 Decision 12); `clear()` | load; new game | a load task; the new-game task |
| Heroes and party, Conditions, Hero actions, Roster | their building steps (H&P rule 20, Conditions rule 25, Hero actions rule 30) | new game; load; "Try again" | a Loading task |
| `MoverRegistry`, cell states | World structure | place change | its place tasks |
| `Text` | `load_language(lang, report)` | a change of language | the language option's owner |
| The voice bus pool | never; made once at Boot, removed only by `teardown()` (§ 4.3) | quit; end of a test | App; the test |

Refill methods belong to the concrete owner (their names and signatures are the owners' stories,
the building step's per H&P rule 20). A refill method is called only from a `LoadingTask`'s slice
or from the owner's own command, never from a listener, and it announces only what its GDD says
(H&P announces "party ready" and nothing about the heroes, rule 20). Listeners stay connected
through a refill, so a listener that keeps a picture of another owner's state (the HUD) redraws
from queries on the announcement that ends the refill ("party ready", `WorldState.loaded`).

### Decision 7: the save store, write-through and the collect step

**Who holds `WorldState`.** App builds it at stage 7. It is handed in `_init`/`setup` only to:
World structure (all the time: it tells the store of cells and moves a record's place), the
modules that write through (Roster now; 14, 23, 38, 47 when designed), Save and load, and the
tasks that read or clear it. A module that saves only continuous values does **not** hold the
store: it is given it as the argument of `write_to`.

**Registration.** Every module that keeps a saved field has `register_fields(store: WorldState) ->
void`, which registers its kinds and fields (ADR-0003 Decision 2) and keeps nothing. App calls it
once per module at stage 9. A module writes only fields of kinds it registered.

**Write-through.** A one-off fact (a creature dead for good, a door opened, a chest emptied) is
written with `set_field` at the moment of the fact, inside the owner's step. Positions and other
continuous values are never written every frame.

**Collect.** A continuous value reaches the store only through its owner's `SaveWriter`:

- Each saving module has `save_writer() -> SaveWriter` (an adapter, Decision 3 rule 4, or `self`
  if the module has no other base). `write_to(store)` writes the module's continuous values with
  `set_field`; it emits no signal, defers nothing, calls no other module, changes no state of its
  own, and writes only its own registered kinds.
- `SaveAndLoad extends CollectStep`. App hands it the writers in its `_init` as an
  `Array[SaveWriter]` in the fixed order of § 6.8: Movement, Hero actions, Conditions, Creature
  behaviour, Roster, Heroes and party. `collect()` calls each `write_to(store)` in that order and
  nothing else: it never loads, unloads, saves or asks for a mode, so World structure calling it
  cannot loop back.
- **In this pass three of the six slots are empty**: Hero actions (rule 30), Creature behaviour
  (rule 40) and Hits (rule 28, never in the list) save nothing, so they register no field and have
  no `SaveWriter`. App passes the writers that exist, in the fixed order, so a later pass adds a
  writer into its slot without reordering. The writers now are Movement (rule 23), Conditions
  (rule 25, each condition a record made with `make()`, ADR-0003 Decision 2), Roster (rule 24's
  continuous part) and Heroes and party (the rule-2 record only, rule 20).

**When collect runs**, and nowhere else:

1. **Before a save**: in `f7_between` of frame N+2 (§ 5.3), while the Saving overlay holds the
   world stopped, then `SaveFile.write(slot, store)` in the same step.
2. **Before a place unloads**: World structure calls `CollectStep.collect()` in the first slice of
   its place-change task (ADR-0004 Decision 3), in `f0_modes`, before it announces `area_left` and
   frees anything. This covers a place change in play, the last cell of a place unloading, and
   step 0 of a load (§ 5.3). It is the first of ADR-0003 Decision 12's two choices: the values are
   in the store before anything goes.

**A load** is a Loading task list Save and load builds (`load(slot)`): the place's unload tasks
(collect first), then a read task (`SaveFile.read` into the store, in place; on a result other than
`loaded` the task returns `FAILED` and Game flow rule 18's failure path follows, never back into
play), then reseed (Decision 8), the building steps, the place's load tasks, creatures, placing the
party. **A new game**: `store.clear()`, then the master seed written to `game/chance`, then reseed,
then the building steps. Save and load builds both lists; App builds the launch list for the combat
room at stage 13 from the same task makers.

Why one collect: one place, one fixed order, one moment when the world is stopped. Why write
through for facts: a fact must not be lost if a place unloads before the next save.

### Decision 8: chance streams, seeds and `reseed`

- **Every random number comes from a `ChanceSource` handed to its user** (principle 4). Only
  `src/core/chance/` may use `RandomNumberGenerator`, and nothing in `src/` calls the global
  `randf`, `randi`, `randf_range`, `randi_range`, `randomize` or `seed` (the CI check, P5).
- **`ChanceStreams`** is built at stage 1 and held only by App and the tasks that reseed. App asks
  it for each module's stream and hands the `ChanceSource` to that module. `stream(name)` makes a
  play stream on first ask and caches it; the same name returns the same instance (§ 9).
  `stream(name, presentation_seed)` with `presentation_seed >= 0` makes a presentation stream,
  seeded at once and never reseeded. Asking for a name already made in the other list logs a fault
  and returns the existing stream.
- **A stream's seed** is `StableHash.stream_seed(seed_value, stream_name)`: FNV-1a 64 over the 8
  bytes of `seed_value` (`PackedByteArray.encode_s64`, little-endian) followed by the UTF-8 bytes
  of the name, as a signed 64-bit `int`. Every bit of a 53-bit master seed enters the hash, so no
  two master seeds are folded together before hashing (P6: seeds differing only in bit 0 or bit 52
  gave different stream seeds), and `RandomNumberGenerator.seed` takes the full 64-bit result
  exactly (P6). The hash is ours because `String.hash()` is not promised stable (§ 9); GDScript's
  wrapping multiply gives the published FNV-1a 64 values (P6).
- **`reseed(master_seed)`** sets every play stream's `seed` from that hash, on the same objects
  (P6: the state then equals a fresh generator's). It does not touch presentation streams. A
  `master_seed` outside [0, 2^53 - 1] logs a fault and reseeds nothing.
- **Unseeded**: a play stream is unseeded until the first `reseed`. Drawing from it logs a fault
  and returns `0.0` (or `lo`), so a test sees the fault and the game does not crash (§ 5.1: nothing
  draws before the launch tasks).
- **The streams now**:

  | Stream | Kind | Seed value | Holder | GDD |
  |---|---|---|---|---|
  | `hits` | play | the master seed | Hits | Hits rule 25 |
  | `sound.takes` | presentation | a constant from Sound's knobs data | Sound | Sound rule 15 |
  | `hud.idle.1` to `hud.idle.4` | presentation | the slot, 1 to 4 | the HUD's plate of that slot | HUD rule 11a, formula 10 |
  | `fx` | presentation | a constant from Combat presentation's knobs data | Combat presentation | look only |

  Creature behaviour has no stream (its rule 4).
- **The master seed of a new game** comes from `ChanceStreams.fresh_master_seed()`, which draws 53
  bits from a generator that called `randomize()` (the only call of it, inside `src/core/chance/`).
  A test passes a fixed master seed to the new-game task instead.
- **Stream positions are not saved** (§ 9, Hits rule 28: "a blow loaded and struck again may land
  differently"). P6 showed `state` can be saved and set back exactly; if the game-designer wants
  reloads not to reroll (§ 20), `SeededChance` gains `position()`/`set_position(state)` and the
  positions become kept `int` fields of `game/chance`. Not decided here.
- **Tests** pass `FixedChance.new([0.1, 0.9])` (scripted values, in order) or
  `SeededChance` reseeded with a constant: the same test gives the same numbers every run.

### Decision 9: `Log` is injected

`Log` is a plain `RefCounted` with `info`, `warn` and `fault`, built at stage 1 over a `LogSink`
and handed to every module that logs, in its constructor (parameter `logger`). There is no static
`Log.` call and no `print` outside `src/core/log/` (the CI check). A module given no log is given
a `NullLog` by its builder (App never does this; tests may). `ConsoleLogSink` writes with `print`
and `push_error`; `RecordingLogSink` keeps lines for assertions. A test asserts "no fault" by the
recording sink's count. ADR-0007's sealed records call `push_error` in a setter (they hold no
logger); that is allowed and is not a `print`.

### Decision 10: the composition root, its record and the Boot stages

`App._ready()` runs `BootStages` stage by stage into one `Services` record: a `RefCounted` with
one typed field per service, all null at first. **A stage builds a service only if its field is
still null**, so a test fills some fields with fakes (a `FakeWorldQuery`, a `ManualClockSource`)
and runs the real rest (LP-S16). Each stage is a short function (the 40-line rule); App appends
every module that has `teardown()` to `Services.built` in the order built.

```
Stage 1  LogSink, Log; AppExit (App itself); get_tree().auto_accept_quit = false (ADR-0004);
         ClockView, then ClockWriter(view); Deferrer; ChanceStreams (play streams unseeded)
         Physics behaviour check in a scratch space (§ 6.6)
Stage 2  DataCatalog.load_all(root, schemas) -> ValidationReport           (ADR-0007)
Stage 3  Text.load_language(lang, report)                                   (ADR-0007)
Stage 4  Settings (user://settings.json)
Stage 5  GameFlow._init(modes, tuning, clock_writer, clock_view, app_exit, deferrer, logger)
         (the asker-token maker is ready from here)
Stage 6  Input
Stage 7  WorldState (ADR-0003); SaveFile(dir, fileops)
Stage 8  Heroes and party (stat catalogue opens)
Stage 9  Roster, Conditions, Hits, Hero actions, Creature behaviour, Movement, each with its
         records, ChanceSource and narrow bases; each registers its stats (catalogue closes)
         and calls register_fields(world_state); bind_condition_layer, bind_strike_sink
Stage 10 WorldLayer and WorldViewport in the tree; MoverRegistry, PhysicsWorldQuery, NavQuery;
         the voice bus pool; SaveAndLoad(world_state, save_file, writers in § 6.8 order,
         modes, its token, logger); World structure (setup with the CollectStep, store, registry,
         its token); SaveAndLoad.bind_places(world structure); RenderBridge, Sound, Kit (screens'
         tokens), HUD, Combat presentation (Nodes: new or instantiate, setup, add_child)
Stage 11 connect_listeners(): one function per listening module (ADR-0006)
Stage 12 FrameLoop.setup(deferrer, game_flow.clock_source(), clock_view, logger, true);
         every step registered in ADR-0004 Decision 2's order; add_child(FrameLoop)
Stage 13 GameFlow.start(&"boot"); then the launch call (ADR-0004) with the launch tasks and the
         mode to enter after them, made with App's own token. START-UP IS DONE when this call
         returns: it is the last statement of App._ready.
Frame 1  F0 applies Boot; with start-up done, Game flow asks for Loading with the launch tasks
         (ADR-0004 Decision 3, 1e)
```

The combat room's launch tasks: new game (clear the store, write the master seed, reseed), build
the party, load the room, make its creatures; then Exploring (Game flow rule 11b). A refused
required file stops Boot at stage 2 (ADR-0007) and stage 13 is not reached.

The **wiring test** (`tests/integration/app/app_wiring_test.gd`) builds App under `scene_root` and
checks every field of `Services` is set, each listener connected in order (ADR-0006), each module
with a token was given a distinct one, and `teardown` of everything leaves nothing (Decision 11).

### Decision 11: `teardown()`, and proving a clean end

Every module that connects a signal, stores a `Callable`, holds a bound partner (`bind_*`), keeps a
queue or makes engine objects outside the tree has `teardown() -> void`, which:
disconnects every connection it made (by the same `Callable`), clears its queues and stored
callables, sets its `bind_*` partner to null, and frees or removes what it made outside the tree
(the voice bus pool removes its buses by name prefix, § 4.3). It is safe to call twice.

- **App** calls `teardown()` on `Services.built` in reverse order from `_exit_tree()`, which runs
  once after `get_tree().quit()`, still inside the tree (P7). Then it clears the record.
- **Tests** call `teardown()` in `after_each` on every module they built, then drop references.
- **Which links need it** (P4): a plain method connection (`sig.connect(_on_x)`) and a stored
  method `Callable` do not keep the listener alive; a `bind(...)` that carries an object, a lambda
  that uses the holder's members, and a `var` that points back (Hits and Conditions after
  `bind_*`) do, until `teardown`. So play code connects named methods only (also ADR-0006's and the
  `Deferrer`'s rule), and `teardown` is what breaks the remaining cycles.
- **How a test proves a clean end**: keep a `WeakRef` to each object built, run `teardown`, drop
  the strong references, and assert every `get_ref()` is null (P4); assert
  `Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)` is what it was before the test,
  or `Node.get_orphan_node_ids()` holds nothing new (P4); for Sound, `AudioServer.bus_count` as
  before (§ 4.3). A leak also shows at exit as "ObjectDB instances were leaked" (P4), which
  `run.sh` does not yet treat as a failure (Risks).

### Architecture Diagram

```
                          App (Node, src/app/)  --- builds, in Boot stages 1..13 --->  Services
                           |  hands each module what it needs, once:
     _init(...) -----------+-----------------------------------------+------- setup(...) before add_child
     RefCounted systems                                              |        Nodes (FrameLoop, Sound, HUD,
     (Game flow, H&P, Hits, Conditions, Roster, ...)                 |        World structure, kit, ...)
        |  typed on narrow @abstract bases (fakes in tests)          |
        |  bind_* once: Hits <-> Conditions; SaveAndLoad -> World    |
        |                                                            |
   capabilities handed, never named:  ClockWriter -> Game flow only;  asker tokens -> each asker
                                                            
   play state: one owner each --- reads: views / narrow bases --- changes: commands in steps
        |                                         
        | one-off facts: set_field now (write-through)       continuous values: SaveWriter.write_to
        v                                                                  ^
   WorldState (one, refilled in place) <---- SaveAndLoad.collect() (fixed order) ----+
        ^      ^                                 ^ before a save (f7_between)          
        |      | SaveFile.read: scratch, swap    | before a place unloads (World structure's task, f0_modes)
   ChanceStreams.reseed(master_seed): every play stream refilled in place
   quit: App._exit_tree -> teardown() in reverse Boot order
```

### Key Interfaces

```gdscript
# src/app/services.gd
## Every service built at Boot, one typed field each, null until its stage builds it.
## A test fills some fields before App.setup(); a stage skips a field that is already set.
class_name Services extends RefCounted
var log_sink: LogSink
var logger: Log
var app_exit: AppExit
var clock_view: ClockView
var clock_writer: ClockWriter
var deferrer: Deferrer
var chance: ChanceStreams
var data: DataCatalog
var text: Text
var settings: Settings
var game_flow: GameFlow
var input_reader: InputReader
var world_state: WorldState
var save_file: SaveFile
var heroes: HeroesAndParty
var roster: Roster
var conditions: Conditions
var hits: Hits
var hero_actions: HeroActions
var creatures: CreatureBehaviour
var movement: Movement
var mover_registry: MoverRegistry
var world_query: WorldQuery
var nav_query: NavQuery
var save_and_load: SaveAndLoad
var world: WorldStructure
var sound: Sound
var kit: Kit
var hud: Hud
var combat_presentation: CombatPresentation
var render_bridge: RenderBridge
var frame_loop: FrameLoop
## Every module with teardown(), in the order built. App tears down from the end.
var built: Array[Object] = []

# src/app/app.gd
## The composition root: the only child of app.tscn; builds every service in Boot stages.
class_name App extends Node
## Optional, before add_child: a record with some services already set (fakes).
func setup(prefilled: Services) -> void
## Runs stages 1 to 13; the launch call is its last statement (start-up is done).
func _ready() -> void
## Tears every module down in reverse Boot order (runs once after quit, P7).
func _exit_tree() -> void
## The built record, for the wiring test.
func services() -> Services

# src/core/log/log_sink.gd
## Where log lines go. Console in the game; a recording sink in tests.
@abstract class_name LogSink extends RefCounted
@abstract func write(level: int, tag: StringName, text: String) -> void

# src/core/log/log.gd
## The one log, injected (parameter name `logger`, never `log`).
class_name Log extends RefCounted
enum Level { INFO, WARN, FAULT }
func _init(sink: LogSink) -> void
func info(tag: StringName, text: String) -> void
func warn(tag: StringName, text: String) -> void
## A broken rule or a misuse; tests assert none were logged.
func fault(tag: StringName, text: String) -> void
## Faults logged so far.
func fault_count() -> int

# src/core/log/null_log.gd
## A log that discards everything; _init() calls super(<a discarding sink>).
class_name NullLog extends Log
func _init() -> void

# src/core/chance/chance_source.gd  (architecture § 13.3, unchanged)
@abstract class_name ChanceSource extends RefCounted
@abstract func next_float() -> float                 # [0, 1)
@abstract func next_int(lo: int, hi: int) -> int     # lo..hi inclusive

# src/core/chance/seeded_chance.gd
## A stream over one RandomNumberGenerator. Unseeded until refill; a draw before that faults.
class_name SeededChance extends ChanceSource
func _init(logger: Log) -> void
## Sets the generator's seed in place (ChanceStreams only).
func refill(stream_seed: int) -> void
func is_seeded() -> bool

# src/core/chance/stable_hash.gd
## FNV-1a 64 (P6: matches the published vectors). Pure: no state.
class_name StableHash extends RefCounted
static func fnv1a64(bytes: PackedByteArray) -> int
## FNV-1a 64 of seed_value's 8 bytes (encode_s64) followed by the name's UTF-8 bytes.
static func stream_seed(seed_value: int, stream_name: StringName) -> int

# src/core/chance/chance_streams.gd
## Named, cached streams. Play streams are reseeded from the master seed; presentation streams
## are seeded once at creation from presentation_seed and never reseeded.
class_name ChanceStreams extends RefCounted
const MASTER_SEED_MAX: int = 9007199254740991          # 2^53 - 1 (ADR-0003 Decision 12)
func _init(logger: Log) -> void
func stream(stream_name: StringName, presentation_seed: int = -1) -> ChanceSource
## Refills every play stream in place; a seed outside 0..MASTER_SEED_MAX faults and does nothing.
func reseed(master_seed: int) -> void
## A new game's master seed, 53 random bits (the only randomize() in src/).
func fresh_master_seed() -> int

# src/persistence/save/save_writer.gd
## One module's continuous values, written into the store at the collect step (§ 6.8).
@abstract class_name SaveWriter extends RefCounted
## Writes this module's continuous values with set_field: only its own registered kinds; emits
## nothing, defers nothing, calls no other module, changes no state of its own.
@abstract func write_to(store: WorldState) -> void

# src/persistence/save/collect_step.gd
## Every SaveWriter, in the fixed order. Implemented by Save and load; handed to World structure.
@abstract class_name CollectStep extends RefCounted
@abstract func collect() -> void

# src/persistence/save/save_and_load.gd  (the rest is system 27's document and ADR-0008's)
class_name SaveAndLoad extends CollectStep
## writers: in § 6.8's order, empty slots left out. asker: the token App was given for it.
func _init(store: WorldState, save_file: SaveFile, writers: Array[SaveWriter],
    modes: ModeRequests, asker: RefCounted, logger: Log) -> void
## Once, at Boot stage 10. `places` is typed on the narrow base ADR-0008 names.
func bind_places(places: RefCounted) -> void
func collect() -> void
func teardown() -> void

# The shape every saving module follows (Conditions shown; Movement, Roster, H&P the same)
class_name Conditions extends ConditionLayer
## Registers this module's kinds and fields; keeps no reference to the store. Boot stage 9.
func register_fields(store: WorldState) -> void
## The adapter made once in _init; it holds Callable(self, "_write_to"), never self in a var.
func save_writer() -> SaveWriter
func teardown() -> void
```

`asker: RefCounted` and `places: RefCounted` stand for types ADR-0004 (the asker token) and
ADR-0008 (the place tasks base) are naming now; each takes that record's type name when it is
Accepted. `Settings`, `InputReader`, `Kit`, `RenderBridge`, `WorldStructure`, `Roster`,
`HeroActions`, `CreatureBehaviour`, `Movement` and `CombatPresentation` are the owners' names from
§ 3 and § 12; their constructors are their records' and stories'.

### Implementation Guidelines

1. CI must run the spine check on every push, and it must fail on: an `[autoload]` section in
   `project.godot`; in `src/`, `Engine.(get_singleton|register_singleton|has_singleton)(`,
   `get_node("/root`, `get_node_or_null("/root`, `$/root`, `$"/root`, `get_tree().root`,
   `get_tree().get_root()`, `get_tree().current_scene`, `.get_first_node_in_group(`,
   `.get_nodes_in_group(`, `static var`, `load(...).new(` and `preload(...).new(`, `Log.info(`,
   `Log.warn(`, `Log.fault(`; `print`, `printerr`, `print_rich`, `prints`, `printt` outside
   `src/core/log/`; `randf`, `randi`, `randf_range`, `randi_range`, `randomize`, `seed(` and
   `RandomNumberGenerator.new(` outside `src/core/chance/`; `ClockWriter.new` outside `src/app/`.
   The script in the probe folder (`spine_grep.sh`, P5) is the starting point for
   `tools/ci/spine_check.sh`. It is a text check: a match in a string or a comment fails too, and
   the line is rewritten.
2. A `RefCounted` module must take every dependency in `_init`; a `Node` must take them in
   `setup`, which its creator must call before `add_child`, and which must only store references.
3. A `Node` must never declare `_init` with parameters. `_ready` must check that `setup` ran and
   log a fault if it did not.
4. A module must hold a faked dependency as its narrow `@abstract` base, never as the concrete
   owner. A narrow base must have no `_init` parameters and no stored state.
5. An adapter must hold its owner through method `Callable`s only, never in a `var`.
6. A module must never construct, replace or reassign a service it was handed. Refill methods
   must fill the existing object and must be called only from a `LoadingTask` slice or the owner's
   own command.
7. A module must never write another module's state, fields in the store included.
8. A module that keeps saved fields must register them in `register_fields`, called by App at
   stage 9. A one-off fact must be written through at once; a continuous value must be written
   only in `write_to`.
9. `write_to` must not emit, defer, call another module or change state. `collect()` must only
   call the writers, in order.
10. A capability (asker token, `ClockWriter`) must come from App and must never be passed on,
    stored by a module it was not given to, or made outside App and tests.
11. Every random number must come from a `ChanceSource` handed in; a stream's name must be one of
    Decision 8's table or a new row added to it.
12. Every module with a connection, a stored callable, a `bind_*` partner, a queue or engine
    objects outside the tree must have `teardown()`, safe to call twice. Play code must connect
    named methods only (no `bind` of an object, no lambda that uses members).
13. Every unit test that builds a module must call its `teardown()` in `after_each`; one test per
    module must prove a clean end with `WeakRef`s (Decision 11).
14. A public name must not shadow a member of `Object`, `RefCounted`, `Node` or `Resource`
    (§ 13.1); a parameter must not be named `log`, `seed`, `name` or `call`.

## Alternatives Considered

### Alternative 1: services as autoloads

- **Description**: `Log`, `Chance`, `GameFlow`, `WorldState` registered as autoloads and named
  directly.
- **Pros**: no composition root; no constructor parameters; the engine's usual way.
- **Cons**: a test cannot swap one per test; an autoload keeps state between tests; each has its
  own `_process` in tree order (against ADR-0004); `--check-only -s` fails on autoload names (the
  reference); ADR-0003 already forbids a global store.
- **Estimated Effort**: less at first, more in every test.
- **Rejection Reason**: it defeats unit testing and the one frame order.

### Alternative 2: a service locator (a registry object passed around, looked up by name)

- **Description**: App builds a `Registry`; every module takes it and asks `registry.find(&"hits")`.
- **Pros**: one constructor parameter for every module; easy to add a service.
- **Cons**: a module's real dependencies are hidden; a missing service fails at run time, not at
  construction; a name typed in a lookup is exactly the spoofable form Decision 4 rejects; a fake
  must be registered under the right name.
- **Estimated Effort**: about the same.
- **Rejection Reason**: dependencies stop being visible in signatures and checked by types.

### Alternative 3: nodes placed in scenes, wired by exported `NodePath`s or `@export` references

- **Description**: `app.tscn` holds every service node; the inspector wires them.
- **Pros**: visible in the editor; no Boot code.
- **Cons**: gameplay systems would have to be Nodes, so unit tests need a tree; wiring lives in a
  scene file no reviewer reads; construction order is tree order; `setup` timing cannot be
  guaranteed (P2: `_ready` before a late `setup`).
- **Estimated Effort**: less code, more scene upkeep.
- **Rejection Reason**: against "plain `RefCounted` systems" (§ 4) and against Decision 2's order.

### Alternative 4: replace objects on load and rewire every holder

- **Description**: a load makes a new store, new streams and a new party; App re-runs the wiring.
- **Pros**: no refill code; nothing stale inside an object.
- **Cons**: every holder and every connection must be redone (P3: a holder of the old object sees
  nothing of the new one); a missed holder fails silently; ADR-0003 Decision 12 measured the
  refill and promises a failed read leaves the store as it was, which replacement does not give
  for free.
- **Estimated Effort**: more, and the bugs are silent.
- **Rejection Reason**: P3, and ADR-0003.

### Alternative 5: one global generator seeded once

- **Description**: `seed(master_seed)` at new game; every system calls `randf()`.
- **Pros**: no streams.
- **Cons**: a sound's take or an idle blink changes the next blow's roll; presentation would change
  outcomes (principle 6); a test cannot fix one system's numbers.
- **Estimated Effort**: less.
- **Rejection Reason**: P6 shows separate streams do not disturb each other; one stream would.

## Consequences

### Positive

- Every dependency is in a signature; a missing one fails at construction, a wrong type at parse.
- A fake missing a method does not load (P1); a fake is typed exactly where the real one is.
- Saves, loads and "Try again" never rewire anything.
- A test can prove it left nothing behind.
- Who may ask for a mode, write the clocks or touch the store is visible in one file.

### Negative

- App and `BootStages` are long; the wiring test is the price of keeping them right.
- Every saving module carries an adapter and a `register_fields`.
- Long constructors appear (the HUD's `setup` takes eight). Accepted: a long signature is honest.
- No scene other than `app.tscn` and the harness scenes runs with services (§ 6.1).

### Neutral

- `GameFlow` takes `_init` rather than ADR-0004's `setup` (an ask).
- Static functions remain for pure arithmetic.

## Risks

| Risk | What would show it | Fallback |
|---|---|---|
| A class is built from a loaded script and is an abstract instance doing nothing (P1) | A system that silently does nothing; the spine check catches `load(...).new(` but not a script held in a variable | Ban `Script.new()` on variables too in the check; review `new(` on anything but a class name |
| A module forgets `teardown` and leaks a cycle | Its clean-end test (Validation 11); "ObjectDB instances were leaked" at exit | `run.sh` greps that warning and fails (an ask of the runner's owner) |
| `Services` grows past what a reader follows | Review | Split the record by layer; stages unchanged |
| ADR-0004's token type or launch call differ from what Decision 4 and stage 13 assume | ADR-0004's amended Key Interfaces | Rename here; the rule (a handed object, checked by identity) does not change |
| ADR-0008 does not name a narrow base for `bind_places` | ADR-0008 | Save and load holds World structure as its concrete class, still bound once |
| The text check flags a string or a comment | A failed CI run on a harmless line | Rewrite the line; never add an exemption list |
| The game-designer wants reloads not to reroll (§ 20) | Their answer | Save stream positions (P6 shows it is exact): `game/chance` gains kept `int` fields |
| An abstract base needs an `_init` parameter after all | A design that wants state on a base | Make it a concrete helper object the base's users take separately; never give the base state |

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| heroes-and-party.md | TR-party-015, rules 20 and 21: a building step from new or from a save; the save holds the rule-2 record only; restore without announcements | Decision 6 makes the building step a refill of the one Heroes and party instance, called only from a Loading task, so holders and listeners survive; Decision 7 gives H&P a `SaveWriter` that writes only the rule-2 record at collect; the building step's own announcements stay H&P's (rule 20) |
| conditions.md | TR-conditions-015, rule 25: saved per hero; rebuilt in the building step without announcements | Decision 7: Conditions' `SaveWriter` writes each hero's conditions as records made with `make()`, at collect; Decision 6: Conditions is rebuilt in place inside the building step, from a Loading task, with nothing announced |
| hits-damage-and-defence.md | TR-hits-015, rule 25: one chance source with injectable numbers; the account of a blow kept (`account_keep` 32) | Decision 8: Hits is handed the `hits` play stream as a `ChanceSource` in `_init`, and a test hands `FixedChance` or a seeded stream; Decision 5: Hits alone owns the accounts, read through `last_accounts(out)`, `account_keep` from its knobs record |
| sound-playback-and-mix.md | TR-sound-010, rule 15: takes and pitch spread from a chance source a test can fix | Decision 8: Sound gets the `sound.takes` presentation stream through `setup`, seeded at creation from a data constant and never reseeded, so play is untouched; a test hands `FixedChance` |
| hud.md | TR-hud-007, rule 11a and formula 10: idle faces; each plate's generator seeded with the slot, 1 to 4, when the HUD is made, never again | Decision 8: streams `hud.idle.1` to `hud.idle.4`, presentation streams with seed value the slot, made at stage 10 when the HUD is set up and never reseeded; each plate holds its own, so a given seed gives one sequence |

Ownership requirements found by searching the baseline for "reads", "owns", "only", "never",
"saved", "nothing": all fit Decision 5's table and Decision 7.

| Id | What | Covered by |
|---|---|---|
| TR-party-005 | Only H&P writes a pool | Decision 5 (owner only writer; `PartyPools` commands) |
| TR-party-013 | No clock of its own | Decision 5 (clocks owned by Game flow; read through `ClockView`) |
| TR-movement-004 | `walk_speed` read from H&P | Decision 3 (`PartyStats` handed to Movement) |
| TR-movement-016, TR-roster-014 | Saved | Decision 7 (Movement and Roster `SaveWriter`s; Roster writes a death through) |
| TR-actions-018, TR-hits-018, TR-behaviour-017 | Nothing saved | Decision 7 (no fields, no writer; slots kept); leaving an area is ADR-0008's |
| TR-hud-002, TR-hud-021, TR-feedback-022 | No figure of its own; nothing saved | Decision 5 (HUD and Combat presentation own drawn pieces only) |
| TR-flow-008 | Only the owner leaves its mode | Decision 4 (the asker token makes "the owner" an identity) |
| TR-behaviour-003 | No chance | Decision 8 (no stream handed) |
| TR-input-002 | Systems read named actions | Decision 5 (Input owns bindings); the rest is ADR-0009's |

None found that this rule cannot cover.

## Performance Implications

- **CPU**: nothing per frame. Boot builds about 35 objects once (not measured). `collect()` costs
  one `set_field` per continuous value at a save or a place change (ADR-0003 measured a large save
  at 119 to 143 ms for the whole write; the collect is part of the same stopped frame). A `reseed`
  hashes a handful of short names (not measured; microseconds, guessed).
- **Memory**: one adapter per saving module; one `RandomNumberGenerator` per stream (eight now).
- **Load Time**: none beyond Boot.
- **Network**: none.

## Migration Plan

None: no code exists yet. The first story builds `Log`, `LogSink`, `NullLog`, `RecordingLogSink`,
`StableHash`, `SeededChance`, `ChanceStreams`, `FixedChance`, the `Services` record, `App` and
`BootStages` stage 1, and `tools/ci/spine_check.sh` with its CI step, with Validation 1 to 6. Each
later module story adds its constructor, its `teardown`, its clean-end test and its stage lines.

**Rollback plan**: if a rule here proves wrong, it is changed in this record and the spine check
together; the composition root is the only place that changes for a construction rule.

## Validation Criteria

Unit tests (the project's runner, no tree):

1. `StableHash.fnv1a64` gives cbf29ce484222325, af63dc4c8601ec8c and 85944171f73967e8 (as signed
   `int`s) for `""`, `"a"`, `"foobar"`; `stream_seed(2^53 - 1, &"hits")` differs from
   `stream_seed(2^53 - 2, &"hits")` and from `stream_seed(2^53 - 1, &"hits2")`.
2. `ChanceStreams`: the same name returns the same instance; `hits` drawn before `reseed` logs one
   fault; `reseed(7)` twice gives the same `hits` sequence; `sound.takes` drawn before `reseed`,
   then `reseed(7)`: no fault, and its next value is what it would have been without the reseed;
   `reseed(-1)` and `reseed(2^53)` log a fault and change nothing; a holder's reference is the
   same object after `reseed`.
3. Two streams: 10 draws from `hits` are the same with or without draws from `fx` between.
4. `SeededChance.next_float()` over 100,000 draws stays in [0, 1); `next_int(1, 3)` gives 1 and 3.
5. `Log` with a `RecordingLogSink`: levels and order; `fault_count`; `NullLog` discards.
6. The spine check on planted faults finds each, and on a clean tree finds none (P5 as a test of
   `tools/ci/spine_check.sh`).
7. Every narrow base: `get_script().is_abstract()` true; its script has no `_init` with
   parameters and declares no `var` (read from `get_script_property_list()` and
   `get_script_method_list()`).
8. Per saving module: `write_to` into a real `WorldState` writes only kinds the module registered
   (compare `ids_by_kind` before and after for every other kind), emits nothing (a recording
   listener on each of its signals), defers nothing (`Deferrer.pending()` unchanged).
9. Per write-through module: each one-off fact is in the store in the step it happened.
10. `SaveAndLoad.collect()` with recording writers calls them once each in § 6.8's order; with
    `RecordingCollectStep`, World structure's place-change task calls `collect` once before
    `area_left` (§ 11.2).
11. Per module, clean end: build it with its dependencies, connect its listeners, run `teardown`,
    drop references; every `WeakRef` is empty (P4).
12. Hits and Conditions after `bind_*`: without `teardown` the `WeakRef`s stay set; with it they
    clear (the cycle is real and `teardown` breaks it); a second `bind_*` logs a fault.

Integration tests (in the tree, `tests/run.sh`):

13. The wiring test: App with a pre-filled `Services` (fake `WorldQuery`, `NavQuery`,
    `ManualClockSource`) builds the rest; every field is set; tokens are distinct; after
    `_exit_tree` every `WeakRef` to a built module is empty, the orphan node count is as before,
    and `AudioServer.bus_count` is as before.
14. A `Node` service whose `setup` is skipped logs its fault in `_ready` (P2).
15. Save round trip in place: references to `WorldState`, `ChanceStreams`, Heroes and party and
    Conditions taken at Boot equal those after a load; the HUD redraws on "party ready"; a failed
    read (no save) goes to Loading's failure path and the store dump is unchanged.
16. New game twice: the store holds only the new `game/chance` record before the building steps;
    `hits` gives the sequence of the new master seed.

On a real machine: none needed; nothing here depends on a display, a sound card or a controller.

## Related

- `docs/architecture/architecture.md` § 3.3, § 4, § 5.1, § 5.3, § 6.1, § 6.2, § 6.8, § 8.2,
  § 8.3, § 9, § 10.2, § 11, § 12, § 13.1, § 13.3 to § 13.5, § 16 (principles 2, 4, 8, 10), § 20
- ADR-0003 (Decisions 1, 2, 12; Key Interfaces), ADR-0004 (Decisions 2, 3, 5, 10; Key
  Interfaces), ADR-0007 (its assumptions A1 to A5, kept here)
- `design/gdd/heroes-and-party.md` rules 2, 20, 21; `conditions.md` rule 25;
  `hits-damage-and-defence.md` rules 25, 28; `sound-playback-and-mix.md` rule 15; `hud.md` rule
  11a, formula 10; `hero-actions.md` rule 30; `creature-behaviour.md` rules 4, 40;
  `creature-roster-and-threat-reading.md` rule 24; `party-movement-and-camera.md` rule 23
- `tests/README.md` (the runner)

## Review record

Written 2026-12-12; not yet reviewed.

When this record was finished, ADR-0004 did not yet carry the amendments its technical director's
review asked for (the asker token type, `LoadingTask.abandon()`, `ClockView.world_running()`, the
launch call). Decision 4 and stage 13 use them by role, not by name; they take ADR-0004's names
when it is amended. Names of ADR-0004 this record relies on: `FrameLoop` (`setup`, `add_step`,
`PHASES`, `f0_modes`, `f7_between`), `ClockView` (`level_in_force`), `ClockWriter` (`write`),
`ClockSource`, `AppExit`, `Deferrer`, `LoadingTask` (`Status.FAILED`), `ModeRequests` (`request`,
`request_loading`, `leave`, `swap`, `next_phase`, `slow`, `top`), `GameFlow` (`setup`, `start`,
`clock_source`), `ModeRow`, `FlowTuning`, Decision 2's registration order and Decision 3's 1e.
