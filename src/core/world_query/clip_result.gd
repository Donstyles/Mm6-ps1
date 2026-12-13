## One `MoverRegistry.clip_move` answer (ADR-0010 Decision 8, Key Interfaces): caller-owned and
## reused, every field typed, written whole by each call.
##
## The body moves `motion * fraction` and then `slid_motion`: the first stops it where its circle
## touches another body's, the second is the rest of the motion projected once on the touched
## circle's tangent. Nothing touched: `fraction` 1, `slid_motion` zero, `touched` null.
##
## Usage:
## [codeblock]
## var clip: ClipResult = ClipResult.new()  # held by the caller and reused
## registry.clip_move(id, feet, motion, ignore, 0.0, clip)
## feet += motion * clip.fraction + clip.slid_motion
## [/codeblock]
class_name ClipResult
extends RefCounted

## How much of the motion is made before the first touch, 0 to 1.
var fraction: float = 1.0
## The rest of the motion after the touch, projected on the touched circle's tangent (its height
## part kept); zero when nothing was touched. Not tested again: the walker's next piece does that.
var slid_motion: Vector3 = Vector3.ZERO
## The body touched first (ties by bearer order); null when nothing was touched. The registry's
## own id instance: compare it with `equals()`.
var touched: BearerId = null


## Sets the answer for a move that touched nothing.
func set_whole() -> void:
	fraction = 1.0
	slid_motion = Vector3.ZERO
	touched = null
