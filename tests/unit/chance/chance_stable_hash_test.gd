## Story 002: StableHash gives the published FNV-1a 64 values (ADR-0005 Validation 1).
extends "res://tests/support/test_case.gd"

const SEED_MAX: int = 9007199254740991
# The published FNV-1a 64 values 0xcbf29ce484222325, 0xaf63dc4c8601ec8c and 0x85944171f73967e8
# read as 64-bit two's complement. A hex literal above 2^63 does not parse as a signed int.
const OFFSET_BASIS_SIGNED: int = -3750763034362895579
const A_SIGNED: int = -5808556873153909620
const FOOBAR_SIGNED: int = -8821353812377114648


func test_empty_input_gives_the_offset_basis() -> void:
	assert_eq(StableHash.fnv1a64("".to_utf8_buffer()), OFFSET_BASIS_SIGNED)


func test_a_gives_the_published_value() -> void:
	assert_eq(StableHash.fnv1a64("a".to_utf8_buffer()), A_SIGNED)


func test_foobar_gives_the_published_value() -> void:
	assert_eq(StableHash.fnv1a64("foobar".to_utf8_buffer()), FOOBAR_SIGNED)


func test_stream_seed_differs_for_seeds_one_apart() -> void:
	var a: int = StableHash.stream_seed(SEED_MAX, &"hits")
	var b: int = StableHash.stream_seed(SEED_MAX - 1, &"hits")

	assert_ne(a, b)


func test_stream_seed_differs_for_names_hits_and_hits2() -> void:
	assert_ne(StableHash.stream_seed(7, &"hits"), StableHash.stream_seed(7, &"hits2"))


func test_stream_seed_is_the_hash_of_seed_bytes_then_name_bytes() -> void:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(8)
	bytes.encode_s64(0, 42)
	bytes.append_array("fx".to_utf8_buffer())

	assert_eq(StableHash.stream_seed(42, &"fx"), StableHash.fnv1a64(bytes))
