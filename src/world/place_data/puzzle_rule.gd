## One rule of a puzzle (place pipeline story 052 lead ruling 2): when trigger `element`'s part
## arrives at `pose`, and every condition holds, the rule sets its variables and moves its parts.
## Each list keeps its keys sorted (lead ruling 4).
##
## Example: a lever pulled `on` while `gate` is `shut` sets `gate` to `open` and moves the gate's
## part to its pose `open`.
class_name PuzzleRule
extends Resource

## The trigger's part id: a plate, lever or counterweight among the puzzle's elements.
@export var element: String = ""
## The pose its part arrives at (a plate's `down` or `rest`, a lever's `on` or `rest`).
@export var pose: String = ""
## The rule's `if`: variable to value, all must hold; empty when the rule has none.
@export var conditions: Array[PuzzleSetting] = []
## The rule's `set`: variable to the value it takes.
@export var sets: Array[PuzzleSetting] = []
## The rule's `move`: part id to the pose it is driven to.
@export var moves: Array[PuzzleSetting] = []
