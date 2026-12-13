## The root of a place's layout scene, `assets/places/<place_name>/layout.tscn` (ADR-0001
## Decision 2 and Key Interfaces). It holds the place's name, seed and knobs; its marks and lines
## are nodes under it, owned by it, so they are saved with the scene.
##
## **The preview.** In the editor the root shows the place's baked cells under its marks. Each
## preview node is added by `add_preview()` as an internal child with no `owner`, so a pack of the
## scene never holds it and the layout file never changes because of it. Loading the baked cells
## and the two buttons' work are place pipeline stories 016 (Bake this place) and 019 (Apply
## marks); until then the buttons only say so.
##
## Example: `root.add_preview(cell_scene.instantiate())`.
@tool
class_name PlaceLayoutRoot
extends Node3D

## The place's name: one path segment, without `/` or `#`, never `game` (ADR-0001 Decision 9).
@export var place_name: StringName = &""
## The place's seed, which `PlaceBuilder.seed_for` keys every name with.
@export var place_seed: int = 0
## The place's numbers a person may want to change.
@export var knobs: Array[PlaceKnob] = []
## True to show the baked cells under the marks in the editor; false clears them.
@export var show_preview: bool = true:
	set(value):
		show_preview = value
		if not value:
			clear_preview()
## Bakes this place in a separate headless process and reloads the preview (story 016).
@export_tool_button("Bake this place") var bake_action: Callable = bake_place
## Writes the game's marking-mode marks into this open layout (story 019).
@export_tool_button("Apply marks") var apply_action: Callable = apply_marks

var _preview: Array[Node] = []


## Adds `node` under the root as a preview: an internal child with no owner, never packed.
func add_preview(node: Node) -> void:
	add_child(node, false, Node.INTERNAL_MODE_BACK)
	node.owner = null
	_preview.append(node)


## Returns the preview nodes now under the root, in the order they were added.
func preview_nodes() -> Array[Node]:
	var live: Array[Node] = []
	for node: Node in _preview:
		if is_instance_valid(node):
			live.append(node)
	return live


## Frees every preview node.
func clear_preview() -> void:
	for node: Node in _preview:
		if is_instance_valid(node):
			if node.get_parent() == self:
				remove_child(node)
			node.free()
	_preview.clear()


## The "Bake this place" button. Not built yet: place pipeline story 016 runs the bake here.
func bake_place() -> void:
	push_warning("PlaceLayoutRoot: 'Bake this place' is built in place pipeline story 016")


## The "Apply marks" button. Not built yet: place pipeline story 019 writes the marks here.
func apply_marks() -> void:
	push_warning("PlaceLayoutRoot: 'Apply marks' is built in place pipeline story 019")
