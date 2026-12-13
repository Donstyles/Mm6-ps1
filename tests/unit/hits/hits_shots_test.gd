## Hits story 012 (TR-hits-004): a shot is swept each step of the world clock in `w4_shots`; what
## it will do is fixed when it is loosed (the striker's might, keenness and Fortune edge then, not
## when it lands), a striker that goes down while it flies does not stop it, and at most
## `max_shots` fly: one more is refused and reported and the others fly on (GDD rule 8; Edge Cases,
## "Shots"; AC-13, AC-15; ADR-0010 Decisions 10 and 11; ADR-0013 Decision 8; ADR-0004 Decision 2;
## ADR-0018 Decision 2).
##
## Driven by a real `FrameLoop` with `run_frames` over a `ManualClockSource`: a `w1_heroes` step
## looses the test's shots, `Hits.step_shots` is the `w4_shots` step. `FakeWorldQuery` answers the
## rays and counts them; the bodies are a real `MoverRegistry`'s.
extends "res://tests/support/test_case.gd"

## One frame at 60 a second, world Running at speed 1.
const FRAME: float = 1.0 / 60.0
const CORM: int = HitsRig.CORM
## The stand-in creature's number.
const WOLF: int = 1
## A second stand-in creature.
const PUP: int = 2
## AC-13: the striker's might when the shot leaves, and after.
const MIGHT_LOOSED: int = 4
const MIGHT_LATER: int = 10
## Formula 3's striker parts when the shot leaves, and after.
const KEENNESS_LOOSED: int = 5
const KEENNESS_LATER: int = 30
const EDGE_LOOSED: int = 1
const EDGE_LATER: int = 4
## A solid quality roll whatever the lean in these tests.
const ROLL_SOLID: int = 50
## The first of the Standing heroes (`FixedChance` answers the hero pick's index).
const PICK_FIRST: int = 0
## Enough health that nobody goes down.
const HEALTH: int = 1000
## The party's body height (Party movement and camera, rule 1).
const PARTY_HEIGHT: float = 1.8
## AC-11's layout: the stand-in 10 m ahead of the party, middle to middle, the shot from 0.9 m.
const WOLF_DISTANCE: float = 10.0
const SHOT_HEIGHT: float = 0.9
## Contact 10 - 0.35 - 0.1 = 9.55 m along the path: 0.4775 s at 20 m/s, met on the 29th step of
## 1/60 s (28 steps reach 9.33 m, 29 reach 9.67 m).
const CONTACT_STEPS: int = 29
## A shot of 30 m at 20 m/s is spent at its range after 1.5 s: the 90th step of 1/60 s.
const RANGE_STEPS: int = 90
## A wall 5 m along the path, 0.5 m thick.
const WALL_NEAR: float = 4.75
const WALL_FAR: float = 5.25
## GDD Tuning Knobs: `max_shots` at its starting value, and the bottom of its safe range.
const MAX_SHOTS: int = 64
const FEW_SHOTS: int = 16

var _rig: HitsRig
var _loop: FrameLoop
var _source: ManualClockSource
## Shots the `w1_heroes` step looses in the next frame.
var _to_loose: Array[Strike] = []
## The phase the loop is in, as the marker steps set it.
var _phase: StringName = &""
## The frame the loop is in, counted by the `w1_heroes` step from 1.
var _frame: int = 0
## For each answer, the phase and frame it came in, as `"w4_shots 29"`.
var _answered_at: PackedStringArray = PackedStringArray()
var _resolved: Array[BlowAccount] = []
var _whiffs: Array[Strike] = []


func before_each() -> void:
	super.before_each()
	_to_loose.clear()
	_answered_at.clear()
	_resolved.clear()
	_whiffs.clear()
	_phase = &""
	_frame = 0


func after_each() -> void:
	if _loop != null:
		_loop.free()
		_loop = null
	if _rig != null:
		_rig.release()
		_rig = null
	# The strikes held here carry issuers whose callbacks hold this test: let them go.
	_to_loose.clear()
	_whiffs.clear()
	_resolved.clear()
	super.after_each()


# Hits over the doubles, the party at the origin and the wolf WOLF_DISTANCE ahead (along -Z, a
# facing of 0), every hero and the wolf alive, and a loop with the shots' step in `w4_shots`.
func _build(tuning: HitsTuning = HitsStrikes.tuning()) -> void:
	_rig = HitsRig.new(true, tuning)
	_rig.first_party(HEALTH)
	_rig.registry.set_body(BearerId.party(), Vector3.ZERO, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)
	_rig.registry.set_body(BearerId.for_creature(WOLF), Vector3(0.0, 0.0, -WOLF_DISTANCE),
			HitsStrikes.STAND_IN_RADIUS, HitsStrikes.STAND_IN_HEIGHT)
	_rig.receivers.set_health(BearerId.for_creature(WOLF), HEALTH)
	_rig.receivers.set_side(BearerId.for_creature(WOLF), &"hostile")
	_rig.chance.ints.assign([HitsStrikes.HARM])
	_rig.hits.strike_resolved.connect(func(account: BlowAccount) -> void: _resolved.append(account))
	_rig.hits.whiffed.connect(func(blow: Strike) -> void: _whiffs.append(blow))
	_source = ManualClockSource.new(ClockWriter.new(_rig.clocks))
	_source.set_next(FRAME, FRAME)
	_loop = FrameLoop.new()
	_loop.setup(_rig.deferrer, _source, _rig.clocks, Log.new(_rig.log_sink), false)
	_loop.add_step(&"w1_heroes", _loose_step)
	_loop.add_step(&"w4_bodies", _mark.bind(&"w4_bodies"))
	_loop.add_step(&"w4_shots", _mark.bind(&"w4_shots"))
	_loop.add_step(&"w4_shots", _rig.hits.step_shots)
	_loop.add_step(&"w4_landings", _mark.bind(&"w4_landings"))
	scene_root.add_child(_loop)


func _loose_step(_clocks: ClockView) -> void:
	_frame += 1
	_phase = &"w1_heroes"
	for blow: Strike in _to_loose:
		_rig.hits.strike(blow)
	_to_loose.clear()


func _mark(_clocks: ClockView, phase: StringName) -> void:
	_phase = phase


# An issuer that records the phase and frame of each answer.
func _issuer() -> RecordingStrikeIssuer:
	var issuer: RecordingStrikeIssuer = RecordingStrikeIssuer.new()
	issuer.on_answered = func(_answer: StrikeAnswer) -> void:
		_answered_at.append("%s %d" % [_phase, _frame])
	return issuer


# Corm's shot from the party's middle at SHOT_HEIGHT, straight at the wolf's middle.
func _corm_shot(issuer: StrikeIssuer) -> Strike:
	var blow: Strike = HitsStrikes.shot(Vector3(0.0, SHOT_HEIGHT, 0.0), Vector3.FORWARD, issuer,
			BearerId.hero(CORM))
	blow.uses_might = true
	blow.rolls_quality = false
	return blow


func _harm_lines() -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	for call: Array in _rig.receivers.harm_calls:
		lines.append("%s %d %s" % [(call[0] as BearerId).describe(), call[1], call[2]])
	return lines


func test_ac13_a_shot_is_worked_out_with_the_might_it_was_loosed_with() -> void:
	_build()
	_rig.stats.set_stat(BearerId.hero(CORM), Hits.STAT_MIGHT, MIGHT_LOOSED)
	var issuer: RecordingStrikeIssuer = _issuer()
	_to_loose.append(_corm_shot(issuer))
	_loop.run_frames(1, FRAME)

	_rig.stats.set_stat(BearerId.hero(CORM), Hits.STAT_MIGHT, MIGHT_LATER)
	_loop.run_frames(CONTACT_STEPS, FRAME)

	var wolf: String = BearerId.for_creature(WOLF).describe()
	assert_eq(_harm_lines(), PackedStringArray(["%s %d shot" % [wolf, HitsStrikes.HARM + MIGHT_LOOSED]]))
	assert_eq(_resolved.size(), 1, "one strike resolved")
	if _resolved.size() == 1:
		assert_eq(_resolved[0].accounts[0].might_added, MIGHT_LOOSED, "the account adds 4, not 10")
		assert_eq(_resolved[0].shape, Strike.Shape.SHOT)
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac13_a_shot_flies_on_and_resolves_when_its_hero_striker_goes_down() -> void:
	_build()
	_rig.stats.set_stat(BearerId.hero(CORM), Hits.STAT_MIGHT, MIGHT_LOOSED)
	var issuer: RecordingStrikeIssuer = _issuer()
	_to_loose.append(_corm_shot(issuer))
	_loop.run_frames(1, FRAME)

	_rig.receivers.set_health(BearerId.hero(CORM), 0)
	_loop.run_frames(CONTACT_STEPS, FRAME)

	assert_eq(_resolved.size(), 1, "it still resolves")
	assert_eq(_rig.receivers.harm_calls.size(), 1, "the wolf takes the shot")
	assert_eq(issuer.answers.size(), 1, "the issuer is answered whether Corm stands or not")
	if issuer.answers.size() == 1:
		assert_true(issuer.answers[0].touched)
	assert_eq(_rig.faults(), PackedStringArray())


func test_ac13_a_creatures_shot_flies_on_after_it_dies_and_resolves_on_the_party() -> void:
	_build()
	var wolf: BearerId = BearerId.for_creature(WOLF)
	_rig.stats.set_stat(wolf, Hits.STAT_MIGHT, MIGHT_LOOSED)
	var issuer: RecordingStrikeIssuer = _issuer()
	# From the wolf's own middle toward the party: it never touches its own striker (rule 8).
	var blow: Strike = HitsStrikes.shot(Vector3(0.0, SHOT_HEIGHT, -WOLF_DISTANCE), Vector3.BACK,
			issuer, wolf)
	blow.uses_might = true
	blow.rolls_quality = false
	blow.side = &"hostile"
	_rig.chance.ints.assign([PICK_FIRST, HitsStrikes.HARM])
	_rig.stats.set_stat(BearerId.hero(HitsRig.ALDITH), Hits.STAT_ARMOUR, 0)
	_to_loose.append(blow)
	_loop.run_frames(1, FRAME)

	_rig.receivers.set_health(wolf, 0)
	_rig.registry.remove_body(wolf)
	_rig.stats.set_stat(wolf, Hits.STAT_MIGHT, MIGHT_LATER)
	_loop.run_frames(CONTACT_STEPS, FRAME)

	var hero: String = BearerId.hero(HitsRig.ALDITH).describe()
	assert_eq(_harm_lines(), PackedStringArray(["%s %d shot" % [hero, HitsStrikes.HARM + MIGHT_LOOSED]]),
			"Aldith, the first Standing hero, with the might the wolf left with")
	assert_eq(issuer.answers.size(), 1)
	assert_eq(_rig.faults(), PackedStringArray())


func test_keenness_and_the_fortune_edge_are_read_when_the_shot_leaves() -> void:
	_build()
	var corm: BearerId = BearerId.hero(CORM)
	_rig.stats.set_stat(corm, Hits.STAT_KEENNESS, KEENNESS_LOOSED)
	_rig.receivers.set_fortune_edge(corm, EDGE_LOOSED)
	var blow: Strike = _corm_shot(_issuer())
	blow.rolls_quality = true
	_rig.chance.ints.assign([ROLL_SOLID, HitsStrikes.HARM])
	_to_loose.append(blow)
	_loop.run_frames(1, FRAME)

	_rig.stats.set_stat(corm, Hits.STAT_KEENNESS, KEENNESS_LATER)
	_rig.receivers.set_fortune_edge(corm, EDGE_LATER)
	_loop.run_frames(CONTACT_STEPS, FRAME)

	assert_eq(_resolved.size(), 1)
	if _resolved.size() == 1:
		var account: HitAccount = _resolved[0].accounts[0]
		assert_eq(account.lean_keenness, KEENNESS_LOOSED, "keenness when it left")
		assert_eq(account.lean_fortune, HitsStrikes.tuning().fortune_lean * EDGE_LOOSED,
				"the Fortune edge when it left, the wolf's (0) when it arrived")


func test_a_shot_is_swept_once_a_step_and_answered_in_w4_shots_of_the_step_it_meets_the_receiver() -> void:
	_build()
	var issuer: RecordingStrikeIssuer = _issuer()
	_to_loose.append(_corm_shot(issuer))

	_loop.run_frames(CONTACT_STEPS - 1, FRAME)

	assert_eq(_resolved.size(), 0, "not met by step 28")
	assert_eq(_rig.world.rays, CONTACT_STEPS - 1, "one world ray a step")

	_loop.run_frames(1, FRAME)

	assert_eq(_answered_at, PackedStringArray(["w4_shots %d" % CONTACT_STEPS]))
	assert_eq(_rig.world.rays, CONTACT_STEPS, "one world ray a step")

	_loop.run_frames(CONTACT_STEPS, FRAME)

	assert_eq(_rig.world.rays, CONTACT_STEPS, "a resolved shot asks nothing more")
	assert_eq(issuer.answers.size(), 1, "answered once")


func test_a_shot_meeting_a_wall_first_is_spent_there_with_a_whiff() -> void:
	_build()
	_rig.world.add_box(AABB(Vector3(-2.0, -1.0, -WALL_FAR), Vector3(4.0, 4.0, WALL_FAR - WALL_NEAR)))
	var issuer: RecordingStrikeIssuer = _issuer()
	_to_loose.append(_corm_shot(issuer))

	_loop.run_frames(CONTACT_STEPS, FRAME)

	assert_eq(_rig.receivers.harm_calls.size(), 0, "the wolf behind the wall is not touched")
	assert_eq(_whiffs.size(), 1, "a whiff (rule 26)")
	assert_eq(issuer.answers.size(), 1)
	if issuer.answers.size() == 1:
		assert_false(issuer.answers[0].touched)


func test_ac15_a_65th_shot_is_refused_and_reported_and_the_64_fly_on() -> void:
	_build()
	var flying: RecordingStrikeIssuer = _issuer()
	var refused: RecordingStrikeIssuer = _issuer()
	for at: int in MAX_SHOTS:
		_to_loose.append(HitsStrikes.shot(Vector3(0.0, SHOT_HEIGHT, 0.0), Vector3.RIGHT, flying,
				BearerId.hero(CORM)))
	_loop.run_frames(1, FRAME)
	assert_eq(_rig.world.rays, MAX_SHOTS, "the 64 each swept once")

	_to_loose.append(HitsStrikes.shot(Vector3(0.0, SHOT_HEIGHT, 0.0), Vector3.RIGHT, refused,
			BearerId.hero(CORM)))
	_loop.run_frames(1, FRAME)

	var faults: PackedStringArray = _rig.faults()
	assert_eq(faults.size(), 1, "refused and reported once: %s" % faults)
	if faults.size() == 1:
		assert_true(faults[0].contains(String(Hits.FAULT_TOO_MANY_SHOTS)), faults[0])
	assert_eq(_rig.world.rays, MAX_SHOTS * 2, "the 64 fly on; the 65th is not swept")

	_loop.run_frames(RANGE_STEPS - 2, FRAME)

	assert_eq(flying.answers.size(), MAX_SHOTS, "all 64 spent at their range")
	assert_eq(_whiffs.size(), MAX_SHOTS, "each with a whiff")
	assert_eq(refused.answers.size(), 0, "the 65th is told nothing")
	assert_eq(_rig.world.rays, MAX_SHOTS * RANGE_STEPS, "64 swept on each of 90 steps")


func test_a_shot_is_taken_again_once_the_others_are_spent() -> void:
	_build()
	var issuer: RecordingStrikeIssuer = _issuer()
	for at: int in MAX_SHOTS:
		_to_loose.append(HitsStrikes.shot(Vector3(0.0, SHOT_HEIGHT, 0.0), Vector3.RIGHT, issuer,
				BearerId.hero(CORM)))
	_loop.run_frames(RANGE_STEPS, FRAME)

	_to_loose.append(_corm_shot(issuer))
	_loop.run_frames(CONTACT_STEPS, FRAME)

	assert_eq(_rig.faults(), PackedStringArray(), "none in flight is removed; the space came free")
	assert_eq(_resolved.size(), 1)


func test_max_shots_is_read_from_the_knob() -> void:
	_build(HitsStrikes.tuning({"max_shots": FEW_SHOTS}))
	var issuer: RecordingStrikeIssuer = _issuer()
	for at: int in FEW_SHOTS + 1:
		_to_loose.append(HitsStrikes.shot(Vector3(0.0, SHOT_HEIGHT, 0.0), Vector3.RIGHT, issuer,
				BearerId.hero(CORM)))

	_loop.run_frames(1, FRAME)

	assert_eq(_rig.faults().size(), 1, str(_rig.faults()))
	assert_eq(_rig.world.rays, FEW_SHOTS)


func test_a_shot_in_flight_handed_again_in_a_later_frame_is_refused_as_reused() -> void:
	_build()
	var blow: Strike = _corm_shot(_issuer())
	_to_loose.append(blow)
	_loop.run_frames(2, FRAME)

	_to_loose.append(blow)
	_loop.run_frames(1, FRAME)

	var faults: PackedStringArray = _rig.faults()
	assert_eq(faults.size(), 1, str(faults))
	if faults.size() == 1:
		assert_true(faults[0].contains(String(Hits.FAULT_STRIKE_REUSED)), faults[0])
	assert_eq(_rig.world.rays, 3, "one shot flies, swept once a step")


func test_a_shot_with_no_direction_speed_or_range_is_refused() -> void:
	_build()
	var no_direction: Strike = _corm_shot(null)
	no_direction.direction = Vector3.ZERO
	var no_speed: Strike = _corm_shot(null)
	no_speed.speed = 0.0
	var no_range: Strike = _corm_shot(null)
	no_range.shot_range = -1.0
	_to_loose.assign([no_direction, no_speed, no_range])

	_loop.run_frames(CONTACT_STEPS, FRAME)

	var faults: PackedStringArray = _rig.faults()
	assert_eq(faults.size(), 3, str(faults))
	for fault: String in faults:
		assert_true(fault.contains(String(HitsRules.FAULT_SHOT_PATH)), fault)
	assert_eq(_rig.world.rays, 0, "none flies")


func test_a_shot_steps_on_the_world_step_it_reads() -> void:
	_build()
	var issuer: RecordingStrikeIssuer = _issuer()
	_to_loose.append(_corm_shot(issuer))
	# Twice the frame's world step: met on step 15 (15 x 1/30 s x 20 m/s = 10 m >= 9.55 m).
	_source.set_next(FRAME * 2.0, FRAME * 2.0)

	_loop.run_frames(15, FRAME)

	assert_eq(_answered_at, PackedStringArray(["w4_shots 15"]))
