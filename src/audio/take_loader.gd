## Loads one take (ADR-0012 Decision 13). `ResTakeLoader` is the game's; `ToneTakeLoader` (tests)
## makes tones. A narrow base: no state, no `_init` parameters.
@abstract
class_name TakeLoader
extends RefCounted


## Returns the take at `path`, or null when it is missing or not a sound.
@abstract func load_take(path: String) -> AudioStream
