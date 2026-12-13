## Rule 19's definition of one screen (ADR-0011 Key Interfaces), sealed (ADR-0007 record form):
## its name, its mode, its form, its first piece, what `back` does at its last level, what
## `secondary` does, which prompt-row actions it uses and whether its focus is remembered. The
## owner fills it and hands it to `Screens.define`, which checks and seals it; a write after that is
## an engine error and changes nothing. Named neighbours stay on the pieces of the screen's scene
## (`KitPiece.neighbour_*`), not here.
##
## Example:
## [codeblock]
## var def: ScreenDef = ScreenDef.new()
## def.screen_id = &"title"
## def.mode_id = &"title"
## def.form = ScreenDef.Form.SHEET
## def.first_piece = &"new_game"
## def.back_at_last = ScreenDef.BACK_NOTHING
## var handle: ScreenHandle = kit.screens().define(def, root, asker)
## [/codeblock]
class_name ScreenDef
extends RefCounted

## Rule 10's two forms: a sheet fills the canvas, a panel is a plate over what is beneath.
enum Form { SHEET = 0, PANEL = 1 }

## `back_at_last`: the kit closes the screen (rule 21).
const BACK_CLOSES: StringName = &"close"
## `back_at_last`: `back` does nothing at the last level (a base screen such as the title).
const BACK_NOTHING: StringName = &""

## The screen's name, unique among defined screens.
var screen_id: StringName = &"":
	set(value):
		if _write_ok(&"screen_id"):
			screen_id = value
## The Game flow mode it is bound to, one screen per mode (rule 19).
var mode_id: StringName = &"":
	set(value):
		if _write_ok(&"mode_id"):
			mode_id = value
## Sheet or panel.
var form: ScreenDef.Form = ScreenDef.Form.SHEET:
	set(value):
		if _write_ok(&"form"):
			form = value
## The `piece_id` focus starts on; `&""` for the root's first piece that takes focus (rule 14).
var first_piece: StringName = &"":
	set(value):
		if _write_ok(&"first_piece"):
			first_piece = value
## What `back` does at the last level when the screen does not use it: `BACK_CLOSES` or
## `BACK_NOTHING`.
var back_at_last: StringName = BACK_NOTHING:
	set(value):
		if _write_ok(&"back_at_last"):
			back_at_last = value
## What `secondary` does, or `&""` for nothing (rule 16).
var secondary: StringName = &"":
	set(value):
		if _write_ok(&"secondary"):
			secondary = value
## The prompt row's actions this screen uses (rule 30). The array is not frozen by the seal: fill
## it before `define`.
var prompt_actions: Array[StringName] = []:
	set(value):
		if _write_ok(&"prompt_actions"):
			prompt_actions = value
## True when the screen's focus is remembered between openings.
var remember_focus: bool = false:
	set(value):
		if _write_ok(&"remember_focus"):
			remember_focus = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("ScreenDef: a sealed record cannot be reopened")
			return
		_sealed = value


## Seals the record; `Screens.define` calls it. Safe to call twice.
func seal() -> void:
	_sealed = true


## True once sealed.
func is_sealed() -> bool:
	return _sealed


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("ScreenDef is read-only: %s" % field)
	return not _sealed
