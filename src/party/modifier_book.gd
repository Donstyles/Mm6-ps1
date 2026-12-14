## Heroes and party's one state store (ADR-0018 Guideline 2): which bearers exist, and each one's
## stat bases that are not in the catalogue (a hero's natural values, a creature's bases), in
## steps, and the heroes' records and pools (`heroes()`, story 005). Only `HeroesAndParty` writes
## it; rules read it (`PartyRules`). A bearer is found by its kind, slot and creature number, never
## by instance.
##
## Story 006: each bearer's modifiers, `Array[ModifierEntry]` in the order added (rule 17 lists them
## so; rule 15's tie goes to the first added), with an index from (stat, kind, source system,
## source item) to the entry, for replace and remove (rule 13: one source holds one modifier of
## each kind on each stat of each bearer). Dropping a bearer drops its modifiers.
##
## Story 023: each bearer's final values as last worked out (`BearerFinals`, made with the bearer,
## dropped with it), and the count of final values worked out (`recompute_count`, a test seam as
## `CreatureActivity.recompute_count` is; GDD AC-27).
##
## Example:
## [codeblock]
## var book: ModifierBook = ModifierBook.new()
## book.add_bearer(BearerId.party())
## book.has_bearer(BearerId.party())   # true, whichever instance asks
## [/codeblock]
class_name ModifierBook
extends RefCounted

## Story 024: `key_of`'s spread between two numbers, above every `BearerId.Kind` value.
const KEY_KINDS: int = 4

var _bearers: Dictionary[int, BearerId] = {}
var _bases: Dictionary[int, Dictionary] = {}
var _heroes: HeroesTable = HeroesTable.new()
# Per bearer key: Array[ModifierEntry], in the order added.
var _entries: Dictionary[int, Array] = {}
# Per bearer key: Dictionary[String, ModifierEntry] by `entry_key`. A bearer whose list was swapped
# since its index was last made has none here; `_index_at` makes it when it is next asked for.
var _index: Dictionary[int, Dictionary] = {}
# Per bearer key: its finals as last worked out (story 023).
var _finals: Dictionary[int, BearerFinals] = {}
var _recomputes: int = 0


## The key a bearer is kept under (story 024: an integer, not a format string): its number times
## `KEY_KINDS`, plus its kind. The number is a hero's slot, a creature's number, or the party's
## `NO_SLOT`; a bearer made by `BearerId`'s makers has only the one its kind uses, so two bearers
## share a key only when they are `equals()`. Example: `hero(1)` is 5, `for_creature(1)` is 6, the
## party is -4.
static func key_of(id: BearerId) -> int:
	var number: int = id.creature if id.kind == BearerId.Kind.CREATURE else id.slot
	return number * KEY_KINDS + id.kind


## The key one modifier is known by on its bearer (rule 13): stat, kind, source system and item.
static func entry_key(stat_name: StringName, kind: ModifierChange.Kind, source_system: StringName,
		source_item: StringName) -> String:
	return "%s|%d|%s|%s" % [stat_name, kind, source_system, source_item]


## The heroes' records and pools (rule 2), held here so the module keeps one store.
func heroes() -> HeroesTable:
	return _heroes


## Adds `id` with no bases. False, and nothing changed, when it is there already.
func add_bearer(id: BearerId) -> bool:
	var key: int = key_of(id)
	if _bearers.has(key):
		return false
	_bearers[key] = id
	_bases[key] = {}
	var none: Array[ModifierEntry] = []
	_entries[key] = none
	_index[key] = {}
	_finals[key] = BearerFinals.new()
	return true


## Drops `id` and its bases. False when it is not there.
func remove_bearer(id: BearerId) -> bool:
	var key: int = key_of(id)
	if not _bearers.has(key):
		return false
	_bearers.erase(key)
	_bases.erase(key)
	_entries.erase(key)
	_index.erase(key)
	_finals.erase(key)
	return true


## True when `id` is a bearer now.
func has_bearer(id: BearerId) -> bool:
	return _bearers.has(key_of(id))


## True when a bearer is kept under `key` (`key_of`) now. For a caller that has the key already.
func has_key(key: int) -> bool:
	return _bearers.has(key)


## How many bearers there are.
func bearer_count() -> int:
	return _bearers.size()


## Sets the base of `stat_name` on `id`, in steps. False when `id` is not a bearer.
func set_base(id: BearerId, stat_name: StringName, steps: int) -> bool:
	var key: int = key_of(id)
	if not _bases.has(key):
		return false
	_bases[key][stat_name] = steps
	return true


## True when `id` holds a base for `stat_name`.
func has_base(id: BearerId, stat_name: StringName) -> bool:
	var key: int = key_of(id)
	return _bases.has(key) and (_bases[key] as Dictionary).has(stat_name)


## The base of `stat_name` on `id` in steps; 0 when there is none (ask `has_base` first).
func base_of(id: BearerId, stat_name: StringName) -> int:
	var key: int = key_of(id)
	if not _bases.has(key):
		return 0
	return int((_bases[key] as Dictionary).get(stat_name, 0))


## `id`'s modifiers in the order added: the book's own list, for the owner and the rules to read
## (only the owner writes it, through the calls below). Empty, and not the book's, when `id` is not
## a bearer.
func entries_of(id: BearerId) -> Array[ModifierEntry]:
	var key: int = key_of(id)
	return entries_at(key)


## `entries_of` for the bearer kept under `key` (`key_of`), for a caller that has the key already.
func entries_at(key: int) -> Array[ModifierEntry]:
	if not _entries.has(key):
		var none: Array[ModifierEntry] = []
		return none
	return _entries[key]


## How many modifiers `id` holds; 0 when it is not a bearer.
func entry_count(id: BearerId) -> int:
	var key: int = key_of(id)
	return (_entries[key] as Array).size() if _entries.has(key) else 0


## The modifier `id` holds on `stat_name` of `kind` from that source, or null.
func find_entry(id: BearerId, stat_name: StringName, kind: ModifierChange.Kind, source_system: StringName,
		source_item: StringName) -> ModifierEntry:
	var key: int = key_of(id)
	if not _entries.has(key):
		return null
	return _index_at(key).get(entry_key(stat_name, kind, source_system, source_item), null)


## Adds `entry` last on `id`. False, nothing changed, when `id` is not a bearer or already holds a
## modifier with the same stat, kind and source (replace that one instead).
func add_entry(id: BearerId, entry: ModifierEntry) -> bool:
	var key: int = key_of(id)
	if not _entries.has(key):
		return false
	var at: String = entry_key(entry.stat_name, entry.kind, entry.source_system, entry.source_item)
	var index: Dictionary = _index_at(key)
	if index.has(at):
		return false
	index[at] = entry
	(_entries[key] as Array).append(entry)
	return true


## Takes `entry` off `id`, the rest keeping their order. False when `id` does not hold it.
func remove_entry(id: BearerId, entry: ModifierEntry) -> bool:
	var key: int = key_of(id)
	if not _entries.has(key):
		return false
	var list: Array = _entries[key]
	var at: int = list.find(entry)
	if at < 0:
		return false
	list.remove_at(at)
	_index_at(key).erase(entry_key(entry.stat_name, entry.kind, entry.source_system, entry.source_item))
	return true


## Takes every modifier of the source (system and item) off `id`; how many were taken.
func remove_source(id: BearerId, source_system: StringName, source_item: StringName) -> int:
	var key: int = key_of(id)
	if not _entries.has(key):
		return 0
	var list: Array = _entries[key]
	var index: Dictionary = _index_at(key)
	var taken: int = 0
	for at: int in range(list.size() - 1, -1, -1):
		var entry: ModifierEntry = list[at]
		if entry.source_system == source_system and entry.source_item == source_item:
			list.remove_at(at)
			index.erase(entry_key(entry.stat_name, entry.kind, entry.source_system, entry.source_item))
			taken += 1
	return taken


## Story 008: puts `entries` (a list's scratch, `PartyRules.check_list`) in place of `id`'s
## modifiers, in their order. The caller hands over the array and keeps no hold on it. False,
## nothing changed, when `id` is not a bearer.
##
## Story 023 (performance pass): the index is not touched here. It is dropped and made again from
## the list when a call that reads it (`find_entry`, `add_entry`, `remove_entry`, `remove_source`)
## next asks for it, so a swap makes no key string; Heroes and party's own frame never reads it.
func replace_entries(id: BearerId, entries: Array[ModifierEntry]) -> bool:
	return replace_at(key_of(id), entries)


## `replace_entries` for the bearer kept under `key` (`key_of`), for a caller that has the key
## already.
func replace_at(key: int, entries: Array[ModifierEntry]) -> bool:
	if not _entries.has(key):
		return false
	_entries[key] = entries
	_index.erase(key)
	return true


# The index of the bearer kept under `key` (a bearer now), made from its list when it was dropped
# by a swap: one key per entry, a later entry with the same key in its place.
func _index_at(key: int) -> Dictionary:
	if _index.has(key):
		return _index[key]
	var index: Dictionary[String, ModifierEntry] = {}
	for entry: ModifierEntry in _entries[key]:
		index[_key_of_entry(entry)] = entry
	_index[key] = index
	return index


# `entry_key` of `entry`.
static func _key_of_entry(entry: ModifierEntry) -> String:
	return entry_key(entry.stat_name, entry.kind, entry.source_system, entry.source_item)


## Takes every modifier off `id`, which stays a bearer.
func clear_entries(id: BearerId) -> void:
	var key: int = key_of(id)
	if not _entries.has(key):
		return
	(_entries[key] as Array).clear()
	_index[key] = {}


## Story 023: `id`'s finals as last worked out, the book's own, for the owner to read and mark;
## null when `id` is not a bearer.
func finals_of(id: BearerId) -> BearerFinals:
	return _finals.get(key_of(id), null)


## `finals_of` for the bearer kept under `key` (`key_of`), for a caller that has the key already.
func finals_at(key: int) -> BearerFinals:
	return _finals.get(key, null)


## Marks every final of every bearer stale (the catalogue grew, story 023).
func stale_all() -> void:
	for finals: BearerFinals in _finals.values():
		finals.stale_all()


## Counts one final value worked out (formula 1 run once for one stat of one bearer).
func count_recompute() -> void:
	_recomputes += 1


## Test seam (story 023; GDD AC-27): how many final values were worked out since the book was
## made. A reader takes the difference across the calls it watches.
func recompute_count() -> int:
	return _recomputes
