## Hits story 021 (TR-hits-006): in a test place a direct strike names its receivers and asks the
## world nothing, so a wall between the party and its striker changes nothing. A named hero who is
## Down (from an earlier frame) is not touched and takes nothing; the others named are unaffected.
## A direct strike naming the party falls by rule 14 on the hero supplied. Story 015's ruling 5: a
## direct strike naming every hero out of slot order keeps the heroes it put Down in slot order, so
## the frame's last-Down shot touches the highest slot (GDD rules 10, 14, 27; AC-17; Edge Cases,
## "If a direct strike names a hero who is Down"; ADR-0010 Decision 11; ADR-0018 Decision 4).
##
## Hits runs over a real `PhysicsWorldQuery` and `MoverRegistry` in `HitsTestPlace`; the world's
## engine rays are counted by the query's own seam (ADR-0013 Decision 10). Down is a hero whose
## `RecordingReceivers` health is 0, so `can_be_harmed` answers false (ADR-0018 Decision 4).
extends "res://tests/support/test_case.gd"

const ALDITH: int = HitsRig.ALDITH
const CORM: int = HitsRig.CORM
const WENNA: int = HitsRig.WENNA
const TOBIN: int = HitsRig.TOBIN
## The striking stand-in's number.
const WOLF: int = 1
const STAND_IN_HEALTH: int = 100
const HERO_HEALTH: int = 30
## The party's body height (Party movement and camera, rule 1); its middle is half that.
const PARTY_HEIGHT: float = 1.8
## AC-17's strike: harm 5 to 5, ignoring armour.
const AC17_HARM: int = 5
## A stand-in north of the wall station, behind the wall.
const BEHIND_WALL: float = 2.4
## Supplied rolls: a solid quality roll (formula 4).
const QUALITY_SOLID: int = 50
## The supplied pick: with Aldith Down the Standing slots are Corm, Wenna, Tobin, and index 0 of
## them is Corm (`HitsRules.pick_hero` takes `standing[draw]`).
const PICK_CORM: int = 0
## Story 015 ruling 5: low enough that one direct blow of `AC17_HARM` puts each hero Down.
const FRAIL_HEALTH: int = 5
## The last-Down shot: its striker's distance north of the open station.
const AHEAD: float = 10.0

var _place: HitsTestPlace
var _rig: HitsRig
var _writer: ClockWriter
var _issuer: RecordingStrikeIssuer
var _wolf: BearerId
var _whiffs: Array[Strike] = []
## Game flow's step limit, from Game flow's knobs (ADR-0004: `max_world_step`).
var _step_limit: float


func before_each() -> void:
	_place = HitsTestPlace.new()
	_rig = HitsRig.new(true, HitsStrikes.tuning(), null, null, _place.query)
	_place.setup(_rig.registry, Log.new(_rig.log_sink))
	_rig.first_party(HERO_HEALTH)
	_rig.receivers.set_health(BearerId.hero(ALDITH), 0)
	_rig.registry.set_body(BearerId.party(), HitsTestPlace.WALL, HitsStrikes.PARTY_BODY_RADIUS,
			PARTY_HEIGHT)
	_wolf = BearerId.for_creature(WOLF)
	_rig.registry.set_body(_wolf, HitsTestPlace.at(HitsTestPlace.WALL, BEHIND_WALL),
			HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	_rig.receivers.set_health(_wolf, STAND_IN_HEALTH)
	_rig.next_frame()
	_writer = ClockWriter.new(_rig.clocks)
	_issuer = RecordingStrikeIssuer.new()
	_whiffs.clear()
	_step_limit = FlowFactory.tuning().max_world_step
	_rig.hits.whiffed.connect(_on_whiffed)


func after_each() -> void:
	_rig.release()
	_rig = null
	_place.free_all()
	_place = null


func _on_whiffed(blow: Strike) -> void:
	_whiffs.append(blow)


static func _middle_of(feet: Vector3, height: float) -> Vector3:
	return feet + Vector3.UP * height * 0.5


## AC-17's strike from the stand-in behind the wall: harm 5 to 5, ignoring armour, naming `named`.
func _ac17_strike(named: Array[BearerId]) -> Strike:
	var blow: Strike = HitsStrikes.direct(named, _issuer, _wolf)
	blow.harm_low = AC17_HARM
	blow.harm_high = AC17_HARM
	blow.ignores_armour = true
	return blow


## Proves the wall stands between the stand-in and the party, then zeroes the query's counts so
## the strike's own rays are what is counted.
func _wall_stands_between() -> void:
	var from: Vector3 = _middle_of(HitsTestPlace.at(HitsTestPlace.WALL, BEHIND_WALL),
			HitsStrikes.STAND_IN_HEIGHT)
	var to: Vector3 = _middle_of(HitsTestPlace.WALL, PARTY_HEIGHT)
	assert_true(_place.query.ray(from, to, WorldQuery.MASK_WORLD, RayHit.new()),
			"the control: the wall cuts the line from the stand-in to the party")
	_place.query.reset_query_counts()


func _harm_calls_on(slot: int) -> int:
	var count: int = 0
	for call: Array in _rig.receivers.harm_calls:
		var bearer: BearerId = call[0]
		if bearer.equals(BearerId.hero(slot)):
			count += 1
	return count


# ---- AC-17 (rule 10) ----

func test_ac17_a_direct_strike_naming_aldith_down_and_tobin_harms_tobin_alone() -> void:
	_wall_stands_between()
	_rig.chance.ints.assign([QUALITY_SOLID, AC17_HARM])
	var named: Array[BearerId] = [BearerId.hero(ALDITH), BearerId.hero(TOBIN)]

	_rig.hits.strike(_ac17_strike(named))

	assert_eq(_place.query.ray_queries, 0, "no sight ray: a direct strike asks the world nothing")
	assert_eq(_place.query.engine_queries(), 0, "no engine query of any kind")
	assert_eq(_rig.receivers.harm_calls.size(), 1, "one take harm")
	assert_eq(_harm_calls_on(ALDITH), 0, "Aldith, Down, is not called")
	assert_eq(_rig.receivers.health_of(BearerId.hero(TOBIN)), HERO_HEALTH - AC17_HARM, "Tobin loses 5")
	assert_eq(_rig.receivers.health_of(BearerId.hero(ALDITH)), 0)
	if assert_eq(_issuer.answers.size(), 1, "one answer"):
		var answer: StrikeAnswer = _issuer.answers[0]
		assert_true(answer.touched)
		if assert_eq(answer.hits.size(), 1, "Aldith is not touched (rule 2: Down in an earlier frame)"):
			assert_eq(answer.hits[0].receiver.describe(), BearerId.hero(TOBIN).describe())
			assert_eq(answer.hits[0].harm_taken, AC17_HARM)
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac17_the_same_strike_naming_the_party_on_one_falls_on_corm_supplied() -> void:
	_wall_stands_between()
	_rig.chance.ints.assign([PICK_CORM, QUALITY_SOLID, AC17_HARM])
	var named: Array[BearerId] = [BearerId.party()]
	var blow: Strike = _ac17_strike(named)
	blow.falls_on = Strike.FallsOn.ONE

	_rig.hits.strike(blow)

	assert_eq(_place.query.ray_queries, 0, "no sight ray")
	assert_eq(_place.query.engine_queries(), 0, "no engine query of any kind")
	assert_eq(_rig.receivers.harm_calls.size(), 1, "Corm alone")
	assert_eq(_harm_calls_on(CORM), 1)
	assert_eq(_rig.receivers.health_of(BearerId.hero(CORM)), HERO_HEALTH - AC17_HARM, "Corm loses 5")
	for slot: int in [WENNA, TOBIN]:
		assert_eq(_rig.receivers.health_of(BearerId.hero(slot)), HERO_HEALTH, "slot %d untouched" % slot)
	if assert_eq(_issuer.answers.size(), 1, "one answer") and assert_eq(_issuer.answers[0].hits.size(), 1):
		assert_eq(_issuer.answers[0].hits[0].receiver.describe(), BearerId.hero(CORM).describe())
	assert_eq(_rig.faults(), PackedStringArray())


func test_a_direct_strike_naming_only_a_down_hero_touches_nobody_and_is_no_whiff() -> void:
	var named: Array[BearerId] = [BearerId.hero(ALDITH)]

	_rig.hits.strike(_ac17_strike(named))

	assert_eq(_rig.receivers.harm_calls.size(), 0, "nothing taken")
	if assert_eq(_issuer.answers.size(), 1, "one answer"):
		assert_false(_issuer.answers[0].touched)
		assert_eq(_issuer.answers[0].hits.size(), 0)
	assert_eq(_whiffs.size(), 0, "a direct strike that touched nobody announces nothing (rule 26)")
	assert_eq(_rig.faults(), PackedStringArray())


# ---- Story 015 ruling 5: one strike's downed heroes are kept in slot order ----

## One frame of `dt` world seconds: clocks, then `early` (the frame's earlier steps), then shots.
func _frame(dt: float, early: Callable = Callable()) -> void:
	_writer.write(dt, dt, dt, 1.0, ClockView.Level.RUNNING, true)
	if early.is_valid():
		early.call()
	_rig.hits.step_shots(_rig.clocks)


## The world's direct strike naming every hero, out of slot order, putting each Down.
func _fell_every_hero_out_of_slot_order() -> void:
	var named: Array[BearerId] = [BearerId.hero(TOBIN), BearerId.hero(ALDITH), BearerId.hero(WENNA),
			BearerId.hero(CORM)]
	var blow: Strike = HitsStrikes.direct(named)
	blow.harm_low = AC17_HARM
	blow.harm_high = AC17_HARM
	blow.ignores_armour = true
	blow.rolls_quality = false
	_rig.hits.strike(blow)


func test_a_direct_strike_naming_heroes_out_of_slot_order_keeps_its_downs_in_slot_order() -> void:
	_rig.first_party(FRAIL_HEALTH)
	_rig.chance.ints.assign([AC17_HARM])
	_rig.registry.set_body(BearerId.party(), HitsTestPlace.OPEN, HitsStrikes.PARTY_BODY_RADIUS,
			PARTY_HEIGHT)
	var a_feet: Vector3 = HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD)
	_rig.registry.set_body(_wolf, a_feet, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	var start: Vector3 = _middle_of(a_feet, HitsStrikes.STAND_IN_HEIGHT)
	var aim: Vector3 = _middle_of(HitsTestPlace.OPEN, PARTY_HEIGHT)
	var shot: Strike = HitsStrikes.shot(start, aim - start, _issuer, _wolf)
	var contact: float = AHEAD - HitsStrikes.PARTY_BODY_RADIUS - HitsStrikes.SHOT_RADIUS
	var contact_frame: int = ceili(contact / HitsStrikes.SHOT_SPEED / _step_limit)
	_frame(_step_limit, _rig.hits.strike.bind(shot))
	for frame: int in range(2, contact_frame):
		_frame(_step_limit)

	_frame(_step_limit, _fell_every_hero_out_of_slot_order)

	var order: PackedStringArray = PackedStringArray()
	for call: Array in _rig.receivers.harm_calls:
		var bearer: BearerId = call[0]
		order.append(bearer.describe())
	assert_eq(order.size(), BearerId.HERO_SLOTS, "the direct strike put all four Down")
	assert_eq(order[0], BearerId.hero(TOBIN).describe(), "harm is applied in the order named")
	if assert_eq(_issuer.answers.size(), 1, "the shot stopped at the party in that frame"):
		var answer: StrikeAnswer = _issuer.answers[0]
		if assert_eq(answer.hits.size(), 1):
			assert_eq(answer.hits[0].receiver.describe(), BearerId.hero(TOBIN).describe(),
					"the last Down is the highest slot, not the last named (Corm)")
			assert_eq(answer.hits[0].harm_taken, 0)
	assert_eq(_rig.faults(), PackedStringArray())
