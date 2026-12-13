# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var recs: Array[ProbeRec3] = []
	var t0 := Time.get_ticks_usec()
	for i in 1000:
		recs.append(ProbeRec3.from_row({"tell": 0.5 + i, "acts": ["a", "b"]}))
	var t1 := Time.get_ticks_usec()
	print("1000 sealed records built: %d us" % (t1 - t0))
	var plain: Array[PlainRec] = []
	var getter: Array[ProbeRec] = []
	for i in 1000:
		var p := PlainRec.new(); p.tell = 1.0; plain.append(p)
		getter.append(ProbeRec.new(&"x", 1.0, 1, PackedFloat32Array()))
	for run in 2:
		var s := 0.0
		var a0 := Time.get_ticks_usec()
		for k in 100:
			for r in recs: s += r.tell
		var a1 := Time.get_ticks_usec()
		for k in 100:
			for r in getter: s += r.tell
		var a2 := Time.get_ticks_usec()
		for k in 100:
			for r in plain: s += r.tell
		var a3 := Time.get_ticks_usec()
		print("100k reads: setter-guarded %d us; getter %d us; plain %d us" % [a1 - a0, a2 - a1, a3 - a2])
	write_tell(recs[0])
	write_acts(recs[0])
	print("after writes: tell=%s acts=%s" % [recs[0].tell, recs[0].acts])
	quit()
func write_tell(r: ProbeRec3) -> void:
	r.tell = 99.0
func write_acts(r: ProbeRec3) -> void:
	r.acts.append(&"zzz")
