## The overdraw estimate (place pipeline story 031 lead ruling 4). Pure: it reads triangles and
## eyes, and asks a callable where a ray first meets something solid.
##
## From each eye (a position and a facing, looking down its own -z) it casts `rays.x` by `rays.y`
## rays over a picture `fov_degrees` high and `rays.x / rays.y` as wide as high, counts the cards
## each ray crosses before its first solid hit, and keeps the deepest ray an eye. A card is one
## `PlaceBuilder.card` call, two triangles, crossed from either side and counted once. Cards that
## share a layer (`layers`, one figure a card: the same figure at 0 or over is one layer, -1 a layer
## of its own; story 034 ruling 13, a low clump's crossed cards) count once a ray between them. An eye whose
## deepest ray crosses more than `depth_max` cards adds a line to `lines`, naming the eye, the ray
## and the depth; the bake fails by it (`PlaceOverdrawStep`).
##
## **The solid callable.** `solid.call(from: Vector3, to: Vector3) -> float`: the distance from
## `from` of the first solid hit on the way to `to`, or `INF` when there is none. `to` is the
## farthest card the ray crosses, so the callable needs no reach of its own. The bake answers from
## the cells' collision; a test hands a stub. It is asked only for a ray that crosses a card.
##
## Example:
## ```
## var estimate := PlaceOverdraw.new()
## estimate.run(eyes, PlaceOverdraw.cards_of(builder.triangles()), 60.0, Vector2i(64, 36), 6, solid)
## for line: String in estimate.lines: report.fail(line)
## ```
class_name PlaceOverdraw
extends RefCounted

## The builder call that makes a card.
const CARD_CALL: StringName = &"card"
## A card corner nearer the eye's own plane than this (metres) cannot be set on the picture, and
## the card is tried against every ray.
const NEAR: float = 0.01

## One eye of the estimate.
class Eye:
	extends RefCounted
	## What the lines call it: a route point or a mark.
	var name: String = ""
	## Where it is, and its facing: it looks down the basis's -z with +y up.
	var pose: Transform3D = Transform3D.IDENTITY

	## Makes the eye `eye_name` at `eye_pose`.
	func _init(eye_name: String = "", eye_pose: Transform3D = Transform3D.IDENTITY) -> void:
		name = eye_name
		pose = eye_pose

## Each eye's deepest ray's depth, beside the eyes handed to `run`.
var deepest: PackedInt32Array = PackedInt32Array()
## Each eye's deepest ray, as (column, row) from the picture's top left; (-1, -1) when it crossed none.
var deepest_ray: Array[Vector2i] = []
## The deepest ray of all the eyes; 0 when no ray crossed a card.
var worst: int = 0
## One line for each eye over the depth, naming the eye, the ray and the depth.
var lines: PackedStringArray = PackedStringArray()


## Returns the cards of `triangles`, each as six corners (its two triangles), in the order built.
static func cards_of(triangles: Array[BuilderTriangle]) -> Array[PackedVector3Array]:
	var out: Array[PackedVector3Array] = []
	var last_call: int = -1
	for t: BuilderTriangle in triangles:
		if t.call_name != CARD_CALL:
			continue
		if t.call_number == last_call and not out.is_empty():
			out[out.size() - 1].append_array(PackedVector3Array([t.a, t.b, t.c]))
		else:
			out.append(PackedVector3Array([t.a, t.b, t.c]))
		last_call = t.call_number
	return out


## Returns the direction of the ray at `column`, `row` (from the top left) of `rays` rays, from an
## eye posed by `pose`, over a picture `fov_degrees` high. Unit length.
static func ray_direction(pose: Transform3D, fov_degrees: float, rays: Vector2i, column: int, row: int) -> Vector3:
	var half: float = tan(deg_to_rad(fov_degrees) * 0.5)
	var aspect: float = float(rays.x) / float(rays.y)
	var x: float = ((column + 0.5) / rays.x * 2.0 - 1.0) * half * aspect
	var y: float = (1.0 - (row + 0.5) / rays.y * 2.0) * half
	return (pose.basis * Vector3(x, y, -1.0)).normalized()


## Returns how many of `cards` each ray from the eye at `pose` crosses before its first solid hit,
## `rays.x * rays.y` counts, row by row from the top left. With `layers` (one figure a card), the
## crossed cards of one layer count once.
static func ray_depths(pose: Transform3D, cards: Array[PackedVector3Array], fov_degrees: float, rays: Vector2i,
		solid: Callable, layers: PackedInt32Array = PackedInt32Array()) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	out.resize(rays.x * rays.y)
	var crossed: Dictionary[int, PackedFloat32Array] = {}
	var crossed_layers: Dictionary[int, PackedInt32Array] = {}
	var to_eye: Transform3D = pose.affine_inverse()
	var half: float = tan(deg_to_rad(fov_degrees) * 0.5)
	var aspect: float = float(rays.x) / float(rays.y)
	for index: int in cards.size():
		var card: PackedVector3Array = cards[index]
		var layer: int = layers[index] if index < layers.size() else -1
		var span: Rect2i = _span(to_eye, card, half, aspect, rays)
		for row: int in range(span.position.y, span.end.y):
			for column: int in range(span.position.x, span.end.x):
				var direction: Vector3 = ray_direction(pose, fov_degrees, rays, column, row)
				var distance: float = _crossing(pose.origin, direction, card)
				if distance < 0.0:
					continue
				var at: int = row * rays.x + column
				if not crossed.has(at):
					crossed[at] = PackedFloat32Array()
					crossed_layers[at] = PackedInt32Array()
				crossed[at].append(distance)
				crossed_layers[at].append(layer)
	for at: int in crossed:
		var distances: PackedFloat32Array = crossed[at]
		var farthest: float = 0.0
		for distance: float in distances:
			farthest = maxf(farthest, distance)
		@warning_ignore("integer_division")
		var direction: Vector3 = ray_direction(pose, fov_degrees, rays, at % rays.x, at / rays.x)
		var stop: float = float(solid.call(pose.origin, pose.origin + direction * farthest))
		var count: int = 0
		var seen: Dictionary[int, bool] = {}
		for n: int in distances.size():
			var layer: int = crossed_layers[at][n]
			if distances[n] >= stop or seen.has(layer):
				continue
			if layer >= 0:
				seen[layer] = true
			count += 1
		out[at] = count
	return out


## Returns which of `cards` (their indexes, in order) the ray at `ray` (column, row from the top
## left) of `rays` rays crosses before its first solid hit, from the eye at `pose`: what
## `ray_depths` counts there, by card (story 034: to name the regions on a ray over the depth).
static func ray_cards(pose: Transform3D, cards: Array[PackedVector3Array], fov_degrees: float, rays: Vector2i,
		ray: Vector2i, solid: Callable) -> PackedInt32Array:
	var direction: Vector3 = ray_direction(pose, fov_degrees, rays, ray.x, ray.y)
	var hit: PackedInt32Array = PackedInt32Array()
	var distances: PackedFloat32Array = PackedFloat32Array()
	var farthest: float = 0.0
	for i: int in cards.size():
		var distance: float = _crossing(pose.origin, direction, cards[i])
		if distance < 0.0:
			continue
		hit.append(i)
		distances.append(distance)
		farthest = maxf(farthest, distance)
	var out: PackedInt32Array = PackedInt32Array()
	if hit.is_empty():
		return out
	var stop: float = float(solid.call(pose.origin, pose.origin + direction * farthest))
	for i: int in hit.size():
		if distances[i] < stop:
			out.append(hit[i])
	return out


## Estimates every eye of `eyes` against `cards`: fills `deepest`, `deepest_ray` and `worst`, and
## adds a line to `lines` for each eye whose deepest ray crosses more than `depth_max` cards
## (layers, where `layers` puts cards in one: see `ray_depths`).
func run(eyes: Array[Eye], cards: Array[PackedVector3Array], fov_degrees: float, rays: Vector2i, depth_max: int,
		solid: Callable, layers: PackedInt32Array = PackedInt32Array()) -> void:
	deepest = PackedInt32Array()
	deepest_ray = []
	lines = PackedStringArray()
	worst = 0
	for eye: Eye in eyes:
		var depths: PackedInt32Array = ray_depths(eye.pose, cards, fov_degrees, rays, solid, layers)
		var most: int = 0
		var where: Vector2i = Vector2i(-1, -1)
		for at: int in depths.size():
			if depths[at] > most:
				most = depths[at]
				@warning_ignore("integer_division")
				where = Vector2i(at % rays.x, at / rays.x)
		deepest.append(most)
		deepest_ray.append(where)
		worst = maxi(worst, most)
		if most > depth_max:
			lines.append("overdraw: eye '%s' at %s: the ray at column %d, row %d (of %d by %d) crosses %d cards before its first solid hit, over overdraw_depth_max of %d"
					% [eye.name, PlaceBuilder.point_text(eye.pose.origin), where.x, where.y, rays.x, rays.y, most, depth_max])


# The columns and rows whose rays can meet `card`: its corners set on the picture, a ray's width
# added each side. Every ray when a corner is beside or behind the eye; none when all are behind.
static func _span(to_eye: Transform3D, card: PackedVector3Array, half: float, aspect: float, rays: Vector2i) -> Rect2i:
	var low: Vector2 = Vector2(INF, INF)
	var high: Vector2 = Vector2(-INF, -INF)
	var behind: int = 0
	for corner: Vector3 in card:
		var p: Vector3 = to_eye * corner
		if p.z > -NEAR:
			behind += 1
			continue
		var on: Vector2 = Vector2((p.x / -p.z / (half * aspect) + 1.0) * 0.5 * rays.x, (1.0 - p.y / -p.z / half) * 0.5 * rays.y)
		low = low.min(on)
		high = high.max(on)
	if behind == card.size():
		return Rect2i()
	if behind > 0:
		return Rect2i(Vector2i.ZERO, rays)
	var from: Vector2i = Vector2i(clampi(floori(low.x) - 1, 0, rays.x), clampi(floori(low.y) - 1, 0, rays.y))
	var to: Vector2i = Vector2i(clampi(ceili(high.x) + 1, 0, rays.x), clampi(ceili(high.y) + 1, 0, rays.y))
	return Rect2i(from, to - from)


# The distance at which the ray crosses `card`, from either side (the engine's test takes both
# faces; the suite's eye behind the stack holds it to that); -1 when it misses.
static func _crossing(from: Vector3, direction: Vector3, card: PackedVector3Array) -> float:
	for i: int in range(0, card.size() - 2, 3):
		var hit: Variant = Geometry3D.ray_intersects_triangle(from, direction, card[i], card[i + 1], card[i + 2])
		if hit != null:
			return ((hit as Vector3) - from).length()
	return -1.0
