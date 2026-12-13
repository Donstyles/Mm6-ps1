## The interface's formulas (Interface foundation formulas 1 to 9, rule 42's flash count) and
## ADR-0011 Decision 2's rounding, as pure static functions. Every tuning knob is an argument; the
## sheet frame's 640 by 360 and the faces' body heights are the design, not knobs (GDD Tuning Knobs, "Not knobs").
##
## Example:
## [codeblock]
## var canvas_u: Vector2 = UiFormulas.canvas(Vector2i(1680, 1050))   # (640, 400)
## var edge: Rect2 = UiFormulas.edge_frame(canvas_u)                 # (0, 0, 640, 400)
## [/codeblock]
class_name UiFormulas
extends RefCounted

## The sheet frame's width in units (GDD rule 4; fixed by the design).
const FRAME_W: float = 640.0
## The sheet frame's height in units.
const FRAME_H: float = 360.0
## The edge frame is at most this wide over its height (formula 3).
const EDGE_ASPECT: float = 16.0 / 9.0

## The anchors of rule 4, the same numbers as `KitPiece.Anchor` (ADR-0011 Key Interfaces).
const ANCHOR_PARENT: int = 0
const ANCHOR_SHEET: int = 1
const ANCHOR_EDGE_TOP_LEFT: int = 2
const ANCHOR_EDGE_TOP: int = 3
const ANCHOR_EDGE_TOP_RIGHT: int = 4
const ANCHOR_EDGE_LEFT: int = 5
const ANCHOR_EDGE_RIGHT: int = 6
const ANCHOR_EDGE_BOTTOM_LEFT: int = 7
const ANCHOR_EDGE_BOTTOM: int = 8
const ANCHOR_EDGE_BOTTOM_RIGHT: int = 9

## The text sizes of rule 36, the same numbers as `UiUnits.TextSize` (ADR-0011 Key Interfaces).
const TEXT_STANDARD: int = 0
const TEXT_LARGE: int = 1
const TEXT_LARGEST: int = 2
## The reading face's body at Standard, in units (rule 35; the design, not a knob).
const READING_BODY: float = 10.0
## What each text size multiplies the reading body by (ADR-0011 Decision 2 rule 4).
const TEXT_SIZE_FACTORS: Array[float] = [1.0, 1.5, 2.0]
## Rule 35's bodies in units (starting figures, design values like `READING_BODY`): the hand face
## and the title face. Story 013 measures them on the kit sheet.
const HAND_BODY: float = 17.0
const TITLE_BODY: float = 25.0
## Rule 35's lines apart in units (starting figures): the reading face's at Standard (it follows
## the text size, rule 36), the hand face's (`hand_line_pitch`) and the title face's. Lead ruling
## 2026-12-13 (story 013): these fixed spacings win; the face gives the body and the kit adds the
## leading up to them.
const READING_LINES: float = 12.0
const HAND_LINES: float = 20.0
const TITLE_LINES: float = 28.0
## A turning mark's tick is counted this far into it early, as a fraction of a tick, so interface
## time summed from frame steps (0.025 + 0.025 + ...) does not lose a tick to rounding.
const TICK_EPS: float = 0.000001
## A message's time is spent this many seconds early, for the same reason.
const TIME_EPS: float = 0.000001


## Formula 1: screen pixels to a unit, `min(w / 640, h / 360)`, not rounded.
## [codeblock]
## UiFormulas.ui_scale(Vector2i(1366, 768))   # 2.1333...
## [/codeblock]
static func ui_scale(window_px: Vector2i) -> float:
	return minf(float(window_px.x) / FRAME_W, float(window_px.y) / FRAME_H)


## Decision 2 rule 2: an edge `u` units from the canvas origin is at pixel `round(u * ui_scale)`.
## [code]UiFormulas.edge_px(37.3, 2.1333333)[/code] is 80.
static func edge_px(u: float, scale: float) -> int:
	return roundi(u * scale)


## Decision 2 rule 2: a line `t_units` thick is `max(1, round(t * ui_scale))` pixels, so every line
## of one kind has one width. [code]UiFormulas.line_px(1.0, 2.1333333)[/code] is 2.
static func line_px(t_units: float, scale: float) -> int:
	return maxi(1, roundi(t_units * scale))


## Formula 2: the window measured in units; one side is exactly its frame figure.
## [codeblock]
## UiFormulas.canvas(Vector2i(2560, 1080))   # (853.33, 360)
## [/codeblock]
static func canvas(window_px: Vector2i) -> Vector2:
	var s: float = ui_scale(window_px)
	if s <= 0.0:
		return Vector2(FRAME_W, FRAME_H)
	return Vector2(float(window_px.x) / s, float(window_px.y) / s)


## Formula 3: the edge frame in units, as tall as the canvas and at most 16/9 of that wide,
## centred. [code]UiFormulas.edge_frame(Vector2(860, 360))[/code] is (110, 0, 640, 360).
static func edge_frame(canvas_u: Vector2) -> Rect2:
	var edge_w: float = minf(canvas_u.x, canvas_u.y * EDGE_ASPECT)
	return Rect2((canvas_u.x - edge_w) / 2.0, 0.0, edge_w, canvas_u.y)


## Formula 3: the sheet frame, 640 by 360 units centred on the canvas.
## [code]UiFormulas.sheet_frame(Vector2(640, 400))[/code] is (0, 20, 640, 360).
static func sheet_frame(canvas_u: Vector2) -> Rect2:
	return Rect2((canvas_u.x - FRAME_W) / 2.0, (canvas_u.y - FRAME_H) / 2.0, FRAME_W, FRAME_H)


## Rule 4: a piece's absolute unit rect from its `place_u` against `anchor` (one of the `ANCHOR_*`
## values). Against an edge-frame anchor the piece sits `edge_margin` in from the named edges and
## centred on the others, and `place_u.position` moves it from there; against the sheet or the
## parent `place_u` is offset by that box's origin.
## [codeblock]
## # A 100-unit piece at the top right of a 3440x1440 window: right edge at 742, top at 8.
## UiFormulas.anchor_rect(Rect2(0, 0, 100, 20), UiFormulas.ANCHOR_EDGE_TOP_RIGHT,
##         UiFormulas.canvas(Vector2i(3440, 1440)), Vector2.ZERO, 8.0)
## [/codeblock]
static func anchor_rect(place_u: Rect2, anchor: int, canvas_u: Vector2, parent_origin_u: Vector2, edge_margin: float) -> Rect2:
	var size: Vector2 = place_u.size
	match anchor:
		ANCHOR_PARENT:
			return Rect2(parent_origin_u + place_u.position, size)
		ANCHOR_SHEET:
			return Rect2(sheet_frame(canvas_u).position + place_u.position, size)
	var edge: Rect2 = edge_frame(canvas_u)
	var x: float = edge.position.x + (edge.size.x - size.x) / 2.0
	var y: float = edge.position.y + (edge.size.y - size.y) / 2.0
	if anchor == ANCHOR_EDGE_TOP_LEFT or anchor == ANCHOR_EDGE_LEFT or anchor == ANCHOR_EDGE_BOTTOM_LEFT:
		x = edge.position.x + edge_margin
	elif anchor == ANCHOR_EDGE_TOP_RIGHT or anchor == ANCHOR_EDGE_RIGHT or anchor == ANCHOR_EDGE_BOTTOM_RIGHT:
		x = edge.end.x - edge_margin - size.x
	if anchor == ANCHOR_EDGE_TOP_LEFT or anchor == ANCHOR_EDGE_TOP or anchor == ANCHOR_EDGE_TOP_RIGHT:
		y = edge.position.y + edge_margin
	elif anchor == ANCHOR_EDGE_BOTTOM_LEFT or anchor == ANCHOR_EDGE_BOTTOM or anchor == ANCHOR_EDGE_BOTTOM_RIGHT:
		y = edge.end.y - edge_margin - size.y
	return Rect2(Vector2(x, y) + place_u.position, size)


## The reading face's body in units at `text_size` (one of the `TEXT_*` values): 10, 15 or 20.
## [code]UiFormulas.reading_body(UiFormulas.TEXT_LARGE)[/code] is 15.0.
static func reading_body(text_size: int) -> float:
	return READING_BODY * _size_factor(text_size)


## Formula 5: true when a body of `body_u` units, drawn at this window's ui_scale, is at least the
## larger of `screen_h / body_floor_div` and `body_px_min` screen pixels.
## [code]UiFormulas.floor_met(Vector2i(1280, 1024), 10.0, 45.0, 18.0)[/code] is false (20 < 22.8).
static func floor_met(window_px: Vector2i, body_u: float, body_floor_div: float, body_px_min: float) -> bool:
	var text_px: float = body_u * ui_scale(window_px)
	var floor_px: float = maxf(float(window_px.y) / body_floor_div, body_px_min) if body_floor_div > 0.0 else body_px_min
	return text_px >= floor_px


## Formula 5: the first of Standard, Large and Largest whose reading body meets the floor;
## Largest if none does. [code]UiFormulas.default_text_size(Vector2i(1600, 1200), 45.0, 18.0)[/code]
## is `TEXT_LARGE`.
static func default_text_size(window_px: Vector2i, body_floor_div: float, body_px_min: float) -> int:
	for size: int in [TEXT_STANDARD, TEXT_LARGE]:
		if floor_met(window_px, reading_body(size), body_floor_div, body_px_min):
			return size
	return TEXT_LARGEST


## Formula 8: whole characters to a line of a block `block_w_u` units wide at `text_size`, where
## `avg_advance_u` is the reading face's average advance at Standard (space included).
## [code]UiFormulas.line_chars(210.0, UiFormulas.TEXT_LARGE, 3.85)[/code] is 36.
static func line_chars(block_w_u: float, text_size: int, avg_advance_u: float) -> int:
	var advance: float = avg_advance_u * _size_factor(text_size)
	if advance <= 0.0:
		return 0
	return floori(block_w_u / advance)


## Decision 2 rule 6 (amended 2026-12-13): the window's floor in pixels, the smaller, each way,
## of `min_window` and the usable rect's size. A rect with no area (headless: 0x0) is no limit,
## and the rect's position is not used. Logs nothing.
## [code]UiFormulas.window_floor(Vector2i(1280, 720), Rect2i(0, 0, 1024, 728))[/code] is 1024x720.
static func window_floor(min_window: Vector2i, usable: Rect2i) -> Vector2i:
	if not usable.has_area():
		return min_window
	return Vector2i(mini(min_window.x, usable.size.x), mini(min_window.y, usable.size.y))


## Formula 9: how far above its place, in units, an arriving screen's content is drawn `t`
## interface seconds after its mode came into effect, `settle_dist * (1 - min(1, t / arrive_time))^2`.
## 0 from the first frame when `arrive_time` is 0 or interface motion is off. The figure depends
## only on the time, so a long frame draws it further along and nothing plays late.
## [code]UiFormulas.settle(0.04, 6.0, 0.12, true)[/code] is 2.67; at 0.12 s and after, 0.
static func settle(t: float, settle_dist: float, arrive_time: float, motion_on: bool) -> float:
	if not motion_on or arrive_time <= 0.0 or settle_dist <= 0.0:
		return 0.0
	var left: float = 1.0 - minf(1.0, maxf(0.0, t) / arrive_time)
	return settle_dist * left * left


## Formula 6: how long a message of `chars` characters (as shown, in the player's language) shows,
## `clamp(message_base + chars * message_per_char, message_min, message_max)` seconds.
## [code]UiFormulas.message_time(39, 1.5, 0.06, 2.0, 8.0)[/code] is 3.84; 5 characters 2.0; 120, 8.0.
static func message_time(chars: int, message_base: float, message_per_char: float,
		message_min: float, message_max: float) -> float:
	return clampf(message_base + float(maxi(0, chars)) * message_per_char, message_min, message_max)


## The working mark's position `t` interface seconds after it began to turn: one tick every
## `working_step` through `positions` (GDD Visual/Audio, Marks: 8), whatever the world does (rule
## 43) and with interface motion on or off (it is steady work, not a flash; lead ruling 2026-12-13).
## 0 when `working_step` or `positions` is not above 0.
## [code]UiFormulas.working_position(1.0, 0.125, 8)[/code] is 0 (eight ticks, once round).
static func working_position(t: float, working_step: float, positions: int) -> int:
	if working_step <= 0.0 or positions <= 0:
		return 0
	return floori(maxf(0.0, t) / working_step + TICK_EPS) % positions


## Rule 42's count: how many flashes a second a motion makes. A blink (going brighter and back, or
## showing and hiding) is one flash for each whole cycle of `cycle_s` seconds; a mark that turns and
## keeps its brightness, and a still piece, make none. A blink with no cycle is infinitely fast.
## [code]UiFormulas.flashes_a_second(KitMotion.Motion.BLINKS, 0.25)[/code] is 4.
static func flashes_a_second(motion: KitMotion.Motion, cycle_s: float) -> float:
	if motion != KitMotion.Motion.BLINKS:
		return 0.0
	if cycle_s <= 0.0:
		return INF
	return 1.0 / cycle_s

static func _size_factor(text_size: int) -> float:
	return TEXT_SIZE_FACTORS[clampi(text_size, TEXT_STANDARD, TEXT_LARGEST)]


## Rule 35: the body in units a voice letters at. The reading face follows the text size (rule
## 36); the hand and title faces keep their own; the small capitals are the reading face's Standard
## body at every size (lead ruling 2026-12-13). With `plain` on the hand is set at the reading
## face's Large body (rule 35's plain lettering).
## [code]UiFormulas.voice_body(&"hand", UiFormulas.TEXT_LARGEST, true)[/code] is 15.
static func voice_body(voice: StringName, text_size: int, plain: bool = false) -> float:
	match voice:
		&"hand":
			return reading_body(TEXT_LARGE) if plain else HAND_BODY
		&"title":
			return TITLE_BODY
		&"small_caps":
			return READING_BODY
	return reading_body(text_size)


## Rule 35's lines apart in units for a voice, read as `voice_body`: the reading face's 12 times
## the text size's factor; the hand's 20 (with `plain`, the reading face's at Large, 18); the
## title's 28; the small capitals' 12.
static func voice_lines(voice: StringName, text_size: int, plain: bool = false) -> float:
	match voice:
		&"hand":
			return READING_LINES * _size_factor(TEXT_LARGE) if plain else HAND_LINES
		&"title":
			return TITLE_LINES
		&"small_caps":
			return READING_LINES
	return READING_LINES * _size_factor(text_size)


## Rule 35's plain lettering: the voice whose face a piece of `voice` letters in. With `plain` on
## the hand face is swapped for the upright reading face; every other voice keeps its own.
static func lettering_voice(voice: StringName, plain: bool) -> StringName:
	return &"reading" if plain and voice == &"hand" else voice


## Formula 4: the score of a candidate rect for a move from the focus rect in `dir` (absolute
## units), `ahead + side_weight * side`. Written for right; the other three turn the axes. Lower is
## nearer. [code]nav_score(Rect2(60, 100, 100, 17), Rect2(180, 100, 100, 17), RIGHT, 2.0)[/code] is 20.
static func nav_score(focus_u: Rect2, cand_u: Rect2, dir: ActionEvent.Dir, side_weight: float) -> float:
	var f: Vector4 = _nav_axes(focus_u, dir)
	var c: Vector4 = _nav_axes(cand_u, dir)
	var ahead: float = maxf(0.0, c.x - f.y)
	return ahead + side_weight * nav_side(focus_u, cand_u, dir)


## Formula 4's `side`: how far the candidate lies off the focus's row (or column), 0 when they
## overlap across the direction.
static func nav_side(focus_u: Rect2, cand_u: Rect2, dir: ActionEvent.Dir) -> float:
	var f: Vector4 = _nav_axes(focus_u, dir)
	var c: Vector4 = _nav_axes(cand_u, dir)
	return maxf(0.0, maxf(c.z - f.w, f.z - c.w))


## Formula 4's candidate test: the candidate's centre lies further in `dir` than the focus's.
static func nav_beyond(focus_u: Rect2, cand_u: Rect2, dir: ActionEvent.Dir) -> bool:
	var f: Vector4 = _nav_axes(focus_u, dir)
	var c: Vector4 = _nav_axes(cand_u, dir)
	return (c.x + c.y) * 0.5 > (f.x + f.y) * 0.5


# A rect turned so that `dir` is "right": (near edge, far edge, low side, high side).
static func _nav_axes(r: Rect2, dir: ActionEvent.Dir) -> Vector4:
	match dir:
		ActionEvent.Dir.LEFT:
			return Vector4(-r.end.x, -r.position.x, r.position.y, r.end.y)
		ActionEvent.Dir.DOWN:
			return Vector4(r.position.y, r.end.y, r.position.x, r.end.x)
		ActionEvent.Dir.UP:
			return Vector4(-r.end.y, -r.position.y, r.position.x, r.end.x)
	return Vector4(r.position.x, r.end.x, r.position.y, r.end.y)
