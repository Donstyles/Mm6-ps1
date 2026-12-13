## Hits story 015 (TR-hits-004, TR-hits-020): in a test place a shot moves on the world clock and
## lands in the step that holds its contact time, at every step size up to Game flow's step limit;
## it passes a creature of its striker's side and a dead one, is spent with a whiff at the place a
## wall meets its path, and is spent at its range with nothing in the way. Rule 14's last-Down
## shot: in the frame the last Standing hero went Down a shot stops at the party and touches that
## hero for 0; from the next frame it flies on through (GDD rules 8, 14, 27; AC-11, AC-12; Edge
## Cases, "Shots"; ADR-0010 Decisions 10 and 11; ADR-0018 Decision 4; ADR-0004 Decision 2).
##
## Hits runs over a real `PhysicsWorldQuery` and `MoverRegistry` in `HitsTestPlace`. The test is
## the frame: it writes the clocks, looses or strikes in the frame's early steps, then calls
## `Hits.step_shots` as `w4_shots` does.
extends "res://tests/support/test_case.gd"

const CORM: int = HitsRig.CORM
const TOBIN: int = HitsRig.TOBIN
## Stand-ins' numbers.
const WOLF: int = 1
const PUP: int = 2
const CARCASS: int = 3
const STAND_IN_HEALTH: int = 100
const HERO_HEALTH: int = 30
## Low enough that one direct blow of `HitsStrikes.HARM` puts every hero Down whatever its armour.
const FRAIL_HEALTH: int = 5
## The party's body height (Party movement and camera, rule 1); its middle is half that.
const PARTY_HEIGHT: float = 1.8
## AC-11: the shot leaves 0.9 m above the party's feet, the stand-in 10 m ahead, middle to middle.
const SHOT_HEIGHT: float = 0.9
const AHEAD: float = 10.0
## AC-11: contact at 10 - 0.35 - 0.1 = 9.55 m along the path, 0.4775 s at 20 m/s (the path dips
## 0.1 m over 10 m, which adds half a millimetre).
const AC11_CONTACT_TIME: float = 0.4775
## AC-12: creature B between A and the party, and the dead creature beyond B.
const BETWEEN: float = 5.0
const BEYOND: float = 2.5
## AC-12: the wall 5 m along the path: the shot leaves this far south of the wall station, whose
## wall's near face is `HitsTestPlace.WALL_NEAR` north.
const WALL_ALONG: float = 5.0
## A stand-in behind the wall, north of the wall station.
const BEHIND_WALL: float = 2.4
## The 1/60 s step of a 60 Hz frame.
const FRAME_60: float = 1.0 / 60.0
## Times and places: a float guard, not a design value.
const EPS: float = 0.001
## Supplied rolls: hero pick index 0, a solid quality roll, then harm.
const PICK_FIRST: int = 0
const QUALITY_SOLID: int = 50
## A frame cap that no shot here reaches (30 m at 20 m/s is 90 frames of 1/60 s).
const FRAMES_MAX: int = 200

var _place: HitsTestPlace
var _rig: HitsRig
var _writer: ClockWriter
var _issuer: RecordingStrikeIssuer
var _whiffs: Array[Strike] = []
var _whiff_places: Array[Vector3] = []
var _resolved: Array[BlowAccount] = []
## Game flow's step limit, from Game flow's knobs (ADR-0004: `max_world_step`).
var _step_limit: float


func before_each() -> void:
	_place = HitsTestPlace.new()
	_rig = HitsRig.new(true, HitsStrikes.tuning(), null, null, _place.query)
	_place.setup(_rig.registry, Log.new(_rig.log_sink))
	_rig.first_party(HERO_HEALTH)
	_rig.chance.ints.assign([PICK_FIRST, QUALITY_SOLID, HitsStrikes.HARM])
	_rig.next_frame()
	_writer = ClockWriter.new(_rig.clocks)
	_issuer = RecordingStrikeIssuer.new()
	_whiffs.clear()
	_whiff_places.clear()
	_resolved.clear()
	_step_limit = FlowFactory.tuning().max_world_step
	_rig.hits.whiffed.connect(_on_whiffed)
	_rig.hits.strike_resolved.connect(_on_resolved)


func after_each() -> void:
	_rig.release()
	_rig = null
	_place.free_all()
	_place = null


func _on_whiffed(blow: Strike) -> void:
	_whiffs.append(blow)
	_whiff_places.append(_rig.hits.whiff_place())


func _on_resolved(account: BlowAccount) -> void:
	_resolved.append(account)


func _party_at(feet: Vector3) -> void:
	_rig.registry.set_body(BearerId.party(), feet, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)


func _stand_in(number: int, feet: Vector3, health: int = STAND_IN_HEALTH) -> BearerId:
	var id: BearerId = BearerId.for_creature(number)
	_rig.registry.set_body(id, feet, HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	_rig.receivers.set_health(id, health)
	return id


static func _middle_of(feet: Vector3, height: float) -> Vector3:
	return feet + Vector3.UP * height * 0.5


## One frame of `dt` world seconds: clocks, then `early` (the frame's earlier steps), then shots.
func _frame(dt: float, early: Callable = Callable()) -> void:
	_writer.write(dt, dt, dt, 1.0, ClockView.Level.RUNNING, true)
	if early.is_valid():
		early.call()
	_rig.hits.step_shots(_rig.clocks)


## Looses `blow` in the first frame and runs frames of `dt` until the issuer is answered. Returns
## the world time flown when answered, measured from the start of the loosing frame; -1 if never.
func _fly(blow: Strike, dt: float) -> float:
	var loosed_at: float = _rig.clocks.world_time()
	_frame(dt, _rig.hits.strike.bind(blow))
	var frames: int = 1
	while _issuer.answers.is_empty() and frames < FRAMES_MAX:
		_frame(dt)
		frames += 1
	if _issuer.answers.is_empty():
		return -1.0
	return _rig.clocks.world_time() - loosed_at


## True when `expected` falls inside the step that ended at `landed` (rule 8: times on the world
## clock to within one step).
func _in_last_step(landed: float, expected: float, dt: float, message: String) -> bool:
	return assert_true(landed - dt < expected + EPS and expected <= landed + EPS,
			"%s: %.4f s lies in the step (%.4f, %.4f]" % [message, expected, landed - dt, landed])


# ---- AC-11 (rule 8): the landing time on the world clock ----

func _ac11_shot() -> Array:
	_party_at(HitsTestPlace.OPEN)
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD))
	var start: Vector3 = HitsTestPlace.at(HitsTestPlace.OPEN, 0.0, 0.0, SHOT_HEIGHT)
	var aim: Vector3 = _middle_of(HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD), HitsStrikes.STAND_IN_HEIGHT)
	return [wolf, HitsStrikes.shot(start, aim - start, _issuer, BearerId.hero(CORM))]


func test_ac11_a_shot_lands_on_the_stand_in_in_the_step_of_its_contact_at_60_hz() -> void:
	var made: Array = _ac11_shot()
	var landed: float = _fly(made[1], FRAME_60)

	assert_eq(_issuer.answers.size(), 1, "answered once, in w4_shots")
	assert_true(_issuer.answers[0].touched)
	assert_eq(_issuer.answers[0].hits[0].receiver.describe(), (made[0] as BearerId).describe())
	_in_last_step(landed, AC11_CONTACT_TIME, FRAME_60, "landed at 60 Hz")
	assert_eq(_whiffs.size(), 0)
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac11_the_same_landing_when_every_step_is_at_game_flows_step_limit() -> void:
	var made: Array = _ac11_shot()
	var landed: float = _fly(made[1], _step_limit)

	assert_eq(_issuer.answers.size(), 1)
	assert_eq(_issuer.answers[0].hits[0].receiver.describe(), (made[0] as BearerId).describe(),
			"the long step skips nothing")
	_in_last_step(landed, AC11_CONTACT_TIME, _step_limit, "landed at the step limit")


# ---- AC-12 (rule 8): what a shot passes, a wall, the range ----

func test_ac12_a_creatures_shot_passes_its_own_side_and_the_dead_and_resolves_on_the_party() -> void:
	_party_at(HitsTestPlace.OPEN)
	var a_feet: Vector3 = HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD)
	var a: BearerId = _stand_in(WOLF, a_feet)
	_stand_in(PUP, HitsTestPlace.at(HitsTestPlace.OPEN, BETWEEN))
	_stand_in(CARCASS, HitsTestPlace.at(HitsTestPlace.OPEN, BEYOND), 0)
	var start: Vector3 = _middle_of(a_feet, HitsStrikes.STAND_IN_HEIGHT)
	var aim: Vector3 = _middle_of(HitsTestPlace.OPEN, PARTY_HEIGHT)

	_fly(HitsStrikes.shot(start, aim - start, _issuer, a), _step_limit)

	assert_eq(_issuer.answers.size(), 1)
	assert_true(_issuer.answers[0].touched, "it reached the party")
	assert_eq(_issuer.answers[0].hits[0].receiver.kind, BearerId.Kind.HERO, "a hero took it (rule 14)")
	assert_eq(_whiffs.size(), 0)


func test_a_heros_shot_passes_a_dead_creature_of_a_side_it_harms() -> void:
	_party_at(HitsTestPlace.OPEN)
	var wolf: BearerId = _stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD))
	_stand_in(CARCASS, HitsTestPlace.at(HitsTestPlace.OPEN, BETWEEN), 0)
	var start: Vector3 = HitsTestPlace.at(HitsTestPlace.OPEN, 0.0, 0.0, SHOT_HEIGHT)

	_fly(HitsStrikes.shot(start, Vector3.FORWARD, _issuer, BearerId.hero(CORM)), _step_limit)

	assert_eq(_issuer.answers[0].hits[0].receiver.describe(), wolf.describe(), "the dead one is passed")


func test_ac12_a_wall_5_m_along_spends_the_shot_with_a_whiff_at_that_place() -> void:
	_stand_in(WOLF, HitsTestPlace.at(HitsTestPlace.WALL, BEHIND_WALL))
	var start: Vector3 = HitsTestPlace.at(HitsTestPlace.WALL, HitsTestPlace.WALL_NEAR - WALL_ALONG,
			0.0, SHOT_HEIGHT)

	# At the step limit the wall falls mid-step (0.25 s in the step from 0.2 s to 0.3 s), so the
	# place is taken by the contact fraction, not at the step's end.
	var landed: float = _fly(HitsStrikes.shot(start, Vector3.FORWARD, _issuer), _step_limit)

	assert_eq(_issuer.answers.size(), 1)
	assert_false(_issuer.answers[0].touched, "the stand-in behind the wall is not touched")
	assert_eq(_rig.receivers.harm_calls.size(), 0)
	assert_eq(_whiffs.size(), 1, "a whiff is announced")
	if _whiff_places.size() == 1:
		assert_almost_eq(_whiff_places[0].distance_to(start), WALL_ALONG, EPS, "spent 5 m along")
		assert_almost_eq(_whiff_places[0].z, HitsTestPlace.WALL.z - HitsTestPlace.WALL_NEAR, EPS,
				"at the wall's face")
	_in_last_step(landed, WALL_ALONG / HitsStrikes.SHOT_SPEED, _step_limit, "spent on the wall")


func test_ac12_a_shot_of_range_30_m_with_nothing_in_its_path_is_spent_at_30_m() -> void:
	_party_at(HitsTestPlace.OPEN)
	var start: Vector3 = HitsTestPlace.at(HitsTestPlace.OPEN, 0.0, 0.0, SHOT_HEIGHT)

	var landed: float = _fly(HitsStrikes.shot(start, Vector3.FORWARD, _issuer, BearerId.hero(CORM)),
			_step_limit)

	assert_eq(_issuer.answers.size(), 1)
	assert_false(_issuer.answers[0].touched)
	assert_eq(_whiffs.size(), 1)
	if _whiff_places.size() == 1:
		assert_almost_eq(_whiff_places[0].distance_to(start), HitsStrikes.SHOT_RANGE, EPS, "spent at 30 m")
	_in_last_step(landed, HitsStrikes.SHOT_RANGE / HitsStrikes.SHOT_SPEED, _step_limit, "spent at its range")


# ---- Rule 14: the last-Down shot ----

## A creature's shot at the party from `AHEAD` north, every hero frail, and every roll the direct
## blow's harm.
func _shot_at_frail_party() -> Strike:
	_rig.first_party(FRAIL_HEALTH)
	_rig.chance.ints.assign([HitsStrikes.HARM])
	_party_at(HitsTestPlace.OPEN)
	var a_feet: Vector3 = HitsTestPlace.at(HitsTestPlace.OPEN, AHEAD)
	var a: BearerId = _stand_in(WOLF, a_feet)
	var start: Vector3 = _middle_of(a_feet, HitsStrikes.STAND_IN_HEIGHT)
	var aim: Vector3 = _middle_of(HitsTestPlace.OPEN, PARTY_HEIGHT)
	return HitsStrikes.shot(start, aim - start, _issuer, a)


## The world's direct blow on `all` that puts every hero Down, issued with no issuer.
func _fell_every_hero() -> void:
	var blow: Strike = HitsStrikes.direct([BearerId.party()])
	blow.falls_on = Strike.FallsOn.ALL
	blow.rolls_quality = false
	_rig.hits.strike(blow)


## The frame (from 1) in which the shot at the party meets its body at the step limit.
func _party_contact_frame() -> int:
	var contact: float = AHEAD - HitsStrikes.PARTY_BODY_RADIUS - HitsStrikes.SHOT_RADIUS
	return ceili(contact / HitsStrikes.SHOT_SPEED / _step_limit)


func test_a_shot_arriving_in_the_frame_the_last_hero_went_down_touches_that_hero_for_0() -> void:
	var shot: Strike = _shot_at_frail_party()
	var contact_frame: int = _party_contact_frame()
	_frame(_step_limit, _rig.hits.strike.bind(shot))
	for frame: int in range(2, contact_frame):
		_frame(_step_limit)
	_rig.chance.ints.assign([HitsStrikes.HARM])
	var drawn: int = _rig.chance.ints_drawn

	_frame(_step_limit, _fell_every_hero)

	assert_eq(_rig.receivers.harm_calls.size(), BearerId.HERO_SLOTS, "the direct blow took all four")
	assert_eq(_issuer.answers.size(), 1, "the shot stopped at the party in that frame")
	if _issuer.answers.size() == 1:
		var answer: StrikeAnswer = _issuer.answers[0]
		assert_true(answer.touched, "touched, not a whiff")
		assert_eq(answer.hits.size(), 1)
		assert_eq(answer.hits[0].receiver.describe(), BearerId.hero(TOBIN).describe(),
				"the hero who went Down last: the highest slot of the one strike")
		assert_eq(answer.hits[0].harm_taken, 0)
		assert_eq(answer.hits[0].quality, HitResult.Quality.NONE)
		assert_false(answer.hits[0].staggered)
	assert_eq(_rig.chance.ints_drawn - drawn, BearerId.HERO_SLOTS, "four harm rolls; the shot drew none")
	assert_eq(_whiffs.size(), 0)


func test_from_the_next_frame_a_shot_flies_on_through_the_party() -> void:
	var shot: Strike = _shot_at_frail_party()
	var contact_frame: int = _party_contact_frame()
	_frame(_step_limit, _rig.hits.strike.bind(shot))
	for frame: int in range(2, contact_frame):
		_frame(_step_limit, _fell_every_hero if frame == contact_frame - 1 else Callable())
	_frame(_step_limit)

	assert_eq(_issuer.answers.size(), 0, "no hero Standing and none went Down this frame: it flies on")
	assert_eq(_rig.receivers.harm_calls.size(), BearerId.HERO_SLOTS, "only the direct blow harmed")
