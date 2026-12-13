## Hits story 037 (TR-hits-008; GDD rule 13; ADR-0018 Decision 5): `HitsRules.nearest_first`, made
## cheaper for AC-47's busiest frame, still takes exactly rule 13's order: smaller first key, then
## smaller second key, then the earlier position, the first `most`. Every fixture below is checked
## against a full sort of every position by that order, so a faster selection that loses a tie,
## drops a candidate or keeps a stale entry in `out` fails here. The fixtures are made from fixed
## patterns (no random seed), with many equal keys, since ties are where a selection goes wrong.
extends "res://tests/support/test_case.gd"

## The largest candidate count tried: past AC-47's 16 receivers.
const MOST_CANDIDATES: int = 17
## The few key values the patterns take, so most keys tie with another.
const KEY_VALUES: Array[float] = [2.0, 0.5, 1.25, 0.5, 3.0]
## A stale entry `out` holds before the call; it must not survive.
const STALE: int = 99


# The reference: every position sorted by rule 13's order, the first `most` kept.
func _expected(first_keys: PackedFloat32Array, second_keys: PackedFloat32Array, most: int) -> Array[int]:
	var count: int = first_keys.size()
	var has_second: bool = second_keys.size() == count
	var all: Array[int] = []
	for at: int in count:
		all.append(at)
	all.sort_custom(func(a: int, b: int) -> bool:
		if first_keys[a] != first_keys[b]:
			return first_keys[a] < first_keys[b]
		if has_second and second_keys[a] != second_keys[b]:
			return second_keys[a] < second_keys[b]
		return a < b)
	var kept: Array[int] = []
	for at: int in mini(maxi(most, 0), count):
		kept.append(all[at])
	return kept


# Fixed pattern `pattern` over `count` positions: keys drawn from `KEY_VALUES` by position.
func _keys(count: int, pattern: int) -> PackedFloat32Array:
	var keys: PackedFloat32Array = PackedFloat32Array()
	for at: int in count:
		keys.append(KEY_VALUES[(at * pattern + pattern / 2) % KEY_VALUES.size()])
	return keys


func _check(first_keys: PackedFloat32Array, second_keys: PackedFloat32Array, most: int,
		label: String) -> bool:
	var out: Array[int] = [STALE]
	HitsRules.nearest_first(first_keys, second_keys, most, out)
	return assert_eq(out, _expected(first_keys, second_keys, most), label)


func test_every_count_and_most_with_ties_on_the_first_key_matches_the_full_sort() -> void:
	var failed: int = 0
	for count: int in MOST_CANDIDATES + 1:
		for pattern: int in [1, 2, 3]:
			var keys: PackedFloat32Array = _keys(count, pattern)
			for most: int in range(0, count + 3):
				if not _check(keys, PackedFloat32Array(), most,
						"count %d pattern %d most %d" % [count, pattern, most]):
					failed += 1
	assert_eq(failed, 0, "every first-key fixture in rule 13's order")


func test_every_count_and_most_with_ties_on_both_keys_matches_the_full_sort() -> void:
	var failed: int = 0
	for count: int in MOST_CANDIDATES + 1:
		var first: PackedFloat32Array = _keys(count, 2)
		var second: PackedFloat32Array = _keys(count, 3)
		for most: int in range(0, count + 2):
			if not _check(first, second, most, "count %d most %d" % [count, most]):
				failed += 1
	assert_eq(failed, 0, "every two-key fixture in rule 13's order")


func test_all_keys_equal_keep_the_first_positions_in_order() -> void:
	var keys: PackedFloat32Array = PackedFloat32Array()
	keys.resize(16)
	keys.fill(1.5)
	var out: Array[int] = [STALE]
	HitsRules.nearest_first(keys, keys, 8, out)
	assert_eq(out, [0, 1, 2, 3, 4, 5, 6, 7] as Array[int], "AC-47's tie: the first eight by position")


func test_keys_falling_then_rising_take_the_nearest_whatever_their_place() -> void:
	var keys: PackedFloat32Array = PackedFloat32Array([5.0, 4.0, 3.0, 2.0, 1.0, 1.0, 2.0, 3.0])
	var out: Array[int] = [STALE]
	HitsRules.nearest_first(keys, PackedFloat32Array(), 5, out)
	assert_eq(out, [4, 5, 3, 6, 2] as Array[int], "nearest first, the earlier of each tie first")


func test_a_second_key_list_of_another_length_is_not_read() -> void:
	var first: PackedFloat32Array = PackedFloat32Array([1.0, 1.0, 0.5])
	var short_second: PackedFloat32Array = PackedFloat32Array([9.0, 0.0])
	var out: Array[int] = [STALE]
	HitsRules.nearest_first(first, short_second, 3, out)
	assert_eq(out, [2, 0, 1] as Array[int], "ties by position when the second keys do not match")
