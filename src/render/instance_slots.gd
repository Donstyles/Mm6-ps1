## Counts the instances carrying instance uniforms (ADR-0002 Decision 7, Key Interfaces and
## Guidelines, "Instance uniforms, the cap"; ADR-0013 Decision 5). Under Compatibility only so many
## instances in a scene hold their instance uniforms (255 measured on llvmpipe) and the rest draw
## the default with no word, so every taker asks here first: at most `instance_uniform_max` at
## once in all, and each taker at most its share (`instance_slot_shares`: figures 24, travelling
## parts 16, cards 96 to start). A taker refused a slot uses a duplicated material instead.
## Built by App at Boot stage 9 from the render knobs and handed to Figures, the parts' owner and
## Combat presentation (story 011). Not thread-safe: main thread only.
##
## Example:
## [codeblock]
## var slots: InstanceSlots = InstanceSlots.new(knobs.instance_uniform_max,
##         knobs.instance_slot_shares, logger)
## if slots.take(InstanceSlots.CARDS):
##     card.set_instance_shader_parameter(&"fade", 1.0)
## else:
##     card.material_override = shared_card_material.duplicate()
## # When the card is freed, and only if its take answered true:
## slots.give_back(InstanceSlots.CARDS)
## [/codeblock]
class_name InstanceSlots
extends RefCounted

## The creature figures' taker name (one slot a figure; ADR-0014 Decision 5).
const FIGURES: StringName = &"figures"
## The travelling parts' taker name.
const PARTS: StringName = &"parts"
## The fight cards' taker name (cards with a fade).
const CARDS: StringName = &"cards"

const _TAG: StringName = &"render"
const _NOT_A_TAKER: int = -1
const _FIGURES_AT: int = 0
const _PARTS_AT: int = 1
const _CARDS_AT: int = 2

var _total: int
## Each taker's share and count, indexed `_FIGURES_AT`, `_PARTS_AT`, `_CARDS_AT`.
var _shares: PackedInt32Array = PackedInt32Array([0, 0, 0])
var _held: PackedInt32Array = PackedInt32Array([0, 0, 0])
var _held_total: int = 0
var _logger: Log
var _warn_refusals: bool


## `total` is `RenderKnobs.instance_uniform_max`; `shares` its `instance_slot_shares`; `logger`
## takes the refusals and faults. Whether a refusal is a warning (a debug build) is read once here.
func _init(total: int, shares: InstanceSlotShares, logger: Log) -> void:
	_total = total
	_shares[_FIGURES_AT] = shares.figures
	_shares[_PARTS_AT] = shares.parts
	_shares[_CARDS_AT] = shares.cards
	_logger = logger
	_warn_refusals = OS.is_debug_build()


## Takes one slot for `taker` (`FIGURES`, `PARTS` or `CARDS`) and answers true, or answers false
## and writes one log line naming `taker` (a warning in a debug build, else a note) when `taker`
## already holds its share, when every slot of `instance_uniform_max` is held, or when `taker` has
## no share. Allocates nothing when it answers true.
##
## Example:
## [codeblock]
## var own_values: bool = slots.take(InstanceSlots.FIGURES)
## [/codeblock]
func take(taker: StringName) -> bool:
	var at: int = _index_of(taker)
	if at == _NOT_A_TAKER:
		_refuse(taker, "has no share")
		return false
	if _held[at] >= _shares[at]:
		_refuse(taker, "holds its whole share of %d" % _shares[at])
		return false
	if _held_total >= _total:
		_refuse(taker, "finds all %d slots held" % _total)
		return false
	_held[at] += 1
	_held_total += 1
	return true


## Gives back one slot `taker` took. A taker holding none (or with no share) is one fault, and
## no count changes. Allocates nothing on a good call.
##
## Example:
## [codeblock]
## slots.give_back(InstanceSlots.CARDS)
## [/codeblock]
func give_back(taker: StringName) -> void:
	var at: int = _index_of(taker)
	if at == _NOT_A_TAKER or _held[at] == 0:
		_logger.fault(_TAG, "InstanceSlots: %s gave back a slot it does not hold" % taker)
		return
	_held[at] -= 1
	_held_total -= 1


## The most slots held at once, all takers together (`RenderKnobs.instance_uniform_max`).
func total() -> int:
	return _total


## How many slots `taker` holds now; 0 for a name with no share.
func held(taker: StringName) -> int:
	var at: int = _index_of(taker)
	return 0 if at == _NOT_A_TAKER else _held[at]


## How many slots every taker together holds now, at most `instance_uniform_max`.
func held_total() -> int:
	return _held_total


func _index_of(taker: StringName) -> int:
	if taker == FIGURES:
		return _FIGURES_AT
	if taker == PARTS:
		return _PARTS_AT
	if taker == CARDS:
		return _CARDS_AT
	return _NOT_A_TAKER


func _refuse(taker: StringName, why: String) -> void:
	var text: String = "InstanceSlots: %s refused a slot: it %s; it uses a duplicated material" % [taker, why]
	if _warn_refusals:
		_logger.warn(_TAG, text)
	else:
		_logger.info(_TAG, text)
