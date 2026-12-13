## The picture test (period rendering story 013; ADR-0002 Validation 1). Draws each view in
## `tests/picture/views/*_view.gd` through `WorldDisplay`'s `WorldViewport`, sized 960 by 540 by
## `RenderBridge` from a 1920 by 1080 window, and compares the drawn picture with the view's kept
## picture in `tests/picture/kept/<view>.png` through `PictureMeasure`. A view passes at a mean
## difference under 2 in 255 with under 0.1% of pixels off by more than 12. A view it could not
## compare (no kept picture, a blank or missing drawing, a renderer that is not `gl_compatibility`
## or a driver that is not llvmpipe) is NOT RUN, never passed. The renderer is checked, never forced.
##
## Run it through `bash tests/picture/run_picture.sh` (xvfb). User arguments, after `--`:
##   --views DIR   the views folder (default `res://tests/picture/views/`)
##   --kept DIR    the kept pictures' folder and its `REPLACED.md` log (default `tests/picture/kept/`)
##   --only NAME   draw only that view
##   --keep NAME --reason TEXT   re-keep one view on purpose: draws it twice, keeps it only when the
##                 two draws agree within 1 step (the look test's yardstick), and appends the date,
##                 the view and the reason to the log. Never done by a normal run.
##   --other METHOD  the other renderer's run (story 027; ADR-0002 Validation 2, ADVISORY): the
##                 engine must have been started with `--rendering-method METHOD` (checked). Each
##                 view is drawn with the sun's `shadow_blur` at `OTHER_SHADOW_BLUR`; under `mobile`
##                 each unmarked view is compared with its Compatibility kept picture at a mean under
##                 3 in 255 (`PictureMeasure.judge_other`), a view marked `HAS_DYNAMIC_LIGHT` or
##                 `HAS_ADDITIVE_EFFECT` is drawn and listed as not compared; under `forward_plus`
##                 every view is drawn once and none is compared (Decision 3). Nothing is kept.
## Exit: 0 every view passed (or the view was kept), 1 a view failed or the arguments were wrong,
## 2 no view failed but at least one was NOT RUN (or the keep was refused for the renderer).
extends SceneTree

const VIEWS_DIR: String = "res://tests/picture/views/"
const KEPT_DIR: String = "res://tests/picture/kept/"
const LOG_NAME: String = "REPLACED.md"
const VIEW_SUFFIX: String = "_view.gd"
## The rig's window: 16:9 at 1080 lines, so the bridge sizes the world viewport 960 by 540.
const WINDOW: Vector2i = Vector2i(1920, 1080)
const SETTLE_FRAMES: int = 8
## The look test's yardstick: two draws of one view differ by at most 1 step before it is kept.
const YARDSTICK_MOST: int = 1
## ADR-0002 Decision 3: under Mobile and Forward+ a sun's `shadow_blur` of 0.7 matches
## Compatibility's edge; the other renderer's run sets it on every sun a view makes (story 027).
const OTHER_SHADOW_BLUR: float = 0.7
## The other renderer that is compared with the kept pictures; any other is drawn only (Decision 3).
const OTHER_COMPARED: String = "mobile"
const LOG_HEADER: String = "# Kept pictures: the replacement log\n\nEach line is one picture kept on purpose with `bash tests/picture/run_picture.sh --keep <view> --reason \"...\"` (period rendering story 013; ADR-0002 Validation 1: kept pictures are replaced only with a written reason). A normal run never writes here.\n\n"

var _display: WorldDisplay = null
var _bridge: RenderBridge = null
var _other: String = ""


func _initialize() -> void:
	_run()


func _run() -> void:
	var options: Dictionary = _parse(OS.get_cmdline_user_args())
	if options.has("error"):
		print("PICTURE RUN FAILED: %s" % options["error"])
		quit(1)
		return
	var method: String = RenderingServer.get_current_rendering_method()
	var adapter: String = RenderingServer.get_video_adapter_name()
	print("PICTURE info: renderer %s, driver %s, adapter '%s'" % [method, RenderingServer.get_current_rendering_driver_name(), adapter])
	var views: Dictionary = _views(options["views"], options["only"])
	if views.is_empty():
		print("PICTURE RUN FAILED: no view matched in %s" % options["views"])
		quit(1)
		return
	_other = options["other"]
	if _other != "" and method != _other:
		print("PICTURE RUN FAILED: --other %s, but the engine runs '%s' (start it with --rendering-method %s)" % [_other, method, _other])
		quit(1)
		return
	var problem: String = PictureMeasure.renderer_problem(method, adapter)
	if problem == "" or _other != "":
		_set_up()
	var code: int = 0
	if _other != "":
		code = await _other_all(options, views, method)
	elif options["keep"] != "":
		code = await _keep(options, views, method, adapter, problem)
	else:
		code = await _compare_all(options, views, method, adapter, problem)
	await process_frame
	await process_frame
	_tear_down()
	quit(code)


func _compare_all(options: Dictionary, views: Dictionary, method: String, adapter: String, problem: String) -> int:
	var passed: int = 0
	var failed: int = 0
	var not_run: int = 0
	for name: String in views:
		var drawn: Image = null if problem != "" else await _draw(views[name])
		var verdict: Dictionary = PictureMeasure.judge(name, _load_kept(options["kept"], name), drawn, method, adapter)
		print(verdict["line"])
		if verdict.has("mean"):
			print("PICTURE info view %s: mean=%.4f share_over=%.6f worst=%d" % [name, verdict["mean"], verdict["share_over"], verdict["worst_diff"]])
		match verdict["status"]:
			PictureMeasure.PASS: passed += 1
			PictureMeasure.FAIL: failed += 1
			_: not_run += 1
	print("PICTURE SUMMARY: %d views, %d passed, %d failed, %d not run" % [views.size(), passed, failed, not_run])
	if failed > 0:
		return 1
	return 2 if not_run > 0 else 0


# The other renderer's run (story 027): every view drawn; under Mobile the unmarked ones compared.
func _other_all(options: Dictionary, views: Dictionary, method: String) -> int:
	var counts: Dictionary = {PictureMeasure.PASS: 0, PictureMeasure.FAIL: 0, PictureMeasure.NOT_RUN: 0, PictureMeasure.NOT_COMPARED: 0}
	var left_out: PackedStringArray = PackedStringArray()
	for name: String in views:
		var script: GDScript = views[name]
		var drawn: Image = await _draw(script)
		var verdict: Dictionary
		if method == OTHER_COMPARED:
			verdict = PictureMeasure.judge_other(name, _load_kept(options["kept"], name), drawn, method,
					PictureMeasure.view_marks(script.get_script_constant_map()))
		elif PictureMeasure.is_blank(drawn):
			verdict = {"status": PictureMeasure.NOT_RUN, "line": "PICTURE NOT RUN view %s: (ADVISORY, %s) the engine drew nothing" % [name, method]}
		else:
			verdict = {"status": PictureMeasure.PASS, "line": "PICTURE PASS view %s: (ADVISORY, %s) drawn, not compared (ADR-0002 Decision 3)" % [name, method]}
		print(verdict["line"])
		counts[verdict["status"]] += 1
		if verdict["status"] == PictureMeasure.NOT_COMPARED:
			left_out.append(name)
	print("PICTURE SUMMARY (ADVISORY, %s): %d views, %d passed, %d failed, %d not run, %d not compared%s" % [
			method, views.size(), counts[PictureMeasure.PASS], counts[PictureMeasure.FAIL], counts[PictureMeasure.NOT_RUN],
			counts[PictureMeasure.NOT_COMPARED], (" (" + ", ".join(left_out) + ")") if not left_out.is_empty() else ""])
	if counts[PictureMeasure.FAIL] > 0:
		return 1
	return 2 if counts[PictureMeasure.NOT_RUN] > 0 else 0


func _keep(options: Dictionary, views: Dictionary, method: String, adapter: String, problem: String) -> int:
	var name: String = options["keep"]
	if String(options["reason"]).strip_edges() == "":
		print("PICTURE RUN FAILED: --keep %s needs --reason \"...\" (a kept picture is replaced only with a written reason)" % name)
		return 1
	if not views.has(name):
		print("PICTURE RUN FAILED: --keep %s: no such view in %s" % [name, options["views"]])
		return 1
	if problem != "":
		print("PICTURE NOT KEPT view %s: %s" % [name, problem])
		return 2
	var first: Image = await _draw(views[name])
	var second: Image = await _draw(views[name])
	if PictureMeasure.is_blank(first) or PictureMeasure.is_blank(second) or first.get_size() != second.get_size():
		print("PICTURE NOT KEPT view %s: the engine drew nothing to keep" % name)
		return 1
	var yard: Dictionary = PictureMeasure.compare(first, second)
	if yard["worst_diff"] > YARDSTICK_MOST:
		print("PICTURE NOT KEPT view %s: two draws differ by %d steps (at most %d to keep)" % [name, yard["worst_diff"], YARDSTICK_MOST])
		return 1
	var folder: String = _absolute(options["kept"])
	DirAccess.make_dir_recursive_absolute(folder)
	var error: Error = first.save_png(folder.path_join(name + ".png"))
	if error != OK:
		print("PICTURE RUN FAILED: could not save %s (%s)" % [folder.path_join(name + ".png"), error_string(error)])
		return 1
	var entry: String = "- %s `%s`: %s (drawn %dx%d by %s on %s; yardstick: two draws, mean %.3f, worst %d)\n" % [
			Time.get_date_string_from_system(), name, String(options["reason"]).strip_edges(), first.get_width(),
			first.get_height(), method, adapter, yard["mean"], yard["worst_diff"]]
	_append_log(folder.path_join(LOG_NAME), entry)
	print("PICTURE KEPT view %s: %s" % [name, entry.strip_edges()])
	return 0


# Draws one view in the world viewport and returns its picture as RGBA8 (null when none).
func _draw(script: GDScript) -> Image:
	var holder: Node3D = Node3D.new()
	_display.world_viewport().add_child(holder)
	var view: RefCounted = script.new()
	view.call("build", holder)
	if _other != "":
		_blur_suns(holder)
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = _display.world_viewport().get_texture().get_image()
	holder.free()
	# A frame for the freed materials to go before a later teardown removes the globals they read.
	await process_frame
	await process_frame
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGBA8)
	return image


# Every sun under `node` takes the other renderer's blur (ADR-0002 Decision 3).
func _blur_suns(node: Node) -> void:
	for child: Node in node.get_children():
		if child is DirectionalLight3D:
			(child as DirectionalLight3D).shadow_blur = OTHER_SHADOW_BLUR
		_blur_suns(child)


# WorldDisplay from the start render knobs, sized by the real bridge from a fixed window.
func _set_up() -> void:
	var knobs: RenderKnobs = RenderDataFactory.record({})
	_display = WorldDisplay.new()
	_display.setup(knobs)
	root.add_child(_display)
	_bridge = RenderBridge.new(null, FixedWindowSize.new(WINDOW))
	_bridge.setup(knobs, FixedPartyView.new(), ViewKnobs.from_row(RenderRig.view_knob_values()),
			FakePlaceRenderView.new(), _display.world_viewport(), _display.world_picture(), 0,
			Log.new(RecordingLogSink.new()))


func _tear_down() -> void:
	if _bridge != null:
		_bridge.teardown()
		_bridge.free()
		_bridge = null
	if _display != null:
		_display.free()
		_display = null


func _parse(args: PackedStringArray) -> Dictionary:
	var options: Dictionary = {"views": VIEWS_DIR, "kept": KEPT_DIR, "only": "", "keep": "", "reason": "", "other": ""}
	var i: int = 0
	while i < args.size():
		var key: String = args[i].trim_prefix("--")
		if not args[i].begins_with("--") or not options.has(key) or i + 1 >= args.size():
			return {"error": "unknown or incomplete argument '%s' (see run_picture.gd's header)" % args[i]}
		options[key] = args[i + 1]
		i += 2
	return options


# The views in `folder` (name -> script), sorted, only `only` when it is set.
func _views(folder: String, only: String) -> Dictionary:
	var found: Dictionary = {}
	var files: PackedStringArray = DirAccess.get_files_at(folder)
	files.sort()
	for file: String in files:
		if not file.ends_with(VIEW_SUFFIX):
			continue
		var name: String = file.trim_suffix(VIEW_SUFFIX)
		if only == "" or name == only:
			found[name] = load(folder.path_join(file)) as GDScript
	return found


func _load_kept(folder: String, name: String) -> Image:
	var path: String = _absolute(folder).path_join(name + ".png")
	if not FileAccess.file_exists(path):
		return null
	var image: Image = Image.load_from_file(path)
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGBA8)
	return image


func _append_log(path: String, entry: String) -> void:
	var text: String = FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else LOG_HEADER
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text + entry)
	file.close()


func _absolute(path: String) -> String:
	return ProjectSettings.globalize_path(path) if path.begins_with("res://") or path.begins_with("user://") else path
