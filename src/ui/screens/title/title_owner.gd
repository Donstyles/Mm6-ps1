## System 35's stand-in owner of the title screen (title-screen story 002; ADR-0011 Decision 6;
## ADR-0005 Decision 9 stage 10 (f)). App builds it at Boot stage 10, after the kit, and hands it
## only the kit's parts, the kit's `Screens` to define with, its own `ModeAsker` and Game flow's
## `GameQuit` for the "Quit" entry (story 005; ADR-0005 amendment 2026-12-13); it is not handed
## `ModeChoices` (Title is not Game flow's). It instantiates the title once, calls the root's
## `setup(parts, quit)` before any `add_child`, and keeps the `ScreenHandle`. Game flow itself enters
## Title from Boot, so at Milestone 1 the owner never asks for the mode: the kit shows the sheet
## from the recorded `mode_changed`. Replaced by system 35's owner when its GDD is written.
##
## Example:
## [codeblock]
## var owner: TitleOwner = TitleOwner.new()
## if owner.build(kit.parts(), kit.screens(), ModeAsker.new(&"title"), game_flow.game_quit()):
##     services.built.append(owner)
## [/codeblock]
class_name TitleOwner
extends RefCounted

## The title's scene; its root is a `TitleScreen`.
const SCENE: PackedScene = preload("res://src/ui/screens/title/title_screen.tscn")
## The title's screen id.
const SCREEN_ID: StringName = &"title"

var _handle: ScreenHandle = null
var _builds: int = 0


## Boot stage 10 (f): builds the title once, hands `quit` to its root only, and defines it with
## `asker`. True when the kit took it;
## refused (the kit logs why), the root is freed and the owner holds no handle. A second call does
## nothing and returns whether the first was taken.
func build(parts: KitParts, screens: Screens, asker: ModeAsker, quit: GameQuit) -> bool:
	if _builds > 0:
		return _handle != null
	if parts == null or screens == null or asker == null or quit == null:
		return false
	var root: TitleScreen = SCENE.instantiate() as TitleScreen
	_builds += 1
	if root == null:
		if parts.logger != null:
			parts.logger.fault(&"title", "the title scene's root is not a TitleScreen")
		return false
	root.setup(parts, quit)
	_handle = screens.define(TitleScreen.definition(), root, asker)
	if _handle == null:
		root.free()
		return false
	return true


## The title's handle, or null before `build` or when refused.
func handle() -> ScreenHandle:
	return _handle


## How many times the title was instantiated: 1 after `build`, ever.
func builds() -> int:
	return _builds


## Drops the handle; the kit frees the root. Safe to call twice.
func teardown() -> void:
	_handle = null
