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
# Per bearer key: Array[ModifierEntry], in the order added.
var _entries: Dictionary[String, Array] = {}
# Per bearer key: Dictionary[String, ModifierEntry] by `entry_key`.
var _index: Dictionary[String, Dictionary] = {}


## The key a bearer is kept under: its kind, slot and creature number.
static func key_of(id: BearerId) -> String:
	return "%d:%d:%d" % [id.kind, id.slot, id.creature]


## The key one modifier is known by on its bearer (rule 13): stat, kind, source system and item.
static func entry_key(stat_name: StringName, kind: ModifierChange.Kind, source_system: StringName,
		source_item: StringName) -> String:
	return "%s|%d|%s|%s" % [stat_name, kind, source_system, source_item]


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
	var none: Array[ModifierEntry] = []
	_entries[key] = none
	_index[key] = {}
	return true


## Drops `id` and its bases. False when it is not there.
func remove_bearer(id: BearerId) -> bool:
	var key: String = key_of(id)
	if not _bearers.has(key):
		return false
	_bearers.erase(key)
	_bases.erase(key)
	_entries.erase(key)
	_index.erase(key)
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


## `id`'s modifiers in the order added: the book's own list, for the owner and the rules to read
## (only the owner writes it, through the calls below). Empty, and not the book's, when `id` is not
## a bearer.
func entries_of(id: BearerId) -> Array[ModifierEntry]:
	var key: String = key_of(id)
	if not _entries.has(key):
		var none: Array[ModifierEntry] = []
		return none
	return _entries[key]


## How many modifiers `id` holds; 0 when it is not a bearer.
func entry_count(id: BearerId) -> int:
	var key: String = key_of(id)
	return (_entries[key] as Array).size() if _entries.has(key) else 0


## The modifier `id` holds on `stat_name` of `kind` from that source, or null.
func find_entry(id: BearerId, stat_name: StringName, kind: ModifierChange.Kind, source_system: StringName,
		source_item: StringName) -> ModifierEntry:
	var key: String = key_of(id)
	if not _index.has(key):
		return null
	return (_index[key] as Dictionary).get(entry_key(stat_name, kind, source_system, source_item), null)


## Adds `entry` last on `id`. False, nothing changed, when `id` is not a bearer or already holds a
## modifier with the same stat, kind and source (replace that one instead).
func add_entry(id: BearerId, entry: ModifierEntry) -> bool:
	var key: String = key_of(id)
	if not _entries.has(key):
		return false
	var at: String = entry_key(entry.stat_name, entry.kind, entry.source_system, entry.source_item)
	var index: Dictionary = _index[key]
	if index.has(at):
		return false
	index[at] = entry
	(_entries[key] as Array).append(entry)
	return true


## Takes `entry` off `id`, the rest keeping their order. False when `id` does not hold it.
func remove_entry(id: BearerId, entry: ModifierEntry) -> bool:
	var key: String = key_of(id)
	if not _entries.has(key):
		return false
	var list: Array = _entries[key]
	var at: int = list.find(entry)
	if at < 0:
		return false
	list.remove_at(at)
	(_index[key] as Dictionary).erase(entry_key(entry.stat_name, entry.kind, entry.source_system, entry.source_item))
	return true


## Takes every modifier of the source (system and item) off `id`; how many were taken.
func remove_source(id: BearerId, source_system: StringName, source_item: StringName) -> int:
	var key: String = key_of(id)
	if not _entries.has(key):
		return 0
	var list: Array = _entries[key]
	var index: Dictionary = _index[key]
	var taken: int = 0
	for at: int in range(list.size() - 1, -1, -1):
		var entry: ModifierEntry = list[at]
		if entry.source_system == source_system and entry.source_item == source_item:
			list.remove_at(at)
			index.erase(entry_key(entry.stat_name, entry.kind, entry.source_system, entry.source_item))
			taken += 1
	return taken


## Story 008: puts `entries` (a list's scratch, `PartyRules.check_list`) in place of `id`'s
## modifiers, in their order, and rebuilds the index. The caller hands over the array and keeps no
## hold on it. False, nothing changed, when `id` is not a bearer.
func replace_entries(id: BearerId, entries: Array[ModifierEntry]) -> bool:
	var key: String = key_of(id)
	if not _entries.has(key):
		return false
	var index: Dictionary = {}
	for entry: ModifierEntry in entries:
		index[entry_key(entry.stat_name, entry.kind, entry.source_system, entry.source_item)] = entry
	_entries[key] = entries
	_index[key] = index
	return true


## Takes every modifier off `id`, which stays a bearer.
func clear_entries(id: BearerId) -> void:
	var key: String = key_of(id)
	if not _entries.has(key):
		return
	(_entries[key] as Array).clear()
	(_index[key] as Dictionary).clear()
