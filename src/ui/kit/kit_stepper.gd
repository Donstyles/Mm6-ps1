## Rule 6's stepper: one of a few values, shown as words; left and right change it and wrap round
## its values, and focus does not move (rule 12). Here only as far as navigation needs (story 008).
## Drawn from the choice's look rows until the stepper has rows of its own. The value belongs to
## its owner: the screen reads `value_index()` and hands it on; the kit never writes game state.
@tool
class_name KitStepper
extends KitChoice

## The values' `Text` keys, in order.
@export var value_keys: Array[StringName] = []

var _index: int = 0


## The kind's name, a row of rule 6's table.
func piece_kind() -> StringName:
	return &"stepper"


## The value shown, an index into `value_keys`.
func value_index() -> int:
	return _index


## Shows the value at `index`, held to the values.
func set_value_index(index: int) -> void:
	var held: int = clampi(index, 0, maxi(0, value_keys.size() - 1))
	if held == _index:
		return
	_index = held
	_reset_lettering()
	queue_redraw()


## Left or right: the next value, wrapping round. Unavailable, the step is taken and nothing
## changes (rule 8).
func side_step(delta: int) -> bool:
	if value_keys.is_empty() or is_unavailable():
		return true
	set_value_index(posmod(_index + delta, value_keys.size()))
	return true


## What the accessibility update sends, with the value's words.
func access_fill(state: PieceState) -> void:
	super.access_fill(state)
	state.value = _value_words()


func _look_kind() -> StringName:
	return &"choice"


func _words() -> String:
	return _value_words() if not value_keys.is_empty() else super._words()


func _value_words() -> String:
	if value_keys.is_empty():
		return ""
	return _text_of(value_keys[clampi(_index, 0, value_keys.size() - 1)])
