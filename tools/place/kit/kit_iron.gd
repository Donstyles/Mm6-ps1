## The shapes the kit's gates are laid of (place pipeline story 046): straight blocks, prisms of a
## flat outline, the open diagonal lattice of the art bible's shortcut hardware (Section 3) and its
## ring. Every face is a builder `quad` or `tri` (story 041 lead ruling 3), closed and wound
## outward, so each bar has its own thickness and shows, and collides, from both sides.
##
## Each call lays in a local frame `place` (its origin and axes in the place's space): x across,
## y up, z through, the front looking along +z. It returns how many triangles it made.
##
## Example: `PlaceKitIron.lattice(builder, shader, place, 1.8, 2.5, 0.02, 0.035, 0.24, 0.05)`.
class_name PlaceKitIron
extends RefCounted

## Below this area, square metres, a clipped bar's outline is a sliver and is not laid.
const SLIVER: float = 1e-6


## Lays the straight block from `lo` to `hi` (local corners), each face cut into a grid whose
## cells are at most `step` on a side, wound outward. Returns how many triangles it made.
static func block(builder: PlaceBuilder, shader: StringName, place: Transform3D, lo: Vector3, hi: Vector3,
		step: float) -> int:
	var made: int = 0
	var size: Vector3 = hi - lo
	var cuts: Vector3i = Vector3i(maxi(1, ceili(size.x / step - 1e-6)), maxi(1, ceili(size.y / step - 1e-6)),
			maxi(1, ceili(size.z / step - 1e-6)))
	for axis: int in 3:
		var u: int = (axis + 1) % 3
		var v: int = (axis + 2) % 3
		for side: float in [0.0, 1.0]:
			var normal: Vector3 = Vector3.ZERO
			normal[axis] = 1.0 if side > 0.0 else -1.0
			var toward: Vector3 = place.basis * normal
			for i: int in cuts[u]:
				for j: int in cuts[v]:
					var corners: PackedVector3Array = PackedVector3Array()
					for corner: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
						var p: Vector3 = lo
						p[axis] = hi[axis] if side > 0.0 else lo[axis]
						p[u] = lo[u] + size[u] * corner.x / cuts[u]
						p[v] = lo[v] + size[v] * corner.y / cuts[v]
						corners.append(place * p)
					made += builder.quad(shader, corners[0], corners[1], corners[2], corners[3], toward)
	return made


## Lays the prism of the convex `outline` (local x and y, going round) from z `z0` to `z1`: a cap at
## each end and a side for each edge, wound outward. Returns how many triangles it made.
static func prism(builder: PlaceBuilder, shader: StringName, place: Transform3D, outline: PackedVector2Array,
		z0: float, z1: float) -> int:
	var made: int = 0
	var n: int = outline.size()
	var middle: Vector2 = Vector2.ZERO
	for p: Vector2 in outline:
		middle += p / n
	for z: float in [z0, z1]:
		var toward: Vector3 = place.basis * (Vector3.BACK if z == z1 else Vector3.FORWARD)
		for i: int in range(1, n - 1):
			made += builder.tri(shader, place * Vector3(outline[0].x, outline[0].y, z),
					place * Vector3(outline[i].x, outline[i].y, z), place * Vector3(outline[i + 1].x, outline[i + 1].y, z),
					toward)
	for i: int in n:
		var a: Vector2 = outline[i]
		var b: Vector2 = outline[(i + 1) % n]
		var out: Vector2 = (a + b) * 0.5 - middle
		made += builder.quad(shader, place * Vector3(a.x, a.y, z0), place * Vector3(b.x, b.y, z0),
				place * Vector3(b.x, b.y, z1), place * Vector3(a.x, a.y, z1), place.basis * Vector3(out.x, out.y, 0.0))
	return made


## Returns the part of the convex `outline` where `normal`·p is at most `limit` (one cut of
## Sutherland and Hodgman's clip), still going round.
static func clip(outline: PackedVector2Array, normal: Vector2, limit: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var n: int = outline.size()
	for i: int in n:
		var a: Vector2 = outline[i]
		var b: Vector2 = outline[(i + 1) % n]
		var da: float = normal.dot(a) - limit
		var db: float = normal.dot(b) - limit
		if da <= 0.0:
			out.append(a)
		if (da < 0.0 and db > 0.0) or (da > 0.0 and db < 0.0):
			out.append(a.lerp(b, da / (da - db)))
	return out


## Returns the area of the outline, square metres.
static func area(outline: PackedVector2Array) -> float:
	var twice: float = 0.0
	for i: int in outline.size():
		twice += outline[i].cross(outline[(i + 1) % outline.size()])
	return absf(twice) * 0.5


## Lays an open diagonal lattice leaf `width` wide and `height` high, standing on local y = 0 and
## centred on x = 0: a rim `rim` wide round it, `2 * thick` through, and inside it two layers of
## bars `bar` wide at `pitch` square to them, one at +45 degrees on the front (z 0 to `thick`) and
## one at -45 degrees on the back (z -`thick` to 0), so each layer shows from its own side and every
## bar crosses the other layer. A bar runs through the leaf's middle in each layer. Returns how
## many triangles it made.
static func lattice(builder: PlaceBuilder, shader: StringName, place: Transform3D, width: float, height: float,
		thick: float, bar: float, pitch: float, rim: float) -> int:
	var made: int = 0
	var hw: float = width * 0.5
	var big: float = maxf(width, height) + 1.0
	for lo_hi: Array in [[Vector3(-hw, 0.0, -thick), Vector3(-hw + rim, height, thick)],
			[Vector3(hw - rim, 0.0, -thick), Vector3(hw, height, thick)],
			[Vector3(-hw + rim, 0.0, -thick), Vector3(hw - rim, rim, thick)],
			[Vector3(-hw + rim, height - rim, -thick), Vector3(hw - rim, height, thick)]]:
		made += block(builder, shader, place, lo_hi[0], lo_hi[1], big)
	var inner: PackedVector2Array = PackedVector2Array([Vector2(-hw + rim, rim), Vector2(hw - rim, rim),
			Vector2(hw - rim, height - rim), Vector2(-hw + rim, height - rim)])
	var middle: Vector2 = Vector2(0.0, height * 0.5)
	for layer: float in [1.0, -1.0]:
		var normal: Vector2 = Vector2(-layer, 1.0).normalized()
		var least: float = INF
		var most: float = -INF
		for p: Vector2 in inner:
			least = minf(least, normal.dot(p - middle))
			most = maxf(most, normal.dot(p - middle))
		var first: int = ceili((least - bar * 0.5) / pitch)
		var last: int = floori((most + bar * 0.5) / pitch)
		for k: int in range(first, last + 1):
			var c: float = normal.dot(middle) + k * pitch
			var strip: PackedVector2Array = clip(clip(inner, normal, c + bar * 0.5), -normal, -(c - bar * 0.5))
			if strip.size() < 3 or area(strip) < SLIVER:
				continue
			made += prism(builder, shader, place, strip, 0.0 if layer > 0.0 else -thick, thick if layer > 0.0 else 0.0)
	return made


## Lays a ring of square section `section` and radius `radius` (to the section's middle) round the
## local x axis through `centre`, in `sides` straight pieces: it lies square to the leaf, so half of
## it stands out of each face. A flat piece faces straight out along +z and -z. Returns how many
## triangles it made.
static func ring(builder: PlaceBuilder, shader: StringName, place: Transform3D, centre: Vector3, radius: float,
		section: float, sides: int) -> int:
	var made: int = 0
	var h: float = section * 0.5
	for i: int in sides:
		var a0: float = TAU * (i + 0.5) / sides
		var a1: float = TAU * (i + 1.5) / sides
		var r0: Vector3 = Vector3(0.0, sin(a0), cos(a0))
		var r1: Vector3 = Vector3(0.0, sin(a1), cos(a1))
		var out: Vector3 = place.basis * (r0 + r1)
		var across: Vector3 = place.basis * Vector3.RIGHT
		var at: Callable = func(r: Vector3, reach: float, x: float) -> Vector3:
			return place * (centre + r * reach + Vector3(x, 0.0, 0.0))
		made += builder.quad(shader, at.call(r0, radius + h, -h), at.call(r1, radius + h, -h),
				at.call(r1, radius + h, h), at.call(r0, radius + h, h), out)
		made += builder.quad(shader, at.call(r0, radius - h, -h), at.call(r1, radius - h, -h),
				at.call(r1, radius - h, h), at.call(r0, radius - h, h), -out)
		for x: float in [-h, h]:
			made += builder.quad(shader, at.call(r0, radius - h, x), at.call(r1, radius - h, x),
					at.call(r1, radius + h, x), at.call(r0, radius + h, x), across * signf(x))
	return made
