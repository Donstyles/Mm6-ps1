## Test double for `WindowSize`: the size the test sets (ADR-0011 Key Interfaces).
class_name FixedWindowSize
extends WindowSize

var _px: Vector2i


## A window of `px` pixels.
func _init(px: Vector2i) -> void:
	_px = px


## Sets the size the next `pixels()` reads, as a resize would.
func set_pixels(px: Vector2i) -> void:
	_px = px


func pixels() -> Vector2i:
	return _px
