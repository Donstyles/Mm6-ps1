## A puzzle as a place script declares it (place pipeline story 052 lead rulings 1 and 2):
## `builder.puzzle(id)` answers one, and its calls chain, each returning the declaration. It keeps
## what the script gave, deep copies of each map, and judges nothing; the bake's `puzzles` step
## (`PlacePuzzleCheck`) refuses a bad one and writes it as a `PuzzleInfo`, and the `ids` step counts
## its id present with kind `puzzle`.
##
## - `element(id)`: a mark's or part's placed id of the place.
## - `state(variable, values)`: a variable unique within the puzzle and its distinct values, the
##   first the start value.
## - `rule(when, then)`: `when` is `{"element": <trigger part id>, "pose": <pose name>}` with an
##   optional `"if": {variable: value}`; `then` is `{"set": {variable: value}, "move": {part id:
##   pose name}}`, either key optional but not both empty.
## - `goal(conditions)`: `{variable: value}`, all must hold; exactly one per puzzle.
##
## Example:
## ```
## builder.puzzle("crypt/puzzle/gate").element("crypt/lever/a").element("crypt/door/gate") \
##		.state("gate", ["shut", "open"]) \
##		.rule({"element": "crypt/lever/a", "pose": "on"}, {"set": {"gate": "open"}, "move": {"crypt/door/gate": "open"}}) \
##		.goal({"gate": "open"})
## ```
class_name PlacePuzzleDecl
extends RefCounted

## The kind a puzzle's id is listed with in `ids.txt`.
const KIND: StringName = &"puzzle"

## The puzzle's placed id, `<place_name>/puzzle/<name>`.
var id: String = ""
## The element ids, in call order, repeats kept (the bake refuses them).
var elements: PackedStringArray = PackedStringArray()
## The variables' names, in call order, repeats kept.
var state_names: PackedStringArray = PackedStringArray()
## Each variable's values as given, beside `state_names`.
var state_values: Array[Array] = []
## Each rule as given: `{"when": <when>, "then": <then>}`, deep copies, in call order.
var rules: Array[Dictionary] = []
## Each goal as given, deep copies, in call order (the bake asks for exactly one).
var goals: Array[Dictionary] = []


## A declaration of the puzzle with placed id `puzzle_id`.
func _init(puzzle_id: String) -> void:
	id = puzzle_id


## Adds the mark or part with placed id `element_id` to the puzzle's elements.
func element(element_id: String) -> PlacePuzzleDecl:
	elements.append(element_id)
	return self


## Declares variable `variable` with the finite `values`; the first is its start value.
func state(variable: String, values: Array) -> PlacePuzzleDecl:
	state_names.append(variable)
	state_values.append(values.duplicate(true))
	return self


## Adds the rule: when `when` happens, `then` follows.
func rule(when: Dictionary, then: Dictionary) -> PlacePuzzleDecl:
	rules.append({"when": when.duplicate(true), "then": then.duplicate(true)})
	return self


## Declares the goal: every variable of `conditions` holds its value.
func goal(conditions: Dictionary) -> PlacePuzzleDecl:
	goals.append(conditions.duplicate(true))
	return self
