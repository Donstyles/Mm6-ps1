## Party movement story 007: `PartyBodyView`'s six announcements, footfalls by formula 7's
## `step_phase` (one each `step_length` of ground walked, the first half a `step_length` from
## standing) and the walker's left ground and landed, with Movement's own returned, placed and
## pressed through, sent in one burst a move after the state is final, in the order they happened
## (GDD `design/gdd/party-movement-and-camera.md` rule 22, formula 7; AC-24; AC-21's footfall part;
## ADR-0006 Decision 6; ADR-0010 Decision 3 step 5). Driven a frame at a time by `MovementRig` over
## `MovementTestPlace`'s plain shapes; every signal heard by one recording listener. Returned and
## pressed through are scripted (stories 011 and 009 own their rules).
extends "res://tests/support/test_case.gd"

## Frames at 60 and 144 steps a second, and Game flow's longest world step, s.
const DT: float = 1.0 / 60.0
const DT_144: float = 1.0 / 144.0
const DT_LONG: float = MovementRig.MAX_WORLD_STEP
## `move` straight forward (screen-shaped: y negative is forward).
const FORWARD: Vector2 = Vector2(0.0, -1.0)
## The walk the criteria name, m/s.
const WALK: float = MovementRig.WALK_SPEED_BASE
## The ground kinds the criteria name.
const STONE: StringName = MovementTestPlace.STONE
const EARTH: StringName = &"earth"
const WADE: StringName = &"wade"
## AC-24's ledge, m, and the stone walked before it, m.
const LEDGE: float = 1.0
const STONE_WALKED: float = 3.0
## Heights compared to 5 cm (story 006's landing tolerance).
const HEIGHT: float = 0.05
## Time to reach full walking speed before a cadence is measured, s.
const SETTLE: float = 1.0
## The stand-in creature's number.
const CREATURE: int = 7

var _rig: MovementRig
var _frame: int = 0
# One entry a signal heard, in the order heard.
var _heard: Array[String] = []
var _heard_frame: Array[int] = []
var _heard_announcing: Array[bool] = []
var _heard_feet: Array[Vector3] = []
var _heard_where: Array[int] = []
var _landings: Array[float] = []
var _creatures: Array[BearerId] = []


func before_each() -> void:
	_clear()


func after_each() -> void:
	_end_rig()


func _clear() -> void:
	_frame = 0
	_heard.clear()
	_heard_frame.clear()
	_heard_announcing.clear()
	_heard_feet.clear()
	_heard_where.clear()
	_landings.clear()
	_creatures.clear()


func _end_rig() -> void:
	if _rig != null:
		_rig.teardown()
		_rig = null


func _step_length() -> float:
	return float(MovementRig.VIEW_ROW["step_length"])


func _start(place: FakeWorldQuery, feet: Vector3 = Vector3.ZERO) -> MovementRig:
	_end_rig()
	_clear()
	_rig = MovementRig.new(place, feet, 0.0, WALK)
	var body: Movement = _rig.movement
	body.footfall.connect(func(ground_kind: StringName) -> void: _hear("footfall %s" % ground_kind))
	body.left_ground.connect(func() -> void: _hear("left_ground"))
	body.landed.connect(func(height: float, _speed: float) -> void:
		_landings.append(height)
		_hear("landed"))
	body.returned.connect(func(cause: StringName) -> void: _hear("returned %s" % cause))
	body.placed.connect(func() -> void: _hear("placed"))
	body.pressed_through.connect(func(creature: BearerId) -> void:
		_creatures.append(creature)
		_hear("pressed_through"))
	return _rig


func _hear(text: String) -> void:
	_heard.append(text)
	_heard_frame.append(_frame)
	_heard_announcing.append(_rig.movement.is_announcing())
	_heard_feet.append(_rig.movement.feet())
	_heard_where.append(_rig.movement.where())


func _step(dt: float) -> void:
	_frame += 1
	_rig.frame(dt)


func _steps(count: int, dt: float) -> void:
	for index: int in count:
		_step(dt)


func _footfall_frames() -> Array[int]:
	var frames: Array[int] = []
	for index: int in _heard.size():
		if _heard[index].begins_with("footfall"):
			frames.append(_heard_frame[index])
	return frames


# ---- AC-24: the order ---------------------------------------------------------------------------

func test_stone_then_a_ledge_onto_earth_then_a_creature_is_heard_in_the_order_it_happened() -> void:
	var rig: MovementRig = _start(MovementTestPlace.ledge(LEDGE, STONE, EARTH),
			Vector3(0.0, LEDGE, STONE_WALKED - MovementTestPlace.NEAR))
	rig.input.set_move(FORWARD)
	_steps(roundi(2.0 / DT), DT)
	var creature: BearerId = BearerId.for_creature(CREATURE)
	rig.movement._note_pressed_through(creature)
	_step(DT)
	var on_earth: int = _heard.count("footfall %s" % EARTH)
	assert_ge(on_earth, 1.0, "footfalls on earth after the landing, heard %s" % [_heard])
	var expected: Array[String] = ["footfall %s" % STONE, "footfall %s" % STONE, "left_ground", "landed"]
	for index: int in on_earth:
		expected.append("footfall %s" % EARTH)
	expected.append("pressed_through")
	assert_eq(_heard, expected, "the order heard")
	assert_eq(_landings.size(), 1, "landed once")
	if _landings.size() == 1:
		assert_almost_eq(_landings[0], LEDGE, HEIGHT, "landed from 1.0 m")
	assert_eq(_creatures.size(), 1, "pressed through once")
	if _creatures.size() == 1:
		assert_true(_creatures[0].equals(creature), "pressed through that creature")
	assert_eq(rig.faults(), 0)


# QA edge case: a footfall due on the same step as leaving the ground is heard first, as it
# happened first along the move. The start is moved along so that the two meet in some step.
func test_a_footfall_due_in_the_step_that_leaves_the_ground_is_heard_before_left_ground() -> void:
	var met: int = 0
	for offset: int in 16:
		var start: float = STONE_WALKED - MovementTestPlace.NEAR + offset * 0.1
		var rig: MovementRig = _start(MovementTestPlace.ledge(LEDGE, STONE, EARTH),
				Vector3(0.0, LEDGE, start))
		rig.input.set_move(FORWARD)
		_steps(roundi(1.5 / DT_LONG), DT_LONG)
		var left_at: int = _heard.find("left_ground")
		if not assert_ge(left_at, 0.0, "left the ground from %s" % start):
			continue
		var that_step: Array[String] = []
		for index: int in _heard.size():
			if _heard_frame[index] == _heard_frame[left_at]:
				that_step.append(_heard[index])
		if that_step.has("footfall %s" % STONE):
			met += 1
			assert_eq(that_step, ["footfall %s" % STONE, "left_ground"] as Array[String],
					"from %s: the footfall first in the step that leaves" % start)
	assert_ge(met, 1.0, "some start puts a footfall in the step that leaves the ground")


# ---- AC-21: the cadence -------------------------------------------------------------------------

func _cadence(dt: float) -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	rig.input.set_move(FORWARD)
	_steps(roundi(SETTLE / dt), dt)
	var settled: int = _frame
	_steps(roundi(3.0 / dt), dt)
	var frames: Array[int] = []
	for frame: int in _footfall_frames():
		if frame > settled:
			frames.append(frame)
	assert_ge(frames.size(), 8.0, "footfalls over 3 s, heard %s" % frames.size())
	var interval: float = _step_length() / WALK
	for index: int in range(1, frames.size()):
		var between: float = (frames[index] - frames[index - 1]) * dt
		assert_almost_eq(between, interval, dt + 0.0001, "footfall %s to %s" % [index - 1, index])
	for text: String in _heard:
		assert_eq(text, "footfall %s" % STONE, "only footfalls on stone")


func test_walking_at_5_on_flat_ground_hears_a_footfall_every_0_30_s() -> void:
	_cadence(DT)


func test_walking_at_5_at_144_steps_a_second_hears_a_footfall_every_0_30_s() -> void:
	_cadence(DT_144)


func test_standing_hears_no_footfall() -> void:
	_start(MovementTestPlace.flat())
	_steps(roundi(3.0 / DT), DT)
	assert_eq(_heard, [] as Array[String], "nothing heard while standing")


# Formula 7: `step_phase` is 0.5 when the body starts walking from standing, so the first footfall
# comes after half a `step_length`, and again after a stop.
func _first_footfall_distance(from: Vector3) -> float:
	var heard_before: int = _heard.size()
	_rig.input.set_move(FORWARD)
	for index: int in roundi(2.0 / DT):
		_step(DT)
		if _heard.size() > heard_before:
			return Vector2(_rig.movement.feet().x - from.x, _rig.movement.feet().z - from.z).length()
	return INF


func test_the_first_footfall_from_standing_comes_after_half_a_step_length_and_again_after_a_stop() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	var reach: float = WALK * DT
	var first: float = _first_footfall_distance(rig.movement.feet())
	assert_almost_eq(first, _step_length() * 0.5 + reach * 0.5, reach * 0.5 + 0.001,
			"the first footfall from standing")
	_steps(roundi(0.2 / DT), DT)
	rig.input.set_move(Vector2.ZERO)
	_steps(roundi(1.0 / DT), DT)
	var stopped_at: Vector3 = rig.movement.feet()
	var again: float = _first_footfall_distance(stopped_at)
	assert_almost_eq(again, _step_length() * 0.5 + reach * 0.5, reach * 0.5 + 0.001,
			"the first footfall after a stop")


func test_footfalls_on_a_wade_kind_are_heard_like_any_other() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat(WADE))
	rig.input.set_move(FORWARD)
	_steps(roundi(2.0 / DT), DT)
	assert_ge(_heard.size(), 3.0, "footfalls heard while wading")
	for text: String in _heard:
		assert_eq(text, "footfall %s" % WADE, "a footfall on wade")


func test_no_footfall_is_heard_in_the_air() -> void:
	var rig: MovementRig = _start(MovementTestPlace.ledge(20.0), Vector3(0.0, 20.0, -1.9))
	rig.input.set_move(FORWARD)
	_steps(roundi(2.0 / DT), DT)
	var left_at: int = _heard.find("left_ground")
	var landed_at: int = _heard.find("landed")
	assert_ge(left_at, 0.0, "left the ground")
	assert_ge(landed_at, 0.0, "landed")
	assert_eq(landed_at, left_at + 1, "nothing heard between leaving and landing, heard %s" % [_heard])


# ---- One burst after the state is final ---------------------------------------------------------

func test_every_signal_of_a_move_is_heard_inside_one_burst_after_the_state_is_final() -> void:
	var rig: MovementRig = _start(MovementTestPlace.ledge(LEDGE, STONE, EARTH),
			Vector3(0.0, LEDGE, STONE_WALKED - MovementTestPlace.NEAR))
	rig.input.set_move(FORWARD)
	var checked: int = 0
	for index: int in roundi(2.0 / DT):
		if index == 30:
			rig.movement._note_returned(&"fell_out")
			rig.movement._note_placed()
		var heard_before: int = _heard.size()
		_step(DT)
		assert_false(rig.movement.is_announcing(), "not announcing after the step")
		for entry: int in range(heard_before, _heard.size()):
			checked += 1
			assert_true(_heard_announcing[entry], "%s heard inside the burst" % _heard[entry])
			assert_eq(_heard_feet[entry], rig.movement.feet(), "%s sees the final feet" % _heard[entry])
			assert_eq(_heard_where[entry], rig.movement.where(), "%s sees the final state" % _heard[entry])
	assert_ge(checked, 8.0, "signals checked, heard %s" % [_heard])
	assert_true(_heard.has("returned fell_out") and _heard.has("placed"), "the scripted ones heard")


func test_a_scripted_return_and_placing_are_heard_in_the_next_move_in_the_order_noted() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	rig.movement._note_returned(&"stuck")
	rig.movement._note_placed()
	rig.movement._note_returned(&"cannot_stand")
	assert_eq(_heard, [] as Array[String], "nothing heard before the move")
	_step(DT)
	assert_eq(_heard, ["returned stuck", "placed", "returned cannot_stand"] as Array[String])
	_step(DT)
	assert_eq(_heard.size(), 3, "each heard once")


func test_a_move_with_no_events_emits_nothing_at_144_steps_a_second() -> void:
	var rig: MovementRig = _start(MovementTestPlace.flat())
	rig.input.set_move(FORWARD)
	_steps(roundi(2.0 / DT_144), DT_144)
	var frames: Array[int] = _footfall_frames()
	assert_ge(frames.size(), 4.0, "footfalls heard")
	assert_eq(_heard.size(), frames.size(), "only footfalls heard")
	var frames_heard: Dictionary = {}
	for frame: int in _heard_frame:
		frames_heard[frame] = true
	assert_eq(frames_heard.size(), frames.size(), "one footfall a burst, none in the other steps")
	assert_true(_frame > frames.size() * 10, "most steps emit nothing")
