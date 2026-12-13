## Hands each module its named chance stream. Built at Boot stage 1 (ADR-0005 Decision 7).
##
## A play stream is unseeded until `reseed` and restarts from the master seed on a new game, a
## load or "Try again". A presentation stream is seeded at once and `reseed` never moves it, so a
## sound or an idle animation cannot shift what a hit rolls. Streams are cached by name and
## refilled in place, so a holder keeps its stream across every reseed.
class_name ChanceStreams
extends RefCounted

## The largest master seed: 2^53 - 1, the most a JSON number carries exactly.
const MASTER_SEED_MAX: int = 9007199254740991

var _logger: Log
var _play: Dictionary[StringName, SeededChance] = {}
var _presentation: Dictionary[StringName, SeededChance] = {}
var _master_seed: int = 0
var _has_master_seed: bool = false


## Builds a store of streams that reports misuse to `logger`.
func _init(logger: Log) -> void:
	_logger = logger


## Returns the play stream called `stream_name`, made on first ask: unseeded before the first
## `reseed`, and seeded from the last master seed after it, so a stream made late draws as if it
## had existed at the reseed. Asking for a name
## already made as a presentation stream logs a fault and returns that stream.
func play_stream(stream_name: StringName) -> ChanceSource:
	if _presentation.has(stream_name):
		_logger.fault(&"chance", "stream '%s' is a presentation stream, asked for as play" % stream_name)
		return _presentation[stream_name]
	if not _play.has(stream_name):
		var stream: SeededChance = SeededChance.new(_logger)
		if _has_master_seed:
			stream.refill(StableHash.stream_seed(_master_seed, stream_name))
		_play[stream_name] = stream
	return _play[stream_name]


## Returns the presentation stream called `stream_name`, seeded at once from
## `StableHash.stream_seed(seed_value, stream_name)` on first ask and never reseeded. Asking for a
## name already made as a play stream logs a fault and returns that stream.
func presentation_stream(stream_name: StringName, seed_value: int) -> ChanceSource:
	if _play.has(stream_name):
		_logger.fault(&"chance", "stream '%s' is a play stream, asked for as presentation" % stream_name)
		return _play[stream_name]
	if not _presentation.has(stream_name):
		var stream: SeededChance = SeededChance.new(_logger)
		stream.refill(StableHash.stream_seed(seed_value, stream_name))
		_presentation[stream_name] = stream
	return _presentation[stream_name]


## Refills every play stream in place from `master_seed`. A seed outside 0..MASTER_SEED_MAX logs
## one fault and changes nothing. Presentation streams are not touched.
func reseed(master_seed: int) -> void:
	if master_seed < 0 or master_seed > MASTER_SEED_MAX:
		_logger.fault(&"chance", "master seed %d is outside 0..%d" % [master_seed, MASTER_SEED_MAX])
		return
	_master_seed = master_seed
	_has_master_seed = true
	for stream_name: StringName in _play:
		_play[stream_name].refill(StableHash.stream_seed(master_seed, stream_name))


## Returns a new master seed from a generator that called `randomize()`, the only call of it in
## the game. Not unit-tested: tests pass a fixed master seed.
func fresh_master_seed() -> int:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	return master_seed_from(rng.randi(), rng.randi())


## Builds a master seed from 21 high bits and 32 low bits, always in 0..MASTER_SEED_MAX.
static func master_seed_from(high: int, low: int) -> int:
	return ((high & 0x1FFFFF) << 32) | (low & 0xFFFFFFFF)
