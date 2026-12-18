## Composition checks a place script can ask for (place pipeline story 040, lead rulings 1 to 5):
## that a road leads the eye to a landmark, that each layer of distance is paler than the nearer one,
## and that an overlook has a landmark in clear sight. The script asks on the builder
## (`PlaceBuilder.lead_path`, `paler_layers`, `clear_overlook`, each with a `require_` twin); the
## builder only records the asking, and the bake's build step runs `check` once the pieces are laid.
## A plain asking that does not hold is a warning in the bake report; a `require_` one fails the
## bake. An asking that names a road, landmark, layer or mark the place does not have always fails.
##
## **`lead_path(road, landmark)`** (ruling 3). The road's centre line is walked toward the landmark
## (of its two directions, the one whose end is nearer it in plan) and sampled every
## `lead_sample_metres` of plan length, the eye `lead_eye_height` over the line. A sample counts
## when the line's direction there is within `lead_angle` degrees of the landmark's bearing in plan
## and the ray from the eye to the landmark's top is clear. `lead_share` of the samples must count;
## a road that falls short is named with its longest run of samples that do not, by the run's start
## and end distance along the road as walked, metres.
##
## **`paler_layers(names)`** (ruling 2). Reads each named far layer's mean haze luminance
## (`PlaceKitFarLayer.mean_luminance`) under the place's haze and names every layer that is not
## paler than the next nearer of them. No least step: that rule is story 038's (`step_lines`).
##
## **`clear_overlook(anchor, landmark)`** (rulings 2 and 4). Story 038's overlook ray from any mark
## of the layout: the eye `overlook_eye_height` over the highest of the place's triangles on the
## mark's plumb line, the ray to the landmark's top, stopped `overlook_clear_margin` short of the
## landmark's own box. What stops it is named.
##
## **What blocks a ray** (ruling 4): every laid triangle with a picture, and every cut-out card and
## sprite by its box (so foliage blocks, whatever way a card faces). A box the eye stands inside is
## the eye's own surroundings and does not block. The blocker is named by its piece: its plant's
## name, else its part's id, else the builder call that made it. Far forms and far layers are never
## among the builder's triangles, so they never block.
##
## The four lead figures are knobs of `tools/place/data/place_composition_knobs.json`; the overlook's
## two are story 038's, in `place_far_forms_knobs.json`. Pure sums: nothing is written.
##
## Example:
## [codeblock]
## var given := PlaceKitComposition.Given.new()
## given.roads = builder.road_lines()
## given.triangles = builder.triangles()
## var problems := PlaceKitComposition.check(builder.compositions(), given, warnings, notes)
## [/codeblock]
class_name PlaceKitComposition
extends RefCounted

## The knobs file and the figures it must hold.
const FILE: String = "res://tools/place/data/place_composition_knobs.json"
const SCHEMA: int = 1
const FIGURES: Array[String] = ["lead_angle", "lead_sample_metres", "lead_eye_height", "lead_share"]
## The three checks, as the builder records them, and what a `require_` twin's line starts with.
const LEAD_PATH: StringName = PlaceBuilder.LEAD_PATH
const PALER_LAYERS: StringName = PlaceBuilder.PALER_LAYERS
const CLEAR_OVERLOOK: StringName = PlaceBuilder.CLEAR_OVERLOOK
const REQUIRE: String = PlaceBuilder.REQUIRE
## Segments shorter than this in plan carry no direction, metres.
const SAME_POINT: float = 1e-6
## A road whose plan length is within this of a whole count of samples has its last one at its end, metres.
const END_SLACK: float = 1e-4
## Why a sample does not count.
enum Miss { NONE, TURNED, HIDDEN }


## What `check` reads of the place: the builder's records and the layout's marks.
class Given:
	extends RefCounted
	## Each road's centre line by name (`PlaceBuilder.road_lines()`).
	var roads: Dictionary[StringName, PackedVector3Array] = {}
	## The layout's marks (`PlaceLayout.marks()`).
	var marks: Array[PlaceLayout.MarkRow] = []
	## The builder's landmarks, far forms and far layers.
	var landmarks: Array[Dictionary] = []
	var forms: Array[Dictionary] = []
	var far_layers: Array[Dictionary] = []
	## The place's triangles, and the names `BuilderTriangle.plant` and `.part` index.
	var triangles: Array[BuilderTriangle] = []
	var plant_names: Array[StringName] = []
	var part_ids: Array[StringName] = []
	## The place's haze figures, and the eye a far layer declared with no `from` is measured from.
	var haze: HazeFigures = null
	var middle: Vector3 = Vector3.ZERO


## What can stop a ray: the place's pictured triangles and its cards' boxes, bucketed on a plan grid
## so a ray reads only what lies along it.
class Sight:
	extends RefCounted
	## The grid's cell, metres: only how fast a ray is answered hangs on it, never the answer.
	const CELL: float = 8.0

	var _triangles: Array[BuilderTriangle] = []
	var _triangle_names: PackedStringArray = PackedStringArray()
	var _boxes: Array[AABB] = []
	var _box_names: PackedStringArray = PackedStringArray()
	var _triangle_cells: Dictionary[Vector2i, Array] = {}
	var _box_cells: Dictionary[Vector2i, Array] = {}

	## Reads `triangles`: a walked-only one is left out (it has no picture), a card or sprite joins
	## the box of the call that made it, and every other is kept as it is. `plant_names` and
	## `part_ids` name them.
	func _init(triangles: Array[BuilderTriangle], plant_names: Array[StringName], part_ids: Array[StringName]) -> void:
		var box_of_call: Dictionary[String, int] = {}
		for t: BuilderTriangle in triangles:
			if t.walked_only:
				continue
			var piece: String = t.call_label()
			if t.plant >= 0 and t.plant < plant_names.size():
				piece = String(plant_names[t.plant])
			elif t.part >= 0 and t.part < part_ids.size():
				piece = String(part_ids[t.part])
			if not (t.is_card() or t.is_sprite()):
				_file(_triangle_cells, _triangles.size(), Vector2(minf(t.a.x, minf(t.b.x, t.c.x)), minf(t.a.z, minf(t.b.z, t.c.z))),
						Vector2(maxf(t.a.x, maxf(t.b.x, t.c.x)), maxf(t.a.z, maxf(t.b.z, t.c.z))))
				_triangles.append(t)
				_triangle_names.append(piece)
				continue
			var box: AABB = AABB(t.a, Vector3.ZERO).expand(t.b).expand(t.c)
			for offset: Vector2 in t.offsets:
				box = box.merge(AABB(t.a, Vector3.ZERO).grow(offset.length()))
			var key: String = "%s/%d/%d" % [t.call_label(), t.plant, t.part]
			if box_of_call.has(key):
				_boxes[box_of_call[key]] = _boxes[box_of_call[key]].merge(box)
			else:
				box_of_call[key] = _boxes.size()
				_boxes.append(box)
				_box_names.append(piece)
		for i: int in _boxes.size():
			_file(_box_cells, i, Vector2(_boxes[i].position.x, _boxes[i].position.z), Vector2(_boxes[i].end.x, _boxes[i].end.z))

	## Returns what first stops the ray from `eye` to `top` before it comes within `margin` of
	## `box` (the landmark's own): an empty dictionary when nothing does, else `name` (the piece),
	## `share` (of the ray) and `at` (the point).
	func block(eye: Vector3, top: Vector3, box: AABB, margin: float) -> Dictionary:
		var ray: Vector3 = top - eye
		var reach: float = PlaceKitLandmark.ray_entry(eye, ray, box.grow(margin))
		var near: float = PlaceKitLandmark.NEAR_EYE / maxf(ray.length(), 1e-6)
		var first: float = INF
		var who: String = ""
		var cells: Array[Vector2i] = _along(Vector2(eye.x, eye.z), Vector2(eye.x + ray.x * reach, eye.z + ray.z * reach))
		for cell: Vector2i in cells:
			for i: int in _triangle_cells.get(cell, []):
				var t: BuilderTriangle = _triangles[i]
				var at: float = PlaceKitLandmark.ray_crossing(eye, ray, t.a, t.b, t.c)
				if at > near and at < reach and at < first:
					first = at
					who = _triangle_names[i]
			for i: int in _box_cells.get(cell, []):
				var enters: float = PlaceKitLandmark.ray_entry(eye, ray, _boxes[i])
				if enters > 0.0 and enters < reach and enters < first:
					first = enters
					who = _box_names[i]
		if first == INF:
			return {}
		return {"name": who, "share": first, "at": eye + ray * first}

	# Files `index` in every cell of `cells` the plan box `low` to `high` touches.
	func _file(cells: Dictionary[Vector2i, Array], index: int, low: Vector2, high: Vector2) -> void:
		for x: int in range(floori(low.x / CELL), floori(high.x / CELL) + 1):
			for z: int in range(floori(low.y / CELL), floori(high.y / CELL) + 1):
				var cell: Vector2i = Vector2i(x, z)
				if not cells.has(cell):
					cells[cell] = []
				cells[cell].append(index)

	# The cells the plan segment `from` to `to` passes through or by.
	func _along(from: Vector2, to: Vector2) -> Array[Vector2i]:
		var out: Array[Vector2i] = []
		var low: Vector2 = from.min(to)
		var high: Vector2 = from.max(to)
		for x: int in range(floori(low.x / CELL), floori(high.x / CELL) + 1):
			for z: int in range(floori(low.y / CELL), floori(high.y / CELL) + 1):
				var middle: Vector2 = (Vector2(x, z) + Vector2(0.5, 0.5)) * CELL
				if Geometry2D.get_closest_point_to_segment(middle, from, to).distance_to(middle) <= CELL * 0.75:
					out.append(Vector2i(x, z))
		return out


## What `lead_path` found along a road: each sample's distance along the road as walked, why it does
## not count (`Miss`), and what hides the landmark there ("" where nothing does).
class Lead:
	extends RefCounted
	## Where the walk starts, and each sample.
	var start: Vector3 = Vector3.ZERO
	var alongs: PackedFloat64Array = PackedFloat64Array()
	var misses: PackedInt32Array = PackedInt32Array()
	var blockers: PackedStringArray = PackedStringArray()

	## Returns how many samples count.
	func counted() -> int:
		return misses.count(Miss.NONE)

	## Returns the share of the samples that count, 0 with no sample.
	func share() -> float:
		return float(counted()) / float(maxi(misses.size(), 1))

	## Returns the longest run of samples that do not count, the first such run when two are as
	## long: its first and last sample's index, or (-1, -1) when every sample counts.
	func longest_run() -> Vector2i:
		var best: Vector2i = Vector2i(-1, -1)
		var from: int = -1
		for i: int in misses.size() + 1:
			var missing: bool = i < misses.size() and misses[i] != Miss.NONE
			if missing and from < 0:
				from = i
			elif not missing and from >= 0:
				if best.x < 0 or i - from > best.y - best.x + 1:
					best = Vector2i(from, i - 1)
				from = -1
		return best


## Reads the composition knobs at `path`: `{"schema": 1, "knobs": {...}}` with every one of
## `FIGURES` a number above 0, `lead_angle` at most 180 and `lead_share` at most 1. A fault appends
## a line to `problems` and answers an empty dictionary.
static func read_knobs(path: String, problems: PackedStringArray) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not (parsed is Dictionary) or int((parsed as Dictionary).get("schema", 0)) != SCHEMA \
			or not ((parsed as Dictionary).get("knobs") is Dictionary):
		problems.append("composition: %s is missing or is not {\"schema\": %d, \"knobs\": {...}}" % [path, SCHEMA])
		return {}
	var knobs: Dictionary = (parsed as Dictionary)["knobs"]
	var faults: int = problems.size()
	for key: String in FIGURES:
		if not (knobs.get(key) is float) or float(knobs[key]) <= 0.0:
			problems.append("composition: knob '%s' is missing or not above 0 in %s" % [key, path])
	if problems.size() == faults and (float(knobs["lead_angle"]) > 180.0 or float(knobs["lead_share"]) > 1.0):
		problems.append("composition: lead_angle is at most 180 and lead_share at most 1 in %s" % path)
	return knobs if problems.size() == faults else {}


## Returns the middle of the box round `triangles`: the eye a far layer declared with no `from` is
## measured from at the build step, where the place has no cells yet (the saved layer's is the
## middle of the cells).
static func middle_of(triangles: Array[BuilderTriangle]) -> Vector3:
	if triangles.is_empty():
		return Vector3.ZERO
	var box: AABB = AABB(triangles[0].a, Vector3.ZERO)
	for t: BuilderTriangle in triangles:
		box = box.expand(t.a).expand(t.b).expand(t.c)
	return box.get_center()


## Returns `line` as it is walked toward `target`: reversed when its first point is the nearer to
## `target` in plan, so the walk ends at the nearer end.
static func walked_toward(line: PackedVector3Array, target: Vector3) -> PackedVector3Array:
	var out: PackedVector3Array = line.duplicate()
	if line.size() >= 2 and _plan(line[0]).distance_to(_plan(target)) < _plan(line[line.size() - 1]).distance_to(_plan(target)):
		out.reverse()
	return out


## Returns the length of `line` in plan, metres.
static func plan_length(line: PackedVector3Array) -> float:
	var total: float = 0.0
	for i: int in range(1, line.size()):
		total += _plan(line[i]).distance_to(_plan(line[i - 1]))
	return total


## Holds road centre line `line` to landmark outline `outline` (ruling 3): walks it toward the
## landmark's top and reads a sample every `lead_sample_metres` of `knobs`, the eye
## `lead_eye_height` over the line, against `sight`. `margin` is `overlook_clear_margin`.
static func lead(line: PackedVector3Array, outline: PackedVector3Array, sight: Sight, knobs: Dictionary, margin: float) -> Lead:
	var out: Lead = Lead.new()
	var top: Vector3 = PlaceKitLandmark.top_of(outline)
	var box: AABB = PlaceKitLandmark.box_of(outline)
	var walk: PackedVector3Array = walked_toward(line, top)
	if walk.size() < 2:
		return out
	out.start = walk[0]
	var step: float = float(knobs["lead_sample_metres"])
	var next: float = 0.0
	var walked: float = 0.0
	var last: Vector2 = Vector2.ZERO
	for i: int in range(1, walk.size()):
		var span: Vector2 = _plan(walk[i]) - _plan(walk[i - 1])
		if span.length() < SAME_POINT:
			continue
		while next < walked + span.length():
			_read(out, next, walk[i - 1].lerp(walk[i], (next - walked) / span.length()), span, top, box, sight, knobs, margin)
			next += step
		walked += span.length()
		last = span
	if next <= walked + END_SLACK and last != Vector2.ZERO:
		_read(out, walked, walk[walk.size() - 1], last, top, box, sight, knobs, margin)
	return out


# Reads the sample `along` metres along the walk at `point`, where the road runs along `span`, into
# `out`: turned when `span` is over `lead_angle` from the bearing of `top` in plan, else hidden
# when the ray from the eye over `point` to `top` is stopped in `sight`.
static func _read(out: Lead, along: float, point: Vector3, span: Vector2, top: Vector3, box: AABB, sight: Sight,
		knobs: Dictionary, margin: float) -> void:
	var bearing: Vector2 = _plan(top) - _plan(point)
	var miss: Miss = Miss.NONE
	var blocker: String = ""
	if bearing.length() >= SAME_POINT and absf(rad_to_deg(span.angle_to(bearing))) > float(knobs["lead_angle"]):
		miss = Miss.TURNED
	else:
		var stop: Dictionary = sight.block(point + Vector3.UP * float(knobs["lead_eye_height"]), top, box, margin)
		if not stop.is_empty():
			miss = Miss.HIDDEN
			blocker = stop["name"]
	out.alongs.append(along)
	out.misses.append(miss)
	out.blockers.append(blocker)


## Returns the line `lead_path` earns for `found` on road `road_name` and landmark `landmark_name`
## under `knobs`: in `passes` when `lead_share` of the samples count, else in `faults`, naming the
## longest run that does not by its start and end along the road, metres.
static func lead_line(road_name: StringName, landmark_name: StringName, found: Lead, knobs: Dictionary,
		passes: PackedStringArray, faults: PackedStringArray) -> void:
	var head: String = ("road '%s' leads the eye to landmark '%s' at %d of %d samples, a share of %.2f (lead_share asks %.2f),"
			+ " walked from (%.1f, %.1f)") % [road_name, landmark_name, found.counted(), found.misses.size(), found.share(),
			float(knobs["lead_share"]), found.start.x, found.start.z]
	if not found.misses.is_empty() and found.share() >= float(knobs["lead_share"]):
		passes.append(head)
		return
	var run: Vector2i = found.longest_run()
	if run.x < 0:
		faults.append("%s; it is too short for a sample" % head)
		return
	var turned: int = 0
	var hidden: int = 0
	var by: String = ""
	for i: int in range(run.x, run.y + 1):
		turned += 1 if found.misses[i] == Miss.TURNED else 0
		hidden += 1 if found.misses[i] == Miss.HIDDEN else 0
		if by.is_empty():
			by = found.blockers[i]
	faults.append(("%s; its longest stretch that does not runs from %.1f m to %.1f m along it (%d samples: %d turned more than"
			+ " %.0f degrees from the landmark, %d with it hidden%s)") % [head, found.alongs[run.x], found.alongs[run.y],
			run.y - run.x + 1, turned, float(knobs["lead_angle"]), hidden, "" if by.is_empty() else ", first by '%s'" % by])


## Returns one line for each of `layers` that is not paler than the next nearer of them under `haze`
## (ruling 2): its mean haze luminance in `tone`, with the climb ending at `end`, does not exceed
## the nearer one's. Each names both layers. `notes` takes every layer's luminance, nearest first.
static func paler_lines(layers: Array[PlaceKitFarLayer], tone: Color, haze: HazeFigures, end: float,
		notes: PackedStringArray) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var ordered: Array[PlaceKitFarLayer] = layers.duplicate()
	ordered.sort_custom(func(a: PlaceKitFarLayer, b: PlaceKitFarLayer) -> bool: return a.distance < b.distance)
	var before: float = 0.0
	for i: int in ordered.size():
		var now: float = ordered[i].mean_luminance(tone, haze, end)
		notes.append("'%s' %.2f" % [ordered[i].layer_name, now])
		if i > 0 and now <= before:
			out.append(("far layer '%s' (%.0f m) is not paler than the nearer layer '%s' (%.0f m): its mean haze luminance is"
					+ " %.2f in 255 against %.2f") % [ordered[i].layer_name, ordered[i].distance, ordered[i - 1].layer_name,
					ordered[i - 1].distance, now, before])
		before = now
	return out


## Returns "" when the ray from `eye` to the top of `outline` is clear in `sight` until `margin`
## short of the outline's box, else the line naming overlook `anchor_name`, landmark
## `landmark_name`, what stops the ray and where (ruling 4).
static func overlook_fault(anchor_name: StringName, eye: Vector3, landmark_name: StringName, outline: PackedVector3Array,
		sight: Sight, margin: float) -> String:
	var top: Vector3 = PlaceKitLandmark.top_of(outline)
	var stop: Dictionary = sight.block(eye, top, PlaceKitLandmark.box_of(outline), margin)
	if stop.is_empty():
		return ""
	var at: Vector3 = stop["at"]
	return ("overlook '%s': its sight of landmark '%s' is blocked by '%s' %.1f m from its eye, at (%.1f, %.1f, %.1f), %.1f m short"
			+ " of the landmark's top") % [anchor_name, landmark_name, stop["name"], eye.distance_to(at), at.x, at.y, at.z,
			at.distance_to(top)]


## Runs every check the place script asked for (`asked`, `PlaceBuilder.compositions()`) on `given`.
## Returns the lines that fail the bake: each `require_` asking that does not hold, and each asking
## that names what the place does not have. `warnings` takes each plain asking that does not hold
## and `notes` each that does. Every line starts with the builder call that asked. A place that
## asked for nothing is not read at all.
static func check(asked: Array[Dictionary], given: Given, warnings: PackedStringArray, notes: PackedStringArray,
		knobs_path: String = FILE, far_knobs_path: String = PlaceKitFarLayer.FILE) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	if asked.is_empty():
		return problems
	var knobs: Dictionary = read_knobs(knobs_path, problems)
	var far_knobs: Dictionary = PlaceKitLandmark.read_knobs(far_knobs_path, problems)
	if knobs.is_empty() or far_knobs.is_empty():
		return problems
	var form_of: Dictionary[StringName, PackedVector3Array] = {}
	for form: Dictionary in given.forms:
		form_of[form["name"]] = form["corners"]
	var outline_of: Dictionary[StringName, PackedVector3Array] = {}
	for row: Dictionary in given.landmarks:
		if form_of.has(row["form"]):
			outline_of[row["name"]] = form_of[row["form"]]
	var margin: float = float(far_knobs["overlook_clear_margin"])
	var sight: Sight = null
	for ask: Dictionary in asked:
		var names: Array[StringName] = ask["names"]
		var label: String = (REQUIRE if bool(ask["require"]) else "") + String(ask["check"])
		var misuse: PackedStringArray = PackedStringArray()
		var faults: PackedStringArray = PackedStringArray()
		var passes: PackedStringArray = PackedStringArray()
		if ask["check"] == PALER_LAYERS:
			_paler(names, given, far_knobs, misuse, faults, passes)
		elif not outline_of.has(names[1]):
			misuse.append("landmark '%s' is not one the place declared with its far form" % names[1])
		elif ask["check"] == LEAD_PATH:
			if not given.roads.has(names[0]):
				misuse.append("road '%s' is not one the place laid" % names[0])
			else:
				sight = sight if sight != null else Sight.new(given.triangles, given.plant_names, given.part_ids)
				lead_line(names[0], names[1], lead(given.roads[names[0]], outline_of[names[1]], sight, knobs, margin), knobs,
						passes, faults)
		elif ask["check"] == CLEAR_OVERLOOK:
			var mark: PlaceLayout.MarkRow = null
			for row: PlaceLayout.MarkRow in given.marks:
				if row.name == names[0]:
					mark = row
			if mark == null:
				misuse.append("mark '%s' is not in the layout" % names[0])
			else:
				sight = sight if sight != null else Sight.new(given.triangles, given.plant_names, given.part_ids)
				var eye: Vector3 = PlaceKitLandmark.stand_of(mark.transform.origin, given.triangles) \
						+ Vector3.UP * float(far_knobs["overlook_eye_height"])
				var fault: String = overlook_fault(names[0], eye, names[1], outline_of[names[1]], sight, margin)
				if fault.is_empty():
					passes.append("overlook '%s' has landmark '%s' in clear sight from its eye at (%.1f, %.1f, %.1f), its top %.1f m off"
							% [names[0], names[1], eye.x, eye.y, eye.z, eye.distance_to(PlaceKitLandmark.top_of(outline_of[names[1]]))])
				else:
					faults.append(fault)
		for line: String in misuse:
			problems.append("%s: %s" % [label, line])
		for line: String in faults:
			if bool(ask["require"]):
				problems.append("%s: %s" % [label, line])
			else:
				warnings.append("%s: %s" % [label, line])
		for line: String in passes:
			notes.append("%s: %s" % [label, line])
	return problems


# Runs `paler_layers` on the far layers `names` of `given`: builds each as the bake will and reads
# `paler_lines`.
static func _paler(names: Array[StringName], given: Given, far_knobs: Dictionary, misuse: PackedStringArray,
		faults: PackedStringArray, passes: PackedStringArray) -> void:
	if given.haze == null:
		misuse.append("the place has no haze figures to pale its layers by")
		return
	if names.size() < 2:
		misuse.append("it names %d far layers; two or more are compared" % names.size())
		return
	var layers: Array[PlaceKitFarLayer] = []
	for layer_name: StringName in names:
		var found: bool = false
		for row: Dictionary in given.far_layers:
			if row["name"] != layer_name:
				continue
			found = true
			var layer: PlaceKitFarLayer = PlaceKitFarLayer.build(row["name"], row["profile"], row["distance"], row["height"],
					row["from"] if bool(row["has_from"]) else given.middle, row["toward"], row["seed"], far_knobs, misuse)
			if layer != null:
				layers.append(layer)
		if not found:
			misuse.append("far layer '%s' is not one the place declared" % layer_name)
	if not misuse.is_empty():
		return
	var figures: PackedStringArray = PackedStringArray()
	faults.append_array(paler_lines(layers, PlaceKitFarLayer.tone_of(far_knobs), given.haze, float(far_knobs["haze_end"]), figures))
	if faults.is_empty():
		passes.append("each of %d far layers is paler than the nearer one (mean haze luminance in 255, nearest first: %s)"
				% [layers.size(), ", ".join(figures)])


# `point` in plan: its x and z.
static func _plan(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)
