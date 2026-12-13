## Hits story 030 (TR-hits-013): a creature's fall is charged by formula 7 on the creature's own
## health limit, held to `harm_cap`, as a direct strike of the `bodily` kind with the reason `fall`
## that ignores armour and wards (GDD rule 23, formula 7, AC-57; ruling R67; ADR-0018 Decision 5:
## `fall_cost` is a pure rule any issuer may price with; ADR-0010 Decision 9: the height fallen is
## Creature behaviour's).
##
## Creature behaviour is not built. `_StandInFall` below is this test's stand-in for its rule 37,
## not a class of any epic: it reads the creature's health limit, prices the fall with
## `HitsRules.fall_cost` and issues the direct strike. Hits' part is the price and the strike
## accepted and applied.
extends "res://tests/support/test_case.gd"

## The falling stand-in's number.
const WOLF: int = 1
## AC-57's first case: a limit of 20,000 (`creature_health_max`) and a fall of 200 m.
const HUGE_LIMIT: int = 20000
const HUGE_FALL: float = 200.0
## AC-57's second case: a limit of 100 and a fall of 8 m, 20 per cent.
const SMALL_LIMIT: int = 100
const SMALL_FALL: float = 8.0
const SMALL_CHARGE: int = 20
## Armour heavy enough to cut a blow that met it; a fall never meets it (rule 23).
const HEAVY_ARMOUR: int = 50
## The fall strike's label, a text key (rule 5 requires one).
const FALL_LABEL: StringName = &"act.test_fall.name"
const REASON_FALL: StringName = &"fall"


## The test's stand-in for Creature behaviour's rule 37: a creature's fall issued as a direct strike.
class _StandInFall:
	extends RefCounted
	var _hits: Hits
	var _stats: FakePartyStats
	var _tuning: HitsTuning
	var _issuer: StrikeIssuer

	func _init(hits: Hits, stats: FakePartyStats, tuning: HitsTuning, issuer: StrikeIssuer) -> void:
		_hits = hits
		_stats = stats
		_tuning = tuning
		_issuer = issuer

	## The strike rule 37 issues for `creature` falling `height` metres.
	func strike_for(creature: BearerId, height: float) -> Strike:
		var limit: int = int(_stats.stat_value(creature, Hits.STAT_MAX_HEALTH))
		var cost: int = HitsRules.fall_cost(height, limit, _tuning)
		var named: Array[BearerId] = [creature]
		var blow: Strike = HitsStrikes.direct(named, _issuer, null)
		blow.harm_low = cost
		blow.harm_high = cost
		blow.kind_id = HitsStrikes.KIND
		blow.uses_might = false
		blow.rolls_quality = false
		blow.jolt = 0
		blow.push = 0.0
		blow.ignores_armour = true
		blow.ignores_wards = true
		blow.reason = REASON_FALL
		blow.label = FALL_LABEL
		return blow

	## Issues the fall.
	func fall(creature: BearerId, height: float) -> void:
		_hits.strike(strike_for(creature, height))


var _rig: HitsRig
var _issuer: RecordingStrikeIssuer
var _wolf: BearerId
var _fall: _StandInFall
var _resolved: Array[BlowAccount] = []


func before_each() -> void:
	super()
	_rig = HitsRig.new()
	_issuer = RecordingStrikeIssuer.new()
	_wolf = BearerId.for_creature(WOLF)
	_rig.receivers.set_side(_wolf, HitsStrikes.SIDE_HOSTILE)
	_rig.stats.set_stat(_wolf, Hits.STAT_ARMOUR, HEAVY_ARMOUR)
	_fall = _StandInFall.new(_rig.hits, _rig.stats, HitsStrikes.tuning(), _issuer)
	_resolved.clear()
	_rig.hits.strike_resolved.connect(_on_resolved)


func after_each() -> void:
	_rig.release()
	_rig = null
	_fall = null
	_resolved.clear()
	super()


func _on_resolved(account: BlowAccount) -> void:
	_resolved.append(account)


func _give_limit(limit: int) -> void:
	_rig.stats.set_stat(_wolf, Hits.STAT_MAX_HEALTH, limit)
	_rig.receivers.set_health(_wolf, limit)


func _assert_charged(expected: int, what: String) -> void:
	assert_eq(_rig.faults().size(), 0, "%s: no fault" % what)
	assert_eq(_rig.receivers.harm_calls.size(), 1, "%s: one take harm call" % what)
	if _rig.receivers.harm_calls.size() == 1:
		var call: Array = _rig.receivers.harm_calls[0]
		assert_true((call[0] as BearerId).equals(_wolf), "%s: the creature that fell" % what)
		assert_eq(call[1], expected, "%s: charged %d" % [what, expected])
		assert_eq(call[2], REASON_FALL, "%s: the reason fall" % what)
	assert_eq(_resolved.size(), 1, "%s: one strike resolved" % what)
	if _resolved.size() == 1:
		assert_eq(_resolved[0].reason, REASON_FALL, "%s: told with the reason fall" % what)
		assert_eq(_resolved[0].shape, Strike.Shape.DIRECT, "%s: a direct strike" % what)
		assert_eq(_resolved[0].kind_id, HitsStrikes.KIND, "%s: of the bodily kind" % what)
	assert_eq(_issuer.answers.size(), 1, "%s: the issuer is answered once" % what)


func test_ac57_a_200_m_fall_on_a_limit_of_20000_is_charged_harm_cap() -> void:
	_give_limit(HUGE_LIMIT)
	_fall.fall(_wolf, HUGE_FALL)
	_assert_charged(HitsTuning.HARM_CAP, "20,000 limit, 200 m")
	assert_eq(_rig.receivers.health_of(_wolf), HUGE_LIMIT - HitsTuning.HARM_CAP,
			"the creature keeps the rest of its health")


func test_ac57_an_8_m_fall_on_a_limit_of_100_is_charged_20() -> void:
	_give_limit(SMALL_LIMIT)
	_fall.fall(_wolf, SMALL_FALL)
	_assert_charged(SMALL_CHARGE, "100 limit, 8 m")


func test_ac57_the_price_is_never_above_harm_cap_at_any_height() -> void:
	var tuning: HitsTuning = HitsStrikes.tuning()
	for height: float in [HUGE_FALL, HUGE_FALL * 10.0, INF]:
		assert_eq(HitsRules.fall_cost(height, HUGE_LIMIT, tuning), HitsTuning.HARM_CAP,
				"%s m on a limit of 20,000 is priced harm_cap" % height)


func test_ac57_a_fall_priced_above_harm_cap_would_be_refused() -> void:
	# Why the cap is formula 7's: rule 5 refuses a strike whose harm is above `harm_cap`.
	_give_limit(HUGE_LIMIT)
	var blow: Strike = _fall.strike_for(_wolf, HUGE_FALL)
	blow.harm_low = HitsTuning.HARM_CAP + 1
	blow.harm_high = HitsTuning.HARM_CAP + 1
	_rig.hits.strike(blow)
	assert_eq(_rig.receivers.harm_calls.size(), 0, "nothing charged")
	assert_eq(_rig.faults().size(), 1, "one fault")


func test_ac57_a_fall_draws_no_chance() -> void:
	_give_limit(SMALL_LIMIT)
	_fall.fall(_wolf, SMALL_FALL)
	assert_eq(_rig.chance.floats_drawn, 0, "no quality roll")
	assert_eq(_rig.chance.ints_drawn, 1, "only formula 5's harm roll, of a range of one")
