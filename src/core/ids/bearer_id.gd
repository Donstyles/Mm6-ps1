## Who a stat, a condition or a blow belongs to: the party, one hero or one creature
## (architecture section 13.5, which owns it; ADR-0018 Decision 2 keeps it unchanged; ADR-0010's
## `MoverRegistry` names bodies by it).
##
## A value record of `kind`, `slot` and `creature`, sealed once made. Compare two with `equals()`,
## never with `==` (that compares instances). The owner of a bearer makes its id once and caches
## it: Heroes and party one per slot and one for the party, the roster one per creature.
##
## **Invariant** (ADR-0006 Decision 5, the bearer rule): a creature number is never given to a
## second creature within one place visit, creatures made in play included. The roster hands the
## numbers out, and its `roster_bearer_id_test.gd` pins this; this record only carries them.
class_name BearerId
extends RefCounted

## What kind of bearer this is. PARTY is the one body holding the four heroes (Hits rule 1).
enum Kind { PARTY = 0, HERO = 1, CREATURE = 2 }

## How many hero slots there are: a hero is its slot, 0 to 3 (ADR-0006, ADR-0018 Constraints).
const HERO_SLOTS: int = 4
## `slot` of a bearer that is not a hero.
const NO_SLOT: int = -1
## `creature` of a bearer that is not a creature.
const NO_CREATURE: int = -1

## The kind of bearer.
var kind: BearerId.Kind = BearerId.Kind.PARTY:
	set(value):
		if _write_ok(&"kind"):
			kind = value
## A hero's slot, 0 to 3; `NO_SLOT` otherwise.
var slot: int = NO_SLOT:
	set(value):
		if _write_ok(&"slot"):
			slot = value
## A creature's number, handed out by the roster; `NO_CREATURE` otherwise.
var creature: int = NO_CREATURE:
	set(value):
		if _write_ok(&"creature"):
			creature = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("BearerId: a sealed record cannot be reopened")
			return
		_sealed = value


## The party's id. Heroes and party makes it once and caches it.
static func party() -> BearerId:
	return _made(BearerId.Kind.PARTY, NO_SLOT, NO_CREATURE)


## The id of the hero in `slot`, 0 to `HERO_SLOTS` - 1. Heroes and party makes it once per slot.
static func hero(hero_slot: int) -> BearerId:
	return _made(BearerId.Kind.HERO, hero_slot, NO_CREATURE)


## The id of creature `number`. The roster makes it once per creature and never reuses the number
## within one place visit (the invariant above).
static func for_creature(number: int) -> BearerId:
	return _made(BearerId.Kind.CREATURE, NO_SLOT, number)


## True when `other` names the same bearer: same kind, slot and creature. False for null.
func equals(other: BearerId) -> bool:
	if other == null:
		return false
	return kind == other.kind and slot == other.slot and creature == other.creature


## Bearer order, the one tie-break every "ties by bearer order" rule uses (ADR-0010 Decisions 6
## and 8, ADR-0018 Decision 5): true when `a` comes before `b`. The party first, then heroes by
## slot, then creatures by number: `kind`, then `slot`, then `creature`, each smaller first.
## False for two ids that are `equals()`. Usable as an `Array.sort_custom` comparer.
static func before(a: BearerId, b: BearerId) -> bool:
	if a.kind != b.kind:
		return a.kind < b.kind
	if a.slot != b.slot:
		return a.slot < b.slot
	return a.creature < b.creature


## True once made by one of the static makers; its fields can no longer be written.
func is_sealed() -> bool:
	return _sealed


## A short text for log lines and test messages: `party`, `hero 2`, `creature 7`. Never shown
## to the player (words come from `Text`).
func describe() -> String:
	match kind:
		BearerId.Kind.HERO:
			return "hero %d" % slot
		BearerId.Kind.CREATURE:
			return "creature %d" % creature
	return "party"


static func _made(made_kind: BearerId.Kind, made_slot: int, made_creature: int) -> BearerId:
	var id: BearerId = BearerId.new()
	id.kind = made_kind
	id.slot = made_slot
	id.creature = made_creature
	id._sealed = true
	return id


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("BearerId is read-only: %s" % field)
	return not _sealed
