## What rule 20 announces when the stack or a phase changes. Made per change, never per frame.
class_name ModeChange
extends RefCounted

## What happened to the stack.
enum Kind { ENTERED, LEFT, REPLACED, BASE_REPLACED, PHASE_CHANGED }

## The kind of change.
var kind: ModeChange.Kind
## The mode that came on top, or `&""`.
var mode_entered: StringName
## The mode that went, or `&""`.
var mode_left: StringName
## The overlays closed from outside, top down.
var closed: Array[StringName] = []
