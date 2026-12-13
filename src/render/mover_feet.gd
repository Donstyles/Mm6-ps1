## Owns the `mover_feet` image and texture (ADR-0002 Key Interfaces, "The shade patch and the
## skirt"): a 16 by 4 `Image.FORMAT_RGBAF` texture, every texel at zero strength when made. The
## render bridge makes it once in `setup` and adds the texture as the global `sampler2D`
## `mover_feet`; App hands it to Figures at Boot stage 10 (d). Built so far: the image and the
## texture (period-rendering story 005). `write(patches, skirts)` and its rows are story 004's.
## Not thread-safe: main thread only.
##
## Example:
## [codeblock]
## var feet: MoverFeet = render_bridge.mover_feet()
## var texture: ImageTexture = feet.texture()   # the global's value
## [/codeblock]
class_name MoverFeet
extends RefCounted

## Columns: one a mover, 16 movers at most (ADR-0002, fixed in the record, not a knob).
const WIDTH: int = 16
## Rows: the patch in rows 0 and 1, the skirt in rows 2 and 3 (ADR-0002's row layout).
const HEIGHT: int = 4

var _image: Image
var _texture: ImageTexture


## Makes the image, every texel 0, and the one texture made from it.
func _init() -> void:
	_image = Image.create_empty(WIDTH, HEIGHT, false, Image.FORMAT_RGBAF)
	_texture = ImageTexture.create_from_image(_image)


## The one texture the global `mover_feet` holds; the same object for the whole life of this.
func texture() -> ImageTexture:
	return _texture
