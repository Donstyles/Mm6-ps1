# PROTOTYPE - NOT FOR PRODUCTION
# The place: a walled wayside court the wood is taking back. A dark gate passage opens
# through a round arch onto the court; the far wall has fallen, and past the gap the
# ground drops to a wooded valley with a leaning tower in the haze.
# Built from design/art/art-bible.md: one masonry, round arches, a road that runs to a
# threshold, growth climbing the lower third, a broken skyline, one made light.
# Second pass, after the owner's word of 2026-12-08 ("not geometric, just crudely
# modelled"): the floor is rolling ground, not a plane; walls lean, bulge and break along
# ragged lines; trunks bend and fork; stones are lumps, not boxes.
# Fourth pass, after the owner's "More references" of 2026-12-12: the gate passage is open
# to the south now, and a road comes to it through a wood whose leaves close overhead.
# Everything of that approach lies south of APPROACH_Z and is built last, with its own
# dice, so the court's six first views keep every stone and tuft where it was.
extends RefCounted

const Soup := preload("res://soup.gd")
const UP := Vector3.UP
const WALL_T := 0.7
const WALL_H := 4.5
const WELL := Vector3(-2.75, 0, -1.5)
const FIRE := Vector3(-3.2, 0, 4.3)
# The block of ground cells left out round the well; _well() closes the ring between this
# block and the well's wall, so the shaft is open all the way down.
const WELL_CUT := Rect2(-4.0, -3.0, 2.5, 3.0)
const POOL := Vector3(4.5, 0, -4.75)
const POOL_HALF := Vector2(1.5, 1.75)

# x, z, height, crown radius, trunk radius, leaf cards, lean x, lean z
const COURT_TREES := [
	[-6.0, 4.9, 6.2, 3.5, 0.44, 70, 1.8, -1.4],
	[-6.2, -7.1, 5.4, 2.9, 0.30, 46, 0.8, 0.6],
]
const WOOD_TREES := [
	[-5.2, -13.0, 7.5, 3.6], [-9.5, -11.0, 8.5, 4.0], [5.2, -14.5, 7.0, 3.4], [9.5, -12.0, 9.0, 4.2],
	[-3.4, -18.5, 6.5, 3.2], [7.5, -18.8, 7.5, 3.6], [13.0, -16.0, 8.0, 4.0], [-13.5, -15.5, 8.5, 4.0],
	[11.5, -4.0, 9.0, 4.2], [12.5, 3.0, 8.0, 4.0], [10.8, 9.0, 8.5, 4.0],
	[-12.5, -3.0, 9.0, 4.2], [-12.0, 6.0, 8.0, 3.8], [-14.0, -9.0, 9.5, 4.4],
	[-6.0, 14.0, 8.5, 4.0], [5.5, 15.0, 9.0, 4.2], [0.5, 17.0, 9.5, 4.2],
]
# Two of those stood where the road and its clearing are now. They are still rolled for, so
# the dice fall as before, but they are not drawn: one is a stump, one is gone.
const FELLED := [Vector2(-6.0, 14.0), Vector2(0.5, 17.0)]
const STUMP := Vector2(-6.0, 14.0)

# --- the approach ---
const GATE_Z := 11.4
# The old ground ends here. No height or ground weight changes north of this line.
const APPROACH_Z := 14.0
# The fine ground of the approach, and the block inside which the old far wood is not drawn.
const APPROACH := Rect2(-14.0, 14.0, 28.0, 32.0)
const APPROACH_CLEAR := Rect2(-23.5, 13.5, 47.0, 42.0)
# The great trees: x, z, height, crown radius, trunk radius, lean x, lean z, leaf sprays,
# and the side (x) their two lowest limbs reach toward: over the road.
const GREAT_TREES := [
	# West of the road, from the clearing's edge outward.
	[-2.4, 23.0, 11.5, 5.0, 0.50, -0.8, 0.7, 80, 1.0],
	[-1.8, 28.5, 12.5, 5.2, 0.58, 0.6, -0.2, 84, 1.0],
	[-3.0, 34.0, 11.0, 4.8, 0.46, 0.5, 0.5, 76, 1.0],
	[-3.2, 38.4, 13.0, 5.4, 0.54, 0.9, -0.4, 88, 1.0],
	[-4.0, 43.5, 12.0, 5.0, 0.50, 0.6, 0.3, 80, 1.0],
	[-2.6, 48.0, 12.0, 5.0, 0.48, 0.3, 0.0, 70, 1.0],
	# East of it.
	[5.2, 20.4, 11.0, 4.8, 0.48, -0.5, 0.3, 76, -1.0],
	[5.5, 25.4, 12.5, 5.2, 0.56, -0.7, 0.0, 84, -1.0],
	[5.6, 30.2, 11.5, 5.0, 0.50, -0.4, 0.4, 80, -1.0],
	[4.2, 33.6, 10.5, 4.4, 0.36, -0.6, -0.3, 64, -1.0],
	[3.3, 37.6, 13.0, 5.4, 0.56, -0.8, 0.2, 88, -1.0],
	[4.4, 43.0, 12.0, 5.0, 0.50, -0.5, 0.0, 80, -1.0],
	# The second rank, thinner, behind them.
	[-7.5, 26.5, 11.0, 4.6, 0.38, 0.4, 0.3, 56, 1.0],
	[-8.6, 32.0, 12.0, 4.8, 0.40, 0.2, -0.3, 56, 1.0],
	[-7.0, 38.0, 11.0, 4.6, 0.36, 0.5, 0.2, 56, 1.0],
	[-11.0, 24.5, 11.5, 4.6, 0.38, -0.4, 0.5, 50, 1.0],
	[-10.5, 43.0, 12.0, 4.8, 0.40, 0.3, 0.0, 50, 1.0],
	[-12.0, 34.5, 11.0, 4.6, 0.36, 0.0, 0.3, 50, 1.0],
	[9.0, 19.5, 11.0, 4.6, 0.38, -0.3, 0.2, 56, -1.0],
	[9.5, 25.8, 12.0, 4.8, 0.40, -0.4, -0.2, 56, -1.0],
	[8.6, 31.5, 11.0, 4.6, 0.36, -0.2, 0.4, 56, -1.0],
	[9.8, 37.5, 12.0, 4.8, 0.40, -0.5, 0.0, 56, -1.0],
	[8.5, 43.5, 11.5, 4.6, 0.38, -0.3, 0.2, 50, -1.0],
	[12.6, 30.0, 11.0, 4.6, 0.36, 0.0, 0.0, 50, -1.0],
	# The flanks and the far end, past the fine ground: they close the wood on every side
	# but the clearing's, so no view down the road ends in an open field.
	[-16.5, 23.5, 11.5, 4.8, 0.36, 0.3, 0.2, 44, 1.0], [-18.0, 30.5, 12.0, 4.8, 0.38, 0.0, -0.3, 44, 1.0],
	[-15.5, 37.0, 11.0, 4.6, 0.34, 0.4, 0.0, 44, 1.0], [-19.5, 41.5, 12.5, 5.0, 0.40, 0.2, 0.3, 44, 1.0],
	[-16.0, 47.0, 11.5, 4.8, 0.36, 0.0, 0.0, 44, 1.0], [-21.5, 26.0, 12.0, 4.8, 0.38, 0.3, 0.3, 40, 1.0],
	[-22.0, 35.5, 11.5, 4.8, 0.36, 0.2, -0.2, 40, 1.0], [-12.5, 49.5, 12.0, 4.8, 0.38, 0.3, 0.0, 44, 1.0],
	[-7.0, 50.5, 12.5, 5.0, 0.42, 0.3, -0.2, 44, 1.0], [-5.5, 54.0, 12.0, 4.8, 0.38, 0.0, 0.0, 40, 1.0],
	[15.5, 17.0, 11.0, 4.6, 0.34, -0.2, 0.2, 44, -1.0], [16.5, 23.5, 12.0, 4.8, 0.38, -0.3, 0.0, 44, -1.0],
	[15.0, 30.0, 11.5, 4.8, 0.36, -0.2, 0.3, 44, -1.0], [17.5, 36.0, 12.5, 5.0, 0.40, -0.3, -0.2, 44, -1.0],
	[15.5, 42.5, 11.5, 4.8, 0.36, -0.2, 0.0, 44, -1.0], [20.5, 27.0, 12.0, 4.8, 0.38, 0.0, 0.0, 40, -1.0],
	[21.0, 39.0, 11.5, 4.8, 0.36, -0.2, 0.2, 40, -1.0], [13.5, 48.5, 12.0, 4.8, 0.38, -0.3, 0.0, 44, -1.0],
	[7.0, 50.0, 12.5, 5.0, 0.42, -0.3, -0.2, 44, -1.0], [2.6, 53.0, 12.0, 4.8, 0.38, 0.0, 0.0, 40, -1.0],
]
# Gaps in the roof: x, z of a spot on the ground and the radius of the shaft of sun that
# reaches it. No crown stands in such a shaft, so the road has pools of plain sunlight.
const SUN_WELLS := [[1.0, 33.0, 1.4], [1.2, 28.0, 1.3], [0.3, 38.3, 1.9], [1.1, 21.0, 1.1], [-1.5, 36.8, 1.2]]

# Young trees between them: x, z, height, crown radius, trunk radius.
const POLE_TREES := [
	[-4.9, 30.6, 7.0, 2.4, 0.15], [6.8, 27.6, 7.5, 2.6, 0.16], [-5.6, 40.6, 6.5, 2.3, 0.14],
	[6.4, 40.2, 7.0, 2.4, 0.15], [-6.2, 21.0, 6.0, 2.2, 0.13], [7.3, 35.0, 6.5, 2.2, 0.14],
]

var s: Soup
var rng := RandomNumberGenerator.new()
var shots: Array = []
var bare_shots: Array = []
var _trunks: Array[Vector2] = []     # the first trees: the old far wood keeps clear of these
var _roots: Array[Vector2] = []      # every trunk the ground heaves round
var _kept: Soup                      # the real soup, while something is built aside and thrown away
var _free_ivy_n := 0                 # which ragged ivy clump comes next
# The ball of sunlit air before the gate; main.gd hands it to the shaders.
var lit_air := {"at": Vector3(-0.3, 2.6, 16.2), "radius": 4.6, "gain": 0.05, "most": 0.4, "rgb": Vector3(1.0, 0.95, 0.80)}


func _init(soup: Soup) -> void:
	s = soup
	rng.seed = 20261208
	for t: Array in COURT_TREES:
		_trunks.append(Vector2(t[0], t[1]))
	for t: Array in WOOD_TREES:
		_trunks.append(Vector2(t[0], t[1]))
	for t in _trunks:
		if t != Vector2(0.5, 17.0):
			_roots.append(t)
	for t: Array in GREAT_TREES:
		_roots.append(Vector2(t[0], t[1]))
	for t: Array in POLE_TREES:
		_roots.append(Vector2(t[0], t[1]))


# What is built between _aside() and _back() rolls the dice as ever and is then thrown away.
func _aside() -> void:
	_kept = s
	s = Soup.new()


func _back() -> void:
	s = _kept


func build() -> void:
	_ground()
	_walls()
	_passage()
	_stair()
	_well()
	_pool()
	_camp()
	_find()
	_trees()
	_growth()
	_rubble()
	_far()
	_approach()
	shots = [
		{"name": "1_threshold", "pos": _eye(0.3, 8.6), "look": Vector3(0.9, 2.5, -8.0), "fov": 60.0},
		{"name": "2_court", "pos": _eye(4.9, 4.6), "look": Vector3(-3.0, 1.9, -4.5), "fov": 66.0},
		{"name": "3_camp", "pos": _eye(0.6, 0.4), "look": Vector3(-4.2, 1.5, 4.8), "fov": 62.0},
		{"name": "4_overlook", "pos": _eye(0.4, -6.6, 1.65), "look": Vector3(6.0, 5.0, -150.0), "fov": 60.0},
		{"name": "5_stair_top", "pos": Vector3(-5.9, 4.4, -3.0), "look": Vector3(3.5, 0.6, -2.5), "fov": 66.0},
		{"name": "6_well", "pos": Vector3(-2.3, 1.95, -0.95), "look": Vector3(-2.8, -4.0, -1.55), "fov": 72.0},
		{"name": "7_road", "pos": _eye(-0.2, 42.3), "look": Vector3(-0.3, 2.9, GATE_Z), "fov": 54.0},
		{"name": "8_under_canopy", "pos": _eye(1.5, 30.0), "look": Vector3(0.7, 8.4, 15.0), "fov": 70.0},
		{"name": "9_gate_from_wood", "pos": _eye(1.8, 27.6), "look": Vector3(0.0, 2.6, GATE_Z), "fov": 60.0},
		# Fifth pass: the ivy up the gate front from close by, where a clump's edge would show.
		{"name": "10_gate_ivy", "pos": _eye(-1.2, 17.4), "look": Vector3(-2.3, 2.7, GATE_Z), "fov": 62.0},
	]
	# For looking at the baked light alone: the approach from straight above (main.gd, --bare).
	bare_shots = [
		{"name": "x_approach_from_above", "pos": Vector3(0.0, 70.0, 29.0), "look": Vector3(0.0, 0.0, 28.0), "fov": 30.0},
		{"name": "x_court_from_above", "pos": Vector3(0.0, 60.0, 1.0), "look": Vector3(0.0, 0.0, 0.0), "fov": 30.0},
	]


func _eye(x: float, z: float, lift: float = 1.6) -> Vector3:
	return Vector3(x, ground_h(x, z) + lift, z)


# --- noise ----------------------------------------------------------------------------

static func _hash(ix: int, iz: int) -> float:
	var h := (ix * 374761393 + iz * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float(h & 0xffff) / 65535.0


static func vnoise(x: float, z: float) -> float:
	var ix := floori(x)
	var iz := floori(z)
	var fx := x - ix
	var fz := z - iz
	fx = fx * fx * (3.0 - 2.0 * fx)
	fz = fz * fz * (3.0 - 2.0 * fz)
	return lerpf(lerpf(_hash(ix, iz), _hash(ix + 1, iz), fx), lerpf(_hash(ix, iz + 1), _hash(ix + 1, iz + 1), fx), fz)


# --- ground ---------------------------------------------------------------------------

static func court_mask(x: float, z: float) -> float:
	return (1.0 - smoothstep(6.4, 7.6, absf(x))) * smoothstep(-8.9, -7.7, z) * (1.0 - smoothstep(5.6, 6.8, z))


# The trodden way from the gate, across the court, out through the breach.
static func path_mask(x: float, z: float) -> float:
	var px := lerpf(0.0, 0.6, clampf((6.0 - z) / 14.0, 0.0, 1.0)) + (vnoise(z * 0.3, 4.0) - 0.5) * 0.8
	var wob := (vnoise(x * 1.1 - 8.0, z * 1.1 + 4.0) - 0.5) * 0.9
	return 1.0 - smoothstep(0.9, 2.0, absf(x - px) + wob)


static func pool_mask(x: float, z: float) -> float:
	var d := Vector2(maxf(absf(x - POOL.x) - POOL_HALF.x, 0.0), maxf(absf(z - POOL.z) - POOL_HALF.y, 0.0)).length()
	return 1.0 - smoothstep(0.1, 1.0, d)


static func _bank(d: float) -> float:
	return 1.0 - smoothstep(0.1, 2.3, d)


func _trunk_near(x: float, z: float) -> float:
	var best := 99.0
	for t in _trunks:
		best = minf(best, Vector2(x - t.x, z - t.y).length())
	return best


func _root_near(x: float, z: float) -> float:
	var best := 99.0
	for t in _roots:
		best = minf(best, Vector2(x - t.x, z - t.y).length())
	return best


# The road through the wood: it leaves the gate straight and then swings a little, so the
# gate stays in sight all the way down it without the road being a ruled line.
static func road_x(z: float) -> float:
	return 1.4 * sin(maxf(z - 12.0, 0.0) * 0.11)


static func road_mask(x: float, z: float) -> float:
	var wob := (vnoise(x * 0.9 + 14.0, z * 0.9 - 6.0) - 0.5) * 0.7
	return 1.0 - smoothstep(1.3, 2.4, absf(x - road_x(z)) + wob)


# 0 on the old ground, 1 on the approach.
static func approach_blend(z: float) -> float:
	return smoothstep(APPROACH_Z, APPROACH_Z + 3.0, z)


func ground_h(x: float, z: float) -> float:
	var c := court_mask(x, z)
	var roll := (vnoise(x * 0.17 + 7.0, z * 0.17 + 3.0) - 0.5) * 0.4 + (vnoise(x * 0.55 - 2.0, z * 0.55 + 9.0) - 0.5) * 0.12
	# Inside, a floor that has settled; outside, rougher ground.
	var h := roll * lerpf(1.7, 0.55, c)
	# Soil lies banked against the walls, except where people still walk through them.
	var breach := 1.0 - smoothstep(1.8, 3.4, absf(x - 0.5))
	var gate := 1.0 - smoothstep(1.3, 2.6, absf(x))
	var door := 1.0 - smoothstep(0.9, 1.9, absf(z - 1.0))
	var bank := maxf(maxf(_bank(z + 8.0) * (1.0 - breach), _bank(6.0 - z) * (1.0 - gate)), maxf(_bank(x + 7.0), _bank(7.0 - x) * (1.0 - door)))
	h += c * bank * (0.08 + 0.24 * vnoise(x * 0.5 + 20.0, z * 0.5))
	h -= 0.07 * path_mask(x, z) * c
	# Level where things were built.
	var built := maxf(1.0 - smoothstep(1.3, 2.4, Vector2(x - WELL.x, z - WELL.z).length()), pool_mask(x, z))
	h = lerpf(h, 0.0, built * c)
	var in_gate := (1.0 - smoothstep(1.4, 2.2, absf(x))) * smoothstep(5.6, 6.6, z)
	var ap := approach_blend(z)
	if ap > 0.0:
		# South of the gate the level strip follows the road.
		in_gate = lerpf(in_gate, road_mask(x, z), ap)
	h = lerpf(h, roll * 0.15, in_gate)
	# Roots heave the ground round every trunk.
	h += 0.2 * exp(-pow(_root_near(x, z) / 1.1, 2.0))
	if ap > 0.0:
		# The road is worn a hand deep between low banks, and climbs away from the gate.
		var off := absf(x - road_x(z))
		var verge := smoothstep(1.5, 2.6, off) * (1.0 - smoothstep(2.6, 4.4, off))
		h += ap * (0.12 * verge - 0.14 * road_mask(x, z)) + 1.5 * smoothstep(19.0, 46.0, z)
	var fall := smoothstep(20.0, 46.0, -z)
	return h * (1.0 - fall) + valley_h(x, z)


# How much of the ground at a spot is grass (x) and bare earth (y); the rest is paving.
func ground_w(x: float, z: float) -> Vector2:
	var c := court_mask(x, z)
	var n := vnoise(x * 0.4 + 3.1, z * 0.4 - 1.7)
	var n2 := vnoise(x * 1.5 - 8.0, z * 1.5 + 4.0)
	var wall_d := minf(minf(x + 7.0, 7.0 - x), minf(z + 8.0, 6.0 - z))
	var way := path_mask(x, z)
	var paved := maxf(way, 1.0 - smoothstep(1.5, 2.9, Vector2(x - WELL.x, z - WELL.z).length() + (n2 - 0.5)))
	paved = maxf(paved, pool_mask(x, z))
	paved = maxf(paved, smoothstep(0.36, 0.6, n) * smoothstep(0.5, 2.6, wall_d + (n2 - 0.5) * 1.2))
	paved *= c
	paved = maxf(paved, (1.0 - smoothstep(1.5, 2.3, absf(x))) * smoothstep(5.4, 6.4, z))
	var outside := 1.0 - c
	paved = maxf(paved, outside * way * smoothstep(-16.0, -9.0, z) * smoothstep(0.42, 0.66, n2 * 0.6 + n * 0.5) * 0.8)
	var earth := 1.0 - smoothstep(0.8, 2.2, Vector2(x - FIRE.x, z - FIRE.z).length() + (n2 - 0.5) * 0.9)
	earth = maxf(earth, 1.0 - smoothstep(0.7, 2.0, _root_near(x, z) + (n2 - 0.5) * 0.9))
	earth = maxf(earth, outside * way * 0.85)
	earth = maxf(earth, outside * smoothstep(0.56, 0.8, vnoise(x * 0.23 + 31.0, z * 0.23 + 17.0)) * 0.8)
	earth = maxf(earth, smoothstep(22.0, 30.0, -z) * 0.55)
	var ap := approach_blend(z)
	if ap <= 0.0:
		return Vector2(1.0 - paved, earth)
	# The approach: a dirt road with the old cobbles showing through, more of them toward the
	# gate; either side a wood floor of moss and grass with bare earth under the trees.
	var road := road_mask(x, z)
	var stones := smoothstep(0.56, 0.78, vnoise(x * 0.8 + 3.0, z * 0.8 + 11.0) * 0.7 + n2 * 0.3 + 0.24 * (1.0 - smoothstep(14.0, 25.0, z)) - 0.22 * smoothstep(24.0, 34.0, z))
	var litter := smoothstep(0.38, 0.7, vnoise(x * 0.3 + 31.0, z * 0.3 + 17.0)) * 0.8
	litter = maxf(litter, 1.0 - smoothstep(0.8, 2.4, _root_near(x, z) + (n2 - 0.5) * 0.9))
	var w_new := Vector2(1.0, litter).lerp(Vector2(0.0, 1.0 - stones * 0.92), road)
	return Vector2(1.0 - paved, earth).lerp(w_new, ap)


# One sheet of ground on a square grid. Cells under `hole` are left to a finer sheet; the
# coarse sheet tucks one cell in under it, sunk, so no gap shows where the two meet.
# Slow patches of lighter and darker ground break the tile's repeat.
static func _ground_tint(x: float, z: float) -> Color:
	var v := 0.9 + 0.2 * vnoise(x * 0.21 + 50.0, z * 0.21 + 9.0) + 0.08 * (vnoise(x * 0.9, z * 0.9 + 70.0) - 0.5)
	return Color(v, v, v * 0.98)


func _sheet(x0: float, x1: float, z0: float, z1: float, cell: float, holes: Array, solid: bool) -> Array:
	var nx := int(round((x1 - x0) / cell))
	var nz := int(round((z1 - z0) / cell))
	var pts: Array[Vector3] = []
	var wts: Array[Vector2] = []
	var tints: Array[Color] = []
	for k in nz + 1:
		for i in nx + 1:
			var x := x0 + i * cell
			var z := z0 + k * cell
			var y := ground_h(x, z)
			for hole: Rect2 in holes:
				if x > hole.position.x + 0.01 and x < hole.end.x - 0.01 and z > hole.position.y + 0.01 and z < hole.end.y - 0.01:
					y -= 0.8
					break
			pts.append(Vector3(x, y, z))
			wts.append(ground_w(x, z))
			tints.append(_ground_tint(x, z))
	var grassy: Array = []
	for k in nz:
		for i in nx:
			var cx := x0 + (i + 0.5) * cell
			var cz := z0 + (k + 0.5) * cell
			var left_out := false
			for hole: Rect2 in holes:
				if hole.grow(-cell).has_point(Vector2(cx, cz)):
					left_out = true
			if left_out:
				continue
			if cell < 1.0 and WELL_CUT.has_point(Vector2(cx, cz)):
				continue
			var a := k * (nx + 1) + i
			var b := a + 1
			var d := a + nx + 1
			var e := d + 1
			s.quad("ground", pts[a], pts[b], pts[e], pts[d], UP, {
				"occ": solid, "warp": 0.0,
				"ws": [wts[a], wts[b], wts[e], wts[d]], "tints": [tints[a], tints[b], tints[e], tints[d]]})
			var w: Vector2 = (wts[a] + wts[b] + wts[e] + wts[d]) * 0.25
			if w.x > 0.5 and w.y < 0.45:
				grassy.append([Vector2(cx, cz), w.x * (1.0 - w.y)])
	return grassy


var _grassy: Array = []
var _grassy_approach: Array = []

func _ground() -> void:
	_grassy = _sheet(-18.0, 18.0, -26.0, 14.0, 0.5, [], true)
	_grassy_approach = _sheet(APPROACH.position.x, APPROACH.end.x, APPROACH.position.y, APPROACH.end.y, 0.5, [], true)
	# The coarse sheet is left out under both fine ones. The second block reaches back under
	# the first, so the coarse cells along the line where the two fine sheets meet are sunk.
	_sheet(-130.0, 130.0, -50.0, 62.0, 4.0, [Rect2(-18.0, -26.0, 36.0, 40.0), Rect2(APPROACH.position.x, 10.0, APPROACH.size.x, APPROACH.end.y - 10.0)], false)


# --- masonry --------------------------------------------------------------------------

# A wall top that was level once: stones gone here and there, never a clean line.
static func _ragged(sv: float, salt: float, amp: float) -> float:
	var h := (vnoise(sv * 0.9, salt) - 0.5) * amp + (vnoise(sv * 2.9 + 3.0, salt + 5.0) - 0.5) * amp * 0.3
	# Here and there a whole bite is gone.
	var bite := smoothstep(0.64, 0.8, vnoise(sv * 0.45 + 11.0, salt + 17.0))
	return h - bite * amp * 1.5


# Stone comes away a course at a time: pull a height most of the way onto the nearest course.
static func _courses(h: float) -> float:
	return lerpf(h, snappedf(h, 0.42), 0.8)


static func _moss(sv: float, y: float, salt: float) -> float:
	return clampf(1.05 - y / 2.3 + (vnoise(sv * 0.7 + salt, y * 0.7) - 0.5) * 1.3, 0.0, 1.0)


static func wall_half(y: float) -> float:
	return WALL_T * 0.5 + 0.16 * pow(clampf(1.0 - y / 3.6, 0.0, 1.0), 1.5)


func top_south(sv: float) -> float:
	var h := _courses(WALL_H + _ragged(sv, 1.5, 0.7))
	# The gate arch keeps its head.
	return maxf(h, 4.1) if absf(sv - 7.5) < 2.4 else h


func top_west(sv: float) -> float:
	return _courses(WALL_H + 0.1 + _ragged(sv, 4.5, 0.7))


func top_east(sv: float) -> float:
	var z := sv - 8.5
	var dip := smoothstep(-6.4, -5.0, z) * (1.0 - smoothstep(-3.4, -1.9, z))
	var h := _courses(WALL_H - 0.2 + _ragged(sv, 8.5, 0.6) - dip * (1.2 + vnoise(sv * 1.1, 7.0) * 0.8))
	# The door arch keeps its head.
	return maxf(h, 3.4) if absf(sv - 9.5) < 1.6 else h


func top_north(sv: float) -> float:
	var x := sv - 7.5
	var jag := _ragged(sv, 9.3, 0.9)
	if x < -4.6:
		return _courses(WALL_H + jag * 0.8)
	if x < -1.2:
		# The wall comes down toward the breach in broken steps.
		var t := clampf((x + 4.6) / 3.4 + (vnoise(sv * 1.7, 2.0) - 0.5) * 0.45, 0.0, 1.0)
		return maxf(0.0, _courses(lerpf(4.4, 0.3, pow(t, 0.8)) + jag * (1.0 - t * 0.6)))
	if x < 2.3:
		return 0.0
	if x < 4.8:
		var t := clampf((x - 2.3) / 2.5 + (vnoise(sv * 1.7, 6.0) - 0.5) * 0.45, 0.0, 1.0)
		return maxf(0.0, _courses(lerpf(0.3, 3.3, pow(t, 0.7)) + jag * (0.4 + t * 0.6)))
	if x < 6.4:
		return _courses(3.6 + jag)
	return _courses(4.3 + jag * 0.6)


# The gate front rises to a blunt point over its arch; its west shoulder has lost a course.
func top_front(sv: float) -> float:
	var x := sv - 3.2
	var gone := (1.0 - smoothstep(0.5, 1.3, sv)) * 0.55
	return _courses(5.5 - 0.27 * absf(x) - gone + _ragged(sv, 15.0, 0.3))


func _walls() -> void:
	var south := {"moss_fn": func(sv: float, y: float) -> float: return _moss(sv, y, 11.0)}
	south["arches"] = [{"c": 7.5, "r": 1.3, "spring": 2.0}]
	s.wall(Vector3(-7.5, 0, 6.3), Vector3(7.5, 0, 6.3), WALL_T, top_south, south)
	s.wall(Vector3(-7.5, 0, -8.3), Vector3(7.5, 0, -8.3), WALL_T, top_north, {"moss_fn": func(sv: float, y: float) -> float: return _moss(sv, y, 23.0)})
	s.wall(Vector3(-7.3, 0, -8.5), Vector3(-7.3, 0, 6.5), WALL_T, top_west, {"moss_fn": func(sv: float, y: float) -> float: return _moss(sv, y, 37.0)})
	var east := {"moss_fn": func(sv: float, y: float) -> float: return _moss(sv, y, 41.0)}
	east["arches"] = [{"c": 9.5, "r": 0.8, "spring": 1.8, "segs": 8}]
	east["ring"] = 0.32
	s.wall(Vector3(7.3, 0, -8.5), Vector3(7.3, 0, 6.5), WALL_T, top_east, east)
	# The door in the east arch: planks set back in the opening.
	var x := 7.42
	for i in 8:
		var z0 := 0.2 + 1.6 * i / 8.0
		var z1 := 0.2 + 1.6 * (i + 1) / 8.0
		var y0 := 1.8 + sqrt(maxf(0.0, 0.64 - (z0 - 1.0) * (z0 - 1.0)))
		var y1 := 1.8 + sqrt(maxf(0.0, 0.64 - (z1 - 1.0) * (z1 - 1.0)))
		var shade := rng.randf_range(0.8, 1.0)
		s.quad("timber", Vector3(x, -0.3, z0), Vector3(x, -0.3, z1), Vector3(x, y1, z1), Vector3(x, y0, z0), Vector3.LEFT,
				{"uv": [Vector2(0.0, z0), Vector2(0.0, z1), Vector2(y1, z1), Vector2(y0, z0)], "tint": Color(shade, shade, shade)})
	s.block("dressed", Transform3D(Basis.from_euler(Vector3(0.0, 0.03, 0.02)), Vector3(6.72, 0.05, 1.0)), Vector3(0.2, 0.1, 0.95))


func _passage() -> void:
	var plain := func(sv: float) -> float: return 4.0 + _ragged(sv, 15.0, 0.2)
	var grown := {"cap_w": 0.0, "moss_fn": func(sv: float, y: float) -> float: return _moss(sv, y, 53.0) * 0.8}
	s.wall(Vector3(-1.8, 0, 6.6), Vector3(-1.8, 0, 11.1), WALL_T, plain, grown)
	s.wall(Vector3(1.8, 0, 6.6), Vector3(1.8, 0, 11.1), WALL_T, plain, grown)
	# Fourth pass: the passage's south end is no blank wall now but the gate's front, a wall
	# of paler stone wider and higher than the passage behind it, with its own round arch.
	var front := {"cap_w": 0.5, "tone": Color(1.34, 1.27, 1.12), "moss_fn": func(sv: float, y: float) -> float: return _moss(sv, y, 53.0) * 0.55}
	front["arches"] = [{"c": 3.2, "r": 1.3, "spring": 2.0}]
	s.wall(Vector3(-3.2, 0, GATE_Z), Vector3(3.2, 0, GATE_Z), WALL_T, top_front, front)
	s.box("timber", Vector3(-1.6, 3.5, 6.6), Vector3(1.6, 3.7, 11.1))
	for z: float in [7.5, 9.0, 10.4]:
		s.tube_path("timber", [Vector3(-1.6, 3.38, z), Vector3(0.0, 3.34, z + 0.03), Vector3(1.6, 3.38, z)], [0.13, 0.14, 0.13], 6, {"rough": 0.1})


func _stair() -> void:
	var x0 := -7.05
	var x1 := -5.8
	var moss := func(z: float, y: float) -> Vector2: return Vector2(_moss(z + 9.0, y, 61.0), 0.0)
	for k in 14:
		var y0 := 0.2 * k
		var y1 := 0.2 * (k + 1) + rng.randf_range(-0.025, 0.025)
		var za := 2.0 - 0.3 * k
		var zb := za - 0.3
		var worn := Vector2(rng.randf_range(0.0, 0.35), rng.randf_range(0.0, 0.2))
		s.quad("dressed", Vector3(x0, y0, za), Vector3(x1, y0, za), Vector3(x1, y1, za), Vector3(x0, y1, za), Vector3.BACK)
		s.quad("ground", Vector3(x0, y1, za), Vector3(x1, y1, za), Vector3(x1, y1, zb), Vector3(x0, y1, zb), UP, {"w": worn})
		var ys := Soup.splits(-0.6, y1)
		for j in ys.size() - 1:
			s.quad("wall", Vector3(x1, ys[j], za), Vector3(x1, ys[j], zb), Vector3(x1, ys[j + 1], zb), Vector3(x1, ys[j + 1], za), Vector3.RIGHT,
					{"ws": [moss.call(za, ys[j]), moss.call(zb, ys[j]), moss.call(zb, ys[j + 1]), moss.call(za, ys[j + 1])]})
	_mass(Vector3(-7.05, -0.6, -4.6), Vector3(-5.0, 2.8, -2.2), Vector2(0.15, 0.1), 61.0)
	_mass(Vector3(-7.05, -0.6, -5.4), Vector3(-5.3, 1.75, -4.6), Vector2(0.9, 0.0), 67.0)
	_mass(Vector3(-7.05, -0.6, -6.1), Vector3(-5.7, 0.75, -5.4), Vector2(0.9, 0.0), 71.0)


# A solid lump of masonry with a walked-on or grown-over top: the stair's landing and steps down.
func _mass(lo: Vector3, hi: Vector3, top_w: Vector2, salt: float) -> void:
	var xs := Soup.splits(lo.x, hi.x)
	var ys := Soup.splits(lo.y, hi.y)
	var zs := Soup.splits(lo.z, hi.z)
	for i in xs.size() - 1:
		for k in zs.size() - 1:
			s.quad("ground", Vector3(xs[i], hi.y, zs[k]), Vector3(xs[i + 1], hi.y, zs[k]), Vector3(xs[i + 1], hi.y, zs[k + 1]), Vector3(xs[i], hi.y, zs[k + 1]), UP, {"w": top_w})
	for j in ys.size() - 1:
		var m0 := Vector2(_moss(salt, ys[j], salt), 0.0)
		var m1 := Vector2(_moss(salt, ys[j + 1], salt), 0.0)
		for i in xs.size() - 1:
			for z: float in [lo.z, hi.z]:
				s.quad("wall", Vector3(xs[i], ys[j], z), Vector3(xs[i + 1], ys[j], z), Vector3(xs[i + 1], ys[j + 1], z), Vector3(xs[i], ys[j + 1], z),
						Vector3.BACK if z == hi.z else Vector3.FORWARD, {"ws": [m0, m0, m1, m1]})
		for k in zs.size() - 1:
			s.quad("wall", Vector3(hi.x, ys[j], zs[k]), Vector3(hi.x, ys[j], zs[k + 1]), Vector3(hi.x, ys[j + 1], zs[k + 1]), Vector3(hi.x, ys[j + 1], zs[k]), Vector3.RIGHT, {"ws": [m0, m0, m1, m1]})


func _well() -> void:
	var c := WELL
	var ro := 0.98
	var ri := 0.62
	var h := 0.82
	var sides := 12
	var water_y := -4.6
	# The ground stops under the wall: a ring of paving from the cut block of cells in to the
	# wall's foot, so nothing lies across the shaft.
	var edge: Array[Vector2] = []
	var x0 := WELL_CUT.position.x
	var z0 := WELL_CUT.position.y
	var x1 := WELL_CUT.end.x
	var z1 := WELL_CUT.end.y
	# The block is wider than the wall all round, or the ring would fold back on itself.
	var across := int(round(WELL_CUT.size.x / 0.5))
	var along := int(round(WELL_CUT.size.y / 0.5))
	for i in across:
		edge.append(Vector2(x0 + 0.5 * i, z0))
	for i in along:
		edge.append(Vector2(x1, z0 + 0.5 * i))
	for i in across:
		edge.append(Vector2(x1 - 0.5 * i, z1))
	for i in along:
		edge.append(Vector2(x0, z1 - 0.5 * i))
	for i in edge.size():
		var pa := edge[i]
		var pb := edge[(i + 1) % edge.size()]
		# Two bands. The outer one ends a finger's width short of the wall and takes its light
		# from open ground; the inner one runs on under the masonry, so the joint is closed and
		# the dark it picks up in there reads as the wall's shadow on the paving.
		var centre := Vector2(c.x, c.z)
		var da := (pa - centre).normalized()
		var db := (pb - centre).normalized()
		var rows := [[pa, pb], [centre + da * (ro + 0.03), centre + db * (ro + 0.03)], [centre + da * (ro - 0.1), centre + db * (ro - 0.1)]]
		for band in 2:
			var corners: Array[Vector3] = []
			var ws: Array = []
			var tints: Array = []
			for pick: Array in [[band, 0], [band, 1], [band + 1, 1], [band + 1, 0]]:
				var q: Vector2 = rows[pick[0]][pick[1]]
				var at := Vector3(q.x, ground_h(q.x, q.y), q.y)
				# The wall is pushed out of true with everything built; the cut block is not.
				corners.append(s.warp(at, 1.0) if pick[0] > 0 else at)
				ws.append(ground_w(q.x, q.y))
				tints.append(_ground_tint(q.x, q.y))
			s.quad("ground", corners[0], corners[1], corners[2], corners[3], UP, {"warp": 0.0, "ws": ws, "tints": tints})
	# The shaft's rings, from the lip down to the water: damper and greener as it goes, and
	# darker than the bake alone would leave it.
	var levels := [h, 0.0, -1.2, -2.7, water_y - 0.1]
	var dim := [1.0, 0.86, 0.66, 0.46, 0.3]
	var damp := [0.0, 0.25, 0.5, 0.7, 0.85]
	for i in sides:
		var a0 := TAU * i / sides
		var a1 := TAU * (i + 1) / sides
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		# Each stone of the rim stands at its own height.
		var h0 := h + (_hash(i, 5) - 0.5) * 0.1
		var h1 := h + (_hash((i + 1) % sides, 5) - 0.5) * 0.1
		var foot := Vector2(_moss(a0 * 2.0, 0.0, 77.0), 0.0)
		var lip := Vector2(_moss(a0 * 2.0, 1.4, 77.0) * 0.6, 0.0)
		for band: Array in [[-0.4, 0.4, foot, lip], [0.4, 1.0, lip, lip]]:
			var ya: float = band[0] if band[0] < 0.0 else h0 * band[0] / 0.82
			var yb: float = h0 * band[1] / 0.82 if band[1] < 1.0 else h0
			var ya1: float = band[0] if band[0] < 0.0 else h1 * band[0] / 0.82
			var yb1: float = h1 * band[1] / 0.82 if band[1] < 1.0 else h1
			s.quad("wall", c + d0 * ro + UP * ya, c + d1 * ro + UP * ya1, c + d1 * ro + UP * yb1, c + d0 * ro + UP * yb, d0 + d1, {"ws": [band[2], band[2], band[3], band[3]]})
		s.quad("dressed", c + d0 * ri + UP * h0, c + d1 * ri + UP * h1, c + d1 * ro + UP * h1, c + d0 * ro + UP * h0, UP)
		# Dark earth just under the joint between paving and wall, so the joint reads as a
		# shadow line and never as a crack with daylight in it.
		var earth := Color(0.05, 0.055, 0.05, Soup.UNBAKED)
		var under_y := ground_h(c.x, c.z) - 0.05
		s.quad("ground", c + d0 * (ro - 0.25) + UP * under_y, c + d1 * (ro - 0.25) + UP * under_y, c + d1 * (ro + 0.4) + UP * under_y, c + d0 * (ro + 0.4) + UP * under_y, UP,
				{"occ": false, "tint": earth})
		for k in levels.size() - 1:
			var top0: float = h0 if k == 0 else levels[k]
			var top1: float = h1 if k == 0 else levels[k]
			var low: float = levels[k + 1]
			# The shaft is not quite round and not quite plumb.
			var ra: float = ri + (0.0 if k == 0 else (_hash(i, 20 + k) - 0.5) * 0.07)
			var rb: float = ri + (0.0 if k == 0 else (_hash((i + 1) % sides, 20 + k) - 0.5) * 0.07)
			var rc: float = ri + (_hash((i + 1) % sides, 21 + k) - 0.5) * 0.07
			var rd: float = ri + (_hash(i, 21 + k) - 0.5) * 0.07
			var ta := Color(dim[k], dim[k], dim[k])
			var tb := Color(dim[k + 1], dim[k + 1], dim[k + 1])
			s.quad("wall", c + d0 * ra + UP * top0, c + d1 * rb + UP * top1, c + d1 * rc + UP * low, c + d0 * rd + UP * low, -(d0 + d1),
					{"tints": [ta, ta, tb, tb], "ws": [Vector2(damp[k], 0.0), Vector2(damp[k], 0.0), Vector2(damp[k + 1], 0.0), Vector2(damp[k + 1], 0.0)]})
		# Black water at the bottom, with a little of the sky in its middle.
		var deep := Color(0.02, 0.03, 0.03, Soup.UNBAKED)
		var glint := Color(0.3, 0.38, 0.38, Soup.UNBAKED)
		var rim_dark := Color(0.06, 0.08, 0.08, Soup.UNBAKED)
		s.tri("wall", c + UP * (water_y - 0.1), c + d0 * (ri + 0.1) + UP * (water_y - 0.1), c + d1 * (ri + 0.1) + UP * (water_y - 0.1), UP, {"tint": deep})
		s.tri("water", c + UP * water_y, c + d0 * (ri + 0.05) + UP * water_y, c + d1 * (ri + 0.05) + UP * water_y, UP,
				{"occ": false, "n": UP, "tints": [glint, rim_dark, rim_dark], "alpha": 0.9})
	# Two posts carry a ridge pole; the windlass beam hangs between them, and the rope goes
	# down into the dark. Later repairs in timber, none of it quite true.
	var ridge := 2.86
	var tops: Array[Vector3] = []
	for sx: float in [-1.0, 1.0]:
		var foot := c + Vector3(sx * 0.8, h - 0.1, 0.02 * sx)
		var top := c + Vector3(sx * 0.86 + 0.05, ridge - 0.1, -0.04 * sx)
		s.tube_path("timber", [foot, foot.lerp(top, 0.5) + Vector3(0.02, 0, 0.03 * sx), top], [0.085, 0.08, 0.075], 6, {"rough": 0.1, "cap": true, "warp": 1.0})
		tops.append(top)
	var beam_y := -0.72
	s.tube_path("timber", [tops[0] + Vector3(-0.22, beam_y, 0), (tops[0] + tops[1]) * 0.5 + Vector3(0, beam_y - 0.03, 0), tops[1] + Vector3(0.22, beam_y + 0.02, 0)], [0.06, 0.065, 0.06], 6, {"rough": 0.1, "cap": true, "warp": 1.0})
	s.tube_path("cloth", [(tops[0] + tops[1]) * 0.5 + Vector3(0.1, beam_y - 0.03, 0), c + Vector3(0.12, 0.7, 0.03), c + Vector3(0.1, -1.6, 0.0), c + Vector3(0.11, water_y + 0.3, 0.02)], [0.016, 0.016, 0.016, 0.016], 4, {"occ": false, "rough": 0.0, "warp": 1.0})
	# The roof: two slopes of boards with real thickness, on the ridge pole and two rafters a side.
	var thick := 0.07
	var cuts := 4
	var roof_x := func(i: int) -> float: return -1.2 + 2.4 * i / cuts
	var sag := func(i: int) -> float: return 0.07 * sin(PI * i / cuts)
	var pole: Array = []
	for i in cuts + 1:
		pole.append(c + Vector3(roof_x.call(i) * 1.04, ridge - 0.07 - sag.call(i), 0.0))
	s.tube_path("timber", pole, [0.06, 0.06, 0.06, 0.06, 0.06], 6, {"rough": 0.08, "cap": true, "warp": 1.0})
	for sz: float in [-1.0, 1.0]:
		var out_n := Vector3(0, 0.81, 0.587 * sz)
		var under := -out_n * thick
		for i in cuts:
			var xa: float = roof_x.call(i)
			var xb: float = roof_x.call(i + 1)
			var sag_a: float = sag.call(i)
			var sag_b: float = sag.call(i + 1)
			var r0 := c + Vector3(xa, ridge - sag_a, 0.0)
			var r1 := c + Vector3(xb, ridge - sag_b, 0.0)
			var e0 := c + Vector3(xa, 2.26 - sag_a * 0.5 + (_hash(i, 9) - 0.5) * 0.06, 0.84 * sz)
			var e1 := c + Vector3(xb, 2.26 - sag_b * 0.5 + (_hash(i + 1, 9) - 0.5) * 0.06, 0.84 * sz)
			s.quad("timber", e0, e1, r1, r0, out_n)
			s.quad("timber", e0 + under, e1 + under, r1 + under, r0 + under, -out_n, {"occ": false})
			s.quad("timber", e0 + under, e1 + under, e1, e0, Vector3(0, -0.4, sz), {"occ": false})
			if i == 0:
				s.quad("timber", e0 + under, e0, r0, r0 + under, Vector3.LEFT, {"occ": false})
			if i == cuts - 1:
				s.quad("timber", e1 + under, e1, r1, r1 + under, Vector3.RIGHT, {"occ": false})
		# A rafter under each end of the slope, from the ridge pole out past the eave.
		for end: int in [0, cuts]:
			var x: float = roof_x.call(end) * 0.9
			var up := c + Vector3(x, ridge - 0.1 - sag.call(end), 0.03 * sz)
			var down := c + Vector3(x, 2.17, 0.9 * sz)
			s.tube_path("timber", [up, up.lerp(down, 0.5) - UP * 0.01, down], [0.045, 0.045, 0.04], 5, {"occ": false, "rough": 0.08, "cap": true, "warp": 1.0})


func _pool() -> void:
	var lo := Vector3(POOL.x - POOL_HALF.x, 0, POOL.z - POOL_HALF.y)
	var hi := Vector3(POOL.x + POOL_HALF.x, 0, POOL.z + POOL_HALF.y)
	# The kerb, stone by stone: each a little out of line, one slid right off.
	var run := func(a: Vector3, b: Vector3, turn: float) -> void:
		var length := a.distance_to(b)
		var dir := (b - a) / length
		var at := 0.0
		while at < length - 0.05:
			var size := minf(rng.randf_range(0.55, 0.95), length - at)
			var mid := a + dir * (at + size * 0.5)
			var lift := rng.randf_range(-0.03, 0.03)
			var xf := Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.04, 0.04), turn + rng.randf_range(-0.05, 0.05), rng.randf_range(-0.04, 0.04))), mid + UP * (0.02 + lift))
			s.block("dressed", xf, Vector3(size * 0.5 - 0.015, 0.3, 0.2), {"knock": 0.1})
			at += size
	run.call(Vector3(lo.x, 0, hi.z), Vector3(hi.x, 0, hi.z), 0.0)
	run.call(Vector3(lo.x, 0, lo.z), Vector3(hi.x, 0, lo.z), 0.0)
	run.call(Vector3(lo.x, 0, lo.z + 0.2), Vector3(lo.x, 0, hi.z - 0.2), PI * 0.5)
	run.call(Vector3(hi.x, 0, lo.z + 0.2), Vector3(hi.x, 0, hi.z - 0.2), PI * 0.5)
	s.block("dressed", Transform3D(Basis.from_euler(Vector3(0.14, 0.5, 0.34)), Vector3(2.45, 0.1, -3.4)), Vector3(0.36, 0.15, 0.2))
	# The basin floor, seen through the water, and the water itself: clearer at the rim.
	var xs := Soup.splits(lo.x, hi.x)
	var zs := Soup.splits(lo.z, hi.z)
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			var cs: Array[Vector3] = [Vector3(xs[i], 0, zs[j]), Vector3(xs[i + 1], 0, zs[j]), Vector3(xs[i + 1], 0, zs[j + 1]), Vector3(xs[i], 0, zs[j + 1])]
			var depths: Array = []
			for p in cs:
				var edge := minf(minf(p.x - lo.x, hi.x - p.x), minf(p.z - lo.z, hi.z - p.z))
				depths.append(clampf(edge / 0.9, 0.0, 1.0))
			s.quad("ground", cs[0] - UP * (0.14 + 0.2 * depths[0]), cs[1] - UP * (0.14 + 0.2 * depths[1]), cs[2] - UP * (0.14 + 0.2 * depths[2]), cs[3] - UP * (0.14 + 0.2 * depths[3]), UP,
					{"occ": false, "warp": 0.0, "w": Vector2(0.55, 0.35), "tint": Color(0.75, 0.82, 0.78)})
			s.quad("water", cs[0] + UP * 0.17, cs[1] + UP * 0.17, cs[2] + UP * 0.17, cs[3] + UP * 0.17, UP,
					{"occ": false, "warp": 0.0, "n": UP, "alphas": [0.5 + 0.38 * depths[0], 0.5 + 0.38 * depths[1], 0.5 + 0.38 * depths[2], 0.5 + 0.38 * depths[3]]})
	s.quad("lily", Vector3(3.3, 0.185, -6.15), Vector3(5.3, 0.185, -6.15), Vector3(5.3, 0.185, -4.15), Vector3(3.3, 0.185, -4.15), UP,
			{"occ": false, "warp": 0.0, "n": UP, "uv": [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]})
	s.quad("lily", Vector3(4.5, 0.187, -4.6), Vector3(5.8, 0.187, -4.6), Vector3(5.8, 0.187, -3.3), Vector3(4.5, 0.187, -3.3), UP,
			{"occ": false, "warp": 0.0, "n": UP, "uv": [Vector2(1, 1), Vector2(0, 1), Vector2(0, 0), Vector2(1, 0)]})


func _camp() -> void:
	var f := FIRE + UP * ground_h(FIRE.x, FIRE.z)
	for i in 8:
		var a := TAU * i / 8.0 + rng.randf_range(-0.15, 0.15)
		var r := Vector3(rng.randf_range(0.11, 0.17), rng.randf_range(0.08, 0.12), rng.randf_range(0.1, 0.15))
		s.lump("wall", f + Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.4, 0.48) + UP * 0.05, r, {"segs": 6, "rings": 4, "xf": Basis.from_euler(Vector3(0, a, 0)), "occ": false, "tint": Color(0.8, 0.78, 0.76)})
	# Burnt ends of wood in the ring.
	for a: float in [0.3, 1.5, 2.6]:
		var d := Vector3(cos(a), 0, sin(a))
		s.tube_path("bark", [f - d * 0.3 + UP * 0.05, f + d * 0.05 + UP * 0.13, f + d * 0.32 + UP * 0.07], [0.05, 0.055, 0.045], 5, {"occ": false, "tint": Color(0.4, 0.36, 0.34), "cap": true})
	var lit := Color(1, 1, 1, Soup.UNBAKED)
	for a: float in [0.4, 1.97, 3.3]:
		var right := Vector3(cos(a), 0, sin(a)) * 0.2
		s.card("flame", f + UP * 0.06 + Vector3(sin(a * 3.0), 0, cos(a * 2.0)) * 0.05, right, UP * 0.62, {"tint": lit})
	var glow := Color(0.85, 0.42, 0.14, Soup.UNBAKED)
	for a: float in [0.0, PI * 0.5]:
		var right := Vector3(cos(a), 0, sin(a)) * 1.1
		s.card("glow", f - UP * 0.75, right, UP * 2.2, {"tint": glow, "uv": [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]})
	s.lights.append({"pos": f + UP * 0.5, "col": Color(0.91, 0.44, 0.16), "radius": 7.0, "power": 1.5})
	# A bedroll, a pack, a crate and a log to sit on: someone is here now.
	var bed := Vector3(-4.75, 0, 5.05)
	var along := Vector3(cos(0.35), 0, -sin(0.35))
	var by := ground_h(bed.x, bed.z)
	s.tube_path("cloth", [bed - along * 0.85 + UP * (by + 0.1), bed - along * 0.3 + UP * (by + 0.12), bed + along * 0.3 + UP * (by + 0.11), bed + along * 0.85 + UP * (by + 0.1)],
			[0.11, 0.13, 0.13, 0.11], 7, {"rough": 0.15, "cap": true, "tint": Color(0.95, 0.8, 0.7)})
	var pack := Vector3(-5.5, 0, 4.55)
	s.lump("cloth", pack + UP * (ground_h(pack.x, pack.z) + 0.2), Vector3(0.26, 0.26, 0.2), {"segs": 7, "rings": 4, "rough": 0.3, "tint": Color(0.7, 0.72, 0.6)})
	var crate := Vector3(-5.55, 0, 3.75)
	s.block("timber", Transform3D(Basis.from_euler(Vector3(0.02, 0.2, -0.03)), crate + UP * (ground_h(crate.x, crate.z) + 0.25)), Vector3(0.3, 0.27, 0.3), {"knock": 0.05})
	var log_c := Vector3(-2.0, 0, 5.2)
	var log_d := Vector3(cos(-0.5), 0, sin(-0.5))
	var ly := ground_h(log_c.x, log_c.z) + 0.2
	s.tube_path("bark", [log_c - log_d * 0.85 + UP * ly, log_c - log_d * 0.3 + UP * (ly + 0.02), log_c + log_d * 0.3 + UP * ly, log_c + log_d * 0.85 + UP * (ly - 0.01)],
			[0.2, 0.22, 0.21, 0.19], 8, {"rough": 0.18, "cap": true})


func _find() -> void:
	# A made shape, straight and right-angled, in ochre inside the deepest moss.
	var p := Vector3(6.1, 0, -7.25)
	var xf := Transform3D(Basis.from_euler(Vector3(0.0, 0.3, 0.06)), p + UP * (ground_h(p.x, p.z) + 0.2))
	s.block("timber", xf, Vector3(0.45, 0.24, 0.28), {"knock": 0.04})
	s.block("timber", xf * Transform3D(Basis.from_euler(Vector3(0.0, 0.0, 0.05)), Vector3(0, 0.29, 0)), Vector3(0.47, 0.05, 0.3), {"knock": 0.04, "tint": Color(1.08, 1.0, 0.86)})


# --- trees ----------------------------------------------------------------------------

func _unit() -> Vector3:
	var z := rng.randf_range(-1.0, 1.0)
	var a := rng.randf() * TAU
	var r := sqrt(1.0 - z * z)
	return Vector3(r * cos(a), z, r * sin(a))


# A tree: a trunk that bends and thickens into its roots, limbs that reach out and up, and
# sprays of leaves gathered where the limbs end, so the crown has lobes and gaps.
func tree(base: Vector3, height: float, lean: Vector3, crown_r: float, r0: float = 0.34, cards: int = 30, fine: bool = true, leaf: String = "spray") -> void:
	base.y = ground_h(base.x, base.z)
	var hue := rng.randf_range(-1.0, 1.0)
	var bend := Vector3(rng.randf_range(-1.0, 1.0), 0, rng.randf_range(-1.0, 1.0)).normalized() * height * 0.05
	var pts: Array = []
	var radii: Array = []
	var n := 6 if fine else 4
	for i in n + 1:
		var t := float(i) / n
		pts.append(base + UP * (height * t - 0.5 * (1.0 - t)) + lean * (t * t) + bend * sin(t * PI * 1.6))
		var r := r0 * lerpf(1.0, 0.42, pow(t, 0.8))
		if i == 0:
			r *= 1.8
		elif i == 1:
			r *= 1.12
		radii.append(r)
	s.tube_path("bark", pts, radii, 8 if fine else 6, {"rough": 0.2})
	if fine:
		for k in 5:
			var a := TAU * k / 5.0 + rng.randf_range(-0.4, 0.4)
			var out := Vector3(cos(a), 0, sin(a))
			var reach := r0 * rng.randf_range(3.0, 5.0)
			var p1 := base + out * reach * 0.4
			var p2 := base + out * reach
			p1.y = ground_h(p1.x, p1.z) + 0.1
			p2.y = ground_h(p2.x, p2.z) - 0.2
			s.tube_path("bark", [base + UP * 0.6 + out * r0 * 0.5, p1, p2], [r0 * 0.5, r0 * 0.3, 0.05], 5, {"occ": false, "rough": 0.2})
	var top: Vector3 = pts[n]
	var clusters: Array[Vector3] = [top + UP * crown_r * 0.25]
	var limbs := 5 if fine else 3
	for k in limbs:
		var a := TAU * k / limbs + rng.randf_range(-0.5, 0.5)
		var t_from := lerpf(0.5, 0.92, float(k) / (limbs - 1))
		var at := t_from * n
		var i0 := mini(int(at), n - 1)
		var from: Vector3 = (pts[i0] as Vector3).lerp(pts[i0 + 1], at - i0)
		var out := Vector3(cos(a), 0, sin(a))
		var reach := crown_r * rng.randf_range(0.6, 0.95)
		var mid := from + out * reach * 0.5 + UP * reach * 0.3 + Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(-0.15, 0.15), rng.randf_range(-0.2, 0.2))
		var end := from + out * reach + UP * reach * rng.randf_range(0.35, 0.7)
		var thick: float = lerpf(radii[i0], radii[i0 + 1], at - i0) * 0.55
		s.tube_path("bark", [from, mid, end], [thick, thick * 0.6, 0.05], 5, {"occ": false, "rough": 0.2})
		clusters.append(mid.lerp(end, 0.5))
		clusters.append(end)
	var centre := top + UP * crown_r * 0.1
	for k in cards:
		var hub := clusters[k % clusters.size()]
		var d := _unit() * pow(rng.randf(), 0.5)
		var c := hub + Vector3(d.x, d.y * 0.6, d.z) * crown_r * 0.42
		var rel := (c - centre) / crown_r
		var depth := clampf(0.72 + 0.28 * rel.y + 0.24 * rel.dot(s.sun), 0.56, 1.1)
		s.sprite(leaf if k % 2 == 0 else leaf + "2" if leaf == "spray" else leaf, c, crown_r * rng.randf_range(0.6, 0.9),
				{"roll": rng.randf() * TAU, "flip": rng.randf() < 0.5, "tint": Color(depth * (1.0 + hue * 0.05), depth, depth * (1.0 - hue * 0.07))})
	for hub in clusters:
		s.occ_spheres.append([hub, crown_r * 0.3])


func _trees() -> void:
	# The court's own tree stands in the south-west corner and leans in over the camp.
	for t: Array in COURT_TREES:
		tree(Vector3(t[0], 0, t[1]), t[2], Vector3(t[6], 0, t[7]), t[3], t[4], t[5])
	# The wood outside. The middle of the terrace stays open: that gap is the threshold.
	for t: Array in WOOD_TREES:
		var lean := Vector3(rng.randf_range(-0.9, 0.9), 0, rng.randf_range(-0.9, 0.9))
		var felled := FELLED.has(Vector2(t[0], t[1]))
		if felled:
			_aside()
		tree(Vector3(t[0], 0, t[1]), t[2], lean, t[3], 0.36, 40)
		if felled:
			_back()
	# Trees on the slope below the terrace: their crowns close the gap between near and far.
	for k in 18:
		var x := rng.randf_range(-36.0, 36.0)
		var z := rng.randf_range(-38.0, -24.0)
		if absf(x - 2.0) < 4.0:
			continue
		tree(Vector3(x, 0, z), rng.randf_range(8.0, 11.0), Vector3(rng.randf_range(-0.8, 0.8), 0, -0.5), rng.randf_range(3.6, 4.6), 0.4, 26, false)
	# The wood goes on behind the walls on every side but the valley's, so no view ends in open ground.
	var placed := 0
	var tries := 0
	while placed < 110 and tries < 3000:
		tries += 1
		var a := rng.randf() * TAU
		var dist := rng.randf_range(15.0, 75.0)
		var x := cos(a) * dist
		var z := sin(a) * dist + 2.0
		if absf(x) < 10.5 and z > -12.0 and z < 13.5:
			continue
		if z < -9.0 and absf(x - 2.0) < 11.0 + (-z - 9.0) * 0.5:
			continue
		if z < -21.0:
			continue
		if _trunk_near(x, z) < 3.5:
			continue
		placed += 1
		var lean := Vector3(rng.randf_range(-0.9, 0.9), 0, rng.randf_range(-0.9, 0.9))
		# Where the approach is now, the old far wood is rolled for and not drawn.
		var cleared := APPROACH_CLEAR.has_point(Vector2(x, z)) and not (x < -13.6 and z < 21.0)
		if cleared:
			_aside()
		tree(Vector3(x, 0, z), rng.randf_range(8.0, 12.5), lean, rng.randf_range(3.6, 4.8), rng.randf_range(0.3, 0.44), 12, false, "mass")
		if rng.randf() < 0.5:
			_bush(Vector3(x + rng.randf_range(-3.0, 3.0), ground_h(x, z) + 0.4, z + rng.randf_range(-3.0, 3.0)), rng.randf_range(1.0, 1.6))
		if cleared:
			_back()


# --- growth ---------------------------------------------------------------------------

func _tuft(mat: String, c: Vector3, size: float, tint: Color = Color.WHITE, blades: int = 2) -> void:
	var yaw := rng.randf() * PI
	for k in blades:
		var a := yaw + k * PI / blades + rng.randf_range(-0.2, 0.2)
		var right := Vector3(cos(a), 0, sin(a)) * size * 0.55
		var lean := Vector3(rng.randf_range(-0.12, 0.12), 0, rng.randf_range(-0.12, 0.12)) * size
		s.card(mat, c - UP * 0.05, right, UP * size + lean, {"tint": tint})


func _bush(c: Vector3, r: float) -> void:
	var hue := rng.randf_range(-1.0, 1.0)
	for k in 6:
		var d := _unit()
		var p := c + Vector3(d.x, absf(d.y) * 0.6, d.z) * r * 0.6
		var depth := clampf(0.62 + 0.4 * absf(d.y) + 0.2 * d.dot(s.sun), 0.5, 1.0)
		s.sprite("spray2" if k % 2 == 0 else "spray", p, r * rng.randf_range(1.3, 1.8),
				{"roll": rng.randf() * TAU, "flip": rng.randf() < 0.5, "tint": Color(depth * (1.0 + hue * 0.04), depth * 0.97, depth * (0.95 - hue * 0.05))})


# Growth on a wall face: overlapping cut-out clumps lying against the stone. `axis` is the
# wall's centre line, `face` the way the face looks; the clumps lean back with the wall.
func _ivy_run(a: Vector3, b: Vector3, face: Vector3, p_keep: float, corner_boost: bool) -> void:
	var length := a.distance_to(b)
	var dir := (b - a) / length
	var at := rng.randf_range(0.0, 0.3)
	var layer := 0
	while at < length - 1.2:
		var near_end := at < 1.4 or at > length - 3.0
		var size := minf(rng.randf_range(1.6, 2.5), length - at)
		if rng.randf() < p_keep or (corner_boost and near_end):
			layer = (layer + 1) % 4
			var mid := a + dir * (at + size * 0.5)
			var foot := ground_h(mid.x, mid.z) - 0.12
			var flip := rng.randf() < 0.5
			var mat := "ivy" if rng.randf() < 0.6 else "ivy2"
			_ivy_quad(mat, a + dir * at, a + dir * (at + size), face, foot, foot + size, 0.1 + 0.012 * layer, flip)
			if corner_boost and near_end:
				_ivy_quad(_free_ivy(), a + dir * at, a + dir * (at + size), face, foot + size * 0.7, foot + size * 1.7, 0.12 + 0.012 * layer, not flip)
		at += size * rng.randf_range(0.5, 0.8)


# A patch that does not stand on the ground takes a clump that is ragged on every side: the
# rooted clumps end in a straight foot, which shows as soon as it hangs in the air (the
# owner's word of 2026-12-12). Taken in turn, not rolled for, so the rest of the place stays
# as it was laid out.
func _free_ivy() -> String:
	_free_ivy_n += 1
	return ["ivyfree", "ivyfree2", "ivyfree3"][_free_ivy_n % 3]


func _ivy_quad(mat: String, p0: Vector3, p1: Vector3, face: Vector3, y0: float, y1: float, off: float, flip: bool) -> void:
	var u0 := 1.0 if flip else 0.0
	var u1 := 0.0 if flip else 1.0
	var ym := (y0 + y1) * 0.5
	var lo := face * (wall_half(y0) + off)
	var mi := face * (wall_half(ym) + off)
	var hi := face * (wall_half(y1) + off)
	var lit := (face * 0.8 + UP * 0.6).normalized()
	s.quad(mat, p0 + lo + UP * y0, p1 + lo + UP * y0, p1 + mi + UP * ym, p0 + mi + UP * ym, face,
			{"occ": false, "n": lit, "uv": [Vector2(u0, 1), Vector2(u1, 1), Vector2(u1, 0.5), Vector2(u0, 0.5)]})
	s.quad(mat, p0 + mi + UP * ym, p1 + mi + UP * ym, p1 + hi + UP * y1, p0 + hi + UP * y1, face,
			{"occ": false, "n": lit, "uv": [Vector2(u0, 0.5), Vector2(u1, 0.5), Vector2(u1, 0), Vector2(u0, 0)]})


func _hang_run(a: Vector3, b: Vector3, face: Vector3, top_fn: Callable, s_off: float, p_keep: float) -> void:
	var length := a.distance_to(b)
	var dir := (b - a) / length
	var at := rng.randf_range(0.0, 1.0)
	var layer := 0
	while at < length - 2.0:
		var size := rng.randf_range(1.5, 2.2)
		var top := minf(top_fn.call(s_off + at + 0.3), top_fn.call(s_off + at + size - 0.3))
		if rng.randf() < p_keep and top > 2.6:
			layer = (layer + 1) % 4
			_ivy_quad("mosshang", a + dir * at, a + dir * (at + size), face, top - size + 0.15, top + 0.15, 0.1 + 0.012 * layer, rng.randf() < 0.5)
		at += size * rng.randf_range(0.6, 1.3)


func _growth() -> void:
	# Ivy on the court's four inner faces, thickest at the corners. Runs are given on each
	# wall's centre line; the clumps find the face from there.
	_ivy_run(Vector3(-7.0, 0, -8.3), Vector3(-1.4, 0, -8.3), Vector3.BACK, 0.7, true)
	_ivy_run(Vector3(3.4, 0, -8.3), Vector3(7.0, 0, -8.3), Vector3.BACK, 0.8, true)
	_ivy_run(Vector3(-7.3, 0, -8.0), Vector3(-7.3, 0, -6.2), Vector3.RIGHT, 0.9, true)
	_ivy_run(Vector3(-7.3, 0, 2.2), Vector3(-7.3, 0, 6.0), Vector3.RIGHT, 0.6, true)
	_ivy_run(Vector3(7.3, 0, -8.0), Vector3(7.3, 0, 0.0), Vector3.LEFT, 0.7, true)
	_ivy_run(Vector3(7.3, 0, 2.0), Vector3(7.3, 0, 6.0), Vector3.LEFT, 0.7, true)
	_ivy_run(Vector3(-7.0, 0, 6.3), Vector3(-1.9, 0, 6.3), Vector3.FORWARD, 0.6, true)
	_ivy_run(Vector3(1.9, 0, 6.3), Vector3(7.0, 0, 6.3), Vector3.FORWARD, 0.6, true)
	# Growth hanging from the wall tops.
	_hang_run(Vector3(-7.0, 0, 6.3), Vector3(7.0, 0, 6.3), Vector3.FORWARD, top_south, 0.5, 0.55)
	_hang_run(Vector3(-7.0, 0, -8.3), Vector3(7.0, 0, -8.3), Vector3.BACK, top_north, 0.5, 0.6)
	_hang_run(Vector3(-7.3, 0, -8.0), Vector3(-7.3, 0, 6.0), Vector3.RIGHT, top_west, 0.5, 0.5)
	_hang_run(Vector3(7.3, 0, -8.0), Vector3(7.3, 0, 6.0), Vector3.LEFT, top_east, 0.5, 0.5)
	# Grass and fern wherever the ground is green, thicker inside the walls.
	for cell: Array in _grassy:
		var c2: Vector2 = cell[0]
		var green: float = cell[1]
		if Vector2(c2.x - FIRE.x, c2.y - FIRE.z).length() < 2.0:
			continue
		if pool_mask(c2.x, c2.y) > 0.6 or c2.y < -24.0:
			continue
		var in_court := court_mask(c2.x, c2.y) > 0.5
		var roll := rng.randf()
		var x := c2.x + rng.randf_range(-0.22, 0.22)
		var z := c2.y + rng.randf_range(-0.22, 0.22)
		var p := Vector3(x, ground_h(x, z), z)
		var v := rng.randf_range(0.82, 1.02)
		var tint := Color(v * rng.randf_range(0.94, 1.06), v, v * rng.randf_range(0.85, 1.0))
		if roll < (0.8 if in_court else 0.36) * green:
			_tuft("grass", p, rng.randf_range(0.35, 0.7), tint, 2 if rng.randf() < 0.7 else 3)
			if rng.randf() < 0.4:
				var x2 := c2.x + rng.randf_range(-0.25, 0.25)
				var z2 := c2.y + rng.randf_range(-0.25, 0.25)
				_tuft("grass", Vector3(x2, ground_h(x2, z2), z2), rng.randf_range(0.3, 0.55), tint)
		elif roll < (0.84 if in_court else 0.39) * green:
			_tuft("fern", p, rng.randf_range(0.5, 0.85), tint, 3)
	# Bushes in the corners and under the broken wall.
	for spot: Array in [[6.0, -6.6, 0.9], [-6.1, 0.3, 0.7], [5.9, 5.0, 1.0], [-4.9, -7.0, 0.8], [3.9, -8.1, 0.9], [-2.6, -8.6, 0.8], [6.3, 2.9, 0.7], [-9.0, -9.5, 1.2], [8.5, -10.5, 1.3], [3.5, -12.5, 1.0], [-2.5, -14.0, 1.1]]:
		_bush(Vector3(spot[0], ground_h(spot[0], spot[1]) + 0.2, spot[1]), spot[2])
	# Grass along the wall tops.
	for i in 27:
		var x := -6.5 + i * 0.5 + rng.randf_range(-0.15, 0.15)
		if rng.randf() < 0.55:
			_tuft("grass", Vector3(x, top_south(x + 7.5) + 0.02, 6.3 + rng.randf_range(-0.15, 0.15)), rng.randf_range(0.5, 0.8))
		var tn := top_north(x + 7.5)
		if tn > 0.5 and rng.randf() < 0.6:
			_tuft("grass", Vector3(x, tn + 0.02, -8.3 + rng.randf_range(-0.15, 0.15)), rng.randf_range(0.5, 0.8))
		var zz := -8.0 + i * 0.52
		if rng.randf() < 0.45:
			_tuft("grass", Vector3(7.3, top_east(zz + 8.5) + 0.02, zz), rng.randf_range(0.5, 0.8))


func _rubble() -> void:
	# What fell out of the north wall lies where it fell: a spill of stone through the breach.
	for i in 26:
		var x := rng.randf_range(-2.8, 4.0)
		var z := rng.randf_range(-10.6, -6.4)
		var near := 1.0 - clampf(absf(z + 8.3) / 2.4, 0.0, 1.0)
		var size := rng.randf_range(0.14, 0.26) + 0.22 * near * rng.randf()
		var r := Vector3(size * rng.randf_range(0.9, 1.5), size * rng.randf_range(0.6, 0.9), size * rng.randf_range(0.8, 1.2))
		var basis := Basis.from_euler(Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, rng.randf_range(-0.3, 0.3)))
		var p := Vector3(x, ground_h(x, z) + r.y * 0.35, z)
		if rng.randf() < 0.3:
			s.block("wall", Transform3D(basis, p), r * 0.85, {"knock": 0.22, "w": Vector2(rng.randf_range(0.0, 0.5), 0.0)})
		else:
			s.lump("rock", p, r, {"segs": 8, "rings": 5, "xf": basis, "rough": 0.42, "w_top": rng.randf_range(0.1, 0.7)})
	# A mound of it against each broken end.
	s.lump("wall", Vector3(-1.9, ground_h(-1.9, -8.3) + 0.1, -8.3), Vector3(1.3, 0.55, 0.9), {"rough": 0.42, "w_top": 0.9, "segs": 11, "rings": 6})
	s.lump("wall", Vector3(3.0, ground_h(3.0, -8.4) + 0.1, -8.4), Vector3(1.1, 0.5, 0.85), {"rough": 0.42, "w_top": 0.9, "segs": 11, "rings": 6})
	# Paving lifted by the big tree's roots.
	for slab: Array in [[-4.6, 3.0, 0.14, 0.5], [-3.9, 1.9, -0.1, 1.9], [-5.0, 1.2, 0.12, 2.6]]:
		var xf := Transform3D(Basis.from_euler(Vector3(slab[2], slab[3], slab[2] * 0.6)), Vector3(slab[0], ground_h(slab[0], slab[1]) + 0.05, slab[1]))
		s.block("dressed", xf, Vector3(0.5, 0.06, 0.36), {"knock": 0.15})
	# Rock where the terrace ends, mossed over on top.
	for i in 13:
		var x := -16.0 + i * 2.7 + rng.randf_range(-0.5, 0.5)
		if absf(x - 1.5) < 2.4:
			continue
		var z := -20.2 + rng.randf_range(-1.0, 0.6)
		var r := Vector3(rng.randf_range(1.3, 2.4), rng.randf_range(0.6, 1.1), rng.randf_range(0.9, 1.6))
		var basis := Basis.from_euler(Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, rng.randf_range(-0.3, 0.3)))
		s.lump("rock", Vector3(x, ground_h(x, z) + r.y * 0.2, z), r, {"xf": basis, "rough": 0.42, "segs": 13, "rings": 8, "w_top": 1.0})
	# A few stones standing in the grass outside and inside.
	for spot: Array in [[-10.5, -6.0, 0.9], [9.6, -7.5, 1.1], [-4.0, -11.5, 0.7], [6.6, -11.0, 0.6], [1.6, 2.6, 0.22], [-1.2, -4.9, 0.2], [5.4, 1.6, 0.3]]:
		var r := Vector3(spot[2] * rng.randf_range(1.0, 1.4), spot[2] * rng.randf_range(0.6, 0.9), spot[2])
		s.lump("rock", Vector3(spot[0], ground_h(spot[0], spot[1]) + r.y * 0.2, spot[1]), r, {"xf": Basis.from_euler(Vector3(0, rng.randf() * TAU, 0)), "rough": 0.42, "segs": 10, "rings": 6, "w_top": 0.8})


# --- the far view ---------------------------------------------------------------------

static func valley_h(x: float, z: float) -> float:
	var t := smoothstep(20.0, 46.0, -z)
	var n := vnoise(x * 0.011 + 40.0, z * 0.011) * 16.0 + vnoise(x * 0.035 + 5.0, z * 0.035 + 9.0) * 6.0
	var far := clampf((-z - 270.0) / 250.0, 0.0, 1.0)
	var side := clampf((absf(x) - 150.0) / 170.0, 0.0, 1.0)
	var hill_a := 30.0 * exp(-((x + 75.0) * (x + 75.0) + (z + 100.0) * (z + 100.0)) / 2400.0)
	var hill_b := 27.0 * exp(-((x - 90.0) * (x - 90.0) + (z + 120.0) * (z + 120.0)) / 3000.0)
	var hill_c := 22.0 * exp(-((x + 10.0) * (x + 10.0) + (z + 215.0) * (z + 215.0)) / 6000.0)
	return t * (-27.0 + n + hill_a + hill_b + hill_c + far * far * 95.0 + side * side * 60.0)


# A far tree: a few leaf sprays heaped together, lit by hand so its sunny side is plain at
# any distance.
func _far_tree(c: Vector3, r: float) -> void:
	var shade := rng.randf_range(0.74, 1.0)
	for k in 4:
		var d := _unit()
		var off := Vector3(d.x * 0.6, 0.45 + absf(d.y) * 0.75, d.z * 0.6) * r
		var lit := s.hand_lit((Vector3(d.x, absf(d.y) + 0.5, d.z)).normalized(), shade)
		s.sprite("mass", c + off, r * rng.randf_range(2.0, 2.7), {"roll": rng.randf() * TAU, "flip": rng.randf() < 0.5, "tint": lit})


func _far() -> void:
	# The valley floor and the far ridge, as one coarse sheet of forest roof.
	var cell := 20.0
	for ix in range(-16, 16):
		for iz in range(2, 26):
			var x0 := ix * cell
			var x1 := x0 + cell
			var z0 := -iz * cell
			var z1 := z0 - cell
			var sink := 4.0 if iz == 2 else 0.0
			var a := Vector3(x0, valley_h(x0, z0) - sink, z0)
			var b := Vector3(x1, valley_h(x1, z0) - sink, z0)
			var c := Vector3(x1, valley_h(x1, z1), z1)
			var d := Vector3(x0, valley_h(x0, z1), z1)
			var tints: Array = []
			for p: Vector3 in [a, b, c, d]:
				var e := 6.0
				var n := Vector3(valley_h(p.x - e, p.z) - valley_h(p.x + e, p.z), 2.0 * e, valley_h(p.x, p.z - e) - valley_h(p.x, p.z + e)).normalized()
				tints.append(s.hand_lit(n, 0.9))
			s.quad("canopy", a, b, c, d, UP, {"occ": false, "warp": 0.0, "n": UP, "tints": tints})
	# Tree crowns as real shapes, so the far wood has a lumpy edge against the haze.
	for k in 1500:
		var x := rng.randf_range(-280.0, 280.0)
		var z := rng.randf_range(-500.0, -44.0)
		if k % 3 == 0:
			x = rng.randf_range(-140.0, 150.0)
			z = rng.randf_range(-240.0, -60.0)
		_far_tree(Vector3(x, valley_h(x, z) - 1.0, z), rng.randf_range(4.0, 7.5))
	_tower(Vector3(7.0, valley_h(7.0, -112.0) - 2.0, -112.0), 50.0, 10.0, 8.4, Vector3(4.6, 0, -1.2))


func _tower(base: Vector3, height: float, r0: float, r1: float, lean: Vector3) -> void:
	# The landmark: a keep that leans, stepped in once below its head, with half of that head
	# fallen away on a slant. Real stone above the treeline.
	var sides := 12
	var levels := [0.0, 0.14, 0.28, 0.42, 0.56, 0.63, 0.66, 0.76, 0.86, 0.94, 1.0]
	var widths := [1.0, 0.96, 0.93, 0.9, 0.88, 0.93, 0.74, 0.72, 0.7, 0.69, 0.68]
	# How high the head still stands, round the compass: whole on one side, gone on the other.
	var stands: Array[float] = []
	for f in sides:
		var keep := smoothstep(0.18, 0.62, 0.5 + 0.5 * cos(TAU * (float(f) / sides - 0.9)))
		stands.append(clampf(0.7 + 0.34 * keep + (_hash(f, 77) - 0.5) * 0.1, 0.0, 1.0))
	var rings: Array = []
	for k in levels.size():
		var ring: Array = []
		for f in sides:
			var ang := TAU * f / sides + 0.42
			var dir := Vector3(cos(ang), 0, sin(ang))
			var t: float = minf(levels[k], stands[f])
			var r: float = lerpf(r0, r1, t) * widths[k] * (1.0 + (_hash(f * 5 + k, 31) - 0.5) * 0.07)
			ring.append([base + UP * (height * t) + lean * t + dir * r, dir, t])
		rings.append(ring)
	for k in levels.size() - 1:
		for f in sides:
			var f1 := (f + 1) % sides
			var a: Array = rings[k][f]
			var b: Array = rings[k][f1]
			var c: Array = rings[k + 1][f1]
			var d: Array = rings[k + 1][f]
			var tones: Array = []
			for g: Array in [a, b, c, d]:
				var stain := 0.5 + 0.34 * vnoise(float(g[2]) * 9.0 + 4.0, atan2((g[1] as Vector3).z, (g[1] as Vector3).x) * 2.0)
				tones.append(s.hand_lit(g[1], stain))
			s.quad("rubble_kept", a[0], b[0], c[0], d[0], (a[1] as Vector3) + (b[1] as Vector3), {"occ": false, "warp": 0.0, "n": UP, "tints": tones})
			# The inside of the broken head, seen through the gap.
			if levels[k] >= 0.63:
				var inner := s.hand_lit(-(a[1] as Vector3), 0.32)
				s.quad("rubble_kept", (a[0] as Vector3) - (a[1] as Vector3) * 1.2, (b[0] as Vector3) - (b[1] as Vector3) * 1.2, (c[0] as Vector3) - (c[1] as Vector3) * 1.2, (d[0] as Vector3) - (d[1] as Vector3) * 1.2,
						-((a[1] as Vector3) + (b[1] as Vector3)), {"occ": false, "warp": 0.0, "n": UP, "tint": inner})
	# Dark openings give the tower its size.
	var dark := Color(0.2, 0.25, 0.25, Soup.UNBAKED)
	for spot: Array in [[0.44, 10], [0.5, 1], [0.24, 0], [0.3, 9], [0.72, 11], [0.74, 1], [0.1, 11]]:
		var t: float = spot[0]
		var ang: float = TAU * (spot[1] + 0.5) / sides + 0.42
		var dir := Vector3(cos(ang), 0, sin(ang))
		var tx := Vector3(-sin(ang), 0, cos(ang))
		var wide: float = 0.72 if t > 0.66 else 0.9
		var c: Vector3 = base + UP * height * t + lean * t + dir * (lerpf(r0, r1, t) * wide * cos(PI / sides) + 0.25)
		s.quad("rubble_kept", c - tx * 0.7, c + tx * 0.7, c + tx * 0.55 + UP * 3.4, c - tx * 0.55 + UP * 3.4, dir, {"occ": false, "warp": 0.0, "n": UP, "tint": dark})


# --- the approach: a road through a wood to the gate (fourth pass) ----------------------

# Where a trunk's bent axis stands at a given height.
func _axis_at(pts: Array, y: float) -> Vector3:
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		if y <= b.y:
			return a.lerp(b, clampf((y - a.y) / maxf(b.y - a.y, 0.001), 0.0, 1.0))
	return pts[pts.size() - 1]


# A great tree: a thick trunk that flares into its roots, heavy limbs that reach out nearly
# level and meet their neighbours', and its leaves in a shallow roof, not in a ball. `over`
# is the side its two lowest limbs reach to: across the road.
func _great_tree(base: Vector3, height: float, lean: Vector3, crown_r: float, r0: float, cards: int, over: Vector3) -> void:
	base.y = ground_h(base.x, base.z)
	var hue := rng.randf_range(-1.0, 1.0)
	var bend := Vector3(rng.randf_range(-1.0, 1.0), 0, rng.randf_range(-1.0, 1.0)).normalized() * height * 0.055
	var sway := bend.cross(UP) * rng.randf_range(-0.6, 0.6)
	var pts: Array = []
	var radii: Array = []
	var n := 10
	for i in n + 1:
		var t := float(i) / n
		pts.append(base + UP * (height * t - 0.6 * (1.0 - t)) + lean * (t * t) + bend * sin(t * PI * 1.7) + sway * sin(t * PI * 2.9))
		var r := r0 * lerpf(1.0, 0.5, pow(t, 0.9))
		# The trunk spreads into its roots in the last half metre, not all the way up.
		if i == 0:
			r *= 1.9
		elif i == 1:
			r *= 1.2
		elif i == 2:
			r *= 1.04
		radii.append(r)
	s.tube_path("bark", pts, radii, 10, {"rough": 0.22, "tile": 1.5})
	# The trunk bends from its first ring, so the roots hang on its axis where that stands at
	# the ground and above it, not on the base point: a root hung on the base point starts
	# in the open air beside a trunk that has bent away from it.
	var foot := _axis_at(pts, base.y)
	var hip := _axis_at(pts, base.y + 0.45)
	var knee := _axis_at(pts, base.y + 1.1)
	for k in 6:
		var a := TAU * k / 6.0 + rng.randf_range(-0.4, 0.4)
		var out := Vector3(cos(a), 0, sin(a))
		var reach := r0 * rng.randf_range(3.4, 5.4)
		# A root is a ridge on the trunk first: it starts inside it a metre up, swells out of
		# its side, comes down steeply, then lies half in the earth and wanders off. Drawn
		# straight from the trunk to its tip it is a stake leaning on a tree.
		var side := out.cross(UP) * (_hash(roundi(base.x * 13.0) + k * 17, roundi(base.z * 13.0)) - 0.5) * reach
		var p0 := knee + out * r0 * 0.3
		var p1 := hip + out * r0 * 1.25
		var p2 := foot + out * r0 * 2.0 + side * 0.06
		var p3 := foot + out * reach * 0.65 + side * 0.3
		var p4 := foot + out * reach + side * 0.62
		p1.y = ground_h(p1.x, p1.z) + 0.45
		p2.y = ground_h(p2.x, p2.z) + 0.1
		p3.y = ground_h(p3.x, p3.z) + 0.0
		p4.y = ground_h(p4.x, p4.z) - 0.25
		s.tube_path("bark", [p0, p1, p2, p3, p4], [r0 * 0.5, r0 * 0.44, r0 * 0.3, r0 * 0.19, 0.05], 6, {"occ": false, "rough": 0.2, "tile": 1.5})
	var top: Vector3 = pts[n]
	var clusters: Array[Vector3] = [top + UP * crown_r * 0.2]
	var limbs := 7
	for k in limbs:
		var a := TAU * k / limbs + rng.randf_range(-0.45, 0.45)
		var out := Vector3(cos(a), 0, sin(a))
		if k < 2:
			out = (over + out * 0.5).normalized()
		var at := lerpf(0.42, 0.93, float(k) / (limbs - 1)) * n
		var i0 := mini(int(at), n - 1)
		var from: Vector3 = (pts[i0] as Vector3).lerp(pts[i0 + 1], at - i0)
		var reach := crown_r * rng.randf_range(0.7, 1.05)
		var rise := reach * rng.randf_range(0.18, 0.5)
		var side := out.cross(UP) * rng.randf_range(-0.5, 0.5)
		var p1 := from + out * reach * 0.34 + UP * rise * 0.62 + side * 0.6
		var p2 := from + out * reach * 0.7 + UP * rise * 0.95 + side
		var end := from + out * reach + UP * rise
		var thick: float = lerpf(radii[i0], radii[i0 + 1], at - i0) * 0.52
		s.tube_path("bark", [from, p1, p2, end], [thick, thick * 0.7, thick * 0.42, 0.05], 6, {"occ": false, "rough": 0.2, "tile": 1.5})
		clusters.append(p1.lerp(p2, 0.6))
		clusters.append(end)
	var centre := top + UP * crown_r * 0.1
	# Seen from below a roof of leaves is not one tone: where a single layer has the sun on
	# its back it glows yellow-green. A bough in three or so is given that glow, whole.
	var glow: Array[float] = []
	for hub in clusters:
		var pick := _hash(roundi(hub.x * 7.0), roundi(hub.z * 7.0))
		glow.append(1.55 if pick < 0.14 else 1.28 if pick < 0.38 else 1.0)
	for k in cards:
		var hub := clusters[k % clusters.size()]
		var lift := glow[k % clusters.size()]
		var d := _unit() * pow(rng.randf(), 0.5)
		var c := hub + Vector3(d.x, d.y * 0.45, d.z) * crown_r * 0.4
		var rel := (c - centre) / crown_r
		var depth := clampf(0.72 + 0.3 * rel.y + 0.24 * rel.dot(s.sun), 0.52, 1.1) * lift
		s.sprite("spray" if k % 2 == 0 else "spray2", c, crown_r * rng.randf_range(0.42, 0.66),
				{"roll": rng.randf() * TAU, "flip": rng.randf() < 0.5, "tint": Color(depth * (1.0 + hue * 0.06) * lerpf(1.0, 1.06, lift - 1.0), depth, depth * (1.0 - hue * 0.08) * lerpf(1.0, 0.62, lift - 1.0))})
	for hub in clusters:
		s.occ_spheres.append([hub, crown_r * 0.3])


func _approach() -> void:
	# Its own dice: nothing built before this is rolled again.
	rng = RandomNumberGenerator.new()
	rng.seed = 20261212
	for t: Array in GREAT_TREES:
		_great_tree(Vector3(t[0], 0, t[1]), t[2], Vector3(t[5], 0, t[6]), t[3], t[4], t[7], Vector3(t[8], 0, rng.randf_range(-0.3, 0.3)))
	for t: Array in POLE_TREES:
		tree(Vector3(t[0], 0, t[1]), t[2], Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6)), t[3], t[4], 14)
	_sun_wells()
	_stump()
	_fence()
	_way_post(Vector3(road_x(17.7) + 2.15, 0, 17.7))
	_approach_growth()


# Open the roof over each sun well: every crown that stands in its shaft of sun stops
# blocking light. The leaves stay where they are; only the bake is told of the gap.
func _sun_wells() -> void:
	var kept: Array = []
	for crown: Array in s.occ_spheres:
		var c: Vector3 = crown[0]
		var blocks := false
		for well: Array in SUN_WELLS:
			var foot := Vector3(well[0], ground_h(well[0], well[1]), well[1])
			var along := (c - foot).dot(s.sun)
			if along > 0.0 and (c - foot - s.sun * along).length() < float(well[2]) + float(crown[1]) * 0.8:
				blocks = true
		if not blocks:
			kept.append(crown)
	s.occ_spheres = kept


# What is left of the tree that stood where the clearing is: cut wood on top, bark round it.
func _stump() -> void:
	var base := Vector3(STUMP.x, ground_h(STUMP.x, STUMP.y), STUMP.y)
	var top := base + UP * 0.72 + Vector3(0.04, 0, -0.03)
	s.tube_path("bark", [base - UP * 0.5, base + UP * 0.25, top], [0.74, 0.5, 0.45], 10, {"rough": 0.2, "tile": 1.5})
	# The cut face, a little dished and not level.
	var rim: Array[Vector3] = []
	for k in 10:
		var a := TAU * k / 10.0
		rim.append(top + Vector3(cos(a), 0, sin(a)) * 0.47 + UP * (0.02 + 0.03 * sin(a * 2.0 + 0.7)))
	for k in 10:
		s.tri("timber", top - UP * 0.02, rim[k], rim[(k + 1) % 10], UP, {"warp": 0.0, "tint": Color(1.1, 1.02, 0.86)})
	for k in 5:
		var a := TAU * k / 5.0 + rng.randf_range(-0.4, 0.4)
		var out := Vector3(cos(a), 0, sin(a))
		var p1 := base + out * 0.75
		var p2 := base + out * rng.randf_range(1.4, 2.0)
		p1.y = ground_h(p1.x, p1.z) + 0.1
		p2.y = ground_h(p2.x, p2.z) - 0.2
		s.tube_path("bark", [base + UP * 0.5 + out * 0.3, p1, p2], [0.22, 0.13, 0.05], 6, {"occ": false, "rough": 0.2, "tile": 1.5})


# A post-and-rail fence along the east side of the road: round posts, two split rails that
# lap past each post, one bay with its top rail down and the last post leaning.
func _fence() -> void:
	var grey := Color(0.86, 0.84, 0.8)
	var feet: Array[Vector3] = []
	var leans: Array[Vector3] = []
	var z := 20.0
	while z < 32.5:
		var x := road_x(z) + 2.15 + rng.randf_range(-0.08, 0.08)
		feet.append(Vector3(x, ground_h(x, z), z))
		leans.append(Vector3(rng.randf_range(-0.05, 0.05), 0, rng.randf_range(-0.05, 0.05)))
		z += rng.randf_range(2.15, 2.5)
	leans[feet.size() - 1] = Vector3(0.22, 0, 0.12)
	for i in feet.size():
		var foot := feet[i]
		var tall := rng.randf_range(1.12, 1.26)
		s.tube_path("timber", [foot - UP * 0.4, foot + UP * 0.5 + leans[i] * 0.5, foot + UP * tall + leans[i] * tall],
				[0.085, 0.08, 0.07], 6, {"rough": 0.14, "cap": true, "tile": 2.0, "tint": grey})
	# Where the fence begins it is tied to the way post.
	var first := Vector3(road_x(17.7) + 2.15, ground_h(road_x(17.7) + 2.15, 17.7), 17.7)
	feet.push_front(first)
	leans.push_front(Vector3.ZERO)
	for i in feet.size() - 1:
		var a := feet[i]
		var b := feet[i + 1]
		var along := (b - a).normalized()
		var across := along.cross(UP)
		var last := i == feet.size() - 2
		for level: float in [0.46, 0.93]:
			var top_rail := level > 0.6
			if last and top_rail:
				continue
			# Rails lap on alternate sides of the posts.
			var lap := across * (0.1 if (i + int(top_rail)) % 2 == 0 else -0.1)
			var p0 := a + UP * level + leans[i] * level - along * 0.22 + lap
			var p1 := b + UP * (level + rng.randf_range(-0.04, 0.04)) + leans[i + 1] * level + along * 0.22 + lap
			if i == 3 and top_rail:
				# This one has come down at its far end and lies with it in the grass.
				p1 = b + along * 0.05 + across * 0.55
				p1.y = ground_h(p1.x, p1.z) + 0.06
			var mid := p0.lerp(p1, 0.5) + UP * rng.randf_range(-0.05, 0.02) + across * rng.randf_range(-0.03, 0.03)
			var shade := rng.randf_range(0.8, 0.95)
			s.tube_path("timber", [p0, mid, p1], [0.055, 0.06, 0.05], 5,
					{"rough": 0.16, "cap": true, "cap0": true, "tile": 2.0, "tint": Color(grey.r * shade, grey.g * shade, grey.b * shade)})


# The heavy post where the fence begins: squared oak as thick as a man, set in stones, with a
# neck cut into it, a collar, a head and a steep four-sided cap. A thing of this kingdom
# with real weight. Hewn, so no face is quite flat and no corner quite true.
func _way_post(at: Vector3) -> void:
	at.y = ground_h(at.x, at.z)
	var tint := Color(0.8, 0.73, 0.64)
	var xf := Transform3D(Basis.from_euler(Vector3(0.035, 0.55, -0.05)), at)
	# Height and half-width, foot to tip.
	var profile := [[-0.45, 0.22], [0.5, 0.218], [1.1, 0.212], [1.55, 0.21], [1.6, 0.15], [1.72, 0.15], [1.77, 0.255],
			[1.87, 0.255], [1.91, 0.2], [2.2, 0.2], [2.25, 0.265], [2.31, 0.255], [2.47, 0.13], [2.6, 0.025]]
	var rows: Array = []
	for row: Array in profile:
		var ring: Array[Vector3] = []
		for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var local := Vector3(c.x * row[1], row[0], c.y * row[1])
			var jog := Vector3(s.grain(local * 3.1 + at), 0, s.grain(local * 3.1 + at + Vector3(5.0, 0, 0))) * 0.012
			ring.append(xf * (local + jog))
		rows.append(ring)
	for j in rows.size() - 1:
		for k in 4:
			var k1 := (k + 1) % 4
			var a: Vector3 = rows[j][k]
			var b: Vector3 = rows[j][k1]
			var c: Vector3 = rows[j + 1][k1]
			var d: Vector3 = rows[j + 1][k]
			var out := (a + b) * 0.5 - xf * Vector3(0, profile[j][0], 0)
			# The grain runs up the post.
			var y0: float = profile[j][0]
			var y1: float = profile[j + 1][0]
			var w0: float = profile[j][1]
			var w1: float = profile[j + 1][1]
			var shade := 1.0 if y0 < 1.9 or y0 > 2.2 else 1.08
			s.quad("timber", a, b, c, d, out + UP * (0.5 if w1 < w0 else -0.5 if w1 > w0 else 0.0), {"warp": 0.0, "tint": Color(tint.r * shade, tint.g * shade, tint.b * shade),
					"uv": [Vector2(y0, k * 0.5 - w0), Vector2(y0, k * 0.5 + w0), Vector2(y1, k * 0.5 + w1), Vector2(y1, k * 0.5 - w1)]})
	var top: Array = rows[rows.size() - 1]
	s.quad("timber", top[0], top[1], top[2], top[3], UP, {"warp": 0.0, "tint": tint})
	# Three stones wedged at its foot.
	for k in 3:
		var a := 0.9 + TAU * k / 3.0
		var r := Vector3(rng.randf_range(0.2, 0.28), rng.randf_range(0.13, 0.18), rng.randf_range(0.16, 0.22))
		s.lump("rock", at + Vector3(cos(a), 0, sin(a)) * 0.38 + UP * 0.04, r, {"segs": 7, "rings": 5, "xf": Basis.from_euler(Vector3(0, a, 0)), "rough": 0.4, "w_top": 0.7})


func _approach_growth() -> void:
	# Grass and fern on the wood floor, off the road.
	for cell: Array in _grassy_approach:
		var c2: Vector2 = cell[0]
		var green: float = cell[1]
		if road_mask(c2.x, c2.y) > 0.2:
			continue
		var roll := rng.randf()
		var x := c2.x + rng.randf_range(-0.22, 0.22)
		var z := c2.y + rng.randf_range(-0.22, 0.22)
		var p := Vector3(x, ground_h(x, z), z)
		var v := rng.randf_range(0.82, 1.02)
		var tint := Color(v * rng.randf_range(0.94, 1.06), v, v * rng.randf_range(0.85, 1.0))
		if roll < 0.4 * green:
			_tuft("grass", p, rng.randf_range(0.38, 0.75), tint, 2 if rng.randf() < 0.6 else 3)
		elif roll < 0.5 * green:
			_tuft("fern", p, rng.randf_range(0.55, 0.95), tint, 3)
	# Ferns, grass and here and there a bush at the foot of every trunk.
	var feet: Array = []
	for t: Array in GREAT_TREES:
		feet.append([Vector2(t[0], t[1]), t[4] * 1.8])
	for t: Array in POLE_TREES:
		feet.append([Vector2(t[0], t[1]), 0.3])
	feet.append([STUMP, 0.75])
	for foot: Array in feet:
		var c2: Vector2 = foot[0]
		var r0: float = foot[1]
		for k in rng.randi_range(5, 8):
			var a := rng.randf() * TAU
			var d := r0 + rng.randf_range(0.25, 1.3)
			var x := c2.x + cos(a) * d
			var z := c2.y + sin(a) * d
			if road_mask(x, z) > 0.35 or z < APPROACH_Z - 1.5:
				continue
			var v := rng.randf_range(0.8, 1.0)
			var tint := Color(v * rng.randf_range(0.94, 1.04), v, v * rng.randf_range(0.82, 0.98))
			if k % 3 == 2:
				_tuft("grass", Vector3(x, ground_h(x, z), z), rng.randf_range(0.45, 0.8), tint, 3)
			else:
				_tuft("fern", Vector3(x, ground_h(x, z), z), rng.randf_range(0.65, 1.1), tint, 3)
		if rng.randf() < 0.45:
			var a := rng.randf() * TAU
			var x := c2.x + cos(a) * (r0 + 1.6)
			var z := c2.y + sin(a) * (r0 + 1.6)
			if road_mask(x, z) < 0.05 and z > APPROACH_Z:
				_bush(Vector3(x, ground_h(x, z) + 0.3, z), rng.randf_range(0.7, 1.1))
	# Bushes along the clearing's edge, behind the fence and against the outer walls.
	for spot: Array in [[6.2, 12.4, 1.0], [-4.3, 12.3, 0.9], [8.9, 12.6, 1.1], [-7.8, 19.6, 1.1], [-5.6, 25.0, 1.0], [6.6, 22.6, 1.0],
			[7.4, 33.2, 1.2], [-6.1, 33.4, 1.1], [-5.2, 44.6, 1.0], [5.8, 45.2, 1.2], [-9.4, 9.4, 1.2], [3.6, 12.6, 0.7], [-3.9, 16.4, 0.6]]:
		_bush(Vector3(spot[0], ground_h(spot[0], spot[1]) + 0.25, spot[1]), spot[2])
	# Mossed stones by the road.
	for spot: Array in [[-2.3, 19.2, 0.45], [3.9, 24.0, 0.3], [-1.6, 31.6, 0.38], [3.1, 34.6, 0.3], [-2.9, 40.2, 0.5], [2.7, 44.2, 0.35], [-3.4, 13.2, 0.4]]:
		var x: float = spot[0]
		var r := Vector3(spot[2] * rng.randf_range(1.0, 1.5), spot[2] * rng.randf_range(0.6, 0.85), spot[2])
		s.lump("rock", Vector3(x, ground_h(x, spot[1]) + r.y * 0.2, spot[1]), r, {"xf": Basis.from_euler(Vector3(0, rng.randf() * TAU, 0)), "rough": 0.42, "segs": 9, "rings": 6, "w_top": 0.85})
	# Ivy up the gate front, highest beside the arch on the west; a little on the east.
	var foot_y := ground_h(-2.4, GATE_Z + 0.5) - 0.12
	var layer := 0
	for spec: Array in [[-3.15, -1.5, 0.0, 1.75, "ivy"], [-3.2, -1.75, 1.1, 2.9, "ivy2"], [-2.95, -1.55, 2.3, 4.0, "ivy"], [-2.6, -0.8, 3.4, 4.9, "ivy2"],
			[-3.3, -2.1, 0.0, 1.3, "ivy2"], [-2.4, -1.45, 0.7, 1.9, "ivy"], [-3.25, -2.3, 2.0, 3.3, "ivy"], [-2.2, -1.0, 2.9, 4.2, "ivy"],
			[-1.6, 0.1, 3.7, 5.0, "ivy"], [1.7, 3.1, 0.0, 1.5, "ivy"], [2.1, 3.25, 0.9, 2.4, "ivy2"], [1.5, 2.6, 0.5, 1.8, "ivy2"], [2.3, 3.3, 1.9, 3.1, "ivy"]]:
		layer = (layer + 1) % 4
		var clump: String = spec[4] if spec[2] < 0.05 else _free_ivy()
		_ivy_quad(clump, Vector3(spec[0], 0, GATE_Z), Vector3(spec[1], 0, GATE_Z), Vector3.BACK, foot_y + spec[2], foot_y + spec[3], 0.1 + 0.014 * layer, rng.randf() < 0.5)
	for spec: Array in [[0.9, 2.7], [-0.4, 1.2], [1.6, 3.1]]:
		layer = (layer + 1) % 4
		var top := minf(top_front(spec[0] + 3.4), top_front(spec[1] + 3.0))
		var drop: float = spec[1] - spec[0]
		_ivy_quad("mosshang", Vector3(spec[0], 0, GATE_Z), Vector3(spec[1], 0, GATE_Z), Vector3.BACK, top - drop + 0.15, top + 0.15, 0.1 + 0.014 * layer, rng.randf() < 0.5)
	# The court's outer south face and the passage's west side: the wood has them too.
	_ivy_run(Vector3(-7.0, 0, 6.3), Vector3(-2.5, 0, 6.3), Vector3.BACK, 0.75, true)
	_ivy_run(Vector3(2.5, 0, 6.3), Vector3(7.0, 0, 6.3), Vector3.BACK, 0.7, true)
	_ivy_run(Vector3(-1.8, 0, 7.0), Vector3(-1.8, 0, 11.0), Vector3.LEFT, 0.8, false)
	_hang_run(Vector3(-7.0, 0, 6.3), Vector3(-2.5, 0, 6.3), Vector3.BACK, top_south, 0.5, 0.55)
	_hang_run(Vector3(2.5, 0, 6.3), Vector3(7.0, 0, 6.3), Vector3.BACK, top_south, 10.0, 0.55)
	# Grass along the gate front's top.
	for i in 12:
		var x := -3.0 + i * 0.5 + rng.randf_range(-0.15, 0.15)
		if rng.randf() < 0.6:
			_tuft("grass", Vector3(x, top_front(x + 3.2) + 0.02, GATE_Z + rng.randf_range(-0.15, 0.15)), rng.randf_range(0.45, 0.75))
