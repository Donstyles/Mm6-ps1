## Owns the `mover_feet` image and texture (ADR-0002 Key Interfaces, "The shade patch and the
## skirt"): a 16 by 4 `Image.FORMAT_RGBAF` texture, every texel at zero strength when made. The
## render bridge makes it once in `setup` and adds the texture as the global `sampler2D`
## `mover_feet`; App hands it to Figures at Boot stage 10 (d), and Figures calls `write` once a
## frame in its F6 step with its casting figures only (Decision 6). One column a mover:
## row 0 feet x, y, z and the patch's half size along the facing; row 1 facing x, z, the half
## size across and the strength; row 2 the skirt's centre x, y, z and strength; row 3 its axis
## x, z, half along and half across. Columns not written hold 0 in every channel.
## Not thread-safe: main thread only.
##
## Example (Figures' F6 step; `_patches` and `_skirts` kept and refilled, not made each frame):
## [codeblock]
## var feet: MoverFeet = render_bridge.mover_feet()
## feet.write(_patches, _skirts)                 # sets mover_count too
## var texture: ImageTexture = feet.texture()    # the global's value
## [/codeblock]
class_name MoverFeet
extends RefCounted

## Columns: one a mover, 16 movers at most (ADR-0002, fixed in the record, not a knob).
const WIDTH: int = 16
## Rows: the patch in rows 0 and 1, the skirt in rows 2 and 3 (ADR-0002's row layout).
const HEIGHT: int = 4
## Row 0: feet x, y, z and the patch's half size along the facing.
const ROW_PATCH_AT: int = 0
## Row 1: facing x, z, the patch's half size across, its strength.
const ROW_PATCH_SHAPE: int = 1
## Row 2: the skirt's centre x, y, z and its strength.
const ROW_SKIRT_AT: int = 2
## Row 3: the skirt's axis x, z, half along, half across.
const ROW_SKIRT_SHAPE: int = 3
## A texel no mover holds: zero strength (and zero everywhere else).
const EMPTY: Color = Color(0.0, 0.0, 0.0, 0.0)

const _TAG: StringName = &"render"

var _image: Image
var _texture: ImageTexture
var _globals: ShaderGlobalWriter
var _logger: Log
var _patch_on: bool
var _skirt_on: bool


## Makes the image, every texel 0, and the one texture made from it. `knobs` gives the two
## switches (`shade_patch`, `shadow_skirt`), read once here since the record is sealed; `globals`
## is the bridge's writer, through which `write` sets `mover_count`; `logger` takes the fault of
## too many entries.
func _init(knobs: RenderKnobs, globals: ShaderGlobalWriter, logger: Log) -> void:
	_patch_on = knobs.shade_patch
	_skirt_on = knobs.shadow_skirt
	_globals = globals
	_logger = logger
	_image = Image.create_empty(WIDTH, HEIGHT, false, Image.FORMAT_RGBAF)
	_texture = ImageTexture.create_from_image(_image)


## The one texture the global `mover_feet` holds; the same object for the whole life of this.
func texture() -> ImageTexture:
	return _texture


## The one image behind `texture()`, the same object for the whole life of this. For tests and
## debug views only: a caller must not write to it.
func image() -> Image:
	return _image


## Writes this frame's casting figures (period-rendering story 004): the first 16 `patches` into
## rows 0 and 1 and the first 16 `skirts` into rows 2 and 3, column i the i-th entry; every other
## texel 0. Then updates the one texture in place (`ImageTexture.update`) and sets `mover_count`
## to the larger of the two counts written. With `shade_patch` off no patch is written (nor
## counted), with `shadow_skirt` off no skirt; with both off it only sets `mover_count` 0 and
## leaves the texture as it is, so the shaders' loop reads nothing. More than 16 of either is
## one fault a call; the rest are dropped. Entries must not be null. Allocates nothing (a fault's
## text excepted).
##
## Example:
## [codeblock]
## feet.write(_patches, _skirts)   # 2 patches, 1 skirt: mover_count 2
## [/codeblock]
func write(patches: Array[FeetPatch], skirts: Array[FeetSkirt]) -> void:
	if patches.size() > WIDTH or skirts.size() > WIDTH:
		_logger.fault(_TAG, "MoverFeet.write handed %d patches and %d skirts; %d at most, the rest dropped"
				% [patches.size(), skirts.size(), WIDTH])
	if not _patch_on and not _skirt_on:
		_globals.set_int(RenderBridge.MOVER_COUNT, 0)
		return
	var patch_count: int = mini(patches.size(), WIDTH) if _patch_on else 0
	var skirt_count: int = mini(skirts.size(), WIDTH) if _skirt_on else 0
	_image.fill(EMPTY)
	for i: int in patch_count:
		var patch: FeetPatch = patches[i]
		_image.set_pixel(i, ROW_PATCH_AT,
				Color(patch.centre.x, patch.centre.y, patch.centre.z, patch.half_along))
		_image.set_pixel(i, ROW_PATCH_SHAPE,
				Color(patch.facing.x, patch.facing.y, patch.half_across, patch.strength))
	for i: int in skirt_count:
		var skirt: FeetSkirt = skirts[i]
		_image.set_pixel(i, ROW_SKIRT_AT,
				Color(skirt.centre.x, skirt.centre.y, skirt.centre.z, skirt.strength))
		_image.set_pixel(i, ROW_SKIRT_SHAPE,
				Color(skirt.axis.x, skirt.axis.y, skirt.half_along, skirt.half_across))
	_texture.update(_image)
	_globals.set_int(RenderBridge.MOVER_COUNT, maxi(patch_count, skirt_count))
