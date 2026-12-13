## The announcement catalogue (ADR-0006 Appendix, Migration Plan step 2): every signal, its
## typed arguments, the phase it is emitted in and its listeners in wiring order, as data the wire
## check reads. Names only; no gameplay value lives here. From the technical director's ruling of
## 2026-12-13 this file is the source: a new or changed row is written here, not in the ADR.
class_name WiringCatalogue
extends RefCounted

## Indices into a `ROWS` row: `[base, signal, args, phase, listeners, build]`. `args` is a list of
## `[name, type]`; `listeners` a list of `[listener, code, wire_method]` in wiring order, `code`
## `R` (records) or `D` (defers). A listener in brackets is a system not yet designed.
const BASE: int = 0
const SIGNAL: int = 1
const ARGS: int = 2
const PHASE: int = 3
const LISTENERS: int = 4
const BUILD: int = 5

## Listeners blocked on a Proposed record: never wired until it is Accepted (control manifest,
## Blocked Until Accepted).
const BLOCKED: Dictionary = {
	"Figures": "ADR-0014 (Proposed)",
	"render bridge": "ADR-0002 (Proposed)",
}

## Every listener in the wiring order (ADR-0006 Decision 4; settled by Events story 008). A wire
## method is named `wire_` plus the listener in `snake_case` (the roster: `wire_roster`; the
## parts' owner: `wire_parts_owner`), except `every asking module but the kit`, which is no one
## method: each asking module's own wire connects its `_on_asker_told`. Systems not yet designed
## are in brackets and sit where their rows put them. Each row's listeners follow this order.
const WIRING_ORDER: Array[String] = [
	"Game flow", "Input", "Hero actions", "Creature behaviour", "Conditions", "Movement",
	"party view keeper", "Hits", "Heroes and party", "the roster", "World structure",
	"[the parts' owner 14]", "Save and load", "Settings", "options handout",
	"data report notice", "settings notice", "every asking module but the kit", "kit", "HUD",
	"Figures", "Combat presentation", "[Attrition 24]", "[Creature population 47]", "Sound",
	"[Captions 42]", "render bridge",
]

## Argument types whose global class does not exist yet. Only shrinks.
const UNBUILT_TYPES: Array[StringName] = [&"BearerId", &"BlowAccount", &"LoadResult", &"SoundAnnouncement", &"Strike"]

## `[signal, listener]` pairs not wired yet. Only shrinks, as each module's wire is added.
const NOT_YET_WIRED: Array = [
	[&"mode_changed", "party view keeper"],
	[&"mode_changed", "Save and load"],
	[&"mode_changed", "kit"],
	[&"level_changed", "World structure"],
	[&"top_changed", "Input"],
	[&"top_changed", "World structure"],
	[&"top_changed", "settings notice"],
	[&"top_changed", "kit"],
	[&"top_changed", "Sound"],
	[&"top_changed", "data report notice"],
	[&"asker_told", "every asking module but the kit"],
	[&"asker_told", "kit"],
	[&"closing_began", "World structure"],
	[&"closing_began", "Save and load"],
	[&"closing_began", "Settings"],
	[&"context_changed", "kit"],
	[&"context_changed", "HUD"],
	[&"focus_lost", "Game flow"],
	[&"focus_lost", "Sound"],
	[&"focus_regained", "Game flow"],
	[&"focus_regained", "Sound"],
	[&"controller_lost", "Game flow"],
	[&"controller_returned", "Game flow"],
	[&"input_arrived_after_loss", "Game flow"],
	[&"input_arrived_after_loss", "kit"],
	[&"device_changed", "kit"],
	[&"device_changed", "HUD"],
	[&"capture_ended", "kit"],
	[&"bindings_changed", "Settings"],
	[&"options_changed", "options handout"],
	[&"language_changed", "kit"],
	[&"language_changed", "HUD"],
	[&"attribute_raised", "HUD"],
	[&"stat_changed", "HUD"],
	[&"health_changed", "HUD"],
	[&"mana_changed", "HUD"],
	[&"band_changed", "HUD"],
	[&"band_changed", "Combat presentation"],
	[&"hero_down", "Hero actions"],
	[&"hero_down", "Conditions"],
	[&"hero_down", "HUD"],
	[&"hero_down", "Combat presentation"],
	[&"hero_raised", "Hero actions"],
	[&"hero_raised", "Conditions"],
	[&"hero_raised", "HUD"],
	[&"hero_raised", "Combat presentation"],
	[&"party_down", "Game flow"],
	[&"party_ready", "Hero actions"],
	[&"party_ready", "Hits"],
	[&"party_ready", "HUD"],
	[&"act_began", "HUD"],
	[&"act_began", "Combat presentation"],
	[&"act_released", "Creature behaviour"],
	[&"act_released", "HUD"],
	[&"act_released", "Combat presentation"],
	[&"act_broken", "HUD"],
	[&"act_broken", "Combat presentation"],
	[&"hand_changed", "HUD"],
	[&"hand_changed", "Combat presentation"],
	[&"hero_ready", "HUD"],
	[&"up_changed", "HUD"],
	[&"press_refused", "HUD"],
	[&"staggered", "Hero actions"],
	[&"staggered", "Creature behaviour"],
	[&"staggered", "HUD"],
	[&"staggered", "Combat presentation"],
	[&"strike_resolved", "Creature behaviour"],
	[&"strike_resolved", "Conditions"],
	[&"strike_resolved", "Combat presentation"],
	[&"whiffed", "Combat presentation"],
	[&"laid", "HUD"],
	[&"laid", "Combat presentation"],
	[&"renewed", "HUD"],
	[&"replaced", "HUD"],
	[&"replaced", "Combat presentation"],
	[&"not_laid", "Combat presentation"],
	[&"ended", "HUD"],
	[&"ended", "Combat presentation"],
	[&"ended", "[Attrition 24]"],
	[&"ticked", "Combat presentation"],
	[&"mark_gained", "Hero actions"],
	[&"mark_gained", "Creature behaviour"],
	[&"mark_gained", "HUD"],
	[&"mark_lost", "Hero actions"],
	[&"mark_lost", "Creature behaviour"],
	[&"mark_lost", "HUD"],
	[&"face_changed", "HUD"],
	[&"creature_harmed", "Combat presentation"],
	[&"hurt_state_changed", "HUD"],
	[&"hurt_state_changed", "Combat presentation"],
	[&"creature_died", "Creature behaviour"],
	[&"creature_died", "Conditions"],
	[&"creature_died", "Combat presentation"],
	[&"creature_died", "[Creature population 47]"],
	[&"read_began", "HUD"],
	[&"read_changed", "HUD"],
	[&"read_ended", "HUD"],
	[&"standing_changed", "HUD"],
	[&"mind_changed", "Combat presentation"],
	[&"mind_changed", "[Creature population 47]"],
	[&"cried", "Combat presentation"],
	[&"tell_began", "Combat presentation"],
	[&"aim_locked", "Combat presentation"],
	[&"tell_released", "Combat presentation"],
	[&"tell_broken", "Combat presentation"],
	[&"creature_hand_changed", "Combat presentation"],
	[&"open_began", "Combat presentation"],
	[&"open_ended", "Combat presentation"],
	[&"gave_up", "Combat presentation"],
	[&"gave_up", "[Creature population 47]"],
	[&"footfall", "Creature behaviour"],
	[&"footfall", "Combat presentation"],
	[&"left_ground", "Combat presentation"],
	[&"landed", "Creature behaviour"],
	[&"landed", "Hits"],
	[&"landed", "Combat presentation"],
	[&"returned", "Hits"],
	[&"returned", "Combat presentation"],
	[&"placed", "Combat presentation"],
	[&"pressed_through", "Creature behaviour"],
	[&"pressed_through", "Combat presentation"],
	[&"area_left", "Creature behaviour"],
	[&"area_left", "Conditions"],
	[&"area_left", "Hits"],
	[&"area_left", "the roster"],
	[&"area_left", "HUD"],
	[&"area_left", "Figures"],
	[&"area_left", "Combat presentation"],
	[&"area_left", "Sound"],
	[&"place_loaded", "[the parts' owner 14]"],
	[&"place_loaded", "render bridge"],
	[&"loaded", "Game flow"],
	[&"sound_requested", "[Captions 42]"],
	[&"overflowed", "Game flow"],
]

## One row an announcement (a signal with listeners of both builds has a row per build).
const ROWS: Array = [
	[&"ModeRequests", &"mode_changed", [[&"change", &"ModeChange"]], &"f0_modes", [["party view keeper", &"R", &"wire_party_view_keeper"], ["Save and load", &"D", &"wire_save_and_load"], ["kit", &"R", &"wire_kit"]], &"all"],
	[&"ModeRequests", &"level_changed", [[&"level", &"ClockView.Level"]], &"f0_modes", [["World structure", &"R", &"wire_world_structure"]], &"all"],
	[&"ModeRequests", &"top_changed", [[&"top", &"TopState"]], &"f0_modes", [["Input", &"R", &"wire_input"], ["World structure", &"D", &"wire_world_structure"], ["settings notice", &"D", &"wire_settings_notice"], ["kit", &"R", &"wire_kit"], ["Sound", &"R", &"wire_sound"]], &"all"],
	[&"ModeRequests", &"top_changed", [[&"top", &"TopState"]], &"f0_modes", [["data report notice", &"D", &"wire_data_report_notice"]], &"debug"],
	[&"ModeRequests", &"asker_told", [[&"asker", &"ModeAsker"], [&"mode_id", &"StringName"], [&"event", &"StringName"]], &"f0_modes, any request", [["every asking module but the kit", &"D", &"wire_every_asking_module_but_the_kit"], ["kit", &"R", &"wire_kit"]], &"all"],
	[&"ModeRequests", &"closing_began", [], &"f0_modes, f2_input", [["World structure", &"R", &"wire_world_structure"], ["Save and load", &"D", &"wire_save_and_load"], ["Settings", &"R", &"wire_settings"]], &"all"],
	[&"InputActions", &"context_changed", [[&"context", &"StringName"]], &"f2_input", [["kit", &"R", &"wire_kit"], ["HUD", &"R", &"wire_hud"]], &"all"],
	[&"InputActions", &"focus_lost", [], &"f2_input", [["Game flow", &"D", &"wire_game_flow"], ["Sound", &"R", &"wire_sound"]], &"all"],
	[&"InputActions", &"focus_regained", [], &"f2_input", [["Game flow", &"D", &"wire_game_flow"], ["Sound", &"R", &"wire_sound"]], &"all"],
	[&"InputActions", &"controller_lost", [], &"f2_input", [["Game flow", &"D", &"wire_game_flow"]], &"all"],
	[&"InputActions", &"controller_returned", [], &"f2_input", [["Game flow", &"R", &"wire_game_flow"]], &"all"],
	[&"InputActions", &"system_menu_pressed", [], &"f2_input", [["Game flow", &"D", &"wire_game_flow"]], &"all"],
	[&"InputActions", &"input_arrived_after_loss", [], &"f2_input", [["Game flow", &"D", &"wire_game_flow"], ["kit", &"R", &"wire_kit"]], &"all"],
	[&"InputActions", &"device_changed", [[&"device", &"InputCode.DeviceKind"]], &"f2_input", [["kit", &"R", &"wire_kit"], ["HUD", &"R", &"wire_hud"]], &"all"],
	[&"InputActions", &"capture_ended", [[&"state", &"CaptureState"]], &"f2_input", [["kit", &"R", &"wire_kit"]], &"all"],
	[&"InputActions", &"bindings_changed", [], &"f2_input", [["Settings", &"R", &"wire_settings"]], &"all"],
	[&"OptionsView", &"options_changed", [[&"owner", &"StringName"]], &"f2_input", [["options handout", &"R", &"wire_options_handout"]], &"all"],
	[&"Text", &"language_changed", [], &"any step", [["kit", &"R", &"wire_kit"], ["HUD", &"R", &"wire_hud"]], &"all"],
	[&"PartyStats", &"attribute_raised", [[&"slot", &"int"], [&"attribute", &"StringName"], [&"old", &"int"], [&"new", &"int"], [&"reason", &"StringName"]], &"any step, answer", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"PartyStats", &"stat_changed", [[&"bearer", &"BearerId"], [&"stat_name", &"StringName"], [&"old", &"float"], [&"new", &"float"]], &"any step, answer", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"PartyStats", &"health_changed", [[&"slot", &"int"], [&"old", &"int"], [&"new", &"int"], [&"applied", &"int"], [&"reason", &"StringName"]], &"any step, answer", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"PartyStats", &"mana_changed", [[&"slot", &"int"], [&"old", &"int"], [&"new", &"int"], [&"applied", &"int"], [&"reason", &"StringName"]], &"any step, answer", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"PartyStats", &"band_changed", [[&"slot", &"int"], [&"old", &"int"], [&"new", &"int"]], &"any step, answer", [["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"PartyStats", &"hero_down", [[&"slot", &"int"], [&"reason", &"StringName"]], &"any step", [["Hero actions", &"D", &"wire_hero_actions"], ["Conditions", &"D", &"wire_conditions"], ["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"PartyStats", &"hero_raised", [[&"slot", &"int"], [&"reason", &"StringName"]], &"any step, answer", [["Hero actions", &"D", &"wire_hero_actions"], ["Conditions", &"R", &"wire_conditions"], ["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"PartyStats", &"party_down", [], &"f5_end_frame", [["Game flow", &"D", &"wire_game_flow"]], &"all"],
	[&"PartyStats", &"party_ready", [], &"f0_modes", [["Hero actions", &"D", &"wire_hero_actions"], ["Hits", &"D", &"wire_hits"], ["HUD", &"R", &"wire_hud"]], &"all"],
	[&"HeroHandsView", &"act_began", [[&"slot", &"int"], [&"act_slot", &"int"], [&"act_id", &"StringName"], [&"windup", &"float"]], &"w1_heroes", [["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"HeroHandsView", &"act_released", [[&"slot", &"int"], [&"act_id", &"StringName"], [&"fizzled", &"bool"], [&"whiffed", &"bool"], [&"next_length", &"float"]], &"w1_heroes", [["Creature behaviour", &"R", &"wire_creature_behaviour"], ["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"HeroHandsView", &"act_broken", [[&"slot", &"int"], [&"act_id", &"StringName"], [&"during", &"StringName"], [&"cause", &"StringName"]], &"w1_heroes, answer", [["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"HeroHandsView", &"hand_changed", [[&"slot", &"int"], [&"old_state", &"int"], [&"new_state", &"int"], [&"length", &"float"]], &"w1_heroes, answer", [["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"HeroHandsView", &"hero_ready", [[&"slot", &"int"]], &"w1_heroes, answer", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"HeroHandsView", &"up_changed", [[&"slot", &"int"], [&"old_slot", &"int"], [&"cause", &"StringName"]], &"w1_heroes, answer", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"HeroHandsView", &"press_refused", [[&"button", &"StringName"], [&"slot", &"int"], [&"reason", &"StringName"]], &"w1_heroes", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"StrikeSink", &"staggered", [[&"receiver", &"BearerId"]], &"w1_heroes to w4_landings", [["Hero actions", &"D", &"wire_hero_actions"], ["Creature behaviour", &"D", &"wire_creature_behaviour"], ["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"StrikeSink", &"strike_resolved", [[&"account", &"BlowAccount"]], &"w1_heroes to w4_landings", [["Creature behaviour", &"D", &"wire_creature_behaviour"], ["Conditions", &"D", &"wire_conditions"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"StrikeSink", &"whiffed", [[&"blow", &"Strike"]], &"w1_heroes to w4_shots", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"ConditionsView", &"laid", [[&"bearer", &"BearerId"], [&"kind_id", &"StringName"], [&"rank", &"int"], [&"time", &"float"], [&"source", &"StringName"], [&"label", &"StringName"]], &"w1_heroes to w3_conditions", [["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"ConditionsView", &"renewed", [[&"bearer", &"BearerId"], [&"kind_id", &"StringName"], [&"rank", &"int"], [&"old_left", &"float"], [&"new_left", &"float"]], &"w1_heroes to w3_conditions", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"ConditionsView", &"replaced", [[&"bearer", &"BearerId"], [&"kind_id", &"StringName"], [&"old_rank", &"int"], [&"new_rank", &"int"], [&"time", &"float"], [&"source", &"StringName"], [&"label", &"StringName"]], &"w1_heroes to w3_conditions", [["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"ConditionsView", &"not_laid", [[&"bearer", &"BearerId"], [&"kind_id", &"StringName"], [&"rank", &"int"], [&"why", &"StringName"], [&"party_reason", &"StringName"]], &"w1_heroes to w3_conditions", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"ConditionsView", &"ended", [[&"bearer", &"BearerId"], [&"kind_id", &"StringName"], [&"rank", &"int"], [&"why", &"StringName"]], &"w3_conditions, answer", [["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"], ["[Attrition 24]", &"R", &"wire_attrition"]], &"all"],
	[&"ConditionsView", &"ticked", [[&"bearer", &"BearerId"], [&"kind_id", &"StringName"], [&"harm", &"int"], [&"mana", &"int"]], &"w3_conditions", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"ConditionsView", &"mark_gained", [[&"bearer", &"BearerId"], [&"mark", &"StringName"]], &"w1_heroes to w3_conditions", [["Hero actions", &"D", &"wire_hero_actions"], ["Creature behaviour", &"D", &"wire_creature_behaviour"], ["HUD", &"R", &"wire_hud"]], &"all"],
	[&"ConditionsView", &"mark_lost", [[&"bearer", &"BearerId"], [&"mark", &"StringName"]], &"w3_conditions, answer", [["Hero actions", &"D", &"wire_hero_actions"], ["Creature behaviour", &"D", &"wire_creature_behaviour"], ["HUD", &"R", &"wire_hud"]], &"all"],
	[&"ConditionsView", &"face_changed", [[&"slot", &"int"], [&"old", &"StringName"], [&"new", &"StringName"]], &"w1_heroes to w3_conditions, answer", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"RosterView", &"creature_harmed", [[&"creature", &"BearerId"], [&"amount", &"int"], [&"reason", &"StringName"], [&"old", &"int"], [&"new", &"int"], [&"limit", &"int"]], &"w1_heroes to w4_landings", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"RosterView", &"hurt_state_changed", [[&"creature", &"BearerId"], [&"old", &"int"], [&"new", &"int"]], &"w1_heroes to w4_landings", [["HUD", &"R", &"wire_hud"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"RosterView", &"creature_died", [[&"kind_id", &"StringName"], [&"creature", &"BearerId"], [&"reason", &"StringName"]], &"w1_heroes to w4_landings", [["Creature behaviour", &"D", &"wire_creature_behaviour"], ["Conditions", &"D", &"wire_conditions"], ["Combat presentation", &"R", &"wire_combat_presentation"], ["[Creature population 47]", &"R", &"wire_creature_population"]], &"all"],
	[&"RosterView", &"read_began", [[&"creature", &"BearerId"], [&"name_key", &"StringName"], [&"standing", &"int"], [&"hurt", &"int"]], &"w4_bodies", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"RosterView", &"read_changed", [[&"creature", &"BearerId"], [&"name_key", &"StringName"], [&"standing", &"int"], [&"hurt", &"int"]], &"any step", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"RosterView", &"read_ended", [[&"creature", &"BearerId"], [&"name_key", &"StringName"], [&"standing", &"int"], [&"hurt", &"int"]], &"w4_bodies, any step", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"RosterView", &"standing_changed", [[&"kind_id", &"StringName"], [&"old", &"int"], [&"new", &"int"]], &"f0_modes", [["HUD", &"R", &"wire_hud"]], &"all"],
	[&"CreaturesView", &"mind_changed", [[&"creature", &"BearerId"], [&"old", &"int"], [&"new", &"int"], [&"cause", &"StringName"]], &"w2_creatures, answer", [["Combat presentation", &"R", &"wire_combat_presentation"], ["[Creature population 47]", &"R", &"wire_creature_population"]], &"all"],
	[&"CreaturesView", &"cried", [[&"creature", &"BearerId"], [&"roused", &"Array[BearerId]"]], &"w2_creatures, answer", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"CreaturesView", &"tell_began", [[&"creature", &"BearerId"], [&"act_id", &"StringName"], [&"look", &"StringName"], [&"tell", &"float"], [&"lock_at", &"float"], [&"lunge_at", &"float"]], &"w2_creatures", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"CreaturesView", &"aim_locked", [[&"creature", &"BearerId"], [&"act_id", &"StringName"]], &"w2_creatures", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"CreaturesView", &"tell_released", [[&"creature", &"BearerId"], [&"act_id", &"StringName"], [&"whiffed", &"bool"], [&"open_length", &"float"], [&"guarded_length", &"float"]], &"w2_creatures", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"CreaturesView", &"tell_broken", [[&"creature", &"BearerId"], [&"act_id", &"StringName"], [&"cause", &"StringName"]], &"answer", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"CreaturesView", &"creature_hand_changed", [[&"creature", &"BearerId"], [&"old_state", &"int"], [&"new_state", &"int"], [&"length", &"float"]], &"w2_creatures, answer", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"CreaturesView", &"open_began", [[&"creature", &"BearerId"], [&"cause", &"StringName"]], &"w2_creatures, answer", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"CreaturesView", &"open_ended", [[&"creature", &"BearerId"], [&"cause", &"StringName"]], &"w2_creatures, answer", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"CreaturesView", &"gave_up", [[&"creature", &"BearerId"], [&"why", &"StringName"]], &"w2_creatures, w4_bodies", [["Combat presentation", &"R", &"wire_combat_presentation"], ["[Creature population 47]", &"R", &"wire_creature_population"]], &"all"],
	[&"PartyBodyView", &"footfall", [[&"ground_kind", &"StringName"]], &"w4_bodies", [["Creature behaviour", &"R", &"wire_creature_behaviour"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"PartyBodyView", &"left_ground", [], &"w4_bodies", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"PartyBodyView", &"landed", [[&"height", &"float"], [&"speed", &"float"]], &"w4_bodies", [["Creature behaviour", &"R", &"wire_creature_behaviour"], ["Hits", &"R", &"wire_hits"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"PartyBodyView", &"returned", [[&"cause", &"StringName"]], &"w4_bodies", [["Hits", &"R", &"wire_hits"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"PartyBodyView", &"placed", [], &"w4_bodies, f0_modes", [["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"PartyBodyView", &"pressed_through", [[&"creature", &"BearerId"]], &"w4_bodies", [["Creature behaviour", &"R", &"wire_creature_behaviour"], ["Combat presentation", &"R", &"wire_combat_presentation"]], &"all"],
	[&"WorldStructure", &"area_left", [[&"place_name", &"StringName"]], &"f0_modes", [["Creature behaviour", &"D", &"wire_creature_behaviour"], ["Conditions", &"D", &"wire_conditions"], ["Hits", &"D", &"wire_hits"], ["the roster", &"D", &"wire_roster"], ["HUD", &"R", &"wire_hud"], ["Figures", &"R", &"wire_figures"], ["Combat presentation", &"R", &"wire_combat_presentation"], ["Sound", &"R", &"wire_sound"]], &"all"],
	[&"WorldStructure", &"place_change_began", [[&"from_place", &"StringName"], [&"to_place", &"StringName"]], &"f0_modes", [], &"all"],
	[&"WorldStructure", &"cell_unloaded", [[&"place_name", &"StringName"], [&"cell_id", &"String"]], &"f0_modes", [], &"all"],
	[&"WorldStructure", &"cell_loaded", [[&"place_name", &"StringName"], [&"cell_id", &"String"]], &"f0_modes", [], &"all"],
	[&"WorldStructure", &"place_loaded", [[&"place_name", &"StringName"]], &"f0_modes", [["[the parts' owner 14]", &"D", &"wire_parts_owner"], ["render bridge", &"R", &"wire_render_bridge"]], &"all"],
	[&"WorldState", &"loaded", [[&"report", &"LoadResult"]], &"f0_modes", [["Game flow", &"D", &"wire_game_flow"]], &"all"],
	[&"SoundRequests", &"sound_requested", [[&"announced", &"SoundAnnouncement"]], &"f6_present", [["[Captions 42]", &"R", &"wire_captions"]], &"all"],
	[&"Deferrer", &"overflowed", [[&"last_method", &"StringName"], [&"dropped", &"int"]], &"any drain", [["Game flow", &"R", &"wire_game_flow"]], &"all"],
]

## `[listener, heard, signals its answer may emit]`.
const DEFER_GRAPH: Array = [
	[&"data report notice", &"top_changed", [&"asker_told"]],
	[&"settings notice", &"top_changed", [&"asker_told"]],
	[&"Save and load", &"mode_changed", [&"asker_told"]],
	[&"Save and load", &"closing_began", []],
	[&"every asker", &"asker_told", [&"asker_told"]],
	[&"Game flow", &"party_down", [&"asker_told"]],
	[&"Game flow", &"loaded", []],
	[&"World structure", &"top_changed", [&"asker_told"]],
	[&"Hits", &"party_ready", []],
	[&"the parts' owner", &"place_loaded", []],
	[&"Creature behaviour", &"area_left", []],
	[&"Conditions", &"area_left", []],
	[&"Hits", &"area_left", []],
	[&"the roster", &"area_left", []],
	[&"Game flow", &"focus_lost", [&"asker_told"]],
	[&"Game flow", &"focus_regained", [&"asker_told"]],
	[&"Game flow", &"controller_lost", [&"asker_told"]],
	[&"Game flow", &"system_menu_pressed", [&"asker_told"]],
	[&"Game flow", &"input_arrived_after_loss", [&"asker_told"]],
	[&"Hero actions", &"hero_down", [&"act_broken", &"hand_changed", &"up_changed"]],
	[&"Hero actions", &"hero_raised", [&"hand_changed", &"hero_ready", &"up_changed"]],
	[&"Hero actions", &"party_ready", [&"hand_changed", &"hero_ready", &"up_changed"]],
	[&"Hero actions", &"staggered", [&"act_broken", &"hand_changed", &"up_changed"]],
	[&"Hero actions", &"mark_gained", [&"act_broken", &"hand_changed", &"up_changed"]],
	[&"Hero actions", &"mark_lost", [&"hand_changed", &"hero_ready", &"up_changed"]],
	[&"Conditions", &"hero_down", [&"ended", &"mark_lost", &"face_changed", &"stat_changed", &"health_changed", &"mana_changed", &"band_changed"]],
	[&"Conditions", &"strike_resolved", [&"ended", &"mark_lost", &"face_changed", &"stat_changed", &"health_changed", &"mana_changed", &"band_changed"]],
	[&"Conditions", &"creature_died", [&"ended", &"mark_lost", &"stat_changed"]],
	[&"Creature behaviour", &"staggered", [&"tell_broken", &"creature_hand_changed", &"open_began", &"open_ended"]],
	[&"Creature behaviour", &"strike_resolved", [&"mind_changed", &"cried"]],
	[&"Creature behaviour", &"creature_died", []],
	[&"Creature behaviour", &"mark_gained", [&"tell_broken", &"creature_hand_changed", &"open_began", &"open_ended"]],
	[&"Creature behaviour", &"mark_lost", [&"creature_hand_changed", &"open_ended"]],
]


## The one self-edge exempt by name: a re-ask, bounded by request priority (ADR-0006 Decision 8).
const EXEMPT_EDGE: StringName = &"asker_told"


## Searches the signal graph of `graph` (rows of `DEFER_GRAPH`'s shape: an edge runs from the
## signal heard to each signal the answer may emit) for a cycle, skipping the exempt edge by name.
## Returns the signals of the first cycle found, its first signal repeated last, or an empty
## array. Pure arithmetic over its argument.
static func defer_cycle(graph: Array) -> Array[StringName]:
	var edges: Dictionary = _edges(graph)
	var done: Dictionary = {}
	for start: StringName in edges:
		var found: Array[StringName] = _walk(start, edges, [] as Array[StringName], done)
		if not found.is_empty():
			return found
	return [] as Array[StringName]


## The most signals on one path of the graph (a lone signal is 1); 0 for an empty graph. The
## exempt edge is skipped. A graph with a cycle is read as 0.
static func longest_defer_chain(graph: Array) -> int:
	if not defer_cycle(graph).is_empty():
		return 0
	var edges: Dictionary = _edges(graph)
	var best: int = 0
	var memo: Dictionary = {}
	for start: StringName in edges:
		best = maxi(best, _depth(start, edges, memo))
	return best


static func _edges(graph: Array) -> Dictionary:
	var edges: Dictionary = {}
	for line: Array in graph:
		var heard: StringName = line[1]
		if not edges.has(heard):
			edges[heard] = [] as Array[StringName]
		for emitted: StringName in line[2]:
			if heard == EXEMPT_EDGE and emitted == EXEMPT_EDGE:
				continue
			if not edges[heard].has(emitted):
				edges[heard].append(emitted)
	return edges


static func _walk(signal_name: StringName, edges: Dictionary, path: Array[StringName],
		done: Dictionary) -> Array[StringName]:
	if path.has(signal_name):
		var cycle: Array[StringName] = path.slice(path.find(signal_name))
		cycle.append(signal_name)
		return cycle
	if done.has(signal_name):
		return [] as Array[StringName]
	path.append(signal_name)
	for next: StringName in edges.get(signal_name, []):
		var found: Array[StringName] = _walk(next, edges, path, done)
		if not found.is_empty():
			return found
	path.pop_back()
	done[signal_name] = true
	return [] as Array[StringName]


static func _depth(signal_name: StringName, edges: Dictionary, memo: Dictionary) -> int:
	if memo.has(signal_name):
		return memo[signal_name]
	var deepest: int = 0
	for next: StringName in edges.get(signal_name, []):
		deepest = maxi(deepest, _depth(next, edges, memo))
	memo[signal_name] = deepest + 1
	return deepest + 1
