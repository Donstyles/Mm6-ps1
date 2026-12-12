# PROTOTYPE - NOT FOR PRODUCTION
# Save identity spike: each run prints PASS or FAIL with its figures, then the game quits with
# exit code 0 if every check passed. Runs: edits, identity, made, classes, types, file, table,
# formats, safety, lint, older, kill (slow), all (everything but kill). See README.md.
extends Node

const World = preload("res://world.gd")
const Store = preload("res://persistence/store.gd")
const SaveFile = preload("res://persistence/save_file.gd")
const FileOps = preload("res://persistence/file_ops.gd")

const OUT := "res://out"
const L := "res://layouts/"
const STAIR := "spike/chest/under_the_stair"
const SHAMAN := "spike/creature/shaman"
const PARTY := "game/party"

var fails := 0
var passes := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var opts := {}
	for i in args.size():
		if args[i].begins_with("--") and i + 1 < args.size():
			opts[args[i].substr(2)] = args[i + 1]
	var run: String = opts.get("run", "all")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	if run == "writer":
		_writer(opts.get("dir", ""), opts.get("mode", "atomic"))
		get_tree().quit(0)
		return
	print("Godot ", Engine.get_version_info().string, "  run: ", run)
	var runs := {"edits": _run_edits, "identity": _run_identity, "made": _run_made,
		"classes": _run_classes, "types": _run_types, "file": _run_file, "table": _run_table,
		"formats": _run_formats, "safety": _run_safety, "lint": _run_lint, "older": _run_older,
		"inplace": _run_inplace, "kill": _run_kill}
	for name in runs:
		if run == name or (run == "all" and name != "kill"):
			print("\n=== ", name, " ===")
			runs[name].call()
	print("\nTOTAL: %d PASS, %d FAIL" % [passes, fails])
	get_tree().quit(1 if fails > 0 or passes == 0 else 0)


func check(ok: bool, name: String, figures: String) -> void:
	if ok:
		passes += 1
	else:
		fails += 1
	print("%s %s: %s" % ["PASS" if ok else "FAIL", name, figures])


func abs_out(rel: String) -> String:
	return ProjectSettings.globalize_path(OUT + "/" + rel)


# ---------------------------------------------------------------- shared world state

## The state of the base world as the save holds it. Doubles are included so that "own state,
## field for field" covers them.
func seed_state(s: Store) -> void:
	var c := &"creature"
	s.set_field("spike/chest/by_the_gate", &"chest", "opened", true)
	s.set_field(STAIR, &"chest", "opened", true)
	s.set_field("spike/creature/old_bear", c, "defeated_for_good", true)
	s.set_field("spike/creature/wolf_1", c, "defeated", true)
	s.set_field("spike/creature/wolf_2", c, "health", 3)
	s.set_field("spike/creature/wolf_2", c, "fear", 1.0 / 3.0)
	s.set_field("spike/creature/wanderer", c, "stood_at", Vector3(1.5, 0, 14.25))
	s.set_field("spike/door/cellar", &"door", "open", true)
	s.set_field("spike/shrine/head_of_the_fall", &"shrine", "visited", true)
	s.set_field(SHAMAN, c, "health", 7)
	s.set_field(SHAMAN, c, "fear", 0.1 + 0.2)
	for id in s.records.keys():
		s.set_field(id, s.records[id].kind, "witness", id)
	s.set_field(PARTY, &"party", "facing", 2.0 / 3.0)


func save_bytes(s: Store) -> PackedByteArray:
	var j := s.to_json_dict()
	if not j.ok:
		push_error("save refused: " + "; ".join(j.errors))
		return PackedByteArray()
	return SaveFile.wrap(JSON.stringify(j.body, "", true, true).to_utf8_buffer(), 2, "json")


## Loads bytes into a fresh store against a world. Returns [store, error or ""].
func load_bytes(bytes: PackedByteArray, placements: Array, ids: Dictionary, checks := true, parts: Array = []) -> Array:
	if checks:
		var errs := World.check(placements, ids, "spike", parts)
		if not errs.is_empty():
			return [null, "world refused by load check: " + "; ".join(errs)]
	var v := SaveFile.validate(bytes)
	if not v.ok:
		return [null, v.reason]
	var s := Store.new()
	s.load_json_dict(v.data, World.by_id(placements + parts), ids)
	return [s, ""]


func world(name: String) -> Array:
	return World.read_layout(L + name)


func idlist(name: String) -> Dictionary:
	return World.read_ids(L + name)


## Counts what each present placement got back. own: its own saved state, field for field.
func tally(base: Store, s: Store, placements: Array) -> Dictionary:
	var t := {"own": 0, "fresh": 0, "wrong": 0, "unload_leaked": 0}
	for p in placements:
		if not s.records.has(p.id):
			t.fresh += 1
			continue
		var r = s.records[p.id]
		if not r.unload.is_empty():
			t.unload_leaked += 1
		var b = base.records.get(p.id)
		if r.kept.get("witness") != p.id or b == null or not same_fields(r.kept, b.kept) or not same_fields(r.rest, b.rest):
			t.wrong += 1
		else:
			t.own += 1
	return t


## Field for field, type and bits included (so 1/3 one bit off, or 3 against 3.0, differs).
func same_fields(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for k in a:
		if not b.has(k) or typeof(a[k]) != typeof(b[k]) or var_to_bytes(a[k]) != var_to_bytes(b[k]):
			return false
	return true


func aside_count(s: Store) -> int:
	var n := 0
	for id in s.set_aside:
		n += s.set_aside[id].size()
	return n


# ---------------------------------------------------------------- run: edits

func _run_edits() -> void:
	var base_pl := world("layout_base.tscn")
	var base_ids := idlist("ids_base.txt")
	check(World.check(base_pl, base_ids).is_empty(), "base world passes the bake check", "%d placements" % base_pl.size())
	var base := Store.new()
	seed_state(base)
	var bytes := save_bytes(base)
	print("  save of the base world: %d bytes" % bytes.size())
	var by_path := {}
	var by_index := {}
	for p in base_pl:
		by_path[p.node_path] = p.id
		by_index[p.index] = p.id
	var resaved := _resave(L + "layout_base.tscn", OUT + "/layout_resaved.tscn")
	var resaved2 := _resave(OUT + "/layout_resaved.tscn", OUT + "/layout_resaved_twice.tscn")
	var script_resaved := _resave(L + "layout_script_marks.tscn", OUT + "/layout_script_resaved.tscn")
	_report_resave(L + "layout_base.tscn", resaved, resaved2)
	# [name, layout, ids, expect_bake_ok, own, fresh, set aside, dropped]
	var cases := [
		["mark moved 34 m", L + "layout_moved.tscn", "ids_base.txt", true, 9, 0, 0, 0],
		["two marks renamed in the tree", L + "layout_renamed.tscn", "ids_base.txt", true, 9, 0, 0, 0],
		["three marks moved under a new group", L + "layout_regrouped.tscn", "ids_base.txt", true, 9, 0, 0, 0],
		["marks reordered", L + "layout_reordered.tscn", "ids_base.txt", true, 9, 0, 0, 0],
		["mark added", L + "layout_added.tscn", "ids_added.txt", true, 9, 1, 0, 0],
		["mark removed, id retired", L + "layout_removed.tscn", "ids_removed.txt", true, 8, 0, 0, 1],
		["mark removed, id NOT retired", L + "layout_removed.tscn", "ids_base.txt", false, 0, 0, 0, 0],
		["mark duplicated, id copied with it", L + "layout_duplicated.tscn", "ids_base.txt", false, 0, 0, 0, 0],
		["retired id used again", L + "layout_reused.tscn", "ids_removed.txt", false, 0, 0, 0, 0],
		["kind changed, ids.txt updated", L + "layout_kind_changed.tscn", "ids_kind_changed.txt", true, 8, 1, 1, 0],
		["kind changed, ids.txt NOT updated", L + "layout_kind_changed.tscn", "ids_base.txt", false, 0, 0, 0, 0],
		["layout re-saved by the engine", resaved, "ids_base.txt", true, 9, 0, 0, 0],
		["layout re-saved twice", resaved2, "ids_base.txt", true, 9, 0, 0, 0],
		["marks with a script of exported fields", L + "layout_script_marks.tscn", "ids_base.txt", true, 9, 0, 0, 0],
		["script marks re-saved by the engine", script_resaved, "ids_base.txt", true, 9, 0, 0, 0],
	]
	print("  case | bake check | by id: own/fresh/set aside/dropped/wrong | by node path: right/wrong/lost | by index: right/wrong/lost")
	for c in cases:
		var pl := World.read_layout(c[1])
		var ids := idlist(c[2])
		var errs := World.check(pl, ids)
		var cmp := _compare_keying(pl, by_path, by_index, base_pl.size())
		if not c[3]:
			var lr := load_bytes(bytes, pl, ids)
			check(not errs.is_empty() and lr[0] == null, c[0],
				"bake check failed as it must (%s); load refused too | path %s | index %s" % ["; ".join(errs), cmp[0], cmp[1]])
			continue
		var lr2 := load_bytes(bytes, pl, ids)
		if lr2[0] == null:
			check(false, c[0], "load failed: " + lr2[1])
			continue
		var s: Store = lr2[0]
		var t := tally(base, s, pl)
		var ok: bool = errs.is_empty() and t.own == c[4] and t.fresh == c[5] and aside_count(s) == c[6] \
			and s.dropped == c[7] and t.wrong == 0 and t.unload_leaked == 0
		check(ok, c[0], "bake ok | %d/%d/%d/%d/%d | path %s | index %s%s" % [t.own, t.fresh,
			aside_count(s), s.dropped, t.wrong, cmp[0], cmp[1],
			("  [" + "; ".join(s.report) + "]") if not s.report.is_empty() else ""])
	# Review 2, N4: reconcile from manifests alone. Per place the bake writes the list (status and
	# kind of each id) and the ids present (marks and parts) with their kinds; the load reads those
	# and nothing else, and must reach the same result as the load from the layouts.
	var m_cases := 0
	var m_bad: Array = []
	var part := {"id": "spike/part/cellar_gate", "kind": &"part", "node_path": "part(spike/part/cellar_gate)"}
	var mixes: Array = []
	for c in cases:
		if c[3]:
			mixes.append([c[0], World.read_layout(c[1]), idlist(c[2]), []])
	mixes.append(["with a part", base_pl, idlist("ids_parts.txt"), [part]])
	for mx in mixes:
		m_cases += 1
		var manifest := {"place": "spike", "list": [], "present": {}}
		for id in mx[2]:
			manifest.list.append(["retired" if mx[2][id].retired else "live", String(mx[2][id].kind), id])
		for p in mx[1] + mx[3]:
			manifest.present[p.id] = String(p.kind)
		var mpath := abs_out("manifest_spike.json")
		_put(mpath, JSON.stringify(manifest, "\t"))
		var mread = JSON.parse_string(FileAccess.get_file_as_string(mpath))
		var w := {}
		var ids_m := {}
		for row in mread.list:
			ids_m[row[2]] = {"kind": StringName(row[1]), "retired": row[0] == "retired"}
		for id in mread.present:
			w[id] = {"id": id, "kind": StringName(mread.present[id])}
		var from_m := Store.new()
		from_m.load_json_dict(SaveFile.validate(bytes).data, w, ids_m)
		var from_l: Store = load_bytes(bytes, mx[1], mx[2], true, mx[3])[0]
		var same_l: bool = from_l != null and from_m.records.keys() == from_l.records.keys() and from_m.set_aside.keys() == from_l.set_aside.keys() \
			and from_m.dropped == from_l.dropped and from_m.report == from_l.report
		if same_l:
			for id in from_l.records:
				if not same_fields(from_m.records[id].kept, from_l.records[id].kept) or not same_fields(from_m.records[id].rest, from_l.records[id].rest):
					same_l = false
		if not same_l:
			m_bad.append(mx[0])
	# A place not loaded: its manifest alone tells whether a set-aside entry fits again.
	var so := Store.new()
	seed_state(so)
	so.set_field("other_place/door/far_gate", &"door", "open", true)
	var lone: Store = load_bytes(save_bytes(so), base_pl, base_ids)[0]
	var other := {"place": "other_place", "list": [["live", "door", "other_place/door/far_gate"]], "present": {"other_place/door/far_gate": "door"}}
	var w2 := World.by_id(base_pl)
	var ids2 := base_ids.duplicate()
	for row in other.list:
		ids2[row[2]] = {"kind": StringName(row[1]), "retired": row[0] == "retired"}
	for id in other.present:
		w2[id] = {"id": id, "kind": StringName(other.present[id])}
	var back := Store.new()
	back.load_json_dict(SaveFile.validate(save_bytes(lone)).data, w2, ids2)
	check(m_bad.is_empty() and lone.set_aside.has("other_place/door/far_gate") and back.get_field("other_place/door/far_gate", "open") == true,
		"reconciling from the manifests alone (list plus present ids with kinds) gives the same result as from the layouts",
		"%d accepted cases the same field for field (failing: %s); a door of a place not loaded comes back from set-aside once that place's manifest lists it present" % [m_cases, str(m_bad)])
	var pl_r := world("layout_reused.tscn")
	var s3: Store = load_bytes(bytes, pl_r, idlist("ids_removed.txt"), false)[0]
	var got = s3.records.get("spike/creature/wolf_2")
	check(got != null and got.rest.get("health") == 3, "retired id used again, both checks skipped (shows the danger)",
		"the old wolf_2's health 3 is given to a different creature standing at %s; the witness cannot see it" % str(World.by_id(pl_r)["spike/creature/wolf_2"].position))


func _compare_keying(pl: Array, by_path: Dictionary, by_index: Dictionary, n_base: int) -> Array:
	var out := []
	for keying in [["node_path", by_path], ["index", by_index]]:
		var right := 0
		var wrong := 0
		for p in pl:
			var was = keying[1].get(p[keying[0]])
			if was == null:
				continue
			if was == p.id:
				right += 1
			else:
				wrong += 1
		out.append("%d/%d/%d" % [right, wrong, n_base - right - wrong])
	return out


func _resave(src: String, dst: String) -> String:
	var ps = ResourceLoader.load(src, "", ResourceLoader.CACHE_MODE_IGNORE)
	var root: Node = ps.instantiate()
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, dst)
	root.free()
	return dst


func _report_resave(src: String, once: String, twice: String) -> void:
	var a := FileAccess.get_file_as_string(src)
	var b := FileAccess.get_file_as_string(once)
	var c := FileAccess.get_file_as_string(twice)
	var la := Array(a.split("\n"))
	var changed := 0
	for line in b.split("\n"):
		if not la.has(line):
			changed += 1
	print("  re-save: %d lines -> %d lines, %d lines new; 'unique_id=' %d times after one re-save, %d after two; second identical to first: %s; comment lines kept: %s" % [
		la.size(), b.split("\n").size(), changed, b.count("unique_id="), c.count("unique_id="), str(b == c), str(b.contains("PROTOTYPE"))])


# ---------------------------------------------------------------- run: identity (review B1, B2, B3)

func _run_identity() -> void:
	var base_pl := world("layout_base.tscn")
	var base_ids := idlist("ids_base.txt")
	var kc_pl := world("layout_kind_changed.tscn")
	var kc_ids := idlist("ids_kind_changed.txt")
	# B1: a kind changed and changed back; one id holds a live record and a set-aside one.
	var base := Store.new()
	seed_state(base)
	var s1: Store = load_bytes(save_bytes(base), kc_pl, kc_ids)[0]
	var set_ok := s1.set_field(STAIR, &"barrel", "broken", true) and s1.set_field(STAIR, &"barrel", "witness", STAIR)
	var s2: Store = load_bytes(save_bytes(s1), kc_pl, kc_ids)[0]
	var s3: Store = load_bytes(save_bytes(s2), base_pl, base_ids)[0]
	var s4: Store = load_bytes(save_bytes(s3), kc_pl, kc_ids)[0]
	var both := func(s: Store, live_kind: StringName, aside_kind: String) -> bool:
		return s.records.has(STAIR) and s.records[STAIR].kind == live_kind and s.set_aside.has(STAIR) and s.set_aside[STAIR].has(aside_kind) and s.set_aside[STAIR].size() == 1
	check(set_ok and both.call(s2, &"barrel", "chest") and s2.get_field(STAIR, "broken") == true,
		"kind changed: the new barrel takes state while the chest's state is aside under the same id",
		"barrel set: %s; after a save and load: live %s broken=%s, aside %s [%s]" % [str(set_ok), s2.records[STAIR].kind,
			str(s2.get_field(STAIR, "broken")), str(s2.set_aside.get(STAIR, {}).keys()), "; ".join(s2.report.filter(func(x): return x.contains("under_the_stair")))])
	check(both.call(s3, &"chest", "barrel") and s3.get_field(STAIR, "opened") == true and both.call(s4, &"barrel", "chest") and s4.get_field(STAIR, "broken") == true,
		"kind changed back and forth: each state ends where it belongs, none lost",
		"back to chest: opened=%s, barrel aside; to barrel again: broken=%s, chest aside" % [str(s3.get_field(STAIR, "opened")), str(s4.get_field(STAIR, "broken"))])
	# B2: a maker set aside while its made things are loaded; made-ness by id form.
	var s := Store.new()
	seed_state(s)
	var d1 := s.make(SHAMAN, &"creature", "drop", &"drop")
	var d2 := s.make(SHAMAN, &"creature", "drop", &"drop")
	for d in [d1, d2]:
		s.set_field(d, &"drop", "item", &"bone")
		s.set_field(d, &"drop", "at", Vector3(8, 0, 9))
	var raised := s.make(SHAMAN, &"creature", "raise", &"creature")
	s.set_field(raised, &"creature", "defeated_for_good", false)
	var pchest := s.make(PARTY, &"party", "drop", &"chest")
	s.set_field(pchest, &"chest", "opened", false)
	var bytes := save_bytes(s)
	var sc: Store = load_bytes(bytes, world("layout_shaman_changed.tscn"), idlist("ids_shaman_changed.txt"))[0]
	var shaman_aside: bool = sc.set_aside.has(SHAMAN) and not sc.records.has(SHAMAN)
	var nxt := sc.make(SHAMAN, &"boss", "drop", &"drop")
	check(shaman_aside and sc.records.has(d1) and sc.records.has(d2) and nxt == SHAMAN + "#drop#4" and sc.collisions == 0,
		"a maker set aside keeps its count (the store's own table), so gives no id in use",
		"made before: %s, %s; maker aside: %s; its next drop: %s; collisions %d" % [d1, d2, str(shaman_aside), nxt, sc.collisions])
	var sb: Store = load_bytes(bytes, base_pl, base_ids)[0]
	check(sb.records.has(raised) and sb.records[raised].kind == &"creature" and sb.records.has(pchest) and sb.records[pchest].kind == &"chest" and not sb.set_aside.has(raised),
		"a made thing of a placed kind is told by its id, and loads",
		"%s (creature) and %s (chest) loaded; set aside: %d" % [raised, pchest, aside_count(sb)])
	# Lists as records (review 2, A5): conditions made with make(), ordered by a field.
	var sl := Store.new()
	var hero := PARTY + "/hero/1"
	sl.set_field(hero, &"hero", "name", "Ada")
	var conds: Array = []
	for i in 3:
		var cid := sl.make(hero, &"hero", "condition", &"condition")
		sl.set_field(cid, &"condition", "name", ["poisoned", "steadied", "chilled"][i])
		sl.set_field(cid, &"condition", "order", i)
		conds.append(cid)
	var body: Dictionary = sl.to_json_dict().body
	body.records[conds[1]].kept.order = "second"  # one entry made unreadable
	var sl2 := Store.new()
	sl2.load_json_dict(body, {}, {})
	var live1: int = sl2.ids_by_kind(&"condition").size()
	sl2.remove(conds[0])  # the list shrinks
	var c4 := sl2.make(hero, &"hero", "condition", &"condition")
	sl2.set_field(c4, &"condition", "name", "warded")
	sl2.set_field(c4, &"condition", "order", 0)
	var sl3: Store = load_bytes(save_bytes(sl2), [], {}, false)[0]
	check(live1 == 2 and sl2.set_aside.has(conds[1]) and c4 == hero + "#condition#4" and sl3.set_aside.has(conds[1])
		and not sl3.records.has(conds[1]) and sl3.ids_by_kind(&"condition").size() == 2,
		"a list as records: one unreadable entry set aside alone; after the list shrinks no stale entry comes back",
		"live after load %d, aside %s; new entry %s; after another save and load: live %s, aside still %s" % [
			live1, conds[1], c4, str(sl3.ids_by_kind(&"condition")), str(sl3.set_aside.keys())])
	# B3: parts, the place prefix, '#' in a written id, unloading by the record's place.
	var part := {"id": "spike/part/cellar_gate", "kind": &"part", "node_path": "part(spike/part/cellar_gate)"}
	var pids := idlist("ids_parts.txt")
	var e_with := World.check(base_pl, pids, "spike", [part])
	var e_without := World.check(base_pl, pids, "spike", [])
	var bad := base_pl.duplicate(true)
	bad[0].id = "gorge/chest/by_the_gate"
	bad[1].id = "spike/chest/under#the_stair"
	var e_bad := World.check(bad, base_ids, "spike")
	check(e_with.is_empty() and e_without.size() == 1 and e_bad.size() >= 4,
		"a part counts as present; an id outside its place or with '#' fails the bake",
		"with the part: %d errors; without: %s; bad ids: %s" % [e_with.size(), "; ".join(e_without), "; ".join(e_bad)])
	var sp := Store.new()
	seed_state(sp)
	sp.set_field(part.id, &"part", "open", true)
	var lp: Store = load_bytes(save_bytes(sp), base_pl, pids, true, [part])[0]
	check(lp != null and lp.get_field(part.id, "open") == true, "a part's state is keyed by its id like a mark's", "gate open after load: %s" % str(lp.get_field(part.id, "open")))
	var su := Store.new()
	su.set_field("gorge/creature/a", &"creature", "stood_at", Vector3.ONE)
	su.set_field("gorge_lower/creature/b", &"creature", "stood_at", Vector3.ONE)
	var walker := su.make(PARTY, &"party", "summon", &"summon")
	su.set_field(walker, &"summon", "health", 5)
	su.set_place(walker, "gorge")
	su.unload_place("gorge")
	check(su.get_field("gorge/creature/a", "stood_at") == null and su.get_field("gorge_lower/creature/b", "stood_at") == Vector3.ONE and not su.records.has(walker),
		"unloading 'gorge' clears what is in gorge, not gorge_lower, and follows a record's place",
		"gorge_lower kept: %s; the party's summon standing in gorge removed: %s" % [str(su.get_field("gorge_lower/creature/b", "stood_at") != null), str(not su.records.has(walker))])


# ---------------------------------------------------------------- run: made while playing

func _run_made() -> void:
	var pl := world("layout_base.tscn")
	var ids := idlist("ids_base.txt")
	var s := Store.new()
	seed_state(s)
	var made: Array = []
	for i in 2:
		var d := s.make(PARTY, &"party", "drop", &"drop")
		s.set_field(d, &"drop", "item", &"rusty_knife")
		s.set_field(d, &"drop", "at", Vector3(0.1 * (i + 1), 0.25, -3.3333333))
		made.append(d)
		made.append(s.make(SHAMAN, &"creature", "summon", &"summon"))
	made.append(s.make(made[1], &"summon", "summon", &"summon"))
	var saved := save_bytes(s)
	print("  made before the save: ", ", ".join(made))
	var after_a: Array = [s.make(PARTY, &"party", "drop", &"drop"), s.make(SHAMAN, &"creature", "summon", &"summon")]
	var s2: Store = load_bytes(saved, pl, ids)[0]
	var drops_back := 0
	var summons_back := 0
	for d in made:
		if d.contains("#drop#") and s2.records.has(d) and s2.records[d].kept == s.records[d].kept:
			drops_back += 1
		if d.contains("#summon#") and s2.records.has(d):
			summons_back += 1
	var after_b: Array = [s2.make(PARTY, &"party", "drop", &"drop"), s2.make(SHAMAN, &"creature", "summon", &"summon")]
	check(drops_back == 2 and summons_back == 0 and s2.collisions == 0 and after_b[0] == PARTY + "#drop#3" and after_b[1] == SHAMAN + "#summon#3",
		"made-while-playing ids after a save and load",
		"drops restored %d/2 exact; summons restored %d; next ids %s and %s (timeline A had made %s); collisions %d" % [
			drops_back, summons_back, after_b[0], after_b[1], ", ".join(after_a), s2.collisions])
	s2.rest()
	var after_rest := s2.make(SHAMAN, &"creature", "summon", &"summon")
	check(after_rest == SHAMAN + "#summon#4" and s2.collisions == 0, "a rest does not reset a maker's count", "after rest: %s" % after_rest)
	# A3: a made thing removed (picked up), its maker set aside: the removed id is not handed out again.
	var s3 := Store.new()
	seed_state(s3)
	var k1 := s3.make(SHAMAN, &"creature", "drop", &"drop")
	var k2 := s3.make(SHAMAN, &"creature", "drop", &"drop")
	for k in [k1, k2]:
		s3.set_field(k, &"drop", "item", &"bone")
	s3.remove(k2)
	s3.rest()
	var s3b: Store = load_bytes(save_bytes(s3), world("layout_shaman_changed.tscn"), idlist("ids_shaman_changed.txt"))[0]
	var k3 := s3b.make(SHAMAN, &"boss", "drop", &"drop")
	check(k3 == SHAMAN + "#drop#3" and s3b.set_aside.has(SHAMAN), "a removed made id is not handed out again, after a rest and with its maker set aside",
		"made %s and %s, removed the second; after rest, save and load (maker aside): next %s" % [k1, k2, k3])
	s2.unload_place("spike")
	var left := s2.records.keys().filter(func(i): return i.contains("#summon#"))
	check(left.is_empty() and s2.records.has(PARTY + "#drop#1"), "unload removes summons, keeps drops", "summons left %d" % left.size())
	var s4 := Store.new()
	seed_state(s4)
	var seen := {}
	var dup := 0
	for round in 50:
		for k in 4:
			var id := s4.make(PARTY, &"party", "drop", &"drop")
			s4.set_field(id, &"drop", "item", &"stone")
			s4.set_field(id, &"drop", "at", Vector3(k, 0, round))
			if seen.has(id):
				dup += 1
			seen[id] = true
		if round % 5 == 0:
			s4.rest()
		s4 = load_bytes(save_bytes(s4), pl, ids)[0]
	check(dup == 0 and seen.size() == 200 and s4.collisions == 0, "200 drops over 50 save-and-load rounds, with rests", "unique %d, duplicates %d" % [seen.size(), dup])


# ---------------------------------------------------------------- run: the three classes

func _run_classes() -> void:
	var s := Store.new()
	seed_state(s)
	var body := JSON.stringify(s.to_json_dict().body, "", true, true)
	check(not body.contains("stood_at") and body.contains("\"health\":3"), "lost-on-unload is never written", "body %d bytes" % body.length())
	s.rest([&"creature"])
	check(s.get_field("spike/creature/wolf_2", "health") == null and s.get_field("spike/creature/wolf_1", "defeated") == null
		and s.get_field("spike/creature/old_bear", "defeated_for_good") == true and s.get_field("spike/chest/by_the_gate", "opened") == true,
		"rest (of the kinds its owner names) clears reset-on-rest fields only", "wolf_2 health %s" % str(s.get_field("spike/creature/wolf_2", "health")))
	s.unload_place("spike")
	check(s.get_field("spike/creature/wanderer", "stood_at") == null and s.get_field("spike/door/cellar", "open") == true,
		"unload clears lost-on-unload fields only", "wanderer stood_at %s" % str(s.get_field("spike/creature/wanderer", "stood_at")))
	# Review 3, B-2: the unit of unloading is the place. Cells of a place unload one by one; the
	# place's lost-on-unload state goes only with its last cell.
	var sc := Store.new()
	seed_state(sc)
	for cell in ["0_0", "0_1", "1_0"]:
		sc.cell_loaded("spike", cell)
	sc.cell_unloaded("spike", "0_0")
	sc.cell_unloaded("spike", "0_1")
	var kept_mid = sc.get_field("spike/creature/wanderer", "stood_at")
	sc.cell_unloaded("spike", "1_0")
	check(kept_mid == Vector3(1.5, 0, 14.25) and sc.get_field("spike/creature/wanderer", "stood_at") == null and sc.get_field("spike/door/cellar", "open") == true,
		"cells unload one by one: lost-on-unload state stays until the place's last cell goes",
		"after 2 of 3 cells: wanderer at %s; after the last: %s" % [str(kept_mid), str(sc.get_field("spike/creature/wanderer", "stood_at"))])
	var bad := {"records": {"spike/creature/wolf_1": {"kind": "creature", "kept": {"health": 3}, "rest": {}}}}
	var s2 := Store.new()
	s2.load_json_dict(bad, World.by_id(world("layout_base.tscn")), idlist("ids_base.txt"))
	check(s2.set_aside.has("spike/creature/wolf_1"), "a field in the wrong class is set aside", "; ".join(s2.report))
	# A set-aside creature that comes back has its reset-on-rest fields cleared (rests passed).
	var s3 := Store.new()
	seed_state(s3)
	var d: Dictionary = s3.to_json_dict().body
	var raw = d.records["spike/creature/wolf_2"]
	d.records.erase("spike/creature/wolf_2")
	d.set_aside["spike/creature/wolf_2"] = {"creature": raw}
	var s4 := Store.new()
	s4.load_json_dict(d, World.by_id(world("layout_base.tscn")), idlist("ids_base.txt"))
	check(s4.records.has("spike/creature/wolf_2") and s4.records["spike/creature/wolf_2"].rest.is_empty() and s4.get_field("spike/creature/wolf_2", "witness") != null,
		"a record restored from set-aside comes back without its reset-on-rest fields", "rest fields %s" % str(s4.records["spike/creature/wolf_2"].rest))


# ---------------------------------------------------------------- run: types (review B4)

func _run_types() -> void:
	var s := Store.new()
	var c := &"creature"
	var w := "spike/creature/wolf_1"
	var tries := [["fear", NAN], ["fear", INF], ["fear", -INF], ["health", 9007199254740993], ["health", -9007199254740993],
		["health", -9223372036854775807 - 1], ["health", 9223372036854775807],
		["fear", 3], ["health", 3.0], ["stood_at", Vector3(NAN, 0, 0)], ["stood_at", Vector3(INF, 0, 0)], ["witness", &"wolf"]]
	var refused := 0
	for t in tries:
		if not s.set_field(w, c, t[0], t[1]):
			refused += 1
	var edge_ok := s.set_field(w, c, "health", 9007199254740992) and s.set_field(w, c, "fear", -0.0)
	check(refused == tries.size() and edge_ok, "set_field refuses NaN, infinities, whole numbers past 2^53 and wrong types, by name",
		"refused %d of %d; 2^53 and -0.0 accepted: %s; e.g. %s" % [refused, tries.size(), str(edge_ok), s.report[0]])
	# A bad value forced past set_field: the save is refused by name, nothing written.
	s.records[w].rest["fear"] = NAN
	var j := s.to_json_dict()
	check(not j.ok and j.errors[0].contains("fear"), "a non-finite value that got into the store stops the save, by name", "; ".join(j.errors))
	print("  engine, for the record: JSON.stringify(NAN) = %s, of INF = %s; {\"a\":1,\"a\":2} parses to %s" % [
		JSON.stringify({"a": NAN}), JSON.stringify({"a": INF}), str(JSON.parse_string("{\"a\":1,\"a\":2}"))])
	# Doubles through the store and the file, written as base64 of their 8 bytes.
	var sd := Store.new()
	var vals: Array = []
	for i in 5000:
		vals.append(float(i) / 3.0)
	vals.append_array([1e308, 5e-324, -0.0, 0.1 + 0.2, -1.0 / 7.0])
	for i in vals.size():
		sd.set_field("game/test/%d" % i, c, "fear", vals[i])
	var back: Store = load_bytes(save_bytes(sd), [], {}, false)[0]
	var off := 0
	for i in vals.size():
		if var_to_bytes(back.get_field("game/test/%d" % i, "fear")) != var_to_bytes(vals[i]):
			off += 1
	check(off == 0, "doubles come back bit for bit through the save", "%d of %d differ (5,000 of i/3, 1e308, the smallest subnormal, -0.0, 0.1+0.2, -1/7)" % [off, vals.size()])
	# Vector3 through the file: the parts are 32-bit and written as decimal text.
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var vs: Array = [Vector3(-0.0, 0.0, 1e-40), Vector3(3.4e38, -1.17549435e-38, 0.1)]
	for i in 5000:
		vs.append(Vector3(rng.randf_range(-1e4, 1e4), rng.randf_range(-1, 1) * pow(10.0, rng.randi_range(-30, 30)), rng.randf()))
	var vs_off := 0
	var sign_only := 0
	for v in vs:
		var back_v = Store.decode_value(JSON.parse_string(JSON.stringify(Store.encode_value(v, TYPE_VECTOR3), "", true, true)), TYPE_VECTOR3)[1]
		if var_to_bytes(back_v) != var_to_bytes(v):
			if back_v == v:
				sign_only += 1
			else:
				vs_off += 1
	check(vs_off == 0, "Vector3 parts come back exact except the sign of zero",
		"of %d vectors (5,000 seeded random over 60 decades, subnormal and extreme parts): %d differ in value, %d only in the sign of a zero" % [vs.size(), vs_off, sign_only])
	var bad_b64 := {"records": {"game/x": {"kind": "creature", "place": "", "kept": {}, "rest": {"fear": "AAAAAAAA+H8="}}}}
	var sx := Store.new()
	sx.load_json_dict(bad_b64, {}, {})
	check(sx.set_aside.has("game/x"), "a double whose bytes are NaN in a file is set aside", "; ".join(sx.report))


# ---------------------------------------------------------------- run: the file (review B6, A6, A7, A10)

func _gen_bytes(gen: int) -> PackedByteArray:
	var s := Store.new()
	seed_state(s)
	s.set_field(PARTY + "/hero/1", &"hero", "name", "gen%d" % gen)  # marks which save this is
	return save_bytes(s)


func _gen_of(r: Dictionary) -> int:
	if r.result != "loaded":
		return -1
	return int(String(r.data.records[PARTY + "/hero/1"].kept.name).substr(3))


func _put_bytes(p: String, b: PackedByteArray) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_buffer(b)
	f.close()


func _put(p: String, text: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _clear_dir(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for fn in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir + "/" + fn)


func _set_slot(dir: String, main_state: String, bak_state: String, tmp_state: String, g: Dictionary) -> void:
	_clear_dir(dir)
	var p := dir + "/slot.save"
	if main_state != "missing":
		_put_bytes(p, g["main_" + main_state])
	if bak_state != "missing":
		_put_bytes(p + ".bak", g["bak_" + bak_state])
	if tmp_state != "none":
		_put_bytes(p + ".tmp", g["tmp_" + tmp_state])


func _run_file() -> void:
	var dir := abs_out("file")
	DirAccess.make_dir_recursive_absolute(dir)
	_clear_dir(dir)
	var ops := FileOps.new()
	_put(dir + "/a.txt", "AAAA")
	_put(dir + "/b.txt", "BB")
	var e := DirAccess.rename_absolute(dir + "/a.txt", dir + "/b.txt")
	check(e == OK and FileAccess.get_file_as_string(dir + "/b.txt") == "AAAA" and not FileAccess.file_exists(dir + "/a.txt"),
		"DirAccess.rename_absolute onto an existing file (Linux)", "error %d, target holds the source's content, source gone" % e)
	# The rotation table: every mix of main, .bak and .tmp.
	var g1 := _gen_bytes(1)
	var g2 := _gen_bytes(2)
	var g9 := _gen_bytes(9)
	var flipped := g1.duplicate()
	flipped[g1.find(10) + 40] = flipped[g1.find(10) + 40] ^ 1
	var g3body := g2.slice(g2.find(10) + 1)
	var newer3 := SaveFile.wrap(g3body, 3, "json")
	var g := {"main_good": g2, "main_cut": g2.slice(0, g2.size() / 2), "main_newer": newer3,
		"main_badbody": SaveFile.wrap("this is not json".to_utf8_buffer(), 2, "json"),
		"bak_good": g1, "bak_damaged": flipped, "tmp_cut": g9.slice(0, g9.size() / 2), "tmp_complete": g9}
	var rows := 0
	var bad_rows: Array = []
	var table := {}
	for ms in ["good", "cut", "badbody", "newer", "missing"]:
		for bs in ["good", "damaged", "missing"]:
			for ts in ["none", "cut", "complete"]:
				rows += 1
				_set_slot(dir, ms, bs, ts, g)
				var r := SaveFile.read_slot(dir, "slot", ops)
				var want_gen := 2 if ms == "good" else (1 if bs == "good" and ms != "newer" else -1)
				var want_result := "newer" if ms == "newer" else ("loaded" if want_gen > 0 else ("empty" if ms == "missing" and bs == "missing" else "refused"))
				var w := SaveFile.write_slot(dir, "slot", _gen_bytes(3), ops)
				var main_after := SaveFile.read_slot(dir, "slot", ops)
				var bak_bytes := FileAccess.get_file_as_bytes(dir + "/slot.save.bak") if FileAccess.file_exists(dir + "/slot.save.bak") else PackedByteArray()
				var want_bak: PackedByteArray = g2 if ms == "good" else (g["bak_" + bs] if bs != "missing" else PackedByteArray())
				var kept_ok := true
				var kept_note := ""
				if ms == "cut" or ms == "badbody":
					kept_ok = FileAccess.get_file_as_bytes(dir + "/slot.save.damaged") == g["main_" + ms]
					kept_note = "; damaged main kept as .damaged"
				elif ms == "newer":
					kept_ok = FileAccess.get_file_as_bytes(dir + "/slot.save.from-format-3") == newer3
					kept_note = "; newer main kept as .from-format-3, byte for byte"
				var ok: bool = r.result == want_result and _gen_of(r) == want_gen and w.ok and _gen_of(main_after) == 3 \
					and main_after.from == "main" and bak_bytes == want_bak and not FileAccess.file_exists(dir + "/slot.save.tmp") and kept_ok
				table["%s|%s" % [ms, bs]] = "%s %s / next write: .bak %s%s" % [r.result, r.from, "old main" if ms == "good" else ("kept (%s)" % bs), kept_note]
				if not ok:
					bad_rows.append("%s/%s/%s: read %s %s gen %d, write %s" % [ms, bs, ts, r.result, r.from, _gen_of(r), str(w.steps)])
	check(bad_rows.is_empty(), "rotation table: main x .bak x .tmp, %d mixes, each read and then written" % rows,
		"rows failing: %d %s" % [bad_rows.size(), str(bad_rows)])
	for k in table:
		print("    main|bak %s -> %s" % [k, table[k]])
	# A write stopped after each step, from several starting states, with both kinds of rename.
	var stops := 0
	var stop_bad: Array = []
	for start in [["good", "good"], ["good", "missing"], ["cut", "good"], ["missing", "good"], ["missing", "missing"], ["badbody", "damaged"]]:
		for stop in [0, 1, 2, -1]:
			for refusing in [false, true]:
				stops += 1
				_set_slot(dir, start[0], start[1], "none", g)
				var o := FileOps.new()
				o.refuse_rename_onto_existing = refusing
				var before_gen := 2 if start[0] == "good" else (1 if start[1] == "good" else -1)
				SaveFile.write_slot(dir, "slot", _gen_bytes(3), o, stop)
				var r := SaveFile.read_slot(dir, "slot", o)
				var gen := _gen_of(r)
				var ok: bool = gen == 3 if stop == -1 else (gen == before_gen or (before_gen == -1 and r.result != "loaded"))
				if not ok:
					stop_bad.append("%s/%s stop %d refusing %s: %s gen %d" % [start[0], start[1], stop, str(refusing), r.result, gen])
	check(stop_bad.is_empty(), "a write stopped after each step: the newest good save always loads", "%d cases (6 starting states x 4 stop points x 2 rename behaviours); failing %s" % [stops, str(stop_bad)])
	# The fallback when a platform refuses to rename onto an existing file.
	_set_slot(dir, "good", "good", "none", g)
	var ro := FileOps.new()
	ro.refuse_rename_onto_existing = true
	var wr := SaveFile.write_slot(dir, "slot", _gen_bytes(3), ro)
	check(wr.ok and _gen_of(SaveFile.read_slot(dir, "slot", ro)) == 3 and FileAccess.get_file_as_bytes(dir + "/slot.save.bak") == g2,
		"rename onto an existing file refused (injected): fallback removes only the older .bak", str(wr.steps))
	# Review 2, N1: renames that fail for any reason (a file held open), at every rename call.
	var fr_cases := 0
	var fr_bad: Array = []
	var fr_note := {}
	for start in [["good", "good"], ["good", "missing"], ["cut", "good"], ["newer", "good"], ["missing", "good"], ["missing", "missing"]]:
		for mode in ["every", 1, 2, 3, 4]:
			for refusing in [false, true]:
				fr_cases += 1
				_set_slot(dir, start[0], start[1], "none", g)
				var o := FileOps.new()
				o.refuse_rename_onto_existing = refusing
				if mode is String:
					o.fail_every_rename = true
				else:
					o.fail_rename_call = mode
				var before := SaveFile.read_slot(dir, "slot", FileOps.new())
				var wf := SaveFile.write_slot(dir, "slot", _gen_bytes(3), o)
				var after := SaveFile.read_slot(dir, "slot", FileOps.new())
				var main_b := FileAccess.get_file_as_bytes(dir + "/slot.save") if FileAccess.file_exists(dir + "/slot.save") else PackedByteArray()
				var bak_b := FileAccess.get_file_as_bytes(dir + "/slot.save.bak") if FileAccess.file_exists(dir + "/slot.save.bak") else PackedByteArray()
				var good_left: bool = SaveFile.validate(main_b).ok or SaveFile.validate(bak_b).ok
				var newer_left: bool = start[0] != "newer" or main_b == newer3 or FileAccess.get_file_as_bytes(dir + "/slot.save.from-format-3") == newer3
				# Either the write succeeded (gen 3 loads), or it stopped: what loaded before still loads.
				var ok: bool = newer_left and ((wf.ok and _gen_of(after) == 3) or (not wf.ok and after.result == before.result and _gen_of(after) == _gen_of(before)))
				if start[0] != "missing" or start[1] != "missing":
					ok = ok and (good_left or start[0] == "newer" or (start[0] == "cut" and start[1] != "good"))
				if not ok:
					fr_bad.append("%s/%s fail %s refusing %s: write %s (%s), before %s gen %d, after %s gen %d" % [start[0], start[1], str(mode), str(refusing),
						str(wf.ok), wf.error, before.result, _gen_of(before), after.result, _gen_of(after)])
				if not wf.ok:
					fr_note[wf.error.get_slice(" (", 0).get_slice(";", 0)] = true
	check(fr_bad.is_empty(), "a rename that keeps failing, or fails at call 1, 2, 3 or 4: the write stops, a good main or .bak remains, the newest good save loads",
		"%d cases (6 starting states x 5 failure points x 2 rename behaviours); failing %s; stops seen: %s" % [fr_cases, str(fr_bad), " | ".join(fr_note.keys())])
	# Review 2, N2: a save from a newer build is kept as a named copy; a second one is not written over.
	_set_slot(dir, "newer", "good", "none", g)
	var rn := SaveFile.read_slot(dir, "slot", ops)
	var wn1 := SaveFile.write_slot(dir, "slot", _gen_bytes(3), ops)
	_put_bytes(dir + "/slot.save", newer3)
	var wn2 := SaveFile.write_slot(dir, "slot", _gen_bytes(4), ops)
	check(rn.result == "newer" and wn1.ok and FileAccess.get_file_as_bytes(dir + "/slot.save.from-format-3") == newer3 and FileAccess.get_file_as_bytes(dir + "/slot.save.bak") == g1
		and not wn2.ok and FileAccess.get_file_as_bytes(dir + "/slot.save") == newer3,
		"a save from a newer build: read gives 'newer' (not the older .bak); a write keeps it as a named copy; with a copy already kept, the write refuses",
		"read: %s (%s); first write: %s; second: %s" % [rn.result, "; ".join(rn.reasons), wn1.steps[-2], wn2.error])
	# Review 3, B-1: "newer" is told from magic and format alone. A format-3 save whose codec this
	# build does not know and whose checksum does not match (a newer format may change both).
	var odd_hdr := JSON.stringify({"magic": SaveFile.MAGIC, "format": 3, "codec": "other", "length": 5, "sha256": "0".repeat(64), "extra": true})
	var odd := (odd_hdr + "\n").to_utf8_buffer()
	odd.append_array("?????".to_utf8_buffer())
	_set_slot(dir, "missing", "good", "none", g)
	_put_bytes(dir + "/slot.save", odd)
	var ro3 := SaveFile.read_slot(dir, "slot", ops)
	var wo3 := SaveFile.write_slot(dir, "slot", _gen_bytes(3), ops)
	check(ro3.result == "newer" and wo3.ok and FileAccess.get_file_as_bytes(dir + "/slot.save.from-format-3") == odd and not FileAccess.file_exists(dir + "/slot.save.damaged"),
		"a newer format with an unknown codec and a checksum this build cannot check: newer, kept, never damaged",
		"read: %s (%s); write: %s" % [ro3.result, "; ".join(ro3.reasons), wo3.steps[-2]])
	# Review 3, A1: a main that exists but cannot be opened stops the write; it is not called damaged.
	_set_slot(dir, "good", "good", "none", g)
	var ou := FileOps.new()
	ou.unopenable = dir + "/slot.save"
	var wu := SaveFile.write_slot(dir, "slot", _gen_bytes(3), ou)
	check(not wu.ok and FileAccess.get_file_as_bytes(dir + "/slot.save") == g2 and FileAccess.get_file_as_bytes(dir + "/slot.save.bak") == g1
		and not FileAccess.file_exists(dir + "/slot.save.damaged"),
		"a main that cannot be opened (held by another program) stops the write; nothing moved", wu.error)
	# Review 3, A3: the newer save moved aside, the last rename fails and so does putting it back.
	_set_slot(dir, "newer", "good", "none", g)
	var on := FileOps.new()
	on.fail_rename_calls = [2, 3]
	var wnb := SaveFile.write_slot(dir, "slot", _gen_bytes(3), on)
	var rnb := SaveFile.read_slot(dir, "slot", ops)
	check(not wnb.ok and wnb.error.contains("slot.save.from-format-3") and rnb.result == "newer" and FileAccess.get_file_as_bytes(dir + "/slot.save.from-format-3") == newer3,
		"a newer save that cannot be put back: the stop names its file, and a read still says 'newer', not the older .bak",
		"write: %s; read: %s (%s)" % [wnb.error, rnb.result, "; ".join(rnb.reasons)])
	# Review 3, A4: a .bak.old left by a stopped write is read after .bak.
	_set_slot(dir, "cut", "missing", "none", g)
	_put_bytes(dir + "/slot.save.bak.old", g1)
	var rbo := SaveFile.read_slot(dir, "slot", ops)
	check(rbo.result == "loaded" and rbo.from == "older backup" and _gen_of(rbo) == 1,
		"a damaged main, no .bak, a good .bak.old: the read loads the .bak.old", "%s from %s; %s" % [rbo.result, rbo.from, "; ".join(rbo.reasons)])
	# Limits on what is read.
	_set_slot(dir, "good", "missing", "none", g)
	var rc := SaveFile.read_slot(dir, "slot", ops, 1000)
	check(rc.result == "refused" and rc.reasons[0].contains("over the limit"), "a file over the size limit is refused before it is read", "; ".join(rc.reasons))
	var hdr := func(t: String) -> String:
		var body := g2.slice(g2.find(10) + 1)
		var h := {"magic": SaveFile.MAGIC, "format": 2, "codec": "json", "length": body.size(), "sha256": SaveFile.sha256_hex(body)}
		var hs := JSON.stringify(h).replace("\"format\":2", t) if t.begins_with("\"format\"") else JSON.stringify(h).replace("\"codec\":\"json\"", t)
		var b := (hs + "\n").to_utf8_buffer()
		b.append_array(body)
		return SaveFile.unwrap(b).reason
	var r1: String = hdr.call("\"format\":\"2\"")
	var r2: String = hdr.call("\"format\":2.5")
	var r3: String = hdr.call("\"codec\":\"yaml\"")
	check(r1 != "" and r2 != "" and r3 != "", "header fields of the wrong type or an unknown codec are refused", "%s | %s | %s" % [r1, r2, r3])
	var ws := SaveFile.write_slot(dir, "../evil", g2, ops)
	check(not ws.ok and SaveFile.read_slot(dir, "Slot 1", ops).result == "refused", "slot names outside [a-z0-9_-] are refused", ws.error)
	var newer := SaveFile.wrap(g2.slice(g2.find(10) + 1), 3, "json")
	check(not SaveFile.unwrap(newer).ok and SaveFile.unwrap(newer).has("newer_format"), "a format-3 save is refused by a format-2 build, as newer, not damaged", SaveFile.unwrap(newer).reason)
	# Migration of the committed format-1 file.
	var v1 := FileAccess.get_file_as_bytes("res://fixtures/save_v1.save")
	var pl := world("layout_base.tscn")
	var ids := idlist("ids_base.txt")
	var lr := load_bytes(v1, pl, ids)
	if lr[0] == null:
		check(false, "format-1 file migrated", lr[1])
		return
	var sm: Store = lr[0]
	var ok1: bool = sm.get_field("spike/chest/by_the_gate", "opened") == true and sm.get_field("spike/creature/old_bear", "defeated_for_good") == true \
		and sm.records["spike/creature/wolf_2"].rest.get("health") == 3 and typeof(sm.get_field("spike/creature/wolf_2", "health")) == TYPE_INT \
		and sm.get_field("spike/creature/wanderer", "stood_at") == null and sm.set_aside.has("spike/creature/ghost")
	check(ok1, "format-1 file migrated (step with its own frozen table) and loaded", "records %d, set aside %d [%s]" % [sm.records.size(), aside_count(sm), "; ".join(sm.report)])
	var again: Store = load_bytes(save_bytes(sm), pl, ids)[0]
	var same := true
	for id in sm.records:
		if sm.records[id].kept.is_empty() and sm.records[id].rest.is_empty():
			continue
		if not again.records.has(id) or again.records[id].kept != sm.records[id].kept or again.records[id].rest != sm.records[id].rest:
			same = false
	check(same and aside_count(again) == aside_count(sm), "migrated save round-trips as format 2", "records %d" % again.records.size())


# ---------------------------------------------------------------- run: the field table (review B7)

func _run_table() -> void:
	var snap: Array = []
	for line in FileAccess.get_file_as_string("res://fixtures/field_table_v2.txt").split("\n"):
		if line.strip_edges() != "" and not line.begins_with("#"):
			snap.append(line.strip_edges())
	var live := SaveFile.table_changes(snap, Store.FIELDS, Store.REQUIRED)
	check(live.needs_step.is_empty() and live.added.is_empty(), "the live field table matches the committed snapshot of format 2",
		"%d fields in the snapshot" % snap.size())
	var changed := Store.FIELDS.duplicate(true)
	changed[&"creature"]["health"] = [Store.REST, TYPE_FLOAT]
	changed[&"chest"].erase("opened")
	changed[&"chest"]["is_open"] = [Store.KEPT, TYPE_BOOL]
	changed[&"creature"]["fear"] = [Store.KEPT, TYPE_FLOAT]
	changed.erase(&"shrine")
	changed[&"door"]["locked"] = [Store.KEPT, TYPE_BOOL]
	var c := SaveFile.table_changes(snap, changed, Store.REQUIRED)
	check(c.needs_step.size() == 5 and c.added.size() == 2, "a retype, a rename, a reclass and a removed kind each need a format step; an addition does not",
		"needs a step: %s | added: %s" % ["; ".join(c.needs_step), ", ".join(c.added)])
	# Review of Decision 12, C-1: required-ness and ranges are in the table text, so the check sees them.
	var more_req: Array = Store.REQUIRED.duplicate(true)
	more_req.append([PARTY, "facing"])
	var cr := SaveFile.table_changes(snap, Store.FIELDS, more_req)
	var ranged := Store.FIELDS.duplicate(true)
	ranged[&"chance"]["master_seed"] = [Store.KEPT, TYPE_INT, 1, 9007199254740991]
	var cg := SaveFile.table_changes(snap, ranged, Store.REQUIRED)
	check(cr.needs_step.size() == 1 and cr.needs_step[0].contains("made required") and cg.needs_step.size() == 1,
		"a field made required, or a range narrowed, with no step: the table check fails and asks for a step",
		"%s | %s" % ["; ".join(cr.needs_step), "; ".join(cg.needs_step)])
	# An example step 2 -> 3 under the record's rules, applied to a save of the base world.
	var s := Store.new()
	seed_state(s)
	var d: Dictionary = s.to_json_dict().body
	var r := _example_step_2_to_3(d)
	var o = r.data.records
	check(o["spike/chest/by_the_gate"].kept.get("is_open") == true and typeof(o["spike/creature/wolf_2"].rest.get("health")) == TYPE_STRING
		and o["spike/creature/shaman"].kept.has("fear") and not o.has("spike/shrine/head_of_the_fall") and r.data.set_aside.has("spike/shrine/head_of_the_fall")
		and r.report.size() > 0, "example step 2 to 3: renamed, retyped, reclassed, removed kind set aside with a reason",
		"; ".join(r.report))
	# Review 3, B-2 and A5: a place renamed (or merged), and an id renamed by hand, as a format step.
	var base_pl := world("layout_base.tscn")
	var base_ids := idlist("ids_base.txt")
	var sr := Store.new()
	seed_state(sr)
	var drop := sr.make(SHAMAN, &"creature", "drop", &"drop")
	sr.set_field(drop, &"drop", "item", &"bone")
	sr.set_field(drop, &"drop", "made_by", SHAMAN)
	var body: Dictionary = SaveFile.validate(save_bytes(sr)).data
	var moved := func(exact: Dictionary, places: Dictionary, retire: Array) -> Array:
		var pl: Array = base_pl.duplicate(true)
		for p in pl:
			p.id = SaveFile.rewrite_id(p.id, exact, places)
		var ids := {}
		for id in base_ids:
			ids[SaveFile.rewrite_id(id, exact, places)] = base_ids[id]
		for id in retire:
			ids[id] = {"kind": base_ids[id].kind, "retired": true}
		return [pl, ids]
	var landed := func(st: Store, exact: Dictionary, places: Dictionary) -> int:
		var n := 0
		for id in sr.records:
			var rec = sr.records[id]
			if rec.kept.is_empty() and rec.rest.is_empty():
				continue
			var nid := SaveFile.rewrite_id(id, exact, places)
			var got = st.records.get(nid)
			if got == null or got.kind != rec.kind:
				continue
			var ok := true
			for k in ["kept", "rest"]:
				for f in rec[k]:
					var want = SaveFile.rewrite_id(rec[k][f], exact, places) if SaveFile.RENAME_ID_FIELDS.has(f) else rec[k][f]
					if var_to_bytes(got[k].get(f)) != var_to_bytes(want):
						ok = false
			n += 1 if ok else 0
		return n
	var total := 0
	for id in sr.records:
		if not (sr.records[id].kept.is_empty() and sr.records[id].rest.is_empty()):
			total += 1
	# A: place 'spike' renamed 'vale'.
	var pa: Array = moved.call({}, {"spike": "vale"}, [])
	var errs_a := World.check(pa[0], pa[1], "vale")
	var no_step := Store.new()
	no_step.load_json_dict(body, World.by_id(pa[0]), pa[1])
	var with_step := Store.new()
	with_step.load_json_dict(SaveFile.step_rename_ids(body, {}, {"spike": "vale"}), World.by_id(pa[0]), pa[1])
	var next_a := with_step.make("vale/creature/shaman", &"creature", "drop", &"drop")
	check(errs_a.is_empty() and landed.call(with_step, {}, {"spike": "vale"}) == total and aside_count(with_step) == 0 and aside_count(no_step) > 0 and next_a == "vale/creature/shaman#drop#2",
		"a place renamed: without a step its state is set aside; a step rewriting the prefix brings every record home",
		"without the step: %d set aside; with it: %d of %d records own, %d set aside, the made drop now %s, the shaman's next drop %s" % [
			aside_count(no_step), landed.call(with_step, {}, {"spike": "vale"}), total, aside_count(with_step), SaveFile.rewrite_id(drop, {}, {"spike": "vale"}), next_a])
	# B: an id renamed by hand (wolf_1 to wolf_one); the old id retired in ids.txt.
	var ren := {"spike/creature/wolf_1": "spike/creature/wolf_one"}
	var pb: Array = moved.call(ren, {}, ["spike/creature/wolf_1"])
	var errs_b := World.check(pb[0], pb[1], "spike")
	var nb := Store.new()
	nb.load_json_dict(body, World.by_id(pb[0]), pb[1])
	var wb := Store.new()
	wb.load_json_dict(SaveFile.step_rename_ids(body, ren, {}), World.by_id(pb[0]), pb[1])
	check(errs_b.is_empty() and nb.dropped == 1 and nb.get_field("spike/creature/wolf_one", "defeated") == null
		and wb.dropped == 0 and wb.get_field("spike/creature/wolf_one", "defeated") == true and landed.call(wb, ren, {}) == total,
		"an id renamed by hand: retiring alone drops its state; a step that rewrites the id keeps it",
		"without the step: dropped %d, wolf_one defeated=%s; with it: dropped %d, defeated=%s, %d of %d own" % [
			nb.dropped, str(nb.get_field("spike/creature/wolf_one", "defeated")), wb.dropped, str(wb.get_field("spike/creature/wolf_one", "defeated")), landed.call(wb, ren, {}), total])


## Example only (the game has no format 3). Frozen with the step: what changed.
func _example_step_2_to_3(d: Dictionary) -> Dictionary:
	var out := {"records": {}, "set_aside": d.get("set_aside", {}).duplicate(true)}
	var report: Array = []
	for id in d.records:
		var r: Dictionary = d.records[id].duplicate(true)
		if r.kind == "shrine":  # kind removed: set aside whole, with a reason
			out.set_aside[id] = {"shrine": r.merged({"reason": "kind shrine removed in format 3"})}
			report.append("%s set aside: kind removed" % id)
			continue
		if r.kind == "chest" and r.kept.has("opened"):  # renamed
			r.kept["is_open"] = r.kept["opened"]
			r.kept.erase("opened")
		if r.kind == "creature":
			if r.rest.has("health"):  # int to double (written as 8 bytes, base64)
				r.rest["health"] = Store.encode_value(float(r.rest["health"]), TYPE_FLOAT)
			if r.rest.has("fear"):  # rest to kept
				r.kept["fear"] = r.rest["fear"]
				r.rest.erase("fear")
		out.records[id] = r
	report.append("%d records carried" % out.records.size())
	return {"data": out, "report": report}


# ---------------------------------------------------------------- run: formats

func _big(n: int) -> Dictionary:
	var recs := {}
	for i in n:
		var id := "place_%02d/chest/mark_%05d" % [i % 30, i]
		recs[id] = {"kind": &"chest", "kept": {"opened": i % 2 == 0, "count": i, "witness": id,
			"at": Vector3(i * 0.1, 1.5, -i * 0.25)}, "rest": {"health": float(i) / 3.0}}
	return {"records": recs}


const BIG_TYPES := {"opened": TYPE_BOOL, "count": TYPE_INT, "witness": TYPE_STRING, "at": TYPE_VECTOR3, "health": TYPE_FLOAT}


func _codec_enc(d: Dictionary) -> Dictionary:
	var recs := {}
	for id in d.records:
		var r = d.records[id]
		var o := {"kind": String(r.kind), "kept": {}, "rest": {}}
		for k in ["kept", "rest"]:
			for f in r[k]:
				o[k][f] = Store.encode_value(r[k][f], BIG_TYPES[f])
		recs[id] = o
	return {"records": recs}


func _codec_dec(d: Dictionary) -> Dictionary:
	var recs := {}
	for id in d.records:
		var r = d.records[id]
		var o := {"kind": StringName(r.kind), "kept": {}, "rest": {}}
		for k in ["kept", "rest"]:
			for f in r[k]:
				o[k][f] = Store.decode_value(r[k][f], BIG_TYPES[f])[1]
		recs[id] = o
	return {"records": recs}


func _run_formats() -> void:
	var methods := {
		"JSON, raw": [func(d): return JSON.stringify(d).to_utf8_buffer(), func(b): return JSON.parse_string(b.get_string_from_utf8())],
		"JSON, raw, full precision": [func(d): return JSON.stringify(d, "", true, true).to_utf8_buffer(), func(b): return JSON.parse_string(b.get_string_from_utf8())],
		"JSON + field-type codec": [func(d): return JSON.stringify(_codec_enc(d), "", true, true).to_utf8_buffer(), func(b): return _codec_dec(JSON.parse_string(b.get_string_from_utf8()))],
		"JSON + codec, gzip": [func(d): return JSON.stringify(_codec_enc(d), "", true, true).to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP),
			func(b): return _codec_dec(JSON.parse_string(b.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP).get_string_from_utf8()))],
		"var_to_bytes (no objects)": [func(d): return var_to_bytes(d), func(b): return bytes_to_var(b)],
		"var_to_bytes, gzip": [func(d): return var_to_bytes(d).compress(FileAccess.COMPRESSION_GZIP), func(b): return bytes_to_var(b.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP))],
		"JSON.from_native (no objects)": [func(d): return JSON.stringify(JSON.from_native(d, false), "", true, true).to_utf8_buffer(),
			func(b): return JSON.to_native(JSON.parse_string(b.get_string_from_utf8()), false)],
	}
	var probe := {"int": 3, "float_whole": 3.0, "float_tenth": 0.1, "third": 1.0 / 3.0, "vec": Vector3(0.1, 2, -3.3333333),
		"sname": &"chest", "big_2p53_plus_1": 9007199254740993, "int64_max": 9223372036854775807, "string": "x"}
	for m in methods:
		if m.contains("codec"):
			continue
		var back = methods[m][1].call(methods[m][0].call(probe))
		var row := []
		for k in probe:
			var v = back.get(k) if typeof(back) == TYPE_DICTIONARY else null
			row.append("%s:%s" % [k, "exact" if typeof(v) == typeof(probe[k]) and v == probe[k] else ("%s(%s)" % [type_string(typeof(v)), str(v)])])
		print("  types | %s | %s" % [m, ", ".join(row)])
	var changed := 0
	var changed_again := 0
	for i in 5000:
		var x := float(i) / 3.0
		var y = JSON.parse_string(JSON.stringify(x, "", true, true))
		if y != x:
			changed += 1
			if JSON.parse_string(JSON.stringify(y, "", true, true)) != y:
				changed_again += 1
	check(changed_again == 0, "doubles as JSON decimal text drift once at most (why the save writes them as 8 bytes)",
		"of 5,000 doubles i/3, %d came back one last bit off, %d changed again" % [changed, changed_again])
	# Review 2: the reader, not the writer, is the cause. Far more digits than a double needs still
	# come back off.
	var off25 := 0
	var off_sci := 0
	for i in range(1, 5001):
		var x := float(i) / 3.0
		if ("%.25f" % x).to_float() != x:
			off25 += 1
		if String.num_scientific(x).to_float() != x:
			off_sci += 1
	check(off25 > 0, "Godot's decimal reader is the cause: 25 decimals still come back off",
		"of 5,000 doubles i/3 (i = 1..5000): \"%%.25f\" then to_float off in %d; num_scientific then to_float off in %d" % [off25, off_sci])
	var data := _big(5000)
	var p := abs_out("formats.bin")
	print("  5,000 objects: method | bytes | write ms | read ms | round trip exact")
	for m in methods:
		var wt := []
		var rt := []
		var size := 0
		var exact := false
		for rep in 5:
			var t0 := Time.get_ticks_usec()
			var bytes := SaveFile.wrap(methods[m][0].call(data), 2, "json")
			_put_bytes(p, bytes)
			wt.append((Time.get_ticks_usec() - t0) / 1000.0)
			size = bytes.size()
			var t1 := Time.get_ticks_usec()
			var u := SaveFile.unwrap(FileAccess.get_file_as_bytes(p))
			var back = methods[m][1].call(u.body)
			rt.append((Time.get_ticks_usec() - t1) / 1000.0)
			exact = _same_big(data, back)
		wt.sort()
		rt.sort()
		print("    %s | %d | %.1f | %.1f | %s" % [m, size, wt[2], rt[2], str(exact)])


func _same_big(a: Dictionary, b) -> bool:
	if typeof(b) != TYPE_DICTIONARY or not b.has("records") or b.records.size() != a.records.size():
		return false
	for id in a.records:
		var x = a.records[id]
		var y = b.records.get(id)
		if y == null or typeof(y.kind) != typeof(x.kind):
			return false
		for k in ["kept", "rest"]:
			for f in x[k]:
				var v = y[k].get(f)
				if typeof(v) != typeof(x[k][f]) or v != x[k][f]:
					return false
	return true


# ---------------------------------------------------------------- run: safety (review B5)

const EVIL_SOURCE := "extends RefCounted\nvar payload = 1\nfunc _init():\n\tEngine.set_meta(\"code_ran\", true)\n"


func _ran() -> bool:
	var r := Engine.has_meta("code_ran")
	if r:
		Engine.remove_meta("code_ran")
	return r


func _run_safety() -> void:
	_put(abs_out("evil.gd"), "# PROTOTYPE - NOT FOR PRODUCTION\n" + EVIL_SOURCE)
	var evil_path := OUT + "/evil.gd"
	var gd = ResourceLoader.load(evil_path, "", ResourceLoader.CACHE_MODE_IGNORE)
	var obj = gd.new()
	_ran()
	var enc := var_to_bytes_with_objects(obj)
	var b64 := Marshalls.variant_to_base64(obj, true)
	var obj_text := "Object(RefCounted,\"script\":Resource(\"%s\"))" % evil_path
	var fp := abs_out("crafted_object.bin")
	var f := FileAccess.open(fp, FileAccess.WRITE)
	f.store_var(obj, true)
	f.close()
	var inst_dict = JSON.parse_string(JSON.stringify(inst_to_dict(obj)))
	# [what, callable that reads the crafted content]
	var doors := [
		["bytes_to_var_with_objects", func(): return bytes_to_var_with_objects(enc)],
		["bytes_to_var", func(): return bytes_to_var(enc)],
		["FileAccess.get_var(true)", func(): var g := FileAccess.open(fp, FileAccess.READ); var v = g.get_var(true); g.close(); return v],
		["FileAccess.get_var(false)", func(): var g := FileAccess.open(fp, FileAccess.READ); var v = g.get_var(false); g.close(); return v],
		["PackedByteArray.decode_var(0, true)", func(): return enc.decode_var(0, true)],
		["PackedByteArray.decode_var(0, false)", func(): return enc.decode_var(0, false)],
		["Marshalls.base64_to_variant(s, true)", func(): return Marshalls.base64_to_variant(b64, true)],
		["Marshalls.base64_to_variant(s, false)", func(): return Marshalls.base64_to_variant(b64, false)],
		["str_to_var(text naming a script)", func(): return str_to_var(obj_text)],
		["ConfigFile.parse(the same text as a value)", func(): var cf := ConfigFile.new(); cf.parse("[s]\nk=" + obj_text + "\n"); return cf.get_value("s", "k")],
		["dict_to_inst(a dictionary from JSON.parse_string)", func(): return dict_to_inst(inst_dict)],
		["JSON.to_native(.., true)", func(): return JSON.to_native(JSON.from_native(obj, true), true)],
		["JSON.to_native(.., false)", func(): return JSON.to_native(JSON.from_native(obj, true), false)],
		["Expression running str_to_var(text)", func(): var ex := Expression.new(); ex.parse("str_to_var(t)", ["t"]); return ex.execute([obj_text])],
		["ClassDB.instantiate(\"Node\")", func(): return ClassDB.instantiate("Node")],
	]
	var lines: Array = []
	var ran_by: Array = []
	for door in doors:
		_ran()
		var v = door[1].call()
		var ran := _ran()
		var made := typeof(v) == TYPE_OBJECT and v != null
		lines.append("%s -> %s%s" % [door[0], ("an object" if made else type_string(typeof(v))), (", SCRIPT RAN" if ran else "")])
		if ran or made:
			ran_by.append(door[0])
		if v is Node:
			v.free()
	for l in lines:
		print("    ", l)
	var expect_open := ["bytes_to_var_with_objects", "FileAccess.get_var(true)", "PackedByteArray.decode_var(0, true)",
		"Marshalls.base64_to_variant(s, true)", "str_to_var(text naming a script)", "ConfigFile.parse(the same text as a value)",
		"dict_to_inst(a dictionary from JSON.parse_string)", "JSON.to_native(.., true)", "Expression running str_to_var(text)", "ClassDB.instantiate(\"Node\")"]
	check(ran_by == expect_open, "each door that turns file contents into an object opens; each refusing form refuses",
		"made an object or ran a script: %s" % ", ".join(ran_by))
	# The chosen reader: JSON.parse_string and the field table.
	var crafted := "{\"records\": {\"spike/chest/by_the_gate\": {\"kind\": \"chest\", \"kept\": {\"opened\": %s, \"witness\": \"%s\"}}}}" % [
		JSON.stringify(JSON.from_native(obj, true)), obj_text.replace("\"", "\\\"")]
	_ran()
	var parsed = JSON.parse_string(crafted)
	var s := Store.new()
	s.load_json_dict(parsed, World.by_id(world("layout_base.tscn")), idlist("ids_base.txt"))
	check(not _ran() and typeof(parsed.records["spike/chest/by_the_gate"].kept.opened) == TYPE_DICTIONARY and s.set_aside.has("spike/chest/by_the_gate"),
		"a JSON save crafted to hold objects: plain data, refused by the field table", "; ".join(s.report))
	var tres := abs_out("crafted.tres")
	_put(tres, "[gd_resource type=\"Resource\" format=3]\n\n[sub_resource type=\"GDScript\" id=\"GDScript_1\"]\nscript/source = \"extends Resource\nfunc _init():\n\tEngine.set_meta(\\\"code_ran\\\", true)\n\"\n\n[resource]\nscript = SubResource(\"GDScript_1\")\n")
	_ran()
	ResourceLoader.load(tres, "", ResourceLoader.CACHE_MODE_IGNORE)
	check(_ran(), "a Resource file with a script inside runs it on load (why saves are not Resources)", "code ran: true")


# ---------------------------------------------------------------- run: lint (review B5: the allowlist)

## What save code may name: engine classes and members. Anything else of the form Class.member
## fails, and so does any name on the denylist, whatever its arguments.
const ALLOWED := ["FileAccess.open", "FileAccess.file_exists", "FileAccess.READ", "FileAccess.WRITE",
	"DirAccess.rename_absolute", "DirAccess.remove_absolute", "JSON.stringify", "JSON.parse_string",
	"HashingContext.new", "HashingContext.HASH_SHA256", "Marshalls.raw_to_base64", "Marshalls.base64_to_raw",
	"OS.delay_msec", "DirAccess.get_files_at"]
const DENIED := ["get_var", "bytes_to_var", "decode_var", "base64_to_variant", "str_to_var", "to_native",
	"dict_to_inst", "ConfigFile", "ResourceLoader", "load(", "PackedScene", "ClassDB", "Expression",
	"set_script", "source_code", "GDScript", "load_resource_pack", "instantiate", "call(", "callv",
	"execute", "get_node", "parse_expressions_for_values", "instance_from_id", "Engine.get_singleton",
	"call_deferred", "set_indexed", "get_indexed", "Callable(", ".script", "set_meta"]


## The line with its comment removed: a '#' starts a comment only outside a string.
func _code_part(line: String) -> String:
	var quote := ""
	var i := 0
	while i < line.length():
		var ch := line[i]
		if quote != "":
			if ch == "\\":
				i += 1
			elif ch == quote:
				quote = ""
		elif ch == "\"" or ch == "'":
			quote = ch
		elif ch == "#":
			return line.substr(0, i)
		i += 1
	return line


func _lint_text(text: String) -> Array:
	var out: Array = []
	# Any capitalised identifier followed by a member: OS.x, JSON.x, IP.x included. The file's own
	# constants (and the three save classes) are not engine names.
	var cls := RegEx.create_from_string("\\b([A-Z][A-Za-z0-9_]*)\\.([A-Za-z_][A-Za-z0-9_]*)")
	var own := {"Store": true, "SaveFile": true, "FileOps": true}
	for m in RegEx.create_from_string("(?m)^const ([A-Z][A-Za-z0-9_]*)").search_all(text):
		own[m.get_string(1)] = true
	var n := 0
	for line in text.split("\n"):
		n += 1
		var code := _code_part(line)
		if code.strip_edges() == "":
			continue
		for d in DENIED:
			var hit := code.contains(d)
			if d == "load(":
				hit = RegEx.create_from_string("(^|[^A-Za-z_])load\\(").search(code) != null
			if hit:
				out.append("line %d: denied '%s'" % [n, d])
		for m in cls.search_all(code):
			var name := m.get_string(1) + "." + m.get_string(2)
			if not ALLOWED.has(name) and not own.has(m.get_string(1)):
				out.append("line %d: '%s' is not on the allowlist" % [n, name])
	return out


func _run_lint() -> void:
	var found: Array = []
	for fn in DirAccess.get_files_at("res://persistence"):
		if fn.ends_with(".gd"):
			for v in _lint_text(FileAccess.get_file_as_string("res://persistence/" + fn)):
				found.append(fn + " " + v)
	check(found.is_empty(), "the save code folder (persistence/) names only allowed engine calls", "%s" % ("clean" if found.is_empty() else str(found)))
	var samples := ["var v = f.get_var(flag)", "var v = Marshalls.base64_to_variant(s, true)", "var c = ConfigFile.new()",
		"var r = load(path)", "var o = dict_to_inst(d)", "var e = Expression.new()", "var x = ResourceLoader.load(p)",
		"var n = ClassDB.instantiate(k)", "obj.call(name)", "var t = Time.get_ticks_usec()", "var p = JSON.to_native(d)",
		# Review 2, A2:
		"var id := \"%s#%s\" % [a, b]; var v := bytes_to_var(x)", "OS.execute(cmd, [])", "var q = OS.get_environment(k)",
		"var ip = IP.resolve_hostname(h)", "obj.call_deferred(m)", "obj.set_indexed(p, v)", "var c := Callable(o, m)",
		"var s = obj.script", "Engine.set_meta(k, v)"]
	var clean := ["var id := \"%s#%s\" % [a, b]  # a made id", "var t := JSON.stringify(d)  # not bytes_to_var(x)"]
	var false_hits := 0
	for smp in clean:
		if not _lint_text(smp).is_empty():
			false_hits += 1
	var caught := 0
	for smp in samples:
		if not _lint_text(smp).is_empty():
			caught += 1
	check(caught == samples.size() and false_hits == 0, "the check catches each barred call in a sample, whatever its arguments; a '#' inside a string hides nothing",
		"%d of %d caught; %d of %d clean lines flagged" % [caught, samples.size(), false_hits, clean.size()])
	# Review 2, A4: part ids are literal. The first argument of part( is a string literal, or a mark
	# id plus a literal; a sample of place scripts.
	var part_lit := RegEx.create_from_string("\\bpart\\(\\s*(\"[^\"%]*\"|mark_id\\s*\\+\\s*\"[^\"%]*\")\\s*[,)]")
	var part_any := RegEx.create_from_string("\\bpart\\(")
	var good_parts := ["part(\"gorge/gate/upper\", &\"door\")", "part(mark_id + \"/lid\", &\"chest\", true)"]
	var bad_parts := ["part(\"gorge/gate/%d\" % i, &\"door\")", "part(base + str(i), &\"door\")", "part(ids[i], &\"door\")"]
	var pl_ok := 0
	for t in good_parts:
		if part_lit.search(t) != null:
			pl_ok += 1
	for t in bad_parts:
		if part_any.search(t) != null and part_lit.search(t) == null:
			pl_ok += 1
	check(pl_ok == good_parts.size() + bad_parts.size(), "a text check tells a literal part id from a built one",
		"%d of %d samples told right (literal, mark id plus literal; a format string, a sum, a list item)" % [pl_ok, good_parts.size() + bad_parts.size()])


# ---------------------------------------------------------------- run: the store refilled in place (Decision 12)

## The store's whole content as text with sorted keys, every leaf through var_to_str, so two
## dumps are equal byte for byte exactly when the content is.
func _canon(v) -> String:
	if typeof(v) == TYPE_DICTIONARY:
		var keys: Array = v.keys()
		keys.sort_custom(func(x, y): return str(x) < str(y))
		var parts: Array = []
		for k in keys:
			parts.append(var_to_str(k) + ":" + _canon(v[k]))
		return "{" + ",".join(parts) + "}"
	if typeof(v) == TYPE_ARRAY:
		return "[" + ",".join(v.map(func(x): return _canon(x))) + "]"
	return var_to_str(v)


func _dump(st: Store) -> PackedByteArray:
	return _canon({"records": st.records, "set_aside": st.set_aside, "made_counts": st.made_counts, "report": st.report,
		"counters": [st.collisions, st.dropped, st.restored_from_set_aside, st.refused_values], "required": st.required,
		"cells": st.loaded_cells}).to_utf8_buffer()


## Runs each failure case against a store filled with known content; returns the cases where the
## result was not the expected one or the store changed.
func _failed_reads(dir: String, ops, w: Dictionary, ids: Dictionary, cases: Array) -> Array:
	var bad_cases: Array = []
	for c in cases:
		_clear_dir(dir)
		if c[1] != null:
			_put_bytes(dir + "/slot.save", c[1])
		var st := Store.new()
		_new_game(st, 42)
		seed_state(st)
		st.set_field("spike/door/cellar", &"door", "open", false)
		st.cell_loaded("spike", "0_0")
		var before := _dump(st)
		var rr := SaveFile.read(dir, "slot", ops, w, ids, st)
		if rr.result != c[2] or _dump(st) != before:
			bad_cases.append("%s: %s, store changed %s" % [c[0], rr.result, str(_dump(st) != before)])
	return bad_cases


const SEED_ID := "game/chance"
const MAX_SEED := 9007199254740991  # 2^53 - 1


func _new_game(st: Store, master_seed: int) -> bool:
	st.clear()
	st.require(SEED_ID, "master_seed")
	return st.set_field(SEED_ID, &"chance", "master_seed", master_seed)


func _run_inplace() -> void:
	var dir := abs_out("inplace")
	DirAccess.make_dir_recursive_absolute(dir)
	_clear_dir(dir)
	var ops := FileOps.new()
	var pl := world("layout_base.tscn")
	var ids := idlist("ids_base.txt")
	var w := World.by_id(pl)
	# The saved game: base state, a made drop, a set-aside entry, the master seed.
	var src := Store.new()
	_new_game(src, 123456789)
	seed_state(src)
	var drop := src.make(SHAMAN, &"creature", "drop", &"drop")
	src.set_field(drop, &"drop", "item", &"bone")
	src.set_field("other_place/door/far_gate", &"door", "open", true)
	var good := save_bytes(src)
	# 1. Fill in place: the caller's object, and a second reference taken before, see the load;
	# the content equals what the old read (a new store) gives for the same file.
	_put_bytes(dir + "/slot.save", good)
	var held := Store.new()
	_new_game(held, 7)
	var alias := held
	var r1 := SaveFile.read(dir, "slot", ops, w, ids, held)
	var old_way: Store = load_bytes(good, pl, ids)[0]
	old_way.required = held.required.duplicate(true)
	var same_obj: bool = is_same(alias, held) and alias.get_field(SEED_ID, "master_seed") == 123456789
	check(r1.result == "loaded" and same_obj and _dump(held) == _dump(old_way),
		"a read fills the store it is given, in place; the content equals the old read's new store",
		"result %s; a reference taken before sees master_seed %s; canonical dumps equal: %s (%d bytes); records %d, set aside %d" % [
			r1.result, str(alias.get_field(SEED_ID, "master_seed")), str(_dump(held) == _dump(old_way)), _dump(held).size(), held.records.size(), aside_count(held)])
	# 2. A failed read leaves the store exactly as it was.
	var body := good.slice(good.find(10) + 1)
	var text := body.get_string_from_utf8()
	var last_rec := text.rfind("\"spike/")  # inside the last placed record of the sorted body
	var broken_body := text.substr(0, last_rec + 20).to_utf8_buffer()  # valid up to it, cut inside it
	var no_seed := Store.new()
	seed_state(no_seed)
	var seed_bad: Dictionary = src.to_json_dict().body
	seed_bad.records[SEED_ID].kept.master_seed = -1  # outside its range: the record is set aside
	var flipped := good.duplicate()
	flipped[good.size() - 30] = flipped[good.size() - 30] ^ 1
	var cases := [
		["no save in the slot", null, "empty"],
		["an empty file", PackedByteArray(), "refused"],
		["a damaged file (one bit)", flipped, "refused"],
		["a newer build's save", SaveFile.wrap(body, 3, "json"), "newer"],
		["the body cut inside its last record, header and checksum made for the cut body (refused at the JSON parse)", SaveFile.wrap(broken_body, 2, "json"), "refused"],
		["no master seed", save_bytes(no_seed), "refused"],
		["a master seed outside its range", SaveFile.wrap(JSON.stringify(seed_bad, "", true, true).to_utf8_buffer(), 2, "json"), "refused"],
	]
	for cut in [1, 10, good.find(10), good.find(10) + 1, good.find(10) + body.size() / 2, good.size() - 1]:
		cases.append(["cut short at byte %d of %d" % [cut, good.size()], good.slice(0, cut), "refused"])
	var bad_cases := _failed_reads(dir, ops, w, ids, cases)
	check(bad_cases.is_empty(), "a failed read leaves the store exactly as it was (canonical dump, byte for byte)",
		"%d failure cases (no save, empty file, one bit flipped, newer build, the body cut inside its last record with a matching checksum, no master seed, a seed out of range, cut at 6 offsets); failing %s" % [cases.size(), str(bad_cases)])
	# Mutation check: a read that fills the given store as it goes must be caught, by the two cases
	# that fail after reconciliation (every other case fails before anything is filled).
	SaveFile.mutant_fill_as_you_go = true
	var mutant_bad := _failed_reads(dir, ops, w, ids, cases)
	SaveFile.mutant_fill_as_you_go = false
	var caught_names: Array = mutant_bad.map(func(x): return x.get_slice(":", 0))
	check(caught_names == ["no master seed", "a master seed outside its range"],
		"mutation: a read that fills as it goes fails the failed-read check, on the two cases refused after reconciliation",
		"failing under the mutant: %s" % str(mutant_bad))
	# 3. New game: clear() empties the same object.
	var ng := Store.new()
	seed_state(ng)
	var ng_alias := ng
	_new_game(ng, 99)
	check(is_same(ng, ng_alias) and ng_alias.records.size() == 1 and ng_alias.set_aside.is_empty() and ng_alias.made_counts.is_empty() and ng_alias.get_field(SEED_ID, "master_seed") == 99,
		"a new game clears the same store in place; a reference taken before sees it empty but for the new master seed",
		"records after: %s" % str(ng_alias.records.keys()))
	# 4. The master seed: written at new game, back after a save and load; range [0, 2^53 - 1].
	var round_ok: Array = []
	for v in [0, 1, MAX_SEED]:
		var a := Store.new()
		_new_game(a, v)
		_clear_dir(dir)
		SaveFile.write(dir, "slot", a, ops)
		var b := Store.new()
		b.require(SEED_ID, "master_seed")
		var rb := SaveFile.read(dir, "slot", ops, {}, {}, b)
		var got = b.get_field(SEED_ID, "master_seed")
		round_ok.append(rb.result == "loaded" and typeof(got) == TYPE_INT and got == v)
	var sr := Store.new()
	var refused: Array = [not sr.set_field(SEED_ID, &"chance", "master_seed", MAX_SEED + 1), not sr.set_field(SEED_ID, &"chance", "master_seed", -1)]
	check(not round_ok.has(false) and not refused.has(false), "the master seed: 0, 1 and 2^53 - 1 come back exactly through a save and load; 2^53 and -1 are refused",
		"round trips %s; refused %s (%s)" % [str(round_ok), str(refused), sr.report[0] if sr.report.size() > 0 else ""])
	# 5. write reads only the store and changes nothing in it.
	var sw := Store.new()
	_new_game(sw, 5)
	seed_state(sw)
	var before_w := _dump(sw)
	_clear_dir(dir)
	var w1 := SaveFile.write(dir, "one", sw, ops)
	var w2 := SaveFile.write(dir, "two", sw, ops)
	var f1 := FileAccess.get_file_as_bytes(dir + "/one.save")
	var f2 := FileAccess.get_file_as_bytes(dir + "/two.save")
	check(w1.ok and w2.ok and f1 == f2 and _dump(sw) == before_w, "write reads only the store: two writes of an unchanged store give byte-identical files, and the store is unchanged",
		"%d bytes each; identical %s; store unchanged %s" % [f1.size(), str(f1 == f2), str(_dump(sw) == before_w)])


# ---------------------------------------------------------------- run: older world

func _run_older() -> void:
	var added_pl := world("layout_added.tscn")
	var added_ids := idlist("ids_added.txt")
	var s := Store.new()
	seed_state(s)
	s.set_field("spike/chest/in_the_cellar", &"chest", "opened", true)
	s.set_field("spike/chest/in_the_cellar", &"chest", "witness", "spike/chest/in_the_cellar")
	s.set_field("other_place/door/far_gate", &"door", "open", true)
	var removed_pl := world("layout_removed.tscn")
	var removed_ids := idlist("ids_removed.txt")
	var s2: Store = load_bytes(save_bytes(s), removed_pl, removed_ids)[0]
	check(s2.set_aside.has("spike/chest/in_the_cellar") and s2.set_aside.has("other_place/door/far_gate") and s2.dropped == 1
		and tally(s, s2, removed_pl).own == 8, "save names ids this world lacks", "own %d, set aside %d, dropped %d" % [tally(s, s2, removed_pl).own, aside_count(s2), s2.dropped])
	var s3: Store = load_bytes(save_bytes(s2), added_pl, added_ids)[0]
	check(s3.get_field("spike/chest/in_the_cellar", "opened") == true and s3.restored_from_set_aside == 1 and s3.set_aside.has("other_place/door/far_gate"),
		"set-aside state comes back when its id is in the world again", "; ".join(s3.report))
	var base := Store.new()
	seed_state(base)
	var t := tally(base, load_bytes(save_bytes(base), added_pl, added_ids)[0], added_pl)
	check(t.fresh == 1 and t.own == 9 and t.wrong == 0, "save lacks an id the world now has", "own %d fresh %d" % [t.own, t.fresh])


# ---------------------------------------------------------------- run: kill (a measurement, not a test)

func _writer(dir: String, mode: String) -> void:
	var data := _big(5000)
	var gens: Array = []
	for gen in 2:
		data.records["place_00/chest/mark_00000"].kept.count = gen
		gens.append(SaveFile.wrap(JSON.stringify(_codec_enc(data), "", true, true).to_utf8_buffer(), 2, "json"))
	var ops := FileOps.new()
	ops.slow_ms = 2
	for gen in 3000:
		var b: PackedByteArray = gens[gen % 2]
		if mode == "atomic":
			SaveFile.write_slot(dir, "slot", b, ops)
		else:
			ops.write_bytes(dir + "/slot.save", b)


func _run_kill() -> void:
	var exe := OS.get_executable_path()
	var proj := ProjectSettings.globalize_path("res://")
	var kills := 16
	for mode in ["atomic", "naive"]:
		var dir := abs_out("kill_" + mode)
		DirAccess.make_dir_recursive_absolute(dir)
		_clear_dir(dir)
		var tally_k := {"main": 0, "backup": 0, "none": 0}
		var reasons := {}
		for k in kills:
			var pid := OS.create_process(exe, ["--headless", "--path", proj, "--", "--run", "writer", "--dir", dir, "--mode", mode])
			var waited := 0
			while not FileAccess.file_exists(dir + "/slot.save") and waited < 20000:
				OS.delay_msec(20)
				waited += 20
			OS.delay_msec(150 + (k * 97) % 400)
			OS.kill(pid)
			OS.delay_msec(150)
			var r := SaveFile.read_slot(dir, "slot", FileOps.new())
			if r.result == "loaded":
				tally_k[r.from] += 1
			else:
				tally_k.none += 1
			for x in r.reasons:
				reasons[x.split(":")[0] + ": " + x.split(":")[1].strip_edges().split(" ")[0]] = reasons.get(x.split(":")[0] + ": " + x.split(":")[1].strip_edges().split(" ")[0], 0) + 1
		var ok: bool = tally_k.none == 0 if mode == "atomic" else true
		check(ok, "process killed while saving, %s writes, %d kills" % [mode, kills],
			"main %d, older copy %d, nothing loadable %d; reasons seen %s" % [tally_k.main, tally_k.backup, tally_k.none, str(reasons)])
