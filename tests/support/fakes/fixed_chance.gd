## Test double for `ChanceSource`: returns the values a test sets, in order, and repeats the last
## one when they run out. With nothing set, `next_float` gives 0.0 and `next_int` gives `lo`.
class_name FixedChance
extends ChanceSource

## Values `next_float` returns in turn.
var floats: Array[float] = []
## Values `next_int` returns in turn.
var ints: Array[int] = []
## How many times `next_float` has been called, set values or not.
var floats_drawn: int = 0
## How many times `next_int` has been called, set values or not.
var ints_drawn: int = 0

var _float_at: int = 0
var _int_at: int = 0


## Returns the next set float, or the last one again.
func next_float() -> float:
	floats_drawn += 1
	if floats.is_empty():
		return 0.0
	var value: float = floats[mini(_float_at, floats.size() - 1)]
	_float_at += 1
	return value


## Returns the next set int, or the last one again; `lo` when none is set.
func next_int(lo: int, _hi: int) -> int:
	ints_drawn += 1
	if ints.is_empty():
		return lo
	var value: int = ints[mini(_int_at, ints.size() - 1)]
	_int_at += 1
	return value
