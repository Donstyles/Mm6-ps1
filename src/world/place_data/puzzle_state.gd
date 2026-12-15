## One finite variable of a puzzle (place pipeline story 052 lead ruling 2): its name, unique within
## the puzzle, and its values, distinct names; the first is the value it starts at.
##
## Example: `state.name = "gate"; state.values = PackedStringArray(["shut", "open"])`.
class_name PuzzleState
extends Resource

## The variable's name.
@export var name: String = ""
## Its values in the script's order; `values[0]` is the start value.
@export var values: PackedStringArray = PackedStringArray()
