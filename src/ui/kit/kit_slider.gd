## Rule 6's slider: a step from 0 to `top_step`; left and right move it one step and stop at its
## ends, and focus does not move (rule 12). Here only as far as navigation needs (story 008). Drawn
## from the choice's look rows until the slider has rows of its own. The value belongs to its
## owner: the screen reads `step()` and hands it on; the kit never writes game state.
@tool
class_name KitSlider
extends KitChoice

## The highest step; the lowest is 0.
@export var top_step: int = 10

var _step: int = 0


## The kind's name, a row of rule 6's table.
func piece_kind() -> StringName:
	return &"slider"


## The step it shows.
func step() -> int:
	return _step


## Shows `value`, held to 0 and `top_step`.
func set_step(value: int) -> void:
	var held: int = clampi(value, 0, maxi(0, top_step))
	if held == _step:
		return
	_step = held
	queue_redraw()


## Left or right: one step, stopping at the ends. Unavailable, the step is taken and nothing
## changes (rule 8).
func side_step(delta: int) -> bool:
	if not is_unavailable():
		set_step(_step + delta)
	return true


## What the accessibility update sends, with the step.
func access_fill(state: PieceState) -> void:
	super.access_fill(state)
	state.value = str(_step)


func _look_kind() -> StringName:
	return &"choice"
