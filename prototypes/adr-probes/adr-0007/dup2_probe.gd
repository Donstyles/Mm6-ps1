# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var rows: Array = []
	for i in 1000:
		rows.append({"id": "act_%d" % i, "look": "smash", "tell": 0.4 + i * 0.001, "rank": i % 5 + 1, "band_min": 0.0, "band_max": 3.0,
			"times": [1.0, 2.0, 3.0], "needs_line": true, "recovery": 1.2, "open": 0.4, "whiff_scale": 1.5, "rest": 0.0})
	var text := JSON.stringify({"schema": 1, "rows": rows}, "  ")
	for r in 3:
		var t0 := Time.get_ticks_usec()
		var a := DupKeys.find(text)
		var t1 := Time.get_ticks_usec()
		var b := DupKeys2.find(text)
		var t2 := Time.get_ticks_usec()
		print("char loop %d us (%d); regex %d us (%d)" % [t1 - t0, a.size(), t2 - t1, b.size()])
	var sample := "{\n \"a\": 1,\n \"b\": {\"a\": 2, \"c\": \"a\"},\n \"a\": 3,\n \"rows\": [{\"id\": \"x\"}, {\"id\": \"x\"}],\n \"s\": \"q\\\"uote:\", \"s\" : 1, \"t\": \"x{[\"\n}"
	print(DupKeys2.find(sample))
	print(DupKeys.find(sample))
	quit()
