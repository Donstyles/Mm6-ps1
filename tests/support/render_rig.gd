## Builds a `RenderBridge` with fakes for the period-rendering tests (story 005's shared rig): the
## render knobs from `RenderDataFactory` (start values with overrides), a `FixedPartyView`,
## `ViewKnobs` at ADR-0017's start values, a `FakePlaceRenderView` with no place held, a
## `SubViewport` and a `TextureRect` (neither in the tree), a `FixedWindowSize` of `WINDOW` the
## bridge sizes the viewport from (story 006), `fx_lights_max` for the bridge's `LightPool` (0 unless
## a test sets it before `set_up`; story 012), and a recording log. The shader stories
## use it, so their globals come from the bridge's own code, never from a test copy.
##
## Example:
## [codeblock]
## var rig: RenderRig = RenderRig.new({"shade_patch": false}, RecordingShaderGlobalWriter.new())
## rig.set_up()
## # ... assertions on rig.bridge ...
## rig.free_all()
## [/codeblock]
class_name RenderRig
extends RefCounted

var knobs: RenderKnobs
var view: FixedPartyView
var view_knobs: ViewKnobs
var place: FakePlaceRenderView
var viewport: SubViewport
var picture: TextureRect
var window: FixedWindowSize
var sink: RecordingLogSink
var logger: Log
var bridge: RenderBridge
## Handed to the bridge's `setup` for its `LightPool`; set it before `set_up`.
var fx_lights_max: int = 0
var _set_up: bool = false

## The rig's window: 16:9 at 1080 lines, so the viewport is sized 960 by 540 at the start knobs.
const WINDOW: Vector2i = Vector2i(1920, 1080)


## ADR-0017 Decision 9's start values for `ViewKnobs`.
static func view_knob_values() -> Dictionary:
	return {
		"eye_height": 1.6, "pitch_limit_deg": 75.0, "view_return_time": 0.3, "step_smooth_time": 0.08,
		"bob_height": 0.03, "step_length": 1.5, "land_dip_max": 0.12, "land_dip_time": 0.2,
		"dip_start_speed": 4.0, "view_near": 0.1, "view_far": 1000.0, "view_aspect_max": 4.0,
	}


## A rig whose render knobs are the start values with `knob_overrides`; `globals` is handed to
## the bridge (null: the engine's own writer).
func _init(knob_overrides: Dictionary = {}, globals: ShaderGlobalWriter = null) -> void:
	knobs = RenderDataFactory.record(knob_overrides)
	view = FixedPartyView.new()
	view_knobs = ViewKnobs.from_row(view_knob_values())
	place = FakePlaceRenderView.new()
	viewport = SubViewport.new()
	picture = TextureRect.new()
	window = FixedWindowSize.new(WINDOW)
	sink = RecordingLogSink.new()
	logger = Log.new(sink)
	bridge = RenderBridge.new(globals, window)


## Calls the bridge's `setup` with the rig's parts and returns the bridge.
func set_up() -> RenderBridge:
	bridge.setup(knobs, view, view_knobs, place, viewport, picture, fx_lights_max, logger)
	_set_up = true
	return bridge


## Tears the bridge down if it was set up, then frees the bridge, the viewport and the picture.
func free_all() -> void:
	if bridge != null:
		if _set_up:
			bridge.teardown()
		bridge.free()
		bridge = null
	if viewport != null:
		viewport.free()
		viewport = null
	if picture != null:
		picture.free()
		picture = null
