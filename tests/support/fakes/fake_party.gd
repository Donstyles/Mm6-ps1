## Test double for `PartyStats` and `PartyPools` (ADR-0018 Guideline 11; ADR-0005 fakes table):
## each query answers what the test set (neutral values when nothing was set), and each command is
## recorded in `calls`, in order, with its arguments, and answered as the test set. `pools()` hands
## a `PartyPools` whose calls land in the same record. The signals are the base's; a test emits them
## on the fake directly. Heroes-and-party story 003.
##
## Usage:
## [codeblock]
## var party: FakeParty = FakeParty.new()
## party.set_stat(BearerId.hero(2), &"might", 14.0)
## party.set_pool_answer(-5, true, &"")
## party.pools().change_health(2, -9, &"blow", answer)   # answer.applied is -5
## assert_eq(party.call_names(), [&"change_health"] as Array[StringName])
## [/codeblock]
class_name FakeParty
extends PartyStats

## Every command called, in order: `[name, argument, ...]` without the `out` record. `apply`'s
## list and `add_creature_bearer`'s bases are kept as copies of the typed arguments handed in.
var calls: Array[Array] = []
## What `is_announcing` answers.
var announcing: bool = false
## What `spend_mana` answers.
var spend_mana_answer: bool = true
## What `add_creature_bearer` answers.
var add_bearer_answer: bool = true
## What `remove_creature_bearer` answers.
var remove_bearer_answer: bool = true

var _finals: Dictionary[String, float] = {}
var _listings: Dictionary[String, StatListing] = {}
var _edges: Dictionary[String, int] = {}
var _naturals: Dictionary[String, int] = {}
var _health: Dictionary[int, int] = {}
var _mana: Dictionary[int, int] = {}
var _bands: Dictionary[int, PartyStats.Band] = {}
var _down: Dictionary[int, bool] = {}
var _heroes: Dictionary[int, HeroRecord] = {}
var _state: PartyStats.PartyState = PartyStats.PartyState.NO_PARTY
var _apply_answer: ChangeAnswer = null
var _pool_answer: PoolAnswer = null


# ---------- set by the test ----------

## Sets the final value `stat_value` answers for `stat_name` on `bearer`.
func set_stat(bearer: BearerId, stat_name: StringName, value: float) -> void:
	_finals[_key(bearer, stat_name)] = value


## Sets the listing `list_stat` copies into its `out` for `stat_name` on `bearer`.
func set_listing(bearer: BearerId, stat_name: StringName, listing: StatListing) -> void:
	_listings[_key(bearer, stat_name)] = listing


## Sets what `edge_of(slot, attribute)` answers.
func set_edge(slot: int, attribute: StringName, edge: int) -> void:
	_edges["%d/%s" % [slot, attribute]] = edge


## Sets what `natural_of(slot, attribute)` answers.
func set_natural(slot: int, attribute: StringName, natural: int) -> void:
	_naturals["%d/%s" % [slot, attribute]] = natural


## Sets what `health_of(slot)` answers.
func set_health(slot: int, health: int) -> void:
	_health[slot] = health


## Sets what `mana_of(slot)` answers.
func set_mana(slot: int, mana: int) -> void:
	_mana[slot] = mana


## Sets what `band_of(slot)` answers.
func set_band(slot: int, band: PartyStats.Band) -> void:
	_bands[slot] = band


## Sets what `is_down(slot)` answers.
func set_down(slot: int, down: bool) -> void:
	_down[slot] = down


## Sets what `party_state()` answers.
func set_party_state(state: PartyStats.PartyState) -> void:
	_state = state


## Sets the record `hero_of(record.slot, out)` copies into its `out`.
func set_hero(record: HeroRecord) -> void:
	_heroes[record.slot] = record


## Sets what `apply` writes into its `out` and returns; unset, every list is accepted.
func set_apply_answer(accepted: bool, failed_index: int, reason: StringName) -> void:
	_apply_answer = ChangeAnswer.new()
	_apply_answer.accepted = accepted
	_apply_answer.failed_index = failed_index
	_apply_answer.reason = reason


## Sets what `change_health` and `change_mana` write into their `out`; unset, the amount asked is
## applied, nobody goes down and nothing is refused.
func set_pool_answer(applied: int, went_down: bool, refused: StringName) -> void:
	_pool_answer = PoolAnswer.new()
	_pool_answer.applied = applied
	_pool_answer.went_down = went_down
	_pool_answer.refused = refused


## The names of the recorded commands, in order.
func call_names() -> Array[StringName]:
	var names: Array[StringName] = []
	for entry: Array in calls:
		names.append(entry[0])
	return names


## A `PartyPools` whose calls are this fake's `change_health`, `change_mana` and `spend_mana`. A new
## adapter each call; the fake does not keep it, so the two never hold each other.
func pools() -> PartyPools:
	return Pools.new(self)


# ---------- PartyStats ----------

## What the test set in `announcing`.
func is_announcing() -> bool:
	return announcing


## The final value set; 0.0 when none was set (the real base also logs a fault; this fake does not).
func stat_value(bearer: BearerId, stat_name: StringName) -> float:
	return _finals.get(_key(bearer, stat_name), 0.0)


## Clears `out` and copies the listing set into it; false when none was set.
func list_stat(bearer: BearerId, stat_name: StringName, out: StatListing) -> bool:
	out.clear()
	var listing: StatListing = _listings.get(_key(bearer, stat_name), null)
	if listing == null:
		return false
	out.bearer = listing.bearer
	out.stat_name = listing.stat_name
	out.base = listing.base
	out.stat_min = listing.stat_min
	out.stat_max = listing.stat_max
	out.step = listing.step
	out.final_value = listing.final_value
	out.entries.append_array(listing.entries)
	return true


## The edge set; 0 when none.
func edge_of(slot: int, attribute: StringName) -> int:
	return _edges.get("%d/%s" % [slot, attribute], 0)


## The natural value set; 0 when none.
func natural_of(slot: int, attribute: StringName) -> int:
	return _naturals.get("%d/%s" % [slot, attribute], 0)


## The health set; 0 when none.
func health_of(slot: int) -> int:
	return _health.get(slot, 0)


## The mana set; 0 when none.
func mana_of(slot: int) -> int:
	return _mana.get(slot, 0)


## The band set; `WHOLE` when none.
func band_of(slot: int) -> PartyStats.Band:
	return _bands.get(slot, PartyStats.Band.WHOLE)


## What `set_down` set; false when nothing was.
func is_down(slot: int) -> bool:
	return _down.get(slot, false)


## The state set; `NO_PARTY` until one is.
func party_state() -> PartyStats.PartyState:
	return _state


## Clears `out` and copies the record set for `slot` into it; false when none was set.
func hero_of(slot: int, out: HeroRecord) -> bool:
	out.clear()
	var record: HeroRecord = _heroes.get(slot, null)
	if record == null:
		return false
	out.slot = record.slot
	out.name_text = record.name_text
	out.calling = record.calling
	out.portrait_set = record.portrait_set
	out.voice_set = record.voice_set
	return true


## Records `[&"apply", copy of changes]`, clears and fills `out` with the answer set, returns it.
func apply(changes: Array[ModifierChange], out: ChangeAnswer) -> bool:
	calls.append([&"apply", changes.duplicate()])
	out.clear()
	if _apply_answer == null:
		out.accepted = true
		return true
	out.accepted = _apply_answer.accepted
	out.failed_index = _apply_answer.failed_index
	out.reason = _apply_answer.reason
	return out.accepted


## Records `[&"add_creature_bearer", id, copy of bases]`; answers `add_bearer_answer`.
func add_creature_bearer(id: BearerId, bases: Dictionary[StringName, float]) -> bool:
	calls.append([&"add_creature_bearer", id, bases.duplicate()])
	return add_bearer_answer


## Records `[&"remove_creature_bearer", id]`; answers `remove_bearer_answer`.
func remove_creature_bearer(id: BearerId) -> bool:
	calls.append([&"remove_creature_bearer", id])
	return remove_bearer_answer


# ---------- PartyPools, through pools() or called directly ----------

## Records `[&"change_health", slot, amount, reason]`; clears and fills `out` (`set_pool_answer`).
func change_health(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void:
	calls.append([&"change_health", slot, amount, reason])
	_answer_pool(amount, out)
	return


## Records `[&"change_mana", slot, amount, reason]`; clears and fills `out` (`set_pool_answer`).
func change_mana(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void:
	calls.append([&"change_mana", slot, amount, reason])
	_answer_pool(amount, out)
	return


## Records `[&"spend_mana", slot, amount, reason]`; answers `spend_mana_answer`.
func spend_mana(slot: int, amount: int, reason: StringName) -> bool:
	calls.append([&"spend_mana", slot, amount, reason])
	return spend_mana_answer


func _answer_pool(amount: int, out: PoolAnswer) -> void:
	out.clear()
	if _pool_answer == null:
		out.applied = amount
		return
	out.applied = _pool_answer.applied
	out.went_down = _pool_answer.went_down
	out.refused = _pool_answer.refused


static func _key(bearer: BearerId, stat_name: StringName) -> String:
	return "%s/%s" % [bearer.describe(), stat_name]


## The `PartyPools` that `pools()` hands: each call goes to the fake's own `change_health`,
## `change_mana` or `spend_mana`, so it lands in the fake's `calls`. A test double, not a record
## that crosses an edge, so an inner class.
class Pools extends PartyPools:
	var _party: FakeParty


	func _init(party: FakeParty) -> void:
		_party = party


	func change_health(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void:
		_party.change_health(slot, amount, reason, out)
		return


	func change_mana(slot: int, amount: int, reason: StringName, out: PoolAnswer) -> void:
		_party.change_mana(slot, amount, reason, out)
		return


	func spend_mana(slot: int, amount: int, reason: StringName) -> bool:
		return _party.spend_mana(slot, amount, reason)
