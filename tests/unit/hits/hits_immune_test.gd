## Hits story 016 (TR-hits-011): a blow on a receiver immune to its kind lands and is reported
## immune with harm 0; "take harm" is not called, it is neither staggered nor pushed, and it is not
## a whiff. Being open does not undo immunity (GDD rules 16 and 18; AC-52; States, "Immune to the
## strike's kind"; ADR-0018 Decision 4; ADR-0010 Decision 11: "not pushed" is no `PushSink` call).
## Driven over `HitsRig`'s fakes.
extends "res://tests/support/test_case.gd"

const CORM: int = HitsRig.CORM
const WOLF: int = 1
const HEALTH: int = 100
## AC-28 and AC-52: the blow's jolt and push, the most a strike may carry.
const JOLT: int = Strike.JOLT_MAX
const PUSH: float = Strike.PUSH_MAX
## The stand-in's footing: well under the jolt, so the blow would stagger it were it not immune.
const FOOTING: int = 10

var _rig: HitsRig
var _issuer: RecordingStrikeIssuer
var _wolf: BearerId
var _whiffs: Array[Strike] = []
var _staggered: Array[BearerId] = []
var _resolved: Array[BlowAccount] = []


func before_each() -> void:
	_rig = HitsRig.new()
	_rig.first_party(HEALTH)
	_rig.next_frame()
	_issuer = RecordingStrikeIssuer.new()
	_wolf = BearerId.for_creature(WOLF)
	_rig.receivers.set_health(_wolf, HEALTH)
	_rig.stats.set_stat(_wolf, Hits.STAT_FOOTING, FOOTING)
	_whiffs.clear()
	_staggered.clear()
	_resolved.clear()
	_rig.hits.whiffed.connect(func(blow: Strike) -> void: _whiffs.append(blow))
	_rig.hits.staggered.connect(func(receiver: BearerId) -> void: _staggered.append(receiver))
	_rig.hits.strike_resolved.connect(func(account: BlowAccount) -> void: _resolved.append(account))


func after_each() -> void:
	_rig.release()
	_rig = null


func _blow() -> Strike:
	var blow: Strike = HitsStrikes.direct([_wolf], _issuer, BearerId.hero(CORM))
	blow.rolls_quality = true
	blow.jolt = JOLT
	blow.push = PUSH
	return blow


func _assert_hit_for_nothing() -> void:
	if not assert_eq(_issuer.answers.size(), 1, "one answer"):
		return
	var answer: StrikeAnswer = _issuer.answers[0]
	assert_true(answer.touched, "it landed: not touched nothing")
	if not assert_eq(answer.hits.size(), 1):
		return
	var hit: HitResult = answer.hits[0]
	assert_eq(hit.receiver.describe(), _wolf.describe())
	assert_true(hit.immune, "reported immune")
	assert_eq(hit.harm_worked, 0)
	assert_eq(hit.harm_taken, 0)
	assert_eq(hit.quality, HitResult.Quality.NONE, "no quality for a blow that does nothing")
	assert_false(hit.staggered, "not staggered")
	assert_false(hit.pushed, "not pushed")
	assert_eq(_rig.receivers.harm_calls.size(), 0, "take harm is not called")
	assert_eq(_staggered.size(), 0, "no staggered announced")
	assert_eq(_rig.creature_push.pushes.size(), 0, "no push call")
	assert_eq(_rig.party_push.pushes.size(), 0)
	assert_eq(_whiffs.size(), 0, "not a whiff")
	assert_eq(_resolved.size(), 1, "strike resolved, with the hit")
	assert_eq(_rig.chance.ints_drawn, 0, "no quality roll and no harm roll")
	assert_eq(_rig.receivers.health_of(_wolf), HEALTH, "its health is untouched")
	if _resolved.size() == 1:
		var account: HitAccount = _resolved[0].accounts[0]
		assert_eq(account.harm_worked, 0)
		assert_eq(account.jolt_worked, 0, "it does not jolt (rule 18)")
		assert_false(account.staggered)
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac52_an_open_creature_immune_to_bodily_is_hit_for_nothing() -> void:
	_rig.receivers.set_immune(_wolf, HitsStrikes.KIND)
	_rig.open.mark_open(_wolf)

	_rig.hits.strike(_blow())

	_assert_hit_for_nothing()


func test_a_creature_immune_to_bodily_that_is_not_open_is_hit_for_nothing() -> void:
	_rig.receivers.set_immune(_wolf, HitsStrikes.KIND)

	_rig.hits.strike(_blow())

	_assert_hit_for_nothing()


func test_the_same_blow_on_a_creature_not_immune_harms_and_staggers_it() -> void:
	_rig.open.mark_open(_wolf)

	_rig.hits.strike(_blow())

	assert_eq(_rig.receivers.harm_calls.size(), 1, "the control: take harm is called")
	assert_false(_issuer.answers[0].hits[0].immune)
	assert_eq(_issuer.answers[0].hits[0].quality, HitResult.Quality.TELLING, "open: telling")
	assert_eq(_staggered.size(), 1, "the control: jolt 100 over footing 10 staggers")


func test_immunity_to_another_kind_does_not_spare_a_bodily_blow() -> void:
	_rig.receivers.set_immune(_wolf, &"fire")

	_rig.hits.strike(_blow())

	assert_eq(_rig.receivers.harm_calls.size(), 1)
	assert_false(_issuer.answers[0].hits[0].immune)
