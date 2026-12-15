## A seeded stream of numbers for kit pieces (place pipeline story 041): a 32-bit xorshift started
## from one `PlaceBuilder.seed_for` value, so a piece draws the same numbers for one name and place
## seed whatever else the bake has drawn. It holds no global state and never reads the clock or
## the global generator (ADR-0001 Guidelines: chance comes from `seed_for` only).
##
## Example: `var draws := PlaceKitDraws.new(builder.seed_for(&"court_north/layout"))`.
class_name PlaceKitDraws
extends RefCounted

## What a start of zero is replaced with: xorshift never leaves zero.
const ZERO_START: int = 0x9E3779B9
## The low 32 bits.
const MASK: int = 0xFFFFFFFF
## Numbers thrown away after the start, so close starts part at once.
const WARM_UP: int = 4

var _state: int = ZERO_START


## Starts the stream from `start`, a `seed_for` value.
func _init(start: int) -> void:
	_state = (start ^ (start >> 32)) & MASK
	if _state == 0:
		_state = ZERO_START
	for i: int in WARM_UP:
		next()


## Returns the next number, at least 0 and under 1.
func next() -> float:
	var x: int = _state
	x = (x ^ (x << 13)) & MASK
	x = x ^ (x >> 17)
	x = (x ^ (x << 5)) & MASK
	_state = x
	return float(x) / 4294967296.0


## Returns a number from `lo` to `hi`.
func between(lo: float, hi: float) -> float:
	return lo + (hi - lo) * next()
