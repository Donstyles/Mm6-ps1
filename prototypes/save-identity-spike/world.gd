# PROTOTYPE - NOT FOR PRODUCTION
# Reads a layout scene and its ids.txt, and checks the two as ADR-0001's bake would.
extends RefCounted


## Every placement mark in the layout, in tree order:
## {id, kind, data, position, node_name, node_path, index}.
static func read_layout(path: String) -> Array:
	var ps = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
	if ps == null:
		push_error("cannot load " + path)
		return []
	var root: Node = ps.instantiate()
	var out: Array = []
	_walk(root, root, out)
	root.free()
	return out


static func _walk(root: Node, n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is Marker3D:
			var id := ""
			var kind := &""
			var data := {}
			if c.has_meta("id"):
				id = String(c.get_meta("id"))
				kind = StringName(c.get_meta("kind", ""))
				data = c.get_meta("data", {})
			elif "placement_id" in c:
				id = c.placement_id
				kind = c.kind
				data = c.data
			out.append({"id": id, "kind": kind, "data": data, "position": c.position,
				"node_name": String(c.name), "node_path": String(root.get_path_to(c)),
				"index": out.size()})
		_walk(root, c, out)


## ids.txt: lines of "<live|retired> <kind> <id>". Returns id -> {kind, retired}.
static func read_ids(path: String) -> Dictionary:
	var out := {}
	for line in FileAccess.get_file_as_string(path).split("\n"):
		line = line.strip_edges()
		if line == "" or line.begins_with("#"):
			continue
		var parts := line.split(" ", false)
		out[parts[2]] = {"kind": StringName(parts[1]), "retired": parts[0] == "retired"}
	return out


## The bake check. Returns a list of errors; empty means the layout and list agree.
## `place` is the place's name (every id must start with "<place>/"); `parts` are the ids and
## kinds of the place script's part(id) calls, [{id, kind, node_path}], which count as present.
static func check(placements: Array, ids: Dictionary, place := "spike", parts: Array = []) -> Array:
	var errors: Array = []
	var seen := {}
	for p in placements + parts:
		if p.id != "" and not p.id.begins_with(place + "/"):
			errors.append("id '%s' does not start with '%s/'" % [p.id, place])
		if p.id.contains("#"):
			errors.append("id '%s' contains '#', which only ids made while playing may" % p.id)
		if p.id == "":
			errors.append("mark '%s' has no id" % p.node_path)
			continue
		if seen.has(p.id):
			errors.append("id '%s' used by two marks" % p.id)
		seen[p.id] = true
		if not ids.has(p.id):
			errors.append("id '%s' is not in ids.txt" % p.id)
		elif ids[p.id].retired:
			errors.append("id '%s' is retired and used again by mark '%s'" % [p.id, p.node_path])
		elif ids[p.id].kind != p.kind:
			errors.append("id '%s' is a %s in the layout and a %s in ids.txt" % [p.id, p.kind, ids[p.id].kind])
	for id in ids:
		if not ids[id].retired and not seen.has(id):
			errors.append("id '%s' is live in ids.txt but no mark has it (removed without retiring)" % id)
	return errors


static func by_id(placements: Array) -> Dictionary:
	var out := {}
	for p in placements:
		out[p.id] = p
	return out
