## One name set to one value in a puzzle (place pipeline story 052 lead rulings 2 and 4): a
## condition of a rule's `if` or of the goal (`key` a variable, `value` one of its values), a rule's
## `set` (the same), or a rule's `move` (`key` a part id, `value` one of its poses). A map of them is
## written with its keys sorted, so the encoding is the same on every bake.
##
## Example: `setting.key = "gate"; setting.value = "open"`.
class_name PuzzleSetting
extends Resource

## The variable's name, or the part's id in a `move`.
@export var key: String = ""
## The value, or the pose's name in a `move`.
@export var value: String = ""
