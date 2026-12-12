# PROTOTYPE - NOT FOR PRODUCTION
# The world-state store: state keyed by id, each field in one of three classes, a JSON codec
# driven by a table of field types, and the reconciliation of a save with the present world.
# Save code: see persistence/README in main.gd's "lint" run for what it may call.
extends RefCounted

const KEPT := 0    # kept for good: written to every save, cleared only by the system that owns it
const REST := 1    # reset on rest: written to every save, cleared by rest()
const UNLOAD := 2  # lost on unload: never written to a save, cleared by unload_place()
const CLASS_KEYS := ["kept", "rest", "unload"]
const INT_LIMIT := 9007199254740992  # 2^53: the largest whole number a JSON reader gives back exactly
const MADE_MARK := "#"               # only ids of things made while playing contain it
const GAME_ROOT := "game/"           # ids of game-wide things that no place holds (the party)
const SAVED_TYPES := [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_STRING_NAME, TYPE_VECTOR3]

## Every saved field of every kind: [class, type]. A field not here cannot be set or read.
const FIELDS := {
	&"chest": {"opened": [KEPT, TYPE_BOOL], "witness": [KEPT, TYPE_STRING]},
	&"barrel": {"broken": [KEPT, TYPE_BOOL], "witness": [KEPT, TYPE_STRING]},
	&"boss": {"witness": [KEPT, TYPE_STRING]},
	&"part": {"open": [KEPT, TYPE_BOOL]},
	&"creature": {
		"defeated_for_good": [KEPT, TYPE_BOOL],
		"witness": [KEPT, TYPE_STRING], "defeated": [REST, TYPE_BOOL],
		"health": [REST, TYPE_INT], "fear": [REST, TYPE_FLOAT], "stood_at": [UNLOAD, TYPE_VECTOR3]},
	&"door": {"open": [KEPT, TYPE_BOOL], "witness": [KEPT, TYPE_STRING]},
	&"shrine": {"visited": [KEPT, TYPE_BOOL], "witness": [KEPT, TYPE_STRING]},
	&"party": {"facing": [KEPT, TYPE_FLOAT]},
	&"hero": {"name": [KEPT, TYPE_STRING]},
	# game/chance: the master seed of the named chance streams. An int field may carry a narrower
	# range than 2^53: [class, type, lowest, highest].
	&"chance": {"master_seed": [KEPT, TYPE_INT, 0, 9007199254740991]},
	# One entry of an ordered list, made with make() so its id is never used again.
	&"condition": {"name": [KEPT, TYPE_STRING], "order": [KEPT, TYPE_INT]},
	# Made while playing.
	&"drop": {"item": [KEPT, TYPE_STRING_NAME], "at": [KEPT, TYPE_VECTOR3],
		"made_by": [KEPT, TYPE_STRING], "witness": [KEPT, TYPE_STRING]},
	&"summon": {"made_by": [UNLOAD, TYPE_STRING],
		"health": [UNLOAD, TYPE_INT], "witness": [UNLOAD, TYPE_STRING]},
}

## Fields every save must hold, as [id, field]: part of the field table and of its snapshot, so
## that making a field required is seen by the CI check as a change that needs a format step.
const REQUIRED := [["game/chance", "master_seed"]]

var records := {}    # id -> {kind, place, kept:{}, rest:{}, unload:{}}
var required: Array = REQUIRED.duplicate(true)  # [id, field] pairs a save must hold, readable, or the read is refused
var set_aside := {}  # id -> {kind -> the entry as read from the file (JSON values) plus "reason"}
var made_counts := {}  # maker id -> how many things it has made; never reset, never set aside
var report: Array = []
var collisions := 0
var dropped := 0
var restored_from_set_aside := 0
var refused_values := 0


## A new game: the same object emptied in place (records, set-aside, counts, report). The field
## table, the required fields and the cells loaded are kept.
func clear() -> void:
	records = {}
	set_aside = {}
	made_counts = {}
	report = []
	collisions = 0
	dropped = 0
	restored_from_set_aside = 0
	refused_values = 0


## A field every save must hold (the master seed): a read of a save without it is refused.
func require(id: String, field: String) -> void:
	if not required.has([id, field]):
		required.append([id, field])


## Takes over another store's loaded contents: the last step of a read that has passed.
func take_contents(other) -> void:
	records = other.records
	set_aside = other.set_aside
	made_counts = other.made_counts
	report = other.report
	collisions = other.collisions
	dropped = other.dropped
	restored_from_set_aside = other.restored_from_set_aside
	refused_values = other.refused_values


## The place an id belongs to: its first path segment ("" for game-wide ids).
static func place_of(id: String) -> String:
	if id.begins_with(GAME_ROOT):
		return ""
	return id.split(MADE_MARK)[0].split("/")[0]


static func is_made(id: String) -> bool:
	return id.contains(MADE_MARK)


func create(id: String, kind: StringName, place := "") -> bool:
	if records.has(id):
		collisions += 1
		report.append("COLLISION: id '%s' already exists" % id)
		return false
	records[id] = {"kind": kind, "place": place if place != "" else place_of(id), "kept": {}, "rest": {}, "unload": {}}
	return true


## Returns "" if the value may be stored in this field, or the reason it may not.
static func check_value(kind: StringName, field: String, value) -> String:
	if not FIELDS.has(kind) or not FIELDS[kind].has(field):
		return "field '%s' is not registered for kind %s" % [field, kind]
	var t: int = FIELDS[kind][field][1]
	if typeof(value) != t:
		return "field '%s' is %s, given %s" % [field, type_string(t), type_string(typeof(value))]
	match t:
		TYPE_INT:
			if value < -INT_LIMIT or value > INT_LIMIT:
				return "field '%s': whole number %d is beyond 2^53" % [field, value]
			var spec: Array = FIELDS[kind][field]
			if spec.size() > 3 and (value < spec[2] or value > spec[3]):
				return "field '%s': %d is outside [%d, %d]" % [field, value, spec[2], spec[3]]
		TYPE_FLOAT:
			if not is_finite(value):
				return "field '%s': %s is not a finite number" % [field, str(value)]
		TYPE_VECTOR3:
			if not value.is_finite():
				return "field '%s': %s is not finite" % [field, str(value)]
	return ""


func set_field(id: String, kind: StringName, field: String, value) -> bool:
	var why := check_value(kind, field, value)
	if why == "" and records.has(id) and records[id].kind != kind:
		why = "record '%s' is a %s, not a %s" % [id, records[id].kind, kind]
	if why != "":
		refused_values += 1
		report.append("REFUSED '%s': %s" % [id, why])
		return false
	if not records.has(id):
		create(id, kind)
	records[id][CLASS_KEYS[FIELDS[kind][field][0]]][field] = value
	return true


func get_field(id: String, field: String, default = null):
	if not records.has(id):
		return default
	for k in CLASS_KEYS:
		if records[id][k].has(field):
			return records[id][k][field]
	return default


func clear_field(id: String, field: String) -> void:
	if records.has(id):
		for k in CLASS_KEYS:
			records[id][k].erase(field)


func remove(id: String) -> void:
	records.erase(id)


func ids_by_kind(kind: StringName) -> Array:
	return records.keys().filter(func(i): return records[i].kind == kind)


func set_place(id: String, place: String) -> void:
	if records.has(id):
		records[id].place = place


## Made while playing: "<maker id>#<what>#<n>". n is one more than the maker's count, held in
## the store's own table of counts (saved, never reset by a rest, never set aside with the
## maker), and raised past any id already in the store or set aside.
func make(maker_id: String, _maker_kind: StringName, what: String, kind: StringName) -> String:
	var n := int(made_counts.get(maker_id, 0)) + 1
	var id := "%s%s%s%s%d" % [maker_id, MADE_MARK, what, MADE_MARK, n]
	while records.has(id) or set_aside.has(id):
		n += 1
		id = "%s%s%s%s%d" % [maker_id, MADE_MARK, what, MADE_MARK, n]
	made_counts[maker_id] = n
	var place: String = records[maker_id].place if records.has(maker_id) else place_of(maker_id)
	if create(id, kind, place):
		if FIELDS[kind].has("made_by"):
			set_field(id, kind, "made_by", maker_id)
		if FIELDS[kind].has("witness"):
			set_field(id, kind, "witness", id)
	return id


## A rest clears reset-on-rest fields; `kinds` limits it (empty: every kind). What a rest
## resets is the owning system's choice (Creature population, 47), so it passes its kinds.
func rest(kinds: Array = []) -> void:
	for r in records.values():
		if kinds.is_empty() or kinds.has(r.kind):
			r.rest.clear()


## A place unloads: lost-on-unload fields of the records that are IN it (the record's place,
## not its id's prefix) go, and a thing with nothing else to keep goes.
func unload_place(place: String) -> void:
	for id in records.keys():
		if records[id].place == place:
			records[id].unload.clear()
			if not _has_lasting_fields(records[id].kind):
				records.erase(id)


## The unit of unloading is the place, not the cell: lost-on-unload state is cleared when the last
## loaded cell of a place unloads. Cells may come and go within a place without clearing anything.
var loaded_cells := {}  # place -> {cell: true}


func cell_loaded(place: String, cell: String) -> void:
	if not loaded_cells.has(place):
		loaded_cells[place] = {}
	loaded_cells[place][cell] = true


func cell_unloaded(place: String, cell: String) -> void:
	if not loaded_cells.has(place):
		return
	loaded_cells[place].erase(cell)
	if loaded_cells[place].is_empty():
		loaded_cells.erase(place)
		unload_place(place)


func _has_lasting_fields(kind: StringName) -> bool:
	for f in FIELDS[kind]:
		if FIELDS[kind][f][0] != UNLOAD:
			return true
	return false


# ---------------------------------------------------------------- the codec (format 2)

## The save as plain JSON values. Returns {ok, errors, body}. A value that cannot be written is
## named in errors and the save is not made (values are checked when set; this is a second net).
func to_json_dict() -> Dictionary:
	var recs := {}
	var errors: Array = []
	for id in records:
		var r = records[id]
		if r.kept.is_empty() and r.rest.is_empty():
			continue
		var out := {"kind": String(r.kind), "place": r.place, "kept": {}, "rest": {}}
		for k in ["kept", "rest"]:
			for f in r[k]:
				var why := check_value(r.kind, f, r[k][f])
				if why != "":
					errors.append("'%s': %s" % [id, why])
					continue
				out[k][f] = encode_value(r[k][f], FIELDS[r.kind][f][1])
		recs[id] = out
	return {"ok": errors.is_empty(), "errors": errors, "body": {"records": recs, "set_aside": set_aside.duplicate(true), "made_counts": made_counts.duplicate()}}


## A double is written as the base64 text of its 8 bytes, so it comes back bit for bit.
static func encode_value(v, t: int):
	match t:
		TYPE_VECTOR3:
			return [v.x, v.y, v.z]
		TYPE_FLOAT:
			var b := PackedByteArray()
			b.resize(8)
			b.encode_double(0, v)
			return Marshalls.raw_to_base64(b)
		TYPE_STRING_NAME:
			return String(v)
		_:
			return v


## Returns [ok, value].
static func decode_value(v, t: int) -> Array:
	match t:
		TYPE_BOOL:
			return [typeof(v) == TYPE_BOOL, v]
		TYPE_STRING:
			return [typeof(v) == TYPE_STRING, v]
		TYPE_STRING_NAME:
			return [typeof(v) == TYPE_STRING, StringName(str(v))]
		TYPE_INT:
			if typeof(v) == TYPE_FLOAT and v == floorf(v) and absf(v) <= INT_LIMIT:
				return [true, int(v)]
			if typeof(v) == TYPE_INT and v >= -INT_LIMIT and v <= INT_LIMIT:
				return [true, v]
			return [false, v]
		TYPE_FLOAT:
			if typeof(v) != TYPE_STRING or v.length() != 12:
				return [false, v]
			var b := Marshalls.base64_to_raw(v)
			if b.size() != 8:
				return [false, v]
			var d := b.decode_double(0)
			return [is_finite(d), d]
		TYPE_VECTOR3:
			if typeof(v) == TYPE_ARRAY and v.size() == 3:
				for x in v:
					if (typeof(x) != TYPE_FLOAT and typeof(x) != TYPE_INT) or not is_finite(float(x)):
						return [false, v]
				return [true, Vector3(v[0], v[1], v[2])]
			return [false, v]
	return [false, v]


## Decodes one record; returns "" on success or the reason it cannot be read.
func _decode_into(id: String, raw: Dictionary) -> String:
	var kind := StringName(str(raw.get("kind", "")))
	if not FIELDS.has(kind):
		return "kind '%s' unknown to this build" % kind
	var place = raw.get("place", place_of(id))
	if typeof(place) != TYPE_STRING:
		return "'place' is not text"
	var rec := {"kind": kind, "place": place, "kept": {}, "rest": {}, "unload": {}}
	for k in ["kept", "rest"]:
		var part = raw.get(k, {})
		if typeof(part) != TYPE_DICTIONARY:
			return "'%s' is not a table" % k
		for f in part:
			if not FIELDS[kind].has(f):
				return "field '%s' unknown for kind %s" % [f, kind]
			var spec = FIELDS[kind][f]
			if CLASS_KEYS[spec[0]] != k:
				return "field '%s' saved as %s, is %s" % [f, k, CLASS_KEYS[spec[0]]]
			var d := decode_value(part[f], spec[1])
			if not d[0]:
				return "field '%s' holds %s, not %s" % [f, str(part[f]), type_string(spec[1])]
			var why := check_value(kind, f, d[1])
			if why != "":
				return why
			rec[k][f] = d[1]
	records[id] = rec
	return ""


func _aside(id: String, kind: String, raw: Dictionary, reason: String) -> void:
	var entry := raw.duplicate(true)
	entry["reason"] = reason
	if not set_aside.has(id):
		set_aside[id] = {}
	if set_aside[id].has(kind):
		report.append("SUPERSEDED set-aside '%s' (%s) by a newer one: %s" % [id, kind, set_aside[id][kind].get("reason", "")])
	set_aside[id][kind] = entry
	report.append("SET ASIDE '%s' (%s): %s" % [id, kind, reason])


## Loads a decoded format-2 save against the present world. `world` is id -> placement (marks and
## parts of every place), `ids` the places' id lists merged (ids are unique across places, since
## each starts with its place's name). Made and game-wide ids do not need a mark.
func load_json_dict(d: Dictionary, world: Dictionary, ids: Dictionary) -> void:
	# 0. The counts of things made. A count that cannot be read is left out and reported;
	# make() still skips ids in use.
	var counts = d.get("made_counts", {})
	if typeof(counts) == TYPE_DICTIONARY:
		for m in counts:
			var c := decode_value(counts[m], TYPE_INT)
			if c[0] and c[1] >= 0:
				made_counts[m] = c[1]
			else:
				report.append("COUNT of '%s' unreadable: %s" % [m, str(counts[m])])
	# 1. The live records of the file.
	var live: Dictionary = d.get("records", {})
	var live_ids := live.keys()
	live_ids.sort()
	for id in live_ids:
		var raw: Dictionary = live[id]
		var kind := str(raw.get("kind", ""))
		var reason := ""
		if is_made(id) or id.begins_with(GAME_ROOT):
			reason = _decode_into(id, raw)
		elif world.has(id):
			if String(world[id].kind) != kind:
				reason = "kind changed from %s to %s" % [kind, world[id].kind]
			else:
				reason = _decode_into(id, raw)
		elif ids.has(id) and ids[id].retired:
			dropped += 1
			report.append("DROPPED '%s': its id is retired, so it can never come back" % id)
			continue
		else:
			reason = "id not in this world"
		if reason != "":
			_aside(id, kind, raw, reason)
	# 2. The file's set-aside entries: restored only where no live record holds the id.
	var aside_in: Dictionary = d.get("set_aside", {})
	var aside_ids := aside_in.keys()
	aside_ids.sort()
	for id in aside_ids:
		var kinds: Array = aside_in[id].keys()
		kinds.sort()
		for kind in kinds:
			var raw: Dictionary = aside_in[id][kind].duplicate(true)
			var old_reason: String = str(raw.get("reason", ""))
			raw.erase("reason")
			if set_aside.has(id) and set_aside[id].has(kind):
				report.append("SUPERSEDED set-aside '%s' (%s) from the file by this load's own" % [id, kind])
				continue
			if ids.has(id) and ids[id].retired:
				dropped += 1
				report.append("DROPPED set-aside '%s' (%s): its id is retired" % [id, kind])
				continue
			var fits: bool = is_made(id) or id.begins_with(GAME_ROOT) or (world.has(id) and String(world[id].kind) == kind)
			if records.has(id):
				_aside(id, kind, raw, "%s; a live %s now holds this id" % [old_reason, records[id].kind])
			elif fits:
				var why := _decode_into(id, raw)
				if why == "":
					records[id].rest.clear()  # rests have passed while it was aside
					restored_from_set_aside += 1
					report.append("RESTORED '%s' (%s) from set-aside" % [id, kind])
				else:
					_aside(id, kind, raw, why)
			else:
				_aside(id, kind, raw, old_reason)
