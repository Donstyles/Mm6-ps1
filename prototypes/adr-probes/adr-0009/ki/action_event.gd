# PROTOTYPE - NOT FOR PRODUCTION
## One button event of this frame. Owned by InputSystem and refilled each frame: copy, never keep.
class_name ActionEvent extends RefCounted
enum Kind { PRESSED = 0, RELEASED = 1, CANCELLED = 2 }
enum Dir { NONE = 0, UP = 1, DOWN = 2, LEFT = 3, RIGHT = 4 }
var action: StringName
var kind: ActionEvent.Kind
## interface_time() of the frame that delivered it (end of that frame): one stamp per frame.
var stamp: float
## Arrival order inside the frame, from 0. Finer than the stamp.
var order: int
var device: InputCode.DeviceKind
## Pad index for a pad input, -1 otherwise.
var pad: int
## navigate only: the direction, and false on the first fire of a hold (rule 12).
var dir: ActionEvent.Dir
var repeat: bool
