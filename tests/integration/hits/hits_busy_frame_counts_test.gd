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
##
## Story 037 (story 035 ruling 3): the frame is built by `HitsBusyFrame` over the fake world and the
## recording doubles, the one setup this suite shares with story 035's timing; the assertions are
## story 034's.
extends "res://tests/support/test_case.gd"

## AC-47's ceilings.
const MOST_SIGHT_RAYS: int = 512
const MOST_PATH_TESTS: int = 64

var _frame: HitsBusyFrame
var _rig: HitsRig
var _creatures: Array[BearerId] = []


func before_each() -> void:
	super()
	_frame = HitsBusyFrame.new()
	_rig = _frame.rig
	_creatures = _frame.creatures


func after_each() -> void:
	_frame.free_all()
	_frame = null
	_rig = null
	_creatures = []
	super()


# Frame F on a real FrameLoop (not in the tree): the strikes in W1, the shots' step in `w4_shots`,
# the landings' step, the rays read between. Answers the nodes the tree gained in F.
func _run_frame_f() -> int:
	return _frame.run_frame(scene_root.get_tree())


# ---- AC-47: the busiest frame ----

func test_ac47_32_bursts_over_16_receivers_and_64_shots_ask_512_sight_rays_and_64_path_tests() -> void:
	assert_eq(HitsStrikes.tuning().max_shots, HitsBusyFrame.SHOTS, "the data allows 64 shots in flight")
	_frame.loose_shots()
	assert_eq(_rig.faults().size(), 0, "all 64 shots are in flight")
	_rig.next_frame()
	for at: int in HitsBusyFrame.STRIKES:
		_frame.strikes_for_frame.append(_frame.burst())
	var nodes_added: int = _run_frame_f()
	assert_eq(_rig.faults().size(), 0, "every strike was taken")
	assert_eq(_frame.sight_rays(), HitsBusyFrame.STRIKES * HitsBusyFrame.RECEIVERS,
			"one sight ray for each strike and receiver that passed")
	assert_le(_frame.sight_rays(), MOST_SIGHT_RAYS, "no more than 512 sight rays")
	assert_eq(_frame.rays_between(), 0, "nothing between the strikes and the shots asks")
	assert_eq(_frame.path_tests(), HitsBusyFrame.SHOTS, "one path test for each shot in the step")
	assert_le(_frame.path_tests(), MOST_PATH_TESTS, "no more than 64 path tests")
	assert_eq(nodes_added, 0, "no node added to the tree in the frame")


func test_ac47_reaches_and_bursts_mixed_ask_one_ray_per_passing_pair() -> void:
	_frame.loose_shots()
	_rig.next_frame()
	for at: int in HitsBusyFrame.STRIKES / 2:
		_frame.strikes_for_frame.append(_frame.reach())
		_frame.strikes_for_frame.append(_frame.burst())
	var nodes_added: int = _run_frame_f()
	assert_eq(_rig.faults().size(), 0, "every strike was taken")
	# A hero's reach never touches its own body, the party (rule 3): 15 pairs pass; a burst, 16.
	var expected: int = (HitsBusyFrame.STRIKES / 2) * HitsBusyFrame.CREATURES \
			+ (HitsBusyFrame.STRIKES / 2) * HitsBusyFrame.RECEIVERS
	assert_eq(_frame.sight_rays(), expected, "one sight ray for each strike and receiver that passed")
	assert_le(_frame.sight_rays(), MOST_SIGHT_RAYS, "no more than 512 sight rays")
	assert_eq(_frame.path_tests(), HitsBusyFrame.SHOTS, "one path test for each shot in the step")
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
	_rig.hits.strike(_rig.stand_striker(_frame.reach()))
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
	blow.most_receivers = _frame.most()
	var before: int = _rig.world.rays
	_rig.hits.strike(blow)
	assert_eq(_rig.world.rays - before, 1, "one ray: the body in range; none out of it or holding the centre")
	assert_eq(_rig.receivers.harm_calls.size(), 2, "both bodies in range are harmed")
