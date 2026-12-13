## The kit's Design knobs (`assets/data/ui/ui_knobs.json`), each held to the GDD's safe range at
## load and sealed after Boot (Interface foundation, Tuning Knobs; ADR-0011 Decision 3).
class_name KitKnobs
extends RefCounted

## The smallest window the player may drag to, in screen pixels (rule 5; `min_window`).
var min_window: Vector2i:
	set(value):
		if _write_ok(&"min_window"):
			min_window = value
## Units between the edge frame and the HUD pieces (formula 3).
var edge_margin: float:
	set(value):
		if _write_ok(&"edge_margin"):
			edge_margin = value
## Smallest piece the pointer may be asked to hit, in units (rule 9).
var min_target: float:
	set(value):
		if _write_ok(&"min_target"):
			min_target = value
## Weight of the sideways distance in formula 4.
var nav_side_weight: float:
	set(value):
		if _write_ok(&"nav_side_weight"):
			nav_side_weight = value
## Units the pointer must move before it takes focus (rule 13).
var pointer_wake: float:
	set(value):
		if _write_ok(&"pointer_wake"):
			pointer_wake = value
## Rows kept in view beyond the focus (formula 7).
var scroll_lead: int:
	set(value):
		if _write_ok(&"scroll_lead"):
			scroll_lead = value
## Rows a wheel notch scrolls.
var wheel_rows: int:
	set(value):
		if _write_ok(&"wheel_rows"):
			wheel_rows = value
## Rows a second a held stick scrolls at a full push.
var scroll_rate: float:
	set(value):
		if _write_ok(&"scroll_rate"):
			scroll_rate = value
## Units a screen comes into place over (formula 9).
var settle_dist: float:
	set(value):
		if _write_ok(&"settle_dist"):
			settle_dist = value
## Seconds a screen takes to settle (formula 9); 0.15 is the art bible's limit.
var arrive_time: float:
	set(value):
		if _write_ok(&"arrive_time"):
			arrive_time = value
## Seconds the Pressed look shows (rule 7).
var press_time: float:
	set(value):
		if _write_ok(&"press_time"):
			press_time = value
## Share the held world behind a panel is darkened by (rule 10).
var held_world_dim: float:
	set(value):
		if _write_ok(&"held_world_dim"):
			held_world_dim = value
## Most notices that may wait (rule 24).
var notice_queue_max: int:
	set(value):
		if _write_ok(&"notice_queue_max"):
			notice_queue_max = value
## Most message lines shown at once (rule 25).
var message_lines_max: int:
	set(value):
		if _write_ok(&"message_lines_max"):
			message_lines_max = value
## Seconds every message shows before its length counts (formula 6).
var message_base: float:
	set(value):
		if _write_ok(&"message_base"):
			message_base = value
## Seconds a message shows for each character (formula 6).
var message_per_char: float:
	set(value):
		if _write_ok(&"message_per_char"):
			message_per_char = value
## Shortest a message shows, in seconds (formula 6).
var message_min: float:
	set(value):
		if _write_ok(&"message_min"):
			message_min = value
## Longest a message shows, in seconds (formula 6).
var message_max: float:
	set(value):
		if _write_ok(&"message_max"):
			message_max = value
## Least seconds between two focus ticks (rule 41).
var focus_cue_gap: float:
	set(value):
		if _write_ok(&"focus_cue_gap"):
			focus_cue_gap = value
## Seconds before pictures follow a change of device (rule 27).
var device_swap_time: float:
	set(value):
		if _write_ok(&"device_swap_time"):
			device_swap_time = value
## Most flashes a second any mark may make.
var flash_max: float:
	set(value):
		if _write_ok(&"flash_max"):
			flash_max = value
## Room a one-line piece leaves for longer languages (rule 37).
var text_growth: float:
	set(value):
		if _write_ok(&"text_growth"):
			text_growth = value
## Narrowest text block in units, set by formula 8; held at or under block_w_max.
var block_w_min: float:
	set(value):
		if _write_ok(&"block_w_min"):
			block_w_min = value
## Widest text block in units, set by formula 8.
var block_w_max: float:
	set(value):
		if _write_ok(&"block_w_max"):
			block_w_max = value
## Divisor of the window height in the text floor (formula 5).
var body_floor_div: float:
	set(value):
		if _write_ok(&"body_floor_div"):
			body_floor_div = value
## Least screen pixels of a reading body (formula 5).
var body_px_min: float:
	set(value):
		if _write_ok(&"body_px_min"):
			body_px_min = value
## Least height of small capitals, in units (rule 36).
var small_caps_min: float:
	set(value):
		if _write_ok(&"small_caps_min"):
			small_caps_min = value
## Height of the game's pointer, in units (rule 45).
var pointer_size: float:
	set(value):
		if _write_ok(&"pointer_size"):
			pointer_size = value
## Units the pointer moves with a button down before a drag starts.
var drag_start: float:
	set(value):
		if _write_ok(&"drag_start"):
			drag_start = value
## Seconds between the working mark's ticks.
var working_step: float:
	set(value):
		if _write_ok(&"working_step"):
			working_step = value
## The fixed picture box heights, in units (rule 6; `picture_sizes`).
var picture_sizes: Array[int]:
	set(value):
		if _write_ok(&"picture_sizes"):
			picture_sizes = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("KitKnobs: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (ADR-0007 Decision 7).
static func from_row(row: Dictionary) -> KitKnobs:
	var record: KitKnobs = KitKnobs.new()
	record.min_window = Vector2i(int(row["min_window_w"]), int(row["min_window_h"]))
	record.edge_margin = float(row["edge_margin"])
	record.min_target = float(row["min_target"])
	record.nav_side_weight = float(row["nav_side_weight"])
	record.pointer_wake = float(row["pointer_wake"])
	record.scroll_lead = int(row["scroll_lead"])
	record.wheel_rows = int(row["wheel_rows"])
	record.scroll_rate = float(row["scroll_rate"])
	record.settle_dist = float(row["settle_dist"])
	record.arrive_time = float(row["arrive_time"])
	record.press_time = float(row["press_time"])
	record.held_world_dim = float(row["held_world_dim"])
	record.notice_queue_max = int(row["notice_queue_max"])
	record.message_lines_max = int(row["message_lines_max"])
	record.message_base = float(row["message_base"])
	record.message_per_char = float(row["message_per_char"])
	record.message_min = float(row["message_min"])
	record.message_max = float(row["message_max"])
	record.focus_cue_gap = float(row["focus_cue_gap"])
	record.device_swap_time = float(row["device_swap_time"])
	record.flash_max = float(row["flash_max"])
	record.text_growth = float(row["text_growth"])
	record.block_w_min = float(row["block_w_min"])
	record.block_w_max = float(row["block_w_max"])
	record.body_floor_div = float(row["body_floor_div"])
	record.body_px_min = float(row["body_px_min"])
	record.small_caps_min = float(row["small_caps_min"])
	record.pointer_size = float(row["pointer_size"])
	record.drag_start = float(row["drag_start"])
	record.working_step = float(row["working_step"])
	var sizes: Array[int] = []
	for size: Variant in row["picture_sizes"]:
		sizes.append(int(size))
	sizes.make_read_only()
	record.picture_sizes = sizes
	record._sealed = true
	return record


## True once built: every write after that is refused.
func is_sealed() -> bool:
	return _sealed


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("KitKnobs is read-only: %s" % field)
	return not _sealed
