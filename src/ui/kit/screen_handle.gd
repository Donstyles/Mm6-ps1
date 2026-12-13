## The owner's capability for one defined screen (ADR-0011 Decision 6). `open` and `close` are
## commands: call them from a step or an answer, never from a handler. The owner polls `shown` and
## `last_event`; the handle emits nothing. Made only by `Screens.define`.
class_name ScreenHandle
extends RefCounted

## Where the screen is: closed; asked and answered yes, not yet shown; arriving (story 016); open
## and on top; or shown under a screen above.
enum Shown { CLOSED = 0, ASKED = 1, ARRIVING = 2, OPEN = 3, COVERED = 4 }

## `open` refused: the screen is already asked for or shown.
const WHY_ALREADY: StringName = &"already asked or shown"
## `close` refused: the screen is not asked for or shown.
const WHY_NOT_SHOWN: StringName = &"not shown"
## `last_event` values.
const EVENT_DISPLACED: StringName = &"displaced"
const EVENT_CLOSED_FROM_OUTSIDE: StringName = &"closed_from_outside"

var _def: ScreenDef = null
var _root: KitScreen = null
var _asker: ModeAsker = null
var _modes: ModeRequests = null
var _shown: ScreenHandle.Shown = ScreenHandle.Shown.CLOSED
var _last_event: StringName = &""
var _close_asked: bool = false


## Made by `Screens.define` with the sealed definition, the lent root, the owner's asker and Game
## flow's requests.
func _init(def: ScreenDef, root: KitScreen, asker: ModeAsker, modes: ModeRequests) -> void:
	_def = def
	_root = root
	_asker = asker
	_modes = modes


## Asks Game flow for the screen's mode with the owner's asker and returns the answer at once
## (rule 20). On a yes the screen is drawn from the next frame on.
func open() -> RequestAnswer:
	if _shown != ScreenHandle.Shown.CLOSED:
		return _no(WHY_ALREADY)
	var answer: RequestAnswer = _modes.request(_def.mode_id, _asker)
	if answer.answer != RequestAnswer.Answer.NO:
		_shown = ScreenHandle.Shown.ASKED
		_last_event = &""
		_close_asked = false
	return answer


## Asks Game flow to leave the screen's mode (rule 21); the screen is gone the frame after.
func close() -> RequestAnswer:
	if _shown == ScreenHandle.Shown.CLOSED:
		return _no(WHY_NOT_SHOWN)
	var answer: RequestAnswer = _modes.leave(_def.mode_id, _asker)
	if answer.answer == RequestAnswer.Answer.YES:
		_close_asked = true
	return answer


## Where the screen is now.
func shown() -> ScreenHandle.Shown:
	return _shown


## `&"displaced"`, `&"closed_from_outside"` or `&""` since the last `open`.
func last_event() -> StringName:
	return _last_event


## The sealed definition.
func def() -> ScreenDef:
	return _def


## The lent root, kept between openings.
func root() -> KitScreen:
	return _root


## The owner's asker.
func asker() -> ModeAsker:
	return _asker


## Kit only: sets where the screen is.
func mark_shown(state: ScreenHandle.Shown) -> void:
	_shown = state


## Kit only: records what Game flow told the owner.
func mark_event(event: StringName) -> void:
	_last_event = event


## Kit only: true when this closing was asked by the owner or by `back`; clears the mark.
func take_close_asked() -> bool:
	var asked: bool = _close_asked
	_close_asked = false
	return asked


func _no(why: StringName) -> RequestAnswer:
	var answer: RequestAnswer = RequestAnswer.new()
	answer.answer = RequestAnswer.Answer.NO
	answer.why = why
	return answer
