## The world picture's layer (ADR-0002 Decision 8 and Key Interfaces; ADR-0011 Decision 1):
## a `CanvasLayer` at layer 0 under App, after `InputReader` and before `InterfaceLayer` (10), so the
## interface is drawn over the world at the window's own resolution. It holds `WorldViewport`, the
## `SubViewport` the world is drawn into (multisampled by the `msaa` knob, no other anti-aliasing),
## and `WorldPicture`, the `TextureRect` that draws that viewport across the whole window with linear
## filtering. It never sizes the viewport: `RenderBridge` does, in `setup` and on every window resize
## (never a stretching container, Decision 8). Takes no service; set up before `add_child`
## (ADR-0005). Boot stage 9 places it (period-rendering lead ruling (a)). Not thread-safe: main
## thread only.
##
## Example (App at Boot stage 9; the bridge at stage 10 (b)):
## [codeblock]
## var display: WorldDisplay = WorldDisplay.new()
## display.setup(render_knobs)
## add_child(display)   # after InputReader, before InterfaceLayer
## var world: World3D = display.world_viewport().find_world_3d()   # for PhysicsWorldQuery
## bridge.setup(render_knobs, keeper, view_knobs, place_view, display.world_viewport(),
##         display.world_picture(), fx_lights_max, logger)
## [/codeblock]
class_name WorldDisplay
extends CanvasLayer

## The layer of the world picture, under the interface's 10 (ADR-0011 Decision 1).
const LAYER: int = 0
## Node names, as ADR-0002 and ADR-0011 name them.
const DISPLAY_NAME: StringName = &"WorldDisplay"
const VIEWPORT_NAME: StringName = &"WorldViewport"
const PICTURE_NAME: StringName = &"WorldPicture"

var _viewport: SubViewport = null
var _picture: TextureRect = null


## Before `add_child`: names the layer, sets it to layer 0 and makes `WorldViewport` and
## `WorldPicture` under it. The viewport takes `knobs.msaa` samples for 3D (`msaa_mode`), no 2D
## multisampling, no screen-space anti-aliasing and no TAA, and draws every frame; its size is the
## bridge's to set. The picture covers the whole window at any size (full-rect anchors), scales the
## viewport's texture to its rect with linear filtering, and lets every pointer event through.
## A second call changes nothing.
func setup(knobs: RenderKnobs) -> void:
	if _viewport != null:
		return
	name = DISPLAY_NAME
	layer = LAYER
	_viewport = SubViewport.new()
	_viewport.name = VIEWPORT_NAME
	_viewport.msaa_3d = msaa_mode(knobs.msaa)
	_viewport.msaa_2d = Viewport.MSAA_DISABLED
	_viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	_viewport.use_taa = false
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_viewport)
	_picture = TextureRect.new()
	_picture.name = PICTURE_NAME
	_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_SCALE
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.texture = _viewport.get_texture()
	add_child(_picture)


## `WorldViewport`, the `SubViewport` the world is drawn into; null before `setup`. App hands it to
## `RenderBridge.setup` and reads its `find_world_3d()` once at stage 9 (ADR-0010 amendment
## 2026-12-13); `PlaceRoot` goes under it.
func world_viewport() -> SubViewport:
	return _viewport


## `WorldPicture`, the `TextureRect` that draws `WorldViewport` across the window; null before
## `setup`. App hands it to `RenderBridge.setup`.
func world_picture() -> TextureRect:
	return _picture


## The viewport's 3D multisampling for the `msaa` knob's sample count (1, 2 or 4, as the render
## schema allows; 1 is none). A count the schema would refuse gives none.
##
## Example:
## [codeblock]
## WorldDisplay.msaa_mode(4)   # Viewport.MSAA_4X
## [/codeblock]
static func msaa_mode(samples: int) -> Viewport.MSAA:
	match samples:
		2:
			return Viewport.MSAA_2X
		4:
			return Viewport.MSAA_4X
		_:
			return Viewport.MSAA_DISABLED
