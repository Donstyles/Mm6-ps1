## The soft blend of ground kinds across a terrain mesh (place pipeline story 029, lead ruling 4):
## from each face's kind, the share of each kind at every corner of the mesh, at most `MOST` kinds a
## corner, the shares summing to 1.
##
## **The fall.** A border is a mesh edge between two faces of different kinds. At a corner, a kind
## one of its faces has stands 0 from the corner; any other kind stands as far as its nearest border
## edge (measured in space, so a blend runs down a cliff's face as it runs across flat ground). A
## kind's share is `0.5 - distance / blend_width`, never under 0: half on the border, falling to
## nothing half a `blend_width` outside it, and so the kind within falls from 1 to 0 across one
## `blend_width`. What the shares leave short of 1 goes to the corner's own kind; shares over 1
## (three kinds meeting) are scaled to 1. Past `MOST` kinds the heaviest are kept and scaled to 1.
## The mesh carries the fall only at its corners (ruling 6): between two corners it runs straight.
##
## **What the shader reads** (`spatial_env_blend.gdshader`, period-rendering story 020): one
## material draws a base tile and two overlays, weighted by `UV2` (x: the first overlay over the
## base, y: the second overlay over both). `lay` gives a triangle its kinds in the look table's
## order (base, first overlay, second overlay) and, a corner, `UV2 = (over / (base + over), second)`,
## so `mix(mix(base, over, x), second, y)` weighs the three by their shares.
##
## Example: `var blend := PlaceGroundBlend.build(mesh.positions, mesh.triangles, mesh.kinds, 1.5)`,
## then `blend.lay(t, look)` for each triangle `t`.
class_name PlaceGroundBlend
extends RefCounted

## The most kinds a corner or a triangle carries: the blend shader's three tiles.
const MOST: int = 3
## The tiles the blend shader draws a triangle with: what one `UV2` can weigh.
const TILES: int = 3
## The share a kind has on its own border.
const HALF: float = 0.5
## A share under this is none.
const NONE: float = 1e-6

## What one triangle is drawn with.
class Lay:
	extends RefCounted
	## Its kinds: the base, then the first overlay, then the second; one to `MOST` of them.
	var kinds: Array[StringName] = []
	## `UV2` at its three corners, as the blend shader reads it.
	var uv2: PackedVector2Array = PackedVector2Array()
	## Each corner's share of each of `kinds`, three a corner, a missing kind's share 0.
	var shares: PackedFloat32Array = PackedFloat32Array()

## Every kind the faces use, in first-use order; a corner's kinds are places in this list.
var kind_names: Array[StringName] = []

var _triangles: PackedInt32Array = PackedInt32Array()
var _face_kind: PackedInt32Array = PackedInt32Array()
# A corner's kinds (places in `kind_names`) and their shares, `MOST` a corner, -1 and 0 for none.
var _kinds: PackedInt32Array = PackedInt32Array()
var _shares: PackedFloat32Array = PackedFloat32Array()


## Works out every corner's shares for the mesh of `positions` and `triangles` (three corners a
## face) whose faces have `kinds`, falling across `blend_width` metres at each border.
static func build(positions: PackedVector3Array, triangles: PackedInt32Array, kinds: Array[StringName],
		blend_width: float) -> PlaceGroundBlend:
	var out: PlaceGroundBlend = PlaceGroundBlend.new()
	out._triangles = triangles
	var count: int = positions.size()
	var touching: PackedInt64Array = PackedInt64Array()
	touching.resize(count)
	touching.fill(0)
	out._face_kind.resize(kinds.size())
	for t: int in kinds.size():
		var k: int = out.kind_names.find(kinds[t])
		if k < 0:
			k = out.kind_names.size()
			out.kind_names.append(kinds[t])
		out._face_kind[t] = k
		for c: int in 3:
			touching[triangles[t * 3 + c]] |= 1 << k
	# The borders: each edge two faces of different kinds share, filed by the squares it crosses.
	var reach: float = maxf(blend_width * HALF, 1e-3)
	var first: Dictionary[int, int] = {}
	var edges: PackedInt32Array = PackedInt32Array()
	var filed: Dictionary[Vector3i, PackedInt32Array] = {}
	for t: int in kinds.size():
		for c: int in 3:
			var p: int = triangles[t * 3 + c]
			var q: int = triangles[t * 3 + (c + 1) % 3]
			var key: int = mini(p, q) * count + maxi(p, q)
			if not first.has(key):
				first[key] = out._face_kind[t]
				continue
			var other: int = first[key]
			if other == out._face_kind[t]:
				continue
			var e: int = edges.size() / 4
			edges.append_array(PackedInt32Array([p, q, other, out._face_kind[t]]))
			var lo: Vector3 = positions[p].min(positions[q]) / reach
			var hi: Vector3 = positions[p].max(positions[q]) / reach
			for x: int in range(floori(lo.x), floori(hi.x) + 1):
				for y: int in range(floori(lo.y), floori(hi.y) + 1):
					for z: int in range(floori(lo.z), floori(hi.z) + 1):
						var cell: Vector3i = Vector3i(x, y, z)
						if not filed.has(cell):
							filed[cell] = PackedInt32Array()
						filed[cell].append(e)
	out._kinds.resize(count * MOST)
	out._kinds.fill(-1)
	out._shares.resize(count * MOST)
	out._shares.fill(0.0)
	var names: int = out.kind_names.size()
	var raw: PackedFloat32Array = PackedFloat32Array()
	raw.resize(names)
	for v: int in count:
		var own: int = touching[v]
		if own == 0:
			continue
		var at: Vector3 = positions[v]
		var home: Vector3i = Vector3i((at / reach).floor())
		for k: int in names:
			raw[k] = HALF if own & (1 << k) != 0 else 0.0
		for x: int in range(home.x - 1, home.x + 2):
			for y: int in range(home.y - 1, home.y + 2):
				for z: int in range(home.z - 1, home.z + 2):
					var cell: Vector3i = Vector3i(x, y, z)
					if not filed.has(cell):
						continue
					for e: int in filed[cell]:
						var a: Vector3 = positions[edges[e * 4]]
						var b: Vector3 = positions[edges[e * 4 + 1]]
						var d: float = Geometry3D.get_closest_point_to_segment(at, a, b).distance_to(at)
						var share: float = HALF - d / blend_width if blend_width > 0.0 else 0.0
						if share <= 0.0:
							continue
						for side: int in 2:
							var k: int = edges[e * 4 + 2 + side]
							if own & (1 << k) == 0 and share > raw[k]:
								raw[k] = share
		out._set_corner(v, raw, own)
	return out


## Returns corner `vertex`'s share of `kind`, 0 when it carries none of it.
func share(vertex: int, kind: StringName) -> float:
	var k: int = kind_names.find(kind)
	for n: int in MOST:
		if k >= 0 and _kinds[vertex * MOST + n] == k:
			return _shares[vertex * MOST + n]
	return 0.0


## Returns the kinds corner `vertex` carries, heaviest first.
func kinds_at(vertex: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for n: int in MOST:
		if _kinds[vertex * MOST + n] >= 0:
			out.append(kind_names[_kinds[vertex * MOST + n]])
	return out


## Returns what triangle `t` is drawn with: the kinds its corners carry (its own kind and the
## heaviest two others, when they carry more than `MOST` between them), in `look`'s order, and each
## corner's `UV2`. A kind `look` has no row for sorts last.
func lay(t: int, look: PlaceGroundLook) -> Lay:
	var own: int = _face_kind[t]
	var sums: Dictionary[int, float] = {own: 0.0}
	for c: int in 3:
		var v: int = _triangles[t * 3 + c]
		for n: int in MOST:
			var k: int = _kinds[v * MOST + n]
			if k >= 0:
				sums[k] = sums.get(k, 0.0) + _shares[v * MOST + n]
	var kept: Array[int] = []
	kept.assign(sums.keys())
	kept.sort_custom(func(p: int, q: int) -> bool:
		if (p == own) != (q == own):
			return p == own
		if sums[p] != sums[q]:
			return sums[p] > sums[q]
		return p < q)
	if kept.size() > MOST:
		kept.resize(MOST)
	kept.sort_custom(func(p: int, q: int) -> bool:
		var op: int = look.order(kind_names[p]) if look != null else p
		var oq: int = look.order(kind_names[q]) if look != null else q
		if op != oq:
			return oq < 0 or (op >= 0 and op < oq)
		return p < q)
	var out: Lay = Lay.new()
	for k: int in kept:
		out.kinds.append(kind_names[k])
	for c: int in 3:
		var v: int = _triangles[t * 3 + c]
		# One share a kept kind (as many as `kept` holds, so a changed `MOST` is carried, not broken).
		var w: PackedFloat32Array = PackedFloat32Array()
		w.resize(maxi(kept.size(), TILES))
		w.fill(0.0)
		var total: float = 0.0
		for n: int in MOST:
			var slot: int = kept.find(_kinds[v * MOST + n])
			if slot >= 0:
				w[slot] = _shares[v * MOST + n]
				total += w[slot]
		if total < NONE:
			w.fill(0.0)
			w[kept.find(own)] = 1.0
		else:
			for n: int in w.size():
				w[n] /= total
		out.shares.append_array(PackedFloat32Array([w[0], w[1], w[2]]))
		out.uv2.append(Vector2(w[1] / (w[0] + w[1]) if w[0] + w[1] > NONE else 0.0, w[2]))
	return out


## Returns the shares `(base, over, second)` a `UV2` of the blend shader stands for: what `lay`
## wrote, read back. (Where the second overlay is everything, the base takes what is left: none.)
static func shares_of(uv2: Vector2) -> Vector3:
	var rest: float = 1.0 - uv2.y
	return Vector3(rest * (1.0 - uv2.x), rest * uv2.x, uv2.y)


# Keeps corner `v`'s `MOST` heaviest shares of `raw` (one a kind), summing to 1.
func _set_corner(v: int, raw: PackedFloat32Array, own: int) -> void:
	var total: float = 0.0
	for k: int in raw.size():
		total += raw[k]
	if total < 1.0 - NONE:
		# One kind of its own (two would sum to 1 already): it takes what the others leave.
		for k: int in raw.size():
			if own & (1 << k) != 0:
				raw[k] += 1.0 - total
				break
	var order: Array[int] = []
	for k: int in raw.size():
		if raw[k] > NONE:
			order.append(k)
	order.sort_custom(func(p: int, q: int) -> bool:
		return raw[p] > raw[q] if raw[p] != raw[q] else p < q)
	if order.size() > MOST:
		order.resize(MOST)
	var kept: float = 0.0
	for k: int in order:
		kept += raw[k]
	for n: int in order.size():
		_kinds[v * MOST + n] = order[n]
		_shares[v * MOST + n] = raw[order[n]] / kept
