## Save and load, the slice ahead of system 27 (save-and-load story 001): the collect step and the
## `bind_places` partner. `collect()` calls each `SaveWriter.write_to(store)` once, in the fixed
## order App gave (Game flow, Movement, Hero actions, Conditions, Creature behaviour, Roster,
## Heroes and party; the empty slots left out by App), and does nothing else (ADR-0005 Decision 6;
## ADR-0003 Decision 12). Slots, the pending save, Saving mode and `SaveFile` are system 27's.
## Emits no signal. Not thread-safe: main thread only.
##
## Usage (App, Boot stage 10 (a) and (e); a test does the same with recording fakes):
## [codeblock]
## var save_and_load := SaveAndLoad.new(store, writers, logger)
## # ... World structure is set up with collect_step = save_and_load ...
## save_and_load.bind_places(world.place_tasks())
## save_and_load.collect()   # each writer's write_to(store), in order
## save_and_load.teardown()  # at quit; safe twice
## [/codeblock]
class_name SaveAndLoad
extends CollectStep

## The log tag of every line this module writes.
const LOG_TAG: StringName = &"save_and_load"

var _store: WorldState
var _writers: Array[SaveWriter] = []
var _places: PlaceTasks = null
var _logger: Log


## `store` is the one world-state store, handed to each writer at the collect. `writers` are in
## the fixed order with the empty slots left out; they are copied, so App's array may change. A
## null entry is App's misuse: one fault, and it is left out (there is nothing to call).
## ADR-0005 names a wider `_init` (`save_file`, `modes`, `asker`); system 27's first story widens
## this one and App's one call.
func _init(store: WorldState, writers: Array[SaveWriter], logger: Log) -> void:
	_store = store
	_logger = logger
	for writer: SaveWriter in writers:
		if writer == null:
			_logger.fault(LOG_TAG, "a null save writer was handed in and is left out")
			continue
		_writers.append(writer)


## Calls each writer's `write_to(store)` once, in the order given, and nothing else.
func collect() -> void:
	for writer: SaveWriter in _writers:
		writer.write_to(_store)


## Keeps World structure's `PlaceTasks`. Called once, by App at stage 10 (e). A second call, or
## null, logs one fault and binds nothing (ADR-0005 Decision 2). This slice only stores it.
func bind_places(places: PlaceTasks) -> void:
	if places == null:
		_logger.fault(LOG_TAG, "bind_places was handed null; nothing is bound")
		return
	if _places != null:
		_logger.fault(LOG_TAG, "bind_places called again; the first partner is kept")
		return
	_places = places


## True once `bind_places` has kept a partner, false after `teardown()` (tests; system 27's
## guards). Asking changes nothing.
func places_bound() -> bool:
	return _places != null


## Drops the writers and the bound `PlaceTasks` (ADR-0005 Decision 10). Safe to call twice; emits
## nothing and logs nothing. A `collect()` after it calls no writer.
func teardown() -> void:
	_writers.clear()
	_places = null
