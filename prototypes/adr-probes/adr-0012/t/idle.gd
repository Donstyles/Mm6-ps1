# PROTOTYPE - NOT FOR PRODUCTION
extends Node
func cpu_ticks() -> int:
	var s := FileAccess.get_file_as_string("/proc/self/stat").split(" ")
	return int(s[13]) + int(s[14])
func wait_s(s: float) -> void:
	var end := Time.get_ticks_usec() + int(s * 1e6)
	while Time.get_ticks_usec() < end:
		await get_tree().process_frame
func _ready() -> void:
	var mode := OS.get_cmdline_user_args()[1] if OS.get_cmdline_user_args().size() > 1 else "none"
	var names: Array[StringName] = []
	if mode == "pool":
		for v in 47:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, "s_v%02d" % v)
			AudioServer.set_bus_send(i, &"Master")
			AudioServer.add_bus_effect(i, AudioEffectPanner.new())
			names.append(StringName("s_v%02d" % v))
		var r := AudioServer.get_bus_index(&"s_v46")
		AudioServer.add_bus_effect(r, AudioEffectReverb.new())
		var l := AudioEffectHardLimiter.new()
		AudioServer.add_bus_effect(r, l)
		for k in 46:
			var p := AudioStreamPlayer.new()
			p.bus = names[k]
			add_child(p)
		var t := Time.get_ticks_usec()
		for k in 1000:
			for nm in names:
				AudioServer.get_bus_index(nm)
		print("get_bus_index per call us=", float(Time.get_ticks_usec() - t) / (1000.0 * names.size()))
		t = Time.get_ticks_usec()
		for k in 1000:
			for j in names.size():
				AudioServer.get_bus_name(j + 1)
		print("get_bus_name per call us=", float(Time.get_ticks_usec() - t) / (1000.0 * names.size()))
	await wait_s(1.0)
	var c0 := cpu_ticks()
	var t0 := Time.get_ticks_usec()
	await wait_s(8.0)
	var pct := float(cpu_ticks() - c0) / 100.0 / (float(Time.get_ticks_usec() - t0) / 1e6) * 100.0
	print("IDLE ", mode, " cpu % of one core=", snapped(pct, 0.1))
	get_tree().quit()
