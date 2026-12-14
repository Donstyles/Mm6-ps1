## Every service built at Boot, null until its stage builds it (ADR-0005 Decision 9, Key
## Interfaces). A whole-game test may pre-fill only the fields typed on a narrow base. Each later
## story adds its own field, its stage line and its append to `built` (Guideline 13); a field
## whose class does not exist yet is not declared.
class_name Services
extends RefCounted

## Where log entries go. Pre-fillable.
var log_sink: LogSink
## The game's logger, over `log_sink`.
var logger: Log
## Who answers the window's close request. Pre-fillable.
var app_exit: AppExit
## Read-only clocks.
var clock_view: ClockView
## The one writer of `clock_view`, handed to Game flow.
var clock_writer: ClockWriter
## Chance streams by name.
var chance: ChanceStreams
## Where data and text files are read from (Boot stage 2). Pre-fillable.
var data_source: DataSource
## The one data catalogue, closed after stage 2. Only App and Settings hold it (ADR-0007 A2).
var data: DataCatalog
## Holds announcement answers until the frame loop drains them; built at the end of stage 2, only
## when Boot goes on (ADR-0005 Decision 9, ruling 2026-12-13).
var deferrer: Deferrer
## Every word the player reads (stage 3).
var text: Text
## The player's options and bindings, both files read (stage 4). Only App and the options screens
## hold it (ADR-0015 Decision 8).
var settings: Settings
## The mode stack, pause level and clocks (stage 5).
var game_flow: GameFlow
## What advances the clocks each frame: Game flow's adapter unless one was pre-filled. Pre-fillable.
var clock_source: ClockSource
## The one node with `_process`; built at stage 12 and added to the tree by App.
var frame_loop: FrameLoop
## Every connection in the game; built at Boot stage 11 (Boot story 011). Null until then.
var wiring: Wiring
## The node that collects the engine's input events; added to App's tree at stage 6.
var input_reader: InputReader
## Input and bindings (stage 6).
var input: InputSystem
## The one world-state store (stage 7; ADR-0003 Decision 12), handed to every holder of a saved
## field and never replaced: a new game `clear()`s it in place. Pre-fillable. Its `chance` writer is
## App's alone and has no field here (ADR-0005 Decision 4).
var world_state: WorldState
## World structure's ledger of the held place (stage 7; ADR-0008 Decision 6): made once, refilled in
## place, never replaced. Its views are handed out: `render_view()` to the render bridge (stage 10
## (b)). Not pre-fillable; it has no `teardown()`, so it is not in `built` (boot story 020).
var loaded_place: LoadedPlace
## Every place's manifest, read from `assets/baked/` at stage 7 after the data and checked once
## (ADR-0008 Decision 11; world story 013). Read-only after Boot; no `teardown()`, not in `built`.
## Not pre-fillable.
var place_catalog: PlaceCatalog
## Per cell of the held place: query state and navigation readiness (stage 7; ADR-0008 Decision 5).
## Made once, refilled for every place; no `teardown()`, not in `built`. Not pre-fillable.
var cells: CellStates
## One navigation map per size class (stage 7; ADR-0008 Decision 5), in `built` so its maps are
## freed even when World structure is not built; World structure's teardown frees them first.
## Not pre-fillable.
var nav_maps: NavMaps
## Save and load, the collect-and-bind slice (stage 10 (a); save-and-load story 001): the
## `CollectStep` World structure is set up with, over `world_state` and the saving modules' writers
## in the fixed order. Bound to World structure's `PlaceTasks` at stage 10 (e). Not pre-fillable.
var save_and_load: SaveAndLoad
## Where rays, sweeps and ground are asked: the `PhysicsWorldQuery` stage 9 builds after the mover
## registry over `WorldViewport`'s `World3D` (world queries story 014), handed to Movement and Sound.
## Pre-fillable (a test's fake is kept). No `teardown()`, so not in `built`.
var world_query: WorldQuery
## Every body as an upright cylinder (stage 9; ADR-0010 Decision 8). Held on its concrete class;
## its `PartMover` is App's alone and has no field here (ADR-0005).
var mover_registry: MoverRegistry
## How many instance uniforms each taker may hold (stage 9; ADR-0002 Key Interfaces). Handed to
## Figures, the parts' owner and Combat presentation at stage 10 by their stories.
var instance_slots: InstanceSlots
## Heroes and party (stage 8; ADR-0005 Decision 9, ADR-0018 Key Interfaces; heroes-and-party story
## 021): built over its sealed records with the stat catalogue open; stage 9 registers every
## module's stat rows and closes it. Handed to Movement as its `PartyStats`; its `end_frame` is the
## `f5_end_frame` step; Game flow hears its `party_down`. Stage 9 binds its build parts and
## registers its fields; its writer is Save and load's last (story 022). In `built` after the nav
## maps, before Movement. Not pre-fillable.
var heroes: HeroesAndParty
## Party movement and the party view (stage 9, last of the play modules; ADR-0005 Decision 9,
## ADR-0017; party movement story 015). Its keeper is `movement.view_keeper()`. Not pre-fillable.
var movement: Movement
## The world picture's layer, `WorldViewport` and `WorldPicture` (stage 9, added under App after
## `InputReader`; ADR-0002 Decision 8, ADR-0011 Decision 1). Freed with App's tree, so not in
## `built`. Not pre-fillable.
var world_display: WorldDisplay
## The one writer of the camera, sun, lights and shader globals (stage 10 (b), added under App at
## (f); ADR-0002, ADR-0017 Decision 6). Its `present` is the last `f6_present` step. Not
## pre-fillable.
var render_bridge: RenderBridge
## World structure, the `PlaceRoot` node (stage 10 (e); ADR-0008 Decision 1): set up, its fields
## registered, then added under `WorldViewport`, then its `place_tasks()` bound to Save and load.
## In `built` after the render bridge. Not pre-fillable.
var world: WorldStructure
## Sound (stage 10 (c)), set up and added under App.
var sound: Sound
## The interface's root piece (stage 10 (f)), under the `InterfaceLayer`.
var kit: Kit
## System 35's stand-in owner of the title (stage 10 (f)); null when the kit refused the title.
var title_owner: TitleOwner
## Game flow's stand-in owner of the Loading sheet (stage 10 (f), after the title's owner; interface
## kit story 044); null when the kit was not built or refused the sheet.
var loading_owner: LoadingOwner
## The start-up failure screen, when the data report stopped Boot (ADR-0007 Decision 8); else null.
var start_up_failure: StartUpFailureScreen
## App's one listener of `options_changed` and the hand-over of every owner's options (stage 10).
var options_handout: OptionsHandout
## Every module with `teardown()`, in the order built.
var built: Array[Object] = []
