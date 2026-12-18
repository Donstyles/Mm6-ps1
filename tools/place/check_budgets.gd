## A place's budgets, counted and judged in one place (ADR-0013 Decisions 5, 6 and 12; place
## pipeline story 039, lead rulings 1 to 6). The ceilings are the knobs of
## `tools/place/data/place_budgets.json`: at most `draw_calls_max` draw calls and `primitives_max`
## primitives in a place's worst view, `held_mb_max` MB held of which `texture_mb_max` MB textures,
## and `load_seconds_max` seconds to load (advisory: a time never blocks, Decision 3). No ceiling is
## typed here.
##
## **Counting.** `frame_counts` reads the engine's own counters after a drawn frame: the whole
## frame's draw calls and primitives (`RenderingServer.get_rendering_info`) and, as their own
## figures, the far picture's viewport's (its sky dome, far layers and landmark far forms). Where
## the engine draws nothing (headless: the counters read 0), `tally` counts what stands to be drawn
## under a node: one draw call a surface of each visible mesh, and its primitives, a ceiling on
## what a view of it can count.
##
## **Judging.** `judge_counts` fails a view over either count naming the place, the eye and the
## count. `judge_memory` fails a place over either memory ceiling naming its largest files. Held
## memory is an estimate (ruling 4): every file the manifest names by its size on disk
## (`manifest_paths`, `file_entries`) plus each texture the place's materials use at width times
## height times 4 bytes times 4/3 for its mipmaps (`texture_entries`, `texture_bytes`). `estimate`
## and the judges are pure: they read no file. Nothing here reports by itself; every judge answers
## lines for its caller to report (`tests/picture/places/culling_same_picture.gd`, run by
## `tools/ci/culling_check.sh`).
##
## Example:
## [codeblock]
## var problems: PackedStringArray = PackedStringArray()
## var budgets: PlaceBudgets = PlaceBudgets.read_file(PlaceBudgets.FILE, problems)
## var counts: Dictionary = PlaceBudgets.frame_counts(far.viewport())   # after a drawn frame
## problems.append_array(budgets.judge_counts("gate_court", eye_text, counts["calls"], eye_text, counts["primitives"]))
## [/codeblock]
class_name PlaceBudgets
extends RefCounted

## The budgets' file (bake and check only; the game never reads it).
const FILE: String = "res://tools/place/data/place_budgets.json"
const SCHEMA: int = 1
## Bytes in a MB as the budgets count it.
const MB: float = 1048576.0
## A held texture's bytes a texel, and its mipmaps' share over the top level (ruling 4).
const TEXEL_BYTES: int = 4
const MIP_NUMERATOR: int = 4
const MIP_DENOMINATOR: int = 3
const _KNOBS: PackedStringArray = ["draw_calls_max", "primitives_max", "held_mb_max", "texture_mb_max",
		"load_seconds_max", "largest_files_named"]

## The most draw calls a frame of a place's worst view may hold.
var draw_calls_max: int = 0
## The most primitives a frame of a place's worst view may hold.
var primitives_max: int = 0
## The most MB a held place may take, its textures included.
var held_mb_max: float = 0.0
## The most MB of that a place's textures may take.
var texture_mb_max: float = 0.0
## The seconds a place's load is compared with (advisory).
var load_seconds_max: float = 0.0
## How many of the largest files a memory failure names.
var largest_files_named: int = 0


## The budgets in the file at `path`; null, with why in `problems`, when it does not read.
static func read_file(path: String, problems: PackedStringArray) -> PlaceBudgets:
	if not FileAccess.file_exists(path):
		problems.append("place_budgets: no file at %s" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_budgets: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	var top: Variant = json.data
	if typeof(top) != TYPE_DICTIONARY or typeof((top as Dictionary).get("knobs")) != TYPE_DICTIONARY:
		problems.append("place_budgets: %s has no 'knobs' object" % path)
		return null
	if int((top as Dictionary).get("schema", 0)) != SCHEMA:
		problems.append("place_budgets: %s is not schema %d" % [path, SCHEMA])
		return null
	return from_dict((top as Dictionary)["knobs"], problems)


## The budgets in `knobs` (the file's `knobs` object); null, with one line a fault in `problems`,
## when a knob is missing, not a number or not above 0.
static func from_dict(knobs: Dictionary, problems: PackedStringArray) -> PlaceBudgets:
	var ok: bool = true
	for knob: String in _KNOBS:
		var value: Variant = knobs.get(knob)
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("place_budgets: '%s' is missing or not a number" % knob)
			ok = false
		elif float(value) <= 0.0:
			problems.append("place_budgets: '%s' must be above 0 (it is %s)" % [knob, value])
			ok = false
	if not ok:
		return null
	var budgets: PlaceBudgets = PlaceBudgets.new()
	budgets.draw_calls_max = int(knobs["draw_calls_max"])
	budgets.primitives_max = int(knobs["primitives_max"])
	budgets.held_mb_max = float(knobs["held_mb_max"])
	budgets.texture_mb_max = float(knobs["texture_mb_max"])
	budgets.load_seconds_max = float(knobs["load_seconds_max"])
	budgets.largest_files_named = int(knobs["largest_files_named"])
	return budgets


# --- counting -------------------------------------------------------------------------------------

## The engine's counters for the frame just drawn: `calls` and `primitives` for the whole frame
## (every viewport, the far picture's included) and `far_calls` and `far_primitives` for
## `far_viewport` alone (0 with none). Read it after `RenderingServer.frame_post_draw`. All 0 where
## the engine draws nothing (headless).
static func frame_counts(far_viewport: Viewport) -> Dictionary:
	var counts: Dictionary = {
		"calls": int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)),
		"primitives": int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)),
		"far_calls": 0,
		"far_primitives": 0,
	}
	if far_viewport != null and is_instance_valid(far_viewport):
		counts["far_calls"] = far_viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,
				Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		counts["far_primitives"] = far_viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,
				Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
	return counts


## What stands to be drawn under `world_root` and `far_root` (either may be null), counted from the
## nodes: one draw call a surface of every visible `MeshInstance3D`, and the surface's primitives.
## The same keys as `frame_counts`; the far root's figures are in the whole's and on their own. A
## ceiling on what any one view counts, for where the engine's counters read 0.
static func tally(world_root: Node, far_root: Node) -> Dictionary:
	var world: Vector2i = _tally_under(world_root, far_root)
	var far: Vector2i = _tally_under(far_root, null)
	return {"calls": world.x + far.x, "primitives": world.y + far.y, "far_calls": far.x, "far_primitives": far.y}


# (draw calls, primitives) of the visible meshes under `root`, the subtree at `skip` left out.
static func _tally_under(root: Node, skip: Node) -> Vector2i:
	var sum: Vector2i = Vector2i.ZERO
	if root == null or root == skip:
		return sum
	var as_3d: Node3D = root as Node3D
	if as_3d != null and not as_3d.visible:
		return sum
	var instance: MeshInstance3D = root as MeshInstance3D
	if instance != null and instance.mesh != null:
		for surface: int in instance.mesh.get_surface_count():
			sum += Vector2i(1, surface_primitives(instance.mesh, surface))
	for child: Node in root.get_children():
		sum += _tally_under(child, skip)
	return sum


## The primitives of surface `surface` of `mesh`: its triangles (index count over 3, or vertex count
## over 3 with no index); for a mesh that is not an `ArrayMesh`, from its surface arrays.
static func surface_primitives(mesh: Mesh, surface: int) -> int:
	var array_mesh: ArrayMesh = mesh as ArrayMesh
	if array_mesh != null:
		var indices: int = array_mesh.surface_get_array_index_len(surface)
		return (indices if indices > 0 else array_mesh.surface_get_array_len(surface)) / 3
	var arrays: Array = mesh.surface_get_arrays(surface)
	if arrays.size() <= Mesh.ARRAY_INDEX:
		return 0
	if arrays[Mesh.ARRAY_INDEX] != null:
		return (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3 if arrays[Mesh.ARRAY_VERTEX] != null else 0


## One line a count over its ceiling, naming `place`, the eye (`calls_eye` for the view with the
## most draw calls, `primitives_eye` for the one with the most primitives; each the eye's position
## as text) and the count; empty when the worst view is within both.
func judge_counts(place: String, calls_eye: String, calls: int, primitives_eye: String, primitives: int) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	if calls > draw_calls_max:
		lines.append("%s: eye %s draws %d draw calls, over %d" % [place, calls_eye, calls, draw_calls_max])
	if primitives > primitives_max:
		lines.append("%s: eye %s draws %d primitives, over %d" % [place, primitives_eye, primitives, primitives_max])
	return lines


# --- held memory ----------------------------------------------------------------------------------

## The bytes a held texture of `width` by `height` texels takes: 4 bytes a texel and a third more
## for its mipmaps, rounded up (ruling 4). 128 by 128 is 87,382.
static func texture_bytes(width: int, height: int) -> int:
	var top: int = maxi(width, 0) * maxi(height, 0) * TEXEL_BYTES * MIP_NUMERATOR
	return (top + MIP_DENOMINATOR - 1) / MIP_DENOMINATOR


## One entry of the memory estimate: a file or a texture, its bytes, and whether it is a texture.
static func entry(path: String, bytes: int, texture: bool = false) -> Dictionary:
	return {"path": path, "bytes": bytes, "texture": texture}


## Every file `manifest` names, once each, in the manifest's order: `manifest_path` itself, each
## cell's scene, collision chunks and navigation meshes, the sky and the far scene. Reads no file.
static func manifest_paths(manifest: PlaceManifest, manifest_path: String) -> PackedStringArray:
	var paths: PackedStringArray = PackedStringArray()
	var wanted: PackedStringArray = PackedStringArray([manifest_path])
	if manifest != null:
		for cell: PlaceCell in manifest.cells:
			if cell == null:
				continue
			wanted.append(cell.scene_path)
			for chunk: CellChunk in cell.chunks:
				if chunk != null:
					wanted.append(chunk.path)
			wanted.append_array(cell.nav_paths)
		wanted.append(manifest.sky_path)
		wanted.append(manifest.far_path)
	for path: String in wanted:
		if path != "" and not paths.has(path):
			paths.append(path)
	return paths


## An entry a path of `paths` with its size on disk; a path that does not open goes to `problems`
## and counts 0. File reads: for the check, never for a unit test.
static func file_entries(paths: PackedStringArray, problems: PackedStringArray) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for path: String in paths:
		var file: FileAccess = FileAccess.open(path, FileAccess.READ)
		if file == null:
			problems.append("place_budgets: %s does not open (%s)" % [path, error_string(FileAccess.get_open_error())])
			entries.append(entry(path, 0))
			continue
		entries.append(entry(path, file.get_length()))
		file.close()
	return entries


## A texture entry for each `Texture2D` a material of a mesh under `root` holds, once each: the
## material override, the surface overrides and the mesh's own surface materials, every property of
## each (a shader's parameters among them). Its path is the texture's resource path, or its size as
## text for one made in memory; its bytes are `texture_bytes` of its size. A viewport's picture is
## left out (it is no texture of the place's).
static func texture_entries(root: Node) -> Array[Dictionary]:
	var seen: Dictionary = {}
	var entries: Array[Dictionary] = []
	_textures_under(root, seen, entries)
	return entries


static func _textures_under(node: Node, seen: Dictionary, entries: Array[Dictionary]) -> void:
	if node == null:
		return
	var instance: MeshInstance3D = node as MeshInstance3D
	if instance != null:
		_material_textures(instance.material_override, seen, entries)
		if instance.mesh != null:
			for surface: int in instance.mesh.get_surface_count():
				_material_textures(instance.get_surface_override_material(surface), seen, entries)
				_material_textures(instance.mesh.surface_get_material(surface), seen, entries)
	for child: Node in node.get_children():
		_textures_under(child, seen, entries)


static func _material_textures(material: Material, seen: Dictionary, entries: Array[Dictionary]) -> void:
	if material == null or seen.has(material):
		return
	seen[material] = true
	for property: Dictionary in material.get_property_list():
		if int(property["type"]) != TYPE_OBJECT:
			continue
		var texture: Texture2D = material.get(property["name"]) as Texture2D
		if texture == null or texture is ViewportTexture or seen.has(texture):
			continue
		seen[texture] = true
		var size_text: String = "%d by %d" % [texture.get_width(), texture.get_height()]
		var path: String = texture.resource_path if texture.resource_path != "" else "a texture made in memory"
		entries.append(entry("%s (texture, %s)" % [path, size_text], texture_bytes(texture.get_width(), texture.get_height()), true))


## The estimate over `entries` (each as `entry` makes it): `held_bytes` (all of them),
## `texture_bytes` (the textures alone) and `largest` (the `largest_files_named` largest entries,
## largest first, ties in the order given). Pure.
func estimate(entries: Array[Dictionary]) -> Dictionary:
	var held: int = 0
	var textures: int = 0
	var sorted: Array[Dictionary] = []
	for item: Dictionary in entries:
		held += int(item["bytes"])
		if bool(item.get("texture", false)):
			textures += int(item["bytes"])
		var at: int = sorted.size()
		while at > 0 and int(sorted[at - 1]["bytes"]) < int(item["bytes"]):
			at -= 1
		sorted.insert(at, item)
	return {"held_bytes": held, "texture_bytes": textures, "largest": sorted.slice(0, largest_files_named)}


## One line a memory ceiling `entries` pass, naming `place`, the MB held against the ceiling and the
## largest files with their MB; empty when the place is within both. Pure.
func judge_memory(place: String, entries: Array[Dictionary]) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	var sums: Dictionary = estimate(entries)
	var names: PackedStringArray = PackedStringArray()
	for item: Dictionary in sums["largest"]:
		names.append("%s (%.1f MB)" % [item["path"], int(item["bytes"]) / MB])
	if int(sums["held_bytes"]) > int(held_mb_max * MB):
		lines.append("%s: holds an estimated %.1f MB, over %d MB; the largest files: %s" % [place,
				int(sums["held_bytes"]) / MB, int(held_mb_max), ", ".join(names)])
	if int(sums["texture_bytes"]) > int(texture_mb_max * MB):
		lines.append("%s: holds an estimated %.1f MB of textures, over %d MB; the largest files: %s" % [place,
				int(sums["texture_bytes"]) / MB, int(texture_mb_max), ", ".join(names)])
	return lines


# --- the report -----------------------------------------------------------------------------------

## The advisory line for a load of `seconds` (ruling 5): "advisory: N s against 5 s", and whether it
## is within. Never a failure.
func load_line(seconds: float) -> String:
	return "advisory: %.2f s against %s s (%s)" % [seconds, String.num(load_seconds_max).trim_suffix(".0"),
			"within" if seconds <= load_seconds_max else "over; a time never blocks"]


## A place's line of the budgets table (ruling 6). `worst` holds `calls`, `calls_eye`, `primitives`,
## `primitives_eye`, `far_calls` and `far_primitives` (the far picture's most over the eyes);
## `entries` is the memory estimate's list and `load_seconds` the timed load.
func report_line(place: String, worst: Dictionary, entries: Array[Dictionary], load_seconds: float) -> String:
	var sums: Dictionary = estimate(entries)
	return "%s | worst draw calls %d of %d at eye %s | worst primitives %d of %d at eye %s | far scene %d draw calls, %d primitives | held %.1f of %d MB | textures %.1f of %d MB | load %s" % [
			place, int(worst["calls"]), draw_calls_max, worst["calls_eye"], int(worst["primitives"]), primitives_max,
			worst["primitives_eye"], int(worst["far_calls"]), int(worst["far_primitives"]),
			int(sums["held_bytes"]) / MB, int(held_mb_max), int(sums["texture_bytes"]) / MB, int(texture_mb_max),
			load_line(load_seconds)]
