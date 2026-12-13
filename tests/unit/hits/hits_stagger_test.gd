## Hits story 009 (TR-hits-012): a blow staggers by formula 6 when its jolt, scaled by quality and
## rounded halves upward, meets the receiver's `footing`; a jolt of 0 never staggers; a receiver
## that went down or died from the blow is not staggered and no "staggered" is announced for it
## (GDD rule 21, formula 6, AC-31, AC-50; ruling R97 point 9). `staggered(receiver)` is Hits'
## own burst after that hit's harm call, before `strike_resolved` (ADR-0006 Decision 11).
## The rest after a stagger is a plain-time input here; story 017 puts it on the world clock.
extends "res://tests/support/test_case.gd"

const ALDITH: int = HitsRig.ALDITH
const CORM: int = HitsRig.CORM
const TOBIN: int = HitsRig.TOBIN
## The stand-in creature's number.
const WOLF: int = 1
## Formula 6's example: Aldith's footing, 20 + 25 from her kit.
const ALDITH_FOOTING: int = 45
## Formula 6's example: Tobin's footing, 20 - 5.
const TOBIN_FOOTING: int = 15
## Formula 6's example: a brute's club.
const CLUB_JOLT: int = 50
## Formula 6's example: a wolf's bite.
const BITE_JOLT: int = 10
## AC-31: the largest jolt, telling, is 150; a footing above it is never met.
const UNSHAKABLE_FOOTING: int = 151
## AC-50's stand-in creature's health.
const WOLF_HEALTH: int = 5
## Enough health that nobody goes down.
const HEALTH: int = 100
## Quality rolls with lean 0 at the starting knobs: at or below 20 glances, above 95 is telling.
const ROLL_GLANCING: int = 10
const ROLL_SOLID: int = 50
const ROLL_TELLING: int = 99
## The default strike's harm, 10 to 10.
const HARM_10: int = 10
## A world time, seconds.
const NOW: float = 10.0

var _rigs: Array[HitsRig] = []
var _tuning: HitsTuning


func before_each() -> void:
	super()
	_tuning = HitsStrikes.tuning()


func after_each() -> void:
	for rig: HitsRig in _rigs:
		rig.release()
	_rigs.clear()
	super()


func _rig() -> HitsRig:
	var rig: HitsRig = HitsRig.new()
	_rigs.append(rig)
	return rig


func _wolf() -> BearerId:
	return BearerId.for_creature(WOLF)


func _named(ids: Array) -> Array[BearerId]:
	var out: Array[BearerId] = []
	out.assign(ids)
	return out


func _mult(quality: HitResult.Quality) -> float:
	return HitsRules.quality_mult(quality, _tuning)


func _staggers(jolt: int, quality: HitResult.Quality, footing: int) -> bool:
	return HitsRules.staggers(jolt, _mult(quality), footing, HitsRules.NEVER_STAGGERED, NOW, _tuning)


## A creature's blow on the party that falls on `slot` (supplied as the hero pick), rolling
## quality with `roll`, of harm 10 to 10 and `jolt`.
func _blow_on_hero(rig: HitsRig, slot: int, roll: int, jolt: int, issuer: StrikeIssuer = null) -> Strike:
	rig.chance.ints.assign([slot, roll, HARM_10])
	var blow: Strike = HitsStrikes.direct(_named([BearerId.party()]), issuer, _wolf())
	blow.side = &"hostile"
	blow.harms_sides.assign([&"party"])
	blow.jolt = jolt
	return blow


## The party at full health, with `footing` on the hero in `slot`.
func _party(rig: HitsRig, slot: int, footing: int) -> void:
	rig.first_party(HEALTH)
	rig.stats.set_stat(BearerId.hero(slot), Hits.STAT_FOOTING, footing)


# ---- formula 6, the rule ----

func test_ac31_jolt_50_solid_on_footing_45_staggers_and_glancing_does_not() -> void:
	assert_true(_staggers(CLUB_JOLT, HitResult.Quality.SOLID, ALDITH_FOOTING), "50 >= 45")
	assert_false(_staggers(CLUB_JOLT, HitResult.Quality.GLANCING, ALDITH_FOOTING), "25 < 45")


func test_ac31_jolt_10_on_footing_15_solid_does_not_and_telling_does() -> void:
	assert_false(_staggers(BITE_JOLT, HitResult.Quality.SOLID, TOBIN_FOOTING), "10 < 15")
	assert_true(_staggers(BITE_JOLT, HitResult.Quality.TELLING, TOBIN_FOOTING), "15 >= 15")


func test_ac31_jolt_0_never_staggers_even_at_footing_0() -> void:
	assert_false(_staggers(0, HitResult.Quality.SOLID, 0), "solid")
	assert_false(_staggers(0, HitResult.Quality.TELLING, 0), "telling")


func test_ac31_jolt_100_telling_never_meets_footing_151() -> void:
	assert_false(_staggers(Strike.JOLT_MAX, HitResult.Quality.TELLING, UNSHAKABLE_FOOTING), "150 < 151")
	assert_true(_staggers(Strike.JOLT_MAX, HitResult.Quality.TELLING, UNSHAKABLE_FOOTING - 1), "150 >= 150")


func test_the_jolt_is_rounded_once_halves_upward() -> void:
	assert_eq(HitsRules.jolt_now(25, _mult(HitResult.Quality.GLANCING)), 13, "12.5 rounds to 13")
	assert_eq(HitsRules.jolt_now(CLUB_JOLT, _mult(HitResult.Quality.TELLING)), 75)
	assert_true(_staggers(25, HitResult.Quality.GLANCING, 13), "13 >= 13: halves upward")
	assert_false(_staggers(25, HitResult.Quality.GLANCING, 14))


func test_the_multiplier_is_read_from_the_knobs() -> void:
	var tuning: HitsTuning = HitsStrikes.tuning({"glance_mult": 0.75})
	var mult: float = HitsRules.quality_mult(HitResult.Quality.GLANCING, tuning)
	assert_true(HitsRules.staggers(CLUB_JOLT, mult, 38, HitsRules.NEVER_STAGGERED, NOW, tuning), "50 x 0.75 = 37.5, 38")


func test_a_receiver_staggered_less_than_stagger_rest_ago_is_not_staggered() -> void:
	var rest: float = _tuning.stagger_rest
	var mult: float = _mult(HitResult.Quality.SOLID)
	assert_false(HitsRules.staggers(CLUB_JOLT, mult, 0, NOW, NOW + rest - 0.1, _tuning), "still resting")
	assert_true(HitsRules.staggers(CLUB_JOLT, mult, 0, NOW, NOW + rest, _tuning), "the rest is over at stagger_rest")
	assert_true(HitsRules.staggers(CLUB_JOLT, mult, 0, NOW, NOW + rest + 0.1, _tuning))
	var longer: HitsTuning = HitsStrikes.tuning({"stagger_rest": 3.0})
	assert_false(HitsRules.staggers(CLUB_JOLT, mult, 0, NOW, NOW + 2.0, longer), "the knob is read")
	assert_true(HitsRules.staggers(CLUB_JOLT, mult, 0, HitsRules.NEVER_STAGGERED, 0.0, _tuning), "never staggered before")


# ---- through the module ----

func test_ac31_a_solid_club_staggers_aldith_and_she_is_announced() -> void:
	var rig: HitsRig = _rig()
	_party(rig, ALDITH, ALDITH_FOOTING)
	var told: Array[BearerId] = []
	rig.hits.staggered.connect(func(receiver: BearerId) -> void: told.append(receiver))
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	rig.hits.strike(rig.stand_striker(_blow_on_hero(rig, ALDITH, ROLL_SOLID, CLUB_JOLT, issuer)))
	assert_eq(rig.log_sink.fault_count(), 0, "no fault: %s" % [rig.faults()])
	assert_eq(told.size(), 1, "one staggered")
	if told.size() == 1:
		assert_true(told[0].equals(BearerId.hero(ALDITH)), "Aldith")
	if issuer.answers.size() == 1 and issuer.answers[0].hits.size() == 1:
		assert_true(issuer.answers[0].hits[0].staggered, "the hit says staggered")


func test_ac31_a_glancing_club_does_not_stagger_aldith() -> void:
	var rig: HitsRig = _rig()
	_party(rig, ALDITH, ALDITH_FOOTING)
	var told: Array[BearerId] = []
	rig.hits.staggered.connect(func(receiver: BearerId) -> void: told.append(receiver))
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	rig.hits.strike(rig.stand_striker(_blow_on_hero(rig, ALDITH, ROLL_GLANCING, CLUB_JOLT, issuer)))
	assert_eq(told.size(), 0, "nothing announced")
	if issuer.answers.size() == 1 and issuer.answers[0].hits.size() == 1:
		assert_false(issuer.answers[0].hits[0].staggered)


func test_ac31_a_bite_staggers_tobin_only_when_telling() -> void:
	var solid: HitsRig = _rig()
	_party(solid, TOBIN, TOBIN_FOOTING)
	var told: Array[BearerId] = []
	solid.hits.staggered.connect(func(receiver: BearerId) -> void: told.append(receiver))
	solid.hits.strike(solid.stand_striker(_blow_on_hero(solid, TOBIN, ROLL_SOLID, BITE_JOLT)))
	assert_eq(told.size(), 0, "solid: 10 < 15")
	var telling: HitsRig = _rig()
	_party(telling, TOBIN, TOBIN_FOOTING)
	telling.hits.staggered.connect(func(receiver: BearerId) -> void: told.append(receiver))
	telling.hits.strike(telling.stand_striker(_blow_on_hero(telling, TOBIN, ROLL_TELLING, BITE_JOLT)))
	assert_eq(told.size(), 1, "telling: 15 >= 15")


func test_the_account_holds_the_jolt_against_the_footing() -> void:
	var rig: HitsRig = _rig()
	_party(rig, ALDITH, ALDITH_FOOTING)
	var reports: Array[BlowAccount] = []
	rig.hits.strike_resolved.connect(func(report: BlowAccount) -> void: reports.append(report))
	rig.hits.strike(rig.stand_striker(_blow_on_hero(rig, ALDITH, ROLL_TELLING, CLUB_JOLT)))
	if not assert_eq(reports.size(), 1) or not assert_eq(reports[0].accounts.size(), 1):
		return
	var account: HitAccount = reports[0].accounts[0]
	assert_eq(account.jolt_worked, 75, "50 x 1.5")
	assert_eq(account.footing, ALDITH_FOOTING)
	assert_true(account.staggered)


func test_ac50_a_creature_that_dies_of_the_blow_is_not_staggered_nor_announced() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), WOLF_HEALTH)
	rig.stats.set_stat(_wolf(), Hits.STAT_FOOTING, 0)
	var told: Array[BearerId] = []
	var reports: Array[BlowAccount] = []
	rig.hits.staggered.connect(func(receiver: BearerId) -> void: told.append(receiver))
	rig.hits.strike_resolved.connect(func(report: BlowAccount) -> void: reports.append(report))
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	var blow: Strike = HitsStrikes.direct(_named([_wolf()]), issuer, BearerId.hero(CORM))
	blow.rolls_quality = false
	blow.jolt = Strike.JOLT_MAX
	rig.hits.strike(rig.stand_striker(blow))
	assert_eq(rig.log_sink.fault_count(), 0, "no fault: %s" % [rig.faults()])
	assert_eq(told.size(), 0, "no staggered announced")
	if not assert_eq(issuer.answers.size(), 1) or not assert_eq(issuer.answers[0].hits.size(), 1):
		return
	var hit: HitResult = issuer.answers[0].hits[0]
	assert_eq(hit.quality, HitResult.Quality.SOLID, "solid")
	assert_true(hit.went_down, "it went down")
	assert_false(hit.staggered, "and is not staggered")
	if reports.size() == 1 and reports[0].accounts.size() == 1:
		assert_false(reports[0].accounts[0].staggered, "the account agrees")


func test_the_same_blow_on_a_creature_that_lives_staggers_it() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), HEALTH)
	var told: Array[BearerId] = []
	rig.hits.staggered.connect(func(receiver: BearerId) -> void: told.append(receiver))
	var blow: Strike = HitsStrikes.direct(_named([_wolf()]), null, BearerId.hero(CORM))
	blow.rolls_quality = false
	blow.jolt = Strike.JOLT_MAX
	rig.hits.strike(rig.stand_striker(blow))
	assert_eq(told.size(), 1, "AC-50's blow staggers a wolf that does not die of it")


func test_a_blow_of_no_harm_still_staggers() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), HEALTH)
	var told: Array[BearerId] = []
	rig.hits.staggered.connect(func(receiver: BearerId) -> void: told.append(receiver))
	var shove: Strike = HitsStrikes.direct(_named([_wolf()]), null, BearerId.hero(CORM))
	shove.rolls_quality = false
	shove.harm_low = 0
	shove.harm_high = 0
	shove.jolt = CLUB_JOLT
	rig.hits.strike(rig.stand_striker(shove))
	assert_eq(rig.receivers.harm_calls.size(), 0, "nothing taken (lead ruling 1)")
	assert_eq(told.size(), 1, "rule 21: the jolt is not harm")


func test_staggered_follows_its_own_hits_harm_and_comes_before_strike_resolved() -> void:
	var rig: HitsRig = _rig()
	rig.first_party(HEALTH)
	rig.chance.ints.assign([HARM_10])
	var order: PackedStringArray = PackedStringArray()
	var harm_seen: Array[int] = []
	rig.hits.staggered.connect(func(receiver: BearerId) -> void:
		order.append("staggered %s announcing=%s" % [receiver.describe(), rig.hits.is_announcing()])
		harm_seen.append(rig.receivers.harm_calls.size()))
	rig.hits.strike_resolved.connect(func(_report: BlowAccount) -> void: order.append("resolved"))
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	issuer.on_answered = func(_answer: StrikeAnswer) -> void: order.append("answered")
	var blow: Strike = HitsStrikes.direct(_named([BearerId.party()]), issuer, _wolf())
	blow.rolls_quality = false
	blow.falls_on = Strike.FallsOn.ALL
	blow.jolt = CLUB_JOLT
	rig.hits.strike(rig.stand_striker(blow))
	assert_eq(order, PackedStringArray(["staggered hero 0 announcing=true",
			"staggered hero 1 announcing=true", "staggered hero 2 announcing=true",
			"staggered hero 3 announcing=true", "resolved", "answered"]),
			"ADR-0006 Decision 11: each hit's harm, then its staggered; strike_resolved after every hit")
	assert_eq(harm_seen, [1, 2, 3, 4] as Array[int], "a listener sees that hit's harm and not the next hit's")
	assert_false(rig.hits.is_announcing())


func test_a_strike_from_a_staggered_listener_is_refused() -> void:
	var rig: HitsRig = _rig()
	rig.receivers.set_health(_wolf(), HEALTH)
	rig.hits.staggered.connect(func(_receiver: BearerId) -> void:
		rig.hits.strike(rig.stand_striker(HitsStrikes.direct(_named([_wolf()]), null))))
	var blow: Strike = HitsStrikes.direct(_named([_wolf()]), null, BearerId.hero(CORM))
	blow.rolls_quality = false
	blow.jolt = CLUB_JOLT
	rig.hits.strike(rig.stand_striker(blow))
	assert_eq(rig.log_sink.fault_count(), 1, "one fault (strike_in_progress)")
	assert_eq(rig.receivers.harm_calls.size(), 1, "the inner strike touched nothing")
