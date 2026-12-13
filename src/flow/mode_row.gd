## One row of rule 11's table of modes: the seven things rule 2 says a mode states, plus its
## phases and the choices Game flow offers on it. Sealed after Boot (ADR-0007 Decision 7); made by
## the catalog through `from_row` from `FlowSchema`'s `flow_modes` table.
class_name ModeRow
extends RefCounted

## Base modes form the bottom of the stack; overlays sit over one.
enum Kind { BASE, OVERLAY }

## The row's key, an identifier such as `exploring`.
var mode_id: StringName:
	set(value):
		if _write_ok(&"mode_id"):
			mode_id = value
## Base or overlay (rule 3).
var kind: ModeRow.Kind:
	set(value):
		if _write_ok(&"kind"):
			kind = value
## The pause level the mode holds (rule 4).
var level: ClockView.Level:
	set(value):
		if _write_ok(&"level"):
			level = value
## The input context; ignored when `phases` is not empty.
var context: StringName:
	set(value):
		if _write_ok(&"context"):
			context = value
## The named phases, in order (rule 2a); empty for a mode without phases.
var phases: Array[StringName] = []:
	set(value):
		if _write_ok(&"phases"):
			phases = value
## The input context of each phase, parallel to `phases`.
var phase_contexts: Array[StringName] = []:
	set(value):
		if _write_ok(&"phase_contexts"):
			phase_contexts = value
## Parallel to `phases`: true asks for the HUD's plates in that phase; false when not stated.
var phase_plates: Array[bool] = []:
	set(value):
		if _write_ok(&"phase_plates"):
			phase_plates = value
## The ids this mode may be entered from, or `&"launch"`, `&"any_with_pause_menu"`,
## `&"any_but_boot"`.
var entered_from: Array[StringName] = []:
	set(value):
		if _write_ok(&"entered_from"):
			entered_from = value
## True when the pause menu may open over this mode.
var pause_menu: bool:
	set(value):
		if _write_ok(&"pause_menu"):
			pause_menu = value
## Used only when two modes are asked for in one frame (rule 9); higher wins.
var priority: int:
	set(value):
		if _write_ok(&"priority"):
			priority = value
## The choices `ModeChoices` accepts, for modes Game flow owns only.
var choices: Array[StringName] = []:
	set(value):
		if _write_ok(&"choices"):
			choices = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("ModeRow: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed row from a row `FlowSchema` checked. The `kind` and `level` words become their
## enums; missing plates are filled with false, one for each phase. Checks nothing.
static func from_row(row: Dictionary) -> ModeRow:
	var made: ModeRow = ModeRow.new()
	made.mode_id = row["mode_id"]
	made.kind = ModeRow.Kind.OVERLAY if row["kind"] == &"overlay" else ModeRow.Kind.BASE
	made.level = level_from_word(row["level"])
	made.context = row["context"]
	made.phases = _names(row["phases"])
	made.phase_contexts = _names(row["phase_contexts"])
	var plates: Array[bool] = []
	plates.assign(row["phase_plates"])
	while plates.size() < made.phases.size():
		plates.append(false)
	plates.make_read_only()
	made.phase_plates = plates
	made.entered_from = _names(row["entered_from"])
	made.pause_menu = row["pause_menu"]
	made.priority = row["priority"]
	made.choices = _names(row["choices"])
	made._sealed = true
	return made


## Returns the `ClockView.Level` for a `level` word: `running`, `staged` or `stopped`.
static func level_from_word(word: StringName) -> ClockView.Level:
	match word:
		&"running":
			return ClockView.Level.RUNNING
		&"staged":
			return ClockView.Level.STAGED
		_:
			return ClockView.Level.STOPPED


static func _names(source: Array) -> Array[StringName]:
	var copy: Array[StringName] = []
	copy.assign(source)
	copy.make_read_only()
	return copy


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("ModeRow is read-only: %s" % field)
	return not _sealed
