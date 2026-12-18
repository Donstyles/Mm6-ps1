## Landmarks (place pipeline story 038, lead rulings 4 to 6): what the bake holds every landmark of
## a place to. A landmark is declared by the place script (`PlaceBuilder.landmark`) with its outline,
## a far form (`PlaceBuilder.far_form`, built by a kit piece at `PlaceKitPiece.Detail.FAR`).
##
## **In the layout** a landmark that stands in the place is an anchor mark of kind `landmark`, whose
## settings name its piece (`{"piece": "<piece name>"}`); the place script builds the piece there
## and declares the landmark by the mark's name. A point it must be seen from is an anchor mark of
## kind `overlook`, whose settings name the landmark (`{"landmark": "<landmark name>"}`). Only its
## plan matters where the place has ground: the eye is `overlook_eye_height` over the highest of the
## place's triangles on the mark's plumb line (over the mark itself where there is none).
##
## **Distinct top profiles** (ruling 5). A landmark's top profile is the upper outline of its
## silhouette from the four main directions (`PlaceKitSilhouette`), `landmark_profile_samples` across
## its width, each height a share of that width. Two landmarks whose profiles differ by less than
## `landmark_profile_gap_min` (the mean absolute difference) earn a warning naming both.
##
## **Never hidden** (ruling 6). From each overlook's eye a ray to the landmark's top (the middle of
## its outline's box, at its highest) must cross no triangle of the place before it comes within
## `overlook_clear_margin` of the outline's box (the landmark's own stones do not hide it), or the
## bake fails naming the anchor and the landmark.
##
## **A far form stands far** (ruling 23). A drawn far form is a distant silhouette on one tone; near
## the eye it is a cut-out. One whose nearest corner is under `far_form_distance_min` in plan from an
## `overlook` mark or from one of the place's cells fails the bake, naming the form and the distance
## (`distance_lines`). A far form that is not drawn (the outline of a piece that stands in the place)
## is not held to it.
##
## The figures are knobs of `place_far_forms_knobs.json`. Pure sums: nothing is written.
##
## Example:
## [codeblock]
## var warnings := PackedStringArray()
## var notes := PackedStringArray()
## var problems := PlaceKitLandmark.check(layout.marks(), builder.landmarks(), builder.far_forms(),
##		builder.triangles(), warnings, notes)
## [/codeblock]
class_name PlaceKitLandmark
extends RefCounted

## The mark kinds, and the settings each reads.
const LANDMARK_KIND: StringName = &"landmark"
const OVERLOOK_KIND: StringName = &"overlook"
const PIECE_KEY: String = "piece"
const LANDMARK_KEY: String = "landmark"
## The figures the knobs file must hold for landmarks.
const FIGURES: Array[String] = ["far_form_triangle_share", "far_form_area_share", "landmark_profile_gap_min",
		"landmark_profile_samples", "overlook_eye_height", "overlook_clear_margin", "far_form_distance_min"]
## Below this a ray runs along a triangle's plane, and a crossing this near the eye is the eye's own ground.
const EPS: float = 1e-7
const NEAR_EYE: float = 1e-3
## How far over and under the place a plumb line is dropped from, metres.
const PLUMB: float = 10000.0


## Reads the far forms knobs at `path` (`PlaceKitFarLayer.read_knobs`) and holds them to `FIGURES`.
## A fault appends a line to `problems` and answers an empty dictionary.
static func read_knobs(path: String, problems: PackedStringArray) -> Dictionary:
	var knobs: Dictionary = PlaceKitFarLayer.read_knobs(path, problems)
	if knobs.is_empty():
		return knobs
	var faults: int = problems.size()
	for key: String in FIGURES:
		if not (knobs.get(key) is float) or float(knobs[key]) <= 0.0:
			problems.append("far forms: knob '%s' is missing or not above 0 in %s" % [key, path])
	return knobs if problems.size() == faults else {}


## Returns the box round `corners`.
static func box_of(corners: PackedVector3Array) -> AABB:
	if corners.is_empty():
		return AABB()
	var box: AABB = AABB(corners[0], Vector3.ZERO)
	for corner: Vector3 in corners:
		box = box.expand(corner)
	return box


## Returns the top of the outline `corners`: the middle of its box, at its highest.
static func top_of(corners: PackedVector3Array) -> Vector3:
	var box: AABB = box_of(corners)
	return Vector3(box.get_center().x, box.end.y, box.get_center().z)


## Returns the four top profiles of outline `corners` (one for each of `PlaceKitSilhouette.VIEWS`),
## `samples` across the outline's own width in each view, each height over the outline's foot a
## share of that width.
static func top_profiles(corners: PackedVector3Array, samples: int) -> Array[PackedFloat64Array]:
	var box: AABB = box_of(corners)
	var foot: Vector3 = Vector3(box.get_center().x, box.position.y, box.get_center().z)
	var out: Array[PackedFloat64Array] = []
	var by_width: Dictionary[float, Array] = {}
	for v: int in PlaceKitSilhouette.VIEWS.size():
		var right: Vector3 = PlaceKitSilhouette.VIEWS[v].cross(Vector3.UP).abs()
		var width: float = maxf(right.dot(box.size), 1e-6)
		if not by_width.has(width):
			by_width[width] = PlaceKitSilhouette.profiles_of(corners, foot, width * 0.5, width / float(maxi(samples - 1, 1)))
		var line: PackedFloat64Array = (by_width[width][v] as PackedFloat64Array).duplicate()
		for i: int in line.size():
			line[i] /= width
		out.append(line)
	return out


## Returns how far apart the top profiles of outlines `a` and `b` are: the mean absolute difference
## of their heights, a share of width, over every direction and sample.
static func profile_gap(a: PackedVector3Array, b: PackedVector3Array, samples: int) -> float:
	return PlaceKitSilhouette.difference(top_profiles(a, samples), top_profiles(b, samples))


## Returns one line for each pair of `names` whose outlines (`outlines`, in step with `names`) are
## under `landmark_profile_gap_min` apart, naming both; `notes` takes each pair's gap.
static func pair_lines(names: Array[StringName], outlines: Array[PackedVector3Array], knobs: Dictionary,
		notes: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var least: float = float(knobs["landmark_profile_gap_min"])
	for i: int in names.size():
		for k: int in range(i + 1, names.size()):
			var gap: float = profile_gap(outlines[i], outlines[k], int(knobs["landmark_profile_samples"]))
			notes.append("landmarks '%s' and '%s': their top profiles are %.3f of a width apart" % [names[i], names[k], gap])
			if gap < least:
				out.append(("landmarks '%s' and '%s': their top profiles are %.3f of a width apart, under"
						+ " landmark_profile_gap_min %.3f; from afar they read as one") % [names[i], names[k], gap, least])
	return out


## Returns "" when the ray from `eye` to the top of `outline` crosses none of `triangles` before it
## comes within `margin` of the outline's box; otherwise the line that fails the bake, naming
## overlook `anchor_name`, landmark `landmark_name` and where the ray is stopped.
static func sight_fault(anchor_name: StringName, eye: Vector3, landmark_name: StringName, outline: PackedVector3Array,
		triangles: Array[BuilderTriangle], margin: float) -> String:
	var top: Vector3 = top_of(outline)
	var ray: Vector3 = top - eye
	var reach: float = ray_entry(eye, ray, box_of(outline).grow(margin))
	var low: Vector3 = eye.min(eye + ray * reach)
	var high: Vector3 = eye.max(eye + ray * reach)
	var first: float = INF
	for t: BuilderTriangle in triangles:
		if maxf(t.a.x, maxf(t.b.x, t.c.x)) < low.x or minf(t.a.x, minf(t.b.x, t.c.x)) > high.x \
				or maxf(t.a.z, maxf(t.b.z, t.c.z)) < low.z or minf(t.a.z, minf(t.b.z, t.c.z)) > high.z \
				or maxf(t.a.y, maxf(t.b.y, t.c.y)) < low.y or minf(t.a.y, minf(t.b.y, t.c.y)) > high.y:
			continue
		var at: float = ray_crossing(eye, ray, t.a, t.b, t.c)
		if at > NEAR_EYE / maxf(ray.length(), 1e-6) and at < reach:
			first = minf(first, at)
	if first == INF:
		return ""
	var stop: Vector3 = eye + ray * first
	return ("overlook '%s': its sight of landmark '%s' is blocked %.1f m from its eye, at (%.1f, %.1f, %.1f), %.1f m short of"
			+ " the landmark's top; a landmark is never hidden from its overlook") % [anchor_name, landmark_name,
			ray.length() * first, stop.x, stop.y, stop.z, ray.length() * (1.0 - first)]


## Holds the place's landmarks (story 038, rulings 5 and 6). `marks` are the layout's
## (`PlaceLayout.marks()`), `landmarks` and `forms` the builder's (`PlaceBuilder.landmarks()` and
## `far_forms()`), `triangles` the place's. Returns one line a fault, each failing the bake: a
## landmark whose far form was never built, a `landmark` mark the script declared no landmark for,
## an `overlook` mark naming no landmark, and each overlook whose sight is blocked. `warnings` takes
## each pair too alike; `notes` the report's lines. A place with no landmark and no such mark is
## not read at all.
static func check(marks: Array[PlaceLayout.MarkRow], landmarks: Array[Dictionary], forms: Array[Dictionary],
		triangles: Array[BuilderTriangle], warnings: PackedStringArray, notes: PackedStringArray,
		knobs_path: String = PlaceKitFarLayer.FILE) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var asked: Array[PlaceLayout.MarkRow] = []
	for row: PlaceLayout.MarkRow in marks:
		if row.kind == LANDMARK_KIND or row.kind == OVERLOOK_KIND:
			asked.append(row)
	if landmarks.is_empty() and asked.is_empty():
		return problems
	var knobs: Dictionary = read_knobs(knobs_path, problems)
	if knobs.is_empty():
		return problems
	var outline_of: Dictionary[StringName, PackedVector3Array] = {}
	for form: Dictionary in forms:
		outline_of[form["name"]] = form["corners"]
	var names: Array[StringName] = []
	var outlines: Array[PackedVector3Array] = []
	for row: Dictionary in landmarks:
		if not outline_of.has(row["form"]):
			problems.append("landmark '%s': its far form '%s' was never built" % [row["name"], row["form"]])
			continue
		names.append(row["name"])
		outlines.append(outline_of[row["form"]])
		notes.append("landmark '%s': far form '%s', %d triangles" % [row["name"], row["form"],
				outline_of[row["form"]].size() / 3])
	warnings.append_array(pair_lines(names, outlines, knobs, notes))
	for row: PlaceLayout.MarkRow in asked:
		if row.kind == LANDMARK_KIND:
			if not names.has(row.name):
				problems.append("landmark mark '%s' (piece '%s'): the place script declared no landmark by its name"
						% [row.name, row.settings.get(PIECE_KEY, "")])
			continue
		var target: StringName = StringName(str(row.settings.get(LANDMARK_KEY, "")))
		var index: int = names.find(target)
		if index < 0:
			problems.append("overlook '%s' names landmark '%s', which the place does not have" % [row.name, target])
			continue
		var eye: Vector3 = stand_of(row.transform.origin, triangles) + Vector3.UP * float(knobs["overlook_eye_height"])
		var fault: String = sight_fault(row.name, eye, target, outlines[index], triangles, float(knobs["overlook_clear_margin"]))
		if fault != "":
			problems.append(fault)
		else:
			notes.append("overlook '%s': landmark '%s' is in clear sight from its eye at (%.1f, %.1f, %.1f), its top %.1f m off"
					% [row.name, target, eye.x, eye.y, eye.z, eye.distance_to(top_of(outlines[index]))])
	return problems


## Returns one line for each drawn far form of `forms` (`PlaceBuilder.far_forms()`) that stands
## nearer than `least` metres in plan to an `overlook` mark of `marks` or to one of `cells` (the
## boxes of the place's cells), naming the form, what it is too near to and the distance (story
## 038, lead ruling 23). The distance is from the form's nearest corner.
static func distance_lines(forms: Array[Dictionary], marks: Array[PlaceLayout.MarkRow], cells: Array[AABB],
		least: float) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for form: Dictionary in forms:
		if not bool(form["drawn"]):
			continue
		var corners: PackedVector3Array = form["corners"]
		for row: PlaceLayout.MarkRow in marks:
			if row.kind != OVERLOOK_KIND:
				continue
			var at: Vector3 = row.transform.origin
			var off: float = _plan_distance(corners, Rect2(at.x, at.z, 0.0, 0.0))
			if off < least:
				out.append(("far form '%s' stands %.1f m from overlook '%s', nearer than far_form_distance_min %.1f m;"
						+ " a far form stands far") % [form["name"], off, row.name, least])
		var nearest: float = INF
		for cell: AABB in cells:
			nearest = minf(nearest, _plan_distance(corners, Rect2(cell.position.x, cell.position.z, cell.size.x, cell.size.z)))
		if nearest < least:
			out.append(("far form '%s' stands %.1f m from the place's cells, nearer than far_form_distance_min %.1f m;"
					+ " a far form stands far") % [form["name"], nearest, least])
	return out


## Holds the drawn far forms of `forms` to `far_form_distance_min` of the knobs at `knobs_path`
## against the `overlook` marks of `marks` and the cells of `manifest` (`distance_lines`). Returns one
## line a fault, each failing the bake. A place with no drawn far form is not read at all.
static func check_distances(forms: Array[Dictionary], marks: Array[PlaceLayout.MarkRow], manifest: PlaceManifest,
		knobs_path: String = PlaceKitFarLayer.FILE) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var any: bool = false
	for form: Dictionary in forms:
		any = any or bool(form["drawn"])
	if not any:
		return problems
	var knobs: Dictionary = read_knobs(knobs_path, problems)
	if knobs.is_empty():
		return problems
	var cells: Array[AABB] = []
	for cell: PlaceCell in manifest.cells:
		if cell != null:
			cells.append(cell.bounds)
	return distance_lines(forms, marks, cells, float(knobs["far_form_distance_min"]))


## Returns where an overlook at `point` stands: the highest of `triangles` on its plumb line, or
## `point` itself where none is.
static func stand_of(point: Vector3, triangles: Array[BuilderTriangle]) -> Vector3:
	var from: Vector3 = Vector3(point.x, PLUMB, point.z)
	var ray: Vector3 = Vector3.DOWN * 2.0 * PLUMB
	var first: float = INF
	for t: BuilderTriangle in triangles:
		if maxf(t.a.x, maxf(t.b.x, t.c.x)) < point.x or minf(t.a.x, minf(t.b.x, t.c.x)) > point.x \
				or maxf(t.a.z, maxf(t.b.z, t.c.z)) < point.z or minf(t.a.z, minf(t.b.z, t.c.z)) > point.z:
			continue
		var at: float = ray_crossing(from, ray, t.a, t.b, t.c)
		if at >= 0.0 and at <= 1.0:
			first = minf(first, at)
	return point if first == INF else from + ray * first


# The least distance in plan (x and z) from a corner of `corners` to `plan`; INF with no corner.
static func _plan_distance(corners: PackedVector3Array, plan: Rect2) -> float:
	var least: float = INF
	for corner: Vector3 in corners:
		var dx: float = maxf(maxf(plan.position.x - corner.x, corner.x - plan.end.x), 0.0)
		var dz: float = maxf(maxf(plan.position.y - corner.z, corner.z - plan.end.y), 0.0)
		least = minf(least, Vector2(dx, dz).length())
	return least


## Returns the share of `ray` from `eye` at which it enters `box`; 1 when it never does, 0 when `eye`
## is inside. The overlook ray stops where it enters the landmark's own box (story 040 reads it too).
static func ray_entry(eye: Vector3, ray: Vector3, box: AABB) -> float:
	var enter: float = 0.0
	var leave: float = 1.0
	for axis: int in 3:
		if absf(ray[axis]) < EPS:
			if eye[axis] < box.position[axis] or eye[axis] > box.end[axis]:
				return 1.0
			continue
		var t0: float = (box.position[axis] - eye[axis]) / ray[axis]
		var t1: float = (box.end[axis] - eye[axis]) / ray[axis]
		enter = maxf(enter, minf(t0, t1))
		leave = minf(leave, maxf(t0, t1))
	return enter if enter <= leave else 1.0


## Returns the share of `ray` from `eye` at which it crosses triangle `a`, `b`, `c` (either face), or
## INF: the overlook ray's own sum (story 040's composition checks cast the same ray).
static func ray_crossing(eye: Vector3, ray: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var e1: Vector3 = b - a
	var e2: Vector3 = c - a
	var p: Vector3 = ray.cross(e2)
	var det: float = e1.dot(p)
	if absf(det) < EPS:
		return INF
	var s: Vector3 = eye - a
	var u: float = s.dot(p) / det
	if u < 0.0 or u > 1.0:
		return INF
	var q: Vector3 = s.cross(e1)
	var v: float = ray.dot(q) / det
	if v < 0.0 or u + v > 1.0:
		return INF
	return e2.dot(q) / det
