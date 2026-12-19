## The light cache (place pipeline story 080; ADR-0001 amendment 2026-12-14 (d), "Reuse"): the light
## and both sun splits are reused when a hash of their inputs is unchanged, so moving a placement
## mark does not relight the place.
##
## **The hash.** `inputs_hash` covers what the light reads: every builder triangle (its corners in
## order, room, shader, ground kind, tile, part, corner offsets, solidity, walked only and smoothing
## group; format 3, story 087 ruling 29), each part's style (a mover casts no baked shadow), every
## light knob, the sun's `sun_yaw` and `sun_pitch`, the place's own sun figures when its layout names
## any (story 094, `PlaceSunFigures.named`; a place naming none hashes as it did), and the
## welded and cut mesh the light is baked on. Each split's entry is keyed by that hash and the mesh it
## starts from (`step_key`), so the haze cuts' change to the mesh before the second split is in its
## key too. Same key, same inputs, same output: the reused data is the data a full bake writes.
##
## **The file.** One file a place beside its baked output (`FILE_NAME`, story 080 lead ruling 1),
## written only by the bake, never compared between two bakes and never loaded by the game. It is
## `MAGIC`, `FORMAT` (4 bytes), the body's length (8 bytes) and the body's SHA-256 (32 bytes), then the
## body: `var_to_bytes` of `{"format": FORMAT, "entries": {step: entry}}`, decoded with objects
## refused. The header is checked before the body is decoded, so a damaged file is refused without
## the engine's own decode errors. It is written to a `.tmp` beside it and renamed over, so a bake
## stopped while writing leaves the old file or none. A missing file, an older format or a damaged
## one is a reason in the report and the step runs; the bake never fails on it.
##
## **The visibility table** (story 021 lead ruling 5) is kept here too, under step `visibility`, keyed
## by the hex of `PlaceVisibilityBake.inputs_hash()`: `{"seen_bits": table, "figures": report figures}`.
##
## Example: `var cache := PlaceLightCache.open(out_dir.path_join(PlaceLightCache.FILE_NAME))`.
class_name PlaceLightCache
extends RefCounted

## The cache's own format; a file of another is not read. 7: the bury test's rule changed (story
## 093), and light kept under the rule before it must not be reused. 8: the light's samples hold
## the last fill round's too (story 093 ruling 8).
const FORMAT: int = 8
## The file's name in the place's baked folder.
const FILE_NAME: String = "light_cache.bin"
## The file's first four bytes.
const MAGIC: PackedByteArray = [0x50, 0x4C, 0x43, 0x48]
## The header's length: `MAGIC`, the format, the body's length and its SHA-256.
const HEADER_BYTES: int = 48
## The steps whose output it keeps.
const STEPS: Array[StringName] = [&"light", &"sun_split_walkable", &"sun_split_other", &"visibility"]

## Where the cache is read from and written to; empty for a cache kept in memory only.
var path: String = ""
## Why the file's entries were not read ("" when they were): no file, an older format, damaged.
var refused: String = ""

var _entries: Dictionary = {}
var _changed: bool = false


## Returns the cache at `at_path`, read when it is whole; never fails (see `refused`).
static func open(at_path: String) -> PlaceLightCache:
	var cache: PlaceLightCache = new()
	cache.path = at_path
	if not FileAccess.file_exists(at_path):
		cache.refused = "no light cache at %s" % at_path
		return cache
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(at_path)
	if bytes.is_empty() and FileAccess.get_open_error() != OK:
		cache.refused = "the light cache at %s does not open: %s" % [at_path, error_string(FileAccess.get_open_error())]
		return cache
	var why: PackedStringArray = PackedStringArray()
	var data: Variant = decode(bytes, why)
	if not why.is_empty():
		cache.refused = why[0]
		return cache
	cache.take_data(data)
	return cache


## Returns the file's bytes for `data`: the header (see the class notes), then the body.
static func encode(data: Dictionary) -> PackedByteArray:
	var body: PackedByteArray = var_to_bytes(data)
	var out: PackedByteArray = MAGIC.duplicate()
	var numbers: PackedByteArray = PackedByteArray()
	numbers.resize(12)
	numbers.encode_u32(0, FORMAT)
	numbers.encode_u64(4, body.size())
	out.append_array(numbers)
	out.append_array(_sha256(body))
	out.append_array(body)
	return out


## Returns what `bytes` hold, or null with the reason appended to `why` when they are not a whole
## file of `FORMAT`: too short, not a light cache, another format, a length or hash that does not fit.
static func decode(bytes: PackedByteArray, why: PackedStringArray) -> Variant:
	if bytes.size() < HEADER_BYTES or bytes.slice(0, 4) != MAGIC:
		why.append("the light cache is damaged (not a light cache)")
		return null
	var format: int = bytes.decode_u32(4)
	if format != FORMAT:
		why.append("the light cache is of format %d, not %d" % [format, FORMAT])
		return null
	var length: int = bytes.decode_u64(8)
	if length != bytes.size() - HEADER_BYTES:
		why.append("the light cache is damaged (its length does not fit)")
		return null
	var body: PackedByteArray = bytes.slice(HEADER_BYTES)
	if _sha256(body) != bytes.slice(16, HEADER_BYTES):
		why.append("the light cache is damaged (its hash does not fit)")
		return null
	return bytes_to_var(body)


## Takes the file's contents `data`, setting `refused` when it is not a whole cache of `FORMAT`.
func take_data(data: Variant) -> void:
	_entries = {}
	if not data is Dictionary or not (data as Dictionary).get("entries") is Dictionary:
		refused = "the light cache is damaged"
		return
	var format: Variant = (data as Dictionary).get("format")
	if typeof(format) != TYPE_INT or int(format) != FORMAT:
		refused = "the light cache is of format %s, not %d" % [format, FORMAT]
		return
	refused = ""
	_entries = (data as Dictionary)["entries"]


## Returns what the file holds: `{"format": FORMAT, "entries": ...}`.
func data() -> Dictionary:
	return {"format": FORMAT, "entries": _entries}


## Returns the entry kept for `step` under `key`, or an empty one, with the reason in `why` (an
## empty array to append to) when there is none.
func entry(step: StringName, key: String, why: PackedStringArray) -> Dictionary:
	if not refused.is_empty():
		why.append(refused)
		return {}
	var found: Variant = _entries.get(String(step))
	if not found is Dictionary:
		why.append("no %s entry in the light cache" % step)
		return {}
	if (found as Dictionary).get("key") != key:
		why.append("its inputs changed since the cached %s" % step)
		return {}
	return found


## Keeps `entry` for `step` under `key`, in place of the one before.
func keep(step: StringName, key: String, kept: Dictionary) -> void:
	kept["key"] = key
	_entries[String(step)] = kept
	_changed = true


## Writes the cache to `path` when an entry was kept; returns a line naming a fault, or "".
func save() -> String:
	if not _changed or path.is_empty():
		return ""
	var part: String = path + ".tmp"
	var file: FileAccess = FileAccess.open(part, FileAccess.WRITE)
	if file == null:
		return "cannot write the light cache %s: %s" % [part, error_string(FileAccess.get_open_error())]
	var stored: bool = file.store_buffer(encode(data()))
	file.close()
	if not stored:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(part))
		return "cannot write the light cache %s" % part
	var moved: Error = DirAccess.rename_absolute(ProjectSettings.globalize_path(part), ProjectSettings.globalize_path(path))
	if moved != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(part))
		return "cannot put the light cache in place at %s: %s" % [path, error_string(moved)]
	_changed = false
	return ""


## Returns the SHA-256 hex of the light's inputs (see the class notes). `own_figures` is the place's
## own sun figures as `PlaceSunFigures.named` gives them; empty, the hash is the one before story 094.
static func inputs_hash(triangles: Array[BuilderTriangle], parts: Array[PlacePart], knobs: PlaceLightKnobs,
		sun_yaw: float, sun_pitch: float, mesh: BakeMesh, own_figures: Array = []) -> String:
	var context: HashingContext = HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	_put(context, ("place light cache %d" % FORMAT).to_utf8_buffer())
	var figures: Array = []
	for property: Dictionary in knobs.get_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			figures.append([property["name"], knobs.get(property["name"])])
	figures.append(["sun_yaw", sun_yaw, "sun_pitch", sun_pitch])
	if not own_figures.is_empty():
		figures.append(["the place's own sun figures", own_figures])
	_put(context, var_to_bytes(figures))
	var corners: PackedVector3Array = PackedVector3Array()
	var numbers: PackedInt32Array = PackedInt32Array()
	var offsets: PackedVector2Array = PackedVector2Array()
	var names: PackedStringArray = PackedStringArray()
	for t: BuilderTriangle in triangles:
		corners.append(t.a)
		corners.append(t.b)
		corners.append(t.c)
		numbers.append(t.room)
		numbers.append(t.part)
		numbers.append(1 if t.solid else 0)
		numbers.append(1 if t.walked_only else 0)
		numbers.append(t.smooth_group)
		numbers.append(t.offsets.size())
		offsets.append_array(t.offsets)
		names.append("%s|%s|%s" % [t.shader, t.ground_kind, t.tile_key()])
	for part: PlacePart in parts:
		numbers.append(int(part.style))
	_put(context, corners.to_byte_array())
	_put(context, numbers.to_byte_array())
	_put(context, offsets.to_byte_array())
	_put(context, "\n".join(names).to_utf8_buffer())
	_update_mesh(context, mesh)
	return context.finish().hex_encode()


## Returns the key of a split's entry: the light's inputs hash `inputs` and the mesh it starts from.
static func step_key(inputs: String, mesh: BakeMesh) -> String:
	var context: HashingContext = HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	_put(context, inputs.to_utf8_buffer())
	_update_mesh(context, mesh)
	_put(context, mesh.corner_share.to_byte_array())
	_put(context, mesh.corner_sky.to_byte_array())
	_put(context, mesh.corner_sun.to_byte_array())
	return context.finish().hex_encode()


## Returns the entry of a step that left `mesh` lit by `light`, with `figures` (the step's report
## figures) beside it.
static func entry_of(mesh: BakeMesh, light: PlaceLightBake, figures: Dictionary) -> Dictionary:
	return {"positions": mesh.positions.duplicate(), "corners": mesh.corners.duplicate(),
			"sources": mesh.sources.duplicate(), "share": mesh.corner_share.duplicate(),
			"sky": mesh.corner_sky.duplicate(), "sun": mesh.corner_sun.duplicate(),
			"raw_share": light.raw_share.duplicate(), "raw_sky": light.raw_sky.duplicate(),
			"raw_sun": light.raw_sun.duplicate(), "raw_buried": light.raw_buried.duplicate(),
			"fill_round": light.fill_round.duplicate(), "solid_share": light.solid_share.duplicate(), "samples": light.samples_data(), "figures": figures}


## Puts `entry` back: `mesh` and `light` as the step left them. Returns false, changing nothing,
## when the entry is not whole.
static func take(entry: Dictionary, mesh: BakeMesh, light: PlaceLightBake) -> bool:
	var types: Dictionary = {"positions": TYPE_PACKED_VECTOR3_ARRAY, "corners": TYPE_PACKED_INT32_ARRAY,
			"sources": TYPE_PACKED_INT32_ARRAY, "share": TYPE_PACKED_FLOAT32_ARRAY, "sky": TYPE_PACKED_COLOR_ARRAY,
			"sun": TYPE_PACKED_COLOR_ARRAY, "raw_share": TYPE_PACKED_FLOAT32_ARRAY, "raw_sky": TYPE_PACKED_COLOR_ARRAY,
			"raw_sun": TYPE_PACKED_COLOR_ARRAY, "raw_buried": TYPE_PACKED_BYTE_ARRAY, "fill_round": TYPE_PACKED_BYTE_ARRAY,
			"solid_share": TYPE_PACKED_FLOAT32_ARRAY,
			"samples": TYPE_DICTIONARY, "figures": TYPE_DICTIONARY}
	for field: String in types:
		if typeof(entry.get(field)) != types[field]:
			return false
	var corners: PackedInt32Array = entry["corners"]
	var count: int = corners.size()
	if count % 3 != 0 or (entry["sources"] as PackedInt32Array).size() != count / 3:
		return false
	for field: String in ["share", "sky", "sun", "raw_share", "raw_sky", "raw_sun", "raw_buried", "fill_round", "solid_share"]:
		if (entry[field] as Variant).size() != count:
			return false
	var vertices: int = (entry["positions"] as PackedVector3Array).size()
	for v: int in corners:
		if v < 0 or v >= vertices:
			return false
	if not light.take_samples(entry["samples"]):
		return false
	mesh.positions = (entry["positions"] as PackedVector3Array).duplicate()
	mesh.corners = corners.duplicate()
	mesh.sources = (entry["sources"] as PackedInt32Array).duplicate()
	mesh.corner_share = (entry["share"] as PackedFloat32Array).duplicate()
	mesh.corner_sky = (entry["sky"] as PackedColorArray).duplicate()
	mesh.corner_sun = (entry["sun"] as PackedColorArray).duplicate()
	light.keep_state(mesh, (entry["raw_share"] as PackedFloat32Array).duplicate(),
			(entry["raw_sky"] as PackedColorArray).duplicate(), (entry["raw_sun"] as PackedColorArray).duplicate(),
			(entry["raw_buried"] as PackedByteArray).duplicate(), (entry["fill_round"] as PackedByteArray).duplicate(),
			(entry["solid_share"] as PackedFloat32Array).duplicate())
	return true


static func _update_mesh(context: HashingContext, mesh: BakeMesh) -> void:
	_put(context, mesh.positions.to_byte_array())
	_put(context, mesh.corners.to_byte_array())
	_put(context, mesh.sources.to_byte_array())


static func _sha256(bytes: PackedByteArray) -> PackedByteArray:
	var context: HashingContext = HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	_put(context, bytes)
	return context.finish()


# Adds `bytes` to `context` after its length (an empty array is refused by `update`).
static func _put(context: HashingContext, bytes: PackedByteArray) -> void:
	context.update(var_to_bytes(bytes.size()))
	if not bytes.is_empty():
		context.update(bytes)
