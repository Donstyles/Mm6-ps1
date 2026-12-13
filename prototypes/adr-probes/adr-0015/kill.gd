# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# Writes settings.json forever by tmp, read back, rename main to .bak, rename tmp to main.
func _init():
	var d := "user://killrun"
	DirAccess.make_dir_recursive_absolute(d)
	var main := d + "/settings.json"
	var n := 0
	while true:
		n += 1
		var body := {"schema": 1, "knobs": {"n": n, "pad": "p".repeat(4000 + (n % 97) * 50)}, "end": true}
		var text := JSON.stringify(body, "\t", true)
		var w := FileAccess.open(main + ".tmp", FileAccess.WRITE)
		if w == null or not w.store_string(text): continue
		w.flush(); w.close()
		if FileAccess.get_file_as_string(main + ".tmp") != text: continue
		if FileAccess.file_exists(main):
			if DirAccess.rename_absolute(main, main + ".bak") != OK: continue
		DirAccess.rename_absolute(main + ".tmp", main)
