## Run-and-observe for boot story 020 (AC-6): the real App through the real Boot on the shipped data,
## windowed (launch at 1280 by 720 under xvfb). After at least 60 frames it prints the renderer,
## App's child order, `WorldViewport`'s size and the Boot time, and saves the window's picture; then
## it resizes the window to 1440 by 1080, prints `WorldViewport`'s size in the next frame, lets the
## frames settle and saves a second picture. Each line also prints the four corner pixels and the
## centre one, so a bar or black band at an edge shows in the log as well as in the picture. The
## pictures go to the folder after `--shot-dir=` (user:// otherwise); then the window's close request
## is sent, and App tears down and quits through `close_if_asked`.
##
## Example:
## [codeblock]
## xvfb-run -a -s "-screen 0 1920x1200x24" godot --path . --windowed --resolution 1280x720 \
##     --audio-driver Dummy res://tests/integration/app/world_display_shot.tscn -- --shot-dir=<abs dir>
## [/codeblock]
extends Node

const _FIRST_FRAMES: int = 60
const _SETTLE_FRAMES: int = 10
const _RESIZED: Vector2i = Vector2i(1440, 1080)
## ADR-0013 D6: the start-up target is reported, the ceiling fails the run.
const _BOOT_TARGET_MS: float = 3000.0
const _BOOT_CEILING_MS: float = 10000.0
const _FIRST_SHOT: String = "01-title-over-world-1280x720.png"
const _SECOND_SHOT: String = "02-resized-1440x1080.png"

var _app: App = null


func _ready() -> void:
	var started: int = Time.get_ticks_usec()
	_app = App.new()
	add_child(_app)
	var boot_ms: float = float(Time.get_ticks_usec() - started) / 1000.0
	var services: Services = _app.services()
	print("SHOT renderer=%s adapter=%s" % [RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name()])
	print("SHOT children=%s" % ", ".join(_child_order()))
	print("SHOT boot_ms=%.1f target_ms=%.0f within_target=%s ceiling_ms=%.0f within_ceiling=%s"
			% [boot_ms, _BOOT_TARGET_MS, boot_ms <= _BOOT_TARGET_MS, _BOOT_CEILING_MS,
			boot_ms <= _BOOT_CEILING_MS])
	for frame: int in _FIRST_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_save(_FIRST_SHOT, services)
	get_window().size = _RESIZED
	# `frame_pre_draw` comes after the next frame's processing (FrameLoop's `f6_present`, so the
	# bridge's `present`) and before it is drawn: the size printed is that frame's.
	await RenderingServer.frame_pre_draw
	print("SHOT after_resize_frame window=%s viewport=%s" % [get_window().size,
			services.world_display.world_viewport().size])
	for frame: int in _SETTLE_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_save(_SECOND_SHOT, services)
	# The real close: the window's close request, heard by Game flow, then `close_if_asked` tears
	# every module down in the last step of the frame and quits (ADR-0005 Decision 10).
	_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)


# App's children by class (the script's global name, else the node's name), in tree order.
func _child_order() -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for child: Node in _app.get_children():
		var script: Script = child.get_script() as Script
		if script != null and not String(script.get_global_name()).is_empty():
			names.append(String(script.get_global_name()))
		else:
			names.append(String(child.name))
	return names


func _save(file_name: String, services: Services) -> void:
	var path: String = _shot_dir().path_join(file_name)
	var image: Image = get_viewport().get_texture().get_image()
	var saved: int = image.save_png(path)
	var w: int = image.get_width() - 1
	var h: int = image.get_height() - 1
	print("SHOT %s %s window=%s image=%dx%d viewport=%s picture=%s TL=%s TR=%s BL=%s BR=%s centre=%s"
			% [path, error_string(saved), get_window().size, image.get_width(), image.get_height(),
			services.world_display.world_viewport().size,
			services.world_display.world_picture().get_global_rect().size,
			image.get_pixel(0, 0).to_html(false), image.get_pixel(w, 0).to_html(false),
			image.get_pixel(0, h).to_html(false), image.get_pixel(w, h).to_html(false),
			image.get_pixel(w / 2, h / 2).to_html(false)])


func _shot_dir() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--shot-dir="):
			return arg.trim_prefix("--shot-dir=")
	return "user://"
