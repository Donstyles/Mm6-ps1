## Test double for `ActivityPaths` (creature behaviour story 106): a path queue that serves. A
## request asked with `ask` waits in order; `serve` answers up to `per_frame` from the head (ADR-0010's
## `paths_per_frame_max`), and an answer is read at once, so the creature is no longer waiting;
## `forget` drops a creature's request. Lists the creatures asked for and served since the last
## `clear_frame`, so a test can read each one's tier in the frame it asked or was served. With a
## `timer`, `serve` first marks `SERVE_MARK` on it: `CreatureFrame` serves right after the activity
## step, so a mark made before `step_w2` and this one bound the activity step alone.
##
## Example:
## [codeblock]
## var paths: ServingActivityPaths = ServingActivityPaths.new(1)
## paths.ask(BearerId.for_creature(3))
## paths.serve()  # creature 3 answered, no longer waiting
## [/codeblock]
class_name ServingActivityPaths
extends ActivityPaths

## The mark `serve` makes on `timer`.
const SERVE_MARK: StringName = &"serve_began"

## Creatures whose request was asked since the last `clear_frame`, in order.
var asked_now: Array[BearerId] = []
## Creatures served since the last `clear_frame`, in order.
var served_now: Array[BearerId] = []
## When set, `serve` marks `SERVE_MARK` on it before anything else.
var timer: FrameTimer = null
## Requests asked, served and creatures forgotten since this queue was made.
var asks: int = 0
var serves: int = 0
var forgets: int = 0

var _per_frame: int = 0
var _queue: Array[BearerId] = []
var _waiting: Dictionary[int, bool] = {}


## `per_frame`: the most requests one `serve` answers.
func _init(per_frame: int) -> void:
	_per_frame = per_frame


## Queues a request for creature `id`, as its think asking for a path.
func ask(id: BearerId) -> void:
	asks += 1
	asked_now.append(id)
	_waiting[id.creature] = true
	_queue.append(id)


## Empties `asked_now` and `served_now`.
func clear_frame() -> void:
	asked_now.clear()
	served_now.clear()


## Requests waiting in the queue.
func queued() -> int:
	return _queue.size()


func is_waiting(id: BearerId) -> bool:
	return _waiting.has(id.creature)


func forget(id: BearerId) -> void:
	forgets += 1
	_waiting.erase(id.creature)
	var at: int = _queue.size() - 1
	while at >= 0:
		if _queue[at].creature == id.creature:
			_queue.remove_at(at)
		at -= 1


func serve() -> void:
	if timer != null:
		timer.mark(SERVE_MARK)
	var count: int = mini(_per_frame, _queue.size())
	for index: int in count:
		var id: BearerId = _queue.pop_front()
		serves += 1
		served_now.append(id)
		_waiting.erase(id.creature)
