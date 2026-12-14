## Every connection in the game: one `wire_<module>` per listening module, each connecting that
## module's handlers to the owners' narrow bases as `signal.connect(handler)` with no flags
## (ADR-0006 Decisions 3 and 4). App calls them once, at Boot stage 11, in the catalogue's wiring
## order. Only this file connects. Each listening module's story adds its
## `wire_<module>`, which begins by `_record`ing its arguments, and its rows in `WiringCatalogue`.
class_name Wiring
extends RefCounted

var _calls: Dictionary[StringName, Array] = {}


## 1 Game flow: the input announcements it hears, in the owner's declaration order: the system
## menu (rule 16), focus and the controller (rule 17), the Deferrer's `overflowed` (rule 17,
## ADR-0006 Decision 3), whose handler only records, and Heroes and party's `party_down` (rule 11b,
## D: the handler defers the Defeat request; heroes-and-party story 021). `deferrer` and `party` may
## be null when not built (then their rows stay unwired). Game flow's `teardown()` drops them all.
func wire_game_flow(game_flow: GameFlow, input: InputActions, deferrer: Deferrer = null,
		party: PartyStats = null) -> void:
	_record(&"wire_game_flow", [game_flow, input, deferrer, party])
	if deferrer != null:
		deferrer.overflowed.connect(game_flow._on_overflowed)
	if party != null:
		party.party_down.connect(game_flow._on_party_down)
	input.focus_lost.connect(game_flow._on_focus_lost)
	input.focus_regained.connect(game_flow._on_focus_regained)
	input.controller_lost.connect(game_flow._on_controller_lost)
	input.controller_returned.connect(game_flow._on_controller_returned)
	input.system_menu_pressed.connect(game_flow._on_system_menu_pressed)
	input.input_arrived_after_loss.connect(game_flow._on_input_arrived_after_loss)


## 2 Input: Game flow's top of the stack, for the live context (input story 014 rulings); the
## handler only records for the next `read_input`.
func wire_input(input: InputSystem, modes: ModeRequests) -> void:
	_record(&"wire_input", [input, modes])
	modes.top_changed.connect(input._on_top_changed)


## 6a The party view keeper: Game flow's `mode_changed`, whose handler only records the modes that
## left or were closed, settled by the keeper's `borrow` or `step_view` (ADR-0017 Decision 3).
func wire_party_view_keeper(keeper: PartyViewKeeper, modes: ModeRequests) -> void:
	_record(&"wire_party_view_keeper", [keeper, modes])
	modes.mode_changed.connect(keeper._on_mode_changed)


## 11 World structure: Game flow's three announcements it hears, in the owner's declaration order
## (ADR-0008 Key Interfaces; Decision 4's played flag and Decision 10's crossings): `level_changed`
## (R, records the played flag), `top_changed` (D, a displaced crossing asked again; nothing pending
## until crossings are built) and `closing_began` (R, drops a pending crossing). World structure's
## `teardown()` drops them.
func wire_world_structure(world: WorldStructure, modes: ModeRequests) -> void:
	_record(&"wire_world_structure", [world, modes])
	modes.level_changed.connect(world._on_level_changed)
	modes.top_changed.connect(world._on_top_changed)
	modes.closing_began.connect(world._on_closing_began)


## 15 Options handout: the one listener of `options_changed` (ADR-0015 Decision 8); the handout
## connects itself in `listen()`.
func wire_options_handout(handout: OptionsHandout, view: OptionsView) -> void:
	_record(&"wire_options_handout", [handout, view])
	handout.listen()


## 19 Kit: Game flow's three announcements about the stack, each handler only records for the
## kit's `step_interface` (ADR-0011 Decision 6; interface-kit story 010 ruling 5), and Input's
## `focus_lost`, which drops a held pointer press (interface-kit story 018). `context_changed`,
## `input_arrived_after_loss`, `device_changed`, `capture_ended` and `language_changed` wait for
## the kit stories that add their handlers.
func wire_kit(kit: Kit, modes: ModeRequests, input: InputActions) -> void:
	_record(&"wire_kit", [kit, modes, input])
	modes.mode_changed.connect(kit._on_mode_changed)
	modes.top_changed.connect(kit._on_top_changed)
	modes.asker_told.connect(kit._on_asker_told)
	input.focus_lost.connect(kit._on_focus_lost)


## 25 Sound: the four announcements it hears, each handler only records (ADR-0012 Decision 15):
## Game flow's `top_changed`, Input's `focus_lost` and `focus_regained`, then World structure's
## `area_left` (rule 26, Decision 14: the next `present` ends the old place's world and stage
## sounds; sound story 035). `world` may be null when not built: then that row stays unwired, with
## no fault. Sound's `teardown()` drops all four; World structure's, later in reverse build order,
## drops whatever is left on `area_left`.
func wire_sound(sound: Sound, modes: ModeRequests, input: InputActions,
		world: WorldStructure) -> void:
	_record(&"wire_sound", [sound, modes, input, world])
	modes.top_changed.connect(sound._on_top_changed)
	input.focus_lost.connect(sound._on_focus_lost)
	input.focus_regained.connect(sound._on_focus_regained)
	if world != null:
		world.area_left.connect(sound._on_area_left)


## 27 The render bridge, wiring 19 (ADR-0005 Decision 9 stage 11; ADR-0002 Key Interfaces): World
## structure's `place_loaded` to `_on_place_loaded`, which only records; the bridge points the
## place's sun in its own next `present` (period-rendering story 029). Wired last, after Sound;
## World structure's `teardown()` drops it.
func wire_render_bridge(bridge: RenderBridge, world: WorldStructure) -> void:
	_record(&"wire_render_bridge", [bridge, world])
	world.place_loaded.connect(bridge._on_place_loaded)


## Test seam: the arguments the named wire method was called with, in order; empty when it was
## never called (ADR-0006 Decision 10). The wire check reads the connections from them.
func wired_with(method: StringName) -> Array:
	return _calls.get(method, [])


# Stores the arguments of a wire method; each wire method calls it first.
func _record(method: StringName, args: Array) -> void:
	_calls[method] = args.duplicate()
