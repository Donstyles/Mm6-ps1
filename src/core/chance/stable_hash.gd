## Pure hashing the project owns, because `String.hash()` is not promised stable across engine
## versions. Seeds of chance streams are derived here (ADR-0005 Decision 7).
class_name StableHash
extends RefCounted

# FNV-1a 64 constants, as the signed 64-bit values of 0xcbf29ce484222325 and 0x100000001b3.
const _OFFSET_BASIS: int = -3750763034362895579
const _PRIME: int = 0x100000001b3


## FNV-1a 64 of `bytes`, as a signed 64-bit `int`. The multiply wraps modulo 2^64.
static func fnv1a64(bytes: PackedByteArray) -> int:
	var hash_value: int = _OFFSET_BASIS
	for byte: int in bytes:
		hash_value = (hash_value ^ byte) * _PRIME
	return hash_value


## FNV-1a 64 of the 8 bytes of `seed_value` (`encode_s64`), then the UTF-8 bytes of
## `stream_name`. Every bit of a 53-bit seed enters the hash.
static func stream_seed(seed_value: int, stream_name: StringName) -> int:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(8)
	bytes.encode_s64(0, seed_value)
	bytes.append_array(String(stream_name).to_utf8_buffer())
	return fnv1a64(bytes)
