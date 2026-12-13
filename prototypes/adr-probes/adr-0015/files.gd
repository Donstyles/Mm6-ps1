# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func line(s): print("P: ", s)
func _init():
	line("user dir " + OS.get_user_data_dir())
	var d := "user://p15"
	DirAccess.make_dir_recursive_absolute(d)
	# 1 write, store returns
	var f := FileAccess.open(d + "/a.json", FileAccess.WRITE)
	line("open ok %s err %d" % [f != null, FileAccess.get_open_error()])
	line("store_string returns %s" % f.store_string("{\"schema\": 1}"))
	f.flush(); line("get_error after flush %d" % f.get_error()); f.close()
	var g := FileAccess.open(d + "/b.json", FileAccess.WRITE); g.store_string("{\"schema\": 2}"); g.close()
	# 2 rename over existing
	var e := DirAccess.rename_absolute(d + "/b.json", d + "/a.json")
	line("rename over existing -> %d, a holds %s, b exists %s" % [e, FileAccess.get_file_as_string(d + "/a.json"), FileAccess.file_exists(d + "/b.json")])
	e = DirAccess.rename_absolute(d + "/missing.json", d + "/a.json")
	line("rename missing source -> %d, a holds %s" % [e, FileAccess.get_file_as_string(d + "/a.json")])
	DirAccess.make_dir_recursive_absolute(d + "/adir")
	e = DirAccess.rename_absolute(d + "/a.json", d + "/adir")
	line("rename onto a directory -> %d, a exists %s" % [e, FileAccess.file_exists(d + "/a.json")])
	# 3 open failures
	var h := FileAccess.open(d + "/a.json/x.json", FileAccess.WRITE)
	line("open under a file: null %s err %d" % [h == null, FileAccess.get_open_error()])
	h = FileAccess.open(d + "/nodir/x.json", FileAccess.WRITE)
	line("open in missing dir: null %s err %d" % [h == null, FileAccess.get_open_error()])
	h = FileAccess.open(d + "/none.json", FileAccess.READ)
	line("open missing for read: null %s err %d" % [h == null, FileAccess.get_open_error()])
	var s := FileAccess.get_file_as_string(d + "/none.json")
	line("get_file_as_string missing: '%s' err %d" % [s, FileAccess.get_open_error()])
	# 4 full disk via /dev/full
	var full := FileAccess.open("/dev/full", FileAccess.WRITE)
	if full == null:
		line("/dev/full open failed %d" % FileAccess.get_open_error())
	else:
		var big := "x".repeat(100)
		var r1 := full.store_string(big)
		line("/dev/full store_string small -> %s, get_error %d" % [r1, full.get_error()])
		var r2 := full.store_string("y".repeat(70000))
		line("/dev/full store_string 70000 -> %s, get_error %d" % [r2, full.get_error()])
		full.flush(); line("/dev/full after flush get_error %d" % full.get_error())
		full.close()
	# 5 damaged JSON
	var cases := {"truncated": "{\"schema\": 1, \"knobs\": {\"a\": 1", "empty": "", "garbage": "\u0001\u0002zz", "array": "[1,2]", "bom": "﻿{\"schema\": 1}"}
	for k in cases:
		var p: String = d + "/" + str(k) + ".json"
		var w := FileAccess.open(p, FileAccess.WRITE); w.store_string(str(cases[k])); w.close()
		var t := FileAccess.get_file_as_string(p)
		var j := JSON.new(); var pe := j.parse(t)
		line("%s: len %d parse %d line %d msg '%s' type %d" % [k, t.length(), pe, j.get_error_line(), j.get_error_message(), typeof(j.data)])
	var wn := FileAccess.open(d + "/nul.json", FileAccess.WRITE); wn.store_buffer(PackedByteArray([123, 125, 0, 0])); wn.close()
	var tn := FileAccess.get_file_as_string(d + "/nul.json"); var jn := JSON.new(); line("trailing NUL bytes: len %d parse %d" % [tn.length(), jn.parse(tn)])
	# invalid utf8 bytes
	var w2 := FileAccess.open(d + "/bad8.json", FileAccess.WRITE); w2.store_buffer(PackedByteArray([123, 34, 97, 34, 58, 34, 0xff, 0xfe, 34, 125])); w2.close()
	var t2 := FileAccess.get_file_as_string(d + "/bad8.json")
	var j2 := JSON.new(); line("bad utf8: text '%s' parse %d" % [t2, j2.parse(t2)])
	# 6 stringify round trip
	var v := {"b": 0.15, "a": 1.0, "c": [true, "x"], "d": 1e-7, "e": 3.0}
	var js := JSON.stringify(v, "\t", true)
	line("stringify sorted: " + js.replace("\n", " | "))
	line("round trip 0.15 equal %s" % (JSON.parse_string(js)["b"] == 0.15))
	# 7 timing: tmp write, read back, parse, two renames
	var body := {"schema": 1, "knobs": {}}
	for i in 60: body["knobs"]["opt.n%d" % i] = 0.5 + i
	var rows := []
	for i in 80: rows.append({"action": "a%d" % i, "device": "keys", "slot": 1, "inputs": ["key:F"]})
	body["rows"] = rows
	var text := JSON.stringify(body, "\t", true)
	line("file bytes %d" % text.to_utf8_buffer().size())
	var t0 := Time.get_ticks_usec()
	var n := 50
	for i in n:
		var tw := FileAccess.open(d + "/s.json.tmp", FileAccess.WRITE); tw.store_string(text); tw.flush(); tw.close()
		var back := FileAccess.get_file_as_string(d + "/s.json.tmp")
		var jj := JSON.new(); jj.parse(back)
		if FileAccess.file_exists(d + "/s.json"): DirAccess.rename_absolute(d + "/s.json", d + "/s.json.bak")
		DirAccess.rename_absolute(d + "/s.json.tmp", d + "/s.json")
	line("write cycle mean usec %d" % ((Time.get_ticks_usec() - t0) / n))
	# 8 display server headless
	line("display " + DisplayServer.get_name())
	line("mode before %d vsync %d" % [DisplayServer.window_get_mode(), DisplayServer.window_get_vsync_mode()])
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	line("mode after %d vsync %d" % [DisplayServer.window_get_mode(), DisplayServer.window_get_vsync_mode()])
	quit()
