## The global haze shader values of ADR-0002 Decision 9 a place carries in its manifest, named
## after the look test's `env_haze` and renamed only with ADR-0002 (ADR-0001 Key Interfaces).
## Period rendering owns what the values mean; the bake copies them and the loader sets them.
##
## Example: `manifest.haze.reach` is the distance over which the haze builds.
class_name HazeFigures
extends Resource

## How far the haze reaches, in metres.
@export var reach: float = 0.0
## The shape of the haze's rise with distance.
@export var curve: float = 0.0
## The most haze anything takes, 0 to 1.
@export var most: float = 0.0
## The span of the tone the haze works over.
@export var tone_span: Vector2 = Vector2.ZERO
## The haze colour near the eye.
@export var near_colour: Color = Color(0, 0, 0, 0)
## The haze colour far from the eye.
@export var far_colour: Color = Color(0, 0, 0, 0)
