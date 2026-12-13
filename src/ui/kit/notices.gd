## The kit's notice queue (Interface foundation rule 24; ADR-0011 Decision 6). `post` is a command
## from a step or a drain; the kit shows the head on its `Notices` layer in its own step, one at a
## time, in the order posted, and the player's answer settles its ticket. Title story 006 built the
## queue, its cap, a refused request, one notice shown with its focus layer and answered with one
## press; kit story 021 the fault for a `post` from a handler (while Game flow announces). Not built
## yet (kit stories 022 to 024): the fault for a `post` in F6 or F7 (no phase is readable here);
## the Notice mode (`request(&"notice", kit_asker)` and `leave`), so a kit notice stops no clock;
## Game flow's notices; any-input notices; `answers_press`.
##
## Example:
## [codeblock]
## var ticket: NoticeTicket = kit.notices().post(NoticeRequest.ok(top.message_key))
## [/codeblock]
class_name Notices
extends RefCounted

## At most this many answers on one notice (rule 24).
const CHOICES_MAX: int = 3

var _queue_max: int = 0
var _logger: Log = null
var _modes: ModeRequests = null
var _parts: KitParts = null
var _requests: Array[NoticeRequest] = []
var _tickets: Array[NoticeTicket] = []
var _showing: KitNotice = null
var _showing_ticket: NoticeTicket = null


## `queue_max` is `KitKnobs.notice_queue_max`: how many may wait behind the one showing. `modes`
## is Game flow's requests, read only to tell a `post` from a handler (null: never told).
func _init(queue_max: int, parts: KitParts, logger: Log, modes: ModeRequests) -> void:
	_queue_max = queue_max
	_parts = parts
	_logger = logger
	_modes = modes


## A command, from a step or a drain: queues `request` and returns its ticket. From a handler
## (while Game flow announces) one fault, nothing queued, the ticket dropped `from_a_handler`.
## Refused (ticket dropped `refused`, one fault) with no words, no choice, more than
## `CHOICES_MAX`, or a safe choice it does not offer; dropped `queue_full`, with one fault, when
## `notice_queue_max` already wait behind the one showing (ADR-0006 D5: a refused command is a
## fault).
func post(request: NoticeRequest) -> NoticeTicket:
	var ticket: NoticeTicket = NoticeTicket.new()
	if _modes != null and _modes.is_announcing():
		if _logger != null:
			_logger.fault(&"kit", "notice post refused: called from a handler ('%s')"
					% (request.message_key if request != null else &""))
		ticket.set_dropped(NoticeTicket.WHY_FROM_A_HANDLER)
		return ticket
	var why: String = _check(request)
	if why != "":
		if _logger != null:
			_logger.fault(&"kit", "notice refused: %s" % why)
		ticket.set_dropped(NoticeTicket.WHY_REFUSED)
		return ticket
	if _requests.size() >= _queue_max:
		if _logger != null:
			_logger.fault(&"kit", "notice refused: %d already wait (notice_queue_max) ('%s')"
					% [_queue_max, request.message_key])
		ticket.set_dropped(NoticeTicket.WHY_QUEUE_FULL)
		return ticket
	_requests.append(request)
	_tickets.append(ticket)
	return ticket


## How many wait behind the one showing.
func waiting() -> int:
	return _requests.size()


## The notice on the `Notices` layer, or null.
func showing() -> KitNotice:
	return _showing


## The ticket of the notice showing, or null.
func showing_ticket() -> NoticeTicket:
	return _showing_ticket


## The kit's step only: with none showing, builds the head under `holder` over `canvas` and opens
## its focus layer on its safe choice. True when one was shown in this call.
func show_next(holder: KitPiece, focus: Focus, canvas: Rect2) -> bool:
	if _showing != null or _requests.is_empty() or holder == null:
		return false
	var notice: KitNotice = KitNotice.new()
	notice.build(_requests.pop_front(), _parts)
	_showing_ticket = _tickets.pop_front()
	notice.place_u = canvas
	holder.add_child(notice)
	notice.lay_out(Vector2.ZERO)
	_showing = notice
	if focus != null:
		focus.push_layer(notice, notice.safe_piece())
	return true


## The kit's step only: the player answered `answer`; the ticket says so, the notice goes and its
## focus layer closes, so focus is where it was beneath.
func answer(answer_id: StringName, focus: Focus) -> void:
	if _showing == null:
		return
	_showing_ticket.set_answer(answer_id)
	_remove(focus)


## The kit's step only: what was beneath changed; the notice showing goes unanswered, its ticket
## dropped `closed_from_outside`.
func close_from_outside(focus: Focus) -> void:
	if _showing == null:
		return
	_showing_ticket.set_dropped(NoticeTicket.WHY_CLOSED_FROM_OUTSIDE)
	_remove(focus)


## Drops the queue and the ports; the notice node goes with the tree. Safe to call twice.
func teardown() -> void:
	_requests.clear()
	_tickets.clear()
	_showing = null
	_showing_ticket = null
	_parts = null
	_modes = null


func _remove(focus: Focus) -> void:
	var notice: KitNotice = _showing
	_showing = null
	_showing_ticket = null
	if focus != null:
		focus.pop_layer(notice)
	if notice.get_parent() != null:
		notice.get_parent().remove_child(notice)
	notice.free()


func _check(request: NoticeRequest) -> String:
	if request == null:
		return "no request"
	if request.message_key == &"":
		return "no words"
	if request.choices.is_empty() or request.choices.size() > CHOICES_MAX:
		return "%d choices, 1 to %d allowed" % [request.choices.size(), CHOICES_MAX]
	if not request.choices.has(request.safe_choice):
		return "the safe choice '%s' is not offered" % request.safe_choice
	return ""
