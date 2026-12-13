## The game's `TakeLoader` (ADR-0012 Decision 13): checks `ResourceLoader.exists` first, so a
## missing take prints no engine error (Q13).
class_name ResTakeLoader
extends TakeLoader


## Returns the imported take at `path`, or null when there is none or it is not an `AudioStream`.
func load_take(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as AudioStream
