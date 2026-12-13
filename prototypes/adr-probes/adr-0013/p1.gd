# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init() -> void:
	print("P1|processor_name|", OS.get_processor_name())
	print("P1|processor_count|", OS.get_processor_count())
	print("P1|memory_info|", OS.get_memory_info())
	print("P1|os|", OS.get_name(), "|", OS.get_version(), "|", OS.get_version_alias())
	print("P1|adapter|", RenderingServer.get_video_adapter_name(), "|", RenderingServer.get_video_adapter_vendor(), "|", RenderingServer.get_video_adapter_api_version(), "|", RenderingServer.get_video_adapter_type())
	print("P1|driver_info|", OS.get_video_adapter_driver_info())
	print("P1|method|", RenderingServer.get_current_rendering_method(), "|", RenderingServer.get_current_rendering_driver_name())
	print("P1|engine|", Engine.get_version_info().string)
	print("P1|screen|", DisplayServer.screen_get_size(), "|", DisplayServer.screen_get_refresh_rate())
	print("P1|static_mem|", OS.get_static_memory_usage())
	print("P1|exe|", OS.get_executable_path())
	# cost of the timer read itself
	var n := 100000
	var t0 := Time.get_ticks_usec()
	var s := 0
	for i in n:
		s += Time.get_ticks_usec()
	var t1 := Time.get_ticks_usec()
	print("P1|ticks_usec_cost_ns|", float(t1 - t0) * 1000.0 / n)
	# 30 step-timer pairs a frame as a FrameTimer would: two reads and one array write per step
	var arr := PackedInt64Array(); arr.resize(32)
	var reps := 10000
	t0 = Time.get_ticks_usec()
	for r in reps:
		for k in 30:
			var a := Time.get_ticks_usec()
			arr[k] += Time.get_ticks_usec() - a
	t1 = Time.get_ticks_usec()
	print("P1|thirty_step_timing_us_per_frame|", float(t1 - t0) / reps)
	quit()
