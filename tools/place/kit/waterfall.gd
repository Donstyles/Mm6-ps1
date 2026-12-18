## A waterfall (place pipeline story 030, lead rulings 2 to 4 and 6): a sheet of falling water from
## a lip to a pool's surface, two thin side strands, a short run-in over the lip, and mist at the
## foot. All of it is drawn by `SHADER` (ADR-0002's plain fall shader, which scrolls a sheet by
## `world_time`), collides with nothing and is never walked. `PlaceBuilder.waterfall` lays what
## `plan` returns; this class reads triangles and makes shapes, and names no builder.
##
## **The line.** `line_top` runs with the water: two points or more, the last on the lip, each at
## the water's height there. The fall leaves the lip along the last stretch's direction in plan and
## is `width` metres across, centred on the lip.
##
## **The sheet follows the cliff.** It drops `drop` metres in `fall_rows` rows, closer together
## near the lip so it curves (row k of n is `(k / n)^2` of the way down). At each row the cliff's
## face is sought: the first solid face met going out from under the lip at that height, within
## `fall_probe_reach`. The row stands `fall_face_clear` off it at the lip, growing to `fall_bow` at
## the foot, and never nearer the lip than the row above, so the sheet bows out and does not cut
## the rock. Its middle stands a little farther out than its sides, so it is not flat across.
## Texture coordinates are metres (across, and down along the sheet's own length from the run-in's
## start), so the tile does not stretch and its scroll runs down the fall. The cover thins to
## `fall_edge_alpha` at the sides and `fall_foot_alpha` at the foot.
##
## **The strands** are `fall_strand_width` wide, `fall_strand_gap` outside each edge, each on its
## own reading of the face and bowed `fall_strand_bow_share` as far, so they lie behind the sheet.
##
## **The run-in** lies along `line_top` up to the lip, its cover rising from nothing at its start.
##
## **The pool is checked** (ruling 3). Under the foot's middle and both its ends there must be a
## water surface `PlaceBuilder.water` or `pool` laid, within `fall_foot_within` of the foot's
## height (the lip's less `drop`), and of ground kind `deep_water` (story 027's rule). The foot is
## then drawn `fall_foot_sink` under that surface.
##
## **Mist** (ruling 4): `mist_cards` cards standing on the pool `mist_out` past the foot, wound so
## their front faces down the flow (to an eye across the pool), `mist_width_share` of the fall
## across and `PlaceKitFallKnobs.mist_height` high, drawn with `MIST_TILE`, lit as the water at
## the foot is (`BuilderTriangle.foot_lit`).
##
## Refused (a line naming the fall, nothing laid): a line under two points or with no last
## stretch in plan, a line that rises along the flow, a drop or width not above 0, a param it does
## not know or of the wrong kind, a pool fault, more than `fall_triangles_max` triangles.
##
## Params: `bow` (metres, in place of `fall_bow`), `rows` (in place of `fall_rows`), `mist`
## (false leaves the mist out).
##
## Example:
## ```
## var plan := PlaceKitWaterfall.plan(&"gorge_fall", line, 13.5, 4.0, {}, knobs, builder.triangles())
## if plan.problems.is_empty(): for face in plan.faces: ...
## ```
class_name PlaceKitWaterfall
extends RefCounted

## The shader every face is drawn with (ADR-0002 Decision 5's falls and mist row).
const SHADER: StringName = &"spatial_env_fall"
## The sheet's tile and the mist's (`tools/art/water_tiles.py`).
const FALL_TILE: String = "res://assets/art/world/tiles/fall.png"
const MIST_TILE: String = PlaceMaterialsStore.MIST_TILE
## The ground kind the water under the foot must have (story 027).
const DEEP: StringName = &"deep_water"
## What a face belongs to.
const SHEET: StringName = &"sheet"
const STRAND: StringName = &"strand"
const RUN_IN: StringName = &"run_in"
const MIST: StringName = &"mist"
## The params read, and each one's kinds.
const PARAMS: Dictionary[String, Array] = {"bow": [TYPE_FLOAT, TYPE_INT], "rows": [TYPE_INT, TYPE_FLOAT], "mist": [TYPE_BOOL]}
## The sheet's columns: one for each of these metres of width, at least `COLUMNS_MIN`.
const COLUMN_METRES: float = 1.4
const COLUMNS_MIN: int = 2
## How much farther out the sheet's middle stands than its sides, as a share of its bow.
const BULGE_SHARE: float = 0.3
## How far a line may rise along the flow before it is refused, metres.
const RISE_SLACK: float = 0.05
## How far over a row's own height its face is sought, metres: the foot's row lies on the pool's
## surface, where the shore is, and is read just over it.
const PROBE_LIFT: float = 0.05
## The second mist card: its turn off the first, radians, and its size and step out as shares.
const SECOND_TURN: float = 0.6
const SECOND_SIZE: float = 0.75
const SECOND_OUT: float = 1.6
## How far a strand's texture is moved across from the sheet's, metres, so they do not match.
const STRAND_SHIFT: float = 0.7


## One triangle to lay: corners in the engine's front-face order.
class Face:
	extends RefCounted
	var a: Vector3 = Vector3.ZERO
	var b: Vector3 = Vector3.ZERO
	var c: Vector3 = Vector3.ZERO
	## Texture coordinates at a, b and c: metres, or 0 to 1 on mist.
	var uvs: PackedVector2Array = PackedVector2Array()
	## The cover at a, b and c (`BuilderTriangle.covers`).
	var covers: PackedFloat32Array = PackedFloat32Array()
	## `SHEET`, `STRAND`, `RUN_IN` or `MIST`.
	var piece: StringName = &""

	## Returns the front face's unit direction.
	func facing() -> Vector3:
		return (c - a).cross(b - a).normalized()


## What `plan` worked out.
class Plan:
	extends RefCounted
	## The fall's name.
	var fall_name: StringName = &""
	## One line a refusal; empty when the fall may be laid.
	var problems: PackedStringArray = PackedStringArray()
	## The triangles, in order: run-in, sheet, strands, mist.
	var faces: Array[Face] = []
	## The lip's middle, the unit direction the water leaves it in plan, and the unit direction across.
	var lip: Vector3 = Vector3.ZERO
	var flow: Vector3 = Vector3.ZERO
	var across: Vector3 = Vector3.ZERO
	## The middle of the sheet's foot as drawn, and the water surface's height found under it.
	var foot: Vector3 = Vector3.ZERO
	var surface: float = 0.0
	## How far the foot asked for (the lip less the drop) stood off that surface, metres.
	var foot_gap: float = 0.0
	## The depth of water under the foot's middle, metres (the mean of the surface face's corners).
	var pool_depth: float = 0.0
	## The sheet's middle line, lip to foot, one point a row.
	var profile: PackedVector3Array = PackedVector3Array()
	## How far out from the lip the cliff's face was found at each row, metres.
	var face_out: PackedFloat32Array = PackedFloat32Array()
	## The mist's height, metres (0 with none), and where it reads its light.
	var mist_height: float = 0.0
	var mist_foot: Vector3 = Vector3.ZERO

	## Returns how many faces belong to `piece`.
	func count(piece: StringName) -> int:
		var out: int = 0
		for face: Face in faces:
			out += 1 if face.piece == piece else 0
		return out


## Plans the waterfall `fall_name` against what `triangles` (a builder's, so far) hold: the cliff
## under the lip and the pool under the foot. See the class comment for the shapes and refusals.
static func plan(fall_name: StringName, line_top: PackedVector3Array, drop: float, width: float, params: Dictionary,
		knobs: PlaceKitFallKnobs, triangles: Array[BuilderTriangle]) -> Plan:
	var out: Plan = Plan.new()
	out.fall_name = fall_name
	var head: String = "waterfall '%s':" % fall_name
	for key: Variant in params:
		if not PARAMS.has(str(key)):
			out.problems.append("%s param '%s' is not one a waterfall takes (%s)" % [head, key, ", ".join(PARAMS.keys())])
		elif not PARAMS[str(key)].has(typeof(params[key])):
			out.problems.append("%s param '%s' is %s, not the kind it takes" % [head, key, params[key]])
	if drop <= 0.0 or width <= 0.0:
		out.problems.append("%s a drop of %s m and a width of %s m; both above 0" % [head, drop, width])
	if line_top.size() < 2:
		out.problems.append("%s its line has %d points; two or more, the last on the lip" % [head, line_top.size()])
		return out
	var lip: Vector3 = line_top[line_top.size() - 1]
	var last: Vector3 = lip - line_top[line_top.size() - 2]
	var flow: Vector3 = Vector3(last.x, 0.0, last.z)
	if flow.length() < 1e-6:
		out.problems.append("%s its line's last stretch has no length in plan, so the fall has no direction" % head)
		return out
	for i: int in line_top.size() - 1:
		if line_top[i + 1].y > line_top[i].y + RISE_SLACK:
			out.problems.append("%s its line rises %.2f m from point %d to point %d; water runs downhill"
					% [head, line_top[i + 1].y - line_top[i].y, i, i + 1])
	var bow: float = float(params.get("bow", knobs.n("fall_bow")))
	var rows: int = int(params.get("rows", knobs.whole("fall_rows")))
	if bow <= 0.0 or rows < PlaceKitFallKnobs.ROWS_MIN:
		out.problems.append("%s a bow of %s m in %d rows; a bow above 0 and %d rows or more"
				% [head, bow, rows, PlaceKitFallKnobs.ROWS_MIN])
	if not out.problems.is_empty():
		return out
	flow = flow.normalized()
	var across: Vector3 = Vector3(-flow.z, 0.0, flow.x)
	out.lip = lip
	out.flow = flow
	out.across = across
	var half: float = width * 0.5
	var reach: float = knobs.n("fall_probe_reach")
	var solid: Array[BuilderTriangle] = _near(triangles, lip, flow, across,
			half + knobs.n("fall_strand_gap") + knobs.n("fall_strand_width"), reach, drop)

	# The pool under the foot (ruling 3), read where the sheet's middle and ends come down.
	var asked: float = lip.y - drop
	var clear: float = minf(knobs.n("fall_face_clear"), bow)
	var outs: PackedFloat32Array = _outs(solid, lip, flow, across, [-half, 0.0, half], drop, rows, clear, bow, reach,
			out.face_out)
	var foot_out: float = outs[rows]
	var worst: float = 0.0
	for share: float in [0.0, -1.0, 1.0]:
		var p: Vector3 = lip + flow * foot_out + across * half * share
		var water: BuilderTriangle = _water_under(triangles, p.x, p.z)
		var where: String = "(%.2f, %.2f, %.2f)" % [p.x, asked, p.z]
		if water == null:
			out.problems.append("%s its foot at %s is over no water: a fall drops into a pool" % [head, where])
			continue
		var level: float = PlaceCoverGround.height_on(water, p.x, p.z)
		if absf(level - asked) > knobs.n("fall_foot_within"):
			out.problems.append("%s its foot at %s is %.2f m off the water's surface at %.2f m, over the %.2f m allowed"
					% [head, where, absf(level - asked), level, knobs.n("fall_foot_within")])
		if water.ground_kind != DEEP:
			out.problems.append("%s the water under its foot at %s is '%s', not deep water" % [head, where, water.ground_kind])
		worst = maxf(worst, absf(level - asked))
		if share == 0.0:
			out.surface = level
			out.pool_depth = (water.depths[0] + water.depths[1] + water.depths[2]) / 3.0
	if not out.problems.is_empty():
		return out
	out.foot_gap = worst
	var foot_y: float = out.surface - knobs.n("fall_foot_sink")

	# The run-in, then the sheet, sharing the lip's row and one run of texture down their length.
	var columns: int = maxi(COLUMNS_MIN, ceili(width / COLUMN_METRES))
	var lateral: PackedFloat32Array = PackedFloat32Array()
	for j: int in columns + 1:
		lateral.append(lerpf(-half, half, float(j) / float(columns)))
	var full: float = knobs.n("fall_alpha")
	var edge: float = knobs.n("fall_edge_alpha")
	var grid: Array[PackedVector3Array] = []
	var v: PackedFloat32Array = PackedFloat32Array()
	var covers: Array[PackedFloat32Array] = []
	var along: float = 0.0
	for i: int in line_top.size():
		var p: Vector3 = line_top[i]
		if i == 0:
			p.y -= knobs.n("fall_run_in_sink")
		else:
			along += line_top[i].distance_to(line_top[i - 1])
		var row: PackedVector3Array = PackedVector3Array()
		var cover: PackedFloat32Array = PackedFloat32Array()
		var risen: float = float(i) / float(line_top.size() - 1)
		for j: int in columns + 1:
			row.append(p + across * lateral[j])
			cover.append((edge if j == 0 or j == columns else full) * risen)
		grid.append(row)
		covers.append(cover)
		v.append(along)
	var lip_row: int = grid.size() - 1
	var before: Vector3 = lip
	for k: int in range(1, rows + 1):
		var share: float = float(k) / float(rows)
		var y: float = lerpf(lip.y, foot_y, share * share)
		var middle: Vector3 = Vector3(lip.x, y, lip.z) + flow * outs[k]
		along += middle.distance_to(before)
		before = middle
		var row: PackedVector3Array = PackedVector3Array()
		var cover: PackedFloat32Array = PackedFloat32Array()
		for j: int in columns + 1:
			var side: float = lateral[j] / half
			var bulge: float = bow * BULGE_SHARE * share * (1.0 - side * side)
			row.append(middle + across * lateral[j] + flow * bulge)
			var here: float = edge if j == 0 or j == columns else full
			cover.append(here * (knobs.n("fall_foot_alpha") if k == rows else 1.0))
		grid.append(row)
		covers.append(cover)
		v.append(along)
		if out.profile.is_empty():
			out.profile.append(lip)
		out.profile.append(middle)
	_strip(out, grid, v, covers, lateral, 0.0, flow, lip_row)
	out.foot = Vector3(lip.x, foot_y, lip.z) + flow * outs[rows]

	# The two side strands, each on its own reading of the face, behind the sheet.
	var strand_bow: float = maxf(bow * knobs.n("fall_strand_bow_share"), clear)
	var strand_half: float = knobs.n("fall_strand_width") * 0.5
	for way: float in [-1.0, 1.0]:
		var centre: float = way * (half + knobs.n("fall_strand_gap") + strand_half)
		var found: PackedFloat32Array = PackedFloat32Array()
		var strand_outs: PackedFloat32Array = _outs(solid, lip, flow, across, [centre - strand_half, centre + strand_half],
				drop, rows, minf(clear, strand_bow), strand_bow, reach, found)
		var strand_grid: Array[PackedVector3Array] = []
		var strand_v: PackedFloat32Array = PackedFloat32Array()
		var strand_covers: Array[PackedFloat32Array] = []
		var run: float = v[lip_row]
		var last_middle: Vector3 = lip + across * centre
		for k: int in rows + 1:
			var share: float = float(k) / float(rows)
			var middle: Vector3 = Vector3(lip.x, lerpf(lip.y, foot_y, share * share), lip.z) + flow * strand_outs[k] \
					+ across * centre
			run += middle.distance_to(last_middle)
			last_middle = middle
			strand_grid.append(PackedVector3Array([middle - across * strand_half, middle + across * strand_half]))
			var here: float = knobs.n("fall_strand_alpha") * (knobs.n("fall_foot_alpha") if k == rows else 1.0)
			strand_covers.append(PackedFloat32Array([here * (0.0 if k == 0 else 1.0), here * (0.0 if k == 0 else 1.0)]))
			strand_v.append(run)
		_strip(out, strand_grid, strand_v, strand_covers, PackedFloat32Array([centre - strand_half, centre + strand_half]),
				STRAND_SHIFT * way, flow, -1)

	if bool(params.get("mist", true)):
		_mist(out, knobs, drop, width)
	if out.faces.size() > knobs.whole("fall_triangles_max"):
		out.problems.append("%s %d triangles, over the %d a waterfall may lay" % [head, out.faces.size(),
				knobs.whole("fall_triangles_max")])
		out.faces.clear()
	return out


## Returns the water surface of `triangles` (`BuilderTriangle.is_water`) that lies highest over
## (`x`, `z`), or null when none does.
static func _water_under(triangles: Array[BuilderTriangle], x: float, z: float) -> BuilderTriangle:
	var best: BuilderTriangle = null
	var best_y: float = -INF
	for t: BuilderTriangle in triangles:
		if not t.is_water():
			continue
		if minf(t.a.x, minf(t.b.x, t.c.x)) > x or maxf(t.a.x, maxf(t.b.x, t.c.x)) < x \
				or minf(t.a.z, minf(t.b.z, t.c.z)) > z or maxf(t.a.z, maxf(t.b.z, t.c.z)) < z:
			continue
		var y: float = PlaceCoverGround.height_on(t, x, z)
		if not is_nan(y) and y > best_y:
			best = t
			best_y = y
	return best


# The solid faces (never water, a fall, or walked-only) whose boxes come within the fall's reach:
# `side` across from the lip either way, `reach` along the flow and `drop` under the lip.
static func _near(triangles: Array[BuilderTriangle], lip: Vector3, flow: Vector3, across: Vector3, side: float,
		reach: float, drop: float) -> Array[BuilderTriangle]:
	var corners: PackedVector3Array = PackedVector3Array()
	for a: float in [-side, side]:
		for f: float in [0.0, reach]:
			corners.append(lip + across * a + flow * f)
	var box: AABB = AABB(corners[0] - Vector3.UP * drop, Vector3(0.0, drop, 0.0))
	for p: Vector3 in corners:
		box = box.expand(p).expand(p - Vector3.UP * drop)
	box = box.grow(0.01)
	var out: Array[BuilderTriangle] = []
	for t: BuilderTriangle in triangles:
		if not t.solid or t.walked_only or t.is_water() or t.is_fall() or t.is_sprite():
			continue
		var own: AABB = AABB(t.a, Vector3.ZERO).expand(t.b).expand(t.c)
		if own.grow(0.001).intersects(box):
			out.append(t)
	return out


# How far out from the lip each row of a strip stands (row 0 on the lip): at each row's height the
# cliff's face is the first of `solid` met going out from under the lip along `flow`, the farthest
# over the strip's `laterals`; the row stands `clear` off it at the lip, growing to `bow` at the
# foot, never nearer the lip than the row above. `face_out` takes the face's distance at each row.
static func _outs(solid: Array[BuilderTriangle], lip: Vector3, flow: Vector3, across: Vector3, laterals: Array,
		drop: float, rows: int, clear: float, bow: float, reach: float, face_out: PackedFloat32Array) -> PackedFloat32Array:
	var outs: PackedFloat32Array = PackedFloat32Array([0.0])
	face_out.clear()
	face_out.append(0.0)
	for k: int in range(1, rows + 1):
		var share: float = float(k) / float(rows)
		var y: float = lip.y - drop * share * share + PROBE_LIFT
		var face: float = 0.0
		for lateral: float in laterals:
			var from: Vector3 = Vector3(lip.x, y, lip.z) + across * lateral
			var first: float = INF
			for t: BuilderTriangle in solid:
				var hit: Variant = Geometry3D.segment_intersects_triangle(from, from + flow * reach, t.a, t.b, t.c)
				if hit != null:
					first = minf(first, (hit as Vector3).distance_to(from))
			if first < INF:
				face = maxf(face, first)
		face_out.append(face)
		outs.append(maxf(outs[k - 1], face + lerpf(clear, bow, share)))
	return outs


# Adds the faces of a strip of rows (`grid[r][j]`), front toward `toward`: texture `lateral[j] +
# shift` across and `v[r]` down, cover `covers[r][j]`. Rows up to `lip_row` are the run-in, the
# rest the sheet; `lip_row` -1 makes it a strand.
static func _strip(out: Plan, grid: Array[PackedVector3Array], v: PackedFloat32Array, covers: Array[PackedFloat32Array],
		lateral: PackedFloat32Array, shift: float, toward: Vector3, lip_row: int) -> void:
	for r: int in grid.size() - 1:
		var piece: StringName = STRAND if lip_row < 0 else (RUN_IN if r < lip_row else SHEET)
		for j: int in grid[r].size() - 1:
			var corners: Array[Vector3] = [grid[r][j], grid[r][j + 1], grid[r + 1][j + 1], grid[r + 1][j]]
			var uvs: Array[Vector2] = [Vector2(lateral[j] + shift, v[r]), Vector2(lateral[j + 1] + shift, v[r]),
					Vector2(lateral[j + 1] + shift, v[r + 1]), Vector2(lateral[j] + shift, v[r + 1])]
			var cover: Array[float] = [covers[r][j], covers[r][j + 1], covers[r + 1][j + 1], covers[r + 1][j]]
			# A run-in lies flat: its front is up. A falling row's front is down the flow.
			var front: Vector3 = Vector3.UP if piece == RUN_IN else toward
			for order: PackedInt32Array in [PackedInt32Array([0, 2, 1]), PackedInt32Array([0, 3, 2])]:
				_face(out, piece, corners, uvs, cover, order, front)


# Adds one face of `corners` in `order`, turned so its front faces `front`'s side; none for a
# triangle with no area.
static func _face(out: Plan, piece: StringName, corners: Array[Vector3], uvs: Array[Vector2], cover: Array[float],
		order: PackedInt32Array, front: Vector3) -> void:
	var ids: PackedInt32Array = order
	var normal: Vector3 = (corners[ids[2]] - corners[ids[0]]).cross(corners[ids[1]] - corners[ids[0]])
	if normal.length_squared() < 1e-12:
		return
	if normal.dot(front) < 0.0:
		ids = PackedInt32Array([order[0], order[2], order[1]])
	var face: Face = Face.new()
	face.a = corners[ids[0]]
	face.b = corners[ids[1]]
	face.c = corners[ids[2]]
	face.uvs = PackedVector2Array([uvs[ids[0]], uvs[ids[1]], uvs[ids[2]]])
	face.covers = PackedFloat32Array([cover[ids[0]], cover[ids[1]], cover[ids[2]]])
	face.piece = piece
	out.faces.append(face)


# Adds the mist cards at the foot of `out`: each stands on the water's surface, its front down the flow.
static func _mist(out: Plan, knobs: PlaceKitFallKnobs, drop: float, width: float) -> void:
	out.mist_height = knobs.mist_height(drop)
	out.mist_foot = Vector3(out.foot.x, out.surface, out.foot.z)
	var cover: float = knobs.n("mist_alpha")
	for n: int in knobs.whole("mist_cards"):
		var size: float = 1.0 if n == 0 else SECOND_SIZE
		var turn: float = 0.0 if n == 0 else SECOND_TURN
		var step: float = knobs.n("mist_out") * (1.0 if n == 0 else SECOND_OUT)
		var right: Vector3 = (out.across * cos(turn) + out.flow * sin(turn)) * width * knobs.n("mist_width_share") * 0.5 * size
		var up: Vector3 = Vector3.UP * out.mist_height * size
		var base: Vector3 = out.mist_foot + out.flow * step
		var corners: Array[Vector3] = [base - right, base + right, base + right + up, base - right + up]
		var uvs: Array[Vector2] = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for order: PackedInt32Array in [PackedInt32Array([0, 2, 1]), PackedInt32Array([0, 3, 2])]:
			_face(out, MIST, corners, uvs, [cover, cover, cover, cover], order, out.flow)
