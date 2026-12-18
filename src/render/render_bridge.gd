## The one writer of the world's camera, sun, dynamic lights and global shader values
## (ADR-0002 Decisions 4, 7, 8, 9, 12 and Key Interfaces; the camera as ADR-0017 Decision 6).
## A Node, not a RefCounted: it owns the PartyView subtree and hears the window's resize.
## Built so far: `setup` with ADR-0002's signature, which makes `MoverFeet` and adds every global
## shader value before any world shader loads, and `teardown` (period-rendering story 005); the
## shader clocks of `present` (story 009); the size of `WorldViewport`, set in `setup` and again in
## the frame `present` finds the window resized (story 006, Decision 8); `LightPool`, made in
## `setup` with its `Lights` node under `WorldViewport` and written by `present` (story 012; the
## amendment of 2026-12-14). `PartyView` with the one world `Camera3D`, made in `setup` and written
## last in each `present` from the shown pose and `fov` (`party_view_node`, `_write_camera`; story
## 007). `ViewKick` and `PictureView` are story 008's; `hand_sun` and the sun's shadow look in `present` (story 016); the sun flecks'
## pattern and the way to the handed sun (`dapple_pattern`, `sun_toward`; story 021); `place_loaded`
## recorded by `_on_place_loaded` and acted on in the next `present`: the place's one sun pointed,
## the seven globals and the camera's clear colour from the manifest (story 029). The far picture
## (`FarPicture`, a child of `WorldViewport`; story 033) and the far camera, written with the world
## camera's `far` in `_write_camera` (story 034). `make_sun`, each place's Sun (story 039). Every shader in `WarmUpSource.SHADERS` held from `setup`
## to `teardown` (`held_shaders`, story 040). Not thread-safe: main thread only.
##
## Example (App at Boot stage 10 (b), then (f); a test hands a `RecordingShaderGlobalWriter`):
## [codeblock]
## var bridge: RenderBridge = RenderBridge.new(null, window_size)   # App's RootWindowSize
## bridge.setup(render_knobs, keeper, view_knobs, ledger.render_view(),
##         world_display.world_viewport(), world_display.world_picture(), fx_lights_max, logger)
## # Stage 10 (e): World structure adds PartyView under PlaceRoot.
## world.setup(..., bridge.party_view_node(), ...)
## add_child(bridge)
## # Stage 10 (d): the pool goes to Combat presentation and the party light's owner only.
## var pool: LightPool = bridge.light_pool()
## loop.add_step(&"f6_present", bridge.present)
## # "Try again" or closing:
## bridge.teardown()
## [/codeblock]
class_name RenderBridge
extends Node

## The global shader value a world shader reads for world time (ADR-0002 "Time in shaders").
const WORLD_TIME: StringName = &"world_time"
## The global shader value for stage time, which runs while the world is held.
const STAGE_TIME: StringName = &"stage_time"
## The global shader value for interface time, which never stops.
const INTERFACE_TIME: StringName = &"interface_time"
## Every shader clock wraps at this many seconds (period-rendering lead ruling 2, 2026-12-13):
## a whole multiple of every cycle of 1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 20, 30 and 60 s, so a
## shader with any of those cycles reads it without a jump, and a 32-bit float holds 3600 to
## about 0.0002 s, so the value stays exact in a long session. A fixed figure, not a knob.
const SHADER_CLOCK_PERIOD: float = 3600.0

## The haze figures (ADR-0002 Decision 9; the look test's `env_haze` names and types).
const HAZE_REACH: StringName = &"haze_reach"
const HAZE_CURVE: StringName = &"haze_curve"
const HAZE_MOST: StringName = &"haze_most"
## Where the haze's even climb ends (story 035; art bible Section 2, "One air, one curve").
const HAZE_END: StringName = &"haze_end"
const HAZE_TONE_SPAN: StringName = &"haze_tone_span"
const HAZE_NEAR_RGB: StringName = &"haze_near_rgb"
const HAZE_FAR_RGB: StringName = &"haze_far_rgb"
## The darkest share of each light's pass a mover's shadow keeps (Decision 7).
const SHADOW_KEEP: StringName = &"shadow_keep"
## The shade patch and the skirt (Decision 7; Key Interfaces).
const MOVER_FEET: StringName = &"mover_feet"
const MOVER_COUNT: StringName = &"mover_count"
const PATCH_ON: StringName = &"patch_on"
const SKIRT_ON: StringName = &"skirt_on"
const PATCH_REACH_H: StringName = &"patch_reach_h"
## The sun flecks (story 021; `env_dapple.gdshaderinc`): the fixed pattern (`DapplePattern`, built in
## `setup`), and
## the way to the sun, across which every grounded shader reads it.
const DAPPLE_PATTERN: StringName = &"dapple_pattern"
const SUN_TOWARD: StringName = &"sun_toward"
## Before a sun is handed, the flecks are read as if the sun stood overhead. No grounded surface
## carries a fleck weight before a place is held, so this changes nothing on screen.
const SUN_TOWARD_NONE: Vector3 = Vector3.UP

## Before any place is held (period-rendering lead ruling 6): no haze. `haze_most` 0 means the
## haze takes nothing of any surface, whatever the other figures are.
const NO_HAZE_MOST: float = 0.0
## Before any place is held the haze takes no even climb (story 035): `haze_amount` is min(w, haze_most).
const NO_HAZE_END: float = 0.0
## Before any place is held (lead ruling 6): `shadow_keep` 1, so nothing darkens. Not a typed-in
## `shadow_keep`: a place's own comes from its manifest (story 029).
const SHADOW_KEEP_NONE: Vector3 = Vector3.ONE
## With no haze, the other haze figures only keep the formula defined until a manifest sets them
## (story 029): a reach and curve of 1 (no division by 0), a tone span whose ends are in order
## (smoothstep's edges), and black tones. They change nothing on screen; not tuning values.
const NEUTRAL_HAZE_REACH: float = 1.0
const NEUTRAL_HAZE_CURVE: float = 1.0
const NEUTRAL_TONE_SPAN: Vector2 = Vector2(0.0, 1.0)
const NEUTRAL_HAZE_RGB: Vector3 = Vector3.ZERO

## The sun's shadow reach in metres: one split, fixed by ADR-0002 Decision 11, not data.
const SUN_SHADOW_REACH: float = 40.0
## The made sun's energy (story 039). Fixed, not data: the sun takes no colour or brightness of its own
## into the picture (ADR-0002 Decision 4); the light function's sun branch never reads `LIGHT_COLOR`
## (`env_ground_light.gdshaderinc`), so this is the engine's own 1.0, set so no scene can change it.
const SUN_ENERGY: float = 1.0
## The made sun's cull mask: every one of the 20 render layers, the held-back 1 and 20 too
## (ADR-0002 Decision 12, Key Interfaces "Light layers").
const SUN_CULL_MASK: int = (1 << 20) - 1
## The sun's soft-shadow blur under Compatibility (Decision 11: 1.0; 0.7 under Mobile and Forward+ is a
## later story's). Under Compatibility it changes nothing; it is set, never tuned.
const SUN_SHADOW_BLUR: float = 1.0

## What `haze_colour_at` answers before a place is loaded.
const NO_HAZE_COLOUR: Color = Color(0.0, 0.0, 0.0, 1.0)
## The node that holds the world camera (ADR-0017 Decision 6); its parent stays at identity.
const PARTY_VIEW_NAME: StringName = &"PartyView"
## The world camera's own name under `PartyView`.
const CAMERA_NAME: StringName = &"Camera"
## The world camera's cull mask (ADR-0002 Decision 12): the room layers 2 to 19, and held-back layer 1
## until ADR-0001 names the layer of a plain surface built under no room (lead decision 8; story 007
## Implementation Notes). Layer 20 stays held back and is not drawn. Bits 0 to 18.
const VIEW_CULL_MASK: int = (1 << 19) - 1
## A manifest sun direction shorter than this is taken as unset (the bake writes a unit vector).
const MIN_SUN_LENGTH: float = 0.5

const _TAG: StringName = &"render"

var _globals: ShaderGlobalWriter
var _added: Array[StringName] = []
var _set_up: bool = false
var _knobs: RenderKnobs
var _view: PartyViewSource
var _view_knobs: ViewKnobs
var _place: PlaceRenderView
var _world_viewport: SubViewport
var _world_picture: TextureRect
var _logger: Log
var _mover_feet: MoverFeet
var _light_pool: LightPool
var _warm_up_source: WarmUpSource
# Stories 033 and 034: the far picture, its camera (the bridge's alone), what answers whether the
# eye's row wants the far picture, and the place's figures the cameras are written from.
var _far: FarPicture = null
var _far_camera: Camera3D = null
var _far_row: FarRowSource = null
# The `PieceCuller` App hands (place pipeline story 022); null steps nothing.
var _culler: PieceCuller = null
var _view_far: float = 0.0
var _far_near: float = 0.0
var _far_far: float = 0.0
# Place pipeline story 037: the sky the far picture was last given (null: none, the default).
var _sky_texture: Texture2D = null
var _sky_soft: float = 0.0
# Place pipeline story 038: the far forms the far picture was last given (null: none).
var _far_forms: PackedScene = null
# Story 021: the sun flecks' pattern, built in `setup` and let go in `teardown`.
var _dapple_pattern: ImageTexture = null
# Story 040: every shader in `WarmUpSource.SHADERS`, loaded on the main thread in `setup` and let go
# in `teardown`, so a place loaded later on a loader thread finds each one already held (Godot 4.7.2
# leaks one RefCounted per `#include` when a shader is first loaded on a loader thread).
var _held_shaders: Array[Shader] = []
var _window: WindowSize
# Story 029: the place_loaded recorded and not yet acted on, the way to the sun the manifest gave
# (it replaces the handed sun's basis once a manifest is loaded), and the world camera (made with
# `PartyView` in `setup`, story 007) with the Environment that clears it.
var _recorded_place: StringName = &""
var _place_pending: bool = false
var _manifest_toward: Vector3 = Vector3.ZERO
var _has_manifest_toward: bool = false
var _camera: Camera3D = null
var _clear_env: Environment = null
# Story 007: `PartyView`, the camera's parent, made in `setup`; and the pose `_write_camera` reads
# the shown pose into, made once so the frame allocates nothing.
var _party_view: Node3D = null
var _drawn: ViewPose = ViewPose.new()
# Story 030: the manifest of the place last loaded cleanly, whose rooms and openings the light masks
# read; null before one.
var _masks_manifest: PlaceManifest = null
# Story 016: the sun handed to the bridge, waiting for the next `present` to take its shadow look.
var _sun: DirectionalLight3D = null
var _sun_pending: bool = false
var _applied_look: ShadowLook = null
# The window size the viewport was last sized for; ZERO before the first sizing.
var _sized_for: Vector2i = Vector2i.ZERO


## `globals` is where global shader values go; null (App's case) writes the engine's own
## through a `ShaderGlobalWriter`. Tests hand a `RecordingShaderGlobalWriter`. `window` is the
## window's size as the kit reads it (ADR-0011's `WindowSize`: App's `RootWindowSize`, a
## `FixedWindowSize` in tests); with none, `setup` reports one fault when handed a viewport and
## `WorldViewport` is never sized (story 006; a seam beside ADR-0002's `setup` signature, as
## `globals` is).
func _init(globals: ShaderGlobalWriter = null, window: WindowSize = null) -> void:
	_globals = globals if globals != null else ShaderGlobalWriter.new()
	_window = window


## Boot stage 10 (b) (ADR-0002 Key Interfaces; ADR-0005: set up before `add_child`). Makes
## `MoverFeet` and adds every global shader value before any world shader loads, so no material
## holds a stale copy: the haze figures with no haze and `shadow_keep` 1 (lead ruling 6), the
## patch and skirt values from `knobs` (`shade_patch` off sets `patch_on` 0, `shadow_skirt` off
## sets `skirt_on` 0; `mover_count` 0 until Figures' first write), `mover_feet` the `MoverFeet`
## texture, the sun flecks' fixed pattern (`dapple_pattern`, `DapplePattern`) with `sun_toward`
## straight up until a sun is handed (story 021), and the three clocks at 0. `MoverFeet` is handed the knobs, this bridge's writer and
## `logger`, so its `write` sets `mover_count` through the same door (story 004). Makes the
## `LightPool` from `knobs`, `fx_lights_max` (Combat presentation's knob, handed as a value; App
## hands 0 until that record exists; outside 0 to 7 the pool reports one fault and uses the nearest
## end) and `logger`, and adds its `Lights` node under `world_viewport`, beside `PlaceRoot`
## (story 012; ADR-0002 amendment 2026-12-14). Stores `view`, `view_knobs`, `place`, `world_viewport` and
## `world_picture` for the later stories. Sizes `world_viewport` to `knobs.world_lines` high and as
## wide as the window's shape asks (`world_picture_size`; Decision 8, story 006); `world_picture`
## already covers the window (`WorldDisplay`). A second call on a set-up bridge is one fault and
## changes nothing; a bridge made with no `WindowSize` but handed a viewport reports one fault and
## leaves the viewport's size alone. After the globals, loads every shader in
## `WarmUpSource.SHADERS` on the main thread and holds it until `teardown` (`held_shaders`, story 040),
## so no place loaded later on a loader thread is the first to load one. Makes `PartyView` with the
## one world `Camera3D` (story 007, ADR-0017 Decision 6): perspective, `KEEP_HEIGHT`, `near`
## `view_near`, `far` `view_far`, doppler off, `VIEW_CULL_MASK`, current; added to nothing
## (`party_view_node()`); its `fov` is first written by the first `present`.
func setup(knobs: RenderKnobs, view: PartyViewSource, view_knobs: ViewKnobs,
		place: PlaceRenderView, world_viewport: SubViewport, world_picture: TextureRect,
		fx_lights_max: int, logger: Log) -> void:
	if _set_up:
		logger.fault(_TAG, "setup called on a bridge already set up; ignored")
		return
	_set_up = true
	_knobs = knobs
	_view = view
	_view_knobs = view_knobs
	_place = place
	_world_viewport = world_viewport
	_world_picture = world_picture
	_logger = logger
	_mover_feet = MoverFeet.new(knobs, _globals, logger)
	_light_pool = LightPool.new(knobs, fx_lights_max, logger)
	_dapple_pattern = ImageTexture.create_from_image(DapplePattern.image())
	_make_party_view()
	if _world_viewport != null:
		_world_viewport.add_child(_light_pool.lights_node())
		_make_far_picture()
	_add_globals()
	_hold_shaders()
	if _world_viewport != null and _window == null:
		logger.fault(_TAG, "setup: no WindowSize handed to the bridge; WorldViewport is not sized")
	_fit_world_viewport()


## The shaders `setup` loaded and holds, one per path of `WarmUpSource.SHADERS` in its order (story
## 040; world-structure story 012, lead ruling 2). A copy: editing it changes nothing held. Empty
## before `setup` and after `teardown`. Tests read it; no play module needs it.
func held_shaders() -> Array[Shader]:
	return _held_shaders.duplicate()


## The `MoverFeet` made once in `setup`; App hands it to Figures only (Boot stage 10 (d)). Null
## before `setup` and after `teardown`.
func mover_feet() -> MoverFeet:
	return _mover_feet


## The `LightPool` made once in `setup` (story 012). App hands it at Boot stage 10 (d) to Combat
## presentation (look lights) and to the party light's owner, and to nobody else; the
## `WarmUpTask` gets it from the bridge that makes the task. Null before `setup` and after
## `teardown`.
##
## Example:
## [codeblock]
## var pool: LightPool = bridge.light_pool()
## var handle: int = pool.ask()   # LightPool.NO_LIGHT when every look light is held
## pool.set_look(handle, where, 0.6, 6.0, Color(1.0, 0.5, 0.2))
## [/codeblock]
func light_pool() -> LightPool:
	return _light_pool


## The `FarPicture` made in `setup` (story 033): its viewport is a child of `WorldViewport`. The
## place loader adds far forms under its `forms_root()` and gives the world's sky mesh its
## `world_sky_material()`. Null before `setup`, after `teardown` and when `setup` was handed no
## viewport.
func far_picture() -> FarPicture:
	return _far


## The far picture's camera (story 034), made here and written only here. Exposed for the tests that
## read it; no play module may (render_check.sh fails any other script that names it). Null as
## `far_picture()` is.
func far_camera() -> Camera3D:
	return _far_camera


## Hands the bridge what answers whether the eye's row wants the far picture drawn (ADR-0020
## Decision 3; `PieceCuller` in time). Each `present` sets the far viewport to update or not from
## it; with none handed the far picture always updates. Handing another (or null) replaces it.
##
## Example:
## [codeblock]
## bridge.hand_far_row_source(culler)
## [/codeblock]
func hand_far_row_source(source: FarRowSource) -> void:
	_far_row = source


## Hands the bridge the `PieceCuller` it holds and steps (ADR-0020 Decision 3; place pipeline story
## 022): each `present` calls its `cull_step` with the shown eye position, the pose the one camera
## is written from, before the light pool presents and before the far picture's switch, so both
## read this frame's row. App also hands the same culler with `hand_far_row_source` and to the
## light pool's `hand_drawn_pieces`. Handing another (or null) replaces it.
##
## Example:
## [codeblock]
## bridge.hand_piece_culler(PieceCuller.new(ledger.piece_view(), ledger.render_view()))
## [/codeblock]
func hand_piece_culler(culler: PieceCuller) -> void:
	_culler = culler


## The `PieceCuller` handed with `hand_piece_culler`; null before and after `teardown`.
func piece_culler() -> PieceCuller:
	return _culler


## Hands the bridge the source of the warm-up's material list (story 025). The real source reads the
## held place and the figure kinds (ADR-0001 and ADR-0014, Blocked); a test hands a list. With none the
## task has nothing to draw and is `DONE` in its first slice.
##
## Example:
## [codeblock]
## bridge.set_warm_up_source(source)
## [/codeblock]
func set_warm_up_source(source: WarmUpSource) -> void:
	_warm_up_source = source


## A new `WarmUpTask` (task id `&"render_warm_up"`) for a loading list: last in every list, after the
## creature task and Figures' `figures_task` (ADR-0008 Decision 4). It draws the handed source's
## materials in batches of `warm_up_batch` in `WorldViewport`, lending lights from the pool. Null
## before `setup` and after `teardown`.
##
## Example:
## [codeblock]
## loading_list.append(bridge.warm_up_task())
## [/codeblock]
func warm_up_task() -> LoadingTask:
	if not _set_up or _knobs == null:
		return null
	return WarmUpTask.new(_warm_up_source, _world_viewport, _light_pool, _knobs.warm_up_batch)


## Hands the bridge the place's one `DirectionalLight3D` (a seam ADR-0002 allows: the bridge is the
## one writer of the sun; story 029 calls this on `place_loaded`, a test hands one it made). The sun's
## shadow is set from `shadow_look` in the next `present`, not here, and that `present` writes
## `sun_toward`, the way to the sun the flecks are read across (story 021). Handing another sun (or null)
## replaces it.
##
## Example:
## [codeblock]
## bridge.hand_sun(sun)
## bridge.present(clocks)   # sets the atlas, the soft filter and the sun's fixed shadow settings
## [/codeblock]
func hand_sun(sun: DirectionalLight3D) -> void:
	_sun = sun
	_sun_pending = sun != null


## A new sun for a place, not in the tree and held by nothing here (period-rendering story 039;
## ADR-0002 Decision 4: every place holds one). App hands it to `WorldStructure.setup` as the
## `sun_maker` (world-structure story 007 ruling 1), so the render code stays the one maker of a
## `DirectionalLight3D` (`tools/ci/render_check.sh`). The light has the sun's fixed shadow settings
## (`_set_sun_fixed`), `light_cull_mask` `SUN_CULL_MASK` (every layer) and `light_energy`
## `SUN_ENERGY`. It is not pointed and takes no shadow look here: `place_loaded` finds it in the
## `Place` and the next `present` points it the manifest's way with the look `shadow_look` names.
## Needs no `setup`.
##
## Example:
## [codeblock]
## world_structure.setup(..., logger, render_bridge.make_sun)
## [/codeblock]
func make_sun() -> DirectionalLight3D:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	_set_sun_fixed(sun)
	sun.light_cull_mask = SUN_CULL_MASK
	sun.light_energy = SUN_ENERGY
	return sun


## The look last applied to a sun by `present` (its map size and filter), or null when none has been.
func applied_shadow_look() -> ShadowLook:
	return _applied_look


## `PartyView`, a `Node3D` holding the one world `Camera3D` (ADR-0017 Decision 6; ADR-0002 Key
## Interfaces), made in `setup` and not in the tree: World structure's `setup` adds it under
## `PlaceRoot` at Boot stage 10 (e), and nothing else moves it, so it stays at identity. The camera
## is written by this bridge alone (`present`, last); a picture test moves it through the
## `PartyViewSource` it hands `setup`. Null before `setup` and after `teardown`.
##
## Example:
## [codeblock]
## world.setup(catalog, ..., figures, render_bridge.party_view_node(), effects, logger, sun_maker)
## [/codeblock]
func party_view_node() -> Node3D:
	return _party_view


## The place name `_on_place_loaded` last recorded, `&""` before any.
func recorded_place() -> StringName:
	return _recorded_place


## Connected by App to `WorldStructure.place_loaded` at Boot stage 11 (ADR-0006 Decision 3; wiring
## 19). Records the name and that a place was loaded, and changes nothing else: the sun, the haze
## figures, `shadow_keep` and the camera are written in the next `present` (story 029).
##
## Example:
## [codeblock]
## App connects WorldStructure.place_loaded to bridge._on_place_loaded
## [/codeblock]
func _on_place_loaded(place_name: StringName) -> void:
	_recorded_place = place_name
	_place_pending = true


## The haze colour of the floor under `point` (ADR-0002 Decision 7, Key Interfaces; story 031): the
## colour of the room the held place's view finds at `point` (the place's own where it finds none),
## faded toward each lighter room joined by an opening, by `HazeFade.colour_at`, the code the bake
## runs, with `haze_blend` and `haze_blend_side` from the render knobs. A mover's owner sets its
## `haze_colour` instance uniform from it when the value changes by more than one step in 255.
## Black (alpha 1) before a place is loaded, when `haze_most` is 0 and the colour is not read.
## Allocates nothing.
##
## Example:
## [codeblock]
## var colour: Color = bridge.haze_colour_at(feet)
## [/codeblock]
func haze_colour_at(point: Vector3) -> Color:
	if _masks_manifest == null or _knobs == null or _place == null:
		return NO_HAZE_COLOUR
	return HazeFade.colour_at(point, _place.room_at(point), _masks_manifest.rooms, _masks_manifest.openings,
			_knobs.haze_blend, _knobs.haze_blend_side, _masks_manifest.haze_colour)


## Removes every global `setup` added and lets go of what it made and was handed (ADR-0005
## D10), so a bridge set up next in the same process (Boot's "Try again") adds them again with no
## engine error, and tears the `LightPool` down, which takes `Lights` from `WorldViewport` and
## frees it. Lets go of every held shader (story 040). Frees `PartyView` with its camera when it was
## never added to a parent; one in the tree is its parent's to free (World structure's `PlaceRoot`,
## freed with App's tree). App frees the node after. Does nothing on a bridge not set up.
func teardown() -> void:
	if not _set_up:
		return
	# The far world's materials read the haze globals: free them before the globals go.
	if _far != null:
		_far.teardown()
	for global_name: StringName in _added:
		_globals.remove_global(global_name)
	_added.clear()
	if _light_pool != null:
		_light_pool.teardown()
	_light_pool = null
	_far = null
	_far_camera = null
	_far_row = null
	_culler = null
	_view_far = 0.0
	_far_near = 0.0
	_far_far = 0.0
	_sky_texture = null
	_sky_soft = 0.0
	_far_forms = null
	_warm_up_source = null
	_mover_feet = null
	_dapple_pattern = null
	_held_shaders.clear()
	_knobs = null
	_view = null
	_view_knobs = null
	_place = null
	_world_viewport = null
	_world_picture = null
	_logger = null
	_window = null
	_sized_for = Vector2i.ZERO
	_sun = null
	_sun_pending = false
	_applied_look = null
	_recorded_place = &""
	_place_pending = false
	_has_manifest_toward = false
	_camera = null
	_clear_env = null
	if _party_view != null and is_instance_valid(_party_view) and _party_view.get_parent() == null:
		_party_view.free()
	_party_view = null
	_masks_manifest = null
	_set_up = false


# Story 040: loads each path of `WarmUpSource.SHADERS` here, on the main thread, after the globals are
# added, and holds it until `teardown`. A path that does not load as a `Shader` is one fault each and
# is left out.
func _hold_shaders() -> void:
	for path: String in WarmUpSource.SHADERS:
		var shader: Shader = ResourceLoader.load(path) as Shader
		if shader == null:
			_logger.fault(_TAG, "setup: the listed shader %s did not load" % path)
			continue
		_held_shaders.append(shader)


## The F6 step (ADR-0004 Decision 2), added after Combat presentation and Sound. So far: first,
## when the window's size differs from the one `WorldViewport` was last sized for, sizes it again,
## so the frame that finds a resize draws at the new size (Decision 8; the kit finds a resize the
## same way, ADR-0011 Decision 2); then, when a `place_loaded` was recorded, the place (story 029:
## the sun pointed, the seven globals, the camera); then the held place's sky (place pipeline story
## 037, `_sync_sky`: given to the far picture in the frame `place_loaded` is acted on, taken back
## in the first frame after the place is left); then the sun's shadow look (story 016);
## then the handed `PieceCuller`'s `cull_step` at the shown eye position (place pipeline story
## 022); then, the light pool's
## `present` writes the lights from the values handed this frame (story 012); then the shader clocks, `world_time`, `stage_time` and
## `interface_time` from `clocks`, each wrapped at `SHADER_CLOCK_PERIOD`; then the far picture's
## update switch (story 033); last the cameras (`_write_camera`: the world camera from the shown
## pose and `fov`, story 007; the far camera, story 034). Reads time only from the
## `clocks` it is handed, never a stored one (ADR-0004 Decision 5). Allocates nothing.
func present(clocks: ClockView) -> void:
	_fit_world_viewport()
	if _place_pending:
		_apply_place()
	_sync_sky()
	_sync_far_forms()
	if _sun_pending:
		_apply_shadow_look()
	if _culler != null and _view != null:
		_view.shown_pose(_drawn)
		_culler.cull_step(_drawn.origin)
	if _light_pool != null:
		_light_pool.present()
		if _masks_manifest != null:
			_light_pool.apply_masks(_masks_manifest, _place)
	_write_clocks(clocks)
	if _far != null and _far_row != null:
		_far.set_updating(_far_row.far_picture_wanted())
	_write_camera()


## The size of the world picture for a window of `window_px` (ADR-0002 Decision 8): `world_lines`
## high and as wide as the window's shape asks, the window's width x `world_lines` / its height,
## rounded, never capped. ZERO for a window with no area (a minimised window can report 0 by 0).
##
## Example:
## [codeblock]
## RenderBridge.world_picture_size(Vector2i(1366, 768), 540)    # (960, 540)
## RenderBridge.world_picture_size(Vector2i(3840, 1080), 540)   # (1920, 540)
## [/codeblock]
static func world_picture_size(window_px: Vector2i, world_lines: int) -> Vector2i:
	if window_px.x <= 0 or window_px.y <= 0:
		return Vector2i.ZERO
	var width: int = roundi(float(window_px.x) * float(world_lines) / float(window_px.y))
	return Vector2i(maxi(1, width), world_lines)


## A clock's seconds wrapped at `SHADER_CLOCK_PERIOD`, in [0, SHADER_CLOCK_PERIOD).
##
## Example:
## [codeblock]
## RenderBridge.wrapped_clock(3603.5)   # 3.5
## [/codeblock]
static func wrapped_clock(seconds: float) -> float:
	return fposmod(seconds, SHADER_CLOCK_PERIOD)


# Story 016 (ADR-0002 Decision 11, Key Interfaces): the handed sun's shadow from `shadow_look`. The map
# size and the soft filter come from `shadow_looks[shadow_look]` through `RenderingServer`, never from
# a literal; the rest is the sun's own fixed settings: shadow on, one split (orthogonal), reach 40 m,
# `shadow_normal_bias` 0, `light_angular_distance` 0, `shadow_blur` 1. A look is data: c, d and e differ
# only by their row.
func _apply_shadow_look() -> void:
	_sun_pending = false
	if _sun == null or not is_instance_valid(_sun) or _knobs == null:
		return
	_write_sun_toward()
	var look: ShadowLook = _knobs.shadow_look_now()
	if look == null:
		_logger.fault(_TAG, "present: shadow_look names no look; the sun's shadow is left alone")
		return
	var quality: int = _filter_quality(look.filter)
	RenderingServer.directional_shadow_atlas_set_size(look.map_size, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(quality as RenderingServer.ShadowQuality)
	_set_sun_fixed(_sun)
	_applied_look = look


# The sun's own fixed settings (ADR-0002 Decision 11): shadow on, one split (orthogonal), reach 40 m,
# `shadow_normal_bias` 0, `light_angular_distance` 0, `shadow_blur` 1. Set by `make_sun` and again by
# `_apply_shadow_look`, so a handed sun made elsewhere (a test's) takes them too.
static func _set_sun_fixed(sun: DirectionalLight3D) -> void:
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = SUN_SHADOW_REACH
	sun.shadow_normal_bias = 0.0
	sun.light_angular_distance = 0.0
	sun.shadow_blur = SUN_SHADOW_BLUR


# Story 007 (ADR-0017 Decision 6): `PartyView` and its one camera, set before the tree. `fov` is left
# as made until the first `present` writes the view's.
func _make_party_view() -> void:
	_party_view = Node3D.new()
	_party_view.name = PARTY_VIEW_NAME
	_camera = Camera3D.new()
	_camera.name = CAMERA_NAME
	_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	_camera.near = _view_knobs.view_near
	_camera.far = _view_knobs.view_far
	# Doppler off is the engine's default and is left so: spine_check bans setting the property.
	_camera.cull_mask = VIEW_CULL_MASK
	_camera.current = true
	_party_view.add_child(_camera)


# Story 033: the far picture, a child of WorldViewport, and the camera that looks through it. The
# camera is current in its own viewport; its pose, fov, near and far are written by `_write_camera`.
func _make_far_picture() -> void:
	_far = FarPicture.new()
	_far.build(_world_viewport, _knobs.msaa)
	_far_camera = Camera3D.new()
	_far_camera.name = &"FarCamera"
	_far_camera.keep_aspect = Camera3D.KEEP_HEIGHT   # doppler stays at its disabled default
	_far.viewport().add_child(_far_camera)
	_far.attach_camera(_far_camera)


# The cameras, written last in `present` (ADR-0017 Decision 6; its amendment 2026-12-14). Story 007: the
# world camera's `transform` (its parent `PartyView` stays at identity) from the drawn pose, which is
# the shown pose until story 008's kick, and its `fov` from `fov_deg()` only when above 0 (before any
# options the keeper has logged its one fault; the bridge logs nothing). Story 034: the world camera's
# `far` is the held place's baked `view_far` (the knob's with none held, or none baked); the far camera
# takes the world camera's pose and `fov` as just written, with `near` and `far` from the manifest's `far_near` and
# `far_far` (the world camera's own range for a place with no far picture); the far sky dome stands on
# its eye. One call writes both, so the far picture is never a frame behind the world picture's
# camera. Allocates nothing.
func _write_camera() -> void:
	if _camera == null or not is_instance_valid(_camera):
		return
	if _view != null:
		_view.shown_pose(_drawn)
		_camera.transform = _drawn.to_transform()
		var fov: float = _view.fov_deg()
		if fov > 0.0 and _camera.fov != fov:
			_camera.fov = fov
	var far: float = _view_far if _view_far > 0.0 else _view_knobs.view_far
	if _camera.far != far:
		_camera.far = far
	if _far != null:
		_far.set_world_sky_distance(far * FarPicture.SKY_RADIUS_SHARE)
	if _far_camera == null:
		return
	var pose: Transform3D = _camera.global_transform if _camera.is_inside_tree() else _camera.transform
	_far_camera.transform = pose
	_far_camera.fov = _camera.fov
	var has_far_picture: bool = _far_far > 0.0
	_far_camera.near = _far_near if has_far_picture else _camera.near
	_far_camera.far = _far_far if has_far_picture else far
	_far.follow(pose.origin, _far_camera.far)


# Story 021: the way to the handed sun, for the flecks. A DirectionalLight3D shines along its -Z, so
# the way to it is its +Z, in the world when the sun is in the tree.
func _write_sun_toward() -> void:
	if _has_manifest_toward:
		_globals.set_vec3(SUN_TOWARD, _manifest_toward)
		return
	var basis: Basis = _sun.global_basis if _sun.is_inside_tree() else _sun.basis
	_globals.set_vec3(SUN_TOWARD, basis.z.normalized())


# Story 029: acts on the recorded place_loaded. A null manifest, a manifest with no haze figures or
# no sun direction, or a place with no sun or two is one fault and every value stays as it was.
func _apply_place() -> void:
	_place_pending = false
	if _place == null:
		_logger.fault(_TAG, "present: place '%s' loaded but the bridge holds no PlaceRenderView" % _recorded_place)
		return
	var manifest: PlaceManifest = _place.manifest()
	if manifest == null or manifest.haze == null:
		_logger.fault(_TAG, "present: place '%s' loaded with no manifest or no haze figures; the last values stand"
				% _recorded_place)
		return
	var suns: Array[DirectionalLight3D] = _place.suns()
	if suns.size() != 1 or suns[0] == null or not is_instance_valid(suns[0]):
		_logger.fault(_TAG, "present: place '%s' holds %d suns, not one; the last values stand"
				% [_recorded_place, suns.size()])
		return
	if manifest.sun_direction.length() < MIN_SUN_LENGTH:
		_logger.fault(_TAG, "present: place '%s' has no sun direction in its manifest; the last values stand"
				% _recorded_place)
		return
	var toward: Vector3 = manifest.sun_direction.normalized()
	_point_sun(suns[0], toward)
	_manifest_toward = toward
	_has_manifest_toward = true
	hand_sun(suns[0])
	_write_manifest_globals(manifest)
	_masks_manifest = manifest
	_view_far = manifest.view_far
	_far_near = manifest.far_near
	_far_far = manifest.far_far
	_show_camera(manifest.haze.far_colour)
	if _far != null:
		_far.set_clear_colour(manifest.haze.far_colour)


# Place pipeline story 037 (lead ruling 10): the held place's sky, drawn by the far picture and by
# nothing else. The view answers a picture from the place's `DONE` (so in the `present` that acts on
# `place_loaded`) until the place is freed. When what it answers differs from what the far picture
# was last given: the picture and its `horizon_soft` go to the far dome and the world picture's sky
# mesh is shown; with none (a place with no sky, or the place left) the dome's defaults come back
# and that mesh is freed, so the camera's clear colour shows as before. A frame with no change
# reads two values and writes nothing.
func _sync_sky() -> void:
	if _far == null or _place == null:
		return
	var texture: Texture2D = _place.sky_texture()
	var soft: float = _place.sky_horizon_soft() if texture != null else 0.0
	if texture == _sky_texture and soft == _sky_soft:
		return
	_sky_texture = texture
	_sky_soft = soft
	_far.set_sky_texture(texture)
	_far.set_horizon_soft(soft)
	_far.show_world_sky(texture != null)


# Place pipeline story 038 (lead ruling 15): the held place's far layers, stood under the far
# picture's forms root in the frame the view first answers them and taken away in the frame it
# answers none (the place left) or another. A frame with no change reads one value and writes
# nothing.
func _sync_far_forms() -> void:
	if _far == null or _place == null:
		return
	var scene: PackedScene = _place.far_forms()
	if scene == _far_forms:
		return
	_far_forms = scene
	_far.show_layers(scene)


# A DirectionalLight3D shines along its -Z, so it looks away from the sun: along -toward.
func _point_sun(sun: DirectionalLight3D, toward: Vector3) -> void:
	var up: Vector3 = Vector3.FORWARD if absf(toward.dot(Vector3.UP)) > 0.99 else Vector3.UP
	var basis: Basis = Basis.looking_at(-toward, up)
	if sun.is_inside_tree():
		sun.global_basis = basis
	else:
		sun.basis = basis


# The haze figures and shadow_keep, one write each; `sun_toward` is written by the sun's present.
func _write_manifest_globals(manifest: PlaceManifest) -> void:
	var haze: HazeFigures = manifest.haze
	_globals.set_float(HAZE_REACH, haze.reach)
	_globals.set_float(HAZE_CURVE, haze.curve)
	_globals.set_float(HAZE_MOST, haze.most)
	_globals.set_float(HAZE_END, HazeFormulas.haze_end(manifest.far_far, manifest.view_far, _view_knobs.view_far))
	_globals.set_vec2(HAZE_TONE_SPAN, haze.tone_span)
	_globals.set_vec3(HAZE_NEAR_RGB, _rgb(haze.near_colour))
	_globals.set_vec3(HAZE_FAR_RGB, _rgb(haze.far_colour))
	_globals.set_vec3(SHADOW_KEEP, _rgb(manifest.shadow_keep))


static func _rgb(colour: Color) -> Vector3:
	return Vector3(colour.r, colour.g, colour.b)


# The camera clears to the place's far haze colour and is current, so no black frame follows Loading.
func _show_camera(far_colour: Color) -> void:
	if _camera == null or not is_instance_valid(_camera):
		return
	if _clear_env == null:
		_clear_env = Environment.new()
		_clear_env.background_mode = Environment.BG_COLOR
	_clear_env.background_color = Color(far_colour.r, far_colour.g, far_colour.b, 1.0)
	_camera.environment = _clear_env
	_camera.current = true


# The engine's quality for a look's filter word (RenderSchema.SHADOW_FILTERS).
static func _filter_quality(filter: StringName) -> int:
	match filter:
		&"hard":
			return RenderingServer.SHADOW_QUALITY_HARD
		&"soft_very_low":
			return RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW
		&"soft_low":
			return RenderingServer.SHADOW_QUALITY_SOFT_LOW
		&"soft_medium":
			return RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM
		&"soft_high":
			return RenderingServer.SHADOW_QUALITY_SOFT_HIGH
		&"soft_ultra":
			return RenderingServer.SHADOW_QUALITY_SOFT_ULTRA
	return RenderingServer.SHADOW_QUALITY_SOFT_LOW


# Story 006: sizes WorldViewport when the window's size changed since it was last sized. An empty
# window keeps the last size. Nothing to size before setup, after teardown or with no window.
func _fit_world_viewport() -> void:
	if _world_viewport == null or _window == null or _knobs == null:
		return
	var window_px: Vector2i = _window.pixels()
	if window_px == _sized_for:
		return
	var size_px: Vector2i = world_picture_size(window_px, _knobs.world_lines)
	if size_px == Vector2i.ZERO:
		return
	_world_viewport.size = size_px
	if _far != null:
		_far.fit(size_px)
	_sized_for = window_px


# Story 009: one global write per clock a frame.
func _write_clocks(clocks: ClockView) -> void:
	_globals.set_float(WORLD_TIME, wrapped_clock(clocks.world_time()))
	_globals.set_float(STAGE_TIME, wrapped_clock(clocks.stage_time()))
	_globals.set_float(INTERFACE_TIME, wrapped_clock(clocks.interface_time()))


# Story 005: every global ADR-0002 names, added once, in this order.
func _add_globals() -> void:
	var float_type: RenderingServer.GlobalShaderParameterType = RenderingServer.GLOBAL_VAR_TYPE_FLOAT
	var vec3_type: RenderingServer.GlobalShaderParameterType = RenderingServer.GLOBAL_VAR_TYPE_VEC3
	_add(HAZE_REACH, float_type, NEUTRAL_HAZE_REACH)
	_add(HAZE_CURVE, float_type, NEUTRAL_HAZE_CURVE)
	_add(HAZE_MOST, float_type, NO_HAZE_MOST)
	_add(HAZE_END, float_type, NO_HAZE_END)
	_add(HAZE_TONE_SPAN, RenderingServer.GLOBAL_VAR_TYPE_VEC2, NEUTRAL_TONE_SPAN)
	_add(HAZE_NEAR_RGB, vec3_type, NEUTRAL_HAZE_RGB)
	_add(HAZE_FAR_RGB, vec3_type, NEUTRAL_HAZE_RGB)
	_add(SHADOW_KEEP, vec3_type, SHADOW_KEEP_NONE)
	_add(MOVER_FEET, RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, _mover_feet.texture())
	_add(MOVER_COUNT, RenderingServer.GLOBAL_VAR_TYPE_INT, 0)
	_add(PATCH_ON, float_type, 1.0 if _knobs.shade_patch else 0.0)
	_add(SKIRT_ON, float_type, 1.0 if _knobs.shadow_skirt else 0.0)
	_add(PATCH_REACH_H, float_type, _knobs.patch_reach_h)
	_add(DAPPLE_PATTERN, RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, _dapple_pattern)
	_add(SUN_TOWARD, vec3_type, SUN_TOWARD_NONE)
	_add(WORLD_TIME, float_type, 0.0)
	_add(STAGE_TIME, float_type, 0.0)
	_add(INTERFACE_TIME, float_type, 0.0)


func _add(global_name: StringName, type: RenderingServer.GlobalShaderParameterType, value: Variant) -> void:
	_globals.add_global(global_name, type, value)
	_added.append(global_name)
