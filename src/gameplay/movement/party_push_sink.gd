## Movement's `PushSink` (ADR-0010 Decision 11; GDD rule 15), handed to `Hits.bind_actors` at stage
## 9: records the party's push into `PartyPush` for the next `w4_bodies` step and does nothing else
## (no query, no signal, no engine call; ADR-0006, a handler records). A push for another bearer,
## or with no flat direction, is ignored with one `warn`.
##
## Example:
## [codeblock]
## hits.bind_actors(..., PartyPushSink.new(push, knobs, logger), ...)
## [/codeblock]
class_name PartyPushSink
extends PushSink

const _TAG: StringName = &"movement"

var _push: PartyPush
var _speed_max: float
var _log: Log


## Records into `push`, holding each push to `knobs.push_speed_max`; warns through `logger`.
func _init(push: PartyPush, knobs: MovementKnobs, logger: Log) -> void:
	_push = push
	_speed_max = knobs.push_speed_max
	_log = logger


## Records the party's push for the next step; ignores, with one `warn`, any other bearer's.
func push(bearer: BearerId, direction: Vector3, speed: float) -> void:
	if bearer.kind != BearerId.Kind.PARTY:
		_log.warn(_TAG, "push for %s ignored: Movement moves only the party" % bearer.describe())
		return
	if not MovementFormulas.push_offer(_push, direction, speed, _speed_max):
		_log.warn(_TAG, "push ignored: no flat direction or no speed (%s, %s)" % [direction, speed])
	return
