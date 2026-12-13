# PROTOTYPE - NOT FOR PRODUCTION
# Real-card kit for The Folded Kingdom: the main scene. Started with no arguments it shows a plain
# window, runs every step in measures.gd in turn (each in a fresh 960 by 540 SubViewport), writes
# ONE text file, folded-kingdom-measure.txt, shows where it is for five seconds and quits.
# Escape stops early (the file says so). It makes no network request and reads no file outside
# its own pack.
# Optional, for testing only: -- --out <folder> (where to write), --step-limit <seconds>.
extends Control

const KIT_VERSION := "2026-12-13.3 (the record as amended on the first and second runs)"
const FILE_NAME := "folded-kingdom-measure.txt"
const Measures := preload("res://measures.gd")
const QUIET_LIMIT_MS := 60000   # a step that draws no frame for this long has stopped on an error

# fn, title on screen, the measure names it fills (for NOT RUN lines if it never reports).
const STEPS := [
	["step_yardstick", "the light function against the yardstick", ["l1_yardstick"]],
	["step_s6", "the sun's shadow and the patch (s6)", ["s6_a", "s6_b", "s6_c", "s6_c_body"]],
	["step_c16b", "the shade patch (Criterion 16 b)", ["criterion_16b"]],
	["step_c15", "a light through a doorway (Criterion 15)", ["criterion_15"]],
	["step_c19", "fight cards (Criterion 19)", ["criterion_19a", "criterion_19b", "criterion_19c", "criterion_19d"]],
	["step_c13", "nine lights on one floor (Criterion 13)", ["criterion_13_nine", "criterion_13_eight"]],
	["step_cost_lights", "the cost of eight lights", ["verification_required_1"]],
	["step_cost_patch", "the cost of the patch and the skirt", ["criterion_16a"]],
	["step_cost_sun_indoors", "the cost of the sun's shadow indoors", ["verification_required_12"]],
	["step_s5", "instance uniforms (S5)", ["s5_instance_uniform_cap"]],
	["step_c25", "never past the shadow tone (Criterion 25)", ["criterion_25", "criterion_25_fixture_1", "criterion_25_fixture_2"]],
]
const ITEM_OF := {
	"l1_yardstick": "B1", "s6_a": "B1", "s6_b": "B1", "s6_c": "B1", "s6_c_body": "B1", "criterion_16b": "B1",
	"criterion_15": "B2", "criterion_19a": "B3", "criterion_19b": "B3", "criterion_19c": "B3", "criterion_19d": "B3",
	"criterion_13_nine": "B4", "criterion_13_eight": "B4", "verification_required_1": "B5", "criterion_16a": "B5",
	"verification_required_12": "B5", "s5_instance_uniform_cap": "B6", "criterion_25": "B7", "criterion_25_fixture_1": "B7", "criterion_25_fixture_2": "B7",
}

var args := {}
var title_label: Label
var count_label: Label
var last_label: Label
var preview: TextureRect
var stopping := false
var all_results: Array = []
var tex := {}
var feet_image: Image
var feet_tex: ImageTexture
var started_ms := 0


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	for i in a.size():
		if a[i].begins_with("--"):
			var v := "1"
			if i + 1 < a.size() and not a[i + 1].begins_with("--"):
				v = a[i + 1]
			args[a[i].substr(2)] = v
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	_build_ui()
	feet_image = Image.create(16, 4, false, Image.FORMAT_RGBAF)
	feet_tex = ImageTexture.create_from_image(feet_image)
	# The record's global shader values (ADR-0002 Decision 7 and Key Interfaces): the haze figures by
	# the look test's env_haze names, and the place's shadow tone. Set again in _reset_globals().
	RenderingServer.global_shader_parameter_add("haze_reach", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, Measures.HAZE_REACH)
	RenderingServer.global_shader_parameter_add("haze_curve", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, Measures.HAZE_CURVE)
	RenderingServer.global_shader_parameter_add("haze_most", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, Measures.HAZE_MOST)
	RenderingServer.global_shader_parameter_add("haze_tone_span", RenderingServer.GLOBAL_VAR_TYPE_VEC2, Measures.HAZE_TONE_SPAN)
	RenderingServer.global_shader_parameter_add("haze_near_rgb", RenderingServer.GLOBAL_VAR_TYPE_VEC3, Measures.HAZE_NEAR)
	RenderingServer.global_shader_parameter_add("haze_far_rgb", RenderingServer.GLOBAL_VAR_TYPE_VEC3, Measures.HAZE_FAR)
	RenderingServer.global_shader_parameter_add("shadow_keep", RenderingServer.GLOBAL_VAR_TYPE_VEC3, Measures.KEEP)
	RenderingServer.global_shader_parameter_add("mover_feet", RenderingServer.GLOBAL_VAR_TYPE_SAMPLER2D, feet_tex)
	RenderingServer.global_shader_parameter_add("mover_count", RenderingServer.GLOBAL_VAR_TYPE_INT, 0)
	RenderingServer.global_shader_parameter_add("patch_on", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	RenderingServer.global_shader_parameter_add("skirt_on", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	RenderingServer.global_shader_parameter_add("patch_reach_h", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.5)
	_make_textures()
	_run.call_deferred()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.11, 0.11, 0.12)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	title_label = _label("Measuring. This takes about 3 minutes. The window closes by itself.", 26, Vector2(40, 30))
	_label("Please leave this window open and do not minimise it. Escape stops early.", 18, Vector2(40, 72))
	count_label = _label("", 22, Vector2(40, 110))
	preview = TextureRect.new()
	preview.position = Vector2(40, 160)
	preview.size = Vector2(640, 360)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(preview)
	last_label = _label("", 20, Vector2(40, 560))
	last_label.size = Vector2(1200, 120)
	last_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _label(text: String, font_size: int, at: Vector2) -> Label:
	var l := Label.new()
	l.text = text
	l.position = at
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color(0.95, 0.95, 0.9))
	add_child(l)
	return l


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		stopping = true


func _img_tex(im: Image) -> ImageTexture:
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


# The joined spike's textures: paving and dressed stone (imported with the pack), skin, grey, and
# the fight cards' fire and smoke drawn here.
func _make_textures() -> void:
	for n in ["paving", "dressed"]:
		var t: Texture2D = load("res://textures/%s.png" % n)
		var im := t.get_image()
		im.decompress()
		im.clear_mipmaps()
		im.convert(Image.FORMAT_RGB8)
		tex[n] = _img_tex(im)
	var skin := Image.create(4, 4, false, Image.FORMAT_RGB8)
	skin.fill(Color(0.55, 0.40, 0.30))
	tex["skin"] = _img_tex(skin)
	var grey := Image.create(4, 4, false, Image.FORMAT_RGB8)
	grey.fill(Color(0.5, 0.5, 0.5))
	tex["grey"] = _img_tex(grey)
	var fire := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	var smoke := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var p := Vector2((x + 0.5) / 16.0 - 1.0, (y + 0.5) / 16.0 - 1.0)
			var r := p.length()
			var af := 1.0 - smoothstep(0.15, 0.95, r)
			fire.set_pixel(x, y, Color(1, 1, 1, af))
			var lump := 0.12 * sin(p.x * 7.0 + 1.3) * cos(p.y * 6.0 - 0.4) + 0.08 * sin(p.x * 13.0 + p.y * 11.0)
			var asm := (1.0 - smoothstep(0.25, 0.95, r + lump)) * 0.85
			smoke.set_pixel(x, y, Color(1, 1, 1, clampf(asm, 0.0, 1.0)))
	tex["fire"] = _img_tex(fire)
	tex["smoke"] = _img_tex(smoke)


func _reset_globals() -> void:
	Measures.haze_place()
	RenderingServer.global_shader_parameter_set("shadow_keep", Measures.KEEP)
	RenderingServer.global_shader_parameter_set("mover_count", 0)
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	RenderingServer.global_shader_parameter_set("skirt_on", 0.0)
	RenderingServer.global_shader_parameter_set("patch_reach_h", 0.5)
	RenderingServer.set_default_clear_color(Color(0.05, 0.05, 0.06))
	RenderingServer.directional_shadow_atlas_set_size(4096, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)


func _run() -> void:
	started_ms = Time.get_ticks_msec()
	var limit_ms := int(float(args.get("step-limit", "600")) * 1000.0)
	for si in STEPS.size():
		var step: Array = STEPS[si]
		if stopping:
			_not_run(step[2], "stopped by Escape before this step started")
			continue
		count_label.text = "%d of %d: %s" % [si + 1, STEPS.size(), step[1]]
		print("kit: step %d of %d %s" % [si + 1, STEPS.size(), step[0]])
		_reset_globals()
		var vp := SubViewport.new()
		vp.size = Vector2i(960, 540)
		vp.own_world_3d = true
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.msaa_3d = Viewport.MSAA_DISABLED
		add_child(vp)
		preview.texture = vp.get_texture()
		var m = Measures.new()
		m.tex = tex
		m.feet_image = feet_image
		m.feet_tex = feet_tex
		m.beat = Time.get_ticks_msec()
		vp.add_child(m)
		var t0 := Time.get_ticks_msec()
		m.call(step[0])
		var why := ""
		while not m.done:
			await get_tree().process_frame
			if stopping:
				why = "stopped by Escape while this step was running"
				break
			if Time.get_ticks_msec() - m.beat > QUIET_LIMIT_MS:
				why = "the step stopped (an error, or no frame drawn for %d s) before it finished" % (QUIET_LIMIT_MS / 1000)
				break
			if Time.get_ticks_msec() - t0 > limit_ms:
				why = "the step did not finish within %d s" % (limit_ms / 1000)
				break
		var got := {}
		for r in m.results:
			var rr: Dictionary = r.duplicate(true)
			if rr.verdict == "NOT RUN" and why != "":
				rr.reason = why + (" (numbers above are partial)" if rr.numbers.size() > 0 else "")
			rr["seconds"] = (Time.get_ticks_msec() - t0) / 1000.0
			all_results.append(rr)
			got[rr.name] = true
		for n in step[2]:
			if not got.has(n):
				all_results.append({"name": n, "item": ITEM_OF.get(n, "?"), "numbers": [], "condition": "", "verdict": "NOT RUN", "reason": why if why != "" else "the step gave no result for this measure"})
		print("kit: step %s ended after %.1f s %s" % [step[0], (Time.get_ticks_msec() - t0) / 1000.0, why])
		preview.texture = null
		vp.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	_write_and_quit()


func _not_run(names: Array, reason: String) -> void:
	for n in names:
		all_results.append({"name": n, "item": ITEM_OF.get(n, "?"), "numbers": [], "condition": "", "verdict": "NOT RUN", "reason": reason})


# ---------------------------------------------------------------- the file
func _machine_lines() -> PackedStringArray:
	var L := PackedStringArray()
	var mem := OS.get_memory_info()
	var drv := OS.get_video_adapter_driver_info()
	var types := ["other", "integrated", "discrete", "virtual", "cpu"]
	var at := RenderingServer.get_video_adapter_type()
	var api := RenderingServer.get_video_adapter_api_version()
	var scr := DisplayServer.window_get_current_screen()
	var hz := DisplayServer.screen_get_refresh_rate(scr)
	L.append("os: %s" % OS.get_name())
	L.append("os_version: %s" % OS.get_version())
	L.append("os_distribution: %s" % OS.get_distribution_name())
	L.append("processor: %s" % OS.get_processor_name())
	L.append("processor_count: %d" % OS.get_processor_count())
	L.append("memory_physical_mb: %d" % int(mem.get("physical", -1) / 1048576.0))
	L.append("memory_available_mb: %d" % int(mem.get("available", -1) / 1048576.0))
	L.append("adapter_name: %s" % RenderingServer.get_video_adapter_name())
	L.append("adapter_vendor: %s" % RenderingServer.get_video_adapter_vendor())
	L.append("adapter_type: %s" % (types[at] if at >= 0 and at < types.size() else str(at)))
	L.append("adapter_api_version: %s" % api)
	L.append("adapter_driver: %s" % (" ".join(drv) if drv.size() > 0 else "(not given)"))
	L.append("angle_in_use: %s" % ("yes" if api.findn("angle") >= 0 else "no"))
	L.append("screen: %d by %d" % [DisplayServer.screen_get_size(scr).x, DisplayServer.screen_get_size(scr).y])
	L.append("screen_refresh_hz: %s" % ("%.2f" % hz if is_finite(hz) and hz > 0.0 else "(not given)"))
	L.append("window: %d by %d" % [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y])
	L.append("vsync: %s" % ("off" if DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED else "on (mode %d)" % DisplayServer.window_get_vsync_mode()))
	L.append("world_frame: 960 by 540 (each measure draws into a picture of this size)")
	L.append("max_lights_per_object: %s" % str(ProjectSettings.get_setting("rendering/limits/opengl/max_lights_per_object")))
	return L


func _text() -> String:
	var L := PackedStringArray()
	var d := Time.get_date_dict_from_system(true)
	L.append("The Folded Kingdom: real-card measure")
	L.append("kit_version: %s" % KIT_VERSION)
	L.append("run_date_utc: %04d-%02d-%02d" % [d.year, d.month, d.day])
	L.append("godot: %s" % Engine.get_version_info().string)
	L.append("build: %s" % ("release export" if OS.has_feature("template_release") else ("debug export" if OS.has_feature("template") else "run from the editor binary")))
	L.append("renderer: %s" % RenderingServer.get_current_rendering_method())
	L.append("driver: %s" % RenderingServer.get_current_rendering_driver_name())
	L.append("")
	L.append("[machine]")
	L.append_array(_machine_lines())
	L.append("")
	L.append("[run]")
	L.append("stopped_early: %s" % ("yes, by Escape" if stopping else "no"))
	L.append("seconds: %.0f" % ((Time.get_ticks_msec() - started_ms) / 1000.0))
	var n := {"PASS": 0, "FAIL": 0, "INFORMATION": 0, "NOT RUN": 0}
	for r in all_results:
		n[r.verdict] = n.get(r.verdict, 0) + 1
	L.append("measures: %d (PASS %d, FAIL %d, INFORMATION %d, NOT RUN %d)" % [all_results.size(), n["PASS"], n["FAIL"], n["INFORMATION"], n["NOT RUN"]])
	for r in all_results:
		L.append("")
		L.append("[%s]" % r.name)
		L.append("item: %s" % r.item)
		for line in r.numbers:
			L.append("measured: %s" % line)
		if r.condition != "":
			L.append("pass_condition: %s" % r.condition)
		if r.has("seconds"):
			L.append("step_seconds: %.1f" % r.seconds)
		L.append("verdict: %s%s" % [r.verdict, (" (" + r.reason + ")") if r.reason != "" else ""])
	L.append("")
	L.append("[summary]")
	for r in all_results:
		L.append("%s: %s" % [r.name, r.verdict])
	L.append("")
	L.append("END OF FILE")
	return _scrub("\n".join(L) + "\n")


# Nothing that names the person: remove any of this machine's own paths if one slipped in.
func _scrub(t: String) -> String:
	var paths := [OS.get_executable_path(), OS.get_executable_path().get_base_dir(), OS.get_user_data_dir(),
		OS.get_data_dir(), OS.get_config_dir(), OS.get_cache_dir(), OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP),
		OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS), ProjectSettings.globalize_path("res://"), ProjectSettings.globalize_path("user://")]
	paths.sort_custom(func(x, y): return x.length() > y.length())
	for p in paths:
		if p.length() > 3:
			t = t.replace(p, "(a folder)")
	return t


func _out_dirs() -> Array:
	var dirs := []
	if args.has("out"):
		dirs.append(args["out"])
	if OS.has_feature("template"):
		var exe := OS.get_executable_path().get_base_dir()
		# a macOS app: beside the .app, not inside it
		var at := exe.find(".app/Contents/MacOS")
		if at >= 0:
			exe = exe.substr(0, at + 4).get_base_dir()
		dirs.append(exe)
	var desk := OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP)
	if desk != "":
		dirs.append(desk)
	dirs.append(OS.get_user_data_dir())
	return dirs


func _write_and_quit() -> void:
	var text := _text()
	var where := ""
	for dir in _out_dirs():
		var path: String = dir.path_join(FILE_NAME)
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f == null:
			continue
		f.store_string(text)
		f.close()
		where = path
		break
	count_label.text = "Finished." if not stopping else "Stopped early."
	if where != "":
		last_label.text = "The text file is here: " + where
		print("kit: wrote ", where)
	else:
		last_label.text = "The text file could not be written anywhere."
		print("kit: could not write the file")
	await get_tree().create_timer(5.0).timeout
	get_tree().quit()
