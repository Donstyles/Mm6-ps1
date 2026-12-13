# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
const FNV_OFFSET: int = -3750763034362895579   # 0xcbf29ce484222325 as signed 64-bit
const FNV_PRIME: int = 1099511628211           # 0x100000001b3
static func fnv1a64(bytes: PackedByteArray) -> int:
	var h: int = FNV_OFFSET
	for b in bytes:
		h = h ^ b
		h = h * FNV_PRIME          # wraps mod 2^64?
	return h
static func stream_seed(master_seed: int, stream_name: StringName) -> int:
	var bytes := PackedByteArray(); bytes.resize(8)
	bytes.encode_s64(0, master_seed)                # 8 bytes, little-endian: every bit of a 53-bit seed
	bytes.append_array(String(stream_name).to_utf8_buffer())
	return fnv1a64(bytes)
func _initialize() -> void:
	print("P6a FNV-1a 64 test vectors (published): '' -> cbf29ce484222325, 'a' -> af63dc4c8601ec8c, 'foobar' -> 85944171f73967e8")
	for s in ["", "a", "foobar"]:
		print("  '%s' -> %016x" % [s, fnv1a64(s.to_utf8_buffer())])
	print("P6b defaults: new RNG seed=", RandomNumberGenerator.new().seed, " / another=", RandomNumberGenerator.new().seed)
	var big: int = (1 << 53) - 1
	var r := RandomNumberGenerator.new()
	for sd in [0, 1, big, stream_seed(big, &"hits"), -1, -9223372036854775807 - 1]:
		r.seed = sd
		print("  seed set %d -> get %d equal=%s state=%d" % [sd, r.seed, r.seed == sd, r.state])
	print("P6c 53-bit seeds that differ in the top bit or bottom bit give different stream seeds:")
	print("  ", stream_seed(big, &"hits") != stream_seed(big - 1, &"hits"), " ", stream_seed(big, &"hits") != stream_seed(big ^ (1 << 52), &"hits"), " names differ: ", stream_seed(7, &"hits") != stream_seed(7, &"hits2"))
	print("P6d state save and restore:")
	var a := RandomNumberGenerator.new(); a.seed = stream_seed(42, &"hits")
	for i in 5: a.randf()
	var saved: int = a.state
	var next5: Array[float] = []
	for i in 5: next5.append(a.randf())
	a.state = saved
	var again: Array[float] = []
	for i in 5: again.append(a.randf())
	print("  equal after restore: ", next5 == again)
	var c := RandomNumberGenerator.new(); c.seed = 123; c.state = saved
	var copy: Array[float] = []
	for i in 5: copy.append(c.randf())
	print("  another RNG given only the state continues the same: ", copy == next5)
	print("P6e two streams do not disturb each other:")
	var h1 := RandomNumberGenerator.new(); h1.seed = stream_seed(42, &"hits")
	var solo: Array[int] = []
	for i in 10: solo.append(h1.randi_range(1, 100))
	var h2 := RandomNumberGenerator.new(); h2.seed = stream_seed(42, &"hits")
	var other := RandomNumberGenerator.new(); other.seed = stream_seed(42, &"sound.takes")
	var mixed: Array[int] = []
	for i in 10:
		other.randf(); other.randf()
		mixed.append(h2.randi_range(1, 100))
	print("  same sequence with another stream drawn between: ", solo == mixed, " ", solo)
	print("P6f reseed in place: reset seed then the state equals a fresh RNG's:")
	var keep := RandomNumberGenerator.new(); keep.seed = 5
	for i in 7: keep.randf()
	var id_before := keep.get_instance_id()
	keep.seed = stream_seed(9, &"hits")
	var fresh := RandomNumberGenerator.new(); fresh.seed = stream_seed(9, &"hits")
	print("  state equal=", keep.state == fresh.state, " next equal=", keep.randf() == fresh.randf(), " same object=", keep.get_instance_id() == id_before)
	print("P6g randi_range inclusive ends seen over 2000 draws 1..3: ", _ends())
	quit()
func _ends() -> Array:
	var r := RandomNumberGenerator.new(); r.seed = 1
	var seen := {}
	for i in 2000: seen[r.randi_range(1, 3)] = true
	var k := seen.keys(); k.sort(); return k
