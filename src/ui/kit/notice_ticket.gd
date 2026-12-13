## The poster's view of one posted notice (ADR-0011 Key Interfaces): the owner polls it in a later
## step; it emits no signal. Only the kit's `Notices` writes it, once: answered or dropped.
##
## Example:
## [codeblock]
## var ticket: NoticeTicket = kit.notices().post(request)
## if ticket.answered() and ticket.choice() == NoticeRequest.CHOICE_OK:
##     pass
## [/codeblock]
class_name NoticeTicket
extends RefCounted

## Dropped: the queue held `notice_queue_max` already.
const WHY_QUEUE_FULL: StringName = &"queue_full"
## Dropped: the request had no words, no choice, more than three, or a safe choice not offered.
const WHY_REFUSED: StringName = &"refused"
## Dropped: what was beneath it changed before it was answered.
const WHY_CLOSED_FROM_OUTSIDE: StringName = &"closed_from_outside"
## Dropped: `Notices.post` was called from a handler, not from a step or a drain (one fault).
const WHY_FROM_A_HANDLER: StringName = &"from_a_handler"

var _answered: bool = false
var _choice: StringName = &""
var _dropped: bool = false
var _why: StringName = &""


## True once the player answered it.
func answered() -> bool:
	return _answered


## The answer given; `&""` until answered.
func choice() -> StringName:
	return _choice


## True when it will never be shown or answered.
func dropped() -> bool:
	return _dropped


## Why it was dropped; `&""` otherwise.
func why() -> StringName:
	return _why


## The kit's `Notices` only: records the player's answer. A settled ticket stays as it is.
func set_answer(answer: StringName) -> void:
	if _answered or _dropped:
		return
	_answered = true
	_choice = answer


## The kit's `Notices` only: records that it was dropped and why. A settled ticket stays as it is.
func set_dropped(reason: StringName) -> void:
	if _answered or _dropped:
		return
	_dropped = true
	_why = reason
