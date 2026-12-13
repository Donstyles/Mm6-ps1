## Test double for `TakeLoader` (ADR-0012 Key Interfaces): makes an in-memory 16-bit tone for any
## path, `default_length` seconds long unless `lengths` names the path; a path in `missing` loads
## as null. Each path is made once and kept.
class_name ToneTakeLoader
extends TakeLoader

## Seconds per take path.
var lengths: Dictionary[String, float] = {}
## Seconds of a take `lengths` does not name.
var default_length: float = 1.0
## Paths that load as null.
var missing: PackedStringArray = PackedStringArray()
## Samples per second of the tones.
var mix_rate: int = 8000
## Pitch of the tone, in hertz.
var tone_hz: float = 440.0
## How many loads were asked.
var loads: int = 0

var _made: Dictionary[String, AudioStream] = {}


## Returns the tone for `path`, or null when `path` is in `missing`.
func load_take(path: String) -> AudioStream:
	loads += 1
	if missing.has(path):
		return null
	if not _made.has(path):
		_made[path] = _tone(lengths.get(path, default_length))
	return _made[path]


func _tone(seconds: float) -> AudioStreamWAV:
	var frames: int = roundi(seconds * mix_rate)
	var data: PackedByteArray = PackedByteArray()
	data.resize(frames * 2)
	for i: int in frames:
		data.encode_s16(i * 2, roundi(sin(TAU * tone_hz * i / mix_rate) * 8000.0))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = mix_rate
	wav.stereo = false
	wav.data = data
	return wav
