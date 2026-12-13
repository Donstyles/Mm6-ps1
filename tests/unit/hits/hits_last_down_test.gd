## Hits story 015: the pure parts of a shot's landing. `HitsRules.last_down` (rule 14's last-Down
## shot; ADR-0018 Decision 4) answers the hero who went Down last this frame, and
## `HitsRules.shot_contact_time` takes a landing's time within its step by the contact fraction, so
## it does not depend on the step's size (rule 8). No chance is drawn by either.
extends "res://tests/support/test_case.gd"

## Times: a float guard, not a design value.
const EPS: float = 0.000001


func test_last_down_is_minus_1_when_no_hero_went_down_this_frame() -> void:
	var none: Array[int] = []
	assert_eq(HitsRules.last_down(none), -1)


func test_last_down_is_the_last_slot_in_the_order_seen() -> void:
	var seen: Array[int] = [2, 0, 1]
	assert_eq(HitsRules.last_down(seen), 1, "a later strike's hero went Down last")


func test_last_down_of_one_strike_that_put_several_down_is_the_highest_slot() -> void:
	var seen: Array[int] = [0, 1, 3]
	assert_eq(HitsRules.last_down(seen), 3)


func test_contact_time_is_the_age_plus_the_fraction_of_the_step() -> void:
	assert_almost_eq(HitsRules.shot_contact_time(0.4, 0.1, 0.775), 0.4775, EPS)


func test_contact_time_is_the_same_at_any_step_size() -> void:
	var contact: float = 0.4775
	for step: float in [1.0 / 60.0, 0.05, 0.1]:
		var age: float = floorf(contact / step) * step
		var fraction: float = (contact - age) / step
		assert_almost_eq(HitsRules.shot_contact_time(age, step, fraction), contact, EPS, "step %f" % step)


func test_contact_time_holds_the_fraction_to_the_step() -> void:
	assert_almost_eq(HitsRules.shot_contact_time(1.0, 0.1, 1.5), 1.1, EPS, "never past the step")
	assert_almost_eq(HitsRules.shot_contact_time(1.0, 0.1, -0.5), 1.0, EPS, "never before it")
