## A puzzle a place script declared (place pipeline story 052; ADR-0001 amendment 2026-12-14 (c)),
## as the manifest keeps it: its placed id, its elements, its finite states, its rules over trigger
## events and pose effects, and its goal. Every field is typed; no map is kept, and every list of
## settings has its keys sorted, so the encoding is the same on every bake. Its runtime state is
## saved elsewhere (story 055).
##
## Example: `var first: PuzzleInfo = manifest.puzzles[0]; var start: String = first.states[0].values[0]`.
class_name PuzzleInfo
extends Resource

## The puzzle's placed id, `<place_name>/puzzle/<name>`, of kind `puzzle` in `ids.txt`.
@export var id: String = ""
## The ids of the marks and parts it is made of, in the script's order.
@export var elements: PackedStringArray = PackedStringArray()
## Its variables, in the script's order.
@export var states: Array[PuzzleState] = []
## Its rules, in the script's order.
@export var rules: Array[PuzzleRule] = []
## Its goal: variable to value, all must hold.
@export var goal: Array[PuzzleSetting] = []
