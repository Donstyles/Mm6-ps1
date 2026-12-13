## The fixed order of the blended surfaces (ADR-0002 Decision 10), in one place: water, then falls,
## then mist, then a place's glows, then all fight cards. A blended surface's material takes its
## `render_priority` from here and never from a literal: the engine draws a lower priority first,
## before its own distance sort, so where they overlap on one line from the eye they draw in this
## order whatever their depths. Mist is drawn by `spatial_env_fall` (ADR-0002 Decision 5's table gives
## falls and mist one shader) and has its own value. Every fight card shares `FIGHT_CARD`, inside which
## the engine sorts them back to front (story 022). Opaque surfaces keep the engine's 0.
## A static table: no state, safe from any thread.
##
## Example:
## [codeblock]
## var material: ShaderMaterial = ShaderMaterial.new()
## material.shader = load("res://src/render/shaders/spatial_env_fall.gdshader")
## material.render_priority = RenderPriorities.of(&"mist")   # or RenderPriorities.MIST
## [/codeblock]
class_name RenderPriorities
extends RefCounted

## The opaque surfaces' priority (the engine's default), and what `of` answers for a kind it does
## not know: such a surface is not one of Decision 10's blended kinds.
const OPAQUE: int = 0
## Still water (`spatial_env_water`): drawn first of the blended surfaces.
const WATER: int = 1
## Falling water (`spatial_env_fall`).
const FALL: int = 2
## Mist (`spatial_env_fall` with its own material).
const MIST: int = 3
## A place's glow cards (`spatial_fx_glow`).
const GLOW: int = 4
## Every fight card, added and see-through alike (story 022).
const FIGHT_CARD: int = 5
## Decision 10's kinds, in the order they draw.
const ORDER: Array[StringName] = [&"water", &"fall", &"mist", &"glow", &"fight_card"]

const _BY_KIND: Dictionary = {
	&"water": WATER,
	&"fall": FALL,
	&"mist": MIST,
	&"glow": GLOW,
	&"fight_card": FIGHT_CARD,
}


## The `render_priority` of a blended surface of `kind` (one of `ORDER`); `OPAQUE` for any other.
static func of(kind: StringName) -> int:
	return _BY_KIND.get(kind, OPAQUE)
