## The creatures' parts of a frame, in order (ADR-0010 Decision 13 and its sixth amendment; ADR-0020
## Decision 6; ADR-0004 Decision 2; GDD rule 3). In `w2_creatures`: the activity step first, then
## the path queue's serve, then every Active creature's time (timing before thinking), then the
## thinks the ring has due. In `w4_bodies`: every Active creature's move with its probes, then the
## piece index, so a creature that walked into a piece is listed there in that frame. Only ring
## members are given time, thinks and moves, so a Still or Dormant creature never counts time,
## thinks, moves, probes or asks for a path (ADR-0020 Decision 5). The glue until Creature
## behaviour's core stories write `step_creatures`, which takes this order over.
##
## Example (App, at Boot):
## [codeblock]
## var frame: CreatureFrame = CreatureFrame.new(activity, paths, work, think_interval)
## loop.add_step(&"w2_creatures", frame.step_w2)
## loop.add_step(&"w4_bodies", frame.step_w4)
## [/codeblock]
class_name CreatureFrame
extends RefCounted

var _activity: CreatureActivity
var _paths: ActivityPaths
var _work: CreatureWork
var _think_interval: float
var _due: PackedInt32Array = PackedInt32Array()


## `think_interval` is GDD rule 3's knob (0.2 s), read from data by the caller and held at or
## over Game flow's `max_world_step`.
func _init(activity: CreatureActivity, paths: ActivityPaths, work: CreatureWork,
		think_interval: float) -> void:
	_activity = activity
	_paths = paths
	_work = work
	_think_interval = think_interval


## `w2_creatures`: the activity step, the serve, the Active creatures' time, then their thinks.
func step_w2(clocks: ClockView) -> void:
	_activity.step_activity(clocks)
	_paths.serve()
	var world_step: float = clocks.world_step()
	if world_step <= 0.0:
		return
	var ring: ThinkRing = _activity.ring()
	for position: int in ring.size():
		_work.count_time(_activity.id_at(ring.entry_at(position)), world_step)
	var count: int = ring.take_due(world_step, _think_interval, _due)
	for index: int in count:
		_work.think(_activity.id_at(_due[index]))


## `w4_bodies`: the Active creatures' moves, then the piece index.
func step_w4(clocks: ClockView) -> void:
	var world_step: float = clocks.world_step()
	if world_step > 0.0:
		var ring: ThinkRing = _activity.ring()
		for position: int in ring.size():
			_work.move(_activity.id_at(ring.entry_at(position)), world_step)
	_activity.track_pieces()
