## Hits story 034 (TR-hits-021): in the busiest frame Hits asks at most 512 sight rays and 64 shot
## path tests, and adds no node (GDD rule 11; AC-47; ADR-0013 Decisions 4 and 10: counts block now,
## a blocking suite asserts work done and never time taken; ADR-0010 Decision 10: one world ray plus
## one `bodies_along` per shot per step).
##
## The counting is `FakeWorldQuery`'s: every `ray` is counted, and the test reads the count between
## the phases of one real `FrameLoop` frame, so the strikes' sight rays (W1) and the shots' path rays
## (`w4_shots`) are told apart. Receivers are placed so every strike and receiver pair passes
## distance, angle and height (the story's second option), which makes the counts the most AC-47
## allows. A shot's path test is its one world ray; its `bodies_along` is the registry's arithmetic,
## not an engine query. Nodes are counted with `SceneTree.get_node_count()` before and after the frame.
extends "res://tests/support/test_case.gd"

## AC-47: 16 receivers, the party counted as one, so 15 stand-in creatures.
const CREATURES: int = 15
const RECEIVERS: int = CREATURES + 1
## AC-47: 32 instant strikes in the frame and 64 shots in flight.
const STRIKES: int = 32
const SHOTS: int = 64
## AC-47's ceilings.
const MOST_SIGHT_RAYS: int = 512
const MOST_PATH_TESTS: int = 64
## Health enough that no strike here puts anyone down.
const HEALTH: int = 100000
## The party body's height, metres.
const PARTY_HEIGHT: float = 1.8
## One world step, seconds (60 Hz).
const STEP: float = 1.0 / 60.0
## Where the creatures stand: inside a reach from the party facing -Z (gap 0.25 m, angle 0).
const CREATURE_FEET: Vector3 = Vector3(0.0, 0.0, -1.0)
## A burst centre above every body (so each costs a sight ray, rule 11) and its radius, which
## takes in all 16 bodies by formula 9.
const BURST_CENTRE: Vector3 = Vector3(0.0, 3.0, -0.5)
const BURST_RADIUS: float = 5.0
## Where the shots fly: far from every body and every scripted shape, so each flies the whole step.
const SHOT_START: Vector3 = Vector3(100.0, 1.0, 100.0)

var _rig: HitsRig
var _loop: FrameLoop
var _creatures: Array[BearerId] = []
var _strikes_for_frame: Array[Strike] = []
## `world.rays` read at the end of W1 (after the strikes), before `w4_shots` and after it.
var _rays_at_start: int = -1
var _rays_after_strikes: int = -1
var _rays_before_shots: int = -1
var _rays_after_shots: int = -1


func before_each() -> void:
	super()
	_rig = HitsRig.new()
	_rig.first_party(HEALTH)
	_rig.registry.set_body(BearerId.party(), Vector3.ZERO, HitsStrikes.PARTY_BODY_RADIUS, PARTY_HEIGHT)
	_creatures.clear()
	for number: int in range(1, CREATURES + 1):
		var creature: BearerId = BearerId.for_creature(number)
		_creatures.append(creature)
		_rig.registry.set_body(creature, CREATURE_FEET, HitsStrikes.STAND_IN_RADIUS,
				HitsStrikes.STAND_IN_HEIGHT)
		_rig.receivers.set_health(creature, HEALTH)
		_rig.receivers.set_side(creature, HitsStrikes.SIDE_HOSTILE)
	_strikes_for_frame.clear()


func after_each() -> void:
	_rig.release()
	_rig = null
	if _loop != null:
		_loop.free()
		_loop = null
	super()


func _most() -> int:
	return HitsStrikes.tuning().max_targets_limit


# A burst from the world over all 16 bodies, taking the most it may.
func _burst() -> Strike:
	var blow: Strike = HitsStrikes.burst(BURST_CENTRE, BURST_RADIUS)
	blow.rolls_quality = false
	blow.most_receivers = _most()
	return blow


# A hero's reach from the party facing -Z over the 15 creatures, taking the most it may.
func _reach() -> Strike:
	var blow: Strike = HitsStrikes.reach()
	blow.striker = BearerId.hero(HitsRig.ALDITH)
	blow.feet = Vector3.ZERO
	blow.facing = 0.0
	blow.rolls_quality = false
	blow.most_receivers = _most()
	return blow


# The 64 shots, loosed from the world in the frame before F; none meets anything in F.
func _loose_shots() -> void:
	for at: int in SHOTS:
		var blow: Strike = HitsStrikes.shot(SHOT_START + Vector3.UP * float(at), Vector3.RIGHT)
		blow.rolls_quality = false
		_rig.hits.strike(blow)


func _issue_strikes(_clocks: ClockView) -> void:
	_rays_at_start = _rig.world.rays
	for blow: Strike in _strikes_for_frame:
		_rig.hits.strike(_rig.stand_striker(blow))
	_rays_after_strikes = _rig.world.rays


func _before_shots(_clocks: ClockView) -> void:
	_rays_before_shots = _rig.world.rays


func _after_shots(_clocks: ClockView) -> void:
	_rays_after_shots = _rig.world.rays


# Frame F on a real FrameLoop (not in the tree): the strikes in W1, the shots' step in `w4_shots`,
# the landings' step, the rays read between. Answers the nodes the tree gained in F.
func _run_frame_f() -> int:
	var source: ManualClockSource = ManualClockSource.new(ClockWriter.new(_rig.clocks))
	source.set_next(STEP, STEP)
	_loop = FrameLoop.new()
	_loop.setup(_rig.deferrer, source, _rig.clocks, Log.new(_rig.log_sink), false)
	_loop.add_step(&"w1_heroes", _issue_strikes)
	_loop.add_step(&"w4_bodies", _before_shots)
	_loop.add_step(&"w4_shots", _rig.hits.step_shots)
	_loop.add_step(&"w4_landings", _after_shots)
	_loop.add_step(&"w4_landings", _rig.hits.charge_landings)
	var tree: SceneTree = scene_root.get_tree()
	var nodes_before: int = tree.get_node_count()
	_loop.run_frames(1, STEP)
	return tree.get_node_count() - nodes_before


func _sight_rays() -> int:
	return _rays_after_strikes - _rays_at_start


func _path_tests() -> int:
	return _rays_after_shots - _rays_before_shots


# ---- AC-47: the busiest frame ----

func test_ac47_32_bursts_over_16_receivers_and_64_shots_ask_512_sight_rays_and_64_path_tests() -> void:
	assert_eq(HitsStrikes.tuning().max_shots, SHOTS, "the data allows 64 shots in flight")
	_loose_shots()
	assert_eq(_rig.faults().size(), 0, "all 64 shots are in flight")
	_rig.next_frame()
	for at: int in STRIKES:
		_strikes_for_frame.append(_burst())
	var nodes_added: int = _run_frame_f()
	assert_eq(_rig.faults().size(), 0, "every strike was taken")
	assert_eq(_sight_rays(), STRIKES * RECEIVERS, "one sight ray for each strike and receiver that passed")
	assert_le(_sight_rays(), MOST_SIGHT_RAYS, "no more than 512 sight rays")
	assert_eq(_rays_before_shots, _rays_after_strikes, "nothing between the strikes and the shots asks")
	assert_eq(_path_tests(), SHOTS, "one path test for each shot in the step")
	assert_le(_path_tests(), MOST_PATH_TESTS, "no more than 64 path tests")
	assert_eq(nodes_added, 0, "no node added to the tree in the frame")


func test_ac47_reaches_and_bursts_mixed_ask_one_ray_per_passing_pair() -> void:
	_loose_shots()
	_rig.next_frame()
	for at: int in STRIKES / 2:
		_strikes_for_frame.append(_reach())
		_strikes_for_frame.append(_burst())
	var nodes_added: int = _run_frame_f()
	assert_eq(_rig.faults().size(), 0, "every strike was taken")
	# A hero's reach never touches its own body, the party (rule 3): 15 pairs pass; a burst, 16.
	var expected: int = (STRIKES / 2) * CREATURES + (STRIKES / 2) * RECEIVERS
	assert_eq(_sight_rays(), expected, "one sight ray for each strike and receiver that passed")
	assert_le(_sight_rays(), MOST_SIGHT_RAYS, "no more than 512 sight rays")
	assert_eq(_path_tests(), SHOTS, "one path test for each shot in the step")
	assert_eq(nodes_added, 0, "no node added to the tree in the frame")


# ---- Rule 11: only a pair that passed distance, angle and height costs a ray ----

func test_a_reach_asks_no_ray_for_a_body_out_of_range_behind_or_above_the_band() -> void:
	var near: BearerId = _creatures[0]
	# Every other creature moved where it fails one test but is still asked of the registry.
	var behind: Vector3 = Vector3(0.0, 0.0, 1.0)
	var too_far: Vector3 = Vector3(0.0, 0.0, -3.5)
	var above: Vector3 = Vector3(0.0, 3.0, -1.0)
	var places: Array[Vector3] = [behind, too_far, above]
	for at: int in range(1, _creatures.size()):
		_rig.registry.set_body(_creatures[at], places[at % places.size()], HitsStrikes.STAND_IN_RADIUS,
				HitsStrikes.STAND_IN_HEIGHT)
	_rig.next_frame()
	var before: int = _rig.world.rays
	_rig.hits.strike(_rig.stand_striker(_reach()))
	assert_eq(_rig.world.rays - before, 1, "one ray, for the one creature that passed")
	assert_eq(_rig.receivers.harm_calls.size(), 1, "and it is the one harmed")
	if _rig.receivers.harm_calls.size() == 1:
		assert_true((_rig.receivers.harm_calls[0][0] as BearerId).equals(near), "the near creature")


func test_a_burst_asks_no_ray_for_a_body_out_of_its_radius_or_holding_its_centre() -> void:
	var centre: Vector3 = Vector3(10.0, 3.0, 10.0)
	var radius: float = 1.5
	# In: 1.4 m below the centre. Out: 2.15 m from it on the flat. Holding it: its body spans y 2.0
	# to 3.6, so the centre is inside and no ray is asked (rule 11).
	_rig.registry.set_body(_creatures[0], centre + Vector3(0.0, -3.0, 0.0), HitsStrikes.STAND_IN_RADIUS,
			HitsStrikes.STAND_IN_HEIGHT)
	_rig.registry.set_body(_creatures[1], centre + Vector3(0.0, -3.0, 2.5), HitsStrikes.STAND_IN_RADIUS,
			HitsStrikes.STAND_IN_HEIGHT)
	_rig.registry.set_body(_creatures[2], centre + Vector3(0.0, -1.0, 0.0), HitsStrikes.STAND_IN_RADIUS,
			HitsStrikes.STAND_IN_HEIGHT)
	for at: int in range(3, _creatures.size()):
		_rig.registry.remove_body(_creatures[at])
	_rig.next_frame()
	var blow: Strike = HitsStrikes.burst(centre, radius)
	blow.rolls_quality = false
	blow.most_receivers = _most()
	var before: int = _rig.world.rays
	_rig.hits.strike(blow)
	assert_eq(_rig.world.rays - before, 1, "one ray: the body in range; none out of it or holding the centre")
	assert_eq(_rig.receivers.harm_calls.size(), 2, "both bodies in range are harmed")
