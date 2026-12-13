# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var rows: Array = []
	for i in 1000:
		rows.append({"id": "act_%d" % i, "look": "smash", "tell": 0.4 + i * 0.001, "rank": i % 5 + 1, "band_min": 0.0, "band_max": 3.0,
			"times": [1.0, 2.0, 3.0], "needs_line": true, "recovery": 1.2, "open": 0.4, "whiff_scale": 1.5, "rest": 0.0})
	var text := JSON.stringify({"schema": 1, "rows": rows}, "  ")
	print("text bytes=%d lines=%d" % [text.to_utf8_buffer().size(), text.count("\n") + 1])
	for run in 3:
		var t0 := Time.get_ticks_usec()
		var j := JSON.new()
		j.parse(text)
		var t1 := Time.get_ticks_usec()
		var data: Dictionary = j.data
		var recs: Array[ProbeRec] = []
		for r in data["rows"]:
			var times: PackedFloat32Array = PackedFloat32Array(r["times"])
			recs.append(ProbeRec.new(StringName(r["id"]), float(r["tell"]), int(r["rank"]), times))
		var t2 := Time.get_ticks_usec()
		var dicts: Array[Dictionary] = []
		for r in data["rows"]:
			var d: Dictionary = r.duplicate(true)
			d["id"] = StringName(r["id"])
			d["rank"] = int(r["rank"])
			d.make_read_only()
			dicts.append(d)
		var t3 := Time.get_ticks_usec()
		var checks := 0
		for r in data["rows"]:
			for k in r:
				var v: Variant = r[k]
				if v is float:
					if v >= 0.0 and v <= 1000.0 and v == floor(v): checks += 1
				elif v is String:
					if (v as String).length() > 0: checks += 1
		var t4 := Time.get_ticks_usec()
		var dups := DupKeys.find(text)
		var t5 := Time.get_ticks_usec()
		print("run %d: parse %d us; 1000 records %d us; 1000 read-only dicts %d us; field checks %d us; dup-key scan %d us (found %d)" % [run, t1 - t0, t2 - t1, t3 - t2, t4 - t3, t5 - t4, dups.size()])
	# read cost
	var j := JSON.new(); j.parse(text)
	var recs2: Array[ProbeRec] = []
	var dicts2: Array[Dictionary] = []
	for r in j.data["rows"]:
		recs2.append(ProbeRec.new(StringName(r["id"]), float(r["tell"]), int(r["rank"]), PackedFloat32Array(r["times"])))
		dicts2.append(r)
	var plain: Array[PlainRec] = []
	for r in j.data["rows"]:
		var p := PlainRec.new(); p.tell = r["tell"]; plain.append(p)
	var s := 0.0
	var a0 := Time.get_ticks_usec()
	for k in 100:
		for rr in recs2: s += rr.tell
	var a1 := Time.get_ticks_usec()
	for k in 100:
		for dd in dicts2: s += dd["tell"]
	var a2 := Time.get_ticks_usec()
	for k in 100:
		for pp in plain: s += pp.tell
	var a3 := Time.get_ticks_usec()
	print("100k reads: getter record %d us; dictionary %d us; plain var %d us" % [a1 - a0, a2 - a1, a3 - a2])
	var m0 := OS.get_static_memory_usage()
	var many: Array[ProbeRec] = []
	for i in 10000:
		many.append(ProbeRec.new(&"x", 1.0, 1, PackedFloat32Array([1, 2, 3])))
	var m1 := OS.get_static_memory_usage()
	var manyd: Array[Dictionary] = []
	for i in 10000:
		manyd.append({"id": &"x", "tell": 1.0, "rank": 1, "times": [1.0, 2.0, 3.0]})
	var m2 := OS.get_static_memory_usage()
	print("memory per row (10,000 rows, 4 fields): record %d bytes; dictionary %d bytes" % [(m1 - m0) / 10000, (m2 - m1) / 10000])
	print("== dup scan correctness")
	print(DupKeys.find("{\n \"a\": 1,\n \"b\": {\"a\": 2, \"c\": \"a\"},\n \"a\": 3,\n \"rows\": [{\"id\": \"x\"}, {\"id\": \"x\"}]\n}"))
	print(DupKeys.find("{\"s\": \"q\\\"uote\", \"s\": 1}"))
	var pk := PackedFloat32Array([1, 2])
	pass
	pass
	quit()
