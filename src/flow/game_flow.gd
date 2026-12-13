## Game flow (system 6): the mode stack, the pause level and the clocks (ADR-0004). This story
## holds the stack, `start`, `request`, `apply_pending` and the clock adapter; later stories add
## one rule each. Asked at once in a frame, a change takes effect in the next frame's F0.
class_name GameFlow
extends ModeRequests

## Formula 4's `max_play_step`: the longest frame, in seconds. The engine's cap is pinned to it.
const MAX_FRAME_TIME: float = 1.0

## Rule 11a's refusal reasons.
const WHY_NOT_FROM: StringName = &"not from this mode"
const WHY_ON_STACK: StringName = &"already on the stack"
const WHY_STACK_FULL: StringName = &"stack full"
const WHY_LOWER: StringName = &"lower priority"
const WHY_SAME: StringName = &"same priority, asked later"
const WHY_UNKNOWN: StringName = &"unknown mode"
## Rule 10's refusals of a leave (and, from story 024, of a swap or phase change).
const WHY_NOT_ON_TOP: StringName = &"not on top"
const WHY_NOT_OWNER: StringName = &"not its owner"
## A leave of the base mode: the bottom of the stack is never left (rule 3).
const WHY_BASE: StringName = &"base mode"
## A phase change asked of a mode with no phase after the present one.
const WHY_NO_PHASE: StringName = &"no next phase"

## Rule 11a's reasons the top is there, by key.
const REASON_PLAYER: StringName = &"asked by the player"
const REASON_OWNER: StringName = &"asked by its owner"
const REASON_ITSELF: StringName = &"by itself"
## The event told to the owner of an overlay a base change closed (rule 10).
const EVENT_CLOSED: StringName = &"closed_from_outside"
const REASON_RETURNED: StringName = &"returned to"
## The events told to an asker (rules 8, 8a).
const EVENT_DISPLACED: StringName = &"displaced"
const EVENT_HELD: StringName = &"held"
## The modes whose names rule 8a gives a rule of their own.
const MODE_DEFEAT: StringName = &"defeat"
const MODE_NOTICE: StringName = &"notice"
const MODE_TITLE: StringName = &"title"
## The kinds of notice Game flow raises (ADR-0004 Decision 9), and the choices each offers.
const NOTICE_STALL: StringName = &"stall"
const NOTICE_FAILURE: StringName = &"failure"
const NOTICE_QUIT_ONLY: StringName = &"quit_only"
const CHOICE_KEEP_WAITING: StringName = &"keep_waiting"
const CHOICE_GIVE_UP: StringName = &"give_up"
const CHOICE_TRY_AGAIN: StringName = &"try_again"
const CHOICE_QUIT: StringName = &"quit"
## Refused: the choice is not one the mode offers.
const WHY_NOT_OFFERED: StringName = &"not offered"
## Rule 18's message keys when no task gave one (ADR-0004 amendment 2026-12-13, B).
const KEY_LOAD_FAILED: StringName = &"sys.flow.load_failed"
const KEY_LOAD_GIVEN_UP: StringName = &"sys.flow.load_given_up"
const KEY_PLAY_UNSOUND: StringName = &"sys.flow.play_unsound"
## Rule 17's reasons Pause is entered for, besides the player's own ask.
const REASON_CONTROLLER: StringName = &"controller lost"
const REASON_FOCUS: StringName = &"window in the background"
## The notice Game flow raises over Pause for a lost controller (Decision 9), and its one choice.
const NOTICE_CONTROLLER_LOST: StringName = &"controller_lost"
const CHOICE_DISMISS: StringName = &"dismiss"
## Refused because Game flow is announcing (ADR-0006 Decision 6).
const WHY_ANNOUNCING: StringName = &"announcing"

## How many slow requests may be live at once (rule 7 names no count). When the list is full the
## oldest is dropped with a fault. A capacity bound, not a design value; the technical director may
## set another later.
const SLOW_SLOTS: int = 8

## A numerical guard for comparing times (ADR-0004 Decision 5), not a design value.
const TIME_EPSILON: float = 1e-6


## One mode on the stack: its row, the asker that entered it and its phase.
class _Entry:
	extends RefCounted
	var row: ModeRow
	var owner: ModeAsker
	var phase: StringName = &""
	var notice_kind: StringName = &""
	var notice_choices: Array[StringName] = []


## The one change accepted this frame.
class _Change:
	extends RefCounted
	var row: ModeRow
	var asker: ModeAsker
	var priority: int = 0
	var reason: StringName = &""
	var leave_tasks: Array[LoadingTask] = []
	var tasks: Array[LoadingTask] = []
	var then_mode: StringName = &""
	# True when the change is the leave of `row`, the mode on top.
	var leaving: bool = false
	# True when the change replaces the mode on top, `left`, by `row` in one change (rule 8a).
	var replaces: bool = false
	var left: ModeRow
	var notice_kind: StringName = &""
	var notice_choices: Array[StringName] = []
	var message_key: StringName = &""
	# Rule 17: every reason the change is for, when more than one; empty means `[reason]`.
	var reasons: Array[StringName] = []


## One live slow request.
class _Slow:
	extends RefCounted
	var speed: float = 1.0
	var duration: float = 0.0
	var made_at: float = 0.0


## The choice adapter: holds only Game flow's method (ADR-0005 Decision 3).
class _Choices:
	extends ModeChoices
	var _choose: Callable

	func _init(choose_with: Callable) -> void:
		_choose = choose_with

	func choose(mode_id: StringName, choice: StringName) -> RequestAnswer:
		return _choose.call(mode_id, choice)


## The quit adapter (ADR-0004 amendment 2026-12-13 (A)): holds only Game flow's `quit_game`
## Callable, never Game flow, and the logger for the one fault when Game flow is gone.
class _Quit:
	extends GameQuit
	var _quit: Callable
	var _logger: Log

	func _init(quit_with: Callable, logger: Log) -> void:
		_quit = quit_with
		_logger = logger

	## As `GameFlow.quit_game()`; one fault and nothing else when Game flow is gone.
	func quit_game() -> void:
		if not _quit.is_valid():
			if _logger != null:
				_logger.fault(&"flow", "quit_game asked after Game flow was freed")
			return
		_quit.call()


## The clock adapter: holds only Game flow's method, never Game flow (ADR-0005 Decision 3).
class _Source:
	extends ClockSource
	var _advance: Callable

	func _init(advance_with: Callable) -> void:
		_advance = advance_with

	func advance(frame_time: float) -> void:
		_advance.call(frame_time)


var _rows: Dictionary[StringName, ModeRow] = {}
var _tuning: FlowTuning
var _writer: ClockWriter
var _clocks: ClockView
var _app_exit: AppExit
var _deferrer: Deferrer
var _logger: Log
var _own_asker: ModeAsker = ModeAsker.new(&"game_flow")
var _source: _Source
var _choices: _Choices
var _quit: _Quit
# Rule 7's requests: SLOW_SLOTS records made once, the first `_slow_count` live, oldest first.
var _slows: Array[_Slow] = []
var _slow_count: int = 0
var _stack: Array[_Entry] = []
var _accepted: _Change = null
# Rule 8a: the asker of a Defeat held for the change that makes Exploring the top again, or null.
var _held_defeat: ModeAsker = null
# Rule 11b: stage seconds the stand-in Defeat has spent in Watching; reset when Defeat is entered.
var _watch_count: float = 0.0
# Rule 2a: the mode whose owner was granted a phase change this frame, or `&""`.
var _granted_phase: StringName = &""
var _level: ClockView.Level = ClockView.Level.STOPPED
var _top: TopState = TopState.new()
var _launch_tasks: Array[LoadingTask] = []
var _then_mode: StringName = &""
var _start_done: bool = false
var _announcing: bool = false
var _closing: bool = false
# Rule 19: a quit asked during an announcement, kept for the next F0 close step.
var _quit_kept: bool = false
var _run_abandoned: bool = false
# Loading's run: leave tasks then tasks as one list, where `tasks` start, the current index, and
# whether the current task has begun and the run has asked for its mode.
var _run: Array[LoadingTask] = []
var _run_tasks_start: int = 0
var _run_index: int = 0
var _run_begun: bool = false
# True once the run has stopped: every task done and the end asked, or the run abandoned.
var _run_asked: bool = false
# Recorded by a notice's choice or by `_on_overflowed`, acted on in the next `step_loading`.
var _retry: bool = false
var _give_up: bool = false
var _overflowed: bool = false
var _run_then_mode: StringName = &""
var _last_progress_time: float = 0.0
# Formula 1's fault, logged once: the stack was found empty after the first mode was applied.
var _empty_stack_logged: bool = false
# Rule 15: the level the last frame wrote, and the interface time the level last turned Running.
var _level_before_frame: ClockView.Level = ClockView.Level.STOPPED
var _running_since: float = 0.0
# Rule 21: seconds played, counted by `_advance` while the level is below Stopped.
var _play_time: float = 0.0
# Rule 17's held reasons: the controller is lost until a device answers or it returns; the window
# is out of focus until it has focus again. `_pause_on_focus_loss` is the player's option, handed
# in by App's options handout; on until it says otherwise.
var _controller_lost: bool = false
var _focus_out: bool = false
var _pause_on_focus_loss: bool = true
# True from the Pause that took a lost controller's reason until the notice is raised over it.
var _controller_notice_due: bool = false


## Builds Game flow over sealed rows and knobs. `writer` is the only `ClockWriter`; `clocks` is
## its view; nothing here reads a file or a path.
func _init(modes: Array[ModeRow], tuning: FlowTuning, writer: ClockWriter, clocks: ClockView,
		app_exit: AppExit, deferrer: Deferrer, logger: Log) -> void:
	for row: ModeRow in modes:
		_rows[row.mode_id] = row
	_tuning = tuning
	_writer = writer
	_clocks = clocks
	_app_exit = app_exit
	_deferrer = deferrer
	_logger = logger
	_source = _Source.new(_advance)
	_choices = _Choices.new(_choose)
	_quit = _Quit.new(quit_game, logger)
	for i: int in SLOW_SLOTS:
		_slows.append(_Slow.new())


## Makes `boot_mode` the pending entry, applied in frame 1's F0, entered from launch. Boot
## stage 13 calls it once; `launch_tasks` and `then_mode` are for Loading (story 013).
func start(boot_mode: StringName, launch_tasks: Array[LoadingTask], then_mode: StringName) -> void:
	_launch_tasks = launch_tasks
	_then_mode = then_mode
	_start_done = true
	if not _rows.has(boot_mode):
		_logger.fault(&"game_flow", "start: unknown mode '%s'" % boot_mode)
		return
	_accept(_rows[boot_mode], _own_asker, REASON_ITSELF)


## The adapter App hands to the frame loop.
func clock_source() -> ClockSource:
	return _source


## The level the clocks were last written with: this frame's, from F2 on.
func level_in_force() -> ClockView.Level:
	return _level


## Rule 21: seconds the player has played, summed from each frame's time (cut at 1.0 s) while the
## level is Running or Staged. Not saved yet: storing it waits for ADR-0003.
func play_time() -> float:
	return _play_time


## True while the three announcements of one change are being emitted.
func is_announcing() -> bool:
	return _announcing


## Asks to enter `mode_id` (rule 8). Answered now against this frame's stack; a yes is applied
## by `apply_pending` in the next frame's F0.
func request(mode_id: StringName, asker: ModeAsker) -> RequestAnswer:
	return _request(mode_id, asker, REASON_OWNER)


## Asks for Loading (rule 18). The run is `leave_tasks` then `tasks`, one task at a time, one
## slice a frame; after the last Game flow asks for `then_mode`. Answered as for `request`.
func request_loading(leave_tasks: Array[LoadingTask], tasks: Array[LoadingTask],
		then_mode_id: StringName, asker: ModeAsker) -> RequestAnswer:
	return _request_loading(leave_tasks, tasks, then_mode_id, asker, REASON_OWNER)


func _request_loading(leave_tasks: Array[LoadingTask], tasks: Array[LoadingTask],
		then_mode_id: StringName, asker: ModeAsker, reason: StringName) -> RequestAnswer:
	var answer: RequestAnswer = _request(&"loading", asker, reason)
	if answer.answer == RequestAnswer.Answer.YES:
		_accepted.leave_tasks = leave_tasks
		_accepted.tasks = tasks
		_accepted.then_mode = then_mode_id
	return answer


# Rule 8 with the reason the mode will be on top for.
func _request(mode_id: StringName, asker: ModeAsker, reason: StringName) -> RequestAnswer:
	if _announcing:
		_logger.fault(&"game_flow", "request '%s' refused: Game flow is announcing" % mode_id)
		return _no(WHY_ANNOUNCING)
	if not _rows.has(mode_id):
		return _no(WHY_UNKNOWN)
	var row: ModeRow = _rows[mode_id]
	if _on_stack(mode_id):
		return _no(WHY_ON_STACK)
	if _stack.size() >= _tuning.max_stack_depth:
		return _no(WHY_STACK_FULL)
	if mode_id == MODE_DEFEAT and _defeat_is_held(row):
		return _hold_defeat(row, asker)
	if not _may_enter(row):
		return _no(WHY_NOT_FROM)
	var refused: RequestAnswer = _settle(row.priority)
	if refused != null:
		return refused
	_accept(row, asker, reason)
	return RequestAnswer.new()


## Rule 10: asks to leave `mode_id`, which must be on top and may be left only by the asker that
## entered it (tokens compared with `is_same`, never by label). Answered at once; a yes applies at
## the next F0 and the mode beneath comes back on top, "returned to". Refused: "not on top",
## "not its owner", "base mode" (the bottom is never left), or "lower priority" / "same priority,
## asked later" against the change already accepted this frame (a leave has the priority of the
## mode left, ADR-0004 Decision 9).
func leave(mode_id: StringName, asker: ModeAsker) -> RequestAnswer:
	if _announcing:
		_logger.fault(&"game_flow", "leave '%s' refused: Game flow is announcing" % mode_id)
		return _no(WHY_ANNOUNCING)
	if _stack.is_empty() or _stack[_stack.size() - 1].row.mode_id != mode_id:
		return _no(WHY_NOT_ON_TOP)
	var entry: _Entry = _stack[_stack.size() - 1]
	if not is_same(entry.owner, asker):
		return _no(WHY_NOT_OWNER)
	if _stack.size() == 1:
		return _no(WHY_BASE)
	var released: ModeRow = _released_defeat(entry.row)
	var refused: RequestAnswer = _settle(entry.row.priority if released == null else released.priority)
	if refused != null:
		return refused
	if released != null:
		# Rule 8a: the Notice's leave and Defeat's entry are one change, at Defeat's priority.
		_accept(released, _held_defeat, REASON_OWNER)
		_accepted.replaces = true
		_accepted.left = entry.row
		return RequestAnswer.new()
	_accept(entry.row, asker, REASON_RETURNED)
	_accepted.leaving = true
	return RequestAnswer.new()


## Rule 8, the swap: the owner of `mode_left`, on top, asks to leave it and enter `mode_entered` in
## one change, so the level never drops between them. `mode_entered` is checked as if `mode_left`
## were already gone: against the mode beneath, the stack and the priorities of rule 9 (a swap has
## the priority of the mode entered). Refused as `leave` is ("not on top", "not its owner", "base
## mode") and as `request` is ("unknown mode", "already on the stack", "not from this mode", "lower
## priority", "same priority, asked later"). A yes replaces the top at the next F0.
func swap(mode_left: StringName, mode_entered: StringName, asker: ModeAsker) -> RequestAnswer:
	if _announcing:
		_logger.fault(&"game_flow", "swap '%s' refused: Game flow is announcing" % mode_left)
		return _no(WHY_ANNOUNCING)
	if _stack.is_empty() or _stack[_stack.size() - 1].row.mode_id != mode_left:
		return _no(WHY_NOT_ON_TOP)
	var entry: _Entry = _stack[_stack.size() - 1]
	if not is_same(entry.owner, asker):
		return _no(WHY_NOT_OWNER)
	if _stack.size() == 1:
		return _no(WHY_BASE)
	if not _rows.has(mode_entered):
		return _no(WHY_UNKNOWN)
	var row: ModeRow = _rows[mode_entered]
	if _on_stack(mode_entered):
		return _no(WHY_ON_STACK)
	if row.kind == ModeRow.Kind.BASE or not _may_enter_over(row, _stack[_stack.size() - 2].row):
		return _no(WHY_NOT_FROM)
	var refused: RequestAnswer = _settle(row.priority)
	if refused != null:
		return refused
	_accept(row, asker, REASON_OWNER)
	_accepted.replaces = true
	_accepted.left = entry.row
	return RequestAnswer.new()


## Rule 2a: the owner of `mode_id`, on top, asks for its next phase (Defeat: Watching, then Menu).
## Answered at once; a yes applies at the next F0 when no stack change is applied then, and is
## announced as one PHASE_CHANGED with the new `top()`. Refused "not on top", "not its owner" or
## "no next phase" (none, or already the last).
func next_phase(mode_id: StringName, asker: ModeAsker) -> RequestAnswer:
	if _announcing:
		_logger.fault(&"game_flow", "next_phase '%s' refused: Game flow is announcing" % mode_id)
		return _no(WHY_ANNOUNCING)
	if _stack.is_empty() or _stack[_stack.size() - 1].row.mode_id != mode_id:
		return _no(WHY_NOT_ON_TOP)
	var entry: _Entry = _stack[_stack.size() - 1]
	if not is_same(entry.owner, asker):
		return _no(WHY_NOT_OWNER)
	if entry.row.phases.find(entry.phase) + 1 >= entry.row.phases.size() \
			or entry.row.phases.is_empty():
		return _no(WHY_NO_PHASE)
	_granted_phase = mode_id
	return RequestAnswer.new()


## Rule 7: the world runs at `speed` (held to 0 to 1) for `duration` seconds (cut to
## `slow_max_duration`) counted on the interface clock from now; the lowest live speed wins
## (formula 3). Refused while announcing. At most `SLOW_SLOTS` are live: past that the oldest is
## dropped with a fault. Made in F6 it first counts in the next frame's F1. Keeps no new record.
func slow(speed: float, duration: float) -> void:
	if _announcing:
		_logger.fault(&"game_flow", "slow refused: Game flow is announcing")
		return
	if _slow_count >= SLOW_SLOTS:
		_logger.fault(&"game_flow", "slow list full: the oldest request is dropped")
		_slows.append(_slows.pop_front())
		_slow_count -= 1
	var made: _Slow = _slows[_slow_count]
	_slow_count += 1
	made.speed = clampf(speed, 0.0, 1.0)
	made.duration = minf(duration, _tuning.slow_max_duration)
	made.made_at = _clocks.interface_time()


## What is on top now, made when the stack last changed.
func top() -> TopState:
	return _top


## The adapter App hands to the interface layer for the player's choice on a mode Game flow owns.
func mode_choices() -> ModeChoices:
	return _choices


## The one quit adapter, made in `_init`: App hands it at Boot stage 10 (f) only to a system 35
## screen owner whose screen has a "Quit" entry (ADR-0004 amendment 2026-12-13 (A)).
func game_quit() -> GameQuit:
	return _quit


## Accepted only when `mode_id` is on top, Game flow owns it and offers `choice`; anything else is
## refused with one fault. Answered at once, applied at the next F0 (Decision 9's table). Pause and
## Defeat are Game flow's by their rows (those with `choices`, whoever asked for them); a Notice is
## Game flow's only when Game flow raised it (a kit notice is left by the kit, never through here).
func _choose(mode_id: StringName, choice: StringName) -> RequestAnswer:
	if _announcing:
		_logger.fault(&"game_flow", "choose '%s' refused: Game flow is announcing" % choice)
		return _no(WHY_ANNOUNCING)
	if _stack.is_empty() or _stack[_stack.size() - 1].row.mode_id != mode_id:
		_logger.fault(&"game_flow", "choose '%s' refused: '%s' is not on top" % [choice, mode_id])
		return _no(WHY_NOT_ON_TOP)
	var entry: _Entry = _stack[_stack.size() - 1]
	var offered: Array[StringName] = _offered_choices(entry)
	if offered.is_empty():
		_logger.fault(&"game_flow", "choose '%s' refused: Game flow does not offer choices on '%s'" % [choice, mode_id])
		return _no(WHY_NOT_OWNER)
	if not offered.has(choice):
		_logger.fault(&"game_flow", "choose '%s' refused: not offered by '%s'" % [choice, mode_id])
		return _no(WHY_NOT_OFFERED)
	if choice == CHOICE_QUIT:
		quit_game()
		return RequestAnswer.new()
	if mode_id == MODE_DEFEAT:
		return _try_again_from_defeat()
	var refused: RequestAnswer = _settle(entry.row.priority)
	if refused != null:
		return refused
	_accept(entry.row, _own_asker, REASON_RETURNED)
	_accepted.leaving = true
	match choice:
		CHOICE_KEEP_WAITING:
			_last_progress_time = _clocks.interface_time()
		CHOICE_GIVE_UP:
			_give_up = true
		CHOICE_TRY_AGAIN:
			_retry = true
	return RequestAnswer.new()


# The choices Game flow offers on `entry` now, empty when none: a Notice's are those Game flow gave
# it (none on a kit's); Defeat's only in its last (Menu) phase; any other row's are its `choices`.
func _offered_choices(entry: _Entry) -> Array[StringName]:
	var none: Array[StringName] = []
	if entry.row.mode_id == MODE_NOTICE:
		return entry.notice_choices if is_same(entry.owner, _own_asker) else none
	if entry.row.mode_id == MODE_DEFEAT and entry.row.phases.find(entry.phase) < entry.row.phases.size() - 1:
		return none
	return entry.row.choices


# Rule 11b: "Try again" asks for Loading from Defeat with the launch tasks `start` was given, so an
# attempt starts as the first did; Loading is a base mode and closes Exploring and Defeat.
func _try_again_from_defeat() -> RequestAnswer:
	var none: Array[LoadingTask] = []
	return _request_loading(none, _launch_tasks, _then_mode, _own_asker, REASON_PLAYER)


## `Deferrer.overflowed`'s handler (ADR-0006 Decision 8 rule 5): only records. The rest of the
## frame runs as it is; the next F0 treats it as a failed leave task (rule 17).
func _on_overflowed(_last_method: StringName, _dropped: int) -> void:
	_overflowed = true


## First step of `f0_modes` (step 1a, rule 19): when the window asked to close, begins closing in
## this frame; the change accepted last frame is not applied and Loading runs no slice. Never
## refused, never waits; acts once.
func begin_closing_if_asked(_clocks_now: ClockView) -> void:
	if not _closing and (_quit_kept or _app_exit.close_requested()):
		_begin_closing()


## Rules 11b and 19, from a screen's "Quit" (called in F2): begins closing at once and abandons
## Loading's begun tasks itself, since no later F0 comes this frame. Does nothing once closing began.
## Asked by a listener during an announcement, it is never refused: it is kept, and the next F0
## close step begins closing, as it does for the window's request.
func quit_game() -> void:
	if _announcing:
		_quit_kept = true
		return
	if _closing:
		return
	_begin_closing()
	_abandon_run()


## True once closing began; it never ends.
func is_closing() -> bool:
	return _closing


# Decision 8: tells the listeners, records the exit wish and applies nothing more.
func _begin_closing() -> void:
	_closing = true
	_accepted = null
	closing_began.emit()
	_app_exit.exit_after_frame()


# Lets go of every begun task of Loading's run, once: the current task first, then newest first.
func _abandon_run() -> void:
	if _run_abandoned or _stack.is_empty() or _stack[0].row.mode_id != &"loading" or _run_asked:
		return
	_abandon_begun()


# Calls `abandon` on every begun task of the run, once: the current task first, then newest first.
func _abandon_begun() -> void:
	_run_abandoned = true
	var last: int = _run_index if _run_begun else _run_index - 1
	for i: int in range(mini(last, _run.size() - 1), -1, -1):
		_run[i].abandon()


## Second step of `f0_modes`: applies the one change accepted last frame; nothing once closing began.
func apply_pending(_clocks_now: ClockView) -> void:
	if _closing:
		return
	var granted: StringName = _granted_phase
	_granted_phase = &""
	var top_before: TopState = _top
	if _accepted != null:
		_apply_accepted()
	elif granted != &"":
		_apply_phase(granted)
	if _top != top_before:
		_look_again_at_reasons()
	if _start_done and not _stack.is_empty() and _stack[_stack.size() - 1].row.mode_id == &"boot" \
			and _accepted == null:
		_leave_boot()


# Decision 4, Launch (step 1e): Boot is left for Title when a Title row exists, else for Loading
# with the launch tasks and no leave tasks, then the launch's `then_mode`. Applied next frame.
func _leave_boot() -> void:
	if _rows.has(&"title"):
		_request(&"title", _own_asker, REASON_ITSELF)
		return
	var none: Array[LoadingTask] = []
	_request_loading(none, _launch_tasks, _then_mode, _own_asker, REASON_ITSELF)


func _apply_accepted() -> void:
	var change: _Change = _accepted
	_accepted = null
	if change.leaving:
		_apply_leave(change)
		return
	var entry: _Entry = _Entry.new()
	entry.row = change.row
	entry.owner = change.asker
	entry.notice_kind = change.notice_kind
	entry.notice_choices = change.notice_choices
	if not change.row.phases.is_empty():
		entry.phase = change.row.phases[0]
	var announced: ModeChange = ModeChange.new()
	announced.mode_entered = change.row.mode_id
	if change.row.mode_id == MODE_DEFEAT:
		_held_defeat = null
		_watch_count = 0.0
	if change.replaces:
		announced.kind = ModeChange.Kind.REPLACED
		announced.mode_left = change.left.mode_id
		_stack.pop_back()
	elif change.row.kind == ModeRow.Kind.BASE:
		_held_defeat = null
		if _stack.is_empty():
			announced.kind = ModeChange.Kind.ENTERED
		else:
			announced.kind = ModeChange.Kind.BASE_REPLACED
			announced.mode_left = _stack[_stack.size() - 1].row.mode_id
			_tell_closed_from_outside(announced)
		_stack.clear()
	else:
		announced.kind = ModeChange.Kind.ENTERED
	_stack.append(entry)
	if change.row.mode_id == &"loading":
		_begin_run(change)
	var level_before: ClockView.Level = _level
	_level = _level_of_stack()
	_top = _make_top()
	if change.reasons.is_empty():
		_top.reasons = [change.reason] as Array[StringName]
	else:
		_top.reasons = change.reasons.duplicate()
	_top.message_key = change.message_key
	if change.row.mode_id == &"pause" and change.reasons.has(REASON_CONTROLLER):
		_controller_notice_due = true
	_announce(announced, level_before != _level)


# Rule 2a: the granted phase change, when its mode is still on top and has a phase left.
func _apply_phase(mode_id: StringName) -> void:
	if _stack.is_empty():
		return
	var entry: _Entry = _stack[_stack.size() - 1]
	var next: int = entry.row.phases.find(entry.phase) + 1
	if entry.row.mode_id != mode_id or entry.row.phases.is_empty() or next >= entry.row.phases.size():
		return
	entry.phase = entry.row.phases[next]
	var reasons: Array[StringName] = _top.reasons
	_top = _make_top()
	_top.reasons = reasons
	var announced: ModeChange = ModeChange.new()
	announced.kind = ModeChange.Kind.PHASE_CHANGED
	announced.mode_entered = mode_id
	_announce(announced, false)


# Rule 10: each overlay's owner is told `closed_from_outside`, top down, before the stack burst.
# Handlers may not ask for anything meanwhile, as in an announcement.
func _tell_closed_from_outside(announced: ModeChange) -> void:
	_announcing = true
	for i: int in range(_stack.size() - 1, 0, -1):
		announced.closed.append(_stack[i].row.mode_id)
		asker_told.emit(_stack[i].owner, _stack[i].row.mode_id, EVENT_CLOSED)
	_announcing = false


# Rule 10: the top goes and the mode beneath is on top again.
func _apply_leave(change: _Change) -> void:
	var announced: ModeChange = ModeChange.new()
	announced.kind = ModeChange.Kind.LEFT
	announced.mode_left = change.row.mode_id
	_stack.pop_back()
	var level_before: ClockView.Level = _level
	_level = _level_of_stack()
	_top = _make_top()
	_top.reasons = [change.reason] as Array[StringName]
	_announce(announced, level_before != _level)


# Rule 20: one burst, the state final before it. Handlers may not ask for anything meanwhile.
func _announce(announced: ModeChange, level_changed_now: bool) -> void:
	_announcing = true
	mode_changed.emit(announced)
	if level_changed_now:
		level_changed.emit(_level)
	top_changed.emit(_top)
	_announcing = false


## Game flow's handler for the player's `open_system_menu`: defers a named method that asks for
## Pause, since a handler never asks itself (ADR-0006 Decision 5). Story 034 wires it to Input.
func _on_system_menu_pressed() -> void:
	_deferrer.defer(_ask_pause_for_player)


## Hands in the player's option `pause_on_focus_loss` (GDD Tuning Knobs); only stores it
## (ADR-0015 Decision 8). When it is off a lost window changes nothing.
func set_pause_on_focus_loss(on: bool) -> void:
	_pause_on_focus_loss = on


## Rule 17: the window lost focus. Records it and defers the check (a handler never asks).
func _on_focus_lost() -> void:
	_focus_out = true
	_deferrer.defer(_check_held_reasons)


## Rule 17: the window has focus again; the reason ends. Pause stays on top.
func _on_focus_regained() -> void:
	_focus_out = false


## Rule 17: the active controller was lost. Records it and defers the check.
func _on_controller_lost() -> void:
	_controller_lost = true
	_deferrer.defer(_check_held_reasons)


## Rule 17: the lost controller came back. The reason does not end here: it "holds until any
## device produces input" (`_on_input_arrived_after_loss`). Kept wired so the pair stays whole.
func _on_controller_returned() -> void:
	pass


## Rule 17: a device produced input after a loss, so the player is back: the reason ends.
func _on_input_arrived_after_loss() -> void:
	_controller_lost = false
	_deferrer.defer(_check_held_reasons)


# Rule 17's reasons that hold now, controller first.
func _held_reasons() -> Array[StringName]:
	var held: Array[StringName] = []
	if _controller_lost:
		held.append(REASON_CONTROLLER)
	if _focus_out and _pause_on_focus_loss:
		held.append(REASON_FOCUS)
	return held


# True when Pause may be entered over the top now.
func _top_allows_pause() -> bool:
	return not _stack.is_empty() and _rows.has(&"pause") and not _on_stack(&"pause") \
			and _may_enter(_rows[&"pause"])


# The deferred check of rule 17: Pause for the held reasons where the top allows it, else the
# reasons are announced on the top as it is.
func _check_held_reasons() -> void:
	var held: Array[StringName] = _held_reasons()
	if held.is_empty() or _closing or _stack.is_empty():
		return
	if _top_allows_pause():
		_ask_pause_for(held)
	elif _accepted != null and _accepted.row.mode_id == &"pause":
		_merge_reasons(held)
	else:
		_announce_reasons(held)


# Step 1d of Decision 3: the top changed, so the held reasons are looked at again.
func _look_again_at_reasons() -> void:
	if _controller_notice_due and not _stack.is_empty() \
			and _stack[_stack.size() - 1].row.mode_id == &"pause":
		_controller_notice_due = false
		if _controller_lost and _accepted == null:
			var choices: Array[StringName] = [CHOICE_DISMISS]
			_raise_notice(NOTICE_CONTROLLER_LOST, choices, &"")
		return
	var held: Array[StringName] = _held_reasons()
	if not held.is_empty() and _accepted == null and _top_allows_pause():
		_ask_pause_for(held)


# Asks for Pause with every held reason on it.
func _ask_pause_for(held: Array[StringName]) -> void:
	var answer: RequestAnswer = _request(&"pause", _own_asker, held[0])
	if answer.answer == RequestAnswer.Answer.YES:
		_accepted.reasons = held.duplicate()
	elif _accepted != null and _accepted.row.mode_id == &"pause":
		_merge_reasons(held)


# Adds the held reasons to the Pause already accepted this frame, so one Pause carries both.
func _merge_reasons(held: Array[StringName]) -> void:
	if _accepted.reasons.is_empty():
		_accepted.reasons = [_accepted.reason] as Array[StringName]
	for reason: StringName in held:
		if not _accepted.reasons.has(reason):
			_accepted.reasons.append(reason)


# No mode changes: each held reason not yet on the top is added to it and announced, once
# (Decision 9: any `TopState` field change). A window out of focus while Pause is open adds nothing.
func _announce_reasons(held: Array[StringName]) -> void:
	var fresh: Array[StringName] = []
	for reason: StringName in held:
		if _top.reasons.has(reason):
			continue
		if reason == REASON_FOCUS and _top.mode_id == &"pause":
			continue
		fresh.append(reason)
	if fresh.is_empty():
		return
	var old: TopState = _top
	_top = _make_top()
	_top.reasons = old.reasons.duplicate()
	_top.reasons.append_array(fresh)
	_top.message_key = old.message_key
	_announcing = true
	top_changed.emit(_top)
	_announcing = false


# The deferred answer: Pause, for the player's sake, owned by Game flow.
func _ask_pause_for_player() -> void:
	_request(&"pause", _own_asker, REASON_PLAYER)


## Disconnects every connection made to Game flow (all made by `Wiring`). Safe to call twice;
## emits nothing (ADR-0005 Decision 10).
func teardown() -> void:
	for connection: Dictionary in get_incoming_connections():
		var announced: Signal = connection["signal"]
		announced.disconnect(connection["callable"])


## Second step of `f0_modes`: while Loading is the base mode, the current task does one slice
## (rule 18). A task that becomes current is begun, then sliced in the same frame; after the last
## `DONE`, or at once for a run with no tasks, Game flow asks for the run's `then_mode`. Once closing
## began it runs no slice and abandons the begun tasks, once (rule 19).
func step_loading(clocks_now: ClockView) -> void:
	if _deferrer.pending() != 0:
		_logger.fault(&"game_flow", "step_loading: %d deferred calls pending, the drain before it missed them" % _deferrer.pending())
	if _closing:
		_abandon_run()
		return
	if _overflowed:
		_overflowed = false
		_end_play(KEY_PLAY_UNSOUND)
		return
	if _stack.is_empty() or _stack[0].row.mode_id != &"loading":
		return
	if _stack[_stack.size() - 1].row.mode_id == &"loading":
		if _retry:
			_retry = false
			_restart_run()
		elif _give_up:
			_give_up = false
			_fail_run(KEY_LOAD_GIVEN_UP, _run_index < _run_tasks_start)
			return
	if _run_asked:
		return
	if _run_index >= _run.size():
		if _stack[_stack.size() - 1].row.mode_id == &"loading":
			_end_run()
		return
	var task: LoadingTask = _run[_run_index]
	if not _run_begun:
		task.begin()
		_run_begun = true
	var status: LoadingTask.Status = task.run_slice(clocks_now)
	if status == LoadingTask.Status.FAILED:
		var key: StringName = task.failure_text_key()
		_fail_run(key if key != &"" else KEY_LOAD_FAILED, _run_index < _run_tasks_start)
		return
	if status == LoadingTask.Status.PROGRESSED or status == LoadingTask.Status.DONE:
		_last_progress_time = clocks_now.interface_time()
	if status == LoadingTask.Status.DONE:
		_run_index += 1
		_run_begun = false
		if _run_index >= _run.size():
			# Under a notice the end waits until the notice is left.
			if _stack[_stack.size() - 1].row.mode_id == &"loading":
				_end_run()
			return
	_check_stall(clocks_now)


# Formula 5: no progress for `loading_stall_time` raises the stall notice, once; slices go on.
func _check_stall(clocks_now: ClockView) -> void:
	if clocks_now.interface_time() - _last_progress_time < _tuning.loading_stall_time:
		return
	if _owns_notice_on_top() or (_accepted != null and _accepted.row.mode_id != MODE_NOTICE):
		return
	var choices: Array[StringName] = [CHOICE_KEEP_WAITING, CHOICE_GIVE_UP]
	_raise_notice(NOTICE_STALL, choices, &"")


# True when Game flow's own Notice is on top or is the change accepted this frame; a kit's is not
# (Decision 9: Game flow's notice displaces it).
func _owns_notice_on_top() -> bool:
	if _accepted != null and _accepted.row.mode_id == MODE_NOTICE and is_same(_accepted.asker, _own_asker):
		return true
	return not _stack.is_empty() and _stack[_stack.size() - 1].row.mode_id == MODE_NOTICE \
			and is_same(_stack[_stack.size() - 1].owner, _own_asker)


# Rule 18: the run stops; a failure in `tasks` goes to Title with the message, or offers the
# failure notice; a failure in `leave_tasks` cannot be retried.
func _fail_run(key: StringName, in_leave: bool) -> void:
	if in_leave:
		_end_play(key)
		return
	_stop_run()
	if _rows.has(MODE_TITLE):
		_raise_title(key)
		return
	var choices: Array[StringName] = [CHOICE_TRY_AGAIN, CHOICE_QUIT]
	_raise_notice(NOTICE_FAILURE, choices, key)


# Rule 17: play is no longer sound; Title with the message, or a notice offering quit only.
func _end_play(key: StringName) -> void:
	_stop_run()
	if _rows.has(MODE_TITLE):
		_raise_title(key)
		return
	var choices: Array[StringName] = [CHOICE_QUIT]
	_raise_notice(NOTICE_QUIT_ONLY, choices, key)


# Lets go of the begun tasks if Loading is the base mode and runs no more slices.
func _stop_run() -> void:
	_retry = false
	_give_up = false
	_abandon_run()
	if not _stack.is_empty() and _stack[0].row.mode_id == &"loading":
		_run_asked = true


# "Try again": the same tasks from the first, never the leave tasks; abandons nothing more.
func _restart_run() -> void:
	_run_index = _run_tasks_start
	_run_begun = false
	_run_asked = false
	_run_abandoned = false
	_last_progress_time = _clocks.interface_time()


# Title replaces the base mode at once, whatever is on the stack (a base change discards the
# world), with the message on that change's `TopState`.
func _raise_title(key: StringName) -> void:
	_tell_forced_out()
	_accept(_rows[MODE_TITLE], _own_asker, REASON_ITSELF)
	_accepted.message_key = key


# Game flow's notice over the stack, in one change; it replaces a notice on top (a kit notice's
# asker is told `displaced`, Decision 9).
func _raise_notice(kind: StringName, choices: Array[StringName], key: StringName) -> void:
	if not _rows.has(MODE_NOTICE):
		_logger.fault(&"game_flow", "no notice row: cannot raise the %s notice" % kind)
		return
	if _stack.is_empty():
		return
	var row: ModeRow = _rows[MODE_NOTICE]
	_tell_forced_out()
	_accept(row, _own_asker, REASON_ITSELF)
	var top_entry: _Entry = _stack[_stack.size() - 1]
	if top_entry.row.mode_id == MODE_NOTICE:
		_accepted.replaces = true
		_accepted.left = top_entry.row
		if not is_same(top_entry.owner, _own_asker):
			asker_told.emit(top_entry.owner, MODE_NOTICE, EVENT_DISPLACED)
	_accepted.notice_kind = kind
	_accepted.notice_choices = choices
	_accepted.message_key = key


# Every task is done: asks for the mode Loading ends into, once.
func _end_run() -> void:
	_run_asked = true
	var answer: RequestAnswer = _request(_run_then_mode, _own_asker, REASON_ITSELF)
	if answer.answer != RequestAnswer.Answer.YES:
		_logger.fault(&"game_flow", "Loading could not end into '%s': %s" % [_run_then_mode, answer.why])


## Step of `f4_stage` (rule 11b, ADR-0004 Decision 9): the stand-in Defeat's Watching count, in
## stage clock, so a Stopped overlay above it (a stage step of 0) holds it. At `party_down_hold`
## Game flow, as Defeat's owner, asks for its next phase (Menu). Does nothing when the stack holds
## no Defeat of Game flow's in Watching; keeps one float and allocates nothing.
func count_stage(clocks_now: ClockView) -> void:
	var defeat: _Entry = _watching_defeat()
	if defeat == null:
		return
	_watch_count += clocks_now.stage_step()
	if _watch_count < _tuning.party_down_hold - TIME_EPSILON:
		return
	var answer: RequestAnswer = next_phase(MODE_DEFEAT, _own_asker)
	if answer.answer != RequestAnswer.Answer.YES:
		_logger.fault(&"game_flow", "Defeat's Watching hold ended but Menu was refused: %s" % answer.why)
		_watch_count = -INF


## Rule 11b: heard from `PartyStats.party_down` (wired in `Wiring`), emitted in `f5_end_frame`. Game
## flow is the owner of the stand-in Defeat; it asks in the answer's own drain, so Defeat is on top
## in the next frame. A handler never asks for a mode itself (ADR-0004 G8): this defers.
func _on_party_down() -> void:
	_deferrer.defer(_ask_defeat)


# The deferred answer of `party_down`: asks for Defeat with Game flow's own token. Refused when
# Defeat is already on the stack (a second `party_down` is no news) or not enterable from here.
func _ask_defeat() -> void:
	var answer: RequestAnswer = _request(MODE_DEFEAT, _own_asker, REASON_OWNER)
	if answer.answer != RequestAnswer.Answer.YES and answer.why != WHY_ON_STACK:
		_logger.fault(&"game_flow", "party_down: Defeat refused: %s" % answer.why)


# The Defeat on the stack that Game flow owns and that is in its first phase, or null.
func _watching_defeat() -> _Entry:
	for i: int in range(_stack.size() - 1, -1, -1):
		var entry: _Entry = _stack[i]
		if entry.row.mode_id == MODE_DEFEAT:
			if is_same(entry.owner, _own_asker) and not entry.row.phases.is_empty() \
					and entry.phase == entry.row.phases[0]:
				return entry
			return null
	return null


# Formulas 2 and 3 (ADR-0004 Decision 5, steps 1 to 6 and 8); emits and defers nothing. The
# resume delay (step 5) is story 018 and play time (step 7) story 019.
func _advance(frame_time: float) -> void:
	var ft: float = frame_time
	if is_nan(ft) or is_inf(ft) or ft < 0.0:
		_logger.fault(&"game_flow", "frame time %s read as 0" % ft)
		ft = 0.0
	ft = minf(ft, MAX_FRAME_TIME)
	_hold_level_for_empty_stack()
	var frame_start: float = _clocks.interface_time()
	var now: float = frame_start + ft
	var speed: float = _live_speed(now)
	if _level == ClockView.Level.RUNNING and _level_before_frame != ClockView.Level.RUNNING:
		_running_since = frame_start
	_level_before_frame = _level
	var running: bool = _level == ClockView.Level.RUNNING \
			and frame_start - _running_since >= _tuning.resume_delay - TIME_EPSILON
	var capped: float = minf(ft, _tuning.max_world_step)
	var world_step: float = capped * speed * (1.0 if running else 0.0)
	var stage_step: float = capped * (1.0 if _level <= ClockView.Level.STAGED else 0.0)
	if _level < ClockView.Level.STOPPED:
		_play_time += ft
	_writer.write(world_step, stage_step, ft, speed, _level, running)


# Formula 1: a stack that a fault emptied reads Stopped, the safe answer, and the fault is logged
# once. Before Boot is applied (start-up) the stack is empty on purpose and nothing is logged.
func _hold_level_for_empty_stack() -> void:
	if not _stack.is_empty():
		return
	_level = ClockView.Level.STOPPED
	if _start_done and _top.mode_id != &"" and not _empty_stack_logged:
		_empty_stack_logged = true
		_logger.fault(&"game_flow", "the mode stack is empty: level read as Stopped")


# The lowest speed of the slow requests still live at `now`, or 1; drops the dead ones by moving
# the live ones to the front, in place.
func _live_speed(now: float) -> float:
	var speed: float = 1.0
	var kept: int = 0
	for i: int in _slow_count:
		var slow_request: _Slow = _slows[i]
		if now - slow_request.made_at < slow_request.duration - TIME_EPSILON:
			_slows[i] = _slows[kept]
			_slows[kept] = slow_request
			kept += 1
			speed = minf(speed, slow_request.speed)
	_slow_count = kept
	return speed


# Decision 9: a change Game flow forces in (Title or its own notice) replaces an accepted change;
# that change's asker, if not Game flow, is told `displaced` once, never dropped silently.
func _tell_forced_out() -> void:
	if _accepted == null or is_same(_accepted.asker, _own_asker):
		return
	var dropped: _Change = _accepted
	_accepted = null
	asker_told.emit(dropped.asker, dropped.row.mode_id, EVENT_DISPLACED)


# Rule 9 for a change of `priority` asked now: null when it may go on (nothing pending, or it
# displaces the pending change, whose asker is told once), else the refusal. A displaced Defeat is
# held, not lost (rule 8a), and its asker is told `held`.
func _settle(priority: int) -> RequestAnswer:
	if _accepted == null:
		return null
	if priority <= _accepted.priority:
		return _no(WHY_LOWER if priority < _accepted.priority else WHY_SAME)
	var displaced: _Change = _accepted
	_accepted = null
	if displaced.row.mode_id == MODE_DEFEAT and not displaced.leaving:
		_held_defeat = displaced.asker
		asker_told.emit(displaced.asker, displaced.row.mode_id, EVENT_HELD)
	else:
		asker_told.emit(displaced.asker, displaced.row.mode_id, EVENT_DISPLACED)
	return null


# Rule 8a: Defeat, otherwise enterable, is held when a Notice is on top over a mode it may be entered
# from, or when a change of equal or higher priority is already accepted this frame.
func _defeat_is_held(row: ModeRow) -> bool:
	if _on_stack(row.mode_id):
		return false
	if _stack.size() >= 2 and _stack[_stack.size() - 1].row.mode_id == MODE_NOTICE \
			and _may_enter_over(row, _stack[_stack.size() - 2].row):
		return true
	return _accepted != null and _accepted.row.mode_id != row.mode_id \
			and _accepted.priority >= row.priority and _may_enter(row)


func _hold_defeat(row: ModeRow, asker: ModeAsker) -> RequestAnswer:
	var answer: RequestAnswer = RequestAnswer.new()
	answer.answer = RequestAnswer.Answer.HELD
	if _held_defeat == null:
		_held_defeat = asker
		asker_told.emit(asker, row.mode_id, EVENT_HELD)
	return answer


# Rule 8a: the row of the held Defeat that leaving `top_row` releases, or null.
func _released_defeat(top_row: ModeRow) -> ModeRow:
	if _held_defeat == null or top_row.mode_id != MODE_NOTICE or _stack.size() < 2 \
			or not _rows.has(MODE_DEFEAT):
		return null
	var defeat: ModeRow = _rows[MODE_DEFEAT]
	return defeat if _may_enter_over(defeat, _stack[_stack.size() - 2].row) else null


func _accept(row: ModeRow, asker: ModeAsker, reason: StringName) -> void:
	_accepted = _Change.new()
	_accepted.row = row
	_accepted.asker = asker
	_accepted.reason = reason
	_accepted.priority = row.priority


func _no(why: StringName) -> RequestAnswer:
	var answer: RequestAnswer = RequestAnswer.new()
	answer.answer = RequestAnswer.Answer.NO
	answer.why = why
	return answer


func _not_built(method: StringName) -> RequestAnswer:
	_logger.fault(&"game_flow", "%s is not built yet" % method)
	return _no(WHY_UNKNOWN)


func _on_stack(mode_id: StringName) -> bool:
	for entry: _Entry in _stack:
		if entry.row.mode_id == mode_id:
			return true
	return false


# Rule 8: the mode on top must be in the new mode's "may be entered from" list. `launch` is for
# `start` only, which skips this check.
func _may_enter(row: ModeRow) -> bool:
	if _stack.is_empty():
		return false
	return _may_enter_over(row, _stack[_stack.size() - 1].row)


# Rule 8's list for `row` entered over `under`.
func _may_enter_over(row: ModeRow, under: ModeRow) -> bool:
	for source: StringName in row.entered_from:
		match source:
			&"launch":
				continue
			&"any_with_pause_menu":
				if under.pause_menu:
					return true
			&"any_but_boot":
				if under.mode_id != &"boot":
					return true
			_:
				if source == under.mode_id:
					return true
	return false


# Formula 1: the highest level on the stack; an empty stack is Stopped.
func _level_of_stack() -> ClockView.Level:
	var level: ClockView.Level = ClockView.Level.RUNNING
	if _stack.is_empty():
		return ClockView.Level.STOPPED
	for entry: _Entry in _stack:
		if entry.row.level > level:
			level = entry.row.level
	return level


func _make_top() -> TopState:
	var top_now: TopState = TopState.new()
	var entry: _Entry = _stack[_stack.size() - 1]
	top_now.mode_id = entry.row.mode_id
	top_now.base_mode_id = _stack[0].row.mode_id
	top_now.phase = entry.phase
	top_now.notice_kind = entry.notice_kind
	top_now.choices = entry.notice_choices
	if entry.phase == &"":
		top_now.context = entry.row.context
	else:
		var index: int = entry.row.phases.find(entry.phase)
		top_now.context = entry.row.phase_contexts[index]
		top_now.plates_wanted = entry.row.phase_plates[index]
	return top_now


# Sets up Loading's run from the change that entered it: leave tasks, then tasks, as one list.
func _begin_run(change: _Change) -> void:
	_run.clear()
	_run.append_array(change.leave_tasks)
	_run_tasks_start = change.leave_tasks.size()
	_run.append_array(change.tasks)
	_run_then_mode = change.then_mode
	_run_index = 0
	_run_begun = false
	_run_asked = false
	_run_abandoned = false
	_last_progress_time = _clocks.interface_time()
