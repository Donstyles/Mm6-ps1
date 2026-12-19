## The growth states of the place kit (place pipeline story 048; art bible, growth states: shape
## changes before texture). A kit piece takes `params["state"]`: `kept` (the default: square corners,
## straight lines), `yielding` (growth cards climb its lower third, its corners are capped and
## rounded, its joints opened, its skyline unbroken) or `swallowed` (its skyline broken, fallen
## masonry at its foot, plant outweighing stone). This helper holds what the states share: their
## figures, from `place_kit_weathering_knobs.json`; the plan of a swallowed wall's notches, which
## take whole stones; the lane kept clear at an opening; where growth cards stand; and the measure
## of a piece's top profile and its height variance. It lays nothing itself and draws only from the
## stream a piece hands it (a `PlaceKitDraws` on `seed_for("<piece_name>/weather")`).
##
## The file is `{"schema": 1, "growth_tile", "cap_tile", "skyline_drop_max",
## "swallowed_variance_min", "profile_step", "rows": {"yielding": {...}, "swallowed": {...}}}`, each
## row holding every one of `ROW`. A swallowed house reads the top's `roof_gone_min` to
## `roof_gone_max` (the share of the ridge's length where the roof is gone), `roof_keep_end` (metres of
## roof kept at each gable), `roof_ragged` (how far a course breaks off past the hole's side), `roof_back_bare` (1: the
## covering behind the hole is gone as well and the rafters there stand bare; 0: it is kept),
## `wall_dip_share` (how far down the side walls break, a share of their height), `wall_dip_min` (the
## shortest stretch of one broken bed), and for its tree `tree_over` (metres over the ridge),
## `tree_spread_share` (of the house's front), `tree_density` and `tree_door_clear` (metres kept
## between the tree and the door's lane).
##
## Example:
## ```
## var weather := PlaceKitWeathering.read_file(PlaceKitWeathering.FILE, problems)
## wall.set_weathering(weather)
## wall.build(builder, frame, {"length": 12.0, "height": 3.0, "thick": 0.7, "state": "swallowed"},
##		PlaceKitPiece.Detail.NEAR, &"court_north")
## ```
class_name PlaceKitWeathering
extends RefCounted

## The figures' file and the schema this reader reads.
const FILE: String = "res://tools/place/data/place_kit_weathering_knobs.json"
const SCHEMA: int = 1
## The three states; `KEPT` is the default and has no row.
const KEPT: StringName = &"kept"
const YIELDING: StringName = &"yielding"
const SWALLOWED: StringName = &"swallowed"
## The numbers at the file's top and the numbers of each row.
const TOP: Array[String] = ["skyline_drop_max", "swallowed_variance_min", "profile_step", "roof_gone_min",
		"roof_gone_max", "roof_keep_end", "roof_ragged", "roof_back_bare", "wall_dip_share", "wall_dip_min", "tree_over",
		"tree_spread_share", "tree_density", "tree_door_clear"]
const ROW: Array[String] = ["joint_open", "cap_rise", "cap_reach", "card_share_min", "card_share_max",
		"card_width", "card_spacing", "card_off", "notch_share", "notch_min", "notch_max", "notch_depth_share",
		"notch_gap", "ring_margin", "fall_share", "fall_reach", "fall_stone_min", "fall_stone_max",
		"door_clear_depth", "door_margin"]
## The row figures that are shares, from 0 to 1.
const SHARES: Array[String] = ["card_share_min", "card_share_max", "notch_share", "notch_depth_share", "fall_share"]
## How many notches are tried before the plan stands as it is.
const NOTCH_TRIES: int = 32
## The tolerance on a position along a piece, metres.
const EPS: float = 1e-6
const HEAD: String = "place_kit_weathering_knobs:"

## The cut-out tile of a growth card and the opaque tile of a growth cap.
var growth_tile: String = ""
var cap_tile: String = ""
var _top: Dictionary[String, float] = {}
var _rows: Dictionary[StringName, Dictionary] = {}


## Returns the top-level figure `field`, one of `TOP`.
func n(field: String) -> float:
	return _top.get(field, 0.0)


## Returns figure `field` (one of `ROW`) of `state`'s row; 0 for `kept`, which has none.
func figure(state: StringName, field: String) -> float:
	return float((_rows.get(state, {}) as Dictionary).get(field, 0.0))


## Reads the figures from the JSON at `path`. Returns null, with a line in `problems`, when the file
## cannot be read or `from_dict` refuses it.
static func read_file(path: String, problems: PackedStringArray) -> PlaceKitWeathering:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		problems.append("%s cannot open %s" % [HEAD, path])
		return null
	var top: Variant = JSON.parse_string(file.get_as_text())
	if typeof(top) != TYPE_DICTIONARY:
		problems.append("%s %s is not a JSON object" % [HEAD, path])
		return null
	return from_dict(top, problems)


## Builds the figures from the file's object `top`, appending a line to `problems` for a wrong
## schema, a missing tile, and each missing, non-number, negative or out-of-range figure; a share
## lies from 0 to 1, a pair's least is at most its most, and `profile_step` is above 0. Returns
## null when any line was added.
static func from_dict(top: Dictionary, problems: PackedStringArray) -> PlaceKitWeathering:
	var before: int = problems.size()
	var out: PlaceKitWeathering = PlaceKitWeathering.new()
	if int(top.get("schema", 0)) != SCHEMA:
		problems.append("%s schema %s is not %d" % [HEAD, top.get("schema"), SCHEMA])
	for key: String in ["growth_tile", "cap_tile"]:
		if typeof(top.get(key)) != TYPE_STRING or str(top[key]) == "":
			problems.append("%s '%s' names no tile" % [HEAD, key])
	out.growth_tile = str(top.get("growth_tile", ""))
	out.cap_tile = str(top.get("cap_tile", ""))
	for field: String in TOP:
		out._top[field] = _number(top, field, "", problems)
	if out._top["profile_step"] <= 0.0:
		problems.append("%s 'profile_step' must be above 0" % HEAD)
	var rows: Variant = top.get("rows")
	for state: StringName in [YIELDING, SWALLOWED]:
		var row: Variant = (rows as Dictionary).get(String(state)) if typeof(rows) == TYPE_DICTIONARY else null
		if typeof(row) != TYPE_DICTIONARY:
			problems.append("%s no row '%s'" % [HEAD, state])
			continue
		var numbers: Dictionary = {}
		for field: String in ROW:
			numbers[field] = _number(row, field, "row '%s' " % state, problems)
			if SHARES.has(field) and float(numbers[field]) > 1.0:
				problems.append("%s row '%s' '%s' is a share, at most 1" % [HEAD, state, field])
		for pair: Array in [["card_share_min", "card_share_max"], ["notch_min", "notch_max"],
				["fall_stone_min", "fall_stone_max"]]:
			if float(numbers[pair[0]]) > float(numbers[pair[1]]):
				problems.append("%s row '%s' '%s' is over '%s'" % [HEAD, state, pair[0], pair[1]])
		if float(numbers["joint_open"]) < 1.0:
			problems.append("%s row '%s' 'joint_open' opens a joint, at least 1" % [HEAD, state])
		out._rows[state] = numbers
	return out if problems.size() == before else null


# The number `field` of `row`, at least 0; else 0 and a line in `problems`.
static func _number(row: Dictionary, field: String, where: String, problems: PackedStringArray) -> float:
	var value: Variant = row.get(field)
	if (typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT) or float(value) < 0.0:
		problems.append("%s %s'%s' must be a number, at least 0" % [HEAD, where, field])
		return 0.0
	return float(value)


## Plans a swallowed wall's notches. `stones` holds, course by course from the foot, the extents
## (x0, x1, x0, x1, ...) of the stones a notch may take; the wall is `length` long; no notch reaches
## under course `floor_min`; no notch touches a span of `keep` (an opening's ring and the stones
## over it, with its margin). A notch takes the top course's stones whose middles lie in it, then,
## course by course down to its drawn depth, the stones lying wholly under those taken above, so
## nothing is left hanging. Returns, course by course, the spans taken (x0, x1, ...).
func notches(stones: Array[PackedFloat64Array], length: float, floor_min: int, keep: Array[Vector2],
		draws: PlaceKitDraws) -> Array[PackedFloat64Array]:
	var out: Array[PackedFloat64Array] = []
	for c: int in stones.size():
		out.append(PackedFloat64Array())
	var last: int = stones.size() - 1
	var deepest: int = last - maxi(floor_min, 0) + 1
	if last < 0 or deepest < 1:
		return out
	var want: float = figure(SWALLOWED, "notch_share") * length
	var gap: float = figure(SWALLOWED, "notch_gap")
	var cut: Array[Vector2] = []
	var taken: float = 0.0
	for i: int in NOTCH_TRIES:
		if taken >= want:
			break
		var width: float = draws.between(figure(SWALLOWED, "notch_min"), figure(SWALLOWED, "notch_max"))
		var middle: float = draws.between(0.0, length)
		var depth: int = 1 + mini(int(draws.next() * deepest), deepest - 1)
		var span: Vector2 = _whole(stones[last], middle - width * 0.5, middle + width * 0.5, true)
		if span.y <= span.x or _meets(span, keep, 0.0) or _meets(span, cut, gap):
			continue
		cut.append(span)
		taken += span.y - span.x
		out[last].append_array(PackedFloat64Array([span.x, span.y]))
		var above: Vector2 = span
		for d: int in range(1, depth):
			var under: Vector2 = _whole(stones[last - d], above.x, above.y, false)
			if under.y <= under.x:
				break
			out[last - d].append_array(PackedFloat64Array([under.x, under.y]))
			above = under
	return out


## True when `x` lies inside one of `spans` (x0, x1, x0, x1, ...).
static func in_spans(spans: PackedFloat64Array, x: float) -> bool:
	for i: int in range(0, spans.size() - 1, 2):
		if x > spans[i] - EPS and x < spans[i + 1] + EPS:
			return true
	return false


## True when `x` is an end of one of `spans`, within a millimetre.
static func at_span_end(spans: PackedFloat64Array, x: float) -> bool:
	for s: float in spans:
		if absf(s - x) < 1e-3:
			return true
	return false


## Returns the lane kept clear along a piece at an opening `width` wide whose middle is `at` metres
## along it: from x to y, the opening and `state`'s `door_margin` each side. Nothing fallen lies in
## it within `door_clear_depth` of either face (story 048 lead ruling 5).
func lane(state: StringName, at: float, width: float) -> Vector2:
	var half: float = width * 0.5 + figure(state, "door_margin")
	return Vector2(at - half, at + half)


## True when something `radius` across its half, standing at `x` along the piece, reaches into one
## of `lanes`.
static func in_lane(x: float, radius: float, lanes: Array[Vector2]) -> bool:
	return _meets(Vector2(x - radius, x + radius), lanes, 0.0)


## Plans the growth cards of one face of a piece `length` long and `height` high in `state`: each a
## Vector3 of its middle along the piece, its width and its height, metres. A card's height is a
## drawn share (`card_share_min` to `card_share_max`) of the height, and no card stands across one of
## `lanes`.
func cards(state: StringName, length: float, height: float, lanes: Array[Vector2],
		draws: PlaceKitDraws) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var spacing: float = figure(state, "card_spacing")
	if spacing <= 0.0 or figure(state, "card_width") <= 0.0:
		return out
	var x: float = draws.between(0.0, spacing)
	while x < length:
		var width: float = figure(state, "card_width") * draws.between(0.7, 1.0)
		var share: float = draws.between(figure(state, "card_share_min"), figure(state, "card_share_max"))
		if x - width * 0.5 >= 0.0 and x + width * 0.5 <= length and not in_lane(x, width * 0.5, lanes):
			out.append(Vector3(x, width, share * height))
		x += spacing * draws.between(0.6, 1.4)
	return out


## Returns the top profile of a piece `length` long from `corners` (three a triangle, in the piece's
## own space, x along it and y up): the highest point every `profile_step` along it, its two ends
## left out (`PlaceKitSilhouette`, seen along the piece's normal).
func profile(corners: PackedVector3Array, length: float) -> PackedFloat64Array:
	var all: PackedFloat64Array = PlaceKitSilhouette.profiles_of(corners, Vector3(length * 0.5, 0.0, 0.0),
			length * 0.5, n("profile_step"))[3]
	return all.slice(1, all.size() - 1)


## Returns the corners (three a triangle) of the solid triangles `from` up to `to` of `triangles`,
## moved into a piece's own space by `into` (the inverse of its frame): what `profile` reads. Cards
## are left out, so a profile is the masonry's.
static func solid_corners(triangles: Array[BuilderTriangle], from: int, to: int, into: Transform3D) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for i: int in range(from, mini(to, triangles.size())):
		var t: BuilderTriangle = triangles[i]
		if not t.solid or t.is_card():
			continue
		out.append_array(PackedVector3Array([into * t.a, into * t.b, into * t.c]))
	return out


## Returns the variance of `heights`, square metres: the mean squared distance from their mean.
static func variance(heights: PackedFloat64Array) -> float:
	if heights.is_empty():
		return 0.0
	var mean: float = 0.0
	for h: float in heights:
		mean += h
	mean /= heights.size()
	var total: float = 0.0
	for h: float in heights:
		total += (h - mean) * (h - mean)
	return total / heights.size()


# The extent (least x0, most x1) of the stones of `pairs` whose middles lie from `a` to `b`
# (`by_middle`) or that lie wholly from `a` to `b`; (0, 0) when none does.
static func _whole(pairs: PackedFloat64Array, a: float, b: float, by_middle: bool) -> Vector2:
	var span: Vector2 = Vector2(INF, -INF)
	for i: int in range(0, pairs.size() - 1, 2):
		var middle: float = (pairs[i] + pairs[i + 1]) * 0.5
		var inside: bool = middle >= a and middle <= b if by_middle else pairs[i] >= a - EPS and pairs[i + 1] <= b + EPS
		if inside:
			span = Vector2(minf(span.x, pairs[i]), maxf(span.y, pairs[i + 1]))
	return span if span.y > span.x else Vector2.ZERO


# True when `span` comes within `gap` of one of `others`.
static func _meets(span: Vector2, others: Array[Vector2], gap: float) -> bool:
	for other: Vector2 in others:
		if span.x < other.y + gap and span.y > other.x - gap:
			return true
	return false
