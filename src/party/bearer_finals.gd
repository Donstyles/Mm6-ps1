## One bearer's final values as last worked out, in steps, one per stat of its kind in catalogue
## order, each with a mark: stale, fresh, or told (stale, and its value kept as the value before a
## change, to be compared and announced; story 023). Held by `ModifierBook`, made with the bearer
## and dropped with it; only `HeroesAndParty` reads and marks it (GDD rule 16: a final is worked
## out again when what it reads changes, so a reader never sees a stale number; TR-party-011).
##
## Every method writes its own packed arrays in place, so marking and keeping make nothing; only
## `fit` grows them, when the catalogue has grown since (start-up only).
##
## Example:
## [codeblock]
## var finals: BearerFinals = BearerFinals.new()
## finals.fit(9)
## finals.is_fresh(3)        # false: never worked out
## finals.keep(3, 1200)
## finals.value(3)           # 1200
## [/codeblock]
class_name BearerFinals
extends RefCounted

## Not worked out since what it reads last changed.
const STALE: int = 0
## Worked out and still right.
const FRESH: int = 1
## Stale, its value the one before a change that is being settled (story 023).
const TOLD: int = 2

var _values: PackedInt64Array
var _marks: PackedByteArray


## Grows the row to `count` stats, the new ones stale. Never shrinks.
func fit(count: int) -> void:
	var had: int = _marks.size()
	if count <= had:
		return
	_values.resize(count)
	_marks.resize(count)
	for at: int in range(had, count):
		_values[at] = 0
		_marks[at] = STALE


## How many stats the row holds.
func size() -> int:
	return _marks.size()


## True when the stat at `at` is worked out and still right.
func is_fresh(at: int) -> bool:
	return _marks[at] == FRESH


## The mark of the stat at `at`: `STALE`, `FRESH` or `TOLD`.
func mark_of(at: int) -> int:
	return _marks[at]


## The value last kept for the stat at `at`, in steps (0 when never kept).
func value(at: int) -> int:
	return _values[at]


## Keeps `steps` as the stat's final and marks it fresh.
func keep(at: int, steps: int) -> void:
	_values[at] = steps
	_marks[at] = FRESH


## Marks the stat at `at` with `mark` (`STALE` or `TOLD`); its value is kept.
func set_mark(at: int, mark: int) -> void:
	_marks[at] = mark


## The index of the first stat at `from` or after marked `TOLD`, or -1 (one native search of the
## marks, so a caller walks the told stats without reading every mark).
func next_told(from: int) -> int:
	return _marks.find(TOLD, from)


## Marks every stat stale.
func stale_all() -> void:
	_marks.fill(STALE)
