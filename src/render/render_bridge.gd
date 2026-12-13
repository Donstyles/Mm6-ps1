## The one writer of the world's camera, sun, dynamic lights and global shader values
## (ADR-0002 Decisions 4, 7, 8, 9, 12 and Key Interfaces; the camera as ADR-0017 Decision 6).
## A Node, not a RefCounted: it will own the PartyView subtree and hear the window's resize.
## Built so far: `setup` with ADR-0002's signature, which makes `MoverFeet` and adds every global
## shader value before any world shader loads, and `teardown` (period-rendering story 005); the
## shader clocks of `present` (story 009). The camera, `ViewKick`, `PictureView`, `LightPool`,
## the sun and the warm-up are later stories'. Not thread-safe: main thread only.
##
## Example (App at Boot stage 10 (b), then (f); a test hands a `RecordingShaderGlobalWriter`):
## [codeblock]
## var bridge: RenderBridge = RenderBridge.new()
## bridge.setup(render_knobs, keeper, view_knobs, ledger.render_view(), world_viewport,
##         world_picture, logger)
## add_child(bridge)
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

## Before any place is held (period-rendering lead ruling 6): no haze. `haze_most` 0 means the
## haze takes nothing of any surface, whatever the other figures are.
const NO_HAZE_MOST: float = 0.0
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


## `globals` is where global shader values go; null (App's case) writes the engine's own
## through a `ShaderGlobalWriter`. Tests hand a `RecordingShaderGlobalWriter`.
func _init(globals: ShaderGlobalWriter = null) -> void:
	_globals = globals if globals != null else ShaderGlobalWriter.new()


## Boot stage 10 (b) (ADR-0002 Key Interfaces; ADR-0005: set up before `add_child`). Makes
## `MoverFeet` and adds every global shader value before any world shader loads, so no material
## holds a stale copy: the haze figures with no haze and `shadow_keep` 1 (lead ruling 6), the
## patch and skirt values from `knobs` (`shade_patch` off sets `patch_on` 0, `shadow_skirt` off
## sets `skirt_on` 0; `mover_count` 0 until Figures' first write), `mover_feet` the `MoverFeet`
## texture, and the three clocks at 0. Stores `view`, `view_knobs`, `place`, `world_viewport` and
## `world_picture` for the later stories. A second call on a set-up bridge is one fault and
## changes nothing.
func setup(knobs: RenderKnobs, view: PartyViewSource, view_knobs: ViewKnobs,
		place: PlaceRenderView, world_viewport: SubViewport, world_picture: TextureRect,
		logger: Log) -> void:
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
	_mover_feet = MoverFeet.new()
	_add_globals()


## The `MoverFeet` made once in `setup`; App hands it to Figures only (Boot stage 10 (d)). Null
## before `setup` and after `teardown`.
func mover_feet() -> MoverFeet:
	return _mover_feet


## Removes every global `setup` added and lets go of what it made and was handed (ADR-0005
## D10), so a bridge set up next in the same process (Boot's "Try again") adds them again with no
## engine error. App frees the node after. Does nothing on a bridge not set up.
func teardown() -> void:
	if not _set_up:
		return
	for global_name: StringName in _added:
		_globals.remove_global(global_name)
	_added.clear()
	_mover_feet = null
	_knobs = null
	_view = null
	_view_knobs = null
	_place = null
	_world_viewport = null
	_world_picture = null
	_logger = null
	_set_up = false


## The F6 step (ADR-0004 Decision 2), added after Combat presentation and Sound. So far it writes
## the shader clocks: `world_time`, `stage_time` and `interface_time` from `clocks`, each wrapped
## at `SHADER_CLOCK_PERIOD`. Reads time only from the `clocks` it is handed, never a stored one
## (ADR-0004 Decision 5). Allocates nothing.
func present(clocks: ClockView) -> void:
	_write_clocks(clocks)


## A clock's seconds wrapped at `SHADER_CLOCK_PERIOD`, in [0, SHADER_CLOCK_PERIOD).
##
## Example:
## [codeblock]
## RenderBridge.wrapped_clock(3603.5)   # 3.5
## [/codeblock]
static func wrapped_clock(seconds: float) -> float:
	return fposmod(seconds, SHADER_CLOCK_PERIOD)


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
	_add(HAZE_TONE_SPAN, RenderingServer.GLOBAL_VAR_TYPE_VEC2, NEUTRAL_TONE_SPAN)
	_add(HAZE_NEAR_RGB, vec3_type, NEUTRAL_HAZE_RGB)
	_add(HAZE_FAR_RGB, vec3_type, NEUTRAL_HAZE_RGB)
	_add(SHADOW_KEEP, vec3_type, SHADOW_KEEP_NONE)
	_add(MOVER_FEET, RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, _mover_feet.texture())
	_add(MOVER_COUNT, RenderingServer.GLOBAL_VAR_TYPE_INT, 0)
	_add(PATCH_ON, float_type, 1.0 if _knobs.shade_patch else 0.0)
	_add(SKIRT_ON, float_type, 1.0 if _knobs.shadow_skirt else 0.0)
	_add(PATCH_REACH_H, float_type, _knobs.patch_reach_h)
	_add(WORLD_TIME, float_type, 0.0)
	_add(STAGE_TIME, float_type, 0.0)
	_add(INTERFACE_TIME, float_type, 0.0)


func _add(global_name: StringName, type: RenderingServer.GlobalShaderParameterType, value: Variant) -> void:
	_globals.add_global(global_name, type, value)
	_added.append(global_name)
