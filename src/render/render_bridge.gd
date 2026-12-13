## The one writer of the world's camera, sun, dynamic lights and global shader values
## (ADR-0002 Decisions 4, 7, 8, 9, 12 and Key Interfaces; the camera as ADR-0017 Decision 6).
## A Node, not a RefCounted: it will own the PartyView subtree and hear the window's resize.
## Built so far: the shader clocks of `present` (period-rendering story 009). `setup` and the
## global values it adds are story 005's; the camera, sun and lights are later stories'.
## Not thread-safe: main thread only, called by the frame loop.
##
## Example (a test; App builds it with no argument, so the engine's globals are written):
## [codeblock]
## var globals: RecordingShaderGlobalWriter = RecordingShaderGlobalWriter.new()
## var bridge: RenderBridge = RenderBridge.new(globals)
## loop.add_step(&"f6_present", bridge.present)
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

var _globals: ShaderGlobalWriter


## `globals` is where global shader values go; null (App's case) writes the engine's own
## through a `ShaderGlobalWriter`. Tests hand a `RecordingShaderGlobalWriter`.
func _init(globals: ShaderGlobalWriter = null) -> void:
	_globals = globals if globals != null else ShaderGlobalWriter.new()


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
