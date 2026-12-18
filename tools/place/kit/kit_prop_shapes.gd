## Shapes the kit's props share (place pipeline story 036): a true box under a frame and a faceted
## disc, each laid by the builder's own `quad` and `tri`. A scale-giver's faces are exact, so they
## are not knocked off true as `PlaceBuilder.block`'s are.
##
## Example: `PlaceKitPropShapes.box(builder, shader, frame, Vector3(-1, 0, -1), Vector3(1, 0.1, 1))`.
class_name PlaceKitPropShapes
extends RefCounted


## Builds the closed box from `lo` to `hi` under `frame`, six faces wound outward, colliding when
## `solid`. Returns how many triangles it made: 12.
static func box(builder: PlaceBuilder, shader: StringName, frame: Transform3D, lo: Vector3, hi: Vector3,
		solid: bool = true) -> int:
	var c: PackedVector3Array = PackedVector3Array()
	for i: int in 8:
		c.append(frame * Vector3(hi.x if i & 1 else lo.x, hi.y if i & 2 else lo.y, hi.z if i & 4 else lo.z))
	var x: Vector3 = frame.basis.x
	var y: Vector3 = frame.basis.y
	var z: Vector3 = frame.basis.z
	return builder.quad(shader, c[0], c[1], c[3], c[2], -z, solid) \
			+ builder.quad(shader, c[4], c[5], c[7], c[6], z, solid) \
			+ builder.quad(shader, c[0], c[2], c[6], c[4], -x, solid) \
			+ builder.quad(shader, c[1], c[3], c[7], c[5], x, solid) \
			+ builder.quad(shader, c[0], c[1], c[5], c[4], -y, solid) \
			+ builder.quad(shader, c[2], c[3], c[7], c[6], y, solid)


## Returns the `sides` corners of a faceted ring of `radius` about `centre` in `frame`'s x and y
## (a wheel) or, with `flat`, its x and z (a well), the first corner half a facet round from x.
static func ring(frame: Transform3D, centre: Vector3, radius: float, sides: int, flat: bool = false) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for k: int in sides:
		var turn: float = TAU * (float(k) + 0.5) / float(sides)
		var off: Vector3 = Vector3(cos(turn), 0.0, sin(turn)) if flat else Vector3(cos(turn), sin(turn), 0.0)
		out.append(frame * (centre + off * radius))
	return out
