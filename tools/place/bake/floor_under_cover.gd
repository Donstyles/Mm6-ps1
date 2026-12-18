## The bake's report line on the floor under cover (place pipeline story 081; ADR-0001 Decision 7 and
## amendment 2026-12-14 (d); ADR-0002 amendment 2026-12-14 (fourth)). An observation for the level
## designer: warnings, never failures. No clamp in the shader holds the floor; this line lets the
## level designer meet it on paper.
##
## Over walkable ground with `s` 0 (a grounded triangle facing up by more than 0.5, as the walkable
## sun split has it), per corner and channel, the darkest display value a full shade patch can draw
## there: the shader draws the corner's light under the texture (`lit = min(tex x light, 1)`, a
## display value) and the full patch scales it by `shadow_keep` in `to_light()`'s space, so
##   `to_display(to_light(min(light x tile_mean, 1)) x shadow_keep)`,
## with `tile_mean` the mean display value of the triangle's tile where it names one and 1 where it
## names none (with no tile, exactly the corner's light times `shadow_keep` in `to_light()`'s space).
## The haze only lightens it, so it is left out. Per room, the darkest corner's lowest channel, in
## 1/255 steps, with the channel and the corner named; a warning where it is under the art bible's
## never-black floor (`never_black_floor`, 20 in 255), naming the room and the value.
##
## A tile's mean is taken once per texture from its image (`tile_means`).
##
## Example:
## [codeblock]
## var means := PlaceFloorUnderCover.tile_means(triangles, problems)
## var floor_line := PlaceFloorUnderCover.measure(mesh, triangles, rooms, shadow_keep, means, knobs.never_black_floor)
## floor_line.report_into(context.report)
## [/codeblock]
class_name PlaceFloorUnderCover
extends RefCounted

## The channels' names, for the lines.
const CHANNELS: Array[String] = ["red", "green", "blue"]
## A display value counts this many steps.
const STEPS: float = 255.0

## The rooms with walkable ground with `s` 0, in room order (-1 first: ground in no room).
var rooms_seen: PackedInt32Array = PackedInt32Array()
## Per room in `rooms_seen`: the darkest channel a full patch draws there, in 1/255 steps.
var darkest: PackedFloat32Array = PackedFloat32Array()
## Per room: that channel's name.
var channel: PackedStringArray = PackedStringArray()
## Per room: the corner where it is drawn.
var at: PackedVector3Array = PackedVector3Array()
## Per room: how many walkable corners with `s` 0 were counted.
var corners_counted: PackedInt32Array = PackedInt32Array()
## How many walkable corners with `s` 0 were left out as buried and never seen (`measure`'s `unseen`).
var unseen_left_out: int = 0
## How many were left out with no light at all.
var unlit_left_out: int = 0
## The report's lines.
var lines: PackedStringArray = PackedStringArray()
## The report's warnings.
var warnings: PackedStringArray = PackedStringArray()


## Measures `mesh` (lit, its builder `triangles` and `rooms`) under the place's `shadow_keep`, with
## `means` the mean display value of each tile path (a tile missing from it takes 1), warning under
## `floor_steps` 1/255 steps. Two kinds of corner are never seen and are left out, counted:
## - a corner whose `unseen` byte is 1: a buried corner the light's fill never reached
##   (`PlaceLightBake.fill_round` `NEVER_FILLED`), inside masonry or under the ground, which keeps
##   its own black light. An empty `unseen` leaves none out.
## - a corner with no light at all (its light 0 in every channel; with `s` 0, its sky part): every
##   sky ray from it was blocked, as for ground run in under paving a few millimetres above it. Counted per
##   room; a room whose every walkable corner with `s` 0 is unlit is warned, since a sealed room
##   with no light would draw black.
static func measure(mesh: BakeMesh, triangles: Array[BuilderTriangle], rooms: Array[RoomInfo],
		shadow_keep: Color, means: Dictionary[String, Color], floor_steps: float,
		unseen: PackedByteArray = PackedByteArray()) -> PlaceFloorUnderCover:
	var out: PlaceFloorUnderCover = new()
	# Per room: the steps of each counted corner (its lowest channel), and the darkest's corner.
	var values: Dictionary[int, PackedFloat64Array] = {}
	var darkest_at: Dictionary[int, int] = {}
	var darkest_low: Dictionary[int, int] = {}
	var darkest_steps: Dictionary[int, float] = {}
	var unlit: Dictionary[int, int] = {}
	var count: int = mini(mesh.corner_share.size(), mesh.corners.size())
	for i: int in count:
		if mesh.corner_share[i] != 0.0:
			continue
		var tri: BuilderTriangle = triangles[mesh.sources[i / 3]]
		# A water surface is no floor: it is lit (story 027's fix) but takes no mover's shadow.
		if tri.is_water() or not PlaceSunSplit.Edges.target(tri, true):
			continue
		if i < unseen.size() and unseen[i] == 1:
			out.unseen_left_out += 1
			continue
		var room: int = tri.room if tri.room >= 0 and tri.room < rooms.size() else -1
		if _unlit(mesh, i):
			out.unlit_left_out += 1
			unlit[room] = unlit.get(room, 0) + 1
			continue
		var display: Color = corner_display(mesh.corner_light(i), shadow_keep, _mean_of(tri, means))
		var low: int = 0
		for c: int in 3:
			if display[c] < display[low]:
				low = c
		var steps: float = display[low] * STEPS
		if not values.has(room):
			values[room] = PackedFloat64Array()
		values[room].append(steps)
		if not darkest_at.has(room) or steps < darkest_steps[room]:
			darkest_at[room] = i
			darkest_low[room] = low
			darkest_steps[room] = steps
	out.lines.append("floor under cover: shadow_keep (%.4f, %.4f, %.4f); never-black floor %s in 255; left out as never seen: %d buried corners, %d corners with no light at all"
			% [shadow_keep.r, shadow_keep.g, shadow_keep.b, _steps(floor_steps), out.unseen_left_out, out.unlit_left_out])
	var keys: Array = values.keys()
	for key: Variant in unlit:
		if not keys.has(key):
			keys.append(key)
	keys.sort()
	if keys.is_empty():
		out.lines.append("floor under cover: no walkable ground with s 0, so no room is measured")
		return out
	for key: Variant in keys:
		var room: int = int(key)
		var room_name: String = String(rooms[room].name) if room >= 0 else "(none)"
		if not values.has(room):
			out.warnings.append("floor under cover: room %s: every one of its %d walkable corners with s 0 has no light at all, so a full shade patch there draws black"
					% [room_name, unlit[room]])
			continue
		var i: int = darkest_at[room]
		var low: int = darkest_low[room]
		var value: float = darkest_steps[room]
		var where: Vector3 = mesh.positions[mesh.corners[i]]
		out.rooms_seen.append(room)
		out.darkest.append(value)
		out.channel.append(CHANNELS[low])
		out.at.append(where)
		out.corners_counted.append(values[room].size())
		out.lines.append("floor under cover: room %s: a full shade patch draws at darkest %.1f in 255 (%s), at (%.2f, %.2f, %.2f); median %.1f; over %d walkable corners with s 0 (%d with no light left out)"
				% [room_name, value, CHANNELS[low], where.x, where.y, where.z, PlaceShadowTones.lower_middle(values[room]),
				values[room].size(), unlit.get(room, 0)])
		if value < floor_steps:
			out.warnings.append("floor under cover: room %s: a full shade patch can draw %.1f in 255 (%s) at (%.2f, %.2f, %.2f), under the never-black floor of %s in 255"
					% [room_name, value, CHANNELS[low], where.x, where.y, where.z, _steps(floor_steps)])
	return out


## The display value a full shade patch draws at a corner of light `light` (linear, as
## `BakeMesh.corner_light` gives it) under `shadow_keep`, with `tile_mean` the tile's mean display
## value (white for none): per channel `to_display(to_light(min(light x tile_mean, 1)) x shadow_keep)`.
static func corner_display(light: Color, shadow_keep: Color, tile_mean: Color) -> Color:
	var out: Color = Color(0, 0, 0, 1)
	for c: int in 3:
		var lit: float = clampf(light[c] * tile_mean[c], 0.0, 1.0)
		out[c] = PlaceSunKeep.to_display(PlaceSunKeep.to_light(lit) * shadow_keep[c])
	return out


## The mean display value of `image`'s pixels, per channel; alpha 1. A compressed image is read from
## a decompressed copy; an empty one gives white.
static func tile_mean_of(image: Image) -> Color:
	if image == null or image.is_empty():
		return Color(1, 1, 1, 1)
	var copy: Image = image.duplicate() as Image
	if copy.is_compressed():
		copy.decompress()
	if copy.get_format() != Image.FORMAT_RGBA8:
		copy.convert(Image.FORMAT_RGBA8)
	var data: PackedByteArray = copy.get_data()
	var pixels: int = copy.get_width() * copy.get_height()
	var sums: Array[int] = [0, 0, 0]
	for p: int in pixels:
		sums[0] += data[p * 4]
		sums[1] += data[p * 4 + 1]
		sums[2] += data[p * 4 + 2]
	var total: float = float(pixels) * STEPS
	return Color(sums[0] / total, sums[1] / total, sums[2] / total, 1.0)


## The mean of every tile `triangles` name, each texture read once from its image. A tile that
## cannot be read adds a line to `problems` and is left out (it takes 1).
static func tile_means(triangles: Array[BuilderTriangle], problems: PackedStringArray) -> Dictionary[String, Color]:
	var out: Dictionary[String, Color] = {}
	var tried: Dictionary[String, bool] = {}
	for tri: BuilderTriangle in triangles:
		if tri.tile.is_empty() or tried.has(tri.tile):
			continue
		tried[tri.tile] = true
		var texture: Texture2D = load(tri.tile) as Texture2D if ResourceLoader.exists(tri.tile) else null
		var image: Image = texture.get_image() if texture != null else null
		if image == null or image.is_empty():
			problems.append("floor under cover: tile %s cannot be read, so its mean is taken as 1" % tri.tile)
			continue
		out[tri.tile] = tile_mean_of(image)
	return out


## Adds the lines and the warnings to `report`; never a failure.
func report_into(report: BakeReport) -> void:
	for line: String in lines:
		report.note(line)
	for line: String in warnings:
		report.warn(line)


# True when corner `i`'s light (sky plus `s` times sun) is 0 in every channel.
static func _unlit(mesh: BakeMesh, i: int) -> bool:
	var light: Color = mesh.corner_light(i)
	return light.r == 0.0 and light.g == 0.0 and light.b == 0.0


# The mean of `tri`'s tile, white for none or one not in `means`.
static func _mean_of(tri: BuilderTriangle, means: Dictionary[String, Color]) -> Color:
	return means.get(tri.tile, Color(1, 1, 1, 1)) if not tri.tile.is_empty() else Color(1, 1, 1, 1)


static func _steps(value: float) -> String:
	return str(int(value)) if value == floorf(value) else "%.1f" % value
