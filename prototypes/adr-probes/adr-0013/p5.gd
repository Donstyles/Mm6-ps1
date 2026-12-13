# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# Calibration loop: fixed mixed GDScript work, the same on every machine.
func _step(v: Vector3, k: int) -> Vector3:
	return Vector3(v.y + 0.5, v.z * 0.999, v.x + float(k & 7))
func _work(rounds: int) -> int:
	var acc := 0
	var d := {}
	var a := PackedFloat64Array(); a.resize(256)
	var v := Vector3(1, 2, 3)
	for r in rounds:
		for i in 256:
			a[i] = a[i] * 0.5 + float(i ^ r)
			v = _step(v, i)
		d[r & 1023] = int(a[r & 255]) + acc
		acc = (acc * 31 + int(v.x)) & 0xFFFFFF
	return acc
func _init() -> void:
	var rounds := int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size() > 0 else 20000
	for t in 5:
		var t0 := Time.get_ticks_usec()
		var r := _work(rounds)
		print("P5|rounds|", rounds, "|ms|", (Time.get_ticks_usec() - t0) / 1000.0, "|check|", r)
	quit()
