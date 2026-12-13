## Hits story 037: the quiet doubles the timed busy frame runs over (`QuietReceivers`,
## `QuietPartyStats`; story 035 ruling 2) were made cheaper per call. They must still answer every
## question exactly as the recording doubles they stand in for (`RecordingReceivers`,
## `FakePartyStats`), for a bearer set by the test and for one never set, so the timed frame does
## the work the counting suites check.
extends "res://tests/support/test_case.gd"

## Values a test sets on the set bearers.
const HEALTH: int = 7
const EDGE: int = 2
const ARMOUR: float = 3.0
const KIND: StringName = &"bodily"
const OTHER_KIND: StringName = &"flame"


func _bearers() -> Array[BearerId]:
	return [BearerId.party(), BearerId.hero(0), BearerId.hero(3), BearerId.for_creature(1),
			BearerId.for_creature(14)]


# Every answer `bearer` gets from `router`, as one comparable list.
func _answers(router: RecordingReceivers, bearer: BearerId) -> Array:
	return [router.side_of(bearer), router.health_of(bearer), router.can_be_harmed(bearer),
			router.is_untouchable(bearer), router.is_immune_to_harm(bearer, KIND),
			router.is_immune_to_harm(bearer, OTHER_KIND), router.fortune_edge(bearer)]


func test_bearers_never_set_get_the_recording_doubles_answers() -> void:
	var recording: RecordingReceivers = RecordingReceivers.new()
	var quiet: QuietReceivers = QuietReceivers.new()
	for bearer: BearerId in _bearers():
		assert_eq(_answers(quiet, bearer), _answers(recording, bearer), bearer.describe())


func test_bearers_set_get_the_recording_doubles_answers() -> void:
	var recording: RecordingReceivers = RecordingReceivers.new()
	var quiet: QuietReceivers = QuietReceivers.new()
	var set_ones: Array[BearerId] = [BearerId.hero(3), BearerId.for_creature(14)]
	for router: RecordingReceivers in [recording, quiet]:
		for bearer: BearerId in set_ones:
			router.set_health(bearer, HEALTH)
			router.set_side(bearer, &"folk")
			router.set_fortune_edge(bearer, EDGE)
			router.set_untouchable(bearer)
			router.set_immune(bearer, KIND)
	for bearer: BearerId in _bearers():
		assert_eq(_answers(quiet, bearer), _answers(recording, bearer), bearer.describe())


func test_take_harm_lowers_health_and_answers_as_the_recording_double() -> void:
	var recording: RecordingReceivers = RecordingReceivers.new()
	var quiet: QuietReceivers = QuietReceivers.new()
	var wolf: BearerId = BearerId.for_creature(1)
	var outs: Array[HarmTaken] = []
	for router: RecordingReceivers in [recording, quiet]:
		router.set_health(wolf, HEALTH)
		var out: HarmTaken = HarmTaken.new()
		router.take_harm(wolf, HEALTH + 1, &"blow", out)
		outs.append(out)
	assert_eq([outs[1].taken, outs[1].went_down], [outs[0].taken, outs[0].went_down], "the same answer")
	assert_eq(quiet.health_of(wolf), recording.health_of(wolf), "the same health after")
	assert_eq(quiet.harm_calls.size(), 1, "the call is kept")


func test_stats_set_and_never_set_answer_as_the_fake_party_stats() -> void:
	var fake: FakePartyStats = FakePartyStats.new()
	var quiet: QuietPartyStats = QuietPartyStats.new()
	for stats: FakePartyStats in [fake, quiet]:
		stats.set_stat(BearerId.hero(1), &"armour", ARMOUR)
	for bearer: BearerId in _bearers() + [BearerId.hero(1)]:
		assert_eq(quiet.stat_value(bearer, &"armour"), fake.stat_value(bearer, &"armour"),
				"%s armour" % bearer.describe())
		assert_eq(quiet.stat_value(bearer, &"slip"), fake.stat_value(bearer, &"slip"),
				"%s slip" % bearer.describe())
	assert_eq(quiet.stat_reads, fake.stat_reads, "every read counted")
