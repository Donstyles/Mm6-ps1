## Heroes and party's `SaveWriter` (ADR-0005 Decision 6 and the `SaveWriter` usage block; ADR-0018
## Key Interfaces `save_writer`; heroes-and-party story 019): at the collect step, last of the
## writers, its `write_to(store)` runs the module's private `_write_heroes`, which writes each
## hero's rule-2 record `game/party/hero/<slot>` through the module's own `FieldWriter`. It holds a
## Callable, never the module: a Callable to a method does not keep its object alive, and no script
## here names the module's class, so the two make no script cycle (tests/README.md "Known leak
## traps"). Once the module is freed a write is one fault and writes nothing.
## Design: design/gdd/heroes-and-party.md, rules 2 and 20.
##
## Not thread-safe: main thread only.
##
## Example:
## [codeblock]
## var writers: Array[SaveWriter] = [flow.save_writer(), movement.save_writer(), party.save_writer()]
## var save_and_load := SaveAndLoad.new(store, writers, logger)
## [/codeblock]
class_name PartySaveWriter
extends SaveWriter

const _TAG: StringName = &"party"

var _write: Callable
var _logger: Log


## `write` is the module's `_write_heroes(store)`; `logger` takes the fault once the module is gone.
func _init(write: Callable, logger: Log) -> void:
	_write = write
	_logger = logger


## Writes the heroes' records through the module's own writer; `store` is for reads only.
func write_to(store: WorldState) -> void:
	if not _write.is_valid():
		if _logger != null:
			_logger.fault(_TAG, "save writer: Heroes and party was freed; nothing written")
		return
	_write.call(store)
