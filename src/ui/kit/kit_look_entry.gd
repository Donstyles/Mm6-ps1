## One sealed row of `ui_look.json`: the look of one piece kind in one state of rule 7 (ADR-0011
## Decision 3). Materials are idents resolved by `texture_path`, never stored paths (lead ruling
## 2026-12-13).
class_name KitLookEntry
extends RefCounted

## Where every material lives: `res://assets/ui/materials/<id>/<id>.png`.
const MATERIALS_ROOT: String = "res://assets/ui/materials"

## The piece kind, one of `KitLookSchema.KINDS`.
var kind: StringName:
	set(value):
		if _write_ok(&"kind"):
			kind = value
## The state's word, one of `KitLookSchema.STATES`.
var state: StringName:
	set(value):
		if _write_ok(&"state"):
			state = value
## The state as `KitPiece.Look` (its index in `KitLookSchema.STATES`).
var look: int:
	set(value):
		if _write_ok(&"look"):
			look = value
## What the piece is made of.
var ground: StringName:
	set(value):
		if _write_ok(&"ground"):
			ground = value
## The material ident, or empty to draw the ground's tone.
var texture_id: StringName:
	set(value):
		if _write_ok(&"texture_id"):
			texture_id = value
## Nine-slice margins in units: left, top, right, bottom.
var margins_u: Vector4:
	set(value):
		if _write_ok(&"margins_u"):
			margins_u = value
## Nine-slice margins in source pixels: left, top, right, bottom.
var margins_px: Vector4i:
	set(value):
		if _write_ok(&"margins_px"):
			margins_px = value
## The middle region tiles rather than stretches.
var tile_middle: bool:
	set(value):
		if _write_ok(&"tile_middle"):
			tile_middle = value
## The edge regions tile rather than stretch.
var tile_edges: bool:
	set(value):
		if _write_ok(&"tile_edges"):
			tile_edges = value
## The shadow's material ident, or empty for none.
var shadow_id: StringName:
	set(value):
		if _write_ok(&"shadow_id"):
			shadow_id = value
## Where the shadow falls, in units.
var shadow_offset_u: Vector2:
	set(value):
		if _write_ok(&"shadow_offset_u"):
			shadow_offset_u = value
## The voice the piece letters in, or empty when it letters nothing.
var voice: StringName:
	set(value):
		if _write_ok(&"voice"):
			voice = value
## The ink the piece letters in, or empty when it letters nothing.
var ink: StringName:
	set(value):
		if _write_ok(&"ink"):
			ink = value
## Rule 7's stroke: `none`, `under` or `through` (`KitLookSchema.STROKES`).
var stroke: StringName:
	set(value):
		if _write_ok(&"stroke"):
			stroke = value
## The stroke's width in units; on the brass hand, its cut edge.
var stroke_u: float:
	set(value):
		if _write_ok(&"stroke_u"):
			stroke_u = value
## Where the brass hand lies: `none`, `left` or `above` (`KitLookSchema.HANDS`).
var hand: StringName:
	set(value):
		if _write_ok(&"hand"):
			hand = value
## Units between the hand's point and the words.
var hand_gap_u: float:
	set(value):
		if _write_ok(&"hand_gap_u"):
			hand_gap_u = value
## A mark's own size in units (the brass hand).
var size_u: Vector2:
	set(value):
		if _write_ok(&"size_u"):
			size_u = value
## `final` or `stand_in`.
var note: StringName:
	set(value):
		if _write_ok(&"note"):
			note = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("KitLookEntry: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (ADR-0007 Decision 7).
static func from_row(row: Dictionary) -> KitLookEntry:
	var record: KitLookEntry = KitLookEntry.new()
	record.kind = row["kind"]
	record.state = row["state"]
	record.look = KitLookSchema.STATES.find(row["state"])
	record.ground = row["ground"]
	record.texture_id = row["texture"] if row["texture_set"] else &""
	var mu: Array = row["margins_u"]
	record.margins_u = Vector4(mu[0], mu[1], mu[2], mu[3])
	var mp: Array = row["margins_px"]
	record.margins_px = Vector4i(int(mp[0]), int(mp[1]), int(mp[2]), int(mp[3]))
	record.tile_middle = row["tile_middle"]
	record.tile_edges = row["tile_edges"]
	record.shadow_id = row["shadow"] if row["shadow_set"] else &""
	var so: Array = row["shadow_offset_u"]
	record.shadow_offset_u = Vector2(so[0], so[1])
	record.voice = row["voice"] if row["voice_set"] else &""
	record.ink = row["ink"] if row["ink_set"] else &""
	record.stroke = StringName(row["stroke"])
	record.stroke_u = float(row["stroke_u"])
	record.hand = StringName(row["hand"])
	record.hand_gap_u = float(row["hand_gap_u"])
	var su: Array = row["size_u"]
	record.size_u = Vector2(su[0], su[1])
	record.note = row["note"]
	record._sealed = true
	return record


## The one path rule for a material ident.
static func texture_path(texture_id: StringName) -> String:
	return "%s/%s/%s.png" % [MATERIALS_ROOT, texture_id, texture_id]


## True once built: every write after that is refused.
func is_sealed() -> bool:
	return _sealed


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("KitLookEntry is read-only: %s" % field)
	return not _sealed
