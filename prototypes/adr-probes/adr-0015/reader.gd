# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# What the options reader rests on: duplicate keys, number kinds, odd numbers.
func _init():
	var texts: Array[String] = [
		'{"schema": 1, "knobs": {"a": 1, "a": 2}}',
		'{"schema": 1, "knobs": {"w": 60, "f": 60.5, "e": 6e1, "big": 1e400, "nz": -0}}',
		'{"schema": 1.0, "knobs": {}}',
		'{"schema": "1", "knobs": {}}',
	]
	for t in texts:
		var j := JSON.new()
		var err := j.parse(t)
		print("R: ", t, " -> err ", err, " data ", j.data)
		if err == OK and j.data is Dictionary:
			var k: Dictionary = j.data.get("knobs", {})
			for key in k:
				var v: Variant = k[key]
				print("R:   ", key, " type ", typeof(v), " finite ", (is_finite(v) if v is float else "-"), " whole ", (v == floor(v) if v is float else "-"))
			var s: Variant = j.data["schema"]
			print("R:   schema type ", typeof(s))
	quit()
