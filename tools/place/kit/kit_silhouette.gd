## The silhouette measure (place pipeline story 044, lead ruling 3; story 038 adopts it for far
## forms): a piece's top profile is the upper edge of the piece seen side-on from each of its four
## main directions (+x, -x, +z, -z), sampled every `step` metres across it. At each sample the
## height is the highest point where a triangle's edge crosses the vertical plane through the sample
## (0, the centre's height, where none does). Two pieces' profiles differ when the mean absolute
## height difference over every direction and sample exceeds `silhouette_differ_min` from data
## (`PlaceKitTowerKnobs`' `profile` group). A pure measure: it reads triangles and writes nothing.
##
## Example:
## ```
## var a := PlaceKitSilhouette.profiles(builder_a.triangles(), Vector3.ZERO, 8.0, 0.1)
## var b := PlaceKitSilhouette.profiles(builder_b.triangles(), Vector3.ZERO, 8.0, 0.1)
## var differ: bool = PlaceKitSilhouette.difference(a, b) > knobs.figure(&"profile", &"silhouette_differ_min")
## ```
class_name PlaceKitSilhouette
extends RefCounted

## The four main directions a piece is seen from, looking along each.
const VIEWS: Array[Vector3] = [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]
## Below this, metres, an edge runs along the sample's plane.
const EPS: float = 1e-6


## Returns the four profiles (one for each of `VIEWS`, in order) of `triangles`, seen about
## `centre`: heights over `centre.y` at every `step` metres from `-half_width` to `half_width`
## across each view, left to right as the viewer sees it.
static func profiles(triangles: Array[BuilderTriangle], centre: Vector3, half_width: float,
		step: float) -> Array[PackedFloat64Array]:
	var corners: PackedVector3Array = PackedVector3Array()
	for t: BuilderTriangle in triangles:
		corners.append(t.a)
		corners.append(t.b)
		corners.append(t.c)
	return profiles_of(corners, centre, half_width, step)


## As `profiles`, from `corners`, three a triangle (for forms not laid by a builder, story 038).
static func profiles_of(corners: PackedVector3Array, centre: Vector3, half_width: float,
		step: float) -> Array[PackedFloat64Array]:
	var out: Array[PackedFloat64Array] = []
	var count: int = roundi(2.0 * half_width / step) + 1
	for view: Vector3 in VIEWS:
		var right: Vector3 = view.cross(Vector3.UP)
		var line: PackedFloat64Array = PackedFloat64Array()
		line.resize(count)
		line.fill(-INF)
		for i: int in range(0, corners.size() - 2, 3):
			var u: PackedFloat64Array = PackedFloat64Array()
			for k: int in 3:
				u.append((corners[i + k] - centre).dot(right))
			var first: int = maxi(0, ceili((minf(u[0], minf(u[1], u[2])) + half_width) / step - EPS))
			var last: int = mini(count - 1, floori((maxf(u[0], maxf(u[1], u[2])) + half_width) / step + EPS))
			for s: int in range(first, last + 1):
				var at: float = -half_width + s * step
				for e: int in 3:
					var y: float = _crossing(u[e], u[(e + 1) % 3], corners[i + e].y, corners[i + (e + 1) % 3].y, at)
					line[s] = maxf(line[s], y - centre.y)
		for s: int in count:
			if line[s] == -INF:
				line[s] = 0.0
		out.append(line)
	return out


## Returns the silhouette area, square metres, under each of `profiles` (as `profiles` gives them at
## `step`): the heights summed across the view (story 038, lead ruling 4).
static func areas(profiles_in: Array[PackedFloat64Array], step: float) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	for line: PackedFloat64Array in profiles_in:
		var total: float = 0.0
		for h: float in line:
			total += maxf(h, 0.0) * step
		out.append(total)
	return out


## Returns the mean absolute height difference between profiles `a` and `b` (as `profiles` gives),
## over every direction and sample; INF when their shapes differ.
static func difference(a: Array[PackedFloat64Array], b: Array[PackedFloat64Array]) -> float:
	if a.size() != b.size() or a.is_empty():
		return INF
	var total: float = 0.0
	var samples: int = 0
	for v: int in a.size():
		if a[v].size() != b[v].size():
			return INF
		for s: int in a[v].size():
			total += absf(a[v][s] - b[v][s])
			samples += 1
	return total / maxi(samples, 1)


# The height where the edge from (`u0`, `y0`) to (`u1`, `y1`) crosses `at`, or -INF.
static func _crossing(u0: float, u1: float, y0: float, y1: float, at: float) -> float:
	if absf(u1 - u0) <= EPS:
		return maxf(y0, y1) if absf(u0 - at) <= EPS else -INF
	var t: float = (at - u0) / (u1 - u0)
	if t < -EPS or t > 1.0 + EPS:
		return -INF
	return lerpf(y0, y1, clampf(t, 0.0, 1.0))
