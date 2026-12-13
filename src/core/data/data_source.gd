## Where data and text files come from. A narrow base: the real source is `ResDataSource`, the
## test double `MemoryDataSource` (tests/support/fakes/). Modules never read paths themselves
## (ADR-0007 Decision 3 and 12).
@abstract
class_name DataSource
extends RefCounted


## Returns every `.json` path under `root`, recursively, sorted; empty if there are none.
@abstract func list_json(root: String) -> PackedStringArray


## Returns true when a file exists at `path`.
@abstract func has_file(path: String) -> bool


## Returns the text of the file at `path`, empty when it cannot be read.
@abstract func read_text(path: String) -> String
