# PROTOTYPE - NOT FOR PRODUCTION
# Look test, sixth pass: a second place, built in answer to the owner's environment references
# of 2026-12-12 (references/pasted-12, -22, -25 and their repeats): a high stone bridge over a
# gorge, water falling below it, a ruined castle on the far cliff with its keep up the rise
# behind, and pale air past all of it. The court and its road (room.gd) are untouched; main.gd
# builds this place instead when run with `-- --place gorge`.
#
# The lie of it: x runs east, z runs south, y up. The gorge runs west to east and its stream
# flows east. The bridge crosses it at x = 0, from the wood on the south side (z > 0) to the
# gate on the north side (z < 0). West of the bridge the stream comes over a head-fall out of a
# hanging cleft; east of it the stream goes over a lip and the gorge opens into mist.
#
# The ground is two blankets, one each side of the stream. Each is a grid: columns across the
# gorge at chosen x, and in every column the same count of points from the middle of the bed,
# across the floor, up the cliff, over the rim and back across the high ground. Neighbouring
# faces share their corners, so nothing is a sheet with an edge in the air, and a cliff can
# lean out over its own foot, which a height map cannot do.
extends RefCounted

const Soup := preload("res://soup.gd")
const UP := Vector3.UP

const X0 := -78.0                  # west end of the made ground: the hanging cleft
const X1 := 92.0                   # east end: the mouth of the gorge
const DECK := 0.0                  # height of the bridge deck and of both bridge heads
const SPAN := 19.0                 # the bridge runs from z = +SPAN to z = -SPAN at x = 0
const BRIDGE_T := 3.6              # how thick the bridge is, face to face
const ARCH_C := [6.4, 19.0, 31.6]  # arch centres, metres along the bridge from its south end
const ARCH_R := 4.7
const NF := 5                      # rows across half the floor
const FLOOR_T := [0.0, 0.16, 0.34, 0.56, 0.8, 1.0]
const NC := 34                     # rows up the cliff
# Rows across the high ground: metres back from the rim.
const AWAY := [0.8, 1.8, 3.0, 4.5, 6.5, 9.0, 12.0, 16.0, 21.0, 28.0, 37.0, 48.0, 62.0, 78.0]
const BAND := 3.3                  # thickness of one bed of the rock, metres
const HEAD_X := -46.4              # where the head-fall comes over
const LIP_X := 32.2                # where the stream goes over the lip
# The way north of the gate: through it, then up the rise to the keep's door.
const NORTH_WAY := [Vector2(0.0, -17.0), Vector2(0.0, -29.0), Vector2(-3.5, -36.0), Vector2(-8.5, -41.5)]
const KEEP := Vector2(-13.0, -47.0)
const GATE_Z := -21.2              # the middle of the gatehouse, front to back
const GATE_HALF := 6.6             # half its width

var s: Soup
var rng := RandomNumberGenerator.new()
var shots: Array = []
var bare_shots: Array = []
# A ball of lit spray where the head-fall lands; main.gd hands it to the shaders.
var lit_air := {"at": Vector3(HEAD_X + 3.0, -19.0, -1.0), "radius": 6.5, "gain": 0.035, "most": 0.4, "rgb": Vector3(0.93, 0.94, 0.90)}
# This place's own air: paler and a little warmer than the wood's, after the references (a
# castle standing in a pale warm void), and mist lying in the bottom of the gorge.
var haze := {"near": Vector3(0.735, 0.735, 0.660), "far": Vector3(0.880, 0.872, 0.800)}
var mist := {"top": -19.0, "depth": 15.0, "reach": 75.0, "most": 0.86}

# Marks read from a hand-edited layout scene (main.gd, `--layout`): name -> where. With none
# given the place is built exactly as before, from the numbers in this file.
var anchors: Dictionary = {}
var keep := KEEP
var north_way: Array = NORTH_WAY.duplicate()

var _n := FastNoiseLite.new()
var _xs := PackedFloat32Array()
var _ledges: Array = []            # [where, side, share of the way up]: level spots on the cliffs
var _rims: Array = []              # [where, side]: the cliff tops
var _trunks: Array[Vector2] = []


func _init(soup: Soup) -> void:
	s = soup
	# Morning is past: the sun stands in the south-west and looks into the gorge over the wood.
	s.sun = Vector3(-0.5, 0.74, 0.45).normalized()
	# The gorge is deep and half of it never sees the sun. Its shade is lifted a little from
	# the court's, and takes more light back off the lit cliff opposite.
	s.deep_mul = Color(0.19, 0.205, 0.21)
	s.bounce = 0.2
	rng.seed = 20261212
	_n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n.seed = 5113
	_n.frequency = 1.0
	_n.fractal_type = FastNoiseLite.FRACTAL_FBM
	_n.fractal_octaves = 2
	_n.fractal_gain = 0.45


func build() -> void:
	_read_anchors()
	_columns()
	_seed("south")
	_blanket(1.0)
	_seed("north")
	_blanket(-1.0)
	_seed("bridge")
	_bridge()
	_seed("gate")
	_gate()
	_seed("water")
	_water()
	_seed("stones")
	_stones()
	_seed("wood")
	_wood()
	_seed("growth")
	_growth()
	_seed("far")
	_far()
	_hand_placed()
	shots = [
		{"name": "11_gorge_from_the_wood", "pos": _eye(-23.0, _rim_z(-23.0, 1.0) + 1.0, 1.7), "look": Vector3(0.0, -2.5, -13.0), "fov": 70.0},
		{"name": "12_under_the_bridge", "pos": _eye(23.0, zc(23.0) - 3.4), "look": Vector3(-2.0, -8.0, 0.5), "fov": 68.0},
		{"name": "13_on_the_bridge", "pos": Vector3(0.35, DECK + 1.6, 15.6), "look": Vector3(-1.2, 3.6, -22.0), "fov": 62.0},
		{"name": "14_from_the_far_side", "pos": _eye(-43.5, _rim_z(-43.5, -1.0) - 0.1), "look": Vector3(0.0, -7.0, 5.0), "fov": 62.0},
		{"name": "15_head_fall", "pos": _eye(-27.0, zc(-27.0) - 2.8), "look": Vector3(HEAD_X, -15.5, zc(HEAD_X)), "fov": 60.0},
		{"name": "16_light_through_the_arches", "pos": _eye(25.0, _rim_z(25.0, 1.0) + 1.4, 1.7), "look": Vector3(-3.0, -8.0, -10.0), "fov": 62.0},
		{"name": "17_down_the_gorge", "pos": Vector3(1.25, DECK + 1.6, -7.0), "look": Vector3(50.0, -22.0, 0.0), "fov": 68.0},
		{"name": "18_through_the_gate", "pos": _eye(0.5, -27.5, 1.65), "look": Vector3(-0.2, 1.2, 0.0), "fov": 58.0},
		# The map: straight down, north at the top, 200 m from top to bottom, leaves hidden.
		{"name": "map_gorge", "pos": Vector3(7.0, 90.0, 0.0), "look": Vector3(7.0, 0.0, 0.0), "fov": 60.0, "ortho": 200.0, "bare": true},
		{"name": "19_from_the_head_of_the_fall", "pos": Vector3(HEAD_X - 2.6, bed_y(HEAD_X - 2.6) + 2.5, zc(HEAD_X - 2.6) + 0.8), "look": Vector3(0.0, -7.0, -1.0), "fov": 64.0},
	]
	bare_shots = [
		{"name": "x_gorge_from_above", "pos": Vector3(0.0, 120.0, 1.0), "look": Vector3(0.0, -10.0, 0.0), "fov": 40.0},
	]


# The layout's marks, taken up. The keep stands where its mark is, and the last of the way to
# its door goes with it. In the real tool the way would be a line drawn in the layout too.
func _read_anchors() -> void:
	if anchors.has("keep"):
		var p: Vector3 = anchors["keep"]
		keep = Vector2(p.x, p.z)
		var moved := keep - KEEP
		north_way[2] = (NORTH_WAY[2] as Vector2) + moved * 0.5
		north_way[3] = (NORTH_WAY[3] as Vector2) + moved


# With a layout, every part draws its chances from its own seed, so that moving one mark
# changes what it touches and nothing else. Without one, the single stream runs on as before.
func _seed(part: String) -> void:
	if not anchors.is_empty():
		rng.seed = hash("gorge/" + part)


# What was put down by hand in the layout: each thing is built where its mark stands, from a
# seed of its own name, so it looks the same wherever it is moved to.
func _hand_placed() -> void:
	var names := anchors.keys()
	names.sort()
	for name: String in names:
		var p: Vector3 = anchors[name]
		rng.seed = hash("placed/" + name)
		if name.begins_with("poplar"):
			_poplar(Vector3(p.x, ground_h(p.x, p.z), p.z), rng.randf_range(15.0, 18.0))
		elif name.begins_with("tree"):
			var lean := Vector3(rng.randf_range(-0.9, 0.9), 0, rng.randf_range(-0.9, 0.9))
			_tree(Vector3(p.x, ground_h(p.x, p.z), p.z), rng.randf_range(8.0, 11.5), lean, rng.randf_range(3.8, 4.8), rng.randf_range(0.32, 0.42), 38, true, "spray")


func _eye(x: float, z: float, lift: float = 1.6) -> Vector3:
	return Vector3(x, ground_h(x, z) + lift, z)


# --- noise ----------------------------------------------------------------------------

# Smooth noise in about -1..1.
func nz(x: float, y: float, salt: float) -> float:
	return clampf(_n.get_noise_3d(x, y, salt) * 1.5, -1.0, 1.0)


static func _hash(ix: int, iz: int) -> float:
	var h := (ix * 374761393 + iz * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float(h & 0xffff) / 65535.0


func _unit() -> Vector3:
	var z := rng.randf_range(-1.0, 1.0)
	var a := rng.randf() * TAU
	var r := sqrt(1.0 - z * z)
	return Vector3(r * cos(a), z, r * sin(a))


# --- the shape of the land ----------------------------------------------------------------

# The stream's middle line.
static func zc(x: float) -> float:
	return 2.4 * sin(x * 0.055) + 1.0 * sin(x * 0.13)


# Height of the stream's bed along its run: a hanging cleft, the head-fall, the long floor
# under the bridge, the lip, and the basin below it.
static func bed_y(x: float) -> float:
	var y := lerpf(-22.6, -24.8, clampf((x + 44.0) / 74.0, 0.0, 1.0))
	var head := 1.0 - smoothstep(HEAD_X - 1.2, HEAD_X + 1.2, x)
	y += head * (13.5 + 0.22 * maxf(0.0, HEAD_X - 1.2 - x))
	y -= 12.5 * smoothstep(LIP_X - 1.2, LIP_X + 1.2, x) + 0.06 * maxf(0.0, x - LIP_X - 1.2)
	return y


# Half the width of the floor.
func floor_half(x: float, side: float) -> float:
	var w := lerpf(3.4, 9.6, smoothstep(-56.0, 28.0, x)) + 16.0 * smoothstep(LIP_X, X1, x)
	return w + 1.2 * nz(x * 0.07, side * 3.7, 11.0)


# How far the rim stands from the stream's middle line.
func rim_off(x: float, side: float) -> float:
	var r := floor_half(x, side) + 8.6 + 2.4 * nz(x * 0.045, side * 9.1, 23.0) + 1.0 * nz(x * 0.16, side * 5.0, 5.0)
	r += 0.75 * maxf(0.0, x - 38.0)                              # the mouth opens out
	r -= 3.6 * (1.0 - smoothstep(-66.0, HEAD_X, x))               # the cleft above the fall is narrow
	return lerpf(r, 17.0, exp(-pow(x / 10.0, 2.0)))               # both bridge heads stand on the rim


func _rim_z(x: float, side: float) -> float:
	return zc(x) + side * rim_off(x, side)


# The high ground on both sides, and far beyond what is made.
func land_h(x: float, z: float) -> float:
	var h := 1.5 * nz(x * 0.021, z * 0.021, 40.0) + 0.5 * nz(x * 0.07, z * 0.07, 41.0)
	h += 8.0 * exp(-(pow((x - keep.x) / 30.0, 2.0) + pow((z - keep.y - 3.0) / 22.0, 2.0)))       # the rise the keep stands on
	h += 6.0 * exp(-(pow((x - 55.0) / 30.0, 2.0) + pow((z - 62.0) / 30.0, 2.0)))                 # a rise in the wood
	h -= 34.0 * smoothstep(45.0, 190.0, x)                                                      # the land falls east, to the valley
	h += 55.0 * exp(-(pow((x - 330.0) / 120.0, 2.0) + pow((z + 210.0) / 150.0, 2.0)))            # far ridges, for the haze to take
	h += 42.0 * exp(-(pow((x - 300.0) / 110.0, 2.0) + pow((z - 240.0) / 120.0, 2.0)))
	h += 46.0 * exp(-(pow((x + 110.0) / 170.0, 2.0) + pow((z + 300.0) / 100.0, 2.0)))
	# Level ground at the south bridge head, and under the gatehouse and the yard behind it.
	h = lerpf(DECK, h, smoothstep(3.0, 11.0, Vector2(x, z - 18.0).length()))
	h = lerpf(DECK, h, smoothstep(7.0, 17.0, Vector2(x, z - GATE_Z).length()))
	return h


# The bank: how far the floor stands above the bed, a given way out from the middle.
func _bank(off: float, t: float, x: float, side: float) -> float:
	return 0.8 * smoothstep(1.2, 3.0, off) + 1.6 * t * t * t + 0.3 * t * nz(x * 0.13, off * 0.2, side * 5.0)


# How the cliff leans back as it rises: scree at its foot, a steep face, a rounded brow.
static func _lean(v: float) -> float:
	if v < 0.14:
		return 0.30 * v / 0.14
	if v < 0.9:
		return lerpf(0.30, 0.82, (v - 0.14) / 0.76)
	return lerpf(0.82, 1.0, (v - 0.9) / 0.1)


static func _unlean(g: float) -> float:
	if g < 0.30:
		return 0.14 * g / 0.30
	if g < 0.82:
		return lerpf(0.14, 0.9, (g - 0.30) / 0.52)
	return lerpf(0.9, 1.0, (g - 0.82) / 0.18)


# How far the rock stands out toward the stream at a spot on the face. The rock lies in beds:
# each bed is cut back at its foot and stands proud at its top, which leaves a ledge. Ribs run
# down the face, and nothing is quite true.
func _relief(x: float, y: float, side: float) -> float:
	var yy := y + 1.4 * nz(x * 0.035, side * 4.0, 51.0)
	var bed := floorf(yy / BAND)
	var f := yy / BAND - bed
	var hard := nz(bed * 1.7, side * 2.3, 57.0)
	var ledge := (0.8 + 0.45 * hard) * smoothstep(0.1, 0.9, f)
	var rib := 1.5 * nz(x * 0.085, side * 6.0, 61.0) + 0.6 * nz(x * 0.23, y * 0.03, 67.0 + side)
	return ledge + rib + 0.3 * nz(x * 0.4, y * 0.4, 69.0 + side * 3.0)


# Height of whatever is underfoot, for the eye. Near enough; the made ground wobbles a little.
func ground_h(x: float, z: float) -> float:
	if absf(x) < 1.3 and absf(z) < SPAN:
		return DECK
	x = clampf(x, X0, X1)
	var c := zc(x)
	var side := 1.0 if z > c else -1.0
	var off := absf(z - c)
	var rim := rim_off(x, side)
	if off >= rim:
		return land_h(x, z)
	var wf := floor_half(x, side)
	if off <= wf:
		return bed_y(x) + _bank(off, off / wf, x, side)
	var foot := bed_y(x) + _bank(wf, 1.0, x, side)
	return lerpf(foot, land_h(x, c + side * rim), _unlean((off - wf) / (rim - wf)))


# The road: from the wood to the south bridge head; north of the gate, a track up the ridge.
func road_mask(x: float, z: float) -> float:
	var d := 1e9
	if z > 0.0:
		d = absf(x - road_x(z))
	else:
		var p := Vector2(x, z)
		for k in north_way.size() - 1:
			var a: Vector2 = north_way[k]
			var b: Vector2 = north_way[k + 1]
			var t := clampf((p - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
			d = minf(d, p.distance_to(a.lerp(b, t)))
	return 1.0 - smoothstep(1.2, 2.3, d + 0.5 * nz(x * 0.4, z * 0.4, 85.0))


static func road_x(z: float) -> float:
	return 3.0 * sin((z - SPAN) * 0.045) * smoothstep(SPAN, SPAN + 20.0, z)


# What lies on the high ground: x is grass over the paving, y is bare earth over both.
func ground_w(x: float, z: float) -> Vector2:
	var road := road_mask(x, z)
	if z < -24.0:
		# North of the gate the way is a trodden track, not a paved road.
		return Vector2(1.0, clampf(road * 0.9 + 0.5 * smoothstep(0.3, 0.7, nz(x * 0.06, z * 0.06, 83.0)), 0.0, 1.0))
	var grass := clampf(1.0 - road * 0.74 + 0.3 * road * nz(x * 0.5, z * 0.5, 81.0), 0.0, 1.0)
	var earth := clampf(2.2 * road * (1.0 - road) + 0.6 * smoothstep(0.25, 0.65, nz(x * 0.06, z * 0.06, 83.0)) * (1.0 - road), 0.0, 1.0)
	return Vector2(grass, earth)


# --- the ground -----------------------------------------------------------------------------

func _columns() -> void:
	var x := X0
	while x < X1 - 0.3:
		_xs.append(x)
		var step := 1.2
		if absf(x) < 5.0:
			step = 0.6                 # under and beside the bridge: its shadow wants samples
		elif x > HEAD_X - 2.4 and x < HEAD_X + 2.0:
			step = 0.4                 # the head-fall is a wall across the columns
		elif x > LIP_X - 2.0 and x < LIP_X + 2.0:
			step = 0.45
		elif absf(x) > 62.0:
			step = 2.6
		x += step
	_xs.append(X1)


# One column of one blanket: from the middle of the bed out to the far edge of the high ground.
func _profile(x: float, side: float) -> Array:
	var out: Array = []
	var c := zc(x)
	var wf := floor_half(x, side)
	var rim := rim_off(x, side)
	var bed := bed_y(x)
	for j in NF + 1:
		var t: float = FLOOR_T[j]
		var off := wf * t
		# The middle point belongs to both blankets, so nothing there may depend on the side.
		var lift := _bank(off, t, x, side) if j > 0 else 0.0
		out.append(Vector3(x, bed + lift, c + side * off))
	var foot_y: float = (out[NF] as Vector3).y
	var rim_y := land_h(x, c + side * rim)
	for k in range(1, NC + 1):
		var v := float(k) / NC
		var y := lerpf(foot_y, rim_y, v)
		var shown := smoothstep(0.0, 0.12, v) * (1.0 - smoothstep(0.93, 1.0, v))
		var off := wf + (rim - wf) * _lean(v) - _relief(x, y, side) * shown
		out.append(Vector3(x, y, c + side * maxf(off, wf - 0.4)))
	for d: float in AWAY:
		var z := c + side * (rim + d)
		out.append(Vector3(x, land_h(x, z), z))
	return out


# How far a spot of the grid faces up: 1 level, 0 a wall, below 0 the underside of an overhang.
func _upness(grid: Array, i: int, j: int, side: float) -> float:
	var col: Array = grid[i]
	var across: Vector3 = (grid[mini(i + 1, grid.size() - 1)][j] as Vector3) - (grid[maxi(i - 1, 0)][j] as Vector3)
	var along: Vector3 = (col[mini(j + 1, col.size() - 1)] as Vector3) - (col[maxi(j - 1, 0)] as Vector3)
	var n := across.cross(along) * (-side)
	if n.length_squared() < 1e-9:
		return 1.0
	return n.normalized().y


# What covers a spot: [moss and grass on rock, grass and earth on the high ground, tone].
func _dress(p: Vector3, j: int, up: float, side: float) -> Array:
	var moss := 0.0
	var grass := 0.0
	var tone := 1.0
	var warm := 0.0
	if j <= NF:
		var t: float = FLOOR_T[j]
		moss = clampf(0.36 + 0.5 * nz(p.x * 0.13, p.z * 0.13, 3.0), 0.0, 0.85)
		grass = smoothstep(0.45, 0.82, t + 0.3 * nz(p.x * 0.09, p.z * 0.09, 7.0))
		if j <= 1:
			grass = 0.0
		if j == NF:
			grass = 1.0
		tone = lerpf(0.74, 1.0, smoothstep(0.0, 0.5, t))             # the wet bed is darker
	elif j <= NF + NC:
		var v := float(j - NF) / NC
		grass = smoothstep(0.6, 0.84, up + 0.14 * nz(p.x * 0.21, p.y * 0.21, 13.0))
		grass = maxf(grass, 1.0 - v / 0.1)
		grass = maxf(grass, smoothstep(0.9, 1.0, v))
		# The cliff that faces north never dries out.
		moss = clampf(0.2 + 0.5 * nz(p.x * 0.07, p.y * 0.11, 17.0 + side) + 0.3 * (1.0 - v) + (0.14 if side > 0.0 else 0.0), 0.0, 0.85)
		tone = 0.97 + 0.12 * nz(p.x * 0.045, p.y * 0.06, 31.0) - 0.13 * maxf(0.0, nz(p.x * 0.55, p.y * 0.045, 37.0))
		warm = 0.035 * nz(p.x * 0.03, p.y * 0.09, 39.0)
		if up > 0.72 and v > 0.14 and v < 0.94:
			_ledges.append([s.warp(p, s.warp_default), side, v])
		if j == NF + NC:
			_rims.append([s.warp(p, s.warp_default), side])
	var gw := ground_w(p.x, p.z)
	# The cliff top is all grass, so rock and high ground meet without an edge. (Not under the
	# bridge heads, where the road runs out onto the deck.)
	if j <= NF + NC + 1 and absf(p.x) > 1.7:
		gw = Vector2(1.0, 0.0)
	var lit := Color(tone + warm, tone, tone - warm)
	if j > NF + NC:
		# The turf up here is spring grass: the tile's own leaf litter is leaned toward green.
		var fresh := 0.5 + 0.5 * nz(p.x * 0.05, p.z * 0.05, 87.0)
		lit = Color.WHITE.lerp(Color(0.9, 1.0, 0.86).lerp(Color(0.84, 1.04, 0.8), fresh), gw.x)
	elif j > 1 and j <= NF:
		lit = Color(tone * 0.93, tone * 1.01, tone * 0.88)
	return [Vector2(moss, grass), gw, lit]


func _blanket(side: float) -> void:
	var grid: Array = []
	for x: float in _xs:
		grid.append(_profile(x, side))
	var cols := _xs.size()
	var rows: int = NF + NC + AWAY.size() + 1
	var dress: Array = []
	for i in cols:
		var col: Array = []
		for j in rows:
			col.append(_dress(grid[i][j], j, _upness(grid, i, j, side), side))
		dress.append(col)
	for i in cols - 1:
		for j in rows - 1:
			var a: Vector3 = grid[i][j]
			var b: Vector3 = grid[i + 1][j]
			var c: Vector3 = grid[i + 1][j + 1]
			var d: Vector3 = grid[i][j + 1]
			var mat := "bed"
			var slot := 0
			if j >= NF + NC:
				mat = "ground"
				slot = 1
			elif j >= NF:
				mat = "cliff"
			var hint := (b - a).cross(d - a) * (-side)
			if hint.length_squared() < 1e-9:
				hint = UP
			var da: Array = dress[i][j]
			var db: Array = dress[i + 1][j]
			var dc: Array = dress[i + 1][j + 1]
			var dd: Array = dress[i][j + 1]
			s.quad(mat, a, b, c, d, hint, {"ws": [da[slot], db[slot], dc[slot], dd[slot]], "tints": [da[2], db[2], dc[2], dd[2]]})


# --- the bridge ---------------------------------------------------------------------------

func _bridge() -> void:
	var foot := bed_y(0.0) - 1.4
	var rise := DECK - 0.06 - foot
	var a := Vector3(0.0, foot, SPAN)
	var b := Vector3(0.0, foot, -SPAN)
	var spring := rise - 3.0 - ARCH_R
	var arches: Array = []
	for c: float in ARCH_C:
		arches.append({"c": c, "r": ARCH_R, "spring": spring, "segs": 14})
	# Damp gathers under the deck and at the feet of the piers.
	var damp := func(sv: float, y: float) -> float:
		var streak := 0.5 * maxf(0.0, nz(sv * 0.8, y * 0.05, 72.0)) * smoothstep(rise - 13.0, rise - 2.0, y)
		return clampf(0.2 + 0.5 * nz(sv * 0.13, y * 0.13, 71.0) + 0.45 * smoothstep(rise - 5.0, rise, y) + streak + 0.55 * (1.0 - smoothstep(0.0, 6.0, y)), 0.0, 0.9)
	# Its two ends stand inside the high ground, a little under the road.
	var top := func(sv: float) -> float:
		return rise - (0.5 if (sv < 1.6 or sv > 2.0 * SPAN - 1.6) else 0.0)
	s.wall(a, b, BRIDGE_T, top, {"arches": arches, "base": 0.0, "batter": 0.5, "moss_fn": damp, "cap_w": 0.3, "ring": 0.55})
	# A course of dressed stone stands proud under the parapet, and another where the arches
	# spring: two lines of shadow that say the thing was built, not piled.
	for sx: float in [1.0, -1.0]:
		_course(sx, DECK - 0.42, 0.34, 0.16, 0.8, 2.0 * SPAN - 0.8)
		var from := 0.0
		for c: float in ARCH_C + [2.0 * SPAN + ARCH_R]:
			if c - ARCH_R - from > 0.6:
				_course(sx, foot + spring - 0.2, 0.4, 0.14, from, c - ARCH_R)
			from = c + ARCH_R
	# The deck: worn paving between the parapets, grass in its joints and along its edges.
	var zs := Soup.splits(-17.5, 17.5)
	var xs := [-1.34, -0.67, 0.0, 0.67, 1.34]
	var paved := func(x: float, z: float) -> Vector2:
		var edge := smoothstep(0.55, 1.3, absf(x))
		return Vector2(clampf(0.22 + 0.5 * edge + 0.3 * nz(x * 0.5, z * 0.5, 73.0), 0.0, 1.0), clampf(0.5 * smoothstep(0.2, 0.7, nz(x * 0.3, z * 0.3, 75.0)), 0.0, 1.0))
	for k in zs.size() - 1:
		for i in xs.size() - 1:
			var x0: float = xs[i]
			var x1: float = xs[i + 1]
			s.quad("ground", Vector3(x0, DECK + 0.08, zs[k]), Vector3(x1, DECK + 0.08, zs[k]), Vector3(x1, DECK + 0.08, zs[k + 1]), Vector3(x0, DECK + 0.08, zs[k + 1]), UP,
					{"ws": [paved.call(x0, zs[k]), paved.call(x1, zs[k]), paved.call(x1, zs[k + 1]), paved.call(x0, zs[k + 1])]})
	# The parapets. A length of each has gone over the edge.
	for sx: float in [1.0, -1.0]:
		var pa := Vector3(1.56 * sx, DECK - 0.1, SPAN - 0.4)
		var pb := Vector3(1.56 * sx, DECK - 0.1, -SPAN)
		var gap_at := 13.5 if sx < 0.0 else 26.0
		var gap_w := 3.4 if sx < 0.0 else 1.6
		var para := func(sv: float) -> float:
			var gone := 1.0 - smoothstep(gap_w * 0.5, gap_w * 0.5 + 1.2, absf(sv - gap_at))
			return (1.14 + 0.08 * nz(sv * 0.6, sx * 3.0, 91.0)) * (1.0 - gone) - 0.1 * gone
		var grown := func(sv: float, y: float) -> float:
			return clampf(0.34 + 0.45 * nz(sv * 0.3, y + sx, 93.0), 0.0, 0.8)
		s.wall(pa, pb, 0.46, para, {"base": 0.0, "batter": 0.0, "moss_fn": grown, "cap_w": 0.6})
		s.block("dressed", Transform3D(Basis.from_euler(Vector3(0.0, 0.08 * sx, 0.02)), Vector3(1.56 * sx, DECK + 0.72, SPAN - 0.2)), Vector3(0.38, 0.82, 0.38), {"knock": 0.08})
	# Growth on its two faces: moss hanging from under the deck, ivy on the piers and haunches.
	for sx: float in [1.0, -1.0]:
		var face := Vector3(sx, 0.0, 0.0)
		var out := BRIDGE_T * 0.5 + 0.1
		var z := SPAN - 2.6
		var layer := 0
		while z > -SPAN + 2.4:
			var size := rng.randf_range(1.7, 2.8)
			if rng.randf() < 0.6:
				layer = (layer + 1) % 4
				_drape("mosshang", Vector3((out + 0.012 * layer) * sx, DECK + 0.05 - size * 0.5, z), Vector3(0, 0, 1), face, size, rng.randf() < 0.5)
			z -= size * rng.randf_range(0.6, 1.2)
		var free := 0
		for k in 26:
			var sv := rng.randf_range(0.5, 2.0 * SPAN - 0.5)
			var y := rng.randf_range(spring - 9.0, rise - 1.6)
			var open := false
			for c: float in ARCH_C:
				if absf(sv - c) < ARCH_R + 0.9 and y < spring + sqrt(maxf(0.0, ARCH_R * ARCH_R - (sv - c) * (sv - c))) + 1.0:
					open = true
			if open:
				continue
			free += 1
			var size := rng.randf_range(1.8, 3.2)
			_drape(["ivyfree", "ivyfree2", "ivyfree3"][free % 3], Vector3((out + 0.012 * (free % 4)) * sx, foot + y, SPAN - sv), Vector3(0, 0, 1), face, size, rng.randf() < 0.5)
	# Stones of the fallen parapet, at the foot of the piers and in the stream.
	for k in 9:
		var x := rng.randf_range(2.4, 6.5) * (1.0 if k % 3 == 0 else -1.0)
		var z := rng.randf_range(-6.0, 6.5)
		var half := Vector3(rng.randf_range(0.3, 0.55), rng.randf_range(0.2, 0.32), rng.randf_range(0.22, 0.4))
		var xf := Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.5, 0.5), rng.randf() * TAU, rng.randf_range(-0.5, 0.5))), Vector3(x, ground_h(x, z) + half.y * 0.6, z))
		s.block("dressed", xf, half, {"knock": 0.14})


# A course of stone along one face of the bridge, between two distances from its south end.
func _course(sx: float, y: float, tall: float, proud: float, s0: float, s1: float) -> void:
	var x0 := BRIDGE_T * 0.5 * sx
	var x1 := (BRIDGE_T * 0.5 + proud) * sx
	var cuts := Soup.splits(s0, s1, 1.0)
	for k in cuts.size() - 1:
		var z0 := SPAN - cuts[k]
		var z1 := SPAN - cuts[k + 1]
		s.quad("dressed", Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x1, y + tall, z1), Vector3(x1, y + tall, z0), Vector3(sx, 0, 0))
		s.quad("dressed", Vector3(x0, y + tall, z0), Vector3(x0, y + tall, z1), Vector3(x1, y + tall, z1), Vector3(x1, y + tall, z0), UP)
		s.quad("dressed", Vector3(x0, y, z0), Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3.DOWN)
	for z: float in [SPAN - s0, SPAN - s1]:
		s.quad("dressed", Vector3(x0, y, z), Vector3(x1, y, z), Vector3(x1, y + tall, z), Vector3(x0, y + tall, z), Vector3(0, 0, 1.0 if z == SPAN - s0 else -1.0))


# A cut-out clump lying against a face, `size` square, centred on `mid`.
func _drape(mat: String, mid: Vector3, along: Vector3, face: Vector3, size: float, flip: bool) -> void:
	var r := along * size * 0.5
	var h := UP * size * 0.5
	var u0 := 1.0 if flip else 0.0
	var u1 := 1.0 - u0
	s.quad(mat, mid - r - h, mid + r - h, mid + r + h, mid - r + h, face,
			{"occ": false, "n": (face * 0.8 + UP * 0.6).normalized(), "uv": [Vector2(u0, 1), Vector2(u1, 1), Vector2(u1, 0), Vector2(u0, 0)]})


# --- the gate, the walls and the keep -----------------------------------------------------

func _gate() -> void:
	# The gatehouse: one block of masonry across the bridge head with the way through it. Its
	# west end still stands a storey above the rest; its east shoulder has come down.
	var y0 := DECK - 0.6
	var a := Vector3(-GATE_HALF, y0, GATE_Z)
	var b := Vector3(GATE_HALF, y0, GATE_Z)
	var top := func(sv: float) -> float:
		var h := 12.4 + 4.4 * (1.0 - smoothstep(4.2, 4.8, sv)) - 6.5 * smoothstep(9.6, 13.2, sv)
		return h + 0.3 * nz(sv * 0.7, 2.0, 95.0) + _merlon(sv + 0.2) * (1.0 - smoothstep(8.6, 9.8, sv))
	var grown := func(sv: float, y: float) -> float:
		return clampf(0.16 + 0.5 * nz(sv * 0.2, y * 0.2, 97.0) + 0.6 * (1.0 - smoothstep(0.0, 3.0, y)) + 0.4 * maxf(0.0, nz(sv * 0.9, y * 0.05, 98.0)), 0.0, 0.85)
	s.wall(a, b, 4.6, top, {"arches": [{"c": GATE_HALF, "r": 1.9, "spring": 3.2, "segs": 10}], "base": -0.5, "batter": 0.35, "moss_fn": grown, "tone": Color(1.04, 1.02, 0.98), "ring": 0.5})
	# Dark slits give it its size.
	var dark := Color(0.1, 0.11, 0.11, Soup.UNBAKED)
	for spot: Array in [[-4.6, 7.4], [-4.6, 11.6], [-4.6, 14.6], [4.0, 6.4], [-1.9, 8.6], [1.9, 8.6]]:
		var x: float = spot[0]
		var y: float = y0 + (spot[1] as float)
		for face: float in [1.0, -1.0]:
			var z := GATE_Z + 2.34 * face
			s.quad("dressed", Vector3(x - 0.17, y, z), Vector3(x + 0.17, y, z), Vector3(x + 0.17, y + 1.5, z), Vector3(x - 0.17, y + 1.5, z), Vector3(0, 0, face), {"occ": false, "tint": dark})
	# Ivy up its front, either side of the way through.
	for k in 12:
		var x := rng.randf_range(-GATE_HALF + 0.6, GATE_HALF - 0.6)
		if absf(x) < 2.8:
			continue
		var size := rng.randf_range(2.0, 3.4)
		var y := rng.randf_range(1.0, 8.0) if x < 0.0 else rng.randf_range(0.8, 3.6)
		_drape(["ivyfree", "ivyfree2", "ivyfree3"][k % 3], Vector3(x, y0 + 0.6 + y, GATE_Z + 2.42 + 0.012 * (k % 4)), Vector3(1, 0, 0), Vector3(0, 0, 1), size, rng.randf() < 0.5)
	# The curtain wall stands on the very brow of the cliff, so wall and rock rise as one face.
	# It is breached and worn down, and gives out at both ends. A round tower stands on each side.
	var west: Array[Vector3] = [Vector3(-GATE_HALF + 0.4, DECK - 0.3, GATE_Z - 0.2)]
	for x: float in [-13.0, -23.5, -34.0, -45.0]:
		west.append(_behind_rim(x, 1.7))
	var east: Array[Vector3] = [Vector3(GATE_HALF - 0.4, DECK - 0.3, GATE_Z - 0.2)]
	for x: float in [13.0, 20.5, 29.0, 37.0]:
		east.append(_behind_rim(x, 1.7))
	_curtain(west, 8.4, 24.5, 9.0, 101.0)
	_curtain(east, 6.6, 30.0, 8.0, 103.0)
	var tw := _behind_rim(-23.5, 2.3)
	_round_tower(Vector3(tw.x, tw.y, tw.z), 13.5, 3.3, 3.0, 5.0, 3, 0.12, 2.4, [[0.62, 1.2], [0.62, 2.3], [0.36, 1.75]])
	var te := _behind_rim(20.5, 2.3)
	_round_tower(Vector3(te.x, te.y, te.z), 10.5, 3.0, 2.8, 5.0, 5, 0.24, 0.4, [[0.55, 1.3], [0.55, 2.1]])
	# The keep, up the rise behind the gate: the thing the bridge was built to reach.
	_round_tower(Vector3(keep.x, land_h(keep.x, keep.y) - 0.6, keep.y), 27.0, 6.6, 5.5, 1.5, 9, 0.3, 4.3,
			[[0.34, 1.35], [0.52, 1.0], [0.58, 2.2], [0.74, 1.5], [0.2, 0.5], [0.82, 0.7]])


# Battlements: a merlon a metre and a half long, then a gap, drawn through the wall's own
# half-metre columns, so their corners are worn off.
static func _merlon(at: float) -> float:
	return 0.95 if fposmod(at, 3.5) < 1.6 else 0.0


func _behind_rim(x: float, back: float) -> Vector3:
	var z := _rim_z(x, -1.0) - back
	return Vector3(x, land_h(x, z) - 0.3, z)


# A wall through a run of points. `breach_at` is the distance along it at which it is broken
# through; over its last `fade` metres it comes down to nothing.
func _curtain(pts: Array[Vector3], height: float, breach_at: float, fade: float, salt: float) -> void:
	var total := 0.0
	for k in pts.size() - 1:
		total += pts[k].distance_to(pts[k + 1])
	var run := 0.0
	for k in pts.size() - 1:
		var from := run
		var crest := func(sv: float) -> float:
			var at := from + sv
			var h := height - 1.6 * smoothstep(6.0, 30.0, at) + 0.55 * nz(at * 0.28, 4.0, salt) + 0.3 * nz(at * 0.9, 7.0, salt)
			# What is left of the battlements, where the wall still stands to its height.
			h += _merlon(at) * smoothstep(3.4, 5.4, absf(at - breach_at)) * (1.0 - smoothstep(total - fade - 6.0, total - fade - 2.0, at)) * (1.0 if nz(at * 0.11, 2.0, salt + 5.0) > -0.25 else 0.0)
			h -= (height - 0.6) * (1.0 - smoothstep(1.2, 3.2, absf(at - breach_at)))
			return h - (height + 1.0) * smoothstep(total - fade, total, at)
		var grown := func(sv: float, y: float) -> float:
			return clampf(0.2 + 0.5 * nz((from + sv) * 0.17, y * 0.2, salt + 1.0) + 0.6 * (1.0 - smoothstep(0.0, 2.6, y)), 0.0, 0.85)
		s.wall(pts[k], pts[k + 1], 1.6, crest, {"base": -2.2, "batter": 0.4, "moss_fn": grown})
		run += pts[k].distance_to(pts[k + 1])


# A round tower with real thickness: an outer face, a top a metre wide, and the inner face
# seen through whatever part of its head has fallen. It starts `sunk` metres under its base,
# so on the brow of a cliff it grows out of the rock. `fallen` is the share of its height
# lost on the broken side, `fallen_at` the bearing of that side. `slits` are dark openings:
# [share of the height, bearing].
func _round_tower(base: Vector3, height: float, r0: float, r1: float, sunk: float, salt: int, fallen: float, fallen_at: float, slits: Array) -> void:
	var sides := 16
	var thick := minf(1.1, r1 * 0.3)
	var tops: Array[float] = []
	for f in sides:
		var broken := smoothstep(0.2, 0.9, 0.5 + 0.5 * cos(TAU * f / sides - fallen_at))
		tops.append(height * (1.0 - fallen * broken) + (_hash(f, salt) - 0.5) * 0.9)
	var radius := func(y: float, f: int) -> float:
		return lerpf(r0, r1, clampf(y / height, 0.0, 1.0)) * (1.0 + (_hash(f * 7 + int(y * 0.4), salt + 3) - 0.5) * 0.05) + 0.6 * pow(clampf(1.0 - y / 4.5, 0.0, 1.0), 1.5)
	var point := func(f: int, y: float, inset: float) -> Vector3:
		var ang := TAU * (f % sides) / sides
		return base + UP * y + Vector3(cos(ang), 0, sin(ang)) * ((radius.call(y, f % sides) as float) - inset)
	var levels := Soup.splits(-sunk, height + 0.6, 0.75)
	var arc := TAU * r0 / sides
	var floor_at := height * (1.0 - fallen) - 4.0
	for f in sides:
		var f1 := f + 1
		var dir := Vector3(cos(TAU * (f + 0.5) / sides), 0, sin(TAU * (f + 0.5) / sides))
		var t0: float = tops[f]
		var t1: float = tops[f1 % sides]
		for k in levels.size() - 1:
			var ya := minf(levels[k], t0)
			var yb := minf(levels[k], t1)
			var yc := minf(levels[k + 1], t1)
			var yd := minf(levels[k + 1], t0)
			if ya >= t0 - 0.001 and yb >= t1 - 0.001:
				break
			var ws: Array = []
			var tones: Array = []
			for q: Array in [[f, ya], [f1, yb], [f1, yc], [f, yd]]:
				var qy: float = q[1]
				var around: float = (q[0] as int) * arc
				ws.append(Vector2(clampf(0.18 + 0.5 * nz(around * 0.2, qy * 0.2, 60.0 + salt) + 0.55 * (1.0 - smoothstep(0.0, 3.0, qy)) + 0.4 * maxf(0.0, nz(around * 0.9, qy * 0.05, 61.0 + salt)), 0.0, 0.85), 0.0))
				var v := 0.97 + 0.15 * nz(around * 0.3, qy * 0.3, 62.0 + salt)
				tones.append(Color(v + 0.02, v, v - 0.02))
			s.quad("wall", point.call(f, ya, 0.0), point.call(f1, yb, 0.0), point.call(f1, yc, 0.0), point.call(f, yd, 0.0), dir,
					{"ws": ws, "tints": tones, "warp": 0.5, "uv": [Vector2(f * arc, -ya), Vector2(f1 * arc, -yb), Vector2(f1 * arc, -yc), Vector2(f * arc, -yd)]})
			# The inner face, down to the floor that is left inside.
			if levels[k + 1] > floor_at:
				var ia := maxf(ya, floor_at)
				var ib := maxf(yb, floor_at)
				var ic := maxf(yc, floor_at)
				var id := maxf(yd, floor_at)
				s.quad("wall", point.call(f, ia, thick), point.call(f1, ib, thick), point.call(f1, ic, thick), point.call(f, id, thick), -dir,
						{"w": Vector2(0.3, 0.0), "warp": 0.5, "tint": Color(0.8, 0.8, 0.8), "uv": [Vector2(f * arc, -ia), Vector2(f1 * arc, -ib), Vector2(f1 * arc, -ic), Vector2(f * arc, -id)]})
		# The top of the wall, grown over.
		s.quad("wall", point.call(f, t0, 0.0), point.call(f1, t1, 0.0), point.call(f1, t1, thick), point.call(f, t0, thick), UP, {"w": Vector2(0.8, 0.0), "warp": 0.5})
		# What is left of the floor inside.
		s.tri("wall", base + UP * floor_at, point.call(f, floor_at, thick), point.call(f1, floor_at, thick), UP, {"w": Vector2(0.85, 0.0), "warp": 0.5, "tint": Color(0.7, 0.72, 0.7)})
	var dark := Color(0.1, 0.11, 0.11, Soup.UNBAKED)
	for slit: Array in slits:
		var y: float = height * (slit[0] as float)
		var ang: float = slit[1]
		var dir := Vector3(cos(ang), 0, sin(ang))
		var tx := Vector3(-sin(ang), 0, cos(ang))
		var c: Vector3 = base + UP * y + dir * (lerpf(r0, r1, y / height) + 0.1)
		s.quad("dressed", c - tx * 0.3, c + tx * 0.3, c + tx * 0.24 + UP * 2.0, c - tx * 0.24 + UP * 2.0, dir, {"occ": false, "warp": 0.5, "tint": dark})


# --- water --------------------------------------------------------------------------------

func _water() -> void:
	# The stream: lying in its channel, clearer at its edges, from one end of the gorge to the
	# other but for the two falls.
	var across := [-2.7, -0.9, 0.9, 2.7]
	var deep := [0.5, 0.86, 0.86, 0.5]
	for i in _xs.size() - 1:
		var x0 := _xs[i]
		var x1 := _xs[i + 1]
		var falling := (x1 > HEAD_X - 1.3 and x0 < HEAD_X + 1.3) or (x1 > LIP_X - 1.3 and x0 < LIP_X + 1.3)
		if falling:
			continue
		for k in across.size() - 1:
			var a := Vector3(x0, bed_y(x0) + 0.42, zc(x0) + across[k])
			var b := Vector3(x1, bed_y(x1) + 0.42, zc(x1) + across[k])
			var c := Vector3(x1, bed_y(x1) + 0.42, zc(x1) + across[k + 1])
			var d := Vector3(x0, bed_y(x0) + 0.42, zc(x0) + across[k + 1])
			# The tile is drawn out along the stream, so its mottling reads as water on the move.
			var uvs: Array = []
			for q: Vector3 in [a, b, c, d]:
				uvs.append(Vector2(q.x * 0.3, q.z - zc(q.x)))
			s.quad("water", a, b, c, d, UP, {"occ": false, "warp": 0.0, "n": UP, "uv": uvs, "alphas": [deep[k], deep[k], deep[k + 1], deep[k + 1]]})
	_fall(HEAD_X - 1.0, bed_y(HEAD_X - 1.3) + 0.45, bed_y(HEAD_X + 1.6) + 0.3, 2.0, 1.25, 1.9)
	_fall(LIP_X - 1.0, bed_y(LIP_X - 1.3) + 0.45, bed_y(LIP_X + 1.6) + 0.3, 2.0, 1.7, 2.3)


# Water going over an edge at x and landing `throw` metres east of it: a sheet of threads that
# widens as it falls, a thinner one in front of it, broken water where it lands, and spray.
func _fall(x: float, y_top: float, y_foot: float, throw: float, half_top: float, half_foot: float) -> void:
	var drop := y_top - y_foot
	var rows := 9
	var cols := 4
	for layer in 2:
		var ahead := 0.25 * layer
		var grid: Array = []
		for r in rows + 1:
			var t := float(r) / rows
			var px := x + ahead + throw * sqrt(t)
			var py := y_top - drop * t
			var half := lerpf(half_top, half_foot, t) * (1.0 - 0.3 * layer)
			var row: Array = []
			for c in cols + 1:
				var u := float(c) / cols * 2.0 - 1.0
				row.append(Vector3(px + 0.25 * (1.0 - u * u), py, zc(px) + u * half + 0.4 * layer))
			grid.append(row)
		for r in rows:
			for c in cols:
				var alphas: Array = []
				var uvs: Array = []
				for corner: Array in [[r, c], [r, c + 1], [r + 1, c + 1], [r + 1, c]]:
					var t := float(corner[0]) / rows
					var u := float(corner[1]) / cols * 2.0 - 1.0
					alphas.append((1.0 - u * u * u * u) * lerpf(1.0, 0.72, t) * (1.0 - 0.3 * layer))
					uvs.append(Vector2(u * lerpf(half_top, half_foot, t) + 3.1 * layer, drop * t + 1.7 * layer))
				s.quad("fall", grid[r][c], grid[r][c + 1], grid[r + 1][c + 1], grid[r + 1][c], Vector3(1, 0.2, 0),
						{"occ": false, "warp": 0.0, "n": (Vector3(1, 0, 0) + UP).normalized(), "tint": Color(1.25, 1.25, 1.25), "alphas": alphas, "uv": uvs})
	# Broken water where it lands, and spray standing over it.
	var land := Vector3(x + throw + 0.4, y_foot + 0.06, zc(x + throw))
	for ring in 2:
		var r0 := 1.5 * ring
		var r1 := 1.5 * (ring + 1) + 0.6
		for k in 10:
			var a0 := TAU * k / 10.0
			var a1 := TAU * (k + 1) / 10.0
			var p := func(r: float, a: float) -> Vector3:
				return land + Vector3(cos(a) * r * 1.2, 0.0, sin(a) * r)
			var inner := 0.85 - 0.35 * ring
			var outer := 0.5 - 0.5 * ring
			s.quad("fall", p.call(r0, a0), p.call(r0, a1), p.call(r1, a1), p.call(r1, a0), UP,
					{"occ": false, "warp": 0.0, "n": UP, "tint": Color(1.2, 1.2, 1.2), "alphas": [inner, inner, outer, outer],
					"uv": [Vector2(a0 * 2.0, r0), Vector2(a1 * 2.0, r0), Vector2(a1 * 2.0, r1), Vector2(a0 * 2.0, r1)]})
	for k in 7:
		var c := land + Vector3(rng.randf_range(-1.0, 2.2), rng.randf_range(0.2, 2.6), rng.randf_range(-2.0, 2.0))
		var size := rng.randf_range(3.0, 5.0)
		var grey := rng.randf_range(0.05, 0.085)
		s.card("glow", c - UP * size * 0.5, Vector3(0, 0, size * 0.5), UP * size, {"tint": Color(grey, grey, grey * 0.97, Soup.UNBAKED)})


# --- stones -------------------------------------------------------------------------------

func _stones() -> void:
	# Boulders along the foot of the cliffs and in the stream, moss on their tops.
	for k in 70:
		var x := rng.randf_range(HEAD_X + 2.0, LIP_X - 1.5)
		var side := 1.0 if rng.randf() < 0.5 else -1.0
		var wf := floor_half(x, side)
		var share := rng.randf_range(0.12, 1.04)
		var big := rng.randf() < 0.16
		var r := rng.randf_range(0.9, 1.7) if big else rng.randf_range(0.3, 0.8)
		if absf(x) < 2.8:
			continue      # not under the bridge itself, where a pier may stand
		var z := zc(x) + side * wf * share
		var radii := Vector3(r * rng.randf_range(0.8, 1.3), r * rng.randf_range(0.55, 0.9), r * rng.randf_range(0.8, 1.3))
		s.lump("rock", Vector3(x, ground_h(x, z) + radii.y * 0.35, z), radii,
				{"w_top": 0.95, "rough": 0.42, "segs": 9 if big else 7, "rings": 6 if big else 4, "xf": Basis.from_euler(Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, rng.randf_range(-0.3, 0.3)))})
	# A few on the high ground, by the road and at the rim.
	for spot: Array in [[4.6, 24.0, 0.8], [-5.2, 28.5, 0.6], [19.0, 0.0, 0.9], [33.0, 0.0, 0.7], [-11.0, 0.0, 1.0]]:
		var x: float = spot[0]
		var z: float = spot[1]
		if z == 0.0:
			z = _rim_z(x, 1.0) + 1.6
		var r: float = spot[2]
		s.lump("rock", Vector3(x, land_h(x, z) + r * 0.25, z), Vector3(r * 1.2, r * 0.75, r), {"w_top": 0.95, "rough": 0.4})


# --- trees and growth ---------------------------------------------------------------------

func _near_trunk(x: float, z: float) -> float:
	var best := 1e9
	for t in _trunks:
		best = minf(best, Vector2(x, z).distance_to(t))
	return best


# A tree: a trunk that bends and thickens into its roots, limbs that reach out and up, and
# sprays of leaves gathered where the limbs end. (The court's tree, standing on this ground.)
func _tree(base: Vector3, height: float, lean: Vector3, crown_r: float, r0: float, cards: int, fine: bool, leaf: String) -> void:
	_trunks.append(Vector2(base.x, base.z))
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
		var mat := leaf
		if leaf == "spray" and k % 2 == 1:
			mat = "spray2"
		s.sprite(mat, c, crown_r * rng.randf_range(0.6, 0.9),
				{"roll": rng.randf() * TAU, "flip": rng.randf() < 0.5, "tint": Color(depth * (1.0 + hue * 0.05), depth, depth * (1.0 - hue * 0.07))})
	for hub in clusters:
		s.occ_spheres.append([hub, crown_r * 0.3])


# A poplar: a straight stem with its leaves held close, in a tall spindle.
func _poplar(base: Vector3, height: float) -> void:
	_trunks.append(Vector2(base.x, base.z))
	var hue := rng.randf_range(-1.0, 1.0)
	var lean := Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5))
	var pts: Array = []
	var radii: Array = []
	for i in 6:
		var t := float(i) / 5.0
		pts.append(base + UP * (height * 0.9 * t - 0.4 * (1.0 - t)) + lean * t * t)
		radii.append(0.3 * lerpf(1.0, 0.25, t) * (1.6 if i == 0 else 1.0))
	s.tube_path("bark", pts, radii, 6, {"rough": 0.18})
	for k in 30:
		var t := rng.randf_range(0.16, 1.0)
		var girth := 1.5 * pow(sin(PI * clampf((t - 0.1) / 0.95, 0.0, 1.0)), 0.7) + 0.3
		var a := rng.randf() * TAU
		var c := base + UP * (height * t) + lean * t * t + Vector3(cos(a), 0, sin(a)) * girth * rng.randf_range(0.2, 0.7)
		var depth := clampf(0.66 + 0.3 * t + 0.2 * Vector3(cos(a), 0.3, sin(a)).dot(s.sun), 0.55, 1.08)
		s.sprite("spray2" if k % 2 == 0 else "spray", c, rng.randf_range(1.9, 2.7),
				{"roll": rng.randf() * TAU, "flip": rng.randf() < 0.5, "tint": Color(depth * (1.0 + hue * 0.04), depth * 1.02, depth * (0.9 - hue * 0.05))})
	for i in 5:
		var t := 0.25 + 0.17 * i
		s.occ_spheres.append([base + UP * (height * t) + lean * t * t, 1.3])


func _bush(c: Vector3, r: float) -> void:
	var hue := rng.randf_range(-1.0, 1.0)
	for k in 6:
		var d := _unit()
		var p := c + Vector3(d.x, absf(d.y) * 0.6, d.z) * r * 0.6
		var depth := clampf(0.62 + 0.4 * absf(d.y) + 0.2 * d.dot(s.sun), 0.5, 1.0)
		s.sprite("spray2" if k % 2 == 0 else "spray", p, r * rng.randf_range(1.3, 1.8),
				{"roll": rng.randf() * TAU, "flip": rng.randf() < 0.5, "tint": Color(depth * (1.0 + hue * 0.04), depth * 0.97, depth * (0.95 - hue * 0.05))})


func _tuft(mat: String, c: Vector3, size: float, tint: Color = Color.WHITE, blades: int = 2) -> void:
	var yaw := rng.randf() * PI
	for k in blades:
		var a := yaw + k * PI / blades + rng.randf_range(-0.2, 0.2)
		var right := Vector3(cos(a), 0, sin(a)) * size * 0.55
		var lean := Vector3(rng.randf_range(-0.12, 0.12), 0, rng.randf_range(-0.12, 0.12)) * size
		s.card(mat, c - UP * 0.05, right, UP * size + lean, {"tint": tint})


func _wood() -> void:
	# The wood on the south side, which the road comes out of. Near the bridge and the rim the
	# trees are made with care; farther back they are masses.
	var placed := 0
	var tries := 0
	while placed < 78 and tries < 5000:
		tries += 1
		var x := rng.randf_range(X0 + 3.0, X1 - 8.0)
		var z := _rim_z(x, 1.0) + rng.randf_range(2.5, 74.0)
		if absf(x - road_x(z)) < 4.4:
			continue
		if Vector2(x, z).distance_to(Vector2(-23.0, _rim_z(-23.0, 1.0) + 1.0)) < 5.5 or Vector2(x, z).distance_to(Vector2(25.0, _rim_z(25.0, 1.0) + 1.4)) < 5.5:
			continue      # two views are taken from the rim here
		if _near_trunk(x, z) < 4.6:
			continue
		placed += 1
		var near := Vector2(x, z).distance_to(Vector2(8.0, 24.0)) < 30.0
		var lean := Vector3(rng.randf_range(-0.9, 0.9), 0, rng.randf_range(-0.9, 0.9))
		var base := Vector3(x, land_h(x, z), z)
		if near:
			_tree(base, rng.randf_range(8.5, 12.0), lean, rng.randf_range(3.6, 4.6), rng.randf_range(0.32, 0.42), 34, true, "spray")
		else:
			_tree(base, rng.randf_range(8.0, 12.5), lean, rng.randf_range(3.6, 4.8), rng.randf_range(0.3, 0.44), 12, false, "mass")
		if rng.randf() < 0.5:
			var bx := x + rng.randf_range(-3.0, 3.0)
			var bz := z + rng.randf_range(0.5, 3.0)
			_bush(Vector3(bx, land_h(bx, bz) + 0.4, bz), rng.randf_range(1.0, 1.6))
	# A tree that frames the first view, leaning out over the rim.
	var fx := -28.5
	var fz := _rim_z(fx, 1.0) + 3.0
	_tree(Vector3(fx, land_h(fx, fz), fz), 9.5, Vector3(2.4, 0, -2.6), 4.2, 0.4, 36, true, "spray")
	# The north side is open ground: a few trees behind the wall, and poplars by the gate.
	placed = 0
	tries = 0
	while placed < 34 and tries < 4000:
		tries += 1
		_seed("north wood/%d" % tries)
		var x := rng.randf_range(X0 + 6.0, X1 - 10.0)
		var z := _rim_z(x, -1.0) - rng.randf_range(8.0, 72.0)
		if road_mask(x, z) > 0.01 or Vector2(x, z).distance_to(keep) < 12.0:
			continue
		if absf(x) < 11.0 and z > -36.0:
			continue
		if _near_trunk(x, z) < 6.0:
			continue
		placed += 1
		# Trees that stand in the open are seen whole, so they are given full crowns.
		var open := Vector2(x, z).distance_to(Vector2(0.0, -30.0)) < 46.0
		var lean := Vector3(rng.randf_range(-0.9, 0.9), 0, rng.randf_range(-0.9, 0.9))
		if open:
			_tree(Vector3(x, land_h(x, z), z), rng.randf_range(8.0, 11.5), lean, rng.randf_range(3.8, 4.8), rng.randf_range(0.32, 0.42), 38, true, "spray")
		else:
			_tree(Vector3(x, land_h(x, z), z), rng.randf_range(8.0, 12.0), lean, rng.randf_range(3.8, 4.8), rng.randf_range(0.3, 0.42), 20, false, "mass")
	# With a layout the poplars by the gate are marks in it, and are planted by _hand_placed.
	if anchors.is_empty():
		for spot: Array in [[9.6, -29.5, 15.0], [12.6, -32.5, 18.0], [-10.4, -30.0, 16.0]]:
			_poplar(Vector3(spot[0], land_h(spot[0], spot[1]), spot[1]), spot[2])


func _growth() -> void:
	# On the ledges: bushes, small trees that lean out, fern and grass, and moss hanging from
	# the lip of each ledge.
	for spot: Array in _ledges:
		var p: Vector3 = spot[0]
		var side: float = spot[1]
		var into := Vector3(0, 0, side)        # toward the rock
		if p.x < HEAD_X - 6.0 or p.x > X1 - 14.0:
			continue
		var roll := rng.randf()
		if roll < 0.11:
			_bush(p + UP * 0.35 + into * 0.3, rng.randf_range(0.7, 1.5))
		elif roll < 0.128 and absf(p.x) > 4.0:
			_tree(p + into * 0.5, rng.randf_range(3.6, 5.6), -into * rng.randf_range(0.8, 1.8) + Vector3(rng.randf_range(-0.6, 0.6), 0, 0), rng.randf_range(1.8, 2.5), 0.16, 12, false, "spray")
		elif roll < 0.25:
			var size := rng.randf_range(0.5, 0.9)
			_tuft("fern" if rng.randf() < 0.45 else "grass", p + into * 0.25, size, Color(0.95, 1.0, 0.92), 2)
		elif roll < 0.32:
			var size := rng.randf_range(1.5, 2.4)
			_drape("mosshang", p - into * 0.32 - UP * (size * 0.5 - 0.12), Vector3(1, 0, 0), -into, size, rng.randf() < 0.5)
	# Along both rims: long grass, and here and there a bush hanging over.
	for spot: Array in _rims:
		var p: Vector3 = spot[0]
		var side: float = spot[1]
		if absf(p.x) < 2.2:
			continue
		for k in 2:
			if rng.randf() < 0.62:
				var q := p + Vector3(rng.randf_range(-0.7, 0.7), 0, side * rng.randf_range(-0.2, 1.4))
				_tuft("grass", Vector3(q.x, p.y - 0.05, q.z), rng.randf_range(0.5, 0.95), Color(0.96, 1.0, 0.9), 2)
		if rng.randf() < 0.07:
			_bush(p + UP * 0.3 + Vector3(0, 0, side * 0.4), rng.randf_range(0.8, 1.4))
	# Fern and grass by the road and under the near trees.
	for k in 260:
		var x := rng.randf_range(-22.0, 40.0)
		var z := _rim_z(x, 1.0) + rng.randf_range(0.6, 16.0)
		if road_mask(x, z) > 0.2:
			continue
		_tuft("fern" if rng.randf() < 0.3 else "grass", Vector3(x, land_h(x, z), z), rng.randf_range(0.45, 0.9), Color(0.96, 1.0, 0.9), 2)
	for k in 150:
		var x := rng.randf_range(-30.0, 26.0)
		var z := _rim_z(x, -1.0) - rng.randf_range(0.5, 12.0)
		if road_mask(x, z) > 0.2 or (absf(x) < GATE_HALF + 0.3 and z < GATE_Z + 2.5 and z > GATE_Z - 2.5):
			continue
		_tuft("grass", Vector3(x, land_h(x, z), z), rng.randf_range(0.4, 0.8), Color(0.96, 1.0, 0.9), 2)
	# On the floor: fern among the stones, grass on the banks.
	for k in 220:
		var x := rng.randf_range(HEAD_X + 3.0, LIP_X - 1.0)
		var side := 1.0 if rng.randf() < 0.5 else -1.0
		var z := zc(x) + side * floor_half(x, side) * rng.randf_range(0.42, 1.05)
		_tuft("fern" if rng.randf() < 0.5 else "grass", Vector3(x, ground_h(x, z), z), rng.randf_range(0.45, 0.85), Color(0.92, 1.0, 0.9), 2)


# --- what lies beyond ---------------------------------------------------------------------

# The far ground: the land as it is, and a valley where the gorge lets out.
func far_h(x: float, z: float) -> float:
	var valley := 34.0 * smoothstep(84.0, 130.0, x) * (1.0 - smoothstep(40.0, 100.0 + 0.4 * maxf(0.0, x - 92.0), absf(z)))
	return land_h(x, z) - valley


func _far_tree(c: Vector3, r: float) -> void:
	var shade := rng.randf_range(0.74, 1.0)
	for k in 4:
		var d := _unit()
		var off := Vector3(d.x * 0.6, 0.45 + absf(d.y) * 0.75, d.z * 0.6) * r
		var lit := s.hand_lit((Vector3(d.x, absf(d.y) + 0.5, d.z)).normalized(), shade)
		s.sprite("mass", c + off, r * rng.randf_range(2.0, 2.7), {"roll": rng.randf() * TAU, "flip": rng.randf() < 0.5, "tint": lit})


func _made(x: float, z: float) -> bool:
	return x > -72.0 and x < 88.0 and absf(z) < 84.0


func _far() -> void:
	# Everything past the made ground, as one coarse sheet of forest roof, sunk a little where
	# it runs in under the edge of what is made.
	var cell := 24.0
	for ix in range(-16, 18):
		for iz in range(-16, 16):
			var x0 := ix * cell
			var x1 := x0 + cell
			var z0 := iz * cell
			var z1 := z0 + cell
			if _made(x0, z0) and _made(x1, z0) and _made(x1, z1) and _made(x0, z1):
				continue
			var pts: Array[Vector3] = []
			var tints: Array = []
			for q: Vector2 in [Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]:
				var sunk := 3.5 if (q.x > -100.0 and q.x < 100.0 and absf(q.y) < 140.0) else 0.0
				pts.append(Vector3(q.x, far_h(q.x, q.y) - sunk, q.y))
				var e := 8.0
				var n := Vector3(far_h(q.x - e, q.y) - far_h(q.x + e, q.y), 2.0 * e, far_h(q.x, q.y - e) - far_h(q.x, q.y + e)).normalized()
				tints.append(s.hand_lit(n, 0.9))
			s.quad("canopy", pts[0], pts[1], pts[2], pts[3], UP, {"occ": false, "warp": 0.0, "n": UP, "tints": tints})
	# Tree crowns as real shapes, so the far wood has a lumpy edge against the haze.
	for k in 1500:
		var x := rng.randf_range(-380.0, 400.0)
		var z := rng.randf_range(-380.0, 380.0)
		if k % 3 == 0:
			x = rng.randf_range(-170.0, 190.0)
			z = rng.randf_range(-190.0, 190.0)
		if x > X0 - 4.0 and x < X1 + 4.0 and absf(z) < 96.0 + 0.5 * maxf(0.0, x - 38.0):
			continue
		if x > 84.0 and absf(z) < 60.0 + 0.4 * (x - 84.0):
			continue      # the valley the gorge lets out into is left to the mist
		_far_tree(Vector3(x, far_h(x, z) - 1.0, z), rng.randf_range(4.0, 7.5))
