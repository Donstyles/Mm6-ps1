## Heroes and party's one state store (ADR-0018 Guideline 2): which bearers exist, and each one's
## stat bases that are not in the catalogue (a hero's natural values, a creature's bases), in
## steps, and the heroes' records and pools (`heroes()`, story 005). Only `HeroesAndParty` writes
## it; rules read it (`PartyRules`). Modifiers come with story 006. A bearer is found by its kind,
## slot and creature number, never by instance.
##
## Example:
## [codeblock]
## var book: ModifierBook = ModifierBook.new()
## book.add_bearer(BearerId.party())
## book.has_bearer(BearerId.party())   # true, whichever instance asks
## [/codeblock]
class_name ModifierBook
extends RefCounted

var _bearers: Dictionary[String, BearerId] = {}
var _bases: Dictionary[String, Dictionary] = {}
var _heroes: HeroesTable = HeroesTable.new()


## The key a bearer is kept under: its kind, slot and creature number.
static func key_of(id: BearerId) -> String:
	return "%d:%d:%d" % [id.kind, id.slot, id.creature]


## The heroes' records and pools (rule 2), held here so the module keeps one store.
func heroes() -> HeroesTable:
	return _heroes


## Adds `id` with no bases. False, and nothing changed, when it is there already.
func add_bearer(id: BearerId) -> bool:
	var key: String = key_of(id)
	if _bearers.has(key):
		return false
	_bearers[key] = id
	_bases[key] = {}
	return true


## Drops `id` and its bases. False when it is not there.
func remove_bearer(id: BearerId) -> bool:
	var key: String = key_of(id)
	if not _bearers.has(key):
		return false
	_bearers.erase(key)
	_bases.erase(key)
	return true


## True when `id` is a bearer now.
func has_bearer(id: BearerId) -> bool:
	return _bearers.has(key_of(id))


## How many bearers there are.
func bearer_count() -> int:
	return _bearers.size()


## Sets the base of `stat_name` on `id`, in steps. False when `id` is not a bearer.
func set_base(id: BearerId, stat_name: StringName, steps: int) -> bool:
	var key: String = key_of(id)
	if not _bases.has(key):
		return false
	_bases[key][stat_name] = steps
	return true


## True when `id` holds a base for `stat_name`.
func has_base(id: BearerId, stat_name: StringName) -> bool:
	var key: String = key_of(id)
	return _bases.has(key) and (_bases[key] as Dictionary).has(stat_name)


## The base of `stat_name` on `id` in steps; 0 when there is none (ask `has_base` first).
func base_of(id: BearerId, stat_name: StringName) -> int:
	var key: String = key_of(id)
	if not _bases.has(key):
		return 0
	return int((_bases[key] as Dictionary).get(stat_name, 0))
