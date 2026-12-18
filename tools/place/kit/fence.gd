## The kit's post-and-rail fence (place pipeline story 035 lead rulings 2 and 3): `fence(line,
## broken)` follows a polyline over the ground the builder has laid.
##
## **Posts.** Each stretch of the line between two of its points is cut into equal spans of at most
## `post_spacing` (2.4 m; a stretch that is a whole number of spacings long has a post every 2.4 m
## exactly), a post at every cut and at every point of the line. A post stands on the ground under
## it (`PlaceCoverGround`, the terrain's own faces), `PlaceScaleGivers.fence_height` tall along its
## own axis (the fence is a scale-giver and is never scaled), leaning at most `post_lean_max`
## degrees about its foot by seed, square-sawn (`post_width` at its base, `post_taper` of it at its
## top) and sunk so its base's middle lies `post_sink` under the ground.
##
## **Rails.** Two rails a span, straight from post to post so they follow the ground: the upper
## `rail_top_drop` under the post's top, the lower at `rail_low_share` of its height, each nailed
## to the posts' south-of-line side (`rail_stand_off` clear of the face).
##
## **Broken** (ruling 3). `broken` in 0 to 1 opens spans by seed (both rails gone). For any `broken`
## over 0 no run of unbroken fence is longer than `gap_every` less twice `gap_min`, so every
## `gap_every` (12 m) of line holds `gap_min` (1.0 m) or more of a gap, and a fence too short for
## that still has one gap. A post between two open spans is taken out by seed only where the gap it
## leaves is at most `gap_max` (4 m): at the shipped spacing two spans are 4.8 m, so there a post
## between two gaps always stands, alone, and only an end post beside an open span may go (when
## three gaps or more remain between standing posts). In an open span a rail may hang by one end
## from a standing post to the ground (`hang_chance`), drawn and not colliding. `broken` 0 has no
## gap. A span shorter than `gap_min` may open narrower than it; it is not counted as a gap for the
## 12 m line.
##
## **Collision.** Posts and whole rails are solid (the faces drawn are what collides: a tapered box
## a post, a thin box a rail), so a walker cannot pass a whole fence; a gap is passable.
##
## **Budgets and chance.** Each post is held to the `fence_post` row of `place_kit_budgets.json` and
## each rail to `fence_rail`. Leans come from `builder.seed_for("<name>/lean")` and the breaking from
## `builder.seed_for("<name>/broken")`, every draw made whether used or not, so one fence's leans
## are the same whole or broken.
##
## Example:
## ```
## var fences := PlaceFence.new(props, scale, budgets)
## var laid := fences.fence(builder, &"north_fence", layout.line(&"north_fence"), 0.0)
## ```
class_name PlaceFence
extends RefCounted

## The shader a fence is drawn with (ADR-0002's baked environment shader).
const SHADER: StringName = &"spatial_env_baked"
## The budget rows a post and a rail are held to.
const POST_KIND: StringName = &"fence_post"
const RAIL_KIND: StringName = &"fence_rail"
## What a fence sounds like struck: its ground kind.
const GROUND: StringName = &"wood"
## The rails' levels: the upper and the lower.
const UPPER: int = 0
const LOWER: int = 1
## Lengths under this, metres, are nothing.
const EPS: float = 1e-6
## How far over a whole number of spacings a stretch may measure and still be that many spans,
## metres: a layout's points are single floats, a hair off at tens of metres.
const LENGTH_SLACK: float = 1e-3
## How many times a hanging rail's reach is worked against the ground under its free end.
const HANG_ROUNDS: int = 4

## One rail as built.
class Rail:
	extends RefCounted
	## Its span (the post it starts from along the line) and its level, `UPPER` or `LOWER`.
	var span: int = 0
	var level: int = 0
	## The post each end is nailed to; `to_post` is -1 for a hanging rail's free end.
	var from_post: int = 0
	var to_post: int = 0
	## Its middle line's ends.
	var a: Vector3 = Vector3.ZERO
	var b: Vector3 = Vector3.ZERO
	## True when it hangs by one end: drawn, not colliding.
	var hanging: bool = false

## What one fence made.
class Laid:
	extends RefCounted
	## The line's length in plan, metres.
	var length: float = 0.0
	## Each post place along the line, standing or not: its foot on the ground, how far along the
	## line it is, its unit axis, the side its rails are nailed to, and its top's middle.
	var feet: PackedVector3Array = PackedVector3Array()
	var along: PackedFloat32Array = PackedFloat32Array()
	var axes: PackedVector3Array = PackedVector3Array()
	var sides: PackedVector3Array = PackedVector3Array()
	var tops: PackedVector3Array = PackedVector3Array()
	## 1 for each post that stands, 0 for one taken out.
	var standing: PackedByteArray = PackedByteArray()
	## 1 for each span (post `i` to `i + 1`) with no whole rail.
	var open: PackedByteArray = PackedByteArray()
	## The rails, whole and hanging.
	var rails: Array[Rail] = []
	## Each gap between two standing posts: where along the line it starts and ends (x, y), and its
	## clear width between the posts' faces, metres.
	var gaps: PackedVector2Array = PackedVector2Array()
	var gap_widths: PackedFloat32Array = PackedFloat32Array()
	## The most triangles one post and one rail made, and the triangles made in all.
	var post_triangles: int = 0
	var rail_triangles: int = 0
	var triangles: int = 0

var _knobs: PlaceKitPropKnobs = null
var _scale: PlaceScaleGivers = null
var _budgets: PlaceKitBudgets = null


## Makes fences from the figures `knobs`, as tall as `scale` says, held to `budgets`.
func _init(knobs: PlaceKitPropKnobs, scale: PlaceScaleGivers, budgets: PlaceKitBudgets) -> void:
	_knobs = knobs
	_scale = scale
	_budgets = budgets


## Builds fence `fence_name` with `builder` along `line` (two points or more; their x and z are
## read, the ground gives the height), `broken` in 0 to 1. `ground` is the ground to stand on; when
## null it is read from the builder's triangles. Returns what it made; null, with a line in
## `builder.check()` naming the fence, for a bad line, a bad `broken` or a post with no ground
## under it.
func fence(builder: PlaceBuilder, fence_name: StringName, line: PackedVector3Array, broken: float,
		ground: PlaceCoverGround = null) -> Laid:
	var row: PlaceKitPropKnobs.Row = _knobs.fence()
	if broken < 0.0 or broken > 1.0 or is_nan(broken):
		builder.add_problem("kit fence '%s': broken is %s, outside 0 to 1" % [fence_name, broken])
		return null
	if ground == null:
		ground = PlaceCoverGround.new(builder.triangles())
	var laid: Laid = Laid.new()
	var dirs: PackedVector3Array = _stations(laid, line, row.n(&"post_spacing"))
	if dirs.size() < 2:
		builder.add_problem("kit fence '%s': its line has no length" % fence_name)
		return null
	var lean: RandomNumberGenerator = RandomNumberGenerator.new()
	lean.seed = builder.seed_for(StringName("%s/lean" % fence_name))
	var height: float = _scale.fence_height
	for i: int in dirs.size():
		var tilt: float = deg_to_rad(lean.randf() * row.n(&"post_lean_max"))
		var bearing: float = lean.randf() * TAU
		var spot: PlaceCoverGround.Spot = ground.spot(laid.feet[i].x, laid.feet[i].z)
		if not spot.found:
			builder.add_problem("kit fence '%s': no ground under its post at %s" % [fence_name,
					PlaceBuilder.point_text(laid.feet[i])])
			return null
		laid.feet[i].y = spot.y
		var axis: Vector3 = Vector3(sin(tilt) * cos(bearing), cos(tilt), sin(tilt) * sin(bearing))
		var forward: Vector3 = (dirs[i] - axis * dirs[i].dot(axis)).normalized()
		laid.axes.append(axis)
		laid.sides.append(forward.cross(axis))
		laid.tops.append(laid.feet[i] + axis * height)
	var chance: RandomNumberGenerator = RandomNumberGenerator.new()
	chance.seed = builder.seed_for(StringName("%s/broken" % fence_name))
	_break(laid, broken, row, chance)
	var kept_tile: String = builder.current_tile()
	var kept_ground: StringName = builder.current_ground()
	builder.tile(row.path(&"tile"))
	builder.ground(GROUND)
	for i: int in laid.feet.size():
		if laid.standing[i] == 0:
			continue
		var made: int = _post(builder, laid, i, row)
		laid.post_triangles = maxi(laid.post_triangles, made)
		laid.triangles += made
		_hold(builder, POST_KIND, "%s/post_%d" % [fence_name, i], made)
	for i: int in laid.open.size():
		# Every span draws its hanging rail's chance, hung or not.
		var hang: float = chance.randf()
		var from_far: bool = chance.randi() % 2 == 1
		var level: int = chance.randi() % 2
		if laid.open[i] == 0:
			for whole: int in [UPPER, LOWER]:
				_rail(builder, fence_name, laid, i, i, i + 1, whole, false, row, ground)
		elif hang < row.n(&"hang_chance"):
			var from: int = i + 1 if from_far else i
			var to: int = i if from_far else i + 1
			if laid.standing[from] == 1:
				_rail(builder, fence_name, laid, i, from, to, level, true, row, ground)
	builder.tile(kept_tile)
	if kept_ground != &"":
		builder.ground(kept_ground)
	return laid


## Returns half a post's width `h` metres up post `i`'s axis from its foot.
func half_width(laid: Laid, i: int, h: float) -> float:
	var row: PlaceKitPropKnobs.Row = _knobs.fence()
	var sunk: float = row.n(&"post_sink") / laid.axes[i].y
	return row.n(&"post_width") * 0.5 * lerpf(1.0, row.n(&"post_taper"), (h + sunk) / (_scale.fence_height + sunk))


## Returns how far up a post's axis from its foot the rail at `level` is nailed, metres.
func rail_height(level: int) -> float:
	var row: PlaceKitPropKnobs.Row = _knobs.fence()
	if level == UPPER:
		return _scale.fence_height - row.n(&"rail_top_drop")
	return _scale.fence_height * row.n(&"rail_low_share")


# Sets the post places of `line` in `laid` (feet at height 0, how far along) and returns the line's
# direction at each: a stretch's own within it, the mean of the two at a point between stretches.
func _stations(laid: Laid, line: PackedVector3Array, spacing: float) -> PackedVector3Array:
	var dirs: PackedVector3Array = PackedVector3Array()
	var run: float = 0.0
	var last: Vector3 = Vector3.ZERO
	var last_dir: Vector3 = Vector3.ZERO
	for k: int in line.size() - 1:
		var a: Vector3 = Vector3(line[k].x, 0.0, line[k].z)
		var b: Vector3 = Vector3(line[k + 1].x, 0.0, line[k + 1].z)
		var length: float = a.distance_to(b)
		if length < EPS:
			continue
		var dir: Vector3 = (b - a) / length
		var spans: int = maxi(1, ceili((length - LENGTH_SLACK) / spacing))
		for j: int in spans:
			var turned: Vector3 = dir
			if j == 0 and last_dir != Vector3.ZERO and (last_dir + dir).length() > EPS:
				turned = (last_dir + dir).normalized()
			laid.feet.append(a.lerp(b, float(j) / float(spans)))
			laid.along.append(run + length * float(j) / float(spans))
			dirs.append(turned)
		run += length
		last = b
		last_dir = dir
	if dirs.is_empty():
		return dirs
	laid.feet.append(last)
	laid.along.append(run)
	dirs.append(last_dir)
	laid.length = run
	return dirs


# Says which spans of `laid` are open and which posts stand, by `chance`, and lists its gaps.
func _break(laid: Laid, broken: float, row: PlaceKitPropKnobs.Row, chance: RandomNumberGenerator) -> void:
	var count: int = laid.feet.size()
	var spans: int = count - 1
	var width: float = row.n(&"post_width")
	laid.standing.resize(count)
	laid.standing.fill(1)
	laid.open.resize(spans)
	laid.open.fill(0)
	if broken <= 0.0:
		return
	var limit: float = row.n(&"gap_every") - 2.0 * row.n(&"gap_min")
	var closed_run: float = 0.0
	var wide: PackedInt32Array = PackedInt32Array()
	var opened: int = 0
	for i: int in spans:
		var length: float = laid.along[i + 1] - laid.along[i]
		var want: bool = chance.randf() < broken
		var counts: bool = length - width >= row.n(&"gap_min")
		if counts:
			wide.append(i)
		if want or closed_run + length > limit:
			laid.open[i] = 1
		if laid.open[i] == 1 and counts:
			closed_run = 0.0
			opened += 1
		else:
			closed_run += length
	var pick: int = chance.randi()
	if opened == 0:
		laid.open[wide[pick % wide.size()] if not wide.is_empty() else pick % spans] = 1
	# A post between two open spans goes by chance, or because the gap before it is still too
	# narrow, where the gap it leaves is no wider than the most.
	var last_standing: int = 0
	for i: int in range(1, count - 1):
		var draw: float = chance.randf()
		if laid.open[i - 1] == 1 and laid.open[i] == 1:
			var from: float = laid.along[last_standing]
			var narrow: bool = laid.along[i] - from - width < row.n(&"gap_min")
			if laid.along[i + 1] - from - width <= row.n(&"gap_max") and (narrow or draw < broken):
				laid.standing[i] = 0
				continue
		last_standing = i
	var first_draw: float = chance.randf()
	var last_draw: float = chance.randf()
	_list_gaps(laid, width)
	if laid.gaps.size() >= 3:
		if laid.open[0] == 1 and first_draw < broken:
			laid.standing[0] = 0
		if laid.open[spans - 1] == 1 and last_draw < broken:
			laid.standing[count - 1] = 0
		_list_gaps(laid, width)


# Lists `laid`'s gaps: each run of open spans between two standing posts.
func _list_gaps(laid: Laid, width: float) -> void:
	laid.gaps = PackedVector2Array()
	laid.gap_widths = PackedFloat32Array()
	var from: int = -1
	for i: int in laid.feet.size():
		if laid.standing[i] == 0:
			continue
		if from >= 0 and laid.open[from] == 1:
			laid.gaps.append(Vector2(laid.along[from], laid.along[i]))
			laid.gap_widths.append(laid.along[i] - laid.along[from] - width)
		from = i


# Builds post `i` of `laid`: four tapered sides and a top, its base open under the ground.
func _post(builder: PlaceBuilder, laid: Laid, i: int, row: PlaceKitPropKnobs.Row) -> int:
	var axis: Vector3 = laid.axes[i]
	var side: Vector3 = laid.sides[i]
	var forward: Vector3 = axis.cross(side)
	var base: Vector3 = laid.feet[i] - axis * (row.n(&"post_sink") / axis.y)
	var top: Vector3 = laid.tops[i]
	var low: float = row.n(&"post_width") * 0.5
	var high: float = low * row.n(&"post_taper")
	var foot_ring: PackedVector3Array = PackedVector3Array()
	var top_ring: PackedVector3Array = PackedVector3Array()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		foot_ring.append(base + forward * corner.x * low + side * corner.y * low)
		top_ring.append(top + forward * corner.x * high + side * corner.y * high)
	var made: int = 0
	for c: int in 4:
		var next: int = (c + 1) % 4
		var out: Vector3 = (foot_ring[c] + foot_ring[next]) * 0.5 - base
		made += builder.quad(SHADER, foot_ring[c], foot_ring[next], top_ring[next], top_ring[c], out)
	made += builder.quad(SHADER, top_ring[0], top_ring[1], top_ring[2], top_ring[3], axis)
	return made


# Builds the rail of span `span` at `level` from post `from` to post `to`: whole, nailed to both;
# or `hanging` from `from` alone, its far end on the ground toward `to`, colliding with nothing.
func _rail(builder: PlaceBuilder, fence_name: StringName, laid: Laid, span: int, from: int, to: int, level: int,
		hanging: bool, row: PlaceKitPropKnobs.Row, ground: PlaceCoverGround) -> void:
	var h: float = rail_height(level)
	var half_high: float = row.n(&"rail_height") * 0.5
	var half_thick: float = row.n(&"rail_thick") * 0.5
	var a: Vector3 = _nail(laid, from, h, row)
	var b: Vector3 = _nail(laid, to, h, row)
	var up: Vector3 = laid.axes[from] + laid.axes[to]
	if hanging:
		var length: float = a.distance_to(b)
		var toward: Vector3 = Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()
		var reach: float = length
		var rest: float = laid.feet[to].y
		for n: int in HANG_ROUNDS:
			var spot: PlaceCoverGround.Spot = ground.spot(a.x + toward.x * reach, a.z + toward.z * reach)
			rest = (spot.y if spot.found else laid.feet[to].y) + half_high
			reach = sqrt(maxf(length * length - (a.y - rest) * (a.y - rest), 0.0))
		b = Vector3(a.x + toward.x * reach, rest, a.z + toward.z * reach)
		up = laid.axes[from]
	var along: Vector3 = (b - a).normalized()
	up = up - along * up.dot(along)
	up = up.normalized() if up.length() > EPS else laid.sides[from]
	var across: Vector3 = along.cross(up)
	var near: PackedVector3Array = PackedVector3Array()
	var far: PackedVector3Array = PackedVector3Array()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var off: Vector3 = across * corner.x * half_thick + up * corner.y * half_high
		near.append(a + off)
		far.append(b + off)
	var solid: bool = not hanging
	var made: int = 0
	for c: int in 4:
		var next: int = (c + 1) % 4
		var out: Vector3 = (near[c] + near[next]) * 0.5 - a
		made += builder.quad(SHADER, near[c], near[next], far[next], far[c], out, solid)
	made += builder.quad(SHADER, near[0], near[1], near[2], near[3], -along, solid)
	made += builder.quad(SHADER, far[0], far[1], far[2], far[3], along, solid)
	var rail: Rail = Rail.new()
	rail.span = span
	rail.level = level
	rail.from_post = from
	rail.to_post = -1 if hanging else to
	rail.a = a
	rail.b = b
	rail.hanging = hanging
	laid.rails.append(rail)
	laid.rail_triangles = maxi(laid.rail_triangles, made)
	laid.triangles += made
	_hold(builder, RAIL_KIND, "%s/rail_%d_%s" % [fence_name, span, "upper" if level == UPPER else "lower"], made)


# Where a rail's middle line meets post `i`, `h` up its axis: beside the face its rails are nailed to.
func _nail(laid: Laid, i: int, h: float, row: PlaceKitPropKnobs.Row) -> Vector3:
	return laid.feet[i] + laid.axes[i] * h + laid.sides[i] * (half_width(laid, i, h) + row.n(&"rail_thick") * 0.5
			+ row.n(&"rail_stand_off"))


# Holds one post or rail to its budget row, a line in the builder's check when it is over.
func _hold(builder: PlaceBuilder, kind: StringName, piece_name: String, made: int) -> void:
	var line: String = _budgets.over(kind, StringName(piece_name), made, 1.0)
	if line != "":
		builder.add_problem(line)
