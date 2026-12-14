## The map picture every bake writes (ADR-0001 Decisions 4 and 7; place pipeline story 015): the
## place from straight above, a lettered grid, the marks drawn on it and the place's benchmark
## route (ADR-0013), or the words NO ROUTE when it has none. The owner names a square ("C4") or
## draws on the picture, and the team moves the mark.
##
## **The frame.** x runs right and z down (north, -z, at the top); height is shown as shade, not
## position. The area is grown out to whole squares of `square` metres from the world's origin, and
## drawn at `pixels_per_metre` (lowered so the longer side holds at most `pixels_max`), inside a
## margin of `MARGIN` pixels that holds the letters (columns, A, B, ... Z, AA, ...) across the top
## and the numbers (rows, 1, 2, ...) down the left. `pixel_of` and `square_name` are the one
## mapping from the place to the picture.
##
## **What is drawn**, in order: the solid builder triangles that face up, the highest at each pixel,
## shaded by height (walkable ground, steep faces and parts in their own colours); the grid; the
## route; the marks, a 7-pixel square each in its role's colour; the labels. Every colour of a mark,
## the grid, the route and the ink is exact in 8 bits, so a test reads it back from the PNG.
##
## Deterministic: the same triangles, marks and route give the same pixels.
##
## Example: `var map := PlaceMapPicture.new(area, 4.0, 8.0, 4096); map.draw_ground(triangles); map.draw_grid(); map.save_png(path)`.
class_name PlaceMapPicture
extends RefCounted

## The margin round the place, in pixels: room for the labels.
const MARGIN: int = 28
## A glyph's pixels are drawn this many pixels wide and high.
const GLYPH_SCALE: int = 2
## The glyphs' own size, in glyph pixels, and the gap after each.
const GLYPH_W: int = 3
const GLYPH_H: int = 5
const GLYPH_GAP: int = 1
## The half side of a mark's square, in pixels (a 7-pixel square).
const MARK_HALF: int = 3
## The route's half width, in pixels.
const ROUTE_HALF: int = 1
## A face whose facing's y is above this is walkable ground (Decision 6, step 5).
const WALKABLE_Y: float = 0.5

const BACKGROUND: Color = Color(0.16, 0.17, 0.2, 1.0)
const NOTHING: Color = Color(0.25, 0.26, 0.3, 1.0)
const GROUND_LOW: Color = Color(0.3, 0.42, 0.26, 1.0)
const GROUND_HIGH: Color = Color(0.78, 0.82, 0.62, 1.0)
const STEEP_LOW: Color = Color(0.36, 0.3, 0.26, 1.0)
const STEEP_HIGH: Color = Color(0.7, 0.6, 0.52, 1.0)
const PART_LOW: Color = Color(0.24, 0.32, 0.6, 1.0)
const PART_HIGH: Color = Color(0.55, 0.65, 0.95, 1.0)
const GRID: Color = Color(0, 0, 0, 1)
const INK: Color = Color(1, 1, 1, 1)
const ROUTE: Color = Color(1, 0, 1, 1)
const MARK_EDGE: Color = Color(0, 0, 0, 1)
## Each role's colour: placements red, anchors yellow, notes cyan.
const MARK_COLOURS: Dictionary = {PlaceMark.Role.PLACEMENT: Color(1, 0, 0, 1), PlaceMark.Role.ANCHOR: Color(1, 1, 0, 1),
		PlaceMark.Role.NOTE: Color(0, 1, 1, 1)}
## The glyphs, 3 by 5, row by row, `1` inked.
const GLYPHS: Dictionary = {
	"A": "010101111101101", "B": "110101110101110", "C": "011100100100011", "D": "110101101101110",
	"E": "111100110100111", "F": "111100110100100", "G": "011100101101011", "H": "101101111101101",
	"I": "111010010010111", "J": "001001001101010", "K": "101101110101101", "L": "100100100100111",
	"M": "101111111101101", "N": "110101101101101", "O": "010101101101010", "P": "110101110100100",
	"Q": "010101101110011", "R": "110101110101101", "S": "011100010001110", "T": "111010010010010",
	"U": "101101101101111", "V": "101101101101010", "W": "101101111111101", "X": "101101010101101",
	"Y": "101101010010010", "Z": "111001010100111", "0": "111101101101111", "1": "010110010010111",
	"2": "110001010100111", "3": "110001010001110", "4": "101101111001001", "5": "111100110001110",
	"6": "011100111101111", "7": "111001010010010", "8": "111101111101111", "9": "111101111001110",
	" ": "000000000000000"}
## The words written when the place has no benchmark route.
const NO_ROUTE: String = "NO ROUTE"

## The picture.
var image: Image = null
## The area drawn, in x and z metres, grown out to whole squares.
var area: Rect2 = Rect2()
## The pixels a metre used.
var pixels_per_metre: float = 1.0
## The side of a square, in metres.
var square: float = 8.0
## Columns and rows of squares.
var columns: int = 0
var rows: int = 0


## Makes a blank map of `place_area` (x and z, metres) grown out to whole squares of
## `square_side` metres, at `ppm` pixels a metre, lowered so the longer side holds at most
## `pixels_max` pixels.
func _init(place_area: Rect2, ppm: float, square_side: float, pixels_max: int) -> void:
	square = maxf(square_side, 0.001)
	var lo: Vector2 = (place_area.position / square).floor() * square
	var hi: Vector2 = (place_area.end / square).ceil() * square
	hi = Vector2(maxf(hi.x, lo.x + square), maxf(hi.y, lo.y + square))
	area = Rect2(lo, hi - lo)
	columns = roundi(area.size.x / square)
	rows = roundi(area.size.y / square)
	pixels_per_metre = minf(ppm, float(pixels_max) / maxf(area.size.x, area.size.y))
	var width: int = 2 * MARGIN + ceili(area.size.x * pixels_per_metre) + 1
	var height: int = 2 * MARGIN + ceili(area.size.y * pixels_per_metre) + 1
	image = Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	image.fill(BACKGROUND)
	image.fill_rect(Rect2i(MARGIN, MARGIN, width - 2 * MARGIN, height - 2 * MARGIN), NOTHING)


## Returns the area to draw for a place: the cells' squares `cells` and every point of `points`.
static func area_of(cells: Array[Rect2], points: PackedVector3Array) -> Rect2:
	var out: Rect2 = Rect2()
	var first: bool = true
	for cell: Rect2 in cells:
		out = cell if first else out.merge(cell)
		first = false
	for p: Vector3 in points:
		var spot: Rect2 = Rect2(p.x, p.z, 0, 0)
		out = spot if first else out.expand(Vector2(p.x, p.z))
		first = false
	return out


## Returns the pixel at which `point` is drawn; its height is not used.
func pixel_of(point: Vector3) -> Vector2i:
	return Vector2i(MARGIN + floori((point.x - area.position.x) * pixels_per_metre),
			MARGIN + floori((point.z - area.position.y) * pixels_per_metre))


## Returns the name of the square `point` is in: its column's letters and its row's number, "A1"
## at the area's north-west corner.
func square_name(point: Vector3) -> String:
	var column: int = floori((point.x - area.position.x) / square)
	var row: int = floori((point.z - area.position.y) / square)
	return column_letters(column) + str(row + 1)


## Returns the letters of column `index` (0 is "A", 25 "Z", 26 "AA"); "?" below 0.
static func column_letters(index: int) -> String:
	if index < 0:
		return "?"
	var out: String = ""
	var n: int = index + 1
	while n > 0:
		var rest: int = (n - 1) % 26
		out = String.chr(65 + rest) + out
		n = (n - 1) / 26
	return out


## Returns the top-left pixel of column `index`'s label, above the grid.
func label_at(index: int) -> Vector2i:
	var text: String = column_letters(index)
	var middle: float = MARGIN + (index + 0.5) * square * pixels_per_metre
	return Vector2i(roundi(middle - _text_width(text) * 0.5), (MARGIN - GLYPH_H * GLYPH_SCALE) / 2)


## Returns the top-left pixel of row `index`'s label, left of the grid.
func row_label_at(index: int) -> Vector2i:
	var middle: float = MARGIN + (index + 0.5) * square * pixels_per_metre
	return Vector2i(2, roundi(middle - GLYPH_H * GLYPH_SCALE * 0.5))


## Returns the box the words NO ROUTE are written in, under the grid.
func no_route_at() -> Rect2i:
	var at: Vector2i = Vector2i(MARGIN, image.get_height() - MARGIN + (MARGIN - GLYPH_H * GLYPH_SCALE) / 2)
	return Rect2i(at, Vector2i(_text_width(NO_ROUTE), GLYPH_H * GLYPH_SCALE))


## Draws every solid builder triangle of `triangles` that faces up, the highest at each pixel
## centre, shaded by height between the lowest and highest drawn.
func draw_ground(triangles: Array[BuilderTriangle]) -> void:
	var width: int = image.get_width()
	var heights: PackedFloat32Array = PackedFloat32Array()
	heights.resize(width * image.get_height())
	heights.fill(-INF)
	var looks: PackedByteArray = PackedByteArray()
	looks.resize(heights.size())
	var low: float = INF
	var high: float = -INF
	for tri: BuilderTriangle in triangles:
		if not tri.solid or tri.is_sprite():
			continue
		var facing: Vector3 = tri.facing()
		if facing.y <= 0.0:
			continue
		var look: int = 3 if tri.part >= 0 else (1 if facing.y > WALKABLE_Y else 2)
		var drawn: Vector2 = _raster(tri, look, heights, looks, width)
		low = minf(low, drawn.x)
		high = maxf(high, drawn.y)
	var span: float = maxf(high - low, 0.001)
	for i: int in heights.size():
		if looks[i] == 0:
			continue
		var t: float = clampf((heights[i] - low) / span, 0.0, 1.0)
		var colour: Color = GROUND_LOW.lerp(GROUND_HIGH, t)
		if looks[i] == 2:
			colour = STEEP_LOW.lerp(STEEP_HIGH, t)
		elif looks[i] == 3:
			colour = PART_LOW.lerp(PART_HIGH, t)
		image.set_pixel(i % width, i / width, colour)


## Draws the grid: a line at every square's edge, then the column letters and row numbers.
func draw_grid() -> void:
	var top: int = MARGIN
	var bottom: int = MARGIN + roundi(rows * square * pixels_per_metre)
	var left: int = MARGIN
	var right: int = MARGIN + roundi(columns * square * pixels_per_metre)
	for i: int in columns + 1:
		var x: int = MARGIN + roundi(i * square * pixels_per_metre)
		for y: int in range(top, bottom + 1):
			_put(x, y, GRID)
	for k: int in rows + 1:
		var y: int = MARGIN + roundi(k * square * pixels_per_metre)
		for x: int in range(left, right + 1):
			_put(x, y, GRID)
	for i: int in columns:
		write_text(column_letters(i), label_at(i))
	for k: int in rows:
		write_text(str(k + 1), row_label_at(k))


## Draws a mark of `role` at `point`: a square in the role's colour with a dark edge.
func draw_mark(point: Vector3, role: PlaceMark.Role) -> void:
	var at: Vector2i = pixel_of(point)
	var colour: Color = MARK_COLOURS.get(role, MARK_COLOURS[PlaceMark.Role.PLACEMENT])
	for dy: int in range(-MARK_HALF, MARK_HALF + 1):
		for dx: int in range(-MARK_HALF, MARK_HALF + 1):
			var edge: bool = absi(dx) == MARK_HALF or absi(dy) == MARK_HALF
			_put(at.x + dx, at.y + dy, MARK_EDGE if edge else colour)


## Draws the route through `points` in order, `ROUTE_HALF * 2 + 1` pixels wide.
func draw_route(points: PackedVector3Array) -> void:
	for i: int in range(1, points.size()):
		var a: Vector2i = pixel_of(points[i - 1])
		var b: Vector2i = pixel_of(points[i])
		var steps: int = maxi(absi(b.x - a.x), absi(b.y - a.y))
		for s: int in steps + 1:
			var t: float = float(s) / float(maxi(steps, 1))
			var p: Vector2i = Vector2i(roundi(lerpf(a.x, b.x, t)), roundi(lerpf(a.y, b.y, t)))
			for dy: int in range(-ROUTE_HALF, ROUTE_HALF + 1):
				for dx: int in range(-ROUTE_HALF, ROUTE_HALF + 1):
					_put(p.x + dx, p.y + dy, ROUTE)


## Writes the words NO ROUTE under the grid.
func draw_no_route() -> void:
	write_text(NO_ROUTE, no_route_at().position)


## Writes `text` (capitals, digits and spaces; anything else as a space) in `INK` from `at`.
func write_text(text: String, at: Vector2i) -> void:
	var x: int = at.x
	for c: String in text:
		var glyph: String = GLYPHS.get(c, GLYPHS[" "])
		for gy: int in GLYPH_H:
			for gx: int in GLYPH_W:
				if glyph[gy * GLYPH_W + gx] != "1":
					continue
				for sy: int in GLYPH_SCALE:
					for sx: int in GLYPH_SCALE:
						_put(x + gx * GLYPH_SCALE + sx, at.y + gy * GLYPH_SCALE + sy, INK)
		x += (GLYPH_W + GLYPH_GAP) * GLYPH_SCALE


## Saves the picture as a PNG at `path`.
func save_png(path: String) -> Error:
	return image.save_png(ProjectSettings.globalize_path(path))


## Reads the route of `place_name` from the benchmark scenes at `path` (ADR-0013's table form:
## `{"schema": 1, "rows": [{"place": ..., "route": [[x, y, z], ...]}, ...]}`): the first row of
## the place. No file, or no row for the place, gives no points; a row in another form is a line in
## `problems`.
static func read_route(path: String, place_name: String, problems: PackedStringArray) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	if not FileAccess.file_exists(path):
		return out
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		problems.append("map: %s does not parse as an object" % path)
		return out
	var rows_found: Variant = (json.data as Dictionary).get("rows")
	if not rows_found is Array:
		problems.append("map: %s has no 'rows' list" % path)
		return out
	for row: Variant in rows_found:
		if not row is Dictionary or str((row as Dictionary).get("place", "")) != place_name:
			continue
		var route: Variant = (row as Dictionary).get("route")
		if not route is Array:
			problems.append("map: %s: the row of '%s' has no 'route' list" % [path, place_name])
			return out
		for point: Variant in route:
			if not point is Array or (point as Array).size() != 3:
				problems.append("map: %s: a point of the route of '%s' is not [x, y, z]: %s" % [path, place_name, point])
				return PackedVector3Array()
			var p: Array = point
			out.append(Vector3(float(p[0]), float(p[1]), float(p[2])))
		return out
	return out


# Draws `tri`'s pixels whose centres it covers, keeping the highest; returns its lowest and highest
# drawn height.
func _raster(tri: BuilderTriangle, look: int, heights: PackedFloat32Array, looks: PackedByteArray, width: int) -> Vector2:
	var a: Vector2 = _to_pixels(tri.a)
	var b: Vector2 = _to_pixels(tri.b)
	var c: Vector2 = _to_pixels(tri.c)
	var lo: Vector2i = Vector2i(floori(minf(a.x, minf(b.x, c.x))), floori(minf(a.y, minf(b.y, c.y))))
	var hi: Vector2i = Vector2i(ceili(maxf(a.x, maxf(b.x, c.x))), ceili(maxf(a.y, maxf(b.y, c.y))))
	lo = lo.clamp(Vector2i.ZERO, Vector2i(width - 1, image.get_height() - 1))
	hi = hi.clamp(Vector2i.ZERO, Vector2i(width - 1, image.get_height() - 1))
	var area2: float = (b - a).cross(c - a)
	var drawn: Vector2 = Vector2(INF, -INF)
	if absf(area2) < 1e-9:
		return drawn
	for y: int in range(lo.y, hi.y + 1):
		for x: int in range(lo.x, hi.x + 1):
			var p: Vector2 = Vector2(x + 0.5, y + 0.5)
			var wa: float = (c - b).cross(p - b) / area2
			var wb: float = (a - c).cross(p - c) / area2
			var wc: float = 1.0 - wa - wb
			if wa < 0.0 or wb < 0.0 or wc < 0.0:
				continue
			var h: float = wa * tri.a.y + wb * tri.b.y + wc * tri.c.y
			var i: int = y * width + x
			if h > heights[i]:
				heights[i] = h
				looks[i] = look
				drawn = Vector2(minf(drawn.x, h), maxf(drawn.y, h))
	return drawn


func _to_pixels(point: Vector3) -> Vector2:
	return Vector2(MARGIN + (point.x - area.position.x) * pixels_per_metre, MARGIN + (point.z - area.position.y) * pixels_per_metre)


func _put(x: int, y: int, colour: Color) -> void:
	if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height():
		image.set_pixel(x, y, colour)


static func _text_width(text: String) -> int:
	return text.length() * (GLYPH_W + GLYPH_GAP) * GLYPH_SCALE - GLYPH_GAP * GLYPH_SCALE
