# PROTOTYPE - NOT FOR PRODUCTION
# Test tones made in code, and small measuring helpers.
class_name Tones
extends RefCounted


## A looping mono 16-bit sine tone at `hz`, `rate` samples a second, peak `amp` (0..1).
## One second long so a whole number of cycles loops cleanly for integer hz.
static func sine(hz: float = 440.0, rate: int = 44100, amp: float = 0.5, seconds: float = 1.0, loop: bool = true) -> AudioStreamWAV:
	var n := int(rate * seconds)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var v := int(round(sin(TAU * hz * i / rate) * amp * 32767.0))
		data.encode_s16(i * 2, v)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = n
	return w


## Peak and RMS of each channel of a block of stereo frames.
static func stats(buf: PackedVector2Array) -> Dictionary:
	var pl := 0.0
	var pr := 0.0
	var sl := 0.0
	var sr := 0.0
	for f in buf:
		pl = maxf(pl, absf(f.x))
		pr = maxf(pr, absf(f.y))
		sl += f.x * f.x
		sr += f.y * f.y
	var n := maxi(buf.size(), 1)
	return {"n": buf.size(), "peak_l": pl, "peak_r": pr, "rms_l": sqrt(sl / n), "rms_r": sqrt(sr / n)}


static func db(x: float) -> float:
	return -INF if x <= 0.0 else 20.0 * log(x) / log(10.0)


static func fmt(x: float, d: int = 4) -> String:
	return String.num(x, d)
