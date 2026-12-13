## Hits' busiest frame (GDD AC-47; TR-hits-021), the one setup shared by story 034's counting suite
## (`tests/integration/hits/hits_busy_frame_counts_test.gd`) and story 035's advisory timing
## (`tests/perf/hits/hits_busy_frame_time_perf.gd`, AC-47a). 16 receivers (the party counted as one,
## so 15 stand-in creatures), 32 instant strikes issued in one frame and 64 shots in flight, run on a
## real `FrameLoop` frame (not in the tree): the strikes in `w1_heroes`, the shots' step in
## `w4_shots`, the landings' step in `w4_landings`, the world's rays read between the phases so the
## strikes' sight rays and the shots' path rays are told apart.
##
## Receivers stand where every strike and receiver pair passes distance, angle and height (story
## 034's second option), which makes the counts the most AC-47 allows. The world is the rig's
## `FakeWorldQuery`, or with `in_place` a `HitsTestPlace`'s real `PhysicsWorldQuery` on its open
## floor, whose rays are the engine's (the timing's choice: a timed ray must cost what play's does),
## and with `quiet` over doubles that record no call as text.
##
## Usage (the timing; the counting suite builds its frame strike by strike):
## [codeblock]
## var frame: HitsBusyFrame = HitsBusyFrame.new(true, true)
## frame.build_loop(timer)       # timer may be null
## frame.prepare_sample()        # untimed: spend old shots, refill health, loose 64, fill 32 bursts
## frame.run_frame(null)         # the frame; is_the_busiest() says it was AC-47's
## frame.free_all()
## [/codeblock]
class_name HitsBusyFrame
extends RefCounted

## AC-47: 16 receivers, the party counted as one, so 15 stand-in creatures.
const CREATURES: int = 15
## AC-47's receivers.
const RECEIVERS: int = CREATURES + 1
## AC-47: 32 instant strikes in the frame.
const STRIKES: int = 32
## AC-47: 64 shots in flight.
const SHOTS: int = 64
## Health enough that no strike here puts anyone down; `prepare_sample` gives it again.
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
## The burst's radius, metres.
const BURST_RADIUS: float = 5.0
## Where the shots fly: far from every body and every scripted shape, so each flies the whole step.
const SHOT_START: Vector3 = Vector3(100.0, 1.0, 100.0)
## The probe steps' method names, the steps that only read the ray count (never timed as Hits').
const PROBES: Array[StringName] = [&"_before_shots", &"_after_shots"]

## The Hits rig the frame runs on.
var rig: HitsRig
## The test place when built `in_place`; null over the fake world.
var place: HitsTestPlace
## The 15 stand-in creatures, numbers 1 to 15.
var creatures: Array[BearerId] = []
## The strikes `issue_strikes` hands Hits in W1, in order.
var strikes_for_frame: Array[Strike] = []
## The frame's loop, after `build_loop`; freed by `free_all`.
var loop: FrameLoop

var _source: ManualClockSource
## The world's ray count at the start of W1, at its end, before `w4_shots` and after it.
var _rays_at_start: int = -1
var _rays_after_strikes: int = -1
var _rays_before_shots: int = -1
var _rays_after_shots: int = -1
## Harm calls before the frame ran.
var _harms_before: int = 0


## Builds the rig, the party at the origin facing -Z and the 15 creatures. `in_place`: Hits asks a
## `HitsTestPlace`'s real world query in place of the rig's `FakeWorldQuery`. `quiet`: the rig's
## receivers and stats are `QuietReceivers` and `QuietPartyStats`, which record no call as text, so
## a timing measures Hits and not the recording doubles.
func _init(in_place: bool = false, quiet: bool = false) -> void:
	var router: RecordingReceivers = QuietReceivers.new() if quiet else null
	var party_stats: FakePartyStats = QuietPartyStats.new() if quiet else null
	var world_query: WorldQuery = null
	if in_place:
		place = HitsTestPlace.new()
		world_query = place.query
	rig = HitsRig.new(true, HitsStrikes.tuning(), null, null, world_query, router, party_stats)
	if place != null:
		place.setup(rig.registry, Log.new(rig.log_sink))
	rig.first_party(HEALTH)
	rig.registry.set_body(BearerId.party(), Vector3.ZERO, HitsStrikes.PARTY_BODY_RADIUS,
			PARTY_HEIGHT)
	for number: int in range(1, CREATURES + 1):
		var creature: BearerId = BearerId.for_creature(number)
		creatures.append(creature)
		rig.registry.set_body(creature, CREATURE_FEET, HitsStrikes.STAND_IN_RADIUS,
				HitsStrikes.STAND_IN_HEIGHT)
		rig.receivers.set_health(creature, HEALTH)
		rig.receivers.set_side(creature, HitsStrikes.SIDE_HOSTILE)


## The most receivers a strike may take (`max_targets_limit`).
func most() -> int:
	return HitsStrikes.tuning().max_targets_limit


## A burst from the world over all 16 bodies, taking the most it may.
func burst() -> Strike:
	var blow: Strike = HitsStrikes.burst(BURST_CENTRE, BURST_RADIUS)
	blow.rolls_quality = false
	blow.most_receivers = most()
	return blow


## A hero's reach from the party facing -Z over the 15 creatures, taking the most it may.
func reach() -> Strike:
	var blow: Strike = HitsStrikes.reach()
	blow.striker = BearerId.hero(HitsRig.ALDITH)
	blow.feet = Vector3.ZERO
	blow.facing = 0.0
	blow.rolls_quality = false
	blow.most_receivers = most()
	return blow


## The 64 shots, loosed from the world in the frame before the busy one; none meets anything in it.
func loose_shots() -> void:
	for at: int in SHOTS:
		var blow: Strike = HitsStrikes.shot(SHOT_START + Vector3.UP * float(at), Vector3.RIGHT)
		blow.rolls_quality = false
		rig.hits.strike(blow)


## Makes the frame's loop over the rig's clocks and deferrer, with `timer` (null for none) told
## every step's label and switched on. Call once, before the first `run_frame`.
func build_loop(timer: FrameTimer) -> void:
	_source = ManualClockSource.new(ClockWriter.new(rig.clocks))
	loop = FrameLoop.new()
	loop.setup(rig.deferrer, _source, rig.clocks, Log.new(rig.log_sink), false, timer)
	loop.add_step(&"w1_heroes", issue_strikes)
	loop.add_step(&"w4_bodies", _before_shots)
	loop.add_step(&"w4_shots", rig.hits.step_shots)
	loop.add_step(&"w4_landings", _after_shots)
	loop.add_step(&"w4_landings", rig.hits.charge_landings)
	if timer != null:
		timer.set_step_labels(loop.step_labels())
		timer.set_enabled(true)


## Readies one sample of the busiest frame, all outside the frame: spends every shot still in
## flight (Hits' answer to `party_ready`, deferred in `f0_modes` as a load's would be, then
## drained), gives every receiver `HEALTH` again, clears the harm record, looses 64 shots, moves
## the clocks on one frame and fills the frame with 32 bursts.
func prepare_sample() -> void:
	rig.deferrer.enter_phase(&"f0_modes")
	rig.hits._on_party_ready()
	rig.deferrer.drain()
	for slot: int in BearerId.HERO_SLOTS:
		rig.receivers.set_health(BearerId.hero(slot), HEALTH)
	for creature: BearerId in creatures:
		rig.receivers.set_health(creature, HEALTH)
	rig.receivers.harm_calls.clear()
	rig.receivers.calls.clear()
	loose_shots()
	rig.next_frame()
	strikes_for_frame.clear()
	for at: int in STRIKES:
		strikes_for_frame.append(burst())


## Runs the busy frame on the loop (`build_loop` first). Answers the nodes `tree` gained in it
## (0 when `tree` is null, which the timing passes: counting nodes is not Hits' work).
func run_frame(tree: SceneTree) -> int:
	if loop == null:
		build_loop(null)
	_harms_before = rig.receivers.harm_calls.size()
	_source.set_next(STEP, STEP)
	var nodes_before: int = tree.get_node_count() if tree != null else 0
	loop.run_frames(1, STEP)
	return tree.get_node_count() - nodes_before if tree != null else 0


## The W1 step: hands Hits every strike of the frame, in order, each with a living striker, and
## reads the world's ray count before and after. Public so its step label is stable.
func issue_strikes(_clocks: ClockView) -> void:
	_rays_at_start = rays()
	for blow: Strike in strikes_for_frame:
		rig.hits.strike(rig.stand_striker(blow))
	_rays_after_strikes = rays()


## The world's ray count so far: the fake's `rays`, or the place's engine `ray_queries`.
func rays() -> int:
	return place.query.ray_queries if place != null else rig.world.rays


## Sight rays the frame's strikes asked.
func sight_rays() -> int:
	return _rays_after_strikes - _rays_at_start


## Path rays the frame's shots' step asked.
func path_tests() -> int:
	return _rays_after_shots - _rays_before_shots


## Rays asked between the strikes and the shots' step (none, in this frame).
func rays_between() -> int:
	return _rays_before_shots - _rays_after_strikes


## Harm calls made in the last frame run.
func harms() -> int:
	return rig.receivers.harm_calls.size() - _harms_before


## Receivers at 0 health, heroes and creatures.
func downs() -> int:
	var down: int = 0
	for slot: int in BearerId.HERO_SLOTS:
		if rig.receivers.health_of(BearerId.hero(slot)) <= 0:
			down += 1
	for creature: BearerId in creatures:
		if rig.receivers.health_of(creature) <= 0:
			down += 1
	return down


## The harm calls AC-47's frame makes: each of the 32 bursts touches all 16 bodies and harms the
## nearest `most()` of them (rule 13).
func busiest_harms() -> int:
	return STRIKES * mini(most(), RECEIVERS)


## True when the last frame run was AC-47's whole frame as `prepare_sample` builds it: no fault,
## one sight ray for each of 32 strikes and 16 receivers, each strike harming the most it may,
## nothing asked between, and one path ray for each of the 64 shots.
func is_the_busiest() -> bool:
	return rig.faults().is_empty() and sight_rays() == STRIKES * RECEIVERS \
			and harms() == busiest_harms() and rays_between() == 0 and path_tests() == SHOTS


## Indices into `loop.step_labels()` of the steps that are Hits' work in this frame: the strikes'
## step, `step_shots` and `charge_landings`; never a probe. Empty before `build_loop`.
func hits_step_slots() -> PackedInt32Array:
	var slots: PackedInt32Array = PackedInt32Array()
	if loop == null:
		return slots
	var labels: PackedStringArray = loop.step_labels()
	for i: int in labels.size():
		var method: StringName = StringName(labels[i].get_slice(".", 1))
		if not PROBES.has(method):
			slots.append(i)
	return slots


## Frees the loop, cuts the rig's connections and frees the place's bodies, shapes and world.
func free_all() -> void:
	if loop != null:
		loop.free()
		loop = null
	rig.release()
	if place != null:
		place.free_all()
		place = null


func _before_shots(_clocks: ClockView) -> void:
	_rays_before_shots = rays()


func _after_shots(_clocks: ClockView) -> void:
	_rays_after_shots = rays()
