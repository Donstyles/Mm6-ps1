## The kit's round arch (place pipeline story 042): the art bible's round arch for every opening
## wider than a door (Section 6, "One masonry, many seasons"), a ring of squared voussoirs with a
## keystone at its crown.
##
## The arch stands in `frame`: its origin on the ground under the crown, its span along x, up along
## y, its thickness along z, its front looking along +z. Its soffit is a half circle of radius
## `span` / 2 centred `spring` metres up: the springing, where the clear height is `spring`. The
## ring is `ring` metres deep (default `ring_depth`) and `thick` through; every voussoir stands
## proud of that by a seeded `proud_min` to `proud_max`. There is an odd number of voussoirs, the
## odd number nearest the soffit's length over `voussoir_width` (at least 3); the middle one is the
## keystone, `keystone_share` as wide as the rest, proud of them by `keystone_proud`, its flat top
## at `key_top` (default `keystone_rise_min` over the extrados). The first and last voussoirs are
## the springers, bedded level on the springing line. Every other joint moves off its even place by
## up to `joint_jitter` of a voussoir's angle, drawn from `seed_for` on `<piece_name>/ring`; each
## voussoir's soffit is `soffit_segments` straight pieces, so it strays from the circle by well
## under 1 percent and the crown is a point of it. Every figure is a row of
## `place_kit_arch_knobs.json` (`PlaceKitArchKnobs`).
##
## `params`: `span`, `thick` (metres); `rise` (optional: a round arch rises half its span, within
## `rise_tolerance`); `spring` (default `clear_least`); `ring`; `key_top`; `shader` (default
## `DEFAULT_SHADER`); and `room_front` with `room_back`, both or neither, as the ashlar wall takes
## them: each voussoir is then laid as two halves, the front one in `room_front`.
##
## An arch whose clear height at the springing is under `clear_least` is built, and warns in the
## bake (`PlaceBuilder.add_warning`). Refused, by a line in `builder.check()`: a span, thickness or
## ring too small for a voussoir's chamfers; a rise that is not half the span; a springing below
## the ground; a keystone top under the extrados; one room named without the other.
##
## `arch_opening(room_a, room_b)` declares the opening through the arch last built and returns its
## rectangle, the largest that lies inside the clear area, so a place script never holds an opening
## number.
class_name PlaceKitArch
extends PlaceKitPiece

## The budget row this piece is held to.
const KIND: StringName = &"arch"
## The tolerance on a figure, metres.
const EPS: float = 1e-6


## The plan of a ring: what the arch, and a wall with an arched opening, lay; and what a test reads.
## Points are in the arch's elevation: x along the span from its middle, y up from the ground.
class Ring extends RefCounted:
	## The soffit's radius, the ring's depth, the springing's height and the keystone's top, metres.
	var radius: float = 0.0
	var depth: float = 0.0
	var spring: float = 0.0
	var key_top: float = 0.0
	## The joints' angles from the left springing (PI) to the right (0), radians: one more than the
	## voussoirs.
	var joints: PackedFloat64Array = PackedFloat64Array()
	## The keystone's index among the voussoirs.
	var key: int = 0
	## Each voussoir's outline in elevation, from the left springer.
	var stones: Array[PackedVector2Array] = []
	## Each voussoir's face proud of the arch's thickness, metres.
	var proud: PackedFloat64Array = PackedFloat64Array()
	## The radius of the largest circle the soffit's straight pieces hold, metres.
	var inner: float = 0.0

	## Returns the extrados's radius, metres.
	func outer() -> float:
		return radius + depth

	## Returns the ring's left edge, bottom to top: the extrados from the springing to the keystone,
	## then the keystone's side to its top. Its height only rises along it.
	func left_edge() -> PackedVector2Array:
		var out: PackedVector2Array = PackedVector2Array()
		for i: int in key + 1:
			out.append(_at(joints[i], outer()))
		out.append(_top(joints[key]))
		return out

	## Returns the ring's right edge, bottom to top, as `left_edge` mirrored.
	func right_edge() -> PackedVector2Array:
		var out: PackedVector2Array = PackedVector2Array()
		var i: int = joints.size() - 1
		while i >= key + 1:
			out.append(_at(joints[i], outer()))
			i -= 1
		out.append(_top(joints[key + 1]))
		return out

	## Returns the point at angle `angle` and radius `r` about the soffit's centre.
	func _at(angle: float, r: float) -> Vector2:
		return Vector2(cos(angle) * r, spring + sin(angle) * r)

	## Returns where the joint at `angle`, run out from the centre, meets the keystone's top.
	func _top(angle: float) -> Vector2:
		return _at(angle, (key_top - spring) / sin(angle))


var _knobs: PlaceKitArchKnobs = null
var _ring: Ring = null
var _held_builder: PlaceBuilder = null
var _held_frame: Transform3D = Transform3D.IDENTITY


## Makes an arch laid by `knobs` and held to `budgets`.
func _init(knobs: PlaceKitArchKnobs, budgets: PlaceKitBudgets) -> void:
	super(budgets)
	_knobs = knobs


## Returns `KIND`.
func kind() -> StringName:
	return KIND


## Returns the plan of the ring last laid or planned, or null before the first.
func last_ring() -> Ring:
	return _ring


## Returns the plan of a ring of span `span`, `depth` deep, springing `spring` up, its keystone's
## top at `key_top`, its joints moved by `draws`. Remembers it as the last ring.
func plan(span: float, depth: float, spring: float, key_top: float, draws: PlaceKitDraws) -> Ring:
	var k: PlaceKitArchKnobs = _knobs
	var ring: Ring = Ring.new()
	ring.radius = span * 0.5
	ring.depth = depth
	ring.spring = spring
	ring.key_top = key_top
	var count: int = maxi(3, 2 * roundi((PI * ring.radius / k.voussoir_width - 1.0) * 0.5) + 1)
	ring.key = floori((count - 1) * 0.5)
	var step: float = PI / (count - 1 + k.keystone_share)
	var angle: float = PI
	for i: int in count:
		ring.joints.append(angle)
		angle -= step * (k.keystone_share if i == ring.key else 1.0)
	ring.joints.append(0.0)
	for i: int in range(1, count):
		if i != ring.key and i != ring.key + 1:
			ring.joints[i] += draws.between(-1.0, 1.0) * k.joint_jitter * step
	var segments: int = maxi(1, roundi(k.soffit_segments))
	var widest: float = 0.0
	for i: int in count:
		var a: float = ring.joints[i]
		var b: float = ring.joints[i + 1]
		widest = maxf(widest, (a - b) / segments)
		var outline: PackedVector2Array = PackedVector2Array()
		outline.append(ring._top(a) if i == ring.key else ring._at(a, ring.outer()))
		for s: int in segments + 1:
			outline.append(ring._at(lerpf(a, b, float(s) / segments), ring.radius))
		outline.append(ring._top(b) if i == ring.key else ring._at(b, ring.outer()))
		ring.stones.append(outline)
		ring.proud.append(draws.between(k.proud_min, k.proud_max) + (k.keystone_proud if i == ring.key else 0.0))
	ring.inner = ring.radius * cos(widest * 0.5)
	_ring = ring
	return ring


## Returns the half width and the top of the largest rectangle standing on the ground that lies
## inside the clear area of `ring`: under the springing it is the span wide; above, its top corners
## lie on the circle the soffit's straight pieces hold.
static func clear_rect(ring: Ring) -> Vector2:
	var s: float = maxf(ring.spring, 0.0)
	var r: float = ring.inner
	var rise: float = (-s + sqrt(s * s + 8.0 * r * r)) / (4.0 * r)
	return Vector2(r * sqrt(1.0 - rise * rise), s + r * rise)


## Returns the rectangle of `ring`'s clear area (`clear_rect`) for an arch standing in `frame`: its
## normal along the frame's +z, into the room on the arch's front; unit axes at right angles.
static func opening_rect(frame: Transform3D, ring: Ring) -> OpeningRect:
	var size: Vector2 = clear_rect(ring)
	var axes: Basis = frame.basis.orthonormalized()
	var rect: OpeningRect = OpeningRect.new()
	rect.centre = frame * Vector3(0.0, size.y * 0.5, 0.0)
	rect.normal = axes.z
	rect.axis_u = axes.x
	rect.axis_v = axes.y
	rect.half_u = size.x * frame.basis.x.length()
	rect.half_v = size.y * 0.5 * frame.basis.y.length()
	return rect


## Remembers `ring`, standing in `frame` and laid by `builder`, as the one `arch_opening` declares.
func hold(builder: PlaceBuilder, frame: Transform3D, ring: Ring) -> void:
	_held_builder = builder
	_held_frame = frame
	_ring = ring


## Returns the rectangle of the clear area of the arch last held (`opening_rect`), declaring
## nothing; null before the first. A gate frame stands in it (story 046).
func held_rect() -> OpeningRect:
	if _ring == null or _held_builder == null:
		return null
	return opening_rect(_held_frame, _ring)


## Returns the builder that laid the arch last held, or null before the first.
func held_builder() -> PlaceBuilder:
	return _held_builder


## Declares the opening through the arch last built, from `room_a` on its front to `room_b` behind,
## with the builder that built it, and returns its rectangle (`opening_rect`); null before the first.
func arch_opening(room_a: StringName, room_b: StringName) -> OpeningRect:
	if _ring == null or _held_builder == null:
		return null
	var rect: OpeningRect = opening_rect(_held_frame, _ring)
	_held_builder.opening(room_a, room_b, rect)
	return rect


func _build(builder: PlaceBuilder, frame: Transform3D, params: Dictionary, _detail: Detail,
		piece_name: StringName) -> int:
	var k: PlaceKitArchKnobs = _knobs
	var span: float = float(params.get("span", 0.0))
	var thick: float = float(params.get("thick", 0.0))
	var rise: float = float(params.get("rise", span * 0.5))
	var spring: float = float(params.get("spring", k.clear_least))
	var depth: float = float(params.get("ring", k.ring_depth))
	var least_top: float = spring + span * 0.5 + depth + k.keystone_rise_min
	var key_top: float = float(params.get("key_top", least_top))
	var room_front: StringName = StringName(str(params.get("room_front", "")))
	var room_back: StringName = StringName(str(params.get("room_back", "")))
	var chamfers: float = 4.0 * k.bevel
	if span <= chamfers or thick <= chamfers or depth <= chamfers:
		builder.add_problem("kit arch '%s': span %.2f m, thickness %.2f m and ring %.2f m; each must be over %.2f m"
				% [piece_name, span, thick, depth, chamfers])
		return 0
	if absf(rise - span * 0.5) > k.rise_tolerance * span * 0.5:
		builder.add_problem("kit arch '%s': rises %.3f m over a %.2f m span; a round arch rises half its span"
				% [piece_name, rise, span])
		return 0
	if spring < 0.0 or key_top < least_top - EPS:
		builder.add_problem("kit arch '%s': springs %.2f m up with its keystone's top at %.2f m; the springing is at least 0 and the top at least %.2f m"
				% [piece_name, spring, key_top, least_top])
		return 0
	if (room_front == &"") != (room_back == &""):
		builder.add_problem("kit arch '%s': names one room of the two it stands between" % piece_name)
		return 0
	if spring < k.clear_least - EPS:
		builder.add_warning("kit arch '%s': %.2f m clear at its springing, under %.2f m"
				% [piece_name, spring, k.clear_least])
	var ring: Ring = plan(span, depth, spring, key_top,
			PlaceKitDraws.new(builder.seed_for(StringName("%s/ring" % piece_name))))
	hold(builder, frame, ring)
	var place: Callable = func(p: Vector3) -> Vector3: return frame * p
	var stones: PlaceKitStones = PlaceKitStones.new(builder, StringName(str(params.get("shader", DEFAULT_SHADER))),
			place, frame.basis, k.bevel)
	return lay_ring(builder, stones, ring, thick, room_front, room_back)


## Lays the voussoirs of `ring` with `stones`, `thick` through and each proud by its own figure:
## whole in the current room, or between `room_front` and `room_back` as halves; the room current
## before is current after. Returns how many triangles it made.
static func lay_ring(builder: PlaceBuilder, stones: PlaceKitStones, ring: Ring, thick: float,
		room_front: StringName, room_back: StringName) -> int:
	var split: bool = room_front != &""
	var kept: StringName = builder.current_room()
	var made: int = 0
	for side: int in [1, -1]:
		if not split and side == -1:
			break
		if split:
			builder.room(room_front if side == 1 else room_back)
		for i: int in ring.stones.size():
			var z: float = thick * 0.5 + ring.proud[i]
			made += stones.prism(ring.stones[i], -z, z, side if split else 0)
	if split and kept != &"":
		builder.room(kept)
	return made
