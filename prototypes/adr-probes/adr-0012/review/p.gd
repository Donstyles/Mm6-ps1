# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
class R extends RefCounted:
	var from: float = 0.0
	var slot: int = 0
	func state() -> int: return 1
func _init():
	var l := AudioEffectHardLimiter.new()
	print("limiter props: ", l.ceiling_db, " ", l.pre_gain_db, " ", l.release)
	var s := AudioEffectStereoEnhance.new(); print("pullout ", s.pan_pullout)
	var am = []
	for m in ClassDB.class_get_method_list("AudioServer"):
		var n: String = m.name
		if n.contains("device") or n.contains("driver") or n.contains("latency") or n.contains("mix"): am.append(n)
	print("AudioServer: ", am)
	print("driver ", AudioServer.get_driver_name() if AudioServer.has_method("get_driver_name") else "n/a", " out dev ", AudioServer.output_device, " list ", AudioServer.get_output_device_list())
	var r := R.new(); r.from = 2.0; print("from ok ", r.from, " state ", r.state())
	var i0 := AudioServer.bus_count
	AudioServer.add_bus(); AudioServer.set_bus_name(i0, "x_out")
	AudioServer.add_bus(); AudioServer.set_bus_name(i0+1, "x_out")
	print("dup name -> ", AudioServer.get_bus_name(i0+1))
	AudioServer.remove_bus(AudioServer.get_bus_index("x_out")); AudioServer.remove_bus(AudioServer.get_bus_index(AudioServer.get_bus_name(AudioServer.bus_count-1)))
	print("bus_count back ", AudioServer.bus_count)
	var p := AudioStreamPlayer.new(); p.bus = &"nope"; print("missing bus -> ", p.bus)
	p.pitch_scale = 0.0001; print("pitch 1e-4 -> ", p.pitch_scale)
	p.volume_linear = 0.5; print("vol_db ", p.volume_db)
	p.free()
	quit()
