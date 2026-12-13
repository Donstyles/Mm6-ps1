## One casting figure's shade patch for `MoverFeet.write` (ADR-0002 Key Interfaces, "The shade
## patch and the skirt"; period-rendering lead ruling 3: made here in `src/render/`, and ADR-0014's
## Figures fills it). A plain record: its fields are ADR-0002's rows 0 and 1, in world metres.
## Figures may keep one per figure and refill it each frame, so its F6 step allocates nothing.
##
## Example:
## [codeblock]
## var patch: FeetPatch = FeetPatch.new()
## patch.centre = feet_at            # row 0 x, y, z
## patch.facing = Vector2(0.0, 1.0)  # row 1 x, z: the figure's facing on the ground
## patch.half_along = 0.5            # row 0 w
## patch.half_across = 0.35          # row 1 z
## patch.strength = 0.85             # row 1 w; 0 draws nothing
## [/codeblock]
class_name FeetPatch
extends RefCounted

## The feet, in world space.
var centre: Vector3
## The figure's facing on the ground, as world (x, z).
var facing: Vector2
## The patch's half size along the facing.
var half_along: float
## The patch's half size across the facing.
var half_across: float
## How dark the patch draws; 0 draws nothing.
var strength: float
