# PROTOTYPE - NOT FOR PRODUCTION
# Measuring rig: a capture on a chosen bus, frame stepping, and analysis of the captured frames.

extends Node
const T = preload("res://lib_tones.gd")

var cap: AudioEffectCapture
var cap_bus := 0
var rec := PackedVector2Array()
## Index into `rec` where each stepped frame's audio began.
var marks: Array[int] = []


func capture_on(bus_idx: int) -> void:
	cap = AudioEffectCapture.new()
	cap.buffer_length = 4.0
	cap_bus = bus_idx
	AudioServer.add_bus_effect(bus_idx, cap)


func grab() -> void:
	var n := cap.get_frames_available()
	if n > 0:
		rec.append_array(cap.get_buffer(n))


func reset() -> void:
	grab()
	rec = PackedVector2Array()
	marks.clear()


## Waits n frames, collecting audio.
func step(n: int = 1) -> void:
	for i in n:
		await get_tree().process_frame
		marks.append(rec.size())
		grab()


## Throws away what is captured, waits `settle` frames, then measures `n` frames.
func measure(n: int = 6, settle: int = 3) -> Dictionary:
	await step(settle)
	reset()
	await step(n)
	return T.stats(rec)


static func movie() -> bool:
	return OS.has_feature("movie") or Engine.get_write_movie_path() != ""


## First index where |x - from| > tol, and the first index after which every sample is within tol of `to`.
static func transition(vals: PackedFloat32Array, from: float, to: float, tol: float = 0.002) -> Dictionary:
	var first := -1
	for i in vals.size():
		if absf(vals[i] - from) > tol:
			first = i
			break
	var settled := -1
	for i in range(vals.size() - 1, -1, -1):
		if absf(vals[i] - to) > tol:
			settled = i + 1
			break
	var maxd := 0.0
	for i in range(1, vals.size()):
		maxd = maxf(maxd, absf(vals[i] - vals[i - 1]))
	return {"first_change": first, "settled_at": settled, "ramp_samples": settled - first if first >= 0 else 0, "max_step": maxd}


static func chan(buf: PackedVector2Array, right: bool) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(buf.size())
	for i in buf.size():
		out[i] = buf[i].y if right else buf[i].x
	return out


static func dc(value: float = 0.5, rate: int = 44100) -> AudioStreamWAV:
	var n := rate
	var data := PackedByteArray()
	data.resize(n * 2)
	var v := int(round(value * 32767.0))
	for i in n:
		data.encode_s16(i * 2, v)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = n
	return w


static func make_bus(name: String, send: StringName = &"Master") -> int:
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, name)
	AudioServer.set_bus_send(i, send)
	return i
