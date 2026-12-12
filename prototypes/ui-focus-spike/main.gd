# PROTOTYPE - NOT FOR PRODUCTION
# Spike runner: --suite=q1|win|q2|q3|q4|q5|cost|demo  [--way=a|b|c] [--acc=none|mirror|override|server] [--silence=...]
extends Node

var args := {}
var passes := 0
var fails := 0
var notes: Array[String] = []
var shots_dir := ""


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "true"
	shots_dir = args.get("shots", "")
	print("ENGINE|", Engine.get_version_info().string, "|display=", DisplayServer.get_name(),
		"|acc_enabled=", get_tree().is_accessibility_enabled(), "|args=", args)
	await get_tree().process_frame
	if args.get("mouse_in", "true") == "true":
		# Headless has no OS pointer; tell the root viewport the pointer is inside (see Q3).
		get_viewport().notify_mouse_entered()
	var suite: String = args.get("suite", "q1")
	match suite:
		"q1": await Q1.new(self).run()
		"win": await Q1.new(self).win()
		"q2": await Q2.new(self).run(args.get("way", "a"), args.get("silence", "handled"), args.get("acc", "none"))
		"q3": await Q3.new(self).run()
		"q4": await Q4.new(self).run()
		"q5": await Q5.new(self).run(args.get("way", "b"), args.get("acc", "none"))
		"cost": await Q2.new(self).cost()
		"demo":
			await Demo.new(self).run(args.get("way", "b"), args.get("acc", "mirror"))
			return
	print("TOTAL|suite=", suite, "|pass=", passes, "|fail=", fails)
	get_tree().quit(0 if fails == 0 else 1)


func check(name: String, ok: bool, detail: Variant = "") -> void:
	if ok:
		passes += 1
	else:
		fails += 1
	print("%s|%s|%s" % ["PASS" if ok else "FAIL", name, str(detail)])


func obs(name: String, value: Variant) -> void:
	print("OBS|%s|%s" % [name, str(value)])


# ---------- synthetic events (Viewport.push_input: delivered at once, in order) ----------

func move(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	get_viewport().push_input(e)


func button(pos: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = pos
	e.global_position = pos
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	get_viewport().push_input(e)


func click(pos: Vector2) -> void:
	move(pos)
	button(pos, true)
	button(pos, false)


func key(k: Key, shift := false, ctrl := false) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.shift_pressed = shift
		e.ctrl_pressed = ctrl
		e.pressed = pressed
		get_viewport().push_input(e)


func joy_button(b: JoyButton) -> void:
	for pressed in [true, false]:
		var e := InputEventJoypadButton.new()
		e.device = 0
		e.button_index = b
		e.pressed = pressed
		get_viewport().push_input(e)


func joy_axis(axis: JoyAxis, v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.device = 0
	e.axis = axis
	e.axis_value = v
	get_viewport().push_input(e)


func type_text(t: String) -> void:
	for ch in t:
		for pressed in [true, false]:
			var e := InputEventKey.new()
			e.keycode = OS.find_keycode_from_string(ch.to_upper())
			e.unicode = ch.unicode_at(0)
			e.pressed = pressed
			get_viewport().push_input(e)


func frames(n := 1) -> void:
	for i in n:
		await get_tree().process_frame


## Saves a screenshot when a display is present; returns the image (or null when headless).
func shot(name: String) -> Image:
	if DisplayServer.get_name() == "headless":
		return null
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if shots_dir != "":
		DirAccess.make_dir_recursive_absolute(shots_dir)
		img.save_png(shots_dir.path_join(name + ".png"))
	return img


## Counts pixels close to `col` inside `r`.
static func count_col(img: Image, r: Rect2i, col: Color) -> int:
	var n := 0
	r = r.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var c := img.get_pixel(x, y)
			if abs(c.r - col.r) < 0.08 and abs(c.g - col.g) < 0.08 and abs(c.b - col.b) < 0.08:
				n += 1
	return n
