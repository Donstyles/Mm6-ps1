# PROTOTYPE - NOT FOR PRODUCTION
# Q5: failed loads (missing, truncated, wrong type), abandoning a load, requests nobody collects,
# and dependencies left cached by use_sub_threads.
extends RefCounted

const D := "res://data/"
var m

func run(main) -> void:
	m = main
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(D + "bad"))
	_write_truncated(D + "c_0_0/collision.res", D + "bad/trunc_collision.res")
	_write_truncated(D + "c_0_0/cell.scn", D + "bad/trunc_cell.scn")
	var g := FileAccess.open(D + "bad/garbage.res", FileAccess.WRITE)
	g.store_string("this is not a resource file at all\n")
	g.close()
	var cases := [
		["missing", D + "bad/does_not_exist.res", ""],
		["truncated .res", D + "bad/trunc_collision.res", ""],
		["truncated .scn", D + "bad/trunc_cell.scn", ""],
		["garbage text named .res", D + "bad/garbage.res", ""],
		["texture asked as PackedScene", D + "c_0_0/tex_0.res", "PackedScene"],
		["texture asked as PackedScene, sub_threads", D + "c_0_0/tex_1.res", "PackedScene"],
	]
	for c in cases:
		await _fail_case(c[0], c[1], c[2], c[0].ends_with("sub_threads"))
	await _abandon()
	await _sub_thread_deps()
	await _uncollected_at_exit()

func _write_truncated(src: String, dst: String) -> void:
	var b := FileAccess.get_file_as_bytes(src)
	var f := FileAccess.open(dst, FileAccess.WRITE)
	f.store_buffer(b.slice(0, b.size() / 2))
	f.close()

func _fail_case(label: String, path: String, hint: String, sub: bool) -> void:
	print("Q5|BEGIN|", label, "|frame=", m.frame)
	var f0: int = m.frame
	var err := ResourceLoader.load_threaded_request(path, hint, sub)
	var seq: Array[String] = []
	var last := -99
	var st := -1
	for i in 120:
		var pr := []
		st = ResourceLoader.load_threaded_get_status(path, pr)
		if st != last:
			seq.append("f%d:%s:%s" % [m.frame - f0, _st(st), str(pr)])
			last = st
		if st != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			break
		await m.process_frame
	var t := Time.get_ticks_usec()
	var res := ResourceLoader.load_threaded_get(path)
	var get_ms := (Time.get_ticks_usec() - t) / 1000.0
	var st_after := ResourceLoader.load_threaded_get_status(path)
	print("Q5|RESULT|", label, "|request_err=", error_string(err), "|statuses=", seq, "|get=",
		res.get_class() if res else "null", "|get_ms=", snappedf(get_ms, 0.01), "|status_after_get=", _st(st_after))
	print("Q5|END|", label)
	await m.process_frame

static func _st(s: int) -> String:
	return ["INVALID_RESOURCE", "IN_PROGRESS", "FAILED", "LOADED"][s] if s >= 0 and s < 4 else str(s)

# A place change during Loading: there is no cancel call; what does dropping a request cost?
func _abandon() -> void:
	var names := ClassDB.class_get_method_list("ResourceLoader", true).map(func(x): return x.name)
	print("Q5|ABANDON|ResourceLoader methods=", names)
	var p: String = D + "place_all.scn"
	var mem0 := Performance.get_monitor(Performance.MEMORY_STATIC)
	var err := ResourceLoader.load_threaded_request(p)
	var err2 := ResourceLoader.load_threaded_request(p)
	print("Q5|ABANDON|request=", error_string(err), "|same path again while in progress=", error_string(err2))
	# abandon: never collect; watch it finish and stay held
	var f0: int = m.frame
	while ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await m.process_frame
	print("Q5|ABANDON|finished anyway after frames=", m.frame - f0)
	for i in 120:
		await m.process_frame
	var mem1 := Performance.get_monitor(Performance.MEMORY_STATIC)
	print("Q5|ABANDON|120 frames later: status=", _st(ResourceLoader.load_threaded_get_status(p)), "|has_cached=",
		ResourceLoader.has_cached(p), "|static_mem_delta_MB=", snappedf((mem1 - mem0) / 1048576.0, 0.01))
	# a fresh request of the same path for the new place
	var err3 := ResourceLoader.load_threaded_request(p)
	var res := ResourceLoader.load_threaded_get(p)
	print("Q5|ABANDON|new request of the uncollected path=", error_string(err3), "|get=", res.get_class() if res else "null",
		"|status after get=", _st(ResourceLoader.load_threaded_get_status(p)))
	res = null
	await m.process_frame
	await m.process_frame
	print("Q5|ABANDON|after one get for three requests, dropped: has_cached=", ResourceLoader.has_cached(p),
		"|status=", _st(ResourceLoader.load_threaded_get_status(p)))
	var gets := 1
	while ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_LOADED and gets < 10:
		var x := ResourceLoader.load_threaded_get(p)
		x = null
		gets += 1
	await m.process_frame
	await m.process_frame
	print("Q5|ABANDON|gets needed to clear three requests=", gets, "|has_cached after=", ResourceLoader.has_cached(p),
		"|static_mem_delta_MB=", snappedf((Performance.get_monitor(Performance.MEMORY_STATIC) - mem0) / 1048576.0, 0.01))
	# collecting an in-progress request blocks the main thread until it is done
	for q in [D + "large/full.scn", D + "large/cell.scn"]:
		for sub in [false, true]:
			var t := []
			for rep in 5:
				await m.wait_uncached([q])
				var cached_before := ResourceLoader.has_cached(q)
				ResourceLoader.load_threaded_request(q, "", sub)
				var t0 := Time.get_ticks_usec()
				var r := ResourceLoader.load_threaded_get(q)
				t.append((Time.get_ticks_usec() - t0) / 1000.0)
				if cached_before:
					print("WARN|was cached")
				r = null
				await m.process_frame
				await m.process_frame
			m.stat("Q5|BLOCK|load_threaded_get right after request (blocks the main thread), %s sub=%s" % [q, sub], t)

# use_sub_threads: are the dependencies (the four textures of cell.scn) still cached after the
# scene is collected and every reference dropped? For how long, and does anything release them?
func _sub_thread_deps() -> void:
	var p: String = D + "c_2_2/cell.scn"
	var deps := []
	for d in ResourceLoader.get_dependencies(p):
		deps.append(d.get_slice("::", 2) if d.contains("::") else d)
	for sub in [false, true]:
		await m.wait_uncached(deps)
		ResourceLoader.load_threaded_request(p, "", sub)
		var r := ResourceLoader.load_threaded_get(p)
		r = null
		var held := []
		for wait in [1, 60, 300]:
			for i in wait:
				await m.process_frame
			held.append(deps.map(func(x): return ResourceLoader.has_cached(x)).count(true))
		print("Q5|SUBDEPS|sub=", sub, "|deps cached after 1/61/361 frames=", held, " of ", deps.size(),
			"|dep status=", _st(ResourceLoader.load_threaded_get_status(deps[0])))
		if sub:
			# collecting each dependency's own request releases it?
			for d in deps:
				var x := ResourceLoader.load_threaded_get(d)
				x = null
			await m.process_frame
			print("Q5|SUBDEPS|after load_threaded_get on each dependency and drop: cached=",
				deps.map(func(x): return ResourceLoader.has_cached(x)).count(true), "|status=",
				_st(ResourceLoader.load_threaded_get_status(deps[0])))

func _uncollected_at_exit() -> void:
	ResourceLoader.load_threaded_request(D + "c_2_1/full.scn")
	await m.process_frame
	await m.process_frame
	print("Q5|EXIT|one request left uncollected; engine output at quit follows")
