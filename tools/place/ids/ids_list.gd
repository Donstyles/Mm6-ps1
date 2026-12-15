## A place's id list, `assets/places/<place_name>/ids.txt` (ADR-0001 Decision 9): read, checked
## against the ids present in the layout and the script, and asked for a new placement id by
## Decision 4's rule. Every fault is a line naming the mark, part or id; nothing is printed.
##
## The file has one line per id ever used: `<id> <live|retired> <kind>`, separated by spaces.
## Blank lines are allowed; nothing else is (an id never contains `#`, so there are no comments).
##
## Example:
## ```
## var listed := PlaceIdList.read_file("res://assets/places/gate_court/ids.txt", problems)
## problems.append_array(PlaceIdList.check("gate_court", listed, uses))
## ```
class_name PlaceIdList
extends RefCounted

## The status of an id still in use.
const LIVE: StringName = &"live"
## The status of an id never to be used again.
const RETIRED: StringName = &"retired"
## The place name that is never a place's (ADR-0003 Decision 1).
const RESERVED_PLACE: String = "game"
## How many of a note's words make a new id's name (ADR-0001 Decision 4 says "first words").
const NAME_WORDS: int = 4
## A new id's name when the note leaves nothing.
const EMPTY_NAME: String = "thing"


## Reads the list at `path`; a missing file is one line in `problems` and an empty list.
static func read_file(path: String, problems: PackedStringArray) -> Array[IdEntry]:
	if not FileAccess.file_exists(path):
		problems.append("ids.txt: no file at %s" % path)
		return [] as Array[IdEntry]
	return parse(FileAccess.get_file_as_string(path), path, problems)


## Parses the list's text. A line without three fields, a status other than `live` or `retired`,
## and an id listed twice each add `"<source>:<line>: ..."` to `problems` and are left out.
static func parse(text: String, source: String, problems: PackedStringArray) -> Array[IdEntry]:
	var out: Array[IdEntry] = []
	var seen: Dictionary[String, int] = {}
	var lines: PackedStringArray = text.split("\n")
	for i: int in lines.size():
		var line_text: String = lines[i].strip_edges()
		if line_text.is_empty():
			continue
		var fields: PackedStringArray = line_text.split(" ", false)
		var at: String = "%s:%d" % [source, i + 1]
		if fields.size() != 3:
			problems.append("%s: '%s' is not three fields (<id> <live|retired> <kind>)" % [at, line_text])
			continue
		if fields[1] != String(LIVE) and fields[1] != String(RETIRED):
			problems.append("%s: status '%s' is neither live nor retired" % [at, fields[1]])
			continue
		if seen.has(fields[0]):
			problems.append("%s: '%s' is listed twice (first on line %d)" % [at, fields[0], seen[fields[0]]])
			continue
		seen[fields[0]] = i + 1
		var entry: IdEntry = IdEntry.new()
		entry.id = fields[0]
		entry.status = StringName(fields[1])
		entry.kind = StringName(fields[2])
		out.append(entry)
	return out


## Returns the line `ids.txt` holds for an id: `"<id> <status> <kind>"`.
static func line_for(entry: IdEntry) -> String:
	return "%s %s %s" % [entry.id, entry.status, entry.kind]


## Returns why `place_name` cannot be a place's name, or `""` when it can: one path segment, not
## empty, without `/` or `#`, never `game`.
static func place_name_fault(place_name: String) -> String:
	if place_name.is_empty():
		return "place name '' is empty"
	if place_name.contains("/") or place_name.contains("#"):
		return "place name '%s' holds '/' or '#'" % place_name
	if place_name == RESERVED_PLACE:
		return "place name '%s' is reserved" % place_name
	return ""


## Returns the layout's marks that count: every placement, every anchor `mark_id()` was asked of,
## and any other mark that carries an id. Read after the place script has run, so the asked
## anchors are known.
static func uses_from_layout(layout: PlaceLayout) -> Array[PlaceIdUse]:
	var asked: Array[StringName] = layout.asked_ids()
	var out: Array[PlaceIdUse] = []
	for row: PlaceLayout.MarkRow in layout.marks():
		var needs: bool = row.role == PlaceMark.Role.PLACEMENT or asked.has(row.name)
		if not needs and row.id.is_empty():
			continue
		var use: PlaceIdUse = PlaceIdUse.new()
		use.source = "mark '%s'" % row.name
		use.id = row.id
		use.kind = row.kind
		use.needs_id = needs
		out.append(use)
	return out


## Returns one use for each part, in the builder's order. A part always needs its id.
static func uses_from_parts(parts: Array[PlacePart]) -> Array[PlaceIdUse]:
	var out: Array[PlaceIdUse] = []
	for i: int in parts.size():
		var use: PlaceIdUse = PlaceIdUse.new()
		use.id = String(parts[i].id)
		use.source = "part '%s'" % use.id if not use.id.is_empty() else "part #%d" % (i + 1)
		use.kind = parts[i].kind
		use.needs_id = true
		out.append(use)
	return out


## Returns one use for each puzzle of `puzzles`, in call order (place pipeline story 052 lead ruling
## 5): kind `puzzle`, its id always needed, as a part's is.
static func uses_from_puzzles(puzzles: Array[PlacePuzzleDecl]) -> Array[PlaceIdUse]:
	var out: Array[PlaceIdUse] = []
	for i: int in puzzles.size():
		var use: PlaceIdUse = PlaceIdUse.new()
		use.id = puzzles[i].id
		use.source = "puzzle '%s'" % use.id if not use.id.is_empty() else "puzzle #%d" % (i + 1)
		use.kind = PlacePuzzleDecl.KIND
		use.needs_id = true
		out.append(use)
	return out


## Checks the ids `present` in place `place_name` against `listed` for Decision 9's eight faults,
## and returns one line for each, naming the mark, part, puzzle or id: a mark that must carry an id
## has none; two marks, parts or puzzles share an id; an id is not in the list; an id is retired; a
## kind differs from the list's; a live id has neither mark nor part nor puzzle; an id does not start with
## `<place_name>/`; an id contains `#`. A bad place name is one more line.
static func check(place_name: String, listed: Array[IdEntry], present: Array[PlaceIdUse]) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var name_fault: String = place_name_fault(place_name)
	if not name_fault.is_empty():
		problems.append(name_fault)
	var by_id: Dictionary[String, IdEntry] = {}
	for entry: IdEntry in listed:
		by_id[entry.id] = entry
	var users: Dictionary[String, Array] = {}
	var prefix: String = place_name + "/"
	for use: PlaceIdUse in present:
		if use.id.is_empty():
			if use.needs_id:
				problems.append("%s has no id, and must carry one" % use.source)
			continue
		if not users.has(use.id):
			users[use.id] = []
		users[use.id].append(use.source)
		if not use.id.begins_with(prefix):
			problems.append("%s: id '%s' does not start with '%s'" % [use.source, use.id, prefix])
		if use.id.contains("#"):
			problems.append("%s: id '%s' contains '#'" % [use.source, use.id])
		if not by_id.has(use.id):
			problems.append("%s: id '%s' is not in ids.txt" % [use.source, use.id])
			continue
		var entry: IdEntry = by_id[use.id]
		if entry.status == RETIRED:
			problems.append("%s: id '%s' is retired" % [use.source, use.id])
		if entry.kind != use.kind:
			problems.append("%s: id '%s' is kind '%s' here and '%s' in ids.txt" % [use.source,
					use.id, use.kind, entry.kind])
	for id: String in users:
		if users[id].size() > 1:
			problems.append("id '%s' is used %d times: %s" % [id, users[id].size(),
					", ".join(PackedStringArray(users[id]))])
	for entry: IdEntry in listed:
		if entry.status == LIVE and not users.has(entry.id):
			problems.append("id '%s' is live in ids.txt with neither mark nor part nor puzzle" % entry.id)
	return problems


## Returns a new placement id `<place_name>/<kind>/<name>` (ADR-0001 Decision 4): `<name>` is the
## note's first `NAME_WORDS` words, lower case, joined by `_`, with anything outside `a-z`, `0-9`
## and `_` dropped (`thing` when nothing is left); when that id is listed, live or retired, `_2`,
## `_3` and so on are added until it is free. A bad place name or kind adds a line to `problems`
## and answers `""`. The list is not changed; the caller adds the id as live.
static func new_placement_id(place_name: String, kind: StringName, note: String,
		listed: Array[IdEntry], problems: PackedStringArray) -> String:
	var name_fault: String = place_name_fault(place_name)
	if not name_fault.is_empty():
		problems.append("new_placement_id: " + name_fault)
		return ""
	if _clean(String(kind)) != String(kind) or String(kind).is_empty():
		problems.append("new_placement_id: kind '%s' is not lower-case a-z, 0-9 and _" % kind)
		return ""
	var words: PackedStringArray = PackedStringArray()
	for word: String in note.to_lower().split(" ", false):
		var kept: String = _clean(word)
		if not kept.is_empty() and words.size() < NAME_WORDS:
			words.append(kept)
	var base: String = "%s/%s/%s" % [place_name, kind, "_".join(words) if not words.is_empty() else EMPTY_NAME]
	var taken: Dictionary[String, bool] = {}
	for entry: IdEntry in listed:
		taken[entry.id] = true
	if not taken.has(base):
		return base
	var number: int = 2
	while taken.has("%s_%d" % [base, number]):
		number += 1
	return "%s_%d" % [base, number]


## `text` with everything outside `a-z`, `0-9` and `_` dropped.
static func _clean(text: String) -> String:
	var kept: String = ""
	for i: int in text.length():
		var code: int = text.unicode_at(i)
		if (code >= 97 and code <= 122) or (code >= 48 and code <= 57) or code == 95:
			kept += text[i]
	return kept
