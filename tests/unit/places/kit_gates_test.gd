## Place pipeline story 046: a lattice gate is an open diagonal lattice in dark iron, at least half
## open face on, no triangle of it covering over a tenth of the opening, with a ring at 1.1 m that
## shows from both sides; a closed gate part collides on both faces, is left out of navigation and
## is its opening's door; the gate, portcullis and drawbridge pass the id check, keep their budgets
## and declare their travel, and the drawbridge's hinge lies on its frame's sill. Every figure read
## here is the shipped data's (`place_kit_gate_knobs.json`, `place_kit_budgets.json`).
extends "res://tests/support/test_case.gd"

## The story's figures.
const OPEN_LEAST: float = 0.5
const SLAB_MOST: float = 0.1
const RING_HEIGHT: float = 1.1
const HEIGHT_TOLERANCE: float = 0.001
## The raster's cell, metres, and the share of cells the two faces' coverage may differ by (cells
## whose centres fall on a silhouette's edge).
const CELL: float = 0.01
const FACE_MISMATCH_MOST: float = 0.002
## The test wall: 9 m by 6 m, 0.7 m thick, a 3 m arch springing at 2.2 m, between south (front)
## and north; the gate frame in it is 2.4 m wide.
const WALL: Dictionary = {"length": 9.0, "height": 6.0, "thick": 0.7, "room_front": &"south",
		"room_back": &"north", "opening": {"at": 4.5, "span": 3.0, "spring": 2.2}}
const SPAN: float = 2.4
const GATE_ID: String = "gate_court/gate/north"
const PORTCULLIS_ID: String = "gate_court/portcullis/inner"
const DRAWBRIDGE_ID: String = "gate_court/drawbridge/moat"
const LIST_TEXT: String = """gate_court/gate/north live gate
gate_court/portcullis/inner live portcullis
gate_court/drawbridge/moat live drawbridge
"""


# --- the lattice (criterion 1) ------------------------------------------------------------------

func test_a_lattice_gate_and_a_portcullis_face_on_are_at_least_half_open_with_no_hole_a_body_fits() -> void:
	for leaf: String in ["gate_lattice", "portcullis"]:
		var made: Dictionary = _gate(leaf)
		var rect: OpeningRect = made["rect"]
		var mask: PackedByteArray = _raster(made["builder"].triangles(), made["after_wall"], rect, 0)
		var open: float = 1.0 - _covered(mask) / float(mask.size())
		assert_ge(open, OPEN_LEAST, "%s: open fraction face on %.4f" % [leaf, open])
		var run: float = _longest_open_run(mask, rect)
		assert_true(run < 2.0 * PlacePartBake.BODY_RADIUS, "%s: the widest gap across is %.2f m" % [leaf, run])


func test_no_triangle_of_a_lattice_covers_more_than_a_tenth_of_the_opening() -> void:
	for leaf: String in ["gate_lattice", "portcullis"]:
		var made: Dictionary = _gate(leaf)
		var rect: OpeningRect = made["rect"]
		var whole: float = 4.0 * rect.half_u * rect.half_v
		var most: float = 0.0
		for t: BuilderTriangle in _part_triangles(made["builder"], 0):
			var a: Vector2 = _uv(rect, t.a)
			most = maxf(most, absf((_uv(rect, t.b) - a).cross(_uv(rect, t.c) - a)) * 0.5 / whole)
		assert_true(most > 0.0, "%s has triangles" % leaf)
		assert_le(most, SLAB_MOST, "%s: its largest triangle covers %.4f of the opening" % [leaf, most])


func test_the_ring_is_centred_1_1_m_over_the_sill_and_stands_out_of_both_faces() -> void:
	var made: Dictionary = _gate("gate_lattice")
	var gate: PlaceKitGate = made["gate"]
	var rect: OpeningRect = made["rect"]
	var sill: Vector3 = rect.centre - rect.axis_v * rect.half_v
	var range_of: Vector2i = gate.lattice_piece().last_ring_triangles()
	assert_true(range_of.y > range_of.x, "a ring was laid")
	var low: float = INF
	var high: float = -INF
	var front: float = -INF
	var back: float = INF
	for i: int in range(range_of.x, range_of.y):
		var t: BuilderTriangle = made["builder"].triangles()[i]
		for p: Vector3 in [t.a, t.b, t.c]:
			low = minf(low, (p - sill).dot(rect.axis_v))
			high = maxf(high, (p - sill).dot(rect.axis_v))
			front = maxf(front, (p - sill).dot(rect.normal))
			back = minf(back, (p - sill).dot(rect.normal))
	var height: float = (low + high) * 0.5
	assert_almost_eq(height, RING_HEIGHT, HEIGHT_TOLERANCE, "the ring's centre is %.4f m over the sill" % height)
	var knobs: PlaceKitGateKnobs = _knobs()
	assert_true(front > knobs.lattice_thick and back < -knobs.lattice_thick,
			"the ring reaches %.3f m in front and %.3f m behind; the lattice %.3f m each way" % [front, back, knobs.lattice_thick])


func test_the_ring_is_the_first_thing_seen_from_either_side() -> void:
	var made: Dictionary = _gate("gate_lattice")
	var gate: PlaceKitGate = made["gate"]
	var rect: OpeningRect = made["rect"]
	var ring: Vector2i = gate.lattice_piece().last_ring_triangles()
	var centre: Vector3 = gate.lattice_piece().last_ring_centre()
	var radius: float = _knobs().ring_radius
	for side: float in [1.0, -1.0]:
		var target: Vector3 = centre + rect.normal * side * radius
		for eye: Vector3 in [centre + rect.normal * side * 2.0, centre + rect.normal * side * 1.5 + rect.axis_v * 0.5,
				centre + rect.normal * side * 1.5 - rect.axis_u * 0.6]:
			var hit: int = _nearest(made["builder"].triangles(), eye, (target - eye).normalized())
			assert_true(hit >= ring.x and hit < ring.y,
					"from %s of the gate, the eye at %s first meets triangle %d, not the ring (%d to %d)"
					% ["the front" if side > 0.0 else "behind", eye, hit, ring.x, ring.y - 1])


func test_a_lattice_and_its_frame_are_dark_iron() -> void:
	var made: Dictionary = _gate("gate_lattice")
	var knobs: PlaceKitGateKnobs = _knobs()
	var triangles: Array[BuilderTriangle] = made["builder"].triangles()
	for i: int in range(made["after_wall"], triangles.size()):
		assert_eq(triangles[i].tile, knobs.iron_tile, "triangle %d is iron" % i)
	assert_eq(made["builder"].current_tile(), "", "the tile current before is current after")
	var image: Image = (load(knobs.iron_tile) as Texture2D).get_image()
	var sum: Vector3 = Vector3.ZERO
	for y: int in image.get_height():
		for x: int in image.get_width():
			var c: Color = image.get_pixel(x, y)
			sum += Vector3(c.r, c.g, c.b)
	var mean: Vector3 = sum / (image.get_width() * image.get_height()) * 255.0
	assert_true(mean.distance_to(Vector3(0x30, 0x28, 0x20)) < 2.0, "the iron tile's mean is %s, Iron #302820" % mean)


# --- a closed gate part (criterion 2) ------------------------------------------------------------

func test_a_closed_gate_part_collides_on_both_faces() -> void:
	for leaf: String in ["gate_lattice", "portcullis"]:
		var made: Dictionary = _gate(leaf)
		var rect: OpeningRect = made["rect"]
		var builder: PlaceBuilder = made["builder"]
		for t: BuilderTriangle in _part_triangles(builder, 0):
			assert_true(t.solid, "%s: every face collides" % leaf)
		var front: PackedByteArray = _raster(builder.triangles(), made["after_wall"], rect, 1)
		var back: PackedByteArray = _raster(builder.triangles(), made["after_wall"], rect, -1)
		var differ: int = 0
		for i: int in front.size():
			differ += 1 if front[i] != back[i] else 0
		assert_true(_covered(front) > 0.3 * front.size(), "%s: its front faces cover %d cells" % [leaf, _covered(front)])
		assert_le(differ / float(front.size()), FACE_MISMATCH_MOST,
				"%s: %d cells are covered by one face and not the other" % [leaf, differ])
		var middle: Vector3 = rect.centre
		for side: float in [1.0, -1.0]:
			var hit: int = _nearest(builder.triangles(), middle + rect.normal * side * 2.0, -rect.normal * side)
			assert_true(hit >= made["after_wall"], "%s: a ray at the leaf's middle from z %.0f meets it" % [leaf, side])
			if hit >= 0:
				var t: BuilderTriangle = builder.triangles()[hit]
				assert_true(t.solid and t.part == 0, "%s: it meets the part's solid face" % leaf)
				assert_true(t.facing().dot(rect.normal) * side > 0.0, "%s: the face it meets looks back at it" % leaf)


func test_a_gate_part_is_left_out_of_collision_cells_and_navigation() -> void:
	for leaf: String in ["gate_lattice", "portcullis", "drawbridge"]:
		var made: Dictionary = _gate(leaf)
		var builder: PlaceBuilder = made["builder"]
		var on_part: Array[BuilderTriangle] = _part_triangles(builder, 0)
		assert_true(on_part.size() > 0, "%s: the leaf is the part's" % leaf)
		var counted: int = 0
		for t: BuilderTriangle in builder.triangles():
			if t.part < 0 and PlaceCollisionBake.collides(t):
				counted += 1
		assert_eq(builder.parts().size(), 1, "%s: one part" % leaf)
		assert_true(builder.triangles().size() - made["after_wall"] > on_part.size(), "%s: a frame" % leaf)
		for t: BuilderTriangle in on_part:
			assert_false(PlaceCollisionBake.collides(t), "%s: a face of the part is not the cells' collision" % leaf)
		assert_eq(PlaceNavBake.ground_faces(builder.triangles()).size(), 3 * counted,
				"%s: navigation reads the place's own faces and none of the part's" % leaf)
		assert_eq(builder.parts()[0].style, PlacePart.Style.MOVER, "%s: a mover" % leaf)


func test_the_opening_the_frame_declares_has_the_part_as_its_door() -> void:
	for leaf: String in ["gate_lattice", "portcullis", "drawbridge"]:
		var made: Dictionary = _gate(leaf)
		var builder: PlaceBuilder = made["builder"]
		made["gate"].opening(&"south", &"north", made["rect"])

		assert_eq(builder.errors(), PackedStringArray(), "%s: no refusal" % leaf)
		var info: OpeningInfo = builder.openings()[builder.openings().size() - 1]
		assert_eq(info.door, String(builder.parts()[0].id), "%s: OpeningInfo.door is the part's id" % leaf)
		assert_eq(info.centre, (made["rect"] as OpeningRect).centre, "%s: the opening is the frame's rectangle" % leaf)


# --- the three (criterion 3) ---------------------------------------------------------------------

func test_the_three_parts_ids_pass_the_id_scan_and_the_id_list() -> void:
	var good: String = "\n".join([
		'gate.gate_lattice("%s")' % GATE_ID,
		'gate.portcullis("%s")' % PORTCULLIS_ID,
		'gate.drawbridge("%s")' % DRAWBRIDGE_ID,
		'_portcullis()',
	])
	var bad: String = "\n".join(['gate.gate_lattice(id)', 'gate.portcullis("a/%s" % side)', 'gate.drawbridge(str(n))'])
	assert_eq(PartIdScan.scan_text(good, "place.gd"), PackedStringArray(), "literal ids pass the scan")
	assert_eq(PartIdScan.scan_text(bad, "place.gd").size(), 3, "a variable, a format and a str() each fail it")

	var builder: PlaceBuilder = _builder()
	var gates: Array[PlaceKitGate] = []
	for i: int in 3:
		var gate: PlaceKitGate = PlaceKitGate.new(_knobs(), _budgets())
		gate.build(builder, Transform3D(Basis(), Vector3(10.0 * i, 0.0, 0.0)), {"span": SPAN, "height": 2.8},
				PlaceKitPiece.Detail.NEAR, &"frame")
		gates.append(gate)
	gates[0].gate_lattice(GATE_ID)
	gates[1].portcullis(PORTCULLIS_ID)
	gates[2].drawbridge(DRAWBRIDGE_ID)
	var problems: PackedStringArray = PackedStringArray()
	var listed: Array[IdEntry] = PlaceIdList.parse(LIST_TEXT, "ids.txt", problems)
	problems.append_array(PlaceIdList.check("gate_court", listed, PlaceIdList.uses_from_parts(builder.parts())))
	assert_eq(problems, PackedStringArray(), "the parts' ids and kinds match the list")


func test_frame_gate_portcullis_and_drawbridge_are_within_the_shipped_budgets() -> void:
	var budgets: PlaceKitBudgets = _budgets()
	for leaf: String in ["gate_lattice", "portcullis", "drawbridge"]:
		var made: Dictionary = _gate(leaf)
		var gate: PlaceKitGate = made["gate"]
		var piece: PlaceKitPiece = gate.lattice_piece() if leaf == "gate_lattice" \
				else (gate.portcullis_piece() if leaf == "portcullis" else gate.drawbridge_piece())
		assert_eq(made["builder"].check(), PackedStringArray(), "%s: no problem" % leaf)
		for p: PlaceKitPiece in [gate, piece]:
			var most: int = budgets.limit(p.kind(), 1.0)
			assert_true(most > 0, "kind %s has a budget" % p.kind())
			assert_true(p.last_count() > 0 and p.last_count() <= most,
					"%s: %d triangles against %d" % [p.kind(), p.last_count(), most])


func test_the_drawbridge_hinge_lies_on_its_frame_sill() -> void:
	var made: Dictionary = _gate("drawbridge")
	var gate: PlaceKitGate = made["gate"]
	var sill: PackedVector3Array = gate.sill_edge()
	var hinge: PackedVector3Array = gate.drawbridge_piece().last_hinge()
	var rect: OpeningRect = made["rect"]
	assert_eq(hinge.size(), 2, "a hinge line")
	for p: Vector3 in hinge:
		var on: Vector3 = Geometry3D.get_closest_point_to_segment(p, sill[0], sill[1])
		assert_true(p.distance_to(on) < 1e-5, "the hinge's end %s lies on the sill's edge" % p)
	var low: float = INF
	var near: float = INF
	for t: BuilderTriangle in _part_triangles(made["builder"], 0):
		for p: Vector3 in [t.a, t.b, t.c]:
			low = minf(low, (p - hinge[0]).dot(rect.axis_v))
			near = minf(near, (p - hinge[0]).dot(rect.normal))
	assert_almost_eq(low, 0.0, 1e-5, "the deck's foot is on the hinge line")
	assert_almost_eq(near, 0.0, 1e-5, "the deck's inner face is on the hinge line")


func test_each_part_declares_a_travel_whose_swept_box_holds_its_farthest_pose() -> void:
	for leaf: String in ["gate_lattice", "portcullis", "drawbridge"]:
		var made: Dictionary = _gate(leaf)
		var builder: PlaceBuilder = made["builder"]
		var rect: OpeningRect = made["rect"]
		var part: PlacePart = builder.parts()[0]
		assert_true(part.travel.length() > 0.5, "%s: travel %s is declared" % [leaf, part.travel])
		var on_part: Array[BuilderTriangle] = _part_triangles(builder, 0)
		var rest: AABB = AABB(on_part[0].a, Vector3.ZERO)
		var turned: PackedVector3Array = PackedVector3Array()
		var axis: Vector3 = rect.axis_u
		var pivot: Vector3 = rect.centre - rect.axis_v * rect.half_v
		if leaf == "gate_lattice":
			axis = rect.axis_v
			pivot -= rect.axis_u * rect.half_u
		elif leaf == "drawbridge":
			pivot = made["gate"].drawbridge_piece().last_hinge()[0]
		for t: BuilderTriangle in on_part:
			for p: Vector3 in [t.a, t.b, t.c]:
				rest = rest.expand(p)
				if leaf == "portcullis":
					turned.append(p + rect.axis_v * (2.0 * rect.half_v))
				else:
					var turn: float = -PI * 0.5 if leaf == "gate_lattice" else PI * 0.5
					turned.append(pivot + (p - pivot).rotated(axis, turn))
		var swept: AABB = rest.merge(AABB(rest.position + part.travel, rest.size)).grow(0.05)
		for p: Vector3 in turned:
			assert_true(swept.has_point(p), "%s: its farthest pose's corner %s is inside the swept box %s" % [leaf, p, swept])
			if not swept.has_point(p):
				break
		var opened: float = -INF
		for p: Vector3 in turned:
			opened = maxf(opened, (p - pivot).dot(rect.normal))
		if leaf != "portcullis":
			assert_true(opened > 1.0, "%s opens toward the frame's front, %.2f m out" % [leaf, opened])


# --- the data -------------------------------------------------------------------------------------

func test_the_shipped_gate_knobs_read_clean_and_a_bad_row_is_refused_by_field() -> void:
	assert_not_null(_knobs(), "the shipped knobs read clean")
	var row: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceKitGateKnobs.FILE))["gate"]
	for broken: Array in [["lattice_bar", 0.5], ["ring_radius", 0.01], ["ring_sides", 2.5], ["iron_tile", 3],
			["nonsense", 1.0]]:
		var bad: Dictionary = row.duplicate()
		bad[broken[0]] = broken[1]
		var problems: PackedStringArray = PackedStringArray()
		assert_null(PlaceKitGateKnobs.from_dict(bad, problems), "%s %s is refused" % broken)
		assert_true(problems.size() > 0 and " ".join(problems).contains(broken[0]),
				"the refusal names '%s': %s" % [broken[0], problems])


# --- helpers ------------------------------------------------------------------------------------

func _knobs() -> PlaceKitGateKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitGateKnobs = PlaceKitGateKnobs.read_file(PlaceKitGateKnobs.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped gate knobs read clean")
	return knobs


func _budgets() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped budgets read clean")
	return budgets


func _builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(7)
	builder.room(&"yard", [AABB(Vector3(-50, -10, -50), Vector3(100, 40, 100))] as Array[AABB], Color(0, 0, 0, 0), true)
	builder.room(&"south", [AABB(Vector3(-40, -1, 0), Vector3(80, 9, 5))] as Array[AABB])
	builder.room(&"north", [AABB(Vector3(-40, -1, -5), Vector3(80, 9, 5))] as Array[AABB])
	builder.room(&"yard")
	builder.ground(&"stone")
	return builder


# Builds the test wall with its arched opening, a frame `SPAN` wide in it and the leaf `leaf`.
# Returns the builder, the gate, the frame's rectangle and the triangle count after the wall.
func _gate(leaf: String) -> Dictionary:
	var builder: PlaceBuilder = _builder()
	var problems: PackedStringArray = PackedStringArray()
	var wall: AshlarWall = AshlarWall.new(PlaceKitWallKnobs.read_file(PlaceKitWallKnobs.FILE, &"kept", problems),
			_budgets(), PlaceKitArchKnobs.read_file(PlaceKitArchKnobs.FILE, &"kept", problems))
	wall.build(builder, Transform3D(Basis(), Vector3(-4.5, 0.0, 0.0)), WALL, PlaceKitPiece.Detail.NEAR, &"wall")
	var after_wall: int = builder.triangles().size()
	var gate: PlaceKitGate = PlaceKitGate.new(_knobs(), _budgets())
	var rect: OpeningRect = gate.gate_frame(wall, SPAN)
	assert_not_null(rect, "the frame stands in the wall's opening")
	match leaf:
		"gate_lattice":
			gate.gate_lattice(GATE_ID)
		"portcullis":
			gate.portcullis(PORTCULLIS_ID)
		"drawbridge":
			gate.drawbridge(DRAWBRIDGE_ID)
	assert_eq(builder.check(), PackedStringArray(), "%s: built with no problem" % leaf)
	return {"builder": builder, "gate": gate, "rect": rect, "after_wall": after_wall}


func _part_triangles(builder: PlaceBuilder, part: int) -> Array[BuilderTriangle]:
	var out: Array[BuilderTriangle] = []
	for t: BuilderTriangle in builder.triangles():
		if t.part == part:
			out.append(t)
	return out


static func _uv(rect: OpeningRect, p: Vector3) -> Vector2:
	return Vector2((p - rect.centre).dot(rect.axis_u) + rect.half_u, (p - rect.centre).dot(rect.axis_v) + rect.half_v)


# Rasterises the triangles from `first` on, seen face on, onto a grid of `CELL` over `rect`: a cell
# is 1 when its centre lies inside a triangle's projection. `facing` 1 or -1 keeps only triangles
# whose front looks along that side of the normal; 0 keeps all.
static func _raster(triangles: Array[BuilderTriangle], first: int, rect: OpeningRect, facing: int) -> PackedByteArray:
	var nu: int = roundi(2.0 * rect.half_u / CELL)
	var nv: int = roundi(2.0 * rect.half_v / CELL)
	var mask: PackedByteArray = PackedByteArray()
	mask.resize(nu * nv)
	for index: int in range(first, triangles.size()):
		var t: BuilderTriangle = triangles[index]
		var look: float = t.facing().dot(rect.normal)
		if facing != 0 and look * facing <= 1e-6:
			continue
		var p: Array[Vector2] = [_uv(rect, t.a), _uv(rect, t.b), _uv(rect, t.c)]
		var v_lo: float = minf(p[0].y, minf(p[1].y, p[2].y))
		var v_hi: float = maxf(p[0].y, maxf(p[1].y, p[2].y))
		for j: int in range(maxi(0, ceili(v_lo / CELL - 0.5)), mini(nv, floori(v_hi / CELL - 0.5) + 1)):
			var v: float = (j + 0.5) * CELL
			var u_lo: float = INF
			var u_hi: float = -INF
			for e: int in 3:
				var a: Vector2 = p[e]
				var b: Vector2 = p[(e + 1) % 3]
				if (a.y - v) * (b.y - v) > 0.0 or a.y == b.y:
					continue
				var u: float = a.x + (v - a.y) / (b.y - a.y) * (b.x - a.x)
				u_lo = minf(u_lo, u)
				u_hi = maxf(u_hi, u)
			for i: int in range(maxi(0, ceili(u_lo / CELL - 0.5)), mini(nu, floori(u_hi / CELL - 0.5) + 1)):
				mask[j * nu + i] = 1
	return mask


static func _covered(mask: PackedByteArray) -> int:
	return mask.count(1)


# The longest run of open cells along any row, metres, inside the leaf (rows clear of the gaps).
static func _longest_open_run(mask: PackedByteArray, rect: OpeningRect) -> float:
	var nu: int = roundi(2.0 * rect.half_u / CELL)
	var nv: int = mask.size() / nu
	var longest: int = 0
	for j: int in range(5, nv - 5):
		var run: int = 0
		for i: int in nu:
			run = run + 1 if mask[j * nu + i] == 0 else 0
			longest = maxi(longest, run)
	return longest * CELL


# The index of the nearest triangle a ray from `from` along `dir` meets, or -1.
static func _nearest(triangles: Array[BuilderTriangle], from: Vector3, dir: Vector3) -> int:
	var best: int = -1
	var best_d: float = INF
	for i: int in triangles.size():
		var t: BuilderTriangle = triangles[i]
		var at: Variant = Geometry3D.ray_intersects_triangle(from, dir, t.a, t.b, t.c)
		if at != null and from.distance_to(at as Vector3) < best_d:
			best_d = from.distance_to(at as Vector3)
			best = i
	return best
