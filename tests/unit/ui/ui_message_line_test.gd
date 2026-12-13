## Interface kit story 025 (TR-ui-009; Interface foundation formula 6, rule 25, AC-36, AC-37;
## ADR-0011 Decision 6): `UiFormulas.message_time` with the starting values, and `MessageLine`
## timed by `present(now)` from interface seconds: at most `message_lines_max` show, later ones
## wait in the order asked, and a message posted while it shows shows once and restarts its time.
extends "res://tests/support/test_case.gd"

const EPS: float = 0.0001
## The shipped knobs (GDD Tuning Knobs, starting values).
const BASE: float = 1.5
const PER_CHAR: float = 0.06
const MIN_S: float = 2.0
const MAX_S: float = 8.0
const LINES_MAX: int = 3
## Formula 6's worked examples.
const DOOR_S: float = 3.84
const DONE_S: float = 2.0
const LONG_S: float = 8.0
## An interface time to start from that is not 0, so times are measured from the showing.
const START: float = 10.0
## Just short of a message's time.
const SHORT_OF: float = 0.01

var _harness: DataHarness = null
var _knobs: KitKnobs = null
var _sink: RecordingLogSink = null
var _text: Text = null
var _line: MessageLine = null


func before_each() -> void:
	super.before_each()
	_harness = KitLookRows.load_files(KitLookRows.files())
	_knobs = _harness.catalog.knobs(&"ui_knobs") as KitKnobs
	_sink = RecordingLogSink.new()
	_text = MessageTexts.text(Log.new(_sink))
	_line = MessageLine.new(_knobs, _text)


func _keys() -> Array[StringName]:
	var out: Array[StringName] = []
	_line.showing(out)
	return out


func test_formula_6_the_starting_values_give_3_84_2_0_and_8_0() -> void:
	assert_almost_eq(_knobs.message_base, BASE, EPS, "message_base")
	assert_almost_eq(_knobs.message_per_char, PER_CHAR, EPS, "message_per_char")
	assert_almost_eq(_knobs.message_min, MIN_S, EPS, "message_min")
	assert_almost_eq(_knobs.message_max, MAX_S, EPS, "message_max")
	var k: KitKnobs = _knobs
	assert_almost_eq(UiFormulas.message_time(39, k.message_base, k.message_per_char, k.message_min, k.message_max), DOOR_S, EPS, "39 characters")
	assert_almost_eq(UiFormulas.message_time(5, k.message_base, k.message_per_char, k.message_min, k.message_max), DONE_S, EPS, "5 characters, raised to message_min")
	assert_almost_eq(UiFormulas.message_time(120, k.message_base, k.message_per_char, k.message_min, k.message_max), LONG_S, EPS, "120 characters, cut to message_max")


func test_formula_6_a_message_of_39_characters_shows_for_3_84_s() -> void:
	assert_eq(_text.line(MessageTexts.DOOR).length(), 39, "the words as shown")
	_line.post(MessageTexts.DOOR)
	assert_eq(_keys(), [] as Array[StringName], "not shown before the kit's present")
	_line.present(START)
	assert_eq(_keys(), [MessageTexts.DOOR] as Array[StringName], "shown")
	_line.present(START + DOOR_S - SHORT_OF)
	assert_eq(_keys(), [MessageTexts.DOOR] as Array[StringName], "still shown just before 3.84 s")
	_line.present(START + DOOR_S)
	assert_eq(_keys(), [] as Array[StringName], "gone at 3.84 s")
	assert_eq(_sink.fault_count(), 0)


func test_formula_6_messages_of_5_and_120_characters_show_for_2_0_and_8_0_s() -> void:
	assert_eq(_text.line(MessageTexts.DONE).length(), 5)
	assert_eq(_text.line(MessageTexts.LONG).length(), MessageTexts.LONG_CHARS)
	_line.post(MessageTexts.DONE)
	_line.post(MessageTexts.LONG)
	_line.present(START)
	_line.present(START + DONE_S - SHORT_OF)
	assert_eq(_keys(), [MessageTexts.DONE, MessageTexts.LONG] as Array[StringName], "both shown")
	_line.present(START + DONE_S)
	assert_eq(_keys(), [MessageTexts.LONG] as Array[StringName], "5 characters gone at 2.0 s")
	_line.present(START + LONG_S - SHORT_OF)
	assert_eq(_keys(), [MessageTexts.LONG] as Array[StringName])
	_line.present(START + LONG_S)
	assert_eq(_keys(), [] as Array[StringName], "120 characters gone at 8.0 s")


func test_rule_25_four_posted_in_one_frame_three_show_and_the_fourth_when_the_first_has_gone() -> void:
	assert_eq(_knobs.message_lines_max, LINES_MAX, "the shipped message_lines_max")
	for key: StringName in [MessageTexts.DONE, MessageTexts.DOOR, MessageTexts.LONG, MessageTexts.LOCK]:
		_line.post(key)
	_line.present(START)
	assert_eq(_keys(), [MessageTexts.DONE, MessageTexts.DOOR, MessageTexts.LONG] as Array[StringName], "three show, in the order asked")
	assert_eq(_line.waiting_count(), 1, "the fourth waits")
	_line.present(START + DONE_S - SHORT_OF)
	assert_eq(_line.waiting_count(), 1, "still waiting while three show")
	_line.present(START + DONE_S)
	assert_eq(_keys(), [MessageTexts.DOOR, MessageTexts.LONG, MessageTexts.LOCK] as Array[StringName], "the fourth shows when the first has gone")
	assert_eq(_line.waiting_count(), 0)
	_line.present(START + DONE_S + DOOR_S - SHORT_OF)
	assert_true(_keys().has(MessageTexts.LOCK), "the fourth's time runs from its showing")
	_line.present(START + DONE_S + DOOR_S)
	assert_false(_keys().has(MessageTexts.LOCK), "gone 3.84 s after it showed")


func test_rule_25_a_message_now_showing_posted_again_shows_once_and_its_time_starts_again() -> void:
	_line.post(MessageTexts.DOOR)
	_line.present(START)
	var again: float = START + 3.0
	_line.present(again)
	_line.post(MessageTexts.DOOR)
	_line.present(again)
	assert_eq(_keys(), [MessageTexts.DOOR] as Array[StringName], "one line")
	assert_eq(_line.waiting_count(), 0, "nothing waits")
	_line.present(START + DOOR_S)
	assert_eq(_keys(), [MessageTexts.DOOR] as Array[StringName], "not gone at its first time")
	_line.present(again + DOOR_S - SHORT_OF)
	assert_eq(_keys(), [MessageTexts.DOOR] as Array[StringName])
	_line.present(again + DOOR_S)
	assert_eq(_keys(), [] as Array[StringName], "gone 3.84 s after its time started again")


func test_rule_25_the_same_key_with_other_values_is_another_message() -> void:
	_line.post(MessageTexts.DOOR, {"n": 1})
	_line.post(MessageTexts.DOOR, {"n": 2})
	_line.present(START)
	_line.post(MessageTexts.DOOR, {"n": 1})
	_line.present(START)
	assert_eq(_keys(), [MessageTexts.DOOR, MessageTexts.DOOR] as Array[StringName], "two messages, the repeat shown once")


func test_rule_25_the_words_showing_are_the_players_language() -> void:
	_line.post(MessageTexts.DOOR)
	_line.present(START)
	var words: Array[String] = []
	_line.showing_words(words)
	assert_eq(words, [MessageTexts.DOOR_WORDS] as Array[String])


# Story 026: the three showing and the fourth waiting, as AC-64 and AC-70 give them.
func _post_four() -> void:
	_line.post(MessageTexts.DOOR)
	_line.post(MessageTexts.DONE)
	_line.post(MessageTexts.LOCK)
	_line.post(MessageTexts.LONG)
	_line.present(START)


func test_rule_25_a_duplicate_posted_while_it_waits_folds_into_the_waiting_one() -> void:
	_line.post(MessageTexts.DOOR)
	_line.post(MessageTexts.DONE)
	_line.post(MessageTexts.LONG)
	_line.present(START)
	_line.post(MessageTexts.LOCK)
	_line.post(MessageTexts.LOCK)
	assert_eq(_line.waiting_count(), 1, "the second post folds into the waiting one")
	_line.present(START + DONE_S)
	assert_eq(_keys(), [MessageTexts.DOOR, MessageTexts.LONG, MessageTexts.LOCK] as Array[StringName], "shown once")
	_line.present(START + DOOR_S)
	assert_eq(_keys(), [MessageTexts.LONG, MessageTexts.LOCK] as Array[StringName], "never shown twice")


func test_rule_25_held_under_a_sheet_nothing_shows_and_the_waiting_one_shows_after() -> void:
	_post_four()
	assert_eq(_line.waiting_count(), 1, "the fourth waits")
	_line.set_held(true)
	var words: Array[String] = []
	_line.showing_words(words)
	assert_eq(_keys(), [] as Array[StringName], "nothing drawn while held")
	assert_eq(words, [] as Array[String], "no words drawn while held")
	assert_eq(_line.present(START + DONE_S), 0, "a free line shows nothing while held")
	assert_eq(_keys(), [] as Array[StringName])
	_line.present(START + LONG_S)
	assert_eq(_line.waiting_count(), 1, "still waiting, in order")
	_line.set_held(false)
	assert_eq(_line.present(START + LONG_S), 1, "shown at the first present after the hold")
	assert_eq(_keys(), [MessageTexts.LONG] as Array[StringName], "the fourth alone; the three ran out under the sheet")


func test_rule_25_drop_all_drops_the_showing_and_the_waiting_for_good() -> void:
	_post_four()
	_line.drop_all()
	assert_eq(_keys(), [] as Array[StringName], "the showing ones dropped")
	assert_eq(_line.waiting_count(), 0, "the waiting one dropped")
	_line.present(START + DONE_S)
	_line.present(START + LONG_S + LONG_S)
	assert_eq(_keys(), [] as Array[StringName], "the fourth is never drawn")
