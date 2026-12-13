## Every connection in the game: one `wire_<module>` per listening module, each connecting that
## module's handlers to the owners' narrow bases as `signal.connect(handler)` with no flags
## (ADR-0006 Decisions 3 and 4). App calls them once, at Boot stage 11, in the catalogue's wiring
## order. Only this file connects. No module is wired yet: each listening module's story adds its
## `wire_<module>`, which begins by `_record`ing its arguments, and its rows in `WiringCatalogue`.
class_name Wiring
extends RefCounted

var _calls: Dictionary[StringName, Array] = {}


## 1 Game flow: the input announcements it hears, in the owner's declaration order. Only
## `system_menu_pressed` has a handler so far; the rest of its rows are in `NOT_YET_WIRED`.
func wire_game_flow(game_flow: GameFlow, input: InputActions) -> void:
	_record(&"wire_game_flow", [game_flow, input])
	input.system_menu_pressed.connect(game_flow._on_system_menu_pressed)


## Test seam: the arguments the named wire method was called with, in order; empty when it was
## never called (ADR-0006 Decision 10). The wire check reads the connections from them.
func wired_with(method: StringName) -> Array:
	return _calls.get(method, [])


# Stores the arguments of a wire method; each wire method calls it first.
func _record(method: StringName, args: Array) -> void:
	_calls[method] = args.duplicate()
