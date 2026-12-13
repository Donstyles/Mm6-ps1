## Hits story 018 (TR-hits-022): one scripted fight, with supplied rolls and movement given by
## world time, gives the same hits and harm with the world clock stepping 30, 60 and 144 times a
## second (GDD rule 27; AC-43; ADR-0004 Decisions 2 and 10; ADR-0005 Decision 7; ADR-0010
## Decision 10; ADR-0018 Decision 5).
##
## Each run is a real `FrameLoop` over a `ManualClockSource` at one rate, with Hits over a real
## `PhysicsWorldQuery` and `MoverRegistry` in its own `HitsTestPlace`. At the start of
## `w1_heroes` every body is set where the script puts it at the frame's world time, then the
## heroes' and the world's strikes are handed; the wolf's shot is handed in `w2_creatures`; shots
## step in `w4_shots`. Every strike is issued at a world time on a step at all three rates (a
## multiple of 1/6 s), in the frame whose step ends there.
##
## The fight, in world seconds (the party at the open station facing north; the wolf walks south
## from 4 m to 1.5 m at 2 m/s; the pup walks east from 4 m east, 10 m north, at 0.2 m/s):
##   0.5  Corm's reach: the wolf is 3 m off, out of reach, a whiff (no draw).
##   1.0  Corm's reach: the wolf at 2 m, touched, staggered (rest starts).
##   1.0  Corm's shot at the pup: lands about 0.54 s later, staggers the pup.
##   2.0  A burst on the wolf: harmed, resting (1.0 s since its stagger), not staggered.
##   2.5  The wolf's shot at the party: lands within 0.1 s on a hero (hero pick drawn).
##   3.0  A burst on the wolf: 2.0 s since its stagger, staggered.
## The shots' landings fall in different frames at different rates but in the same order, so the
## draws (hero pick, quality, harm per hit) meet the same hits.
extends "res://tests/support/test_case.gd"

const CORM: int = HitsRig.CORM
const WOLF: int = 1
const PUP: int = 2
const STAND_IN_HEALTH: int = 100
const HERO_HEALTH: int = 30
## The party's body height (Party movement and camera, rule 1).
const PARTY_HEIGHT: float = 1.8
## A shot leaves this far above its striker's feet.
const SHOT_HEIGHT: float = 0.9
## The three step rates (AC-43).
const RATES: Array[int] = [30, 60, 144]
## The fight's length, world seconds.
const FIGHT_LENGTH: float = 3.5
## The wolf's walk: start and stop north of the party, speed south, m and m/s.
const WOLF_START: float = 4.0
const WOLF_STOP: float = 1.5
const WOLF_SPEED: float = 2.0
## The pup's walk: north, start east, speed east, m and m/s.
const PUP_NORTH: float = 10.0
const PUP_EAST: float = 4.0
const PUP_SPEED: float = 0.2
## The bursts' centre north of the party and height, and radius, metres: the wolf at 1.5 m is
## within it, the party is not.
const BURST_NORTH: float = 2.0
const BURST_UP: float = 0.8
const BURST_RADIUS: float = 1.0
## Every strike's jolt: met by a footing of 0 at any quality.
const JOLT: int = 50
## The script's times, world seconds, each a multiple of 1/6 s.
const T_REACH_MISS: float = 0.5
const T_REACH_HIT: float = 1.0
const T_SHOT_PUP: float = 1.0
const T_BURST_RESTING: float = 2.0
const T_WOLF_SHOT: float = 2.5
const T_BURST_RESTED: float = 3.0
## Supplied rolls, in the order the hits are worked out: per hit hero pick (on the party only),
## quality, harm.
const ROLLS: Array[int] = [
	50, HitsStrikes.HARM,        # 1.0 reach on the wolf
	95, HitsStrikes.HARM,        # about 1.54 shot on the pup
	50, HitsStrikes.HARM,        # 2.0 burst on the wolf
	1, 70, HitsStrikes.HARM,     # about 2.55 wolf's shot: hero pick, quality, harm
	50, HitsStrikes.HARM,        # 3.0 burst on the wolf
]

var _place: HitsTestPlace
var _rig: HitsRig
var _loop: FrameLoop
var _issuer: RecordingStrikeIssuer
var _rate: int
var _frame: int
var _wolf: BearerId
var _pup: BearerId


func after_each() -> void:
	_teardown()


func _teardown() -> void:
	if _rig != null:
		_rig.release()
		_rig = null
	if _loop != null:
		_loop.free()
		_loop = null
	if _place != null:
		_place.free_all()
		_place = null


## Runs the scripted fight at `rate` steps a second. Returns `[accounts, touched_flags, faults]`.
func _fight(rate: int) -> Array:
	_rate = rate
	_frame = 0
	_place = HitsTestPlace.new()
	_rig = HitsRig.new(true, HitsStrikes.tuning(), null, null, _place.query)
	_place.setup(_rig.registry, Log.new(_rig.log_sink))
	_rig.first_party(HERO_HEALTH)
	_rig.chance.ints.assign(ROLLS)
	_wolf = BearerId.for_creature(WOLF)
	_pup = BearerId.for_creature(PUP)
	for id: BearerId in [_wolf, _pup]:
		_rig.receivers.set_health(id, STAND_IN_HEALTH)
		_rig.receivers.set_side(id, HitsStrikes.SIDE_HOSTILE)
	_rig.registry.set_body(BearerId.party(), HitsTestPlace.OPEN, HitsStrikes.PARTY_BODY_RADIUS,
			PARTY_HEIGHT)
	_issuer = RecordingStrikeIssuer.new()
	var step: float = 1.0 / rate
	var source: ManualClockSource = ManualClockSource.new(ClockWriter.new(_rig.clocks))
	source.set_next(step, step)
	_loop = FrameLoop.new()
	_loop.setup(_rig.deferrer, source, _rig.clocks, Log.new(_rig.log_sink), false)
	_loop.add_step(&"w1_heroes", _heroes_and_world)
	_loop.add_step(&"w2_creatures", _creatures)
	_loop.add_step(&"w4_shots", _rig.hits.step_shots)
	_loop.run_frames(roundi(FIGHT_LENGTH * rate), step)
	var accounts: Array[HitAccount] = []
	_rig.hits.accounts(accounts)
	var touched: Array[bool] = []
	for answer: StrikeAnswer in _issuer.answers:
		touched.append(answer.touched)
	var faults: PackedStringArray = _rig.faults()
	_teardown()
	return [accounts, touched, faults]


func _at(time: float) -> bool:
	return _frame == roundi(time * _rate)


## The script's positions at world time `time`, set before anything strikes in the frame.
func _place_bodies(time: float) -> void:
	var wolf_north: float = maxf(WOLF_STOP, WOLF_START - WOLF_SPEED * time)
	_rig.registry.set_body(_wolf, HitsTestPlace.at(HitsTestPlace.OPEN, wolf_north),
			HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	_rig.registry.set_body(_pup, _pup_feet(time), HitsStrikes.STAND_IN_RADIUS,
			HitsStrikes.STAND_IN_HEIGHT)


static func _pup_feet(time: float) -> Vector3:
	return HitsTestPlace.at(HitsTestPlace.OPEN, PUP_NORTH, PUP_EAST + PUP_SPEED * time)


func _heroes_and_world(clocks: ClockView) -> void:
	_frame += 1
	_place_bodies(clocks.world_time())
	if _at(T_REACH_MISS) or _at(T_REACH_HIT):
		_rig.hits.strike(_corm_reach())
	if _at(T_SHOT_PUP):
		var start: Vector3 = HitsTestPlace.at(HitsTestPlace.OPEN, 0.0, 0.0, SHOT_HEIGHT)
		var aim: Vector3 = _pup_feet(T_SHOT_PUP) + Vector3.UP * HitsStrikes.STAND_IN_HEIGHT * 0.5
		var shot: Strike = HitsStrikes.shot(start, aim - start, _issuer, BearerId.hero(CORM))
		shot.jolt = JOLT
		_rig.hits.strike(shot)
	if _at(T_BURST_RESTING) or _at(T_BURST_RESTED):
		var blast: Strike = HitsStrikes.burst(HitsTestPlace.at(HitsTestPlace.OPEN, BURST_NORTH, 0.0,
				BURST_UP), BURST_RADIUS, _issuer)
		blast.jolt = JOLT
		_rig.hits.strike(blast)


func _creatures(_clocks: ClockView) -> void:
	if not _at(T_WOLF_SHOT):
		return
	var start: Vector3 = _rig.registry.feet_of(_wolf) + Vector3.UP * SHOT_HEIGHT
	var aim: Vector3 = HitsTestPlace.OPEN + Vector3.UP * SHOT_HEIGHT
	var shot: Strike = HitsStrikes.shot(start, aim - start, _issuer, _wolf)
	shot.jolt = JOLT
	_rig.hits.strike(shot)


func _corm_reach() -> Strike:
	var blow: Strike = HitsStrikes.reach(_issuer)
	blow.striker = BearerId.hero(CORM)
	blow.feet = HitsTestPlace.OPEN
	blow.facing = 0.0
	blow.jolt = JOLT
	return blow


## One field of a kept account as a value to compare: a bearer by its text, else the value.
static func _field(account: HitAccount, field: String) -> Variant:
	var value: Variant = account.get(field)
	if value is BearerId:
		return (value as BearerId).describe()
	return value


static func _fields_of(account: HitAccount) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for entry: Dictionary in account.get_property_list():
		if entry["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			names.append(entry["name"])
	return names


func test_ac43_the_fight_at_60_steps_a_second_goes_as_scripted() -> void:
	var run: Array = _fight(60)
	var accounts: Array[HitAccount] = run[0]
	var receivers: PackedStringArray = PackedStringArray()
	var staggered: Array[bool] = []
	for account: HitAccount in accounts:
		receivers.append(account.receiver.describe() if account.receiver.kind != BearerId.Kind.HERO
				else "hero")
		staggered.append(account.staggered)

	assert_eq(run[2], PackedStringArray(), "no fault")
	assert_eq(run[1], [false, true, true, true, true, true] as Array[bool],
			"answers in order: the reach misses, then five strikes touch")
	assert_eq(receivers, PackedStringArray(["creature 1", "creature 2", "creature 1", "hero",
			"creature 1"]), "the hits in order")
	assert_eq(staggered, [true, true, false, true, true] as Array[bool],
			"the burst at 2.0 s finds the wolf resting; the one at 3.0 s does not")
	assert_eq(accounts.size(), 5)


func test_ac43_the_same_hits_and_harm_at_30_60_and_144_steps_a_second() -> void:
	var runs: Array[Array] = []
	for rate: int in RATES:
		runs.append(_fight(rate))
	var base: Array[HitAccount] = runs[0][0]
	assert_eq(base.size(), 5, "the fight has five hits")
	assert_true(_fields_of(base[0]).size() > 0, "an account has fields to compare")
	for at: int in range(1, runs.size()):
		var rate: int = RATES[at]
		var other: Array[HitAccount] = runs[at][0]
		assert_eq(runs[at][1], runs[0][1], "%d Hz: the same answers as 30 Hz" % rate)
		assert_eq(runs[at][2], PackedStringArray(), "%d Hz: no fault" % rate)
		if not assert_eq(other.size(), base.size(), "%d Hz: the same number of hits" % rate):
			continue
		for index: int in base.size():
			for field: String in _fields_of(base[index]):
				assert_eq(_field(other[index], field), _field(base[index], field),
						"%d Hz, hit %d, field %s" % [rate, index, field])
