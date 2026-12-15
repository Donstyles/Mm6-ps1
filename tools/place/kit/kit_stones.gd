## Squared stones for the place kit (place pipeline story 042): the dressed stone of the art bible's
## one masonry (Section 6), a voussoir, a pier block or a stone cut to meet an arch. A squared stone
## is a prism: its outline is drawn in a piece's elevation (x along the piece, y up) and run through
## the piece along z from `z_back` to `z_front`. Every arris is chamfered by `bevel`, so two stones
## laid edge to edge show a V joint and nothing shows through it. Every face is a builder `quad` or
## `tri` (story 041 lead ruling 3), solid, wound to face out of the stone.
##
## A stone between two rooms is laid as two halves that meet at z = 0 (`part` 1, the front half,
## and -1, the back half), each closed on its own side, as the ashlar wall lays its through stones.
##
## Example:
## ```
## var stones := PlaceKitStones.new(builder, &"spatial_env_baked", func(p: Vector3) -> Vector3: return frame * p,
##		frame.basis, 0.02)
## stones.prism(PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.4), Vector2(0, 0.4)]), -0.35, 0.35, 0)
## ```
class_name PlaceKitStones
extends RefCounted

## The farthest a chamfer's corner may move from its outline corner, in chamfers: a sharper corner
## is held to it.
const MITRE_MOST: float = 4.0
## Points of an outline closer than this, metres, are one point.
const EPS: float = 1e-6

var _builder: PlaceBuilder = null
var _shader: StringName = &""
var _place: Callable = Callable()
var _basis: Basis = Basis.IDENTITY
var _bevel: float = 0.0


## Lays stones with `builder` drawn by `shader`. `place` maps a point in the piece's own space to
## the place's (a Callable(Vector3) -> Vector3); `basis` turns a direction the same way, near
## enough to wind a face. `bevel` is the chamfer on every arris, metres.
func _init(builder: PlaceBuilder, shader: StringName, place: Callable, basis: Basis, bevel: float) -> void:
	_builder = builder
	_shader = shader
	_place = place
	_basis = basis
	_bevel = bevel


## Lays the squared stone whose elevation is `outline` (three or more points, either way round),
## through from `z_back` to `z_front`: whole for `part` 0, its front half (z from 0) for 1, its back
## half for -1. An edge level at a height in `beds` gets no side face: a bed another squared stone
## closes (a pier's stones, story 042), its chamfers meeting that stone's. Returns how many
## triangles it made.
func prism(outline: PackedVector2Array, z_back: float, z_front: float, part: int,
		beds: PackedFloat64Array = PackedFloat64Array()) -> int:
	var ring: PackedVector2Array = ccw(outline)
	var m: int = ring.size()
	if m < 3:
		return 0
	var inset: PackedVector2Array = _inset(ring, _bevel)
	var made: int = 0
	if part >= 0:
		made += _face_side(ring, inset, z_front, 1.0)
	if part <= 0:
		made += _face_side(ring, inset, z_back, -1.0)
	var lo: float = z_back + _bevel if part <= 0 else 0.0
	var hi: float = z_front - _bevel if part >= 0 else 0.0
	for i: int in m:
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % m]
		if _on_bed(a, b, beds):
			continue
		var out: Vector2 = Vector2(b.y - a.y, a.x - b.x).normalized()
		made += quad(Vector3(a.x, a.y, lo), Vector3(b.x, b.y, lo), Vector3(b.x, b.y, hi), Vector3(a.x, a.y, hi),
				Vector3(out.x, out.y, 0.0))
	return made


## Lays the quad a, b, c, d (in the piece's own space) facing `toward`. Returns its triangles.
func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3) -> int:
	return _builder.quad(_shader, _place.call(a), _place.call(b), _place.call(c), _place.call(d),
			_basis * toward, true)


## Lays the triangle a, b, c (in the piece's own space) facing `toward`. Returns its triangles.
func tri(a: Vector3, b: Vector3, c: Vector3, toward: Vector3) -> int:
	return _builder.tri(_shader, _place.call(a), _place.call(b), _place.call(c), _basis * toward, true)


## Returns `outline` without repeated points, going round anticlockwise seen from +z.
static func ccw(outline: PackedVector2Array) -> PackedVector2Array:
	var ring: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in outline:
		if ring.is_empty() or ring[ring.size() - 1].distance_to(p) > EPS:
			ring.append(p)
	if ring.size() > 1 and ring[0].distance_to(ring[ring.size() - 1]) <= EPS:
		ring.remove_at(ring.size() - 1)
	var area: float = 0.0
	for i: int in ring.size():
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % ring.size()]
		area += a.x * b.y - b.x * a.y
	if area < 0.0:
		ring.reverse()
	return ring


# True when the edge a to b is level at one of the heights `beds`.
static func _on_bed(a: Vector2, b: Vector2, beds: PackedFloat64Array) -> bool:
	for h: float in beds:
		if absf(a.y - h) < 1e-4 and absf(b.y - h) < 1e-4:
			return true
	return false


# One face of the stone at `z`, facing `s` along z: the inset outline and its chamfer down to the
# outline `s * bevel` back.
func _face_side(ring: PackedVector2Array, inset: PackedVector2Array, z: float, s: float) -> int:
	var m: int = ring.size()
	var made: int = 0
	var facing: Vector3 = Vector3(0.0, 0.0, s)
	var order: PackedInt32Array = Geometry2D.triangulate_polygon(inset)
	if order.size() < 3:
		order = PackedInt32Array()
		for i: int in range(1, m - 1):
			order.append_array(PackedInt32Array([0, i, i + 1]))
	for i: int in range(0, order.size() - 2, 3):
		var a: Vector2 = inset[order[i]]
		var b: Vector2 = inset[order[i + 1]]
		var c: Vector2 = inset[order[i + 2]]
		made += tri(Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(c.x, c.y, z), facing)
	var back: float = z - s * _bevel
	for i: int in m:
		var j: int = (i + 1) % m
		var out: Vector2 = Vector2(ring[j].y - ring[i].y, ring[i].x - ring[j].x).normalized()
		made += quad(Vector3(ring[i].x, ring[i].y, back), Vector3(ring[j].x, ring[j].y, back),
				Vector3(inset[j].x, inset[j].y, z), Vector3(inset[i].x, inset[i].y, z),
				Vector3(out.x, out.y, s))
	return made


# `ring` (anticlockwise) with every edge moved in by `by`: each corner where its two moved edges
# meet, held to `MITRE_MOST` times `by` from where it was.
static func _inset(ring: PackedVector2Array, by: float) -> PackedVector2Array:
	var m: int = ring.size()
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in m:
		var p: Vector2 = ring[i]
		var before: Vector2 = (p - ring[(i + m - 1) % m]).normalized()
		var after: Vector2 = (ring[(i + 1) % m] - p).normalized()
		var n0: Vector2 = Vector2(-before.y, before.x)
		var n1: Vector2 = Vector2(-after.y, after.x)
		var denominator: float = 1.0 + n0.dot(n1)
		var move: Vector2 = n0 * by if denominator < 1e-6 else (n0 + n1) * by / denominator
		if move.length() > MITRE_MOST * by:
			move = move.normalized() * MITRE_MOST * by
		out.append(p + move)
	return out
