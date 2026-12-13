## One casting figure's skirt for `MoverFeet.write` (ADR-0002 Key Interfaces, "The shade patch and
## the skirt"; ADR-0014 Decision 8; period-rendering lead ruling 3: made here in `src/render/`, and
## ADR-0014's Figures fills it). A plain record: its fields are ADR-0002's rows 2 and 3, in world
## metres. Figures may keep one per figure and refill it each frame, so its F6 step allocates
## nothing.
##
## Example:
## [codeblock]
## var skirt: FeetSkirt = FeetSkirt.new()
## skirt.centre = shadow_middle      # row 2 x, y, z
## skirt.axis = Vector2(1.0, 0.0)    # row 3 x, y: the long axis on the ground, as world (x, z)
## skirt.half_along = 0.65           # row 3 z
## skirt.half_across = 0.5           # row 3 w
## skirt.strength = 0.5              # row 2 w; 0 draws nothing
## [/codeblock]
class_name FeetSkirt
extends RefCounted

## The skirt's centre, in world space.
var centre: Vector3
## The skirt's long axis on the ground, as world (x, z).
var axis: Vector2
## The skirt's half size along its axis.
var half_along: float
## The skirt's half size across its axis.
var half_across: float
## How dark the skirt draws; 0 draws nothing.
var strength: float
