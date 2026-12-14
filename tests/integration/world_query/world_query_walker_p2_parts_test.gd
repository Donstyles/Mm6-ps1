## World queries story 027: ADR-0010 probe P2 and Validations 5 and 7 on a real space (Decision 6).
## Parts are server static bodies on layer 2 of a `ScratchSpace`, moved only through the one
## `PartMover` (`body_set_state` in the same call) by a scripted parts' owner
## (`WalkerScenes.PartsOwner`); each frame follows Decision 6's order in `w4_bodies`: the owner
## moves its parts, the party's `CylinderWalker` steps over `PhysicsWorldQuery`, each creature is
## pushed (`push_by_part`) in bearer order, the owner settles the parts reported blocked (put back
## to `frame_start_xform` and stopped). At steps of 1/60 and 0.1 s: the party rides a lift up, held
## and down, and a sliding, turning platform, within 0.0001 m every frame; a lift into a roof, a
## block into a wall and two parts at once (in `part_id` order) are reported and put back; a door
## closing on a creature pushes it clear or, with no room, is reported and put back, as is a lift
## rising under one and a door closing on a creature against the party; no frame ends with a body
## inside a part; frames where no part moved cost the creature push 0 queries; every scene run
## twice gives identical logs. Each run frees its space.
extends "res://tests/support/test_case.gd"

## The story's step lengths.
const STEPS: Array[float] = [1.0 / 60.0, 0.1]
## Carried and on-top figures are compared to a tenth of a millimetre (the criterion).
const TOLERANCE: float = 0.0001
## P2's lift: up 3 m at 6 m/s, held 0.5 s, then down at 6 m/s; the run lasts `LIFT_TIME`.
const LIFT_SPEED: float = 6.0
const LIFT_RISE: float = 3.0
const LIFT_HOLD: float = 0.5
const LIFT_TIME: float = 2.0
## P2's platform: slides 6 m along +x and turns 90 degrees over `PLATFORM_MOVE` s.
const PLATFORM_SLIDE: float = 6.0
const PLATFORM_MOVE: float = 2.0
const PLATFORM_TIME: float = 2.2
## Where the party stands on a lift or platform (part frame, the part at the identity).
const ON_PART: Vector3 = Vector3(0.5, 0.0, 0.3)
const ON_PLATFORM: Vector3 = Vector3(2.0, 0.0, 1.0)
## The roof's underside over the lift.
const ROOF: float = 2.5
const ROOF_TIME: float = 1.0
## The block's speed, the wall's face and the party's place between them.
const BLOCK_SPEED: float = 3.0
const BLOCK_WALL: float = 3.0
const BLOCK_PARTY: Vector3 = Vector3(2.0, 0.0, 0.0)
const BLOCK_TIME: float = 1.2
## Two blocks: their speed, the corner walls' faces, and the run's length.
const BLOCKS_SPEED: float = 2.0
const CORNER: float = 0.6
const BLOCKS_TIME: float = 0.6
## Validation 7's creature (story 023's r 0.375, h 2.0); the door's hold, speed and run; the wall
## that leaves no room; the creature's place in front of the door.
const CREATURE_RADIUS: float = 0.375
const CREATURE_HEIGHT: float = 2.0
const DOOR_HOLD: float = 0.2
const DOOR_SPEED: float = 3.0
const DOOR_TIME: float = 1.2
const DOOR_WALL: float = 1.5
const CREATURE_AT: Vector3 = Vector3(0.6, 0.0, 0.0)
## The party out of the creatures' way in the door scenes, and against the creature in the
## builder's edge case (1 mm apart).
const PARTY_AWAY: Vector3 = Vector3(8.0, 0.0, 4.0)
const PARTY_AGAINST_GAP: float = 0.001
## The lift under a creature rises at this speed.
const LIFT_UNDER_SPEED: float = 2.0
const LIFT_UNDER_TIME: float = 0.5
## Decision 6: a part's push moves a body 2 mm past the part's displacement.
const PUSH_CLEARANCE: float = 0.002
## The frame-end overlap is asked this far above the feet: a body resting exactly on a face reads
## as overlapping it on 4.7.2 Jolt for some sizes (r 0.375 on a floor: true at its feet, false
## 0.000001 m up; r 0.4: false), and resting is not being inside. A tenth of `TOLERANCE`.
const REST_LIFT: float = 0.00001


## One scene played frame by frame in Decision 6's order, with what the frames showed.
class Play:
	extends RefCounted

	var runner: WalkerScenes.Runner
	var owner: WalkerScenes.PartsOwner
	var creatures: Array[WalkerState] = []
	var creature_walker: CylinderWalker
	var dt: float = 0.0
	## Whether the party steps (scenes with no ground for it leave it out).
	var party: bool = true
	## Frames whose end found the party, or a creature, inside anything in `MASK_BODY`.
	var party_overlaps: int = 0
	var creature_overlaps: int = 0
	## The first frame each of those happened, for the message (-1 none).
	var first_overlap: int = -1
	## Frames in which no part moved, and the creature push's queries in them (engine and walker).
	var quiet_frames: int = 0
	var quiet_engine: int = 0
	var quiet_counted: int = 0
	## The creature push's engine queries in frames where a part moved.
	var moving_engine: int = 0
	## Each creature BLOCKED_PART's part, in order.
	var creature_blocks: Array[StringName] = []
	var frames: int = 0
	var _events: Array[WalkEvent] = []
	var _parts: Array[StringName] = []
	var _moved: Array[StringName] = []

	func _init(scene: WalkerScenes.Scene, figure: float, party_at: Vector3, step: float) -> void:
		runner = WalkerScenes.Runner.new(scene, figure, party_at)
		owner = WalkerScenes.PartsOwner.new(runner.mover)
		dt = step

	## Enters a creature of the criterion's size standing at `feet` (bearer `number`).
	func add_creature(number: int, feet: Vector3) -> WalkerState:
		if creature_walker == null:
			var body: BodyKnobs = WalkerBodies.creature()
			body.radius = CREATURE_RADIUS
			body.height = CREATURE_HEIGHT
			creature_walker = runner.walker_for(body)
		var state: WalkerState = WalkerBodies.on_ground(feet)
		state.id = BearerId.for_creature(number)
		runner.registry.set_body(state.id, feet, CREATURE_RADIUS, CREATURE_HEIGHT)
		creatures.append(state)
		return state

	## One frame: the owner moves, the party steps, creatures are pushed, the owner settles; then
	## the overlaps are checked and the frame logged.
	func frame() -> void:
		runner.next_frame(dt)
		owner.move(dt)
		runner.registry.moved_parts(_moved)
		var quiet: bool = _moved.is_empty()
		if party:
			runner.step(Vector3.ZERO, dt)
		runner.query.reset_query_counts()
		var counted: int = 0
		for state: WalkerState in creatures:
			_events.clear()
			creature_walker.push_by_part(state, _events)
			counted += creature_walker.queries_last_step
			for event: WalkEvent in _events:
				creature_blocks.append(event.part_id)
		var engine: int = runner.query.engine_queries()
		if quiet:
			quiet_frames += 1
			quiet_engine += engine
			quiet_counted += counted
		else:
			moving_engine += engine
		owner.settle()
		var line: String = "frame %d" % frames
		if party and runner.query.overlap(runner.state.feet + Vector3.UP * REST_LIFT,
				WalkerBodies.RADIUS, WalkerBodies.HEIGHT, WorldQuery.MASK_BODY, _parts):
			party_overlaps += 1
			if first_overlap < 0:
				first_overlap = frames
		for state: WalkerState in creatures:
			if runner.query.overlap(state.feet + Vector3.UP * REST_LIFT, CREATURE_RADIUS,
					CREATURE_HEIGHT, WorldQuery.MASK_BODY, _parts):
				creature_overlaps += 1
				if first_overlap < 0:
					first_overlap = frames
			line += " c %.6f %.6f %.6f" % [state.feet.x, state.feet.y, state.feet.z]
		for part_id: StringName in owner.ids():
			var at: Transform3D = owner.xform(part_id)
			line += " %s %.6f %.6f %.6f %.6f %.6f" % [part_id, at.origin.x, at.origin.y, at.origin.z,
					at.basis.x.x, at.basis.x.z]
		line += " settled %s blocks %s" % [owner.settled, creature_blocks]
		runner.note(line)
		frames += 1

	## Plays `time` s (`roundi(time / dt)` frames) and frees the space; answers the party's run.
	func play(time: float) -> WalkerScenes.Run:
		for index: int in roundi(time / dt):
			frame()
		return close()

	## Frees the space; answers the party's run.
	func close() -> WalkerScenes.Run:
		runner.close()
		return runner.run


# --- AC 1: riding ----------------------------------------------------------------------------------

func test_the_party_on_a_lift_up_3_m_at_6_m_s_held_then_down_has_its_feet_on_its_top_every_frame() -> void:
	for dt: float in STEPS:
		var play: Play = _lift_ride(dt)
		var top_most: float = 0.0
		var on_top: bool = true
		var worst: float = 0.0
		for index: int in roundi(LIFT_TIME / dt):
			play.frame()
			var top: Vector3 = play.owner.xform(WalkerScenes.LIFT) * ON_PART
			top_most = maxf(top_most, top.y)
			worst = maxf(worst, play.runner.state.feet.distance_to(top))
			if play.runner.state.where != CylinderWalker.Where.ON_MOVER:
				on_top = false
		var run: WalkerScenes.Run = play.close()
		var label: String = "dt %.4f" % dt
		assert_true(worst <= TOLERANCE, "%s: the feet on the lift's top every frame, worst %.7f m"
				% [label, worst])
		assert_true(on_top, "%s: On a mover every frame" % label)
		assert_almost_eq(top_most, LIFT_RISE, TOLERANCE, "%s: set-up: the lift rose 3 m" % label)
		assert_eq(run.blocked_parts.size(), 0, "%s: no block" % label)
		assert_eq(play.party_overlaps, 0, "%s: no frame ends with the party inside anything" % label)


func test_a_platform_sliding_6_m_and_turning_90_degrees_carries_the_party_within_0_0001_m_every_frame() -> void:
	for dt: float in STEPS:
		var play: Play = _platform_ride(dt)
		var worst: float = 0.0
		for index: int in roundi(PLATFORM_TIME / dt):
			play.frame()
			var carried: Vector3 = play.owner.xform(WalkerScenes.PLATFORM) * ON_PLATFORM
			worst = maxf(worst, play.runner.state.feet.distance_to(carried))
		var end: Transform3D = play.owner.xform(WalkerScenes.PLATFORM)
		var run: WalkerScenes.Run = play.close()
		var label: String = "dt %.4f" % dt
		assert_true(worst <= TOLERANCE,
				"%s: the part's transform applied to the feet every frame, worst %.7f m" % [label, worst])
		assert_almost_eq(end.origin.x, PLATFORM_SLIDE, TOLERANCE, "%s: set-up: slid 6 m" % label)
		assert_almost_eq(end.basis.x.z, -1.0, TOLERANCE, "%s: set-up: turned 90 degrees" % label)
		assert_eq(run.blocked_parts.size(), 0, "%s: no block" % label)
		assert_eq(play.party_overlaps, 0, "%s: no frame ends with the party inside anything" % label)


# --- AC 2: blocked parts with the party -------------------------------------------------------------

func test_a_lift_rising_into_a_roof_with_the_party_on_it_is_reported_put_back_and_no_frame_ends_in_an_overlap() -> void:
	for dt: float in STEPS:
		var play: Play = _lift_roof(dt)
		var run: WalkerScenes.Run = play.play(ROOF_TIME)
		var label: String = "dt %.4f" % dt
		var top: float = play.owner.xform(WalkerScenes.LIFT).origin.y
		var room: float = ROOF - WalkerBodies.HEIGHT
		assert_eq(run.blocked_parts, [WalkerScenes.LIFT] as Array[StringName],
				"%s: the lift reported once" % label)
		assert_eq(play.owner.settled, [WalkerScenes.LIFT] as Array[StringName],
				"%s: the owner put it back once" % label)
		assert_true(top <= room and top >= room - LIFT_SPEED * dt - TOLERANCE,
				"%s: stopped within one frame's travel under the roof, top %.6f" % [label, top])
		assert_almost_eq(run.end.y, top, TOLERANCE, "%s: the party still on its top" % label)
		assert_eq(play.party_overlaps, 0, "%s: no frame ends with the party inside anything (first %d)"
				% [label, play.first_overlap])


func test_a_block_pushing_the_party_into_a_wall_is_reported_put_back_and_no_frame_ends_in_an_overlap() -> void:
	for dt: float in STEPS:
		var play: Play = _block_wall(dt)
		var run: WalkerScenes.Run = play.play(BLOCK_TIME)
		var label: String = "dt %.4f" % dt
		var face: float = play.owner.xform(WalkerScenes.BLOCK).origin.x + WalkerScenes.BLOCK_BOX.end.x
		assert_eq(run.blocked_parts, [WalkerScenes.BLOCK] as Array[StringName],
				"%s: the block reported once" % label)
		assert_eq(play.owner.settled, [WalkerScenes.BLOCK] as Array[StringName],
				"%s: the owner put it back once" % label)
		assert_true(run.end.x > BLOCK_PARTY.x + TOLERANCE, "%s: set-up: the party was pushed" % label)
		assert_true(run.end.x + WalkerBodies.RADIUS <= BLOCK_WALL + TOLERANCE,
				"%s: the party never past the wall, x %.6f" % [label, run.end.x])
		assert_true(face <= run.end.x - WalkerBodies.RADIUS + TOLERANCE,
				"%s: the block put back behind the party, face %.6f" % [label, face])
		assert_eq(play.party_overlaps, 0, "%s: no frame ends with the party inside anything (first %d)"
				% [label, play.first_overlap])


func test_two_parts_pushing_the_party_at_once_both_push_and_no_frame_ends_in_an_overlap() -> void:
	for dt: float in STEPS:
		var play: Play = _two_blocks(dt, 0.0)
		var run: WalkerScenes.Run = play.play(BLOCKS_TIME)
		var label: String = "dt %.4f" % dt
		assert_eq(run.blocked_parts.size(), 0, "%s: room: no block" % label)
		# Each block pushes until the body leaves its lane (half-width 0.5 plus the radius).
		var lane: float = WalkerScenes.BLOCKS_HALF + WalkerBodies.RADIUS
		assert_true(run.end.x >= lane - BLOCKS_SPEED * dt and run.end.z >= lane - BLOCKS_SPEED * dt,
				"%s: pushed along both parts' motion out of both lanes, ended at %s" % [label, run.end])
		assert_eq(play.party_overlaps, 0, "%s: no frame ends with the party inside anything (first %d)"
				% [label, play.first_overlap])


func test_two_parts_pushing_the_party_into_a_corner_are_reported_and_put_back_in_part_id_order() -> void:
	for dt: float in STEPS:
		var play: Play = _two_blocks(dt, CORNER)
		var run: WalkerScenes.Run = play.play(BLOCKS_TIME)
		var label: String = "dt %.4f" % dt
		var order: Array[StringName] = [WalkerScenes.BLOCK_A, WalkerScenes.BLOCK_B]
		assert_eq(run.blocked_parts, order, "%s: reported in part_id order (entered b first)" % label)
		assert_eq(play.owner.settled, order, "%s: put back in part_id order" % label)
		assert_true(run.end.x + WalkerBodies.RADIUS <= CORNER + TOLERANCE
				and run.end.z + WalkerBodies.RADIUS <= CORNER + TOLERANCE,
				"%s: never past the corner's walls, ended at %s" % [label, run.end])
		assert_eq(play.party_overlaps, 0, "%s: no frame ends with the party inside anything (first %d)"
				% [label, play.first_overlap])


# --- AC 3: creatures -------------------------------------------------------------------------------

func test_a_door_closing_on_a_creature_with_room_behind_pushes_it_clear() -> void:
	for dt: float in STEPS:
		var play: Play = _door(dt, 0.0, PARTY_AWAY)
		var creature: WalkerState = play.creatures[0]
		var inside: int = 0
		for index: int in roundi(DOOR_TIME / dt):
			play.frame()
			if creature.feet.x - CREATURE_RADIUS < _door_face(play) - TOLERANCE:
				inside += 1
		var face: float = _door_face(play)
		play.close()
		var label: String = "dt %.4f" % dt
		assert_eq(play.creature_blocks.size(), 0, "%s: the door is not reported" % label)
		assert_eq(play.owner.settled.size(), 0, "%s: nothing put back" % label)
		assert_eq(inside, 0, "%s: the creature never behind the door's face" % label)
		# Decision 6 pushes by the part's whole displacement plus 2 mm each frame it is met, so the
		# creature runs at least 2 mm ahead of the door's face.
		assert_true(creature.feet.x - CREATURE_RADIUS >= face + PUSH_CLEARANCE - TOLERANCE,
				"%s: pushed clear, ahead of the door's face %.6f, back at %.6f" % [label, face,
				creature.feet.x - CREATURE_RADIUS])
		assert_eq(play.creature_overlaps, 0, "%s: no frame ends with the creature inside anything (first %d)"
				% [label, play.first_overlap])


func test_a_door_closing_on_a_creature_with_no_room_is_reported_and_put_back() -> void:
	for dt: float in STEPS:
		var play: Play = _door(dt, DOOR_WALL, PARTY_AWAY)
		var creature: WalkerState = play.creatures[0]
		play.play(DOOR_TIME)
		var label: String = "dt %.4f" % dt
		var face: float = _door_face(play)
		assert_eq(play.creature_blocks, [WalkerScenes.DOOR] as Array[StringName],
				"%s: the door reported once" % label)
		assert_eq(play.owner.settled, [WalkerScenes.DOOR] as Array[StringName],
				"%s: the owner put it back once" % label)
		assert_true(creature.feet.x + CREATURE_RADIUS <= DOOR_WALL + TOLERANCE,
				"%s: the creature never past the wall, x %.6f" % [label, creature.feet.x])
		assert_true(face <= creature.feet.x - CREATURE_RADIUS + TOLERANCE,
				"%s: the door put back in front of the creature, face %.6f" % [label, face])
		assert_eq(play.creature_overlaps, 0, "%s: no frame ends with the creature inside anything (first %d)"
				% [label, play.first_overlap])


func test_a_lift_rising_under_a_creature_is_reported_and_put_back() -> void:
	for dt: float in STEPS:
		var play: Play = _lift_under(dt)
		var creature: WalkerState = play.creatures[0]
		play.frame()
		var first_settled: Array[StringName] = play.owner.settled.duplicate()
		for index: int in roundi(LIFT_UNDER_TIME / dt) - 1:
			play.frame()
		var label: String = "dt %.4f" % dt
		var top: float = play.owner.xform(WalkerScenes.LIFT).origin.y
		play.close()
		assert_eq(first_settled, [WalkerScenes.LIFT] as Array[StringName],
				"%s: blocked and put back in the first frame it moved" % label)
		assert_eq(play.creature_blocks, [WalkerScenes.LIFT] as Array[StringName],
				"%s: reported once" % label)
		assert_almost_eq(top, 0.0, TOLERANCE, "%s: the lift back where it started" % label)
		assert_true(creature.feet.is_equal_approx(ON_PART), "%s: the creature not moved" % label)
		assert_eq(play.creature_overlaps, 0, "%s: no frame ends with the creature inside anything (first %d)"
				% [label, play.first_overlap])


func test_a_door_closing_on_a_creature_against_the_party_is_put_back_and_no_bodies_overlap() -> void:
	var gap: float = CREATURE_RADIUS + WalkerBodies.RADIUS + PARTY_AGAINST_GAP
	for dt: float in STEPS:
		var party_at: Vector3 = CREATURE_AT + Vector3(gap, 0.0, 0.0)
		var play: Play = _door(dt, 0.0, party_at)
		var creature: WalkerState = play.creatures[0]
		var closest: float = INF
		for index: int in roundi(DOOR_TIME / dt):
			play.frame()
			closest = minf(closest, Vector2(creature.feet.x - play.runner.state.feet.x,
					creature.feet.z - play.runner.state.feet.z).length())
		var face: float = _door_face(play)
		var run: WalkerScenes.Run = play.close()
		var label: String = "dt %.4f" % dt
		assert_eq(play.creature_blocks, [WalkerScenes.DOOR] as Array[StringName],
				"%s: the door reported once" % label)
		assert_eq(play.owner.settled, [WalkerScenes.DOOR] as Array[StringName],
				"%s: the owner put it back once" % label)
		assert_true(closest >= CREATURE_RADIUS + WalkerBodies.RADIUS - TOLERANCE,
				"%s: the creature never inside the party, closest %.6f" % [label, closest])
		assert_true(run.end.is_equal_approx(party_at), "%s: the party not pushed by the creature" % label)
		assert_true(face <= creature.feet.x - CREATURE_RADIUS + TOLERANCE,
				"%s: the door put back in front of the creature" % label)
		assert_eq(play.creature_overlaps + play.party_overlaps, 0,
				"%s: no frame ends with a body inside anything (first %d)" % [label, play.first_overlap])


# --- AC 4: no part moved, no query -----------------------------------------------------------------

func test_frames_in_which_no_part_moved_cost_the_creature_push_no_query() -> void:
	for dt: float in STEPS:
		# The door holds still, moves, is blocked by the wall behind the creature, and stays stopped.
		var play: Play = _door(dt, DOOR_WALL, PARTY_AWAY)
		play.play(DOOR_TIME)
		var label: String = "dt %.4f" % dt
		assert_true(play.quiet_frames > 0, "set-up, %s: frames with no part moved" % label)
		assert_true(play.moving_engine > 0, "set-up, %s: the push asked the engine while the door moved"
				% label)
		assert_eq(play.quiet_engine, 0, "%s: 0 engine queries in %d still frames" % [label, play.quiet_frames])
		assert_eq(play.quiet_counted, 0, "%s: 0 counted queries in the still frames" % label)


# --- AC 5: twice ----------------------------------------------------------------------------------

func test_every_scene_run_twice_gives_identical_logs() -> void:
	for dt: float in STEPS:
		for scene: int in 9:
			var first: WalkerScenes.Run = _scene(scene, dt)
			var second: WalkerScenes.Run = _scene(scene, dt)
			assert_true(first.steps > 0 or first.log.size() > 0, "set-up: scene %d logged" % scene)
			assert_eq(first.text(), second.text(), "scene %d, dt %.4f: identical logs" % [scene, dt])


# --- scenes ----------------------------------------------------------------------------------------

# Scene `index` of the twice-run check, played whole.
func _scene(index: int, dt: float) -> WalkerScenes.Run:
	match index:
		0:
			return _lift_ride(dt).play(LIFT_TIME)
		1:
			return _platform_ride(dt).play(PLATFORM_TIME)
		2:
			return _lift_roof(dt).play(ROOF_TIME)
		3:
			return _block_wall(dt).play(BLOCK_TIME)
		4:
			return _two_blocks(dt, 0.0).play(BLOCKS_TIME)
		5:
			return _two_blocks(dt, CORNER).play(BLOCKS_TIME)
		6:
			return _door(dt, 0.0, PARTY_AWAY).play(DOOR_TIME)
		7:
			return _door(dt, DOOR_WALL, PARTY_AWAY).play(DOOR_TIME)
	return _lift_under(dt).play(LIFT_UNDER_TIME)


func _lift_ride(dt: float) -> Play:
	var play: Play = Play.new(WalkerScenes.Scene.P2_LIFT, 0.0, ON_PART, dt)
	_ride(play, WalkerScenes.LIFT)
	play.owner.add(WalkerScenes.LIFT, func(t: float) -> Transform3D:
		var up: float = minf(LIFT_SPEED * t, LIFT_RISE)
		var down: float = maxf(t - LIFT_RISE / LIFT_SPEED - LIFT_HOLD, 0.0) * LIFT_SPEED
		return Transform3D(Basis.IDENTITY, Vector3(0.0, maxf(up - down, 0.0), 0.0)))
	return play


func _platform_ride(dt: float) -> Play:
	var play: Play = Play.new(WalkerScenes.Scene.P2_PLATFORM, 0.0, ON_PLATFORM, dt)
	_ride(play, WalkerScenes.PLATFORM)
	play.owner.add(WalkerScenes.PLATFORM, func(t: float) -> Transform3D:
		var share: float = clampf(t / PLATFORM_MOVE, 0.0, 1.0)
		return Transform3D(Basis(Vector3.UP, share * PI * 0.5), Vector3(PLATFORM_SLIDE * share, 0.0, 0.0)))
	return play


func _lift_roof(dt: float) -> Play:
	var play: Play = Play.new(WalkerScenes.Scene.P2_LIFT, ROOF, ON_PART, dt)
	_ride(play, WalkerScenes.LIFT)
	play.owner.add(WalkerScenes.LIFT, func(t: float) -> Transform3D:
		return Transform3D(Basis.IDENTITY, Vector3(0.0, LIFT_SPEED * t, 0.0)))
	return play


func _block_wall(dt: float) -> Play:
	var play: Play = Play.new(WalkerScenes.Scene.P2_BLOCK, BLOCK_WALL, BLOCK_PARTY, dt)
	play.owner.add(WalkerScenes.BLOCK, func(t: float) -> Transform3D:
		return Transform3D(Basis.IDENTITY, Vector3(BLOCK_SPEED * t, 0.0, 0.0)))
	return play


func _two_blocks(dt: float, corner: float) -> Play:
	var play: Play = Play.new(WalkerScenes.Scene.P2_TWO_BLOCKS, corner, Vector3.ZERO, dt)
	play.owner.add(WalkerScenes.BLOCK_B, func(t: float) -> Transform3D:
		return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, BLOCKS_SPEED * t)))
	play.owner.add(WalkerScenes.BLOCK_A, func(t: float) -> Transform3D:
		return Transform3D(Basis.IDENTITY, Vector3(BLOCKS_SPEED * t, 0.0, 0.0)))
	return play


func _door(dt: float, wall: float, party_at: Vector3) -> Play:
	var play: Play = Play.new(WalkerScenes.Scene.P2_DOOR, wall, party_at, dt)
	play.add_creature(1, CREATURE_AT)
	play.owner.add(WalkerScenes.DOOR, func(t: float) -> Transform3D:
		return Transform3D(Basis.IDENTITY, Vector3(DOOR_SPEED * maxf(t - DOOR_HOLD, 0.0), 0.0, 0.0)))
	return play


func _lift_under(dt: float) -> Play:
	var play: Play = Play.new(WalkerScenes.Scene.P2_LIFT, 0.0, PARTY_AWAY, dt)
	play.party = false
	play.add_creature(1, ON_PART)
	play.owner.add(WalkerScenes.LIFT, func(t: float) -> Transform3D:
		return Transform3D(Basis.IDENTITY, Vector3(0.0, LIFT_UNDER_SPEED * t, 0.0)))
	return play


# The party rides the part `part_id` from the start.
func _ride(play: Play, part_id: StringName) -> void:
	play.runner.state.where = CylinderWalker.Where.ON_MOVER
	play.runner.state.part_under = part_id


# The door's face (its +x side) now.
func _door_face(play: Play) -> float:
	return play.owner.xform(WalkerScenes.DOOR).origin.x + WalkerScenes.DOOR_BOX.end.x
