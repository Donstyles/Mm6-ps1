# PROTOTYPE - NOT FOR PRODUCTION
extends Node
var ticks_this_frame := 0
var frames := 0
var tick_hist := {}
var deltas := {}
var t_prev := 0
var real_us := PackedInt64Array()
var child := false
func _ready() -> void:
	var ua := OS.get_cmdline_user_args()
	child = ua.has("--bench-child")
	print("P3|feature_benchmark|", OS.has_feature("benchmark"))
	print("P3|role|", "child" if child else "parent", "|user_args|", ua, "|debug|", OS.is_debug_build(), "|static|", OS.get_static_memory_usage())
	if not child:
		var args := PackedStringArray(["--headless", "--fixed-fps", "60", "--", "--bench-child"])
		if OS.has_feature("editor") or not OS.has_feature("template"):
			args = PackedStringArray(["--headless", "--fixed-fps", "60", "--path", ProjectSettings.globalize_path("res://"), "--", "--bench-child"])
		var pid := OS.create_process(OS.get_executable_path(), args)
		print("P3|spawned pid|", pid)
		get_tree().quit()
		return
	t_prev = Time.get_ticks_usec()
func _physics_process(_d: float) -> void:
	if child: ticks_this_frame += 1
func _process(d: float) -> void:
	if not child: return
	var now := Time.get_ticks_usec()
	real_us.append(now - t_prev); t_prev = now
	# some work so frames are not free
	var s := 0
	for i in 20000: s += i
	frames += 1
	tick_hist[ticks_this_frame] = tick_hist.get(ticks_this_frame, 0) + 1
	var k := snappedf(d, 0.000001)
	deltas[k] = deltas.get(k, 0) + 1
	ticks_this_frame = 0
	if frames == 600:
		var arr := Array(real_us); arr.sort()
		print("P3|child frames|", frames, "|ticks per frame hist|", tick_hist, "|deltas|", deltas, "|real us median|", arr[300], "|static|", OS.get_static_memory_usage())
		var f := FileAccess.open(OS.get_executable_path().get_base_dir().path_join("p3_child.txt"), FileAccess.WRITE)
		if f: f.store_line("ticks %s deltas %s median_us %d" % [tick_hist, deltas, arr[300]]); f.close()
		get_tree().quit()
