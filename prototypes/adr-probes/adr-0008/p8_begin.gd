# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P8: (a) cost of issuing every request of a 25-cell place in one call; (b) does the progress
# fraction of load_threaded_get_status move for a .res and a .scn.
func _initialize() -> void:
	run()
func run() -> void:
	await process_frame
	var paths: Array[String] = []
	for i in 25:
		for f in ["collision_0.res", "collision_1.res", "collision_2.res", "collision_3.res", "cell.scn", "nav_small.res", "nav_large.res", "nav_huge.res"]:
			paths.append("res://data/big/c%d/%s" % [i, f])
	var t0 := Time.get_ticks_usec()
	for p in paths: ResourceLoader.load_threaded_request(p, "", false)
	var t1 := Time.get_ticks_usec()
	print("P8|%d requests in one call: %d us" % [paths.size(), t1 - t0])
	# (b) poll fractions every 50 us until all done
	var seen := {}
	var left := paths.duplicate()
	var t2 := Time.get_ticks_usec()
	while not left.is_empty() and Time.get_ticks_usec() - t2 < 5000000:
		for p in left.duplicate():
			var prog := []
			var s := ResourceLoader.load_threaded_get_status(p, prog)
			var ext: String = p.get_extension()
			if not seen.has(ext): seen[ext] = {}
			seen[ext]["%.2f" % prog[0]] = true
			if s != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				ResourceLoader.load_threaded_get(p); left.erase(p)
		OS.delay_usec(50)
	print("P8|all in after %d us; fractions seen per kind: res %s, scn %s" % [Time.get_ticks_usec() - t2, seen.get("res", {}).keys(), seen.get("scn", {}).keys()])
	quit()
