## One part of a place: what moves or changes, baked where it stands as its own scene and shape
## (ADR-0001 Decision 8). Its ground kinds are runs read as `CellChunk.kind_of_face` reads them.
##
## Example: `part.style == PlacePart.Style.MOVER` casts the engine's shadow.
class_name PlacePart
extends Resource

## A part's one style (ADR-0002 Decision 6).
enum Style {
	MOVER, ## Its own baked light, left out of the rays, casting the engine's shadow.
	BAKED, ## Shades the bake like a wall and casts no engine shadow.
}

## The part's placement id.
@export var id: StringName = &""
## The lasting-thing kind listed for the id in `ids.txt`.
@export var kind: StringName = &""
## Mover or baked.
@export var style: Style = Style.MOVER
## True when the part moves between rooms.
@export var travels: bool = false
## Where the part stands at rest: a translation to the bottom centre of its box (story 014), so its
## scene and shape are in its own frame.
@export var rest_transform: Transform3D = Transform3D.IDENTITY
## The room number the part starts in.
@export var start_room: int = -1
## The part's scene.
@export var scene_path: String = ""
## The part's collision shape.
@export var shape_path: String = ""
## The ground kind of each run of faces, in face order.
@export var ground_kinds: Array[StringName] = []
## One past each run's last face.
@export var ground_face_ends: PackedInt32Array = PackedInt32Array()
## The part's box in its own frame (story 014): what World structure hands
## `PartRegistrar.add_part` as `local_box` (ADR-0010 Decision 6 step 3).
@export var local_box: AABB = AABB()
## How far the part's box moves from rest to its farthest pose, in the place's space (place
## pipeline story 069): a portcullis's rise, a door's swing as the reach of its free edge, a lift's
## climb, a drawbridge's fall. Zero for a part that stays where it stands.
@export var travel: Vector3 = Vector3.ZERO
## The part's poses (place pipeline story 050, lead ruling 1): name to the transform the part takes
## there, in its own frame, so its body stands at `rest_transform * poses[name]`. `REST` is always
## the identity. Empty for a part with no pose but rest, which keeps the behaviour it had before.
## Baked data: which pose a part is in is play state, never this.
@export var poses: Dictionary[StringName, Transform3D] = {}
## The poses in which the part leaves the way it gates open (place pipeline story 053 lead ruling 2),
## set by its kit piece: a door its `open`, a lift every pose (it is ridden), a rotating bridge the
## pose its deck spans the way in. Empty for a part whose piece names none. The puzzle search reads
## it: a gated edge is open while its part, a puzzle element, stands in one of these poses.
@export var open_poses: Array[StringName] = []
## The time, seconds, for a full move between two of its poses (place pipeline story 054 lead ruling
## 3), set by its kit piece from its knobs (or by its place script from a layout knob): the run's
## owner moves it along `pose_between` by `delta / move_seconds` a frame. Zero for a part with no
## pose but rest. Baked data, saved in the manifest.
@export var move_seconds: float = 0.0

## The name of the pose a part is built in.
const REST: StringName = &"rest"
## The largest turn, radians, between two of `swept_box`'s samples. Not a tuning value: each sample
## is grown by how far a point may leave the chord between samples, so the box covers the way at
## any spacing; this only keeps it tight.
const SWEPT_TURN_SAMPLE: float = PI / 36.0


## The part's swept volume, in the place's space: its rest box (`local_box` placed by
## `rest_transform`) grown over its travel, the box joined with itself moved by `travel`
## (ADR-0020 Decision 6, gated edges); for a part with poses, joined too with its box at every pose
## and all along the way between any two (`pose_between`).
func swept_box() -> AABB:
	var rest: AABB = rest_transform * local_box
	var box: AABB = rest.merge(AABB(rest.position + travel, rest.size))
	var names: Array[StringName] = pose_names()
	for i: int in names.size():
		for j: int in range(i, names.size()):
			box = box.merge(_way_box(poses[names[i]], poses[names[j]]))
	return box


## Returns the names of the part's poses, sorted; empty when it has none but rest.
func pose_names() -> Array[StringName]:
	var names: Array[StringName] = poses.keys()
	names.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return names


## The way from pose transform `from` to pose transform `to` (both in the part's frame), at
## `fraction` from 0 to 1: the screw motion between them, a turn about one fixed axis by an even
## share of the angle and a slide along that axis by an even share of the distance, so a door
## swings about its hinge and a bridge turns about its pier. Returns the part's frame transform.
##
## Example: `body_at = part.rest_transform * part.pose_between(part.poses[&"rest"], part.poses[&"open"], 0.5)`.
static func pose_between(from: Transform3D, to: Transform3D, fraction: float) -> Transform3D:
	var motion: Transform3D = to * from.affine_inverse()
	var turn: Quaternion = _turn_of(motion)
	var angle: float = turn.get_angle()
	if angle < 1e-6:
		return Transform3D(Basis.IDENTITY, motion.origin * fraction) * from
	var axis: Vector3 = turn.get_axis().normalized()
	var along: Vector3 = axis * axis.dot(motion.origin)
	var across: Vector3 = motion.origin - along
	var centre: Vector3 = (across + axis.cross(across) / tan(angle * 0.5)) * 0.5
	var part_turn: Basis = Basis(axis, angle * fraction)
	var step: Transform3D = Transform3D(part_turn, centre + along * fraction - part_turn * centre)
	return step * from


## The farthest any point of the part's box moves on the way from pose transform `from` to `to`
## (`pose_between`), metres, bounded above: the slide plus the turn's angle times the box's
## farthest corner from the turn's axis.
func way_length(from: Transform3D, to: Transform3D) -> float:
	var motion: Transform3D = to * from.affine_inverse()
	var turn: Quaternion = _turn_of(motion)
	var angle: float = turn.get_angle()
	if angle < 1e-6:
		return motion.origin.length()
	var axis: Vector3 = turn.get_axis().normalized()
	return absf(axis.dot(motion.origin)) + angle * _reach(from, motion, axis, angle)


# The box at every sample of the way from `from` to `to`, each grown by the sagitta of its share
# of the turn, joined, in the place's space.
func _way_box(from: Transform3D, to: Transform3D) -> AABB:
	var motion: Transform3D = to * from.affine_inverse()
	var turn: Quaternion = _turn_of(motion)
	var angle: float = turn.get_angle()
	var samples: int = maxi(1, ceili(angle / SWEPT_TURN_SAMPLE))
	var grow: float = 0.0
	if angle >= 1e-6:
		var axis: Vector3 = turn.get_axis().normalized()
		grow = _reach(from, motion, axis, angle) * (1.0 - cos(angle / samples * 0.5))
	var box: AABB = rest_transform * from * local_box
	for k: int in range(1, samples + 1):
		box = box.merge((rest_transform * pose_between(from, to, float(k) / samples) * local_box).grow(grow))
	return box.grow(grow)


# The farthest corner of the box at `from` from the screw axis of `motion` (axis `axis`, angle
# `angle`), in the part's frame.
func _reach(from: Transform3D, motion: Transform3D, axis: Vector3, angle: float) -> float:
	var along: Vector3 = axis * axis.dot(motion.origin)
	var across: Vector3 = motion.origin - along
	var centre: Vector3 = (across + axis.cross(across) / tan(angle * 0.5)) * 0.5
	var far: float = 0.0
	for i: int in 8:
		var offset: Vector3 = from * local_box.get_endpoint(i) - centre
		far = maxf(far, (offset - axis * axis.dot(offset)).length())
	return far


# The turn of `motion` the short way round (its quaternion with w at least 0), so its angle is at
# most a half turn.
static func _turn_of(motion: Transform3D) -> Quaternion:
	var turn: Quaternion = motion.basis.get_rotation_quaternion()
	return -turn if turn.w < 0.0 else turn
