## One module's continuous values, written at the collect step through the owner's `FieldWriter`
## (ADR-0005 Decision 6; ADR-0003 Decision 12). `store` is for reads only. Emits nothing, defers
## nothing, calls no other module, changes no state, writes only its owner's kinds. A narrow base:
## no state, no `_init` parameters. Each saving module hands one out as an adapter from
## `save_writer()`; tests use `RecordingSaveWriter`. Not thread-safe: main thread only.
##
## Usage (an owner's adapter, which holds a Callable of the owner's method, never the owner):
## [codeblock]
## class _Writer extends SaveWriter:
##     var _write: Callable
##     func _init(write: Callable) -> void:
##         _write = write
##     func write_to(store: WorldState) -> void:
##         _write.call(store)
## [/codeblock]
@abstract
class_name SaveWriter
extends RefCounted


## Writes the owner's continuous values through its own `FieldWriter`; reads `store` only.
@abstract func write_to(store: WorldState) -> void
