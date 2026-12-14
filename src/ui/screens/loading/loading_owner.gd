## Game flow's stand-in owner of the Loading sheet (interface kit story 044; ADR-0011 Decision 6;
## ADR-0005 Decision 9 stage 10 (f)). App builds it at Boot stage 10, after the title's owner, and
## hands it only the kit's parts, the kit's `Screens` to define with and its own `ModeAsker`. It is
## wired to no signal. It instantiates the sheet once, calls the root's `setup(parts)` before any
## `add_child`, and keeps the `ScreenHandle`. Game flow enters Loading itself (from Boot, and from
## every place it starts a load), so the owner never asks for the mode: the kit shows the sheet from
## the recorded `mode_changed`. Replaced by system 35's owner when its GDD is written.
##
## Example:
## [codeblock]
## var owner: LoadingOwner = LoadingOwner.new()
## if owner.build(kit.parts(), kit.screens(), ModeAsker.new(&"loading")):
##     services.built.append(owner)
## [/codeblock]
class_name LoadingOwner
extends RefCounted

## The sheet's scene; its root is a `LoadingScreen`.
const SCENE: PackedScene = preload("res://src/ui/screens/loading/loading_screen.tscn")
## The sheet's screen id.
const SCREEN_ID: StringName = LoadingScreen.SCREEN_ID

var _handle: ScreenHandle = null
var _builds: int = 0


## Boot stage 10 (f): builds the sheet once and defines it with `asker`. True when the kit took it;
## refused (the kit logs why), the root is freed and the owner holds no handle. A second call does
## nothing and returns whether the first was taken.
func build(parts: KitParts, screens: Screens, asker: ModeAsker) -> bool:
	if _builds > 0:
		return _handle != null
	if parts == null or screens == null or asker == null:
		return false
	var root: LoadingScreen = SCENE.instantiate() as LoadingScreen
	_builds += 1
	if root == null:
		if parts.logger != null:
			parts.logger.fault(&"loading", "the loading scene's root is not a LoadingScreen")
		return false
	root.setup(parts)
	_handle = screens.define(LoadingScreen.definition(), root, asker)
	if _handle == null:
		root.free()
		return false
	return true


## Every text key the sheet shows, for Boot stage 10's `Text.check_keys`; empty before `build` or
## when refused.
func text_keys() -> Array[StringName]:
	var none: Array[StringName] = []
	if _handle == null or _handle.root() == null:
		return none
	return (_handle.root() as LoadingScreen).text_keys()


## The sheet's handle, or null before `build` or when refused.
func handle() -> ScreenHandle:
	return _handle


## How many times the sheet was instantiated: 1 after `build`, ever.
func builds() -> int:
	return _builds


## Drops the handle; the kit frees the root. Safe to call twice.
func teardown() -> void:
	_handle = null
