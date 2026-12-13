## Interface kit story 016 (TR-ui-015; Interface foundation formula 9 and rule 42, AC-27 and
## AC-58; ADR-0011 Decision 6 step 4): a screen's arrival settles by formula 9, and no piece kind
## in the kit is defined to flash more than `flash_max` times a second. Formula 9's figures are the
## GDD's own worked example: here the exact number is the point.
extends "res://tests/support/test_case.gd"

const SETTLE_DIST: float = 6.0
const ARRIVE_TIME: float = 0.12
## The GDD prints its figures to two places.
const PRINTED: float = 0.005
## Rule 42's flash count is checked against the shipped `flash_max`, three.
const FLASH_MAX: float = 3.0
## The working mark turns once every `working_step`, 0.125 s: 8 times a second (GDD Game Feel).
const MARK_TURNS: float = 8.0

var _harness: DataHarness = null
var _knobs: KitKnobs = null


func before_each() -> void:
	super.before_each()
	_harness = KitLookRows.load_files(KitLookRows.files())
	_knobs = _harness.catalog.knobs(&"ui_knobs") as KitKnobs


func test_settle_follows_the_worked_example() -> void:
	assert_almost_eq(UiFormulas.settle(0.0, SETTLE_DIST, ARRIVE_TIME, true), 6.0, PRINTED, "0 s")
	assert_almost_eq(UiFormulas.settle(0.04, SETTLE_DIST, ARRIVE_TIME, true), 2.67, PRINTED, "0.04 s")
	assert_almost_eq(UiFormulas.settle(0.08, SETTLE_DIST, ARRIVE_TIME, true), 0.67, PRINTED, "0.08 s")
	assert_eq(UiFormulas.settle(0.12, SETTLE_DIST, ARRIVE_TIME, true), 0.0, "0.12 s")
	assert_eq(UiFormulas.settle(0.5, SETTLE_DIST, ARRIVE_TIME, true), 0.0, "0.5 s")


func test_settle_at_ten_frames_a_second_draws_only_what_the_time_says() -> void:
	var drawn: Array[float] = []
	for t: float in [0.0, 0.1]:
		drawn.append(UiFormulas.settle(t, SETTLE_DIST, ARRIVE_TIME, true))
	assert_almost_eq(drawn[0], 6.0, PRINTED, "the first frame")
	assert_almost_eq(drawn[1], 0.17, PRINTED, "the second frame, 6 x (1/6)^2")


func test_settle_with_motion_off_is_zero_from_the_first_frame() -> void:
	assert_eq(UiFormulas.settle(0.0, SETTLE_DIST, ARRIVE_TIME, false), 0.0)


func test_settle_with_arrive_time_zero_is_zero_from_the_first_frame() -> void:
	assert_eq(UiFormulas.settle(0.0, SETTLE_DIST, 0.0, true), 0.0)


func test_settle_never_passes_its_place_and_never_rises() -> void:
	var last: float = INF
	for step: int in 31:
		var s: float = UiFormulas.settle(0.005 * step, SETTLE_DIST, ARRIVE_TIME, true)
		assert_true(s >= 0.0, "no overshoot at step %d" % step)
		assert_true(s <= last, "it only comes down at step %d" % step)
		last = s


func test_flash_count_a_blink_counts_once_a_cycle_and_a_turn_not_at_all() -> void:
	assert_eq(UiFormulas.flashes_a_second(KitMotion.Motion.BLINKS, 0.25), 4.0, "show-and-hide 4 times")
	assert_eq(UiFormulas.flashes_a_second(KitMotion.Motion.TURNS, 0.125), 0.0, "a turn keeps its brightness")
	assert_eq(UiFormulas.flashes_a_second(KitMotion.Motion.STILL, 0.0), 0.0)
	assert_eq(UiFormulas.flashes_a_second(KitMotion.Motion.BLINKS, 0.0), INF, "a cycle of 0 is too fast")


func test_flash_check_refuses_more_than_flash_max_and_passes_three() -> void:
	var fast: Array[KitMotion] = [KitMotion.make(&"text_field", KitMotion.Motion.BLINKS, 0.25, 2)]
	assert_eq(KitMotion.over_limit(fast, FLASH_MAX), [&"text_field"] as Array[StringName], "4 a second")
	var three: Array[KitMotion] = [KitMotion.make(&"text_field", KitMotion.Motion.BLINKS, 1.0 / 3.0, 2)]
	assert_eq(KitMotion.over_limit(three, FLASH_MAX), [] as Array[StringName], "3 a second is the limit")


func test_flash_check_every_piece_kind_is_declared_once() -> void:
	var declared: Array[KitMotion] = KitMotion.declared(_knobs)
	var kinds: Array[StringName] = []
	for motion: KitMotion in declared:
		assert_false(kinds.has(motion.kind), "%s declared once" % motion.kind)
		kinds.append(motion.kind)
	for kind: StringName in KitLookSchema.KINDS:
		assert_true(kinds.has(kind), "%s has a motion declaration" % kind)
	assert_eq(kinds.size(), KitLookSchema.KINDS.size(), "no declaration for a kind the kit lacks")


func test_flash_check_no_kind_and_no_look_row_flashes_more_than_flash_max() -> void:
	assert_eq(_knobs.flash_max, FLASH_MAX, "the shipped flash_max")
	var declared: Array[KitMotion] = KitMotion.declared(_knobs)
	assert_eq(KitMotion.over_limit(declared, _knobs.flash_max), [] as Array[StringName])
	var rows: Array[KitLookEntry] = []
	rows.assign(_harness.catalog.records(&"ui_look"))
	assert_true(rows.size() > 0, "the shipped look rows load")
	for row: KitLookEntry in rows:
		var motion: KitMotion = KitMotion.of_kind(declared, row.kind)
		assert_not_null(motion, "look row %s/%s has its kind's declaration" % [row.kind, row.state])
		if motion != null:
			assert_true(UiFormulas.flashes_a_second(motion.motion, motion.cycle_s) <= _knobs.flash_max,
					"look row %s/%s" % [row.kind, row.state])


func test_flash_check_the_working_mark_turns_8_times_a_second_and_passes() -> void:
	var mark: KitMotion = KitMotion.of_kind(KitMotion.declared(_knobs), &"working_mark")
	assert_not_null(mark)
	if mark == null:
		return
	assert_eq(mark.motion, KitMotion.Motion.TURNS, "it turns and keeps its brightness")
	assert_eq(mark.positions, 8, "8 positions (GDD Visual/Audio, Marks)")
	assert_almost_eq(1.0 / mark.cycle_s, MARK_TURNS, 0.0001, "a tick every working_step")
	assert_eq(UiFormulas.flashes_a_second(mark.motion, mark.cycle_s), 0.0, "not a flash")
