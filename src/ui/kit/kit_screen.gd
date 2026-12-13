## Every screen's root (ADR-0011 Decision 6 and Key Interfaces). The owner builds it once at Boot
## stage 10, hands it its parts and ports, and lends it to the kit through `Screens.define`. The kit
## adds it under `Screens` when its mode comes on top and removes it, kept, when its mode goes; it
## calls the three hooks below from its `f2_input` step only. A screen emits no signal.
##
## Example:
## [codeblock]
## var root: TitleScreen = TITLE_SCENE.instantiate() as TitleScreen
## root.setup_pieces(parts)
## var handle: ScreenHandle = kit.screens().define(def, root, asker)
## [/codeblock]
@tool
class_name KitScreen
extends KitPiece


## Before `add_child`: hands `parts` to the root and to every piece below it. A screen's own
## `setup(parts, ...ports)` calls this first.
func setup_pieces(parts: KitParts) -> void:
	setup_piece(parts)
	_setup_below(self, parts)


## The kit has added the root under `Screens`, laid it out and opened its focus layer.
func _opened() -> void:
	pass


## The kit has removed the root; `from_outside` is true when neither its owner nor `back` closed it.
func _closed(_from_outside: bool) -> void:
	pass


## This frame's one act (`confirm`, `back` or `secondary`) on `piece`, the piece with focus (null
## with none). Returns true when the screen used it; false lets the kit apply rule 16's default.
func _act(_action: StringName, _piece: KitPiece, _event: ActionEvent) -> bool:
	return false


func _setup_below(node: Node, parts: KitParts) -> void:
	for child: Node in node.get_children():
		var piece: KitPiece = child as KitPiece
		if piece != null:
			piece.setup_piece(parts)
		_setup_below(child, parts)
