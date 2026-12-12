# PROTOTYPE - NOT FOR PRODUCTION
# The save file: a one-line JSON header (magic, format, codec, length, SHA-256 of the body),
# then the body. Written beside, rotated by rename, one older copy kept.
extends RefCounted

const Store := preload("res://persistence/store.gd")

const MAGIC := "folded-kingdom-save"
const CURRENT_FORMAT := 2
const CODECS := ["json"]
const SIZE_CAP := 64 * 1024 * 1024
const SLOT_CHARS := "abcdefghijklmnopqrstuvwxyz0123456789_-"


static func sha256_hex(bytes: PackedByteArray) -> String:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(bytes)
	return h.finish().hex_encode()


static func slot_name_ok(slot: String) -> bool:
	if slot.length() < 1 or slot.length() > 32:
		return false
	for c in slot:
		if not SLOT_CHARS.contains(c):
			return false
	return true


static func wrap(body: PackedByteArray, format: int, codec: String) -> PackedByteArray:
	return _wrapped(body, format, codec)


# Inside this script a bare wrap() resolves to the engine's numeric wrap(), so callers here use this.
static func _wrapped(body: PackedByteArray, format: int, codec: String) -> PackedByteArray:
	var header := {"magic": MAGIC, "format": format, "codec": codec,
		"length": body.size(), "sha256": sha256_hex(body)}
	var out := (JSON.stringify(header) + "\n").to_utf8_buffer()
	out.append_array(body)
	return out


static func _whole(v) -> bool:
	return (typeof(v) == TYPE_FLOAT and v == floorf(v) and v >= 0 and v <= 9007199254740992.0) or (typeof(v) == TYPE_INT and v >= 0)


## Checks the header and the body's length and checksum. {ok, reason, format, codec, body}
static func unwrap(bytes: PackedByteArray) -> Dictionary:
	if bytes.size() == 0:
		return {"ok": false, "reason": "empty file"}
	var nl := bytes.find(10)
	if nl < 0 or nl > 4096:
		return {"ok": false, "reason": "no header line"}
	var header = JSON.parse_string(bytes.slice(0, nl).get_string_from_utf8())
	if typeof(header) != TYPE_DICTIONARY or header.get("magic") != MAGIC:
		return {"ok": false, "reason": "not a save (header unreadable or wrong magic)"}
	# "Newer" is told from magic and format alone: the two header fields every future format keeps.
	# A newer format may change anything else (the codec, the hash, new header fields, the body).
	if not _whole(header.get("format")):
		return {"ok": false, "reason": "header: format must be a whole number"}
	var fmt := int(header.format)
	if fmt > CURRENT_FORMAT:
		return {"ok": false, "reason": "format %d is newer than this build (%d)" % [fmt, CURRENT_FORMAT], "newer_format": fmt}
	if fmt < 1:
		return {"ok": false, "reason": "format %d unknown" % fmt}
	if not _whole(header.get("length")):
		return {"ok": false, "reason": "header: length must be a whole number"}
	if typeof(header.get("codec")) != TYPE_STRING or not CODECS.has(header.codec):
		return {"ok": false, "reason": "header: codec %s unknown" % str(header.get("codec"))}
	if typeof(header.get("sha256")) != TYPE_STRING or header.sha256.length() != 64:
		return {"ok": false, "reason": "header: sha256 must be 64 hex characters"}
	var body := bytes.slice(nl + 1)
	if body.size() != int(header.length):
		return {"ok": false, "reason": "length: header says %d, body is %d" % [int(header.length), body.size()]}
	if sha256_hex(body) != header.sha256:
		return {"ok": false, "reason": "checksum does not match"}
	return {"ok": true, "reason": "", "format": fmt, "codec": header.codec, "body": body}


## Everything a file must pass to count as good: header, length, checksum, JSON, migration.
## {ok, reason, format, data}. A body that passes its checksum and fails here is damaged too.
static func validate(bytes: PackedByteArray) -> Dictionary:
	var u := unwrap(bytes)
	if not u.ok:
		return {"ok": false, "reason": u.reason}
	var d = JSON.parse_string(u.body.get_string_from_utf8())
	if typeof(d) != TYPE_DICTIONARY:
		return {"ok": false, "reason": "body is not a JSON table"}
	var fmt: int = u.format
	while fmt < CURRENT_FORMAT:
		var m := migrate(fmt, d)
		if not m.ok:
			return {"ok": false, "reason": "migration %d to %d: %s" % [fmt, fmt + 1, m.reason]}
		d = m.data
		fmt += 1
	if typeof(d.get("records", {})) != TYPE_DICTIONARY or typeof(d.get("set_aside", {})) != TYPE_DICTIONARY:
		return {"ok": false, "reason": "body lacks its tables"}
	return {"ok": true, "reason": "", "format": u.format, "data": d}


## What the present file at `path` is: [state, format]. state is "good", "newer" (a save from a
## newer build: magic right, format above this build's; nothing else checked), "damaged",
## "unreadable" (exists but cannot be opened: held by another program; the write stops) or
## "missing".
static func classify(path: String, ops) -> Array:
	if not ops.exists(path):
		return ["missing", 0]
	var r = ops.read_bytes(path, SIZE_CAP)
	if not r[0]:
		return ["unreadable" if r[2] == "cannot open" else "damaged", 0]
	var u := unwrap(r[1])
	if not u.ok and u.has("newer_format"):
		return ["newer", u.newer_format]
	return ["good" if validate(r[1]).ok else "damaged", 0]


## Writes a save into `dir` as <slot>.save. Steps (a crash may stop after any):
##   0 write <slot>.save.tmp; 1 read it back and validate it;
##   2 move the present <slot>.save out of the way: a good one onto <slot>.save.bak, a damaged one
##     onto <slot>.save.damaged, one from a newer build onto <slot>.save.from-format-<N>;
##   3 rename the .tmp onto <slot>.save (nothing is there any more).
## Every rename is checked; on a failure the write stops and reports, and nothing a read could
## use (main, .bak) is ever removed. `stop_after` (tests only) stops after that step; with 0 the
## .tmp is written only half. Returns {ok, steps, error}.
static func write_slot(dir: String, slot: String, bytes: PackedByteArray, ops, stop_after := -1) -> Dictionary:
	if not slot_name_ok(slot):
		return {"ok": false, "steps": [], "error": "slot name '%s' not allowed" % slot}
	var main := dir + "/" + slot + ".save"
	var bak := main + ".bak"
	var tmp := main + ".tmp"
	var steps: Array = []
	if not ops.write_bytes(tmp, bytes, bytes.size() / 2 if stop_after == 0 else -1):
		return _stopped(steps, "writing the .tmp failed")
	steps.append("tmp written")
	if stop_after == 0:
		return _stopped(steps, "stopped")
	var back = ops.read_bytes(tmp, SIZE_CAP)
	if not back[0] or back[1] != bytes or not validate(back[1]).ok:
		return _stopped(steps, "the .tmp read back differs or is not valid")
	steps.append("tmp checked")
	if stop_after == 1:
		return _stopped(steps, "stopped")
	var present := classify(main, ops)
	match present[0]:
		"unreadable":
			return _stopped(steps, "main exists but cannot be opened (held by another program?); nothing changed")
		"good":
			var e: Error = ops.rename(main, bak)
			if e != OK and ops.exists(bak):
				# Some platforms may refuse to rename onto an existing file. Move the older .bak
				# aside first (a stale .bak.old from an earlier crash is the only thing removed),
				# and put it back if the rename still fails.
				var old := bak + ".old"
				if ops.exists(old):
					ops.remove(old)  # main is good here, and newer than any .bak.old
				if ops.rename(bak, old) != OK:
					return _stopped(steps, "main could not be moved to .bak (%d), and .bak could not be moved aside; nothing changed" % e)
				e = ops.rename(main, bak)
				if e != OK:
					var undo: Error = ops.rename(old, bak)
					return _stopped(steps, "main could not be moved to .bak (%d); .bak put back: %d" % [e, undo])
				ops.remove(old)
				steps.append("main renamed to .bak after moving the older .bak aside")
			elif e != OK:
				return _stopped(steps, "main could not be moved to .bak (%d); nothing changed" % e)
			else:
				steps.append("main renamed to .bak")
		"damaged":
			var dmg := main + ".damaged"
			if ops.exists(dmg):
				ops.remove(dmg)  # one damaged copy is kept, the latest
			var e2: Error = ops.rename(main, dmg)
			if e2 != OK:
				return _stopped(steps, "damaged main could not be moved to .damaged (%d); nothing removed" % e2)
			steps.append("damaged main kept as .damaged; .bak kept")
		"newer":
			var keep := "%s.from-format-%d" % [main, present[1]]
			if ops.exists(keep):
				return _stopped(steps, "the slot holds a save from a newer build (format %d) and a copy of one is already kept; refusing to write" % present[1])
			var e3: Error = ops.rename(main, keep)
			if e3 != OK:
				return _stopped(steps, "the newer save could not be kept as a copy (%d); nothing changed" % e3)
			steps.append("save from a newer build (format %d) kept as %s" % [present[1], keep.get_file()])
	if stop_after == 2:
		return _stopped(steps, "stopped")
	if ops.exists(main):
		return _stopped(steps, "main is still in place; refusing to write over it")
	var e4: Error = ops.rename(tmp, main)
	if e4 != OK:
		if present[0] == "newer":
			# Put the newer save back, so a read still says "newer" rather than loading older progress.
			var kept := "%s.from-format-%d" % [main, present[1]]
			var undo4: Error = ops.rename(kept, main)
			if undo4 != OK:
				return _stopped(steps, "the .tmp could not be renamed to main (%d), and the newer save could not be put back (%d): it is in %s" % [e4, undo4, kept.get_file()])
			return _stopped(steps, "the .tmp could not be renamed to main (%d); the newer save put back" % e4)
		return _stopped(steps, "the .tmp could not be renamed to main (%d); the .tmp and .bak are left as they are" % e4)
	steps.append("tmp renamed to main")
	return {"ok": true, "steps": steps, "error": ""}


static func _stopped(steps: Array, why: String) -> Dictionary:
	return {"ok": false, "steps": steps, "error": why}


## Reads a slot: main, else .bak, else .bak.old; never the .tmp. {result, from, reasons, data, format}
## result: "loaded"; "empty" (no main and no .bak); "newer" (main is from a newer build: not
## loaded, and the .bak is not used in its place, since it is older progress; 27 decides what to
## offer); or "refused" (present, none good).
static func read_slot(dir: String, slot: String, ops, cap := SIZE_CAP) -> Dictionary:
	if not slot_name_ok(slot):
		return {"result": "refused", "from": "", "reasons": ["slot name '%s' not allowed" % slot], "data": {}}
	var main := dir + "/" + slot + ".save"
	var reasons: Array = []
	var any := false
	if not ops.exists(main):
		# A save from a newer build moved aside and not put back: still "newer", never older progress.
		for fn in ops.files_in(dir):
			if fn.begins_with(slot + ".save.from-format-"):
				return {"result": "newer", "from": "", "reasons": ["main: missing; a save from a newer build is kept as " + fn], "data": {}}
	# .bak.old: the older copy, left by a write that stopped while moving .bak aside.
	for which in [["main", main], ["backup", main + ".bak"], ["older backup", main + ".bak.old"]]:
		if not ops.exists(which[1]):
			reasons.append("%s: missing" % which[0])
			continue
		any = true
		var r = ops.read_bytes(which[1], cap)
		if not r[0]:
			reasons.append("%s: %s" % [which[0], r[2]])
			continue
		var u := unwrap(r[1])
		if which[0] == "main" and u.has("newer_format"):
			return {"result": "newer", "from": "", "reasons": ["main: " + u.reason], "data": {}}
		var v := validate(r[1])
		if v.ok:
			return {"result": "loaded", "from": which[0], "reasons": reasons, "data": v.data, "format": v.format}
		reasons.append("%s: %s" % [which[0], v.reason])
	return {"result": "refused" if any else "empty", "from": "", "reasons": reasons, "data": {}}


# ---------------------------------------------------------------- the store in and out

## Writes the store as it is now (ADR-0003 Decision 12: the collect step has already made it
## whole). Reads only the store; changes nothing in it.
static func write(dir: String, slot: String, store, ops) -> Dictionary:
	var j: Dictionary = store.to_json_dict()
	if not j.ok:
		return {"ok": false, "steps": [], "error": "the store holds a bad value: " + "; ".join(j.errors)}
	return write_slot(dir, slot, _wrapped(JSON.stringify(j.body, "", true, true).to_utf8_buffer(), CURRENT_FORMAT, "json"), ops)


## Reads a slot into the store it is given, in place (Decision 12). Everything is done in a
## scratch store; only when the read, the checks, migration, reconciliation and the required
## fields have all passed are the contents moved into `store`, in one step. On any other result
## `store` is left exactly as it was. `world` is id -> placement from the manifests, `ids` the
## lists. Returns read_slot's result without its data, plus "report".
## Tests only: a deliberately wrong read that fills the given store as it goes (the mutation
## check shows the in-place tests catch it).
static var mutant_fill_as_you_go := false


static func read(dir: String, slot: String, ops, world: Dictionary, ids: Dictionary, store) -> Dictionary:
	var r := read_slot(dir, slot, ops)
	var out := {"result": r.result, "from": r.from, "reasons": r.reasons, "report": []}
	if r.result != "loaded":
		return out
	# The scratch store gets the same registrations (here the constant FIELDS) and required fields.
	var scratch = Store.new()
	scratch.required = store.required.duplicate(true)
	if mutant_fill_as_you_go:
		store.take_contents(Store.new())
		scratch = store
	scratch.load_json_dict(r.data, world, ids)
	for need in scratch.required:
		var rec = scratch.records.get(need[0])
		if rec == null or (not rec.kept.has(need[1]) and not rec.rest.has(need[1])):
			out.result = "refused"
			out.reasons.append("required field '%s' of '%s' missing or unreadable" % [need[1], need[0]])
			out.report = scratch.report
			return out
	store.take_contents(scratch)
	out.report = store.report
	return out


# ---------------------------------------------------------------- migration

## One step, format n to n + 1. Each step carries its own frozen tables and never reads the
## live field table. {ok, reason, data}
static func migrate(from_format: int, d: Dictionary) -> Dictionary:
	match from_format:
		1:
			return {"ok": true, "reason": "", "data": migrate_1_to_2(d)}
	return {"ok": false, "reason": "no step from format %d" % from_format, "data": {}}


## Frozen with the step: the classes of format 1's fields, as format 2 has them.
const V1_TO_V2_CLASSES := {
	"chest": {"opened": "kept"},
	"creature": {"defeated_for_good": "kept", "defeated": "rest", "health": "rest", "stood_at": "unload"},
	"door": {"open": "kept"},
	"shrine": {"visited": "kept"},
}


## Format 1 (made-up): ids relative to their place, every field flat beside "kind".
## Format 2: full ids, fields split into kept and rest, the record's place written.
static func migrate_1_to_2(d: Dictionary) -> Dictionary:
	var recs := {}
	var aside := {}
	for place in d.get("places", {}):
		for rel in d.places[place]:
			var old: Dictionary = d.places[place][rel]
			var id := "%s/%s" % [place, rel]
			var kind := str(old.get("kind", ""))
			var rec := {"kind": kind, "place": place, "kept": {}, "rest": {}}
			var ok := V1_TO_V2_CLASSES.has(kind)
			for f in old:
				if f == "kind":
					continue
				if not ok or not V1_TO_V2_CLASSES[kind].has(f):
					ok = false
					break
				var cls: String = V1_TO_V2_CLASSES[kind][f]
				if cls != "unload":
					rec[cls][f] = old[f]
			if ok:
				recs[id] = rec
			else:
				var entry := old.duplicate()
				entry["reason"] = "format 1 record could not be migrated"
				aside[id] = {kind: entry}
	return {"records": recs, "set_aside": aside}


# ---------------------------------------------------------------- ids renamed (a format step)

## Frozen with the step: the String fields that hold an id and are rewritten with it.
const RENAME_ID_FIELDS := {"made_by": true, "witness": true}


## One id rewritten: an exact rename first (an id renamed by hand, or moved by a place split),
## else a place renamed or merged (a prefix). A made id's maker part is rewritten; what follows
## its first '#' is kept.
static func rewrite_id(id: String, exact: Dictionary, places: Dictionary) -> String:
	var cut := id.find("#")
	if cut >= 0:
		return rewrite_id(id.substr(0, cut), exact, places) + id.substr(cut)
	if exact.has(id):
		return exact[id]
	var slash := id.find("/")
	var place := id.substr(0, slash) if slash >= 0 else id
	if places.has(place) and slash >= 0:
		return places[place] + id.substr(slash)
	return id


static func _rename_fields(raw: Dictionary, exact: Dictionary, places: Dictionary) -> Dictionary:
	var r := raw.duplicate(true)
	if typeof(r.get("place")) == TYPE_STRING and places.has(r.place):
		r.place = places[r.place]
	for k in ["kept", "rest"]:
		if typeof(r.get(k)) == TYPE_DICTIONARY:
			for f in r[k]:
				if RENAME_ID_FIELDS.has(f) and typeof(r[k][f]) == TYPE_STRING:
					r[k][f] = rewrite_id(r[k][f], exact, places)
	return r


## The body of a step that renames ids: every record and set-aside key, every record's place,
## every maker's count, and every id-holding String field (the step's frozen list).
static func step_rename_ids(d: Dictionary, exact: Dictionary, places: Dictionary) -> Dictionary:
	var recs := {}
	for id in d.get("records", {}):
		recs[rewrite_id(id, exact, places)] = _rename_fields(d.records[id], exact, places)
	var aside := {}
	for id in d.get("set_aside", {}):
		var by_kind := {}
		for kind in d.set_aside[id]:
			by_kind[kind] = _rename_fields(d.set_aside[id][kind], exact, places)
		aside[rewrite_id(id, exact, places)] = by_kind
	var counts := {}
	for m in d.get("made_counts", {}):
		counts[rewrite_id(m, exact, places)] = d.made_counts[m]
	return {"records": recs, "set_aside": aside, "made_counts": counts}


# ---------------------------------------------------------------- the field-table snapshot

## The field table as lines "kind field class type", sorted, for the committed snapshot.
static func table_lines(fields: Dictionary, required: Array = []) -> Array:
	var out: Array = []
	for kind in fields:
		for f in fields[kind]:
			var spec: Array = fields[kind][f]
			var line := "%s %s %d %d" % [kind, f, spec[0], spec[1]]
			if spec.size() > 3:
				line += " %d %d" % [spec[2], spec[3]]  # a range change is a type change
			out.append(line)
	for need in required:
		out.append("required %s %s" % [need[0], need[1]])  # a field every save must hold
	out.sort()
	return out


## Compares a field table with the snapshot of the current format. Returns the changes that need
## a format step (removed, renamed, retyped or re-ranged, reclassed, kind removed, a field made
## required) and the additions, which go into the snapshot in the same commit with no step.
static func table_changes(snapshot: Array, fields: Dictionary, required: Array = []) -> Dictionary:
	var now := {}
	for line in table_lines(fields, required):
		var p: PackedStringArray = line.split(" ")
		now[p[0] + " " + p[1] + " " + p[2] if p[0] == "required" else p[0] + " " + p[1]] = " ".join(p.slice(2))
	var was := {}
	for line in snapshot:
		var p: PackedStringArray = line.split(" ")
		was[p[0] + " " + p[1] + " " + p[2] if p[0] == "required" else p[0] + " " + p[1]] = " ".join(p.slice(2))
	var needs_step: Array = []
	var added: Array = []
	for k in now:
		if k.begins_with("required ") and not was.has(k):
			needs_step.append("made required (every older save needs a value): " + k.substr(9))
	for k in was:
		if k.begins_with("required "):
			if not now.has(k):
				added.append("no longer required: " + k.substr(9))
			continue
		if not now.has(k):
			needs_step.append("removed or renamed: " + k)
		elif now[k] != was[k]:
			needs_step.append("class or type changed: %s (%s -> %s)" % [k, was[k], now[k]])
	for k in now:
		if not was.has(k) and not k.begins_with("required "):
			added.append(k)
	return {"needs_step": needs_step, "added": added}
