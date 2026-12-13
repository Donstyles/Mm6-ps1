## The real `ChanceSource`: one `RandomNumberGenerator` per stream (ADR-0005 Decision 7).
## Draws fault, log once per draw and return the low end until it has been seeded.
class_name SeededChance
extends ChanceSource

const _FLOAT_DIVISOR: float = 4294967296.0

var _logger: Log
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _seeded: bool = false


## Builds an unseeded source that reports misuse to `logger`.
func _init(logger: Log) -> void:
	_logger = logger


## ChanceStreams only: sets the seed in place, restarting the sequence on this same object.
func refill(stream_seed: int) -> void:
	_rng.seed = stream_seed
	_seeded = true


## Returns true once `refill` has been called.
func is_seeded() -> bool:
	return _seeded


## Returns a float in [0, 1): `float(randi()) / 2^32`, never `randf()`. Unseeded: one fault, 0.0.
func next_float() -> float:
	if not _seeded:
		_logger.fault(&"chance", "next_float drawn before the stream was seeded")
		return 0.0
	return float(_rng.randi()) / _FLOAT_DIVISOR


## Returns an int from `lo` to `hi`, both included. Unseeded: one fault, `lo`.
## `lo == hi` still takes one draw and returns `lo`: `randi_range(a, a)` leaves the generator
## where it was on 4.7.2, and the stream's place must not hang on how many choices there were.
func next_int(lo: int, hi: int) -> int:
	if not _seeded:
		_logger.fault(&"chance", "next_int drawn before the stream was seeded")
		return lo
	if lo == hi:
		_rng.randi()
		return lo
	return _rng.randi_range(lo, hi)
