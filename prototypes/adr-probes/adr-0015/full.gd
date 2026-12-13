# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init():
	var full := FileAccess.open("/dev/full", FileAccess.READ_WRITE)
	print("P: rw open null %s err %d" % [full == null, FileAccess.get_open_error()])
	if full:
		print("P: store small -> %s err %d" % [full.store_string("x".repeat(100)), full.get_error()])
		print("P: store 70000 -> %s err %d" % [full.store_string("y".repeat(70000)), full.get_error()])
		full.flush(); print("P: after flush err %d" % full.get_error())
		full.close()
	var path: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else ""
	if path != "":
		var f := FileAccess.open(path, FileAccess.WRITE)
		print("P: small fs open null %s err %d" % [f == null, FileAccess.get_open_error()])
		if f:
			var ok := f.store_string("z".repeat(200000))
			print("P: small fs store 200000 -> %s err %d" % [ok, f.get_error()])
			f.flush(); print("P: small fs flush err %d" % f.get_error()); f.close()
			print("P: small fs file length %d" % FileAccess.get_file_as_bytes(path).size())
	quit()
