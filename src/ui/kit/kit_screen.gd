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

## The node formula 9's arrival moves (ADR-0011 Decision 6 step 4): a sheet's content, so its
## ground stays in place to the canvas edges (rule 42). Empty: the whole screen settles.
@export var arrival_path: NodePath = ^""

var _reason_line: KitReasonLine = null
var _reason_line_sought: bool = false


## Before `add_child`: hands `parts` to the root and to every piece below it. A screen's own
## `setup(parts, ...ports)` calls this first.
func setup_pieces(parts: KitParts) -> void:
	setup_piece(parts)
	_setup_below(self, parts)


## The screen's reason line (rule 8): its first `KitReasonLine` in tree order, found once; null
## when the screen has none.
func reason_line() -> KitReasonLine:
	if not _reason_line_sought or not is_instance_valid(_reason_line):
		_reason_line_sought = true
		_reason_line = _first_reason_line(self)
	return _reason_line


## The node the kit's arrival offsets (`arrival_path`), or the root when the path is empty or
## names no Control.
func arrival_content() -> Control:
	if arrival_path.is_empty():
		return self
	var content: Control = get_node_or_null(arrival_path) as Control
	return content if content != null else self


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


func _first_reason_line(node: Node) -> KitReasonLine:
	for child: Node in node.get_children():
		var line: KitReasonLine = child as KitReasonLine
		if line != null:
			return line
		var below: KitReasonLine = _first_reason_line(child)
		if below != null:
			return below
	return null
