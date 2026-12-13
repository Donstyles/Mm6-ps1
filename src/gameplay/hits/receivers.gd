## The receiver router (ADR-0018 Decision 4, Key Interfaces): App builds it at stage 9, directly
## after the roster and before Conditions and Hits, and hands it to both as `HarmReceivers`. Each
## call goes to the implementer of the bearer's kind: heroes to Heroes and party's adapter,
## creatures to the roster's. The party (`kind` PARTY) is never a receiver (Hits rule 4: rule 14
## picks heroes first), so a call naming it, or naming no bearer, is one fault and the neutral
## answer. Design: design/gdd/hits-damage-and-defence.md, rules 2 and 4.
class_name Receivers
extends HarmReceivers

## The log tag of the router's faults.
const LOG_TAG: StringName = &"hits"

var _heroes: HarmReceivers
var _creatures: HarmReceivers
var _logger: Log


## `heroes` answers for `kind` HERO, `creatures` for `kind` CREATURE.
func _init(heroes: HarmReceivers, creatures: HarmReceivers, logger: Log) -> void:
	_heroes = heroes
	_creatures = creatures
	_logger = logger


## The side of the bearer's own receiver; `&""` and one fault for the party.
func side_of(bearer: BearerId) -> StringName:
	var to: HarmReceivers = _route(bearer, &"side_of")
	return to.side_of(bearer) if to != null else &""


## Whether the bearer can be harmed now; false and one fault for the party.
func can_be_harmed(bearer: BearerId) -> bool:
	var to: HarmReceivers = _route(bearer, &"can_be_harmed")
	return to.can_be_harmed(bearer) if to != null else false


## Whether the bearer is untouchable; false and one fault for the party.
func is_untouchable(bearer: BearerId) -> bool:
	var to: HarmReceivers = _route(bearer, &"is_untouchable")
	return to.is_untouchable(bearer) if to != null else false


## Whether the bearer is immune to `kind_id`; false and one fault for the party.
func is_immune_to_harm(bearer: BearerId, kind_id: StringName) -> bool:
	var to: HarmReceivers = _route(bearer, &"is_immune_to_harm")
	return to.is_immune_to_harm(bearer, kind_id) if to != null else false


## The bearer's Fortune edge; 0 and one fault for the party.
func fortune_edge(bearer: BearerId) -> int:
	var to: HarmReceivers = _route(bearer, &"fortune_edge")
	return to.fortune_edge(bearer) if to != null else 0


## Sends the harm to the bearer's owner. For the party: one fault, `out` cleared, nothing taken.
func take_harm(bearer: BearerId, amount: int, reason: StringName, out: HarmTaken) -> void:
	var to: HarmReceivers = _route(bearer, &"take_harm")
	if to == null:
		out.clear()
		return
	to.take_harm(bearer, amount, reason, out)


# The receiver for the bearer's kind, or null with one fault for the party or no bearer.
func _route(bearer: BearerId, call_name: StringName) -> HarmReceivers:
	if bearer != null:
		match bearer.kind:
			BearerId.Kind.HERO:
				return _heroes
			BearerId.Kind.CREATURE:
				return _creatures
	_logger.fault(LOG_TAG, "receivers.%s refused: %s is never a receiver" % [call_name,
			bearer.describe() if bearer != null else "no bearer"])
	return null
