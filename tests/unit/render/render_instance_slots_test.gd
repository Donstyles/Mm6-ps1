## Period rendering story 010 (ADR-0002 Key Interfaces and Guidelines, "Instance uniforms, the
## cap"; ADR-0013 Decision 5): `InstanceSlots.take(taker)` answers true while the taker is within
## its share and every taker together within `instance_uniform_max`, and false past either with one
## log line naming the taker (a warning in a debug build); `give_back` frees one, and a give back by
## a taker holding none is one fault that changes no count.
extends "res://tests/support/test_case.gd"

## ADR-0002's knob table and ADR-0013 Decision 5's shares.
const TOTAL: int = 200
const FIGURES: int = 24
const PARTS: int = 16
const CARDS: int = 96
## ADR-0013's case of a cap below 64: figures and parts only, 40 in all.
const LOW_TOTAL: int = 40

var _sink: RecordingLogSink


func before_each() -> void:
	_sink = RecordingLogSink.new()


func _slots(total: int, figures: int, parts: int, cards: int) -> InstanceSlots:
	var shares: InstanceSlotShares = InstanceSlotShares.from_row(
			{"figures": figures, "parts": parts, "cards": cards})
	return InstanceSlots.new(total, shares, Log.new(_sink))


func _take(slots: InstanceSlots, taker: StringName, times: int) -> int:
	var granted: int = 0
	for i: int in times:
		if slots.take(taker):
			granted += 1
	return granted


static func _refusal_level() -> int:
	return Log.Level.WARN if OS.is_debug_build() else Log.Level.INFO


func _assert_one_refusal_naming(taker: StringName) -> void:
	if not assert_eq(_sink.entries.size(), 1, "one log line"):
		return
	var entry: Array = _sink.entries[0]
	assert_eq(entry[0], _refusal_level(), "a warning in a debug build")
	assert_true(String(entry[2]).contains(String(taker)), "the line names %s: %s" % [taker, entry[2]])


func test_cards_take_their_share_and_the_next_take_is_refused_with_one_line() -> void:
	# Arrange
	var slots: InstanceSlots = _slots(TOTAL, FIGURES, PARTS, CARDS)
	# Act
	var granted: int = _take(slots, InstanceSlots.CARDS, CARDS)
	var past_share: bool = slots.take(InstanceSlots.CARDS)
	# Assert
	assert_eq(granted, CARDS, "the first 96 answer true")
	assert_false(past_share, "the 97th answers false")
	_assert_one_refusal_naming(InstanceSlots.CARDS)
	assert_eq(slots.held(InstanceSlots.CARDS), CARDS, "the refusal holds nothing more")


func test_after_one_give_back_the_next_take_is_granted() -> void:
	# Arrange
	var slots: InstanceSlots = _slots(TOTAL, FIGURES, PARTS, CARDS)
	_take(slots, InstanceSlots.CARDS, CARDS + 1)
	_sink.entries.clear()
	# Act
	slots.give_back(InstanceSlots.CARDS)
	var again: bool = slots.take(InstanceSlots.CARDS)
	# Assert
	assert_true(again, "the take after a give back answers true")
	assert_eq(slots.held(InstanceSlots.CARDS), CARDS)
	assert_eq(_sink.entries.size(), 0, "nothing logged")


func test_a_taker_with_no_share_is_refused_with_one_line() -> void:
	# Arrange
	var slots: InstanceSlots = _slots(TOTAL, FIGURES, PARTS, CARDS)
	var stranger: StringName = &"lanterns"
	# Act
	var granted: bool = slots.take(stranger)
	# Assert
	assert_false(granted, "no share, no slot")
	_assert_one_refusal_naming(stranger)
	assert_eq(slots.held_total(), 0)


func test_a_low_cap_grants_every_share_and_refuses_the_forty_first_take() -> void:
	# Arrange: ADR-0013's cap below 64, shares figures 24 and parts 16.
	var slots: InstanceSlots = _slots(LOW_TOTAL, FIGURES, PARTS, 0)
	# Act
	var figures: int = _take(slots, InstanceSlots.FIGURES, FIGURES)
	var parts: int = _take(slots, InstanceSlots.PARTS, PARTS)
	# Assert
	assert_eq(figures, FIGURES, "every figures take answers true")
	assert_eq(parts, PARTS, "every parts take answers true")
	assert_eq(_sink.entries.size(), 0, "nothing logged while within")
	for taker: StringName in [InstanceSlots.FIGURES, InstanceSlots.PARTS, InstanceSlots.CARDS]:
		_sink.entries.clear()
		assert_false(slots.take(taker), "the 41st take by %s answers false" % taker)
		_assert_one_refusal_naming(taker)
	assert_eq(slots.held_total(), LOW_TOTAL)


func test_the_total_refuses_a_take_still_within_its_share() -> void:
	# Arrange: a hand-built record whose shares (136) pass the total (40), which the schema would
	# refuse; the total check is the guard.
	var slots: InstanceSlots = _slots(LOW_TOTAL, FIGURES, PARTS, CARDS)
	_take(slots, InstanceSlots.FIGURES, FIGURES)
	_take(slots, InstanceSlots.PARTS, PARTS)
	# Act
	var card: bool = slots.take(InstanceSlots.CARDS)
	# Assert
	assert_false(card, "cards hold none of their 96, but the total is full")
	_assert_one_refusal_naming(InstanceSlots.CARDS)
	assert_eq(slots.held(InstanceSlots.CARDS), 0)


func test_a_give_back_by_a_taker_holding_none_is_one_fault_and_changes_nothing() -> void:
	# Arrange
	var slots: InstanceSlots = _slots(LOW_TOTAL, FIGURES, PARTS, 0)
	_take(slots, InstanceSlots.FIGURES, 3)
	# Act
	slots.give_back(InstanceSlots.PARTS)
	# Assert
	assert_eq(_sink.fault_count(), 1, "one fault")
	assert_eq(_sink.entries.size(), 1, "one log line")
	assert_eq(slots.held(InstanceSlots.PARTS), 0, "parts still hold none")
	assert_eq(slots.held(InstanceSlots.FIGURES), 3, "figures still hold 3")
	assert_eq(slots.held_total(), 3)


func test_a_give_back_by_a_taker_with_no_share_is_one_fault() -> void:
	# Arrange
	var slots: InstanceSlots = _slots(TOTAL, FIGURES, PARTS, CARDS)
	_take(slots, InstanceSlots.CARDS, 2)
	# Act
	slots.give_back(&"lanterns")
	# Assert
	assert_eq(_sink.fault_count(), 1, "one fault")
	assert_eq(slots.held_total(), 2, "no count changed")
