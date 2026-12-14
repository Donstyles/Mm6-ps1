## Creature behaviour story 102: `ThinkRing`, ADR-0010 Decision 13's ring of Active creatures in
## waking order, with a cursor and a carried fraction `due`; a creature woken joins just behind
## the cursor, one that leaves goes with the cursor kept (ADR-0010 amendment six). GDD rule 3.
extends "res://tests/support/test_case.gd"

## GDD rule 3's `think_interval`, and Game flow's largest and a 60 fps world step.
const THINK_INTERVAL: float = 0.2
const MAX_STEP: float = 0.1
const STEP: float = 1.0 / 60.0
## Frames of the spread test: 2 s at 60 fps.
const FRAMES: int = 120
const MEMBERS: int = 24


func _ring(entries: Array[int]) -> ThinkRing:
	var ring: ThinkRing = ThinkRing.new()
	for entry: int in entries:
		ring.join(entry)
	return ring


func _round(ring: ThinkRing) -> Array[int]:
	var out: PackedInt32Array = PackedInt32Array()
	var count: int = ring.take_due(THINK_INTERVAL, THINK_INTERVAL, out)
	var taken: Array[int] = []
	for index: int in count:
		taken.append(out[index])
	return taken


func test_creatures_think_in_waking_order() -> void:
	var ring: ThinkRing = _ring([5, 3, 9] as Array[int])

	assert_eq(_round(ring), [5, 3, 9] as Array[int], "the order they woke in")


func test_a_creature_woken_joins_just_behind_the_cursor() -> void:
	var ring: ThinkRing = _ring([5, 3, 9] as Array[int])
	var out: PackedInt32Array = PackedInt32Array()
	ring.take_due(THINK_INTERVAL / 3.0, THINK_INTERVAL, out)

	ring.join(7)

	assert_eq(_round(ring), [3, 9, 5, 7] as Array[int], "5 thought; 7 thinks last, after 5's next")


func test_one_that_leaves_goes_with_the_cursor_kept() -> void:
	var ring: ThinkRing = _ring([5, 3, 9, 4] as Array[int])
	var out: PackedInt32Array = PackedInt32Array()
	ring.take_due(THINK_INTERVAL / 2.0, THINK_INTERVAL, out)

	ring.leave(5)
	ring.leave(4)

	assert_false(ring.has(5), "5 left")
	assert_eq(ring.size(), 2, "two remain")
	assert_eq(_round(ring), [9, 3] as Array[int], "the cursor stays on 9")


func test_thinks_a_frame_follow_the_carried_fraction_within_the_bound() -> void:
	var entries: Array[int] = []
	for entry: int in MEMBERS:
		entries.append(entry)
	var ring: ThinkRing = _ring(entries)
	var out: PackedInt32Array = PackedInt32Array()
	var bound: int = ceili(MEMBERS * STEP / THINK_INTERVAL) + 1
	var total: int = 0
	var most: int = 0

	for frame: int in FRAMES:
		var count: int = ring.take_due(STEP, THINK_INTERVAL, out)
		total += count
		most = maxi(most, count)

	assert_eq(total, roundi(MEMBERS * FRAMES * STEP / THINK_INTERVAL), "24 x 10 intervals: 240")
	assert_le(most, bound, "no frame past ceil(awake x step / think_interval) + 1")


func test_an_empty_ring_thinks_nothing_and_carries_nothing() -> void:
	var ring: ThinkRing = ThinkRing.new()
	var out: PackedInt32Array = PackedInt32Array()

	var count: int = ring.take_due(MAX_STEP, THINK_INTERVAL, out)
	ring.join(1)

	assert_eq(count, 0, "nobody to think")
	assert_eq(_round(ring), [1] as Array[int], "the newcomer is owed one round, not more")
