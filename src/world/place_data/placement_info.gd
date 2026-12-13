## One thing placed by hand in a layout, snapped to the ground by the bake (ADR-0001 Decisions 3
## and 9). ADR-0001's Key Interfaces call it `Placement`; it is `PlacementInfo` because a global
## class `Placement` hides the sound module's enum `SoundKinds.Placement` and breaks its parse.
##
## Example: ADR-0008 finds a place's way in by `placement.arrival` with no cell loaded.
class_name PlacementInfo
extends Resource

## The placement's id.
@export var id: String = ""
## Its kind.
@export var kind: StringName = &""
## Its snapped position and facing.
@export var transform: Transform3D = Transform3D.IDENTITY
## Its kind's own settings, plain values only.
@export var data: Dictionary = {}
## True for kind `&"arrival"`.
@export var arrival: bool = false
