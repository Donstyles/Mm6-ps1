## Interface kit story 021 (TR-ui-009; Interface foundation rule 24, AC-33 and AC-34; ADR-0011
## Decision 6 and Validation 5): a notice needs a safe choice it offers and one to three choices,
## else it is refused and reported; the kit's queue holds `notice_queue_max` behind the one showing
## and shows them in the order raised; one more is refused, its ticket says so and one fault is
## logged (ADR-0006 D5, lead ruling 2026-12-13); `post` from a handler (Game flow announcing) is one
## fault and queues nothing.
extends "res://tests/support/test_case.gd"

const WINDOW: Vector2i = Vector2i(1920, 1080)
# AC-34's queue: the shipped and the factory value of `notice_queue_max`.
const QUEUE_MAX: int = 4
const KEY_PREFIX: String = "ui.test.notice_"
const CHOICE_YES: StringName = &"yes"
const CHOICE_NO: StringName = &"no"
const CHOICE_LATER: StringName = &"later"
const CHOICE_NEVER: StringName = &"never"

var _sink: RecordingLogSink = null
var _parts: KitParts = null
var _knobs: KitKnobs = null
var _modes: RecordingModeRequests = null
var _notices: Notices = null
var _holder: KitPiece = null


func before_each() -> void:
	var harness: DataHarness = KitLookRows.load_files(KitLookRows.files())
	_knobs = harness.catalog.knobs(&"ui_knobs") as KitKnobs
	var units: UiUnits = UiUnits.new(_knobs)
	units.refill(WINDOW, UiUnits.TextSize.STANDARD, false, false, true)
	var entries: Array[KitLookEntry] = []
	entries.assign(harness.catalog.records(&"ui_look"))
	var faces: Array[KitFace] = []
	faces.assign(harness.catalog.records(&"ui_faces"))
	var inks: Array[KitTone] = []
	inks.assign(harness.catalog.records(&"ui_inks"))
	var grounds: Array[KitTone] = []
	grounds.assign(harness.catalog.records(&"ui_grounds"))
	_sink = RecordingLogSink.new()
	var logger: Log = Log.new(_sink)
	_parts = KitParts.new()
	_parts.units = units
	_parts.look = KitLook.new(entries, faces, inks, grounds, _knobs.pointer_size, logger)
	_parts.logger = logger
	_modes = RecordingModeRequests.new()
	_notices = Notices.new(_knobs.notice_queue_max, _parts, logger, _modes)
	_holder = KitPiece.new()
	_holder.piece_id = &"notices"
	_holder.setup_piece(_parts)


func after_each() -> void:
	if _notices != null:
		_notices.teardown()
	_notices = null
	if is_instance_valid(_holder):
		_holder.free()
	_holder = null


# ---- builders ----

func _request(choices: Array[StringName], safe: StringName, index: int = 1) -> NoticeRequest:
	var request: NoticeRequest = NoticeRequest.new()
	request.message_key = StringName(KEY_PREFIX + str(index))
	request.choices = choices
	request.safe_choice = safe
	return request


func _show_next() -> bool:
	return _notices.show_next(_holder, null, Rect2(Vector2.ZERO, _parts.units.canvas()))


# ---- AC-33: a notice is checked ----

func test_post_a_notice_with_no_safe_choice_is_refused_and_reported() -> void:
	var ticket: NoticeTicket = _notices.post(_request([CHOICE_YES, CHOICE_NO], &""))
	assert_true(ticket.dropped(), "refused")
	assert_eq(ticket.why(), NoticeTicket.WHY_REFUSED, "its ticket says why")
	assert_eq(_notices.waiting(), 0, "nothing queued")
	assert_eq(_sink.fault_count(), 1, "reported: one fault")


func test_post_a_safe_choice_it_does_not_offer_is_refused_and_reported() -> void:
	var ticket: NoticeTicket = _notices.post(_request([CHOICE_YES, CHOICE_NO], CHOICE_LATER))
	assert_eq(ticket.why(), NoticeTicket.WHY_REFUSED, "refused")
	assert_eq(_sink.fault_count(), 1, "reported: one fault")


func test_post_a_notice_with_four_choices_is_refused_and_reported() -> void:
	var four: Array[StringName] = [CHOICE_YES, CHOICE_NO, CHOICE_LATER, CHOICE_NEVER]
	var ticket: NoticeTicket = _notices.post(_request(four, CHOICE_NO))
	assert_true(ticket.dropped(), "refused")
	assert_eq(ticket.why(), NoticeTicket.WHY_REFUSED, "its ticket says why")
	assert_eq(_notices.waiting(), 0, "nothing queued")
	assert_eq(_sink.fault_count(), 1, "reported: one fault")


func test_post_a_notice_with_no_choice_is_refused_and_reported() -> void:
	var none: Array[StringName] = []
	var ticket: NoticeTicket = _notices.post(_request(none, &""))
	assert_eq(ticket.why(), NoticeTicket.WHY_REFUSED, "refused")
	assert_eq(_sink.fault_count(), 1, "reported: one fault")


func test_post_three_choices_with_a_safe_one_is_queued() -> void:
	var three: Array[StringName] = [CHOICE_YES, CHOICE_NO, CHOICE_LATER]
	var ticket: NoticeTicket = _notices.post(_request(three, CHOICE_NO))
	assert_false(ticket.dropped(), "taken")
	assert_eq(_notices.waiting(), 1, "it waits")
	assert_eq(_sink.fault_count(), 0, "no fault")


# ---- AC-34: the queue ----

func test_queue_one_showing_four_waiting_another_is_refused_and_the_five_show_in_order() -> void:
	assert_eq(_knobs.notice_queue_max, QUEUE_MAX, "notice_queue_max from the kit's knobs")
	var choices: Array[StringName] = [CHOICE_YES, CHOICE_NO]
	var tickets: Array[NoticeTicket] = []
	tickets.append(_notices.post(_request(choices, CHOICE_NO, 1)))
	assert_true(_show_next(), "the first shows")
	for index: int in range(2, 6):
		tickets.append(_notices.post(_request(choices, CHOICE_NO, index)))
	assert_eq(_notices.waiting(), QUEUE_MAX, "four wait behind the one showing")

	var sixth: NoticeTicket = _notices.post(_request(choices, CHOICE_NO, 6))
	assert_true(sixth.dropped(), "the sixth is refused")
	assert_eq(sixth.why(), NoticeTicket.WHY_QUEUE_FULL, "its ticket says the queue was full")
	assert_eq(_notices.waiting(), QUEUE_MAX, "none waiting is lost")
	assert_eq(_sink.fault_count(), 1, "the refusal is reported: one fault")
	for ticket: NoticeTicket in tickets:
		assert_false(ticket.dropped(), "none of the five is dropped")

	var shown: Array[StringName] = []
	for step: int in 7:
		if _notices.showing() == null and not _show_next():
			break
		shown.append(_notices.showing().message_key())
		_notices.answer(CHOICE_YES, null)
	var raised: Array[StringName] = []
	for index: int in range(1, 6):
		raised.append(StringName(KEY_PREFIX + str(index)))
	assert_eq(shown, raised, "the five are shown in the order raised, one at a time")
	for ticket: NoticeTicket in tickets:
		assert_true(ticket.answered(), "each was answered")
	assert_eq(_sink.fault_count(), 1, "no fault but the refusal's")


func test_queue_a_post_after_the_queue_drains_is_taken_again() -> void:
	var choices: Array[StringName] = [NoticeRequest.CHOICE_OK]
	for index: int in range(1, QUEUE_MAX + 2):
		_notices.post(_request(choices, NoticeRequest.CHOICE_OK, index))
	assert_eq(_notices.waiting(), QUEUE_MAX, "full, with none showing yet")
	assert_eq(_sink.fault_count(), 1, "the one refused is one fault")
	_show_next()
	var again: NoticeTicket = _notices.post(_request(choices, NoticeRequest.CHOICE_OK, 9))
	assert_false(again.dropped(), "one shown makes room for one")
	assert_eq(_notices.waiting(), QUEUE_MAX, "full again")
	assert_eq(_sink.fault_count(), 1, "a post taken is no fault")


# ---- AC-34 / ADR-0011 Decision 6: `post` is a command ----

func test_post_from_a_handler_logs_one_fault_and_queues_nothing() -> void:
	_modes.announcing = true
	var ticket: NoticeTicket = _notices.post(NoticeRequest.ok(StringName(KEY_PREFIX + "handler")))
	assert_eq(_sink.fault_count(), 1, "one fault")
	assert_true(ticket.dropped(), "its ticket is settled")
	assert_eq(ticket.why(), NoticeTicket.WHY_FROM_A_HANDLER, "and says why")
	assert_eq(_notices.waiting(), 0, "nothing queued")
	_modes.announcing = false
	var later: NoticeTicket = _notices.post(NoticeRequest.ok(StringName(KEY_PREFIX + "step")))
	assert_false(later.dropped(), "from a step it is taken")
	assert_eq(_sink.fault_count(), 1, "no second fault")
