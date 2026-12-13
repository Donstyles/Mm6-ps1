## The three classes of saved state (ADR-0003 Decision 3): KEPT is written to every save and
## cleared only by its owner; REST is written to every save and cleared by `rest(kinds)`; UNLOAD
## is never written and is cleared when its place's last cell unloads.
## Usage: `writer.register(&"door", "open", StateClass.KEPT, TYPE_BOOL)`.
class_name StateClass
extends RefCounted

enum { KEPT, REST, UNLOAD }
