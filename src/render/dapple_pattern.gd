## The sun flecks' pattern (period-rendering story 021; ADR-0002 Key Interfaces, "a grounded vertex
## carries ... the weight of the sun flecks (vertex alpha, as in the look test)"): one fixed image that
## `env_dapple.gdshaderinc` reads through the global sampler `dapple_pattern`. `RenderBridge` builds it
## in `setup` and holds it until `teardown`. It is light, not a surface, so it is made here and never
## kept as a file. Red holds soft spots of several sizes and shapes, gathered in clusters and run
## together where they overlap (the images of the sun the gaps between leaves throw). Green holds
## slow noise that says where the leaves leave no gap at all. It repeats without a seam.
## After the look test's `_dapple_image()` (`prototypes/look-test-room/main.gd`), whose pictures the art
## bible's "How a wood is lit" was written from. The spot figures are that pass's. There is no chance
## in it: every spot's place, size, brightness, squash and turn, and every lattice value of the slow
## noise, comes from a fixed integer hash of its index, so it is the same image in every run and on
## every machine. Flecks never move (art bible, "Flecks do not move"), so nothing here reads a clock.
## Static functions with no state: safe from any thread.
##
## Example:
## [codeblock]
## var pattern: ImageTexture = ImageTexture.create_from_image(DapplePattern.image())
## [/codeblock]
class_name DapplePattern
extends RefCounted

## The pattern's side, in texels.
const SIDE: int = 256
## The spots: how many, how many cluster hubs, and every `LONE_EVERY`th spot lies anywhere rather
## than by a hub.
const SPOTS: int = 250
const HUBS: int = 9
const LONE_EVERY: int = 5
## How far a clustered spot lies from its hub, in texels, and the curve that keeps most of them near.
const CLUSTER_REACH: float = 38.0
const CLUSTER_CURVE: float = 0.7
## A spot's radius in texels, from the smallest to the largest, and the curve that favours small ones.
const RADIUS_RANGE: Vector2 = Vector2(5.0, 23.0)
const RADIUS_CURVE: float = 1.5
## A spot's brightness and how squashed it is across (1 is round).
const GAIN_RANGE: Vector2 = Vector2(0.55, 1.0)
const SQUASH_RANGE: Vector2 = Vector2(0.6, 1.0)
## Where the summed spots go from none to full (so overlapping spots run together).
const SPOT_EDGE: Vector2 = Vector2(0.27, 1.05)
## The slow noise: lattice cells across the side for its broad layer and its finer layer (each a
## whole number, so it wraps without a seam), and the finer layer's share.
const GAP_CELLS: int = 4
const GAP_FINE_CELLS: int = 8
const GAP_FINE_SHARE: float = 0.35
## The slow noise's values are stretched from this range to 0 to 1 (a lattice average rarely reaches
## the ends), so the flecks' cut (0.3 to 0.52 in `env_dapple`) falls inside it.
const GAP_STRETCH: Vector2 = Vector2(0.2, 0.8)
## Where each draw's index starts, so the spots, the hubs and the two noise layers never share one.
const SPOT_SALT: int = 0
const HUB_SALT: int = 100003
const GAP_SALT: int = 200003
const GAP_FINE_SALT: int = 300007
## The draws one spot takes.
const DRAWS_PER_SPOT: int = 9

const _MASK32: int = 0xffffffff
const _TWO_TO_32: float = 4294967296.0


## The pattern as a new RGB8 image of `SIDE` by `SIDE`, no mipmaps (averaged out, the flecks on a far
## road would fade to nothing): red the spots, green the gaps, blue 0. The same pixels on every call.
static func image() -> Image:
	var spots: PackedFloat32Array = _spots()
	var gaps: PackedFloat32Array = _gaps()
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(SIDE * SIDE * 3)
	for at: int in SIDE * SIDE:
		bytes[at * 3] = roundi(smoothstep(SPOT_EDGE.x, SPOT_EDGE.y, spots[at]) * 255.0)
		bytes[at * 3 + 1] = roundi(gaps[at] * 255.0)
	return Image.create_from_data(SIDE, SIDE, false, Image.FORMAT_RGB8, bytes)


## A fixed value from 0 to under 1 for the whole number `n`: an integer hash (no chance, no state).
static func draw(n: int) -> float:
	var h: int = (n * 0x27d4eb2d + 0x165667b1) & _MASK32
	h ^= h >> 15
	h = (h * 0x2c1b3c6d) & _MASK32
	h ^= h >> 12
	h = (h * 0x297a2d39) & _MASK32
	h ^= h >> 15
	return float(h) / _TWO_TO_32


# The summed soft spots, wrapping at the edges, before the edge curve.
static func _spots() -> PackedFloat32Array:
	var spots: PackedFloat32Array = PackedFloat32Array()
	spots.resize(SIDE * SIDE)
	var hubs: Array[Vector2] = []
	for i: int in HUBS:
		hubs.append(Vector2(draw(HUB_SALT + i * 2), draw(HUB_SALT + i * 2 + 1)) * SIDE)
	for i: int in SPOTS:
		var d: int = SPOT_SALT + i * DRAWS_PER_SPOT
		var c: Vector2 = Vector2(draw(d), draw(d + 1)) * SIDE
		if i % LONE_EVERY != 0:
			var a: float = draw(d + 2) * TAU
			c = hubs[i % HUBS] + Vector2(cos(a), sin(a)) * pow(draw(d + 3), CLUSTER_CURVE) * CLUSTER_REACH
		var r: float = lerpf(RADIUS_RANGE.x, RADIUS_RANGE.y, pow(draw(d + 4), RADIUS_CURVE))
		var gain: float = lerpf(GAIN_RANGE.x, GAIN_RANGE.y, draw(d + 5))
		var squash: float = lerpf(SQUASH_RANGE.x, SQUASH_RANGE.y, draw(d + 6))
		var turn: float = draw(d + 7) * PI
		_add_spot(spots, c, r, gain, squash, turn)
	return spots


# One soft spot of radius `r` at `c`, squashed across and turned, added where it reaches (wrapping).
static func _add_spot(spots: PackedFloat32Array, c: Vector2, r: float, gain: float, squash: float, turn: float) -> void:
	var cos_t: float = cos(turn)
	var sin_t: float = sin(turn)
	var reach: int = ceili(r) + 1
	var cx: int = floori(c.x)
	var cy: int = floori(c.y)
	for dy: int in range(-reach, reach + 1):
		var oy0: float = cy + dy + 0.5 - c.y
		var row: int = posmod(cy + dy, SIDE) * SIDE
		for dx: int in range(-reach, reach + 1):
			var ox0: float = cx + dx + 0.5 - c.x
			var ox: float = ox0 * cos_t - oy0 * sin_t
			var oy: float = (ox0 * sin_t + oy0 * cos_t) / squash
			var dist: float = sqrt(ox * ox + oy * oy)
			if dist < r:
				spots[row + posmod(cx + dx, SIDE)] += (1.0 - smoothstep(0.0, r, dist)) * gain


# The slow noise that leaves whole stretches with no flecks: two layers of smooth value noise on
# lattices that wrap, stretched to 0 to 1.
static func _gaps() -> PackedFloat32Array:
	var broad: PackedFloat32Array = _value_noise(GAP_CELLS, GAP_SALT)
	var fine: PackedFloat32Array = _value_noise(GAP_FINE_CELLS, GAP_FINE_SALT)
	var gaps: PackedFloat32Array = PackedFloat32Array()
	gaps.resize(SIDE * SIDE)
	for at: int in SIDE * SIDE:
		var v: float = lerpf(broad[at], fine[at], GAP_FINE_SHARE)
		gaps[at] = clampf(inverse_lerp(GAP_STRETCH.x, GAP_STRETCH.y, v), 0.0, 1.0)
	return gaps


# Smooth value noise over the whole side on a lattice of `cells` by `cells` that wraps.
static func _value_noise(cells: int, salt: int) -> PackedFloat32Array:
	var lattice: PackedFloat32Array = PackedFloat32Array()
	lattice.resize(cells * cells)
	for i: int in cells * cells:
		lattice[i] = draw(salt + i)
	# Per texel along one axis: its lattice cell, the next (wrapped) and the smoothed share between.
	var low: PackedInt32Array = PackedInt32Array()
	var high: PackedInt32Array = PackedInt32Array()
	var share: PackedFloat32Array = PackedFloat32Array()
	var size: float = float(SIDE) / cells
	for t: int in SIDE:
		var f: float = (t + 0.5) / size
		var i: int = floori(f)
		low.append(posmod(i, cells))
		high.append(posmod(i + 1, cells))
		share.append(smoothstep(0.0, 1.0, f - i))
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(SIDE * SIDE)
	for y: int in SIDE:
		var row_a: int = low[y] * cells
		var row_b: int = high[y] * cells
		var ty: float = share[y]
		for x: int in SIDE:
			var top: float = lerpf(lattice[row_a + low[x]], lattice[row_a + high[x]], share[x])
			var bottom: float = lerpf(lattice[row_b + low[x]], lattice[row_b + high[x]], share[x])
			out[y * SIDE + x] = lerpf(top, bottom, ty)
	return out
