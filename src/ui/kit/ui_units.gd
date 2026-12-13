## The one holder of the window's units (ADR-0011 Decision 2): `ui_scale`, the canvas, the two
## frames, the text size and the edge and line rounding. Made by App and refilled in place by the
## kit only; `revision()` rises on every refill so presenters can tell they must lay out again.
##
## Example:
## [codeblock]
## var units: UiUnits = UiUnits.new(knobs)
## units.refill(Vector2i(1920, 1080), UiUnits.TextSize.STANDARD, false, false, true)
## units.rect_px(Rect2(10, 10, 20, 5))   # Rect2i(30, 30, 60, 15)
## [/codeblock]
class_name UiUnits
extends RefCounted

## Rule 36's text sizes, the same numbers as `UiFormulas.TEXT_*`.
enum TextSize { STANDARD = 0, LARGE = 1, LARGEST = 2 }

var _knobs: KitKnobs
var _revision: int = 0
var _window_px: Vector2i = Vector2i.ZERO
var _scale: float = 0.0
var _canvas: Vector2 = Vector2.ZERO
var _edge: Rect2 = Rect2()
var _sheet: Rect2 = Rect2()
var _text_size: TextSize = TextSize.STANDARD
var _plain_lettering: bool = false
var _motion_on: bool = true


## Holds the kit's knobs (`edge_margin`, `min_window` and formula 5's floor).
func _init(knobs: KitKnobs) -> void:
	_knobs = knobs


## Refills every value from the window and the options last handed. `text_size_set` false means
## the player never chose: formula 5's size applies. Raises `revision()` by one.
func refill(window_px: Vector2i, text_size: TextSize, text_size_set: bool, plain_lettering: bool, motion_on: bool) -> void:
	_window_px = window_px
	_scale = UiFormulas.ui_scale(window_px)
	_canvas = UiFormulas.canvas(window_px)
	_edge = UiFormulas.edge_frame(_canvas)
	_sheet = UiFormulas.sheet_frame(_canvas)
	if text_size_set:
		_text_size = text_size
	else:
		_text_size = UiFormulas.default_text_size(window_px, _knobs.body_floor_div, _knobs.body_px_min) as TextSize
	_plain_lettering = plain_lettering
	_motion_on = motion_on
	_revision += 1


## Rises by one on every refill; 0 before the first.
func revision() -> int:
	return _revision


## The kit's knobs this object was made with (read only: a sealed record).
func knobs() -> KitKnobs:
	return _knobs


## The window size of the last refill, in pixels.
func window_px() -> Vector2i:
	return _window_px


## Pixels to a unit (formula 1), not rounded.
func ui_scale() -> float:
	return _scale


## The window in units (formula 2).
func canvas() -> Vector2:
	return _canvas


## The edge frame in units (formula 3).
func edge_frame() -> Rect2:
	return _edge


## The sheet frame in units (formula 3).
func sheet_frame() -> Rect2:
	return _sheet


## A piece's absolute unit rect from its `place_u` against `anchor` (rule 4), the parent's box
## starting at `parent_origin_u`.
func anchor_rect(place_u: Rect2, anchor: int, parent_origin_u: Vector2) -> Rect2:
	return UiFormulas.anchor_rect(place_u, anchor, _canvas, parent_origin_u, _knobs.edge_margin)


## A unit rect, absolute from the canvas origin, to window pixels by Decision 2's edge rule: each
## of its four edges rounded on its own, so shared edges stay shared.
func rect_px(r_units: Rect2) -> Rect2i:
	var start: Vector2i = origin_px(r_units.position)
	var end: Vector2i = origin_px(r_units.end)
	return Rect2i(start, end - start)


## A point in units, absolute from the canvas origin, to its window pixel by the edge rule.
func origin_px(point_u: Vector2) -> Vector2i:
	return Vector2i(UiFormulas.edge_px(point_u.x, _scale), UiFormulas.edge_px(point_u.y, _scale))


## A line `t_units` thick in pixels: `max(1, round(t * ui_scale))`.
func line_px(t_units: float) -> int:
	return UiFormulas.line_px(t_units, _scale)


## Window pixels to units.
func to_units(px: Vector2) -> Vector2:
	return px / _scale if _scale > 0.0 else Vector2.ZERO


## The pixel size of a face whose body is `body_units`, by Decision 2 rule 3:
## `round(body_units * ui_scale / body_per_em)`.
func font_px(body_units: float, body_per_em: float) -> int:
	if body_per_em <= 0.0:
		return 0
	return roundi(body_units * _scale / body_per_em)


## The reading face's body in units at the current text size: 10, 15 or 20.
func reading_body() -> float:
	return UiFormulas.reading_body(_text_size)


## The text size in force (the player's, or formula 5's while never set).
func text_size() -> TextSize:
	return _text_size


## True when the player turned plain lettering on.
func plain_lettering() -> bool:
	return _plain_lettering


## True when motion is on.
func motion_on() -> bool:
	return _motion_on


## True when the window is under `min_window` either way (rule 5).
func below_comfort() -> bool:
	return _window_px.x < _knobs.min_window.x or _window_px.y < _knobs.min_window.y


## A point of the world picture in window pixels: scaled by the window's size over the picture's.
## The picture always fills the window (rule 3).
func world_to_window(world_px: Vector2, world_size_px: Vector2) -> Vector2:
	if world_size_px.x <= 0.0 or world_size_px.y <= 0.0:
		return Vector2.ZERO
	return world_px * Vector2(_window_px) / world_size_px
