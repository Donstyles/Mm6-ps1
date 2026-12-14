## Party movement story 018: formula 7 counts ground walked in plan, so a stair's risers are not
## walked ground. Walking up a flight of 0.3 m risers and 0.5 m treads at full speed hears the
## footfalls flat ground hears over the same plan distance (within one over the flight), and no
## frame's bob changes by more than its largest change on flat ground at the same speed (GDD
## `design/gdd/party-movement-and-camera.md` formula 7, rule 9). The bob is read apart from step
## smoothing's gap as the lift with `view_bob` on less the lift of the same walk with it off.
## Driven a frame at a time by `MovementRig` over a `FakeWorldQuery` stair (no file read).
extends "res://tests/support/test_case.gd"

## One frame at 60 steps a second, s.
const DT: float = 1.0 / 60.0
## `move` straight forward (screen-shaped: y negative is forward).
const FORWARD: Vector2 = Vector2(0.0, -1.0)
## The stair the story names (the gate court's): risers and treads, m, and how many.
const RISER: float = 0.3
const TREAD: float = 0.5
const RISERS: int = 14
## Frames walked: from the origin, 2 m of floor, the 7 m flight and on along its top.
const FRAMES: int = 150
## Frames before full speed is measured from (accel_time is 0.12 s).
const SETTLE: int = 30
## The flight's footfalls may differ from flat ground's by one (the story's bound).
const FOOTFALL_SLACK: int = 1
## Plan distances compared to 5 cm.
const DISTANCE: float = 0.05
## A bob change compared to a tenth of a millimetre.
const BOB_TOLERANCE: float = 0.0001
## The picture's height handed with the options, whole degrees (any in the row's range).
const FOV: int = 60

var _rigs: Array[MovementRig] = []
var _pose: ViewPose = ViewPose.new()


func after_each() -> void:
	for rig: MovementRig in _rigs:
		rig.teardown()
	_rigs.clear()


# A flight of `RISERS` risers `RISER` m high and `TREAD` m deep going up along -Z from the floor at
# y = 0, its first riser at z = -NEAR, its top running `LONG` m on.
func _stair() -> FakeWorldQuery:
	var world: FakeWorldQuery = MovementTestPlace.flat()
	var far: float = MovementTestPlace.NEAR + TREAD * float(RISERS) + MovementTestPlace.LONG
	var side: float = MovementTestPlace.SIDE
	for index: int in RISERS:
		var near: float = MovementTestPlace.NEAR + TREAD * float(index)
		world.add_box(AABB(Vector3(-side, 0.0, -far),
				Vector3(2.0 * side, RISER * float(index + 1), far - near)), MovementTestPlace.STONE)
	return world


func _start(place: FakeWorldQuery, view_bob: bool) -> MovementRig:
	var rig: MovementRig = MovementRig.new(place)
	_rigs.append(rig)
	var options: ViewOptions = ViewOptions.new()
	options.view_fov = FOV
	options.view_bob = view_bob
	rig.movement.set_options(options)
	rig.input.set_move(FORWARD)
	return rig


# The eye's lift this frame: its height over the feet less `eye_height`.
func _lift(rig: MovementRig) -> float:
	rig.movement.view_keeper().eye_pose(_pose)
	return _pose.origin.y - rig.movement.feet().y - float(MovementRig.VIEW_ROW["eye_height"])


# Walks `place` forward for `FRAMES` frames twice, the bob on and off. Answers the footfalls heard
# (bob on), the plan distance walked, and the largest change of the bob between two frames after
# `SETTLE`.
func _walk(place_on: FakeWorldQuery, place_off: FakeWorldQuery) -> Dictionary:
	var with_bob: MovementRig = _start(place_on, true)
	var without: MovementRig = _start(place_off, false)
	var heard: Array[int] = [0]
	with_bob.movement.footfall.connect(func(_kind: StringName) -> void: heard[0] += 1)
	var last_bob: float = 0.0
	var largest: float = 0.0
	for frame: int in FRAMES:
		with_bob.frame(DT)
		without.frame(DT)
		var bob: float = _lift(with_bob) - _lift(without)
		if frame > SETTLE:
			largest = maxf(largest, absf(bob - last_bob))
		last_bob = bob
	var feet: Vector3 = with_bob.movement.feet()
	return {
		"footfalls": heard[0],
		"plan": Vector2(feet.x, feet.z).length(),
		"top": feet.y,
		"largest": largest,
	}


func test_a_stair_walked_at_full_speed_hears_flat_grounds_footfalls_per_plan_metre() -> void:
	# Arrange, Act
	var flat: Dictionary = _walk(MovementTestPlace.flat(), MovementTestPlace.flat())
	var stair: Dictionary = _walk(_stair(), _stair())
	# Assert
	assert_almost_eq(float(stair["top"]), RISER * float(RISERS), DISTANCE, "climbed the whole flight")
	assert_almost_eq(float(stair["plan"]), float(flat["plan"]), DISTANCE,
			"the same plan distance walked")
	var apart: int = absi(int(stair["footfalls"]) - int(flat["footfalls"]))
	assert_le(apart, FOOTFALL_SLACK, "footfalls on the stair %s, on flat ground %s"
			% [stair["footfalls"], flat["footfalls"]])


func test_no_frame_on_a_stair_changes_the_bob_more_than_flat_ground_does() -> void:
	# Arrange, Act
	var flat: Dictionary = _walk(MovementTestPlace.flat(), MovementTestPlace.flat())
	var stair: Dictionary = _walk(_stair(), _stair())
	# Assert
	assert_true(float(flat["largest"]) > 0.0, "the bob moves on flat ground")
	assert_le(float(stair["largest"]), float(flat["largest"]) + BOB_TOLERANCE,
			"largest bob change a frame: stair %.4f m, flat %.4f m"
			% [stair["largest"], flat["largest"]])
