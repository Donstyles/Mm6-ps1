## Fixture for `tests/support/selfcheck.sh`, not a suite: two objects that hold each other are
## never freed, the engine prints "ObjectDB instances were leaked at exit", and the test still
## passes. `tests/run.sh` must exit 3 (ADR-0005, Decision 11).
extends "res://tests/support/test_case.gd"


class Holder extends RefCounted:
	var other: Holder = null


func test_two_objects_holding_each_other_leak_and_are_caught() -> void:
	var first := Holder.new()
	var second := Holder.new()
	first.other = second
	second.other = first
	assert_not_null(first.other, "the pair is made")
