## Hits rule 2's receiver for heroes (ADR-0018 Decision 4 and Key Interfaces; heroes-and-party story
## 018): `HeroesAndParty.hero_receivers()` makes it once and App's `Receivers` router sends every
## hero call here. For a hero: side `party`; can be harmed while Standing (rule 9; a hero in No party
## or Building cannot); untouchable false (no designed rule marks a hero); immune to no kind of harm
## (Hits rule 2: "Heroes have none"); the Fortune edge is formula 2 on final Fortune (`edge_of`);
## `take_harm` is `change_health(slot, -amount, reason, out)`, and `HarmTaken.taken` is the health
## really taken (a positive number, as Hits reads it), `went_down` as the pool answer says.
## Design: design/gdd/heroes-and-party.md, rules 8 and 9; Interactions, row 9 (Hits).
##
## Every bearer goes through `PartyRules.hero_call_refusal` (story 015 ruling 2): a creature
## (`creature_bearer`), the party or null (`unknown_bearer`) is one fault and the neutral answer
## (`&""`, false, 0, nothing taken). A negative amount (which would heal) is one fault and nothing
## taken; an amount of 0 goes to `change_health`, which refuses it (`zero_amount`), nothing taken.
##
## It holds Callables to the module's commands and queries and the logger, never the module
## (ADR-0005 Decision 3; tests/README.md "Known leak traps"). Once the module is freed every call
## is one fault and the neutral answer.
##
## Example:
## [codeblock]
## var receivers: HarmReceivers = party.hero_receivers()
## var taken: HarmTaken = HarmTaken.new()
## receivers.take_harm(BearerId.hero(1), 14, &"blow", taken)   # taken.taken is 14
## [/codeblock]
class_name HeroReceiversAdapter
extends HarmReceivers

const _TAG: StringName = &"party"
# Hits rule 3's side of every hero.
const _SIDE: StringName = &"party"
# Hits formula 3 reads the edge of this attribute (H&P rule 4; formula 2).
const _FORTUNE: StringName = &"fortune"

var _change_health: Callable
var _harmable: Callable
var _edge_of: Callable
var _logger: Log


## The module's private `change_health(slot, amount, reason, out: PoolAnswer)`, its
## `harmable(slot) -> bool` (Live and Standing), its `edge_of(slot, attribute) -> int`, and the
## logger.
func _init(change_health_with: Callable, harmable_with: Callable, edge_of_with: Callable, logger: Log) -> void:
	_change_health = change_health_with
	_harmable = harmable_with
	_edge_of = edge_of_with
	_logger = logger


## `&"party"` for a hero; `&""` and one fault otherwise.
func side_of(bearer: BearerId) -> StringName:
	if not _is_hero(bearer, &"side_of"):
		return &""
	return _SIDE


## True while the hero is Standing in a Live party; false and one fault for any other bearer.
func can_be_harmed(bearer: BearerId) -> bool:
	if not _is_hero(bearer, &"can_be_harmed") or not _alive(_harmable, &"can_be_harmed"):
		return false
	return _harmable.call(bearer.slot)


## False: no designed rule marks a hero untouchable. One fault for any other bearer.
func is_untouchable(bearer: BearerId) -> bool:
	_is_hero(bearer, &"is_untouchable")
	return false


## False for every kind (Hits rule 2). One fault for any other bearer.
func is_immune_to_harm(bearer: BearerId, _kind_id: StringName) -> bool:
	_is_hero(bearer, &"is_immune_to_harm")
	return false


## Formula 2 on the hero's final Fortune; 0 and one fault for any other bearer.
func fortune_edge(bearer: BearerId) -> int:
	if not _is_hero(bearer, &"fortune_edge") or not _alive(_edge_of, &"fortune_edge"):
		return 0
	return _edge_of.call(bearer.slot, _FORTUNE)


## `change_health(slot, -amount, reason)`; `out` cleared, then the health really taken and whether
## the hero went Down. Any other bearer, or a negative amount: one fault, nothing taken.
func take_harm(bearer: BearerId, amount: int, reason: StringName, out: HarmTaken) -> void:
	out.clear()
	if not _is_hero(bearer, &"take_harm") or not _alive(_change_health, &"take_harm"):
		return
	if amount < 0:
		_logger.fault(_TAG, "hero_receivers.take_harm refused: the amount %d is below 0 (harm never heals)" % amount)
		return
	var answer: PoolAnswer = PoolAnswer.new()
	_change_health.call(bearer.slot, -amount, reason, answer)
	out.taken = -answer.applied
	out.went_down = answer.went_down


# True for a hero; else one fault naming the call, the bearer and `PartyRules.hero_call_refusal`'s
# word.
func _is_hero(bearer: BearerId, method: StringName) -> bool:
	var refusal: StringName = PartyRules.hero_call_refusal(bearer)
	if refusal == &"":
		return true
	_logger.fault(_TAG, "hero_receivers.%s refused: %s: %s"
			% [method, bearer.describe() if bearer != null else "null", refusal])
	return false


# True while the module behind `step` lives; else one fault.
func _alive(step: Callable, method: StringName) -> bool:
	if step.is_valid():
		return true
	_logger.fault(_TAG, "hero_receivers.%s refused: Heroes and party was freed" % method)
	return false
