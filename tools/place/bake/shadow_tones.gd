## The two tones from the bake (ADR-0001 Decision 6; ADR-0014's asks (c) and (d); ADR-0002 row 12),
## worked on linear light (story 008, ruling 2). Open ground is a corner of a grounded triangle in
## the open air whose builder triangle faces up by at least 0.9 (normal y).
##
## - `shadow_keep`: per channel, the largest ratio of the light without the sun part to the light
##   with it, over open ground in full sun (`s` 1), rounded up to the next 1/255, so a mover's full
##   shadow is never darker than the baked shadow. The spread of the ratio is reported; over
##   `shadow_spread_warn` it is a warning.
## - `shade_light`: per channel, the median light of open ground with `s` 0 (the lower middle on a
##   tie).
## A place with no such ground takes `shadow_keep_default` or `shade_light_default` (story 008,
## ruling 1) and a line says so.
##
## Example: `var tones := PlaceShadowTones.derive(mesh, triangles, rooms, knobs)`.
class_name PlaceShadowTones
extends RefCounted

## The facing (normal y) open ground has at least.
const OPEN_FACING: float = 0.9

## Per channel, the largest shadow ratio rounded up to 1/255; alpha 1.
var shadow_keep: Color = Color(1, 1, 1, 1)
## Per channel, the median light of open ground in shade; alpha 1.
var shade_light: Color = Color(0, 0, 0, 1)
## The largest per-channel spread of the ratio over open ground in full sun.
var spread: float = 0.0
## How many open-ground corners in full sun were counted.
var open_samples: int = 0
## How many open-ground corners in shade were counted.
var shade_samples: int = 0
## The report's lines.
var lines: PackedStringArray = PackedStringArray()
## The report's warnings.
var warnings: PackedStringArray = PackedStringArray()


## Returns the tones of `mesh` after its light is baked, for builder `triangles` and `rooms`.
static func derive(mesh: BakeMesh, triangles: Array[BuilderTriangle], rooms: Array[RoomInfo],
		knobs: PlaceLightKnobs) -> PlaceShadowTones:
	var tones: PlaceShadowTones = PlaceShadowTones.new()
	var high: Array[float] = [-INF, -INF, -INF]
	var low: Array[float] = [INF, INF, INF]
	var shade: Array[PackedFloat64Array] = [PackedFloat64Array(), PackedFloat64Array(), PackedFloat64Array()]
	for i: int in mesh.corner_share.size():
		var tri: BuilderTriangle = triangles[mesh.sources[i / 3]]
		if not _open(tri, rooms):
			continue
		var s: float = mesh.corner_share[i]
		if s == 1.0:
			var sky: Color = mesh.corner_sky[i]
			var sun: Color = mesh.corner_sun[i]
			var parts: Array[float] = [sky.r, sky.g, sky.b]
			var suns: Array[float] = [sun.r, sun.g, sun.b]
			var counted: bool = false
			for c: int in 3:
				var whole: float = parts[c] + suns[c]
				if whole <= 0.0:
					continue
				var ratio: float = parts[c] / whole
				high[c] = maxf(high[c], ratio)
				low[c] = minf(low[c], ratio)
				counted = true
			if counted:
				tones.open_samples += 1
		elif s == 0.0:
			var light: Color = mesh.corner_light(i)
			shade[0].append(light.r)
			shade[1].append(light.g)
			shade[2].append(light.b)
			tones.shade_samples += 1
	if tones.open_samples == 0:
		var grey: float = knobs.shadow_keep_default
		tones.shadow_keep = Color(grey, grey, grey, 1.0)
		tones.lines.append("no open ground in full sun: shadow_keep takes the default %.2f" % grey)
	else:
		var keep: Array[float] = [1.0, 1.0, 1.0]
		for c: int in 3:
			if high[c] > -INF:
				keep[c] = ceilf(high[c] * 255.0) / 255.0
				tones.spread = maxf(tones.spread, high[c] - low[c])
		tones.shadow_keep = Color(keep[0], keep[1], keep[2], 1.0)
		tones.lines.append("shadow_keep (%.4f, %.4f, %.4f) from %d open-ground corners in full sun; spread %.4f"
				% [keep[0], keep[1], keep[2], tones.open_samples, tones.spread])
		if tones.spread > knobs.shadow_spread_warn:
			tones.warnings.append("shadow_keep: the ratio's spread over open ground is %.4f, over %.2f (shadow_spread_warn)"
					% [tones.spread, knobs.shadow_spread_warn])
	if tones.shade_samples == 0:
		var dim: float = knobs.shade_light_default
		tones.shade_light = Color(dim, dim, dim, 1.0)
		tones.lines.append("no open ground in shade: shade_light takes the default %.2f" % dim)
	else:
		var middle: Array[float] = []
		for c: int in 3:
			shade[c].sort()
			middle.append(shade[c][(shade[c].size() - 1) / 2])
		tones.shade_light = Color(middle[0], middle[1], middle[2], 1.0)
		tones.lines.append("shade_light (%.4f, %.4f, %.4f), the median of %d open-ground corners in shade"
				% [middle[0], middle[1], middle[2], tones.shade_samples])
	return tones


# True for a grounded triangle in the open air facing up by at least OPEN_FACING.
static func _open(tri: BuilderTriangle, rooms: Array[RoomInfo]) -> bool:
	if not PlaceShaderTable.is_grounded(tri.shader) or not tri.offsets.is_empty():
		return false
	if tri.room < 0 or tri.room >= rooms.size() or not rooms[tri.room].open_air:
		return false
	return tri.facing().y >= OPEN_FACING
