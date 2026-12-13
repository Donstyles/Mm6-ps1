## What other modules hold of Game flow: the signals that announce changes (rule 20) and the
## requests (rules 7 to 10, 18). A narrow base: no state, no `_init` parameters; the signals
## live here so a listener holding this base hears them (ADR-0006).
@abstract
class_name ModeRequests
extends RefCounted

## Rule 20, first: the stack or a phase changed.
signal mode_changed(change: ModeChange)
## Rule 20, second: the level in force changed.
signal level_changed(level: ClockView.Level)
## Rule 20, third: some field of the top changed.
signal top_changed(top: TopState)
## An asker is told `&"displaced"`, `&"held"` or `&"closed_from_outside"`.
signal asker_told(asker: ModeAsker, mode_id: StringName, event: StringName)
## Rule 19: the game is closing.
signal closing_began()


## True while Game flow is announcing; for tests and debug asserts only.
@abstract func is_announcing() -> bool


## Asks to enter `mode_id`; answered at once, applied at the next F0.
@abstract func request(mode_id: StringName, asker: ModeAsker) -> RequestAnswer


## Asks for Loading. `leave_tasks` run once and are never retried; `tasks` are what "try again"
## re-runs; Loading ends into `then_mode`.
@abstract func request_loading(leave_tasks: Array[LoadingTask], tasks: Array[LoadingTask],
		then_mode: StringName, asker: ModeAsker) -> RequestAnswer


## Asks to leave `mode_id`, which only its owner may do.
@abstract func leave(mode_id: StringName, asker: ModeAsker) -> RequestAnswer


## Asks to replace `mode_left` on top by `mode_entered` in one change.
@abstract func swap(mode_left: StringName, mode_entered: StringName, asker: ModeAsker) -> RequestAnswer


## Asks to move `mode_id` to its next phase (rule 2a).
@abstract func next_phase(mode_id: StringName, asker: ModeAsker) -> RequestAnswer


## Rule 7: asks the world to run at `speed`, held to 0 to 1, for `duration` seconds, cut to
## `slow_max_duration`; counted on the interface clock.
@abstract func slow(speed: float, duration: float) -> void


## What is on top now. `notice_kind` and `choices` are set only when Game flow owns the Notice.
@abstract func top() -> TopState
