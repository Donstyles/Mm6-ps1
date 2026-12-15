## The swept check of a place's posed parts (place pipeline story 050, lead ruling 2): every part
## with poses has its collision shape moved along the way between each two of its poses
## (`PlacePart.pose_between`) in steps in which no point of it moves more than `sweep_step`, and at
## each step must meet no cell collision deeper than `sweep_clearance`, the shape shrunk by that
## much. "Declared openings" are built, not listed: a lift's shaft, a door's frame and a bridge's
## landings leave a clear gap round the part, so the shrunk shape touches nothing. A contact is one
## line naming the part, the two poses, how far along and the point, and the bake fails by it.
##
## **The shape checked** is the convex hull of the part's collision shape's corners: it holds every
## face of the shape, so a hull that meets nothing means a shape that meets nothing, never looser.
## (A cage's hull is its whole cage: its inside is the shaft's clear inside, which must be clear
## anyway.) **The depth** of a contact is the distance between its two points, as the physics
## engine reports the pair; touching is depth 0.
##
## The cell collision must be in `space` on `mask` (`PlaceCollisionBake.add_bodies`, chunks on
## `PlaceCollisionBake.LAYER_CHUNK`); the check adds no body.
##
## Example:
## [codeblock]
## var sweep := PlacePartSweep.new(0.1, 0.02)
## var lines: PackedStringArray = sweep.check(part_bake.parts, part_bake.shapes, space, PlaceCollisionBake.LAYER_CHUNK)
## [/codeblock]
class_name PlacePartSweep
extends RefCounted

## How many contact pairs one step asks for.
const PAIRS_MAX: int = 16

## How many steps the last `check` took, all parts.
var steps: int = 0
## The deepest contact the last `check` met, metres (0 when nothing was touched).
var deepest: float = 0.0
## The most a point moved between two steps in the last `check`, metres (bounded above).
var longest_step: float = 0.0

var _step: float = 0.0
var _clearance: float = 0.0


## A sweep in steps of at most `sweep_step` metres at the farthest point, shrunk by
## `sweep_clearance` metres.
func _init(sweep_step: float, sweep_clearance: float) -> void:
	_step = sweep_step
	_clearance = sweep_clearance


## Returns one line for each part of `parts` (shape `shapes[i]`, in its own frame) with poses whose
## sweep meets the bodies on `mask` in `space` deeper than the clearance: the first contact of the
## way between its first two poses that meet. Parts with no pose but rest are passed by.
func check(parts: Array[PlacePart], shapes: Array[Shape3D], space: RID, mask: int) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	steps = 0
	deepest = 0.0
	longest_step = 0.0
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	for p: int in parts.size():
		var part: PlacePart = parts[p]
		var names: Array[StringName] = part.pose_names()
		if names.size() < 2:
			continue
		var points: PackedVector3Array = hull_points(shapes[p] if p < shapes.size() else null)
		if points.size() < 4:
			lines.append("part sweep: part '%s' has no shape the sweep can read" % part.id)
			continue
		var hull: ConvexPolygonShape3D = ConvexPolygonShape3D.new()
		hull.points = points
		var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
		query.shape = hull
		query.collision_mask = mask
		var line: String = ""
		for i: int in names.size():
			for j: int in range(i + 1, names.size()):
				if line == "":
					line = _way(state, query, part, names[i], names[j])
		if line != "":
			lines.append(line)
	return lines


## Returns the corners of `shape` (a part's shape in its own frame) once each, in first-seen
## order: a concave shape's face corners or a convex shape's points; empty for any other shape.
static func hull_points(shape: Shape3D) -> PackedVector3Array:
	var source: PackedVector3Array = PackedVector3Array()
	if shape is ConcavePolygonShape3D:
		source = (shape as ConcavePolygonShape3D).get_faces()
	elif shape is ConvexPolygonShape3D:
		source = (shape as ConvexPolygonShape3D).points
	var seen: Dictionary[Vector3, bool] = {}
	var out: PackedVector3Array = PackedVector3Array()
	for point: Vector3 in source:
		if not seen.has(point):
			seen[point] = true
			out.append(point)
	return out


# Sweeps `part` from pose `from` to pose `to` and returns the line of its first contact deeper than
# the clearance, or "" when there is none.
func _way(state: PhysicsDirectSpaceState3D, query: PhysicsShapeQueryParameters3D, part: PlacePart,
		from: StringName, to: StringName) -> String:
	var a: Transform3D = part.poses[from]
	var b: Transform3D = part.poses[to]
	var length: float = part.way_length(a, b)
	var count: int = maxi(1, ceili(length / _step))
	longest_step = maxf(longest_step, length / count)
	for k: int in count + 1:
		steps += 1
		var fraction: float = float(k) / count
		query.transform = part.rest_transform * PlacePart.pose_between(a, b, fraction)
		var pairs: Array[Vector3] = state.collide_shape(query, PAIRS_MAX)
		for q: int in range(0, pairs.size() - 1, 2):
			var depth: float = pairs[q].distance_to(pairs[q + 1])
			deepest = maxf(deepest, depth)
			if depth > _clearance:
				return "part sweep: part '%s' from pose '%s' to '%s', %d%% of the way, meets cell collision %.3f m deep at %s (sweep_clearance %s m)" % [
						part.id, from, to, roundi(fraction * 100.0), depth, PlaceBuilder.point_text(pairs[q + 1]),
						_clearance]
	return ""
