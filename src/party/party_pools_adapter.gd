## The `PartyPools` adapter (ADR-0018 Decision 3 and Key Interfaces; ADR-0005 Decision 3): each of
## its three calls goes to Heroes and party's own private pool command through a Callable.
## `HeroesAndParty.party_pools()` makes it once and hands the same one to every caller (Hits' hero
## receiver, Hero actions; story 018 hands it out). It holds Callables only, never the module: a
## Callable to a method does not keep its object alive, and no script here names the module's
## class, so module and adapter make no script cycle (tests/README.md "Known leak traps").
## Design: design/gdd/heroes-and-party.md, rules 7 and 8, formula 6.
##
## Once the module is freed every call is one fault and its neutral answer: `out` cleared with
## `refused` `&"no_party"`, or false.
##
## Example:
## [codeblock]
## var pools: PartyPools = party.party_pools()
## var answer: PoolAnswer = PoolAnswer.new()
## pools.change_health(1, -14, &"blow", answer)   # answer.applied is -14
## pools.spend_mana(3, 5, &"spell")               # true when Tobin stands and has 5
## [/codeblock]
class_name PartyPoolsAdapter
extends PartyPools

const _TAG: StringName = &"party"
# The neutral refusal once the module is gone: there is no party.
const _NO_PARTY: StringName = &"no_party"

var _change_health: Callable
var _change_mana: Callable
var _spend_mana: Callable
var _logger: Log


## The module's three pool commands, in `PartyPools`' order, and the logger for the fault when the
## module is gone.
func _init(change_health_with: Callable, change_mana_with: Callable, spend_mana_with: Callable,
		logger: Log) -> void:
	_change_health = change_health_with
	_change_mana = change_mana_with
	_spend_mana = spend_mana_with
	_logger = logger


## As `HeroesAndParty`'s change health (rule 8, formula 6).
func change_health(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void:
	if not _change_health.is_valid():
		_gone(&"change_health", out)
		return
	_change_health.call(slot, amount, reason, out)


## As `HeroesAndParty`'s change mana (rule 8, formula 6).
func change_mana(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void:
	if not _change_mana.is_valid():
		_gone(&"change_mana", out)
		return
	_change_mana.call(slot, amount, reason, out)


## As `HeroesAndParty`'s spend mana (rule 8): true and taken, or false and nothing taken.
func spend_mana(slot: int, amount: int, reason: StringName) -> bool:
	if not _spend_mana.is_valid():
		_gone(&"spend_mana", null)
		return false
	return _spend_mana.call(slot, amount, reason)


func _gone(method: StringName, out: PoolAnswer) -> void:
	if out != null:
		out.clear()
		out.refused = _NO_PARTY
	if _logger != null:
		_logger.fault(_TAG, "%s refused: Heroes and party was freed" % method)
