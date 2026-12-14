## The two tones from the bake (ADR-0001 Decision 6 as revised 2026-12-14; ADR-0014's asks (c) and
## (d); ADR-0002 row 12; place pipeline stories 008 and 079). Open ground is a corner of a grounded
## triangle in the open air whose builder triangle faces up by at least 0.9 (normal y).
##
## - `sun_keep`, one per corner (story 079): `PlaceSunKeep.corner_keep` of the corner's sky part and
##   sun part, worked in the shader's light space (`to_light()` of the drawn display value), so a
##   mover's full shadow at that corner draws the corner's own sky part, never darker and within one
##   1/255 step. Written into `BakeMesh.corner_keep` for every corner; the cell and part writers put
##   it in `CUSTOM1` on grounded surfaces.
## - `shadow_keep`, one per place: per channel the median `sun_keep` of open ground in full sun
##   (`s` 1), the lower middle on a tie. It is the place's tone wherever no corner's keep applies:
##   the shade patch, a figure's form term and a mesh without `CUSTOM1`. The report gives
##   `sun_keep`'s range over that ground and counts the grounded corners with a sun part whose full
##   light (sky plus sun) is over 1 in a channel, clamped at light 1 (there the keep is exact only
##   for a texture of 1, and a lighter texture's shadow comes out lighter, never darker).
## - `shade_light`: per channel, the median light of open ground with `s` 0 (the lower middle on a
##   tie).
## A place with no such ground takes `shadow_keep_default` or `shade_light_default` (story 008,
## ruling 1) and a line says so.
##
## It must run after both sun splits (every corner they added has its sky and sun parts) and before
## the haze colour, the cells and the parts.
##
## Example: `var tones := PlaceShadowTones.derive(mesh, triangles, rooms, knobs)`.
class_name PlaceShadowTones
extends RefCounted

## The facing (normal y) open ground has at least.
const OPEN_FACING: float = 0.9

## Per channel, the median `sun_keep` of open ground in full sun; alpha 1.
var shadow_keep: Color = Color(1, 1, 1, 1)
## Per channel, the median light of open ground in shade; alpha 1.
var shade_light: Color = Color(0, 0, 0, 1)
## Per channel, the least and the greatest `sun_keep` of open ground in full sun; alpha 1.
var keep_low: Color = Color(1, 1, 1, 1)
var keep_high: Color = Color(1, 1, 1, 1)
## How many grounded corners with a sun part had a full light over 1 in a channel (clamped).
var clamped: int = 0
## How many open-ground corners in full sun were counted.
var open_samples: int = 0
## How many open-ground corners in shade were counted.
var shade_samples: int = 0
## The report's lines.
var lines: PackedStringArray = PackedStringArray()
## The report's warnings.
var warnings: PackedStringArray = PackedStringArray()


## Returns the tones of `mesh` after its light is baked, for builder `triangles` and `rooms`, and
## fills `mesh.corner_keep`, one `sun_keep` a corner.
static func derive(mesh: BakeMesh, triangles: Array[BuilderTriangle], rooms: Array[RoomInfo],
		knobs: PlaceLightKnobs) -> PlaceShadowTones:
	var tones: PlaceShadowTones = PlaceShadowTones.new()
	var open: Array[PackedFloat64Array] = [PackedFloat64Array(), PackedFloat64Array(), PackedFloat64Array()]
	var shade: Array[PackedFloat64Array] = [PackedFloat64Array(), PackedFloat64Array(), PackedFloat64Array()]
	var count: int = mesh.corner_share.size()
	mesh.corner_keep.resize(count)
	for i: int in count:
		var sky: Color = mesh.corner_sky[i]
		var sun: Color = mesh.corner_sun[i]
		var keep: Color = PlaceSunKeep.corner_keep(sky, sun)
		mesh.corner_keep[i] = keep
		var tri: BuilderTriangle = triangles[mesh.sources[i / 3]]
		if PlaceShaderTable.is_grounded(tri.shader) and _clamps(sky, sun):
			tones.clamped += 1
		if not _open(tri, rooms):
			continue
		var s: float = mesh.corner_share[i]
		if s == 1.0:
			open[0].append(keep.r)
			open[1].append(keep.g)
			open[2].append(keep.b)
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
		var middle: Array[float] = []
		var low: Array[float] = []
		var high: Array[float] = []
		for c: int in 3:
			middle.append(lower_middle(open[c]))
			var sorted: PackedFloat64Array = open[c].duplicate()
			sorted.sort()
			low.append(sorted[0])
			high.append(sorted[sorted.size() - 1])
		tones.shadow_keep = Color(middle[0], middle[1], middle[2], 1.0)
		tones.keep_low = Color(low[0], low[1], low[2], 1.0)
		tones.keep_high = Color(high[0], high[1], high[2], 1.0)
		tones.lines.append("shadow_keep (%.4f, %.4f, %.4f), the median sun_keep of %d open-ground corners in full sun"
				% [middle[0], middle[1], middle[2], tones.open_samples])
		tones.lines.append("sun_keep over open ground in full sun: range (%.4f to %.4f, %.4f to %.4f, %.4f to %.4f)"
				% [low[0], high[0], low[1], high[1], low[2], high[2]])
	tones.lines.append("sun_keep: %d grounded corners clamped at light 1 (their full light over 1 in a channel)" % tones.clamped)
	if tones.shade_samples == 0:
		var dim: float = knobs.shade_light_default
		tones.shade_light = Color(dim, dim, dim, 1.0)
		tones.lines.append("no open ground in shade: shade_light takes the default %.2f" % dim)
	else:
		var shaded: Array[float] = []
		for c: int in 3:
			shaded.append(lower_middle(shade[c]))
		tones.shade_light = Color(shaded[0], shaded[1], shaded[2], 1.0)
		tones.lines.append("shade_light (%.4f, %.4f, %.4f), the median of %d open-ground corners in shade"
				% [shaded[0], shaded[1], shaded[2], tones.shade_samples])
	return tones


## The lower middle of `values` once sorted (the median; of an even count, the lower of the two).
static func lower_middle(values: PackedFloat64Array) -> float:
	var sorted: PackedFloat64Array = values.duplicate()
	sorted.sort()
	return sorted[(sorted.size() - 1) / 2]


# True when a corner with a sun part has a full light (sky plus sun) over 1 in a channel.
static func _clamps(sky: Color, sun: Color) -> bool:
	for c: int in 3:
		if sun[c] > 0.0 and sky[c] + sun[c] > 1.0:
			return true
	return false


# True for a grounded triangle in the open air facing up by at least OPEN_FACING.
static func _open(tri: BuilderTriangle, rooms: Array[RoomInfo]) -> bool:
	if not PlaceShaderTable.is_grounded(tri.shader) or not tri.offsets.is_empty():
		return false
	if tri.room < 0 or tri.room >= rooms.size() or not rooms[tri.room].open_air:
		return false
	return tri.facing().y >= OPEN_FACING
