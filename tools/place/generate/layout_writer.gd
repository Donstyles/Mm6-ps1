## Writes a generator's wanted items into a place's layout (place pipeline story 056). It is a
## layout's first writer, then add-only; it never runs inside the bake, which never writes a layout
## (ADR-0001 Decisions 1 and 10).
##
## **No layout.** A `PlaceLayoutRoot` scene is built with every wanted item, in the order given,
## and saved. Each mark that needs an id gets one from `PlaceIdList.new_placement_id` on the mark's
## name (so `<place>/<kind>/<name>`), listed `live` in `ids.txt`.
##
## **A layout exists.** Add-only. A node the layout already has by name is left exactly as it is,
## and so is a knob. An item whose id is `retired` in `ids.txt` is not added again. An item whose id
## is live on a mark of another name (the owner renamed the mark) is not added again. Everything
## else wanted and missing is added under the root. When nothing is missing no file is touched.
## After the save the layout is read back, and if any mark, line or knob the owner had reads
## differently the old bytes are put back and the write fails.
##
## **How a deleted mark is known** (ruling 4). `ids.txt` has three fields and no note column, so
## the name-to-id pairing is kept in a sidecar beside it, `generated.txt` (`sidecar_path`): one line
## per generated mark that carries an id, `<mark name> <id>`. A wanted mark with no node of its name
## is looked up there, and its id's status in `ids.txt` says whether the owner retired it. Lines,
## knobs and marks without an id have no id to retire: one that is deleted is added again.
##
## **Same bytes** (ruling 5). Nodes and knobs are written in the order given; nothing reads the
## clock. The engine gives each sub-resource, each external resource and each node a random id
## when it saves (`scene_unique_id`, `ExtResource` ids, `unique_id=`); here every one is set from
## a hash of the place name and the thing's own name or path. An id the layout already had is kept.
##
## Generated marks carry the note `generated` (ruling 3).
##
## Example:
## ```
## var result := PlaceLayoutWriter.write("mill_town", layout_path, ids_path, items, 1709)
## if not result.problems.is_empty(): ...
## ```
class_name PlaceLayoutWriter
extends RefCounted

## The note every generated mark carries.
const GENERATED_NOTE: String = "generated"
## The sidecar's file name, beside `ids.txt`.
const SIDECAR_NAME: String = "generated.txt"
## The root node's name in a new layout.
const ROOT_NAME: String = "layout"
## How many hash characters end a generated resource id, as the engine's own ids have.
const ID_CHARS: int = 5

## What one `write` did.
class Result:
	extends RefCounted
	## One line for each fault; when not empty nothing was written.
	var problems: PackedStringArray = PackedStringArray()
	## True when the layout file was written.
	var wrote: bool = false
	## The names added, in the order given.
	var added: Array[StringName] = []
	## The names left as the layout has them (a node or knob of that name, or a renamed mark).
	var kept: Array[StringName] = []
	## The names not added because their id is retired.
	var retired: Array[StringName] = []


## Returns the sidecar's path for the ids list at `ids_path`.
static func sidecar_path(ids_path: String) -> String:
	return ids_path.get_base_dir().path_join(SIDECAR_NAME)


## Writes `items` into the layout at `layout_path` for place `place_name`, with its ids in
## `ids_path`: builds the layout when there is none (with `place_seed` on its root), else adds only
## what is wanted and missing. Returns what was added, kept and left retired; any fault is a line
## in `problems` and leaves every file as it was.
static func write(place_name: String, layout_path: String, ids_path: String,
		items: Array[PlaceLayoutItem], place_seed: int = 0) -> Result:
	var result: Result = Result.new()
	var name_fault: String = PlaceIdList.place_name_fault(place_name)
	if not name_fault.is_empty():
		result.problems.append(name_fault)
	_check_items(items, result.problems)
	var listed: Array[IdEntry] = []
	var ids_text: String = ""
	if FileAccess.file_exists(ids_path):
		ids_text = FileAccess.get_file_as_string(ids_path)
		listed = PlaceIdList.parse(ids_text, ids_path, result.problems)
	var pairs_path: String = sidecar_path(ids_path)
	var pairs_text: String = ""
	if FileAccess.file_exists(pairs_path):
		pairs_text = FileAccess.get_file_as_string(pairs_path)
	var pairs: Dictionary[StringName, String] = _parse_pairs(pairs_text, pairs_path, result.problems)
	if not result.problems.is_empty():
		return result

	var old_text: String = ""
	var root: PlaceLayoutRoot = null
	var before: PlaceLayout = null
	if FileAccess.file_exists(layout_path):
		old_text = FileAccess.get_file_as_string(layout_path)
		root = _open(layout_path, place_name, result.problems)
		if root == null:
			return result
		before = PlaceLayout.from_root(root, layout_path)
		if not before.errors().is_empty():
			result.problems.append_array(before.errors())
			root.free()
			return result
	else:
		root = PlaceLayoutRoot.new()
		root.name = ROOT_NAME
		root.place_name = StringName(place_name)
		root.place_seed = place_seed

	var knobs_before: Dictionary[StringName, Vector3] = _knob_rows(root)
	var new_ids: PackedStringArray = PackedStringArray()
	var new_pairs: PackedStringArray = PackedStringArray()
	_add_missing(root, place_name, items, listed, pairs, new_ids, new_pairs, result)
	if not result.problems.is_empty() or (before != null and result.added.is_empty()):
		root.free()
		return result

	var fault: String = _save(root, layout_path, old_text, place_name)
	root.free()
	if fault.is_empty() and before != null:
		fault = _changed(before, PlaceLayout.read(layout_path), knobs_before, _knobs_at(layout_path))
	if not fault.is_empty():
		result.problems.append("%s: %s" % [layout_path, fault])
		if not old_text.is_empty():
			_store(layout_path, old_text)
		return result
	result.wrote = true
	if not new_ids.is_empty() and not _store(ids_path, _appended(ids_text, new_ids)):
		result.problems.append("%s: cannot be written" % ids_path)
	if not new_pairs.is_empty() and not _store(pairs_path, _appended(pairs_text, new_pairs)):
		result.problems.append("%s: cannot be written" % pairs_path)
	return result


# --- deciding ------------------------------------------------------------------------------------

## Adds to `problems` one line for each item whose name cannot be a node's or a sidecar field, or
## is wanted twice.
static func _check_items(items: Array[PlaceLayoutItem], problems: PackedStringArray) -> void:
	var seen_nodes: Dictionary[StringName, bool] = {}
	var seen_knobs: Dictionary[StringName, bool] = {}
	for item: PlaceLayoutItem in items:
		if item == null:
			problems.append("an empty wanted item")
			continue
		var text: String = String(item.name)
		if text.is_empty() or not _plain(text):
			problems.append("wanted item '%s': a name is lower-case a-z, 0-9 and _" % text)
			continue
		var seen: Dictionary[StringName, bool] = seen_knobs if item.what == PlaceLayoutItem.What.KNOB else seen_nodes
		if seen.has(item.name):
			problems.append("wanted item '%s' is wanted twice" % text)
		seen[item.name] = true
		if item.what == PlaceLayoutItem.What.LINE and item.points.size() < 2:
			problems.append("wanted line '%s' has fewer than two points" % text)


## True when `text` holds only lower-case `a-z`, `0-9` and `_`.
static func _plain(text: String) -> bool:
	for i: int in text.length():
		var code: int = text.unicode_at(i)
		if not ((code >= 97 and code <= 122) or (code >= 48 and code <= 57) or code == 95):
			return false
	return true


## Adds each wanted and missing item under `root`, in order; fills `result`, the new `ids.txt`
## lines and the new sidecar lines. `listed` grows by each new id so the next one sees it.
static func _add_missing(root: PlaceLayoutRoot, place_name: String, items: Array[PlaceLayoutItem],
		listed: Array[IdEntry], pairs: Dictionary[StringName, String], new_ids: PackedStringArray,
		new_pairs: PackedStringArray, result: Result) -> void:
	var node_names: Dictionary[StringName, bool] = {}
	var ids_on_marks: Dictionary[String, bool] = {}
	for node: Node in _owned(root):
		node_names[node.name] = true
		if node is PlaceMark and not (node as PlaceMark).id.is_empty():
			ids_on_marks[(node as PlaceMark).id] = true
	var knob_names: Dictionary[StringName, bool] = {}
	for knob: PlaceKnob in root.knobs:
		if knob != null:
			knob_names[knob.name] = true
	var status: Dictionary[String, StringName] = {}
	for entry: IdEntry in listed:
		status[entry.id] = entry.status

	for item: PlaceLayoutItem in items:
		if item.what == PlaceLayoutItem.What.KNOB:
			if knob_names.has(item.name):
				result.kept.append(item.name)
				continue
			var knob: PlaceKnob = PlaceKnob.new()
			knob.name = item.name
			knob.value = item.value
			knob.min_value = item.min_value
			knob.max_value = item.max_value
			knob.set_scene_unique_id("Resource_" + _short("%s|knob|%s" % [place_name, item.name]))
			root.knobs.append(knob)
			result.added.append(item.name)
			continue
		if node_names.has(item.name):
			result.kept.append(item.name)
			continue
		if item.what == PlaceLayoutItem.What.LINE:
			var drawn: PlaceLine = PlaceLine.new()
			drawn.name = item.name
			drawn.curve = Curve3D.new()
			drawn.curve.set_scene_unique_id("Curve3D_" + _short("%s|line|%s" % [place_name, item.name]))
			for point: Vector3 in item.points:
				drawn.curve.add_point(point)
			_adopt(root, drawn)
			result.added.append(item.name)
			continue
		var id: String = ""
		if item.needs_id:
			id = pairs.get(item.name, "")
			if not id.is_empty() and status.get(id, &"") == PlaceIdList.RETIRED:
				result.retired.append(item.name)
				continue
			if not id.is_empty() and ids_on_marks.has(id):
				result.kept.append(item.name)
				continue
			if id.is_empty():
				id = PlaceIdList.new_placement_id(place_name, item.kind, String(item.name), listed,
						result.problems)
				if id.is_empty():
					continue
				new_pairs.append("%s %s" % [item.name, id])
			if not status.has(id):
				var entry: IdEntry = IdEntry.new()
				entry.id = id
				entry.status = PlaceIdList.LIVE
				entry.kind = item.kind
				listed.append(entry)
				status[id] = entry.status
				new_ids.append(PlaceIdList.line_for(entry))
			ids_on_marks[id] = true
		var mark: PlaceMark = PlaceMark.make(item.name, item.role)
		mark.id = id
		mark.kind = item.kind
		mark.settings = item.settings.duplicate(true)
		mark.note = GENERATED_NOTE if item.words.is_empty() else "%s: %s" % [GENERATED_NOTE, item.words]
		mark.transform = item.transform
		_adopt(root, mark)
		result.added.append(item.name)


static func _adopt(root: Node, node: Node) -> void:
	root.add_child(node)
	node.owner = root


## Every node under `root` that the root owns, in tree order.
static func _owned(root: Node) -> Array[Node]:
	var out: Array[Node] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node != root:
			out.append(node)
		var children: Array[Node] = node.get_children()
		for i: int in range(children.size() - 1, -1, -1):
			if children[i].owner == root:
				stack.append(children[i])
	return out


## Returns one line for the first thing `before` had that `after` reads differently, or `""`.
static func _changed(before: PlaceLayout, after: PlaceLayout, knobs_before: Dictionary[StringName, Vector3],
		knobs_after: Dictionary[StringName, Vector3]) -> String:
	for knob_name: StringName in knobs_before:
		if not knobs_after.has(knob_name) or knobs_after[knob_name] != knobs_before[knob_name]:
			return "knob '%s' would change; the layout is left as it was" % knob_name
	if not after.errors().is_empty():
		return "the written layout does not read: %s" % "; ".join(after.errors())
	var rows: Dictionary[StringName, PlaceLayout.MarkRow] = {}
	for row: PlaceLayout.MarkRow in after.marks():
		rows[row.name] = row
	for was: PlaceLayout.MarkRow in before.marks():
		var now: PlaceLayout.MarkRow = rows.get(was.name)
		if now == null or now.path != was.path or now.role != was.role or now.id != was.id \
				or now.kind != was.kind or now.settings != was.settings or now.note != was.note \
				or now.snap != was.snap or now.transform != was.transform or now.meta != was.meta:
			return "mark '%s' would change; the layout is left as it was" % was.name
	var lines_now: Array[StringName] = after.line_names()
	for line_name: StringName in before.line_names():
		if not lines_now.has(line_name) or after.line(line_name) != before.line(line_name) \
				or after.line_meta(line_name) != before.line_meta(line_name):
			return "line '%s' would change; the layout is left as it was" % line_name
	return ""


## Each knob on `root` by name: its value, least and most.
static func _knob_rows(root: PlaceLayoutRoot) -> Dictionary[StringName, Vector3]:
	var out: Dictionary[StringName, Vector3] = {}
	for knob: PlaceKnob in root.knobs:
		if knob != null:
			out[knob.name] = Vector3(knob.value, knob.min_value, knob.max_value)
	return out


## The knobs of the layout saved at `path`, read fresh from disk; none when it does not load.
static func _knobs_at(path: String) -> Dictionary[StringName, Vector3]:
	var pack: PackedScene = ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	var node: Node = pack.instantiate() if pack != null else null
	var out: Dictionary[StringName, Vector3] = {}
	if node is PlaceLayoutRoot:
		out = _knob_rows(node as PlaceLayoutRoot)
	if node != null:
		node.free()
	return out


# --- files ---------------------------------------------------------------------------------------

## Loads the layout at `path` fresh from disk and instances it; null with a line in `problems`
## when it is not place `place_name`'s layout.
static func _open(path: String, place_name: String, problems: PackedStringArray) -> PlaceLayoutRoot:
	var pack: PackedScene = ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	var node: Node = pack.instantiate() if pack != null else null
	var root: PlaceLayoutRoot = node as PlaceLayoutRoot
	if root == null:
		problems.append("%s: the root is not a PlaceLayoutRoot" % path)
		if node != null:
			node.free()
		return null
	if String(root.place_name) != place_name:
		problems.append("%s: the layout is place '%s', not '%s'" % [path, root.place_name, place_name])
		root.free()
		return null
	return root


## Packs `root`, saves it at `path` and sets every engine-made id from a hash (`_settle`). Returns
## `""`, or why it could not.
static func _save(root: Node, path: String, old_text: String, place_name: String) -> String:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var pack: PackedScene = PackedScene.new()
	if pack.pack(root) != OK:
		return "the layout cannot be packed"
	if ResourceSaver.save(pack, path) != OK:
		return "the layout cannot be saved"
	if not _store(path, _settle(FileAccess.get_file_as_string(path), old_text, place_name)):
		return "the layout cannot be written"
	return ""


## Returns the saved scene `text` with each id the engine drew at random set from a hash instead:
## an external resource's from its path, a node's `unique_id` from its parent and name, the
## scene's `uid` (when the engine wrote one) from the place name. An id `old_text` (the layout
## before, `""` for none) had for the same path or node is kept, and so is its first line.
static func _settle(text: String, old_text: String, place_name: String) -> String:
	var old_ext: Dictionary[String, String] = {}
	var old_nodes: Dictionary[String, String] = {}
	var used_ext: Dictionary[String, bool] = {}
	var used_nodes: Dictionary[String, bool] = {}
	var old_lines: PackedStringArray = old_text.split("\n")
	for line_text: String in old_lines:
		if line_text.begins_with("[ext_resource "):
			old_ext[_attr(line_text, "path")] = _attr(line_text, "id")
			used_ext[_attr(line_text, "id")] = true
		elif line_text.begins_with("[node ") and not _bare(line_text, "unique_id").is_empty():
			old_nodes[_node_key(line_text)] = _bare(line_text, "unique_id")
			used_nodes[_bare(line_text, "unique_id")] = true

	var lines: PackedStringArray = text.split("\n")
	var renamed: Dictionary[String, String] = {}
	var count: int = 0
	for i: int in lines.size():
		var line_text: String = lines[i]
		if i == 0 and line_text.begins_with("[gd_scene "):
			if not old_text.is_empty():
				lines[i] = old_lines[0]
			elif not _attr(line_text, "uid").is_empty():
				var uid: int = StableHash.fnv1a64(("%s|scene" % place_name).to_utf8_buffer()) & 0x7FFFFFFFFFFFFFFF
				lines[i] = line_text.replace('uid="%s"' % _attr(line_text, "uid"), 'uid="%s"' % ResourceUID.id_to_text(uid))
		elif line_text.begins_with("[ext_resource "):
			count += 1
			var res_path: String = _attr(line_text, "path")
			var was: String = _attr(line_text, "id")
			var want: String = old_ext.get(res_path, "")
			var salt: int = 0
			while want.is_empty() or (used_ext.has(want) and old_ext.get(res_path, "") != want):
				want = "%d_%s" % [count, _short("%s|%s|%d" % [place_name, res_path, salt])]
				salt += 1
			used_ext[want] = true
			renamed[was] = want
			lines[i] = line_text.replace('id="%s"' % was, 'id="%s"' % want)
		elif line_text.begins_with("[node ") and not _bare(line_text, "unique_id").is_empty():
			var key: String = _node_key(line_text)
			var want_id: String = old_nodes.get(key, "")
			var bump: int = 0
			while want_id.is_empty() or (used_nodes.has(want_id) and old_nodes.get(key, "") != want_id):
				want_id = str(1 + (StableHash.fnv1a64(("%s|%s|%d" % [place_name, key, bump]).to_utf8_buffer()) & 0x7FFFFFFE))
				bump += 1
			used_nodes[want_id] = true
			lines[i] = line_text.replace("unique_id=%s" % _bare(line_text, "unique_id"), "unique_id=%s" % want_id)
	var out: String = "\n".join(lines)
	# Two passes, so an id renamed to another's old id is not renamed twice.
	for was: String in renamed:
		out = out.replace('ExtResource("%s")' % was, 'ExtResource("\u0001%s")' % renamed[was])
	return out.replace('ExtResource("\u0001', 'ExtResource("')


## The quoted value of ` key="..."` in a scene file's bracket line, `""` when absent.
static func _attr(line_text: String, key: String) -> String:
	var at: int = line_text.find(' %s="' % key)
	if at < 0:
		return ""
	var from: int = at + key.length() + 3
	var to: int = line_text.find('"', from)
	return line_text.substr(from, to - from) if to >= 0 else ""


## The unquoted value of ` key=...` in a scene file's bracket line, `""` when absent.
static func _bare(line_text: String, key: String) -> String:
	var at: int = line_text.find(" %s=" % key)
	if at < 0:
		return ""
	var from: int = at + key.length() + 2
	var to: int = from
	while to < line_text.length() and line_text[to] != " " and line_text[to] != "]":
		to += 1
	return line_text.substr(from, to - from)


## A node line's parent and name, which no two nodes of a scene share.
static func _node_key(line_text: String) -> String:
	return "%s/%s" % [_attr(line_text, "parent"), _attr(line_text, "name")]


## `ID_CHARS` characters of `text`'s hash, in `0-9` and `a-v`.
static func _short(text: String) -> String:
	var bits: int = StableHash.fnv1a64(text.to_utf8_buffer())
	var out: String = ""
	for i: int in ID_CHARS:
		out += "0123456789abcdefghijklmnopqrstuv"[(bits >> (5 * i)) & 31]
	return out


## Parses the sidecar: `<mark name> <id>` on each line that is not blank.
static func _parse_pairs(text: String, source: String, problems: PackedStringArray) -> Dictionary[StringName, String]:
	var out: Dictionary[StringName, String] = {}
	var lines: PackedStringArray = text.split("\n")
	for i: int in lines.size():
		var line_text: String = lines[i].strip_edges()
		if line_text.is_empty():
			continue
		var fields: PackedStringArray = line_text.split(" ", false)
		if fields.size() != 2:
			problems.append("%s:%d: '%s' is not two fields (<mark name> <id>)" % [source, i + 1, line_text])
		elif out.has(StringName(fields[0])):
			problems.append("%s:%d: '%s' is listed twice" % [source, i + 1, fields[0]])
		else:
			out[StringName(fields[0])] = fields[1]
	return out


## `text` with `more` lines after it, each ended by a newline; what `text` held is not changed.
static func _appended(text: String, more: PackedStringArray) -> String:
	var out: String = text
	if not out.is_empty() and not out.ends_with("\n"):
		out += "\n"
	return out + "\n".join(more) + "\n"


static func _store(path: String, text: String) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(text)
	file.close()
	return true
