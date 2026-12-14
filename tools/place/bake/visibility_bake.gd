## The visibility table (ADR-0020 Decision 2; place pipeline story 021): for every piece, the pieces
## and far forms that may be seen from any eye in it, found by rays. Sampled, not conservative: the
## opening rays and the guard cover the likeliest misses; the CI picture check (story 077) and the
## marking mode's culling key (story 078) catch the rest.
##
## **Occluders** (step 1). A triangle occludes when it is drawn (not walked-only), is no part's, and
## its shader is opaque (`OCCLUDING_SHADERS`, ADR-0002's table: cut-outs, sprites, water, falls,
## glows, cards and sky never occlude; every door counts open). They are one static body on
## `OCCLUDER_LAYER`, one concave shape a piece, so a hit's shape index gives the hit triangle's piece.
##
## **Eye samples** (step 2). On every polygon of the rule-25 mesh (cells in key order), the points of
## the world grid of `pvs_eye_step` inside it (its middle when none is), at `pvs_eye_height` above the
## polygon and, when `pvs_jump_rise` is above 0, that much higher too. **Drop columns:** at every open
## edge of a cell's mesh (an edge of one polygon only), a ray straight down from `DROP_PROBE_OUT`
## outside its middle; a floor found more than `PlaceRule25Report.STEP_HEIGHT` below the edge gives
## points every `pvs_eye_step` from the upper eye down to the lower floor's eye. Each sample goes to
## its piece by `PieceTable.piece_at`; a sample in no piece is a fault naming it (story 068 ruling 1).
##
## **Rays** (steps 3, 4, 6). From each sample, `pvs_rays_per_sample` directions on a fixed spiral
## (golden angle; fixed in code, ADR-0020 Decision 11), turned about the vertical by an angle from
## `StableHash.stream_seed(place_seed, "pvs_eye_<index>")`, then one ray through every point of each
## opening's `pvs_opening_step` grid within `view_far_max`; each cast `view_far_max` against the
## occluders. The hit triangle's piece and every piece whose box (its room's boxes clipped to its
## cell, grown by `room_box_slack`) the segment crosses before the hit are marked; a ray that hits
## nothing marks every far-form box it reaches within `far_reach`. A sample whose piece's row is
## already full is skipped: it could add nothing.
##
## **Finish** (steps 2 and 5). Every piece sees itself; pieces whose boxes (unclipped by slack) lie
## within `pvs_guard` see each other; a piece with no sample takes the union of the rows of the
## sampled pieces whose boxes touch it.
##
## **The table.** One row a piece of `row_bytes = ceil((pieces + far_forms) / 8)` bytes; piece `p` is
## bit `p & 7` of byte `p >> 3` (story 021 lead ruling, from creature-behaviour story 102), far form
## `i` is bit `pieces + i`. Samples may be cast in any split (`cast(first, last)`) and merged
## (`merge`): the table is the same.
##
## Example:
## [codeblock]
## var vis := PlaceVisibilityBake.new(knobs, place_seed, far_reach)
## vis.set_place(cells, rooms, pieces, piece_lookup, room_box_slack)
## vis.set_occluders(points, sources, owners)
## vis.set_nav(rule25.meshes)
## var table: PackedByteArray = vis.bake(space)              # or vis.table_with(cache, space, lines)
## [/codeblock]
class_name PlaceVisibilityBake
extends RefCounted

## The format of the hash's inputs; raise it when the table's rule changes.
const FORMAT: int = 1
## The light cache's step the table is kept under (story 021 lead ruling 5).
const STEP: StringName = &"visibility"
## The collision layer the occluders stand on, apart from the bake's other bodies.
const OCCLUDER_LAYER: int = 1 << 24
## The opaque shaders of ADR-0002's table: only these occlude.
const OCCLUDING_SHADERS: Array[StringName] = [&"spatial_env_baked", &"spatial_env_blend"]
## The spiral's turn between rays, in radians: pi (3 - sqrt 5).
const GOLDEN_ANGLE: float = 2.399963229728653
## How far outside a rule-25 mesh's open edge a drop is looked for, in metres: the mesh is inset
## by the rule-25 body's 0.5 m radius, so the ledge lies about that far out.
const DROP_PROBE_OUT: float = 0.75
## Boxes this close, in metres, touch.
const TOUCH: float = 0.01
## How many faulty samples a fault line names.
const NAMED_MAX: int = 5
## A sample's kind: at the eye, at the jump rise, or down a drop column.
enum Kind { EYE, JUMP, DROP }

## The knobs, the place's seed and `far_reach` (the run-time `VisibilityKnobs`), as made.
var knobs: PlaceVisibilityKnobs = null
var place_seed: int = 0
var far_reach: float = 0.0
## The counts and the row's byte count.
var piece_count: int = 0
var far_count: int = 0
var row_bytes: int = 0
## The eye samples, their kinds (`Kind`) and pieces (-1 in none).
var samples: PackedVector3Array = PackedVector3Array()
var sample_kind: PackedByteArray = PackedByteArray()
var sample_piece: PackedInt32Array = PackedInt32Array()
## How many drop columns were found.
var drop_columns: int = 0
## Rays cast, by kind; samples skipped with a full row; the longest step-3 ray before its hit.
var spiral_rays: int = 0
var opening_rays: int = 0
var skipped_samples: int = 0
var longest_hit: float = 0.0
## The faults; any fails the bake.
var errors: PackedStringArray = PackedStringArray()

var _table: PieceTable = PieceTable.new()
var _cell_index: Dictionary[Vector2i, int] = {}
var _cell_size: float = 0.0
var _pairs: PackedInt32Array = PackedInt32Array()
var _lookup: PackedInt32Array = PackedInt32Array()
var _slack: float = 0.0
# Each piece box: its piece, its corners, and its corners grown by the slack.
var _box_piece: PackedInt32Array = PackedInt32Array()
var _box_lo: PackedVector3Array = PackedVector3Array()
var _box_hi: PackedVector3Array = PackedVector3Array()
var _grown_lo: PackedVector3Array = PackedVector3Array()
var _grown_hi: PackedVector3Array = PackedVector3Array()
# The occluders: three corners a triangle and each triangle's piece (-1 in none).
var _occ_points: PackedVector3Array = PackedVector3Array()
var _occ_piece: PackedInt32Array = PackedInt32Array()
var _lowest: float = 0.0
# Each opening's grid points (run `_open_starts[o]` to `_open_starts[o + 1]`), centre and reach.
var _open_points: PackedVector3Array = PackedVector3Array()
var _open_starts: PackedInt32Array = PackedInt32Array([0])
var _open_centre: PackedVector3Array = PackedVector3Array()
var _open_reach: PackedFloat32Array = PackedFloat32Array()
var _open_shape: PackedFloat32Array = PackedFloat32Array()
var _far_lo: PackedVector3Array = PackedVector3Array()
var _far_hi: PackedVector3Array = PackedVector3Array()
var _meshes: Dictionary[Vector2i, NavigationMesh] = {}
var _spiral: PackedVector3Array = PackedVector3Array()
var _has_sample: PackedByteArray = PackedByteArray()
# The physics side: one body, one shape a piece group, each shape's piece.
var _body: RID = RID()
var _shapes: Array[RID] = []
var _shape_piece: PackedInt32Array = PackedInt32Array()
var _state: PhysicsDirectSpaceState3D = null
var _query: PhysicsRayQueryParameters3D = null
# The rows being cast into, and how many bits each has set.
var _rows: PackedByteArray = PackedByteArray()
var _row_set: PackedInt32Array = PackedInt32Array()


## A bake with `with_knobs`, the place's seed `seed_value` and the far reach `reach` in metres.
func _init(with_knobs: PlaceVisibilityKnobs, seed_value: int, reach: float) -> void:
	knobs = with_knobs
	place_seed = seed_value
	far_reach = reach
	var count: int = knobs.pvs_rays_per_sample if knobs != null else 0
	for i: int in count:
		var y: float = 1.0 - 2.0 * (float(i) + 0.5) / float(count)
		var r: float = sqrt(maxf(0.0, 1.0 - y * y))
		var turn: float = GOLDEN_ANGLE * float(i)
		_spiral.append(Vector3(r * cos(turn), y, r * sin(turn)))


## Takes the place's cells (manifest order), rooms, pieces (two ints a piece) and `piece_lookup`, and
## `slack` (`room_box_slack`, metres). Makes each piece's boxes: its room's boxes clipped in plan to
## its cell's square.
func set_place(cells: Array[PlaceCell], rooms: Array[RoomInfo], piece_pairs: PackedInt32Array,
		lookup: PackedInt32Array, slack: float) -> void:
	_pairs = piece_pairs.duplicate()
	_lookup = lookup.duplicate()
	_slack = slack
	piece_count = piece_pairs.size() / 2
	_resize_rows()
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.cells = cells
	manifest.pieces = _pairs
	manifest.piece_lookup = _lookup
	_table.refill(manifest)
	_cell_index.clear()
	_cell_size = 0.0
	for c: int in cells.size():
		if cells[c] == null or cells[c].square.size.x <= 0.0:
			continue
		_cell_size = cells[c].square.size.x
		_cell_index[Vector2i(roundi(cells[c].square.position.x / _cell_size), roundi(cells[c].square.position.y / _cell_size))] = c
	_box_piece.clear()
	_box_lo.clear()
	_box_hi.clear()
	_grown_lo.clear()
	_grown_hi.clear()
	var grow: Vector3 = Vector3(slack, slack, slack)
	for p: int in piece_count:
		var cell: PlaceCell = cells[_pairs[p * 2]]
		var room: int = _pairs[p * 2 + 1]
		if cell == null or room < 0 or room >= rooms.size():
			continue
		var square: Rect2 = cell.square
		for box: AABB in rooms[room].boxes:
			var lo: Vector3 = Vector3(maxf(box.position.x, square.position.x), box.position.y, maxf(box.position.z, square.position.y))
			var hi: Vector3 = Vector3(minf(box.end.x, square.end.x), box.end.y, minf(box.end.z, square.end.y))
			if hi.x <= lo.x or hi.z <= lo.z:
				continue
			_box_piece.append(p)
			_box_lo.append(lo)
			_box_hi.append(hi)
			_grown_lo.append(lo - grow)
			_grown_hi.append(hi + grow)


## True when `source` occludes: drawn, no part's, and of an opaque shader (ADR-0020 Decision 2 step 1).
static func occludes(source: BuilderTriangle) -> bool:
	return source != null and source.part < 0 and not source.walked_only and OCCLUDING_SHADERS.has(source.shader)


## Takes the candidate triangles: three corners a triangle in `points`, each one's builder triangle in
## `sources` and its piece in `owners` (-1 in none). Keeps those that occlude.
func set_occluders(points: PackedVector3Array, sources: Array[BuilderTriangle], owners: PackedInt32Array) -> void:
	_occ_points.clear()
	_occ_piece.clear()
	_lowest = INF
	for t: int in sources.size():
		if not occludes(sources[t]):
			continue
		for k: int in 3:
			_occ_points.append(points[t * 3 + k])
			_lowest = minf(_lowest, points[t * 3 + k].y)
		_occ_piece.append(owners[t] if t < owners.size() else -1)
	if _occ_points.is_empty():
		_lowest = 0.0


## Takes the cut mesh's triangles as candidates (`set_occluders`): each triangle's piece is its cell's
## (by `cell_lists`, the cut's triangle lists by cell key) and its source's room. Call after `set_place`.
func take_mesh(mesh: BakeMesh, triangles: Array[BuilderTriangle], cell_lists: Dictionary[Vector2i, PackedInt32Array]) -> void:
	var points: PackedVector3Array = PackedVector3Array()
	var sources: Array[BuilderTriangle] = []
	var owners: PackedInt32Array = PackedInt32Array()
	var keys: Array[Vector2i] = cell_lists.keys()
	keys.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	for key: Vector2i in keys:
		var cell: int = _cell_index.get(key, -1)
		for t: int in cell_lists[key]:
			var source: BuilderTriangle = triangles[mesh.sources[t]]
			if not occludes(source):
				continue
			for k: int in 3:
				points.append(mesh.positions[mesh.corners[t * 3 + k]])
			sources.append(source)
			owners.append(piece_of(cell, source.room))
	set_occluders(points, sources, owners)


## Returns the piece of room `room` in the cell of index `cell`, or -1.
func piece_of(cell: int, room: int) -> int:
	if cell < 0 or cell >= _lookup.size() or room < 0:
		return -1
	var last: int = _lookup[cell + 1] if cell + 1 < _lookup.size() else piece_count
	for p: int in range(_lookup[cell], last):
		if _pairs[p * 2 + 1] == room:
			return p
	return -1


## Takes the openings: each one's grid of points on its rectangle at `pvs_opening_step`.
func set_openings(openings: Array[OpeningInfo]) -> void:
	_open_points.clear()
	_open_starts = PackedInt32Array([0])
	_open_centre.clear()
	_open_reach.clear()
	_open_shape.clear()
	var step: float = knobs.pvs_opening_step
	for opening: OpeningInfo in openings:
		var nu: int = maxi(1, ceili(opening.half_u * 2.0 / step - 1e-6))
		var nv: int = maxi(1, ceili(opening.half_v * 2.0 / step - 1e-6))
		for i: int in nu:
			for j: int in nv:
				var u: float = -opening.half_u + (float(i) + 0.5) * opening.half_u * 2.0 / float(nu)
				var v: float = -opening.half_v + (float(j) + 0.5) * opening.half_v * 2.0 / float(nv)
				_open_points.append(opening.centre + opening.axis_u * u + opening.axis_v * v)
		_open_starts.append(_open_points.size())
		_open_centre.append(opening.centre)
		_open_reach.append(Vector2(opening.half_u, opening.half_v).length())
		_open_shape.append_array(PackedFloat32Array([opening.centre.x, opening.centre.y, opening.centre.z,
				opening.normal.x, opening.normal.y, opening.normal.z, opening.axis_u.x, opening.axis_u.y, opening.axis_u.z,
				opening.axis_v.x, opening.axis_v.y, opening.axis_v.z, opening.half_u, opening.half_v,
				float(opening.room_a), float(opening.room_b)]))


## Takes the far forms' boxes (story 070 gives them); far form `i` is bit `piece_count + i`.
func set_far_boxes(boxes: Array[AABB]) -> void:
	_far_lo.clear()
	_far_hi.clear()
	for box: AABB in boxes:
		_far_lo.append(box.position)
		_far_hi.append(box.end)
	far_count = boxes.size()
	_resize_rows()


## Takes the rule-25 meshes by cell key, which the eye samples stand on.
func set_nav(meshes: Dictionary[Vector2i, NavigationMesh]) -> void:
	_meshes = meshes


## Returns the SHA-256 of what the table is made from (ADR-0020 Decision 2, "When it is rebaked"):
## the occluders and their pieces, the piece boxes, the openings, the rule-25 mesh, the pieces, the
## far-form boxes, the knobs, the slack, the far reach and the place's seed. Placements, notes and
## parts are not in it, so moving them keeps the table.
func inputs_hash() -> PackedByteArray:
	var context: HashingContext = HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	_put(context, ("place visibility %d" % FORMAT).to_utf8_buffer())
	var figures: Array = [place_seed, _slack, far_reach]
	for field: StringName in PlaceVisibilityKnobs.fields():
		figures.append(knobs.get(field))
	_put(context, var_to_bytes(figures))
	_put(context, _occ_points.to_byte_array())
	_put(context, _occ_piece.to_byte_array())
	_put(context, _box_piece.to_byte_array())
	_put(context, _box_lo.to_byte_array())
	_put(context, _box_hi.to_byte_array())
	_put(context, _open_shape.to_byte_array())
	_put(context, _pairs.to_byte_array())
	_put(context, _lookup.to_byte_array())
	_put(context, _far_lo.to_byte_array())
	_put(context, _far_hi.to_byte_array())
	for key: Vector2i in _sorted_keys():
		var mesh: NavigationMesh = _meshes[key]
		_put(context, PackedInt32Array([key.x, key.y, mesh.get_polygon_count() if mesh != null else -1]).to_byte_array())
		if mesh == null:
			continue
		_put(context, mesh.get_vertices().to_byte_array())
		for p: int in mesh.get_polygon_count():
			_put(context, mesh.get_polygon(p).to_byte_array())
	return context.finish()


## Adds the occluders to `space` as one static body on `OCCLUDER_LAYER`, one shape a piece group.
func add_bodies(space: RID) -> void:
	free_bodies()
	var order: PackedInt64Array = PackedInt64Array()
	for t: int in _occ_piece.size():
		order.append((int(_occ_piece[t]) + 1) << 32 | t)
	order.sort()
	_body = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(_body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_set_collision_layer(_body, OCCLUDER_LAYER)
	PhysicsServer3D.body_set_collision_mask(_body, 0)
	var at: int = 0
	while at < order.size():
		var owner: int = int(order[at] >> 32) - 1
		var faces: PackedVector3Array = PackedVector3Array()
		while at < order.size() and int(order[at] >> 32) - 1 == owner:
			var t: int = int(order[at] & 0xFFFFFFFF)
			faces.append(_occ_points[t * 3])
			faces.append(_occ_points[t * 3 + 1])
			faces.append(_occ_points[t * 3 + 2])
			at += 1
		var shape: RID = PhysicsServer3D.concave_polygon_shape_create()
		PhysicsServer3D.shape_set_data(shape, {"faces": faces, "backface_collision": true})
		PhysicsServer3D.body_add_shape(_body, shape)
		_shapes.append(shape)
		_shape_piece.append(owner)
	PhysicsServer3D.body_set_state(_body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D.IDENTITY)
	PhysicsServer3D.body_set_space(_body, space)
	_state = PhysicsServer3D.space_get_direct_state(space)
	_query = PhysicsRayQueryParameters3D.new()
	_query.collision_mask = OCCLUDER_LAYER
	_query.hit_back_faces = true


## Frees the occluders' body and shapes; safe to call twice.
func free_bodies() -> void:
	if _body.is_valid():
		PhysicsServer3D.free_rid(_body)
	for shape: RID in _shapes:
		PhysicsServer3D.free_rid(shape)
	_body = RID()
	_shapes.clear()
	_shape_piece.clear()
	_state = null
	_query = null


## Makes the eye samples and the drop columns and gives each its piece; a sample in no piece is a
## fault naming it. Starts a run: the cast rows, the ray figures and the faults of any run before
## are dropped, so a bake rebaked after its inputs changed keeps nothing of the last one. Needs
## `add_bodies` (the drop columns look down).
func make_samples() -> void:
	samples.clear()
	sample_kind.clear()
	sample_piece.clear()
	drop_columns = 0
	errors.clear()
	_rows.fill(0)
	_row_set.fill(0)
	spiral_rays = 0
	opening_rays = 0
	skipped_samples = 0
	longest_hit = 0.0
	var seen: Dictionary[Vector3i, bool] = {}
	var step: float = knobs.pvs_eye_step
	for key: Vector2i in _sorted_keys():
		var mesh: NavigationMesh = _meshes[key]
		if mesh == null:
			continue
		var vertices: PackedVector3Array = mesh.get_vertices()
		for p: int in mesh.get_polygon_count():
			var polygon: PackedInt32Array = mesh.get_polygon(p)
			if polygon.size() < 3:
				continue
			for floor_point: Vector3 in _grid_in(vertices, polygon, step):
				_add_eye(floor_point, seen)
		_add_drops(vertices, mesh, seen)
	_has_sample = PackedByteArray()
	_has_sample.resize(piece_count)
	var lost: PackedStringArray = PackedStringArray()
	var lost_count: int = 0
	for i: int in samples.size():
		var piece: int = _table.piece_at(samples[i])
		sample_piece.append(piece)
		if piece >= 0:
			_has_sample[piece] = 1
			continue
		lost_count += 1
		if lost.size() < NAMED_MAX:
			lost.append("%s sample %d at %s" % [["eye", "jump", "drop"][sample_kind[i]], i, samples[i]])
	if lost_count > 0:
		errors.append("visibility: %d eye samples fall in no piece (story 068 ruling 1), first %s; widen the room boxes there or the piece numbering through PlacePieces"
				% [lost_count, ", ".join(lost)])


## Casts the rays of samples `first` to `last` (not included) and returns their rows, before `finish`.
## Needs `add_bodies` and `make_samples`.
func cast(first: int, last: int) -> PackedByteArray:
	_resize_rows()
	var full: int = piece_count + far_count
	var reach: float = knobs.view_far_max
	for i: int in range(maxi(0, first), mini(last, samples.size())):
		var row: int = sample_piece[i]
		if row < 0:
			continue
		if _row_set[row] >= full:
			skipped_samples += 1
			continue
		var eye: Vector3 = samples[i]
		var seed_value: int = StableHash.stream_seed(place_seed, StringName("pvs_eye_%d" % i))
		var angle: float = float(seed_value & 0xFFFFFF) / 16777216.0 * TAU
		var c: float = cos(angle)
		var s: float = sin(angle)
		for base: Vector3 in _spiral:
			_trace(row, eye, Vector3(base.x * c - base.z * s, base.y, base.x * s + base.z * c), reach, true)
		spiral_rays += _spiral.size()
		for o: int in _open_centre.size():
			if eye.distance_to(_open_centre[o]) > reach + _open_reach[o]:
				continue
			for k: int in range(_open_starts[o], _open_starts[o + 1]):
				var toward: Vector3 = _open_points[k] - eye
				var length: float = toward.length()
				if length < 1e-4:
					continue
				_trace(row, eye, toward / length, reach, false)
				opening_rays += 1
	return _rows.duplicate()


## Returns the bitwise union of `parts` (rows from `cast` over any split of the samples).
static func merge(parts: Array[PackedByteArray]) -> PackedByteArray:
	var out: PackedByteArray = PackedByteArray()
	for part: PackedByteArray in parts:
		if out.size() < part.size():
			out.resize(part.size())
		for b: int in part.size():
			out[b] = out[b] | part[b]
	return out


## Returns the table from the cast rows `rows`: each piece sees itself, the guard's pairs see each
## other, and a piece with no sample takes the union of the rows of the sampled pieces it touches.
func finish(rows: PackedByteArray) -> PackedByteArray:
	var out: PackedByteArray = rows.duplicate()
	out.resize(piece_count * row_bytes)
	for p: int in piece_count:
		_set_bit(out, p, p)
	var guard_pairs: PackedInt32Array = _pairs_within(knobs.pvs_guard)
	for k: int in range(0, guard_pairs.size(), 2):
		_set_bit(out, guard_pairs[k], guard_pairs[k + 1])
		_set_bit(out, guard_pairs[k + 1], guard_pairs[k])
	var sampled: PackedByteArray = out.duplicate()
	var touching: PackedInt32Array = _pairs_within(TOUCH)
	for k: int in range(0, touching.size(), 2):
		for way: int in 2:
			var to: int = touching[k + way]
			var from: int = touching[k + 1 - way]
			if to < _has_sample.size() and _has_sample[to] == 0 and from < _has_sample.size() and _has_sample[from] == 1:
				for b: int in row_bytes:
					out[to * row_bytes + b] = out[to * row_bytes + b] | sampled[from * row_bytes + b]
	return out


## Bakes the whole table in `space`: the bodies, the samples, every sample's rays, the finish; frees
## the bodies. Faults are in `errors`.
func bake(space: RID) -> PackedByteArray:
	add_bodies(space)
	make_samples()
	var rows: PackedByteArray = cast(0, samples.size())
	free_bodies()
	return finish(rows)


## True when `table` (rows of `row_bytes`) marks `to` (a piece, or `piece_count + i` for far form i)
## seen from piece `from`.
func sees(table: PackedByteArray, from: int, to: int) -> bool:
	var at: int = from * row_bytes + (to >> 3)
	return from >= 0 and from < piece_count and to >= 0 and at < table.size() and (table[at] & (1 << (to & 7))) != 0


## Returns how many pieces (not far forms) each row of `table` marks.
func seen_counts(table: PackedByteArray) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for p: int in piece_count:
		var n: int = 0
		for q: int in piece_count:
			if sees(table, p, q):
				n += 1
		out.append(n)
	return out


## Returns what the report gives of the last `bake` or `cast`, beside the table: samples by kind,
## drop columns, rays by kind, samples skipped with a full row, the spiral's size and the longest
## step-3 ray before its hit. Kept with the table in the light cache, so a reused table reports them.
func figures() -> Dictionary:
	var kinds: PackedInt32Array = PackedInt32Array([0, 0, 0])
	for kind: int in sample_kind:
		kinds[kind] += 1
	return {"samples": samples.size(), "eye": kinds[Kind.EYE], "jump": kinds[Kind.JUMP], "drop": kinds[Kind.DROP],
			"drop_columns": drop_columns, "spiral_rays": spiral_rays, "opening_rays": opening_rays,
			"skipped": skipped_samples, "rays_per_sample": _spiral.size(), "longest_hit": longest_hit}


## True when `held` has every key `figures()` gives, each a number of its type.
static func figures_whole(held: Variant) -> bool:
	if not held is Dictionary:
		return false
	for key: String in ["samples", "eye", "jump", "drop", "drop_columns", "spiral_rays", "opening_rays", "skipped", "rays_per_sample"]:
		if typeof((held as Dictionary).get(key)) != TYPE_INT:
			return false
	return typeof((held as Dictionary).get("longest_hit")) == TYPE_FLOAT


## Returns the report's lines for `table`, with `held` (`figures()`, or the cached ones), had in
## `seconds`, worked or reused as `how` says: pieces, samples, rays, seen pieces per piece (median
## and largest), the time, then one line a piece seeing more than `pvs_wide_warn` of the place's pieces.
func report_lines(table: PackedByteArray, held: Dictionary, seconds: float, how: String) -> PackedStringArray:
	var counts: PackedInt32Array = seen_counts(table)
	var sorted: PackedInt32Array = counts.duplicate()
	sorted.sort()
	var median: int = sorted[(sorted.size() - 1) / 2] if not sorted.is_empty() else 0
	var largest: int = sorted[sorted.size() - 1] if not sorted.is_empty() else 0
	var out: PackedStringArray = PackedStringArray()
	out.append("visibility: %s; %d pieces, %d far forms, %d bytes a row, %d bytes; %d eye samples (%d at the eye, %d at the jump rise, %d down %d drop columns), %d skipped with a full row; %d spiral rays (%d a sample), %d opening rays; longest ray to its hit %.1f m; seen pieces per piece: median %d, largest %d; %.3f s"
			% [how, piece_count, far_count, row_bytes, table.size(), held["samples"], held["eye"], held["jump"],
			held["drop"], held["drop_columns"], held["skipped"], held["spiral_rays"], held["rays_per_sample"],
			held["opening_rays"], held["longest_hit"], median, largest, seconds])
	for p: int in counts.size():
		if float(counts[p]) > knobs.pvs_wide_warn * float(piece_count):
			out.append("visibility: piece %d (cell %d, room %d) sees %d of %d pieces, over pvs_wide_warn %s: a wall or a bend there would help"
					% [p, _pairs[p * 2], _pairs[p * 2 + 1], counts[p], piece_count, knobs.pvs_wide_warn])
	return out


## The table, reused from `cache` (`PlaceLightCache`, step `visibility`, keyed by the hex of
## `inputs_hash()`; story 021 lead ruling 5) when it holds a whole entry for these inputs, else baked
## in `space` and kept there. Appends the report's lines to `lines`, the first saying whether it was
## reused or worked and why; faults are in `errors`. A null `cache` always bakes.
func table_with(cache: PlaceLightCache, space: RID, lines: PackedStringArray) -> PackedByteArray:
	var start: int = Time.get_ticks_usec()
	var key: String = inputs_hash().hex_encode()
	var why: PackedStringArray = PackedStringArray()
	var kept: Dictionary = {}
	if cache == null:
		why.append("no light cache for this bake")
	else:
		kept = cache.entry(STEP, key, why)
	if not kept.is_empty():
		var bits: Variant = kept.get("seen_bits")
		if bits is PackedByteArray and (bits as PackedByteArray).size() == piece_count * row_bytes and figures_whole(kept.get("figures")):
			lines.append_array(report_lines(bits, kept["figures"], (Time.get_ticks_usec() - start) / 1e6,
					"reused from the light cache; inputs hash %s" % key))
			return (bits as PackedByteArray).duplicate()
		why.append("the cached visibility is damaged")
	var table: PackedByteArray = bake(space)
	var held: Dictionary = figures()
	lines.append_array(report_lines(table, held, (Time.get_ticks_usec() - start) / 1e6,
			"worked (%s); inputs hash %s" % ["; ".join(why), key]))
	if cache != null and errors.is_empty():
		cache.keep(STEP, key, {"seen_bits": table.duplicate(), "figures": held})
	return table


func _resize_rows() -> void:
	row_bytes = ceili(float(piece_count + far_count) / 8.0)
	if _rows.size() != piece_count * row_bytes:
		_rows = PackedByteArray()
		_rows.resize(piece_count * row_bytes)
		_row_set = PackedInt32Array()
		_row_set.resize(piece_count)


func _sorted_keys() -> Array[Vector2i]:
	var keys: Array[Vector2i] = _meshes.keys()
	keys.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	return keys


# The world grid points of side `step` inside the polygon in plan, on its plane; its middle when none.
func _grid_in(vertices: PackedVector3Array, polygon: PackedInt32Array, step: float) -> PackedVector3Array:
	var plan: PackedVector2Array = PackedVector2Array()
	var lo: Vector2 = Vector2(INF, INF)
	var hi: Vector2 = Vector2(-INF, -INF)
	var middle: Vector3 = Vector3.ZERO
	for v: int in polygon:
		var at: Vector2 = Vector2(vertices[v].x, vertices[v].z)
		plan.append(at)
		lo = lo.min(at)
		hi = hi.max(at)
		middle += vertices[v]
	middle /= float(polygon.size())
	var a: Vector3 = vertices[polygon[0]]
	var normal: Vector3 = (vertices[polygon[1]] - a).cross(vertices[polygon[2]] - a)
	var out: PackedVector3Array = PackedVector3Array()
	if absf(normal.y) > 1e-6:
		for gz: int in range(ceili(lo.y / step), floori(hi.y / step) + 1):
			for gx: int in range(ceili(lo.x / step), floori(hi.x / step) + 1):
				var x: float = float(gx) * step
				var z: float = float(gz) * step
				if not Geometry2D.is_point_in_polygon(Vector2(x, z), plan):
					continue
				out.append(Vector3(x, a.y - (normal.x * (x - a.x) + normal.z * (z - a.z)) / normal.y, z))
	if out.is_empty():
		out.append(middle)
	return out


func _add_eye(floor_point: Vector3, seen: Dictionary[Vector3i, bool]) -> void:
	_add_sample(floor_point + Vector3(0.0, knobs.pvs_eye_height, 0.0), Kind.EYE, seen)
	if knobs.pvs_jump_rise > 0.0:
		_add_sample(floor_point + Vector3(0.0, knobs.pvs_eye_height + knobs.pvs_jump_rise, 0.0), Kind.JUMP, seen)


func _add_sample(point: Vector3, kind: int, seen: Dictionary[Vector3i, bool]) -> void:
	var key: Vector3i = Vector3i(roundi(point.x * 100.0), roundi(point.y * 100.0), roundi(point.z * 100.0))
	if seen.has(key):
		return
	seen[key] = true
	samples.append(point)
	sample_kind.append(kind)


# The drop columns of one cell's mesh: at each open edge, a floor found more than `step_height`
# below gives points every `pvs_eye_step` from the upper eye down to the lower floor's eye.
func _add_drops(vertices: PackedVector3Array, mesh: NavigationMesh, seen: Dictionary[Vector3i, bool]) -> void:
	if _state == null:
		return
	var uses: Dictionary[Vector2i, int] = {}
	var owner: Dictionary[Vector2i, int] = {}
	var edges: Array[Vector2i] = []
	for p: int in mesh.get_polygon_count():
		var polygon: PackedInt32Array = mesh.get_polygon(p)
		for k: int in polygon.size():
			var i: int = polygon[k]
			var j: int = polygon[(k + 1) % polygon.size()]
			var edge: Vector2i = Vector2i(mini(i, j), maxi(i, j))
			if not uses.has(edge):
				edges.append(edge)
				owner[edge] = p
			uses[edge] = uses.get(edge, 0) + 1
	var eye: float = knobs.pvs_eye_height
	var step: float = knobs.pvs_eye_step
	for edge: Vector2i in edges:
		if uses[edge] != 1:
			continue
		var a: Vector3 = vertices[edge.x]
		var b: Vector3 = vertices[edge.y]
		var mid: Vector3 = (a + b) * 0.5
		var middle: Vector3 = Vector3.ZERO
		var polygon: PackedInt32Array = mesh.get_polygon(owner[edge])
		for v: int in polygon:
			middle += vertices[v]
		middle /= float(polygon.size())
		var out: Vector2 = Vector2(b.z - a.z, a.x - b.x)
		if out.length() < 1e-6:
			continue
		out = out.normalized()
		if out.dot(Vector2(mid.x - middle.x, mid.z - middle.z)) < 0.0:
			out = -out
		var probe: Vector3 = mid + Vector3(out.x, 0.0, out.y) * DROP_PROBE_OUT
		_query.from = Vector3(probe.x, mid.y + eye, probe.z)
		_query.to = Vector3(probe.x, _lowest - 1.0, probe.z)
		var hit: Dictionary = _state.intersect_ray(_query)
		var bottom: float = (hit["position"] as Vector3).y if not hit.is_empty() else _lowest
		if mid.y - bottom <= PlaceRule25Report.STEP_HEIGHT:
			continue
		drop_columns += 1
		var y: float = mid.y + eye - step
		while y > bottom + eye:
			_add_sample(Vector3(probe.x, y, probe.z), Kind.DROP, seen)
			y -= step
		_add_sample(Vector3(probe.x, bottom + eye, probe.z), Kind.DROP, seen)


# Casts one ray from `from` along unit `dir` for `length`; marks in `row` the hit triangle's piece,
# every piece box crossed before the hit and, for a spiral ray that hits nothing, the far forms.
func _trace(row: int, from: Vector3, dir: Vector3, length: float, spiral: bool) -> void:
	_query.from = from
	_query.to = from + dir * length
	var hit: Dictionary = _state.intersect_ray(_query)
	var reach: float = length
	if not hit.is_empty():
		reach = from.distance_to(hit["position"] as Vector3)
		var shape: int = int(hit["shape"])
		if shape >= 0 and shape < _shape_piece.size() and _shape_piece[shape] >= 0:
			_mark(row, _shape_piece[shape])
		if spiral:
			longest_hit = maxf(longest_hit, reach)
	var inv: Vector3 = Vector3(1.0 / dir.x if dir.x != 0.0 else 1e30, 1.0 / dir.y if dir.y != 0.0 else 1e30,
			1.0 / dir.z if dir.z != 0.0 else 1e30)
	var base: int = row * row_bytes
	for b: int in _box_piece.size():
		var p: int = _box_piece[b]
		if (_rows[base + (p >> 3)] & (1 << (p & 7))) != 0:
			continue
		if _crosses(_grown_lo[b], _grown_hi[b], from, inv, reach):
			_mark(row, p)
	if hit.is_empty():
		for f: int in far_count:
			if _crosses(_far_lo[f], _far_hi[f], from, inv, far_reach):
				_mark(row, piece_count + f)


func _mark(row: int, bit: int) -> void:
	var at: int = row * row_bytes + (bit >> 3)
	var mask: int = 1 << (bit & 7)
	if (_rows[at] & mask) == 0:
		_rows[at] = _rows[at] | mask
		_row_set[row] += 1


# Sets bit `bit` of row `row` of `table` (rows of `row_bytes`).
func _set_bit(table: PackedByteArray, row: int, bit: int) -> void:
	table[row * row_bytes + (bit >> 3)] |= 1 << (bit & 7)


# True when the segment from `from`, direction with inverse `inv`, from 0 to `reach` meets the box.
static func _crosses(lo: Vector3, hi: Vector3, from: Vector3, inv: Vector3, reach: float) -> bool:
	var t0: float = 0.0
	var t1: float = reach
	var a: float = (lo.x - from.x) * inv.x
	var b: float = (hi.x - from.x) * inv.x
	t0 = maxf(t0, minf(a, b))
	t1 = minf(t1, maxf(a, b))
	if t0 > t1:
		return false
	a = (lo.y - from.y) * inv.y
	b = (hi.y - from.y) * inv.y
	t0 = maxf(t0, minf(a, b))
	t1 = minf(t1, maxf(a, b))
	if t0 > t1:
		return false
	a = (lo.z - from.z) * inv.z
	b = (hi.z - from.z) * inv.z
	t0 = maxf(t0, minf(a, b))
	t1 = minf(t1, maxf(a, b))
	return t0 <= t1


# The pairs of pieces (two ints a pair, each pair once, lower first) with boxes within `distance`.
func _pairs_within(distance: float) -> PackedInt32Array:
	var order: Array[int] = []
	for b: int in _box_piece.size():
		order.append(b)
	order.sort_custom(func(x: int, y: int) -> bool: return _box_lo[x].x < _box_lo[y].x or (_box_lo[x].x == _box_lo[y].x and x < y))
	var found: Dictionary[Vector2i, bool] = {}
	var out: PackedInt32Array = PackedInt32Array()
	for i: int in order.size():
		var a: int = order[i]
		for j: int in range(i + 1, order.size()):
			var b: int = order[j]
			if _box_lo[b].x - _box_hi[a].x > distance:
				break
			var p: int = _box_piece[a]
			var q: int = _box_piece[b]
			if p == q:
				continue
			var gap: Vector3 = Vector3(maxf(0.0, maxf(_box_lo[a].x - _box_hi[b].x, _box_lo[b].x - _box_hi[a].x)),
					maxf(0.0, maxf(_box_lo[a].y - _box_hi[b].y, _box_lo[b].y - _box_hi[a].y)),
					maxf(0.0, maxf(_box_lo[a].z - _box_hi[b].z, _box_lo[b].z - _box_hi[a].z)))
			if gap.length() > distance:
				continue
			var pair: Vector2i = Vector2i(mini(p, q), maxi(p, q))
			if found.has(pair):
				continue
			found[pair] = true
			out.append(pair.x)
			out.append(pair.y)
	return out


# Adds `bytes` to `context` after its length (an empty array is refused by `update`).
static func _put(context: HashingContext, bytes: PackedByteArray) -> void:
	context.update(var_to_bytes(bytes.size()))
	if not bytes.is_empty():
		context.update(bytes)
