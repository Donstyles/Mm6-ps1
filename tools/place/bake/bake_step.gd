## One step of a place's bake (ADR-0001 Decision 6). A step has a name from `PlaceBake.ORDER`,
## the keys it reads, the keys it writes, and `run(context)`. It reads only through
## `BakeContext.read`, which refuses a key the step did not list or no earlier step wrote, so a
## step cannot see a later step's output; `PlaceBake.check_order` refuses a list where it could.
##
## A later story adds a step as a new `BakeStep` in `PlaceBakeSteps` and one line in
## `PlaceBake.steps()`.
##
## Example: `class StepWeld extends BakeStep: func step_name() -> StringName: return &"weld"`.
class_name BakeStep
extends RefCounted


## Returns the step's name, one of `PlaceBake.ORDER`. Override it.
func step_name() -> StringName:
	return &""


## Returns the keys the step reads, each written by an earlier step. Override it.
func inputs() -> Array[StringName]:
	return [] as Array[StringName]


## Returns the keys the step writes. Override it.
func outputs() -> Array[StringName]:
	return [] as Array[StringName]


## Does the step's work: reads through `context.read`, writes through `context.write`, and adds
## its faults, warnings and lines to `context.report`. Override it.
func run(_context: BakeContext) -> void:
	pass
