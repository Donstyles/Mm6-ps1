# PROTOTYPE - NOT FOR PRODUCTION
# What the three ways share: the interface the runner drives, and the nearest-piece search (GDD formula 4, simplified).
class_name FocusWay
extends RefCounted

var screen: KitScreen
var vp: Viewport
var modal_open: bool = false
var remembered: Control = null
## Every act done, as "piece name" strings, for the tests.
var acted: Array[String] = []


func setup(p_screen: KitScreen) -> void:
	screen = p_screen
	vp = screen.get_viewport()


## Our one focus. Must be overridden.
func focused() -> Control:
	return null


func navigate(_dir: Vector2) -> void:
	pass


func confirm() -> void:
	var f := focused()
	if f != null:
		_act(f)


func pointer_moved(_pos: Vector2) -> void:
	pass


func pointer_button(_pos: Vector2, _pressed: bool) -> void:
	pass


func open_modal() -> void:
	pass


func close_modal() -> void:
	pass


## Called once a frame by the runner (F2 in the game): repairs focus when its piece went away.
func step() -> void:
	pass


## Is a text entry active (way c only)?
func typing() -> bool:
	return false


func _act(p: Control) -> void:
	if p is KitPiece:
		var k := p as KitPiece
		if k.unavailable:
			acted.append("refused:" + str(p.name))
			return
		k.acts += 1
		if k.kind == KitPiece.Kind.TOGGLE:
			k.set_checked(not k.checked)
	acted.append(str(p.name))


## The layer that takes input now: the modal's pieces when it is open, else the base screen's.
func layer_pieces() -> Array[Control]:
	var out: Array[Control] = []
	var src: Array[Control] = screen.modal_pieces if modal_open else screen.pieces
	for p in src:
		if is_instance_valid(p) and p.is_visible_in_tree():
			out.append(p)
	return out


## Nearest piece from `from` in direction `dir`, among `cands` (formula 4, simplified:
## the candidate must lie in the half-plane of dir; score = along + 2 * across).
static func nearest(from: Control, dir: Vector2, cands: Array[Control]) -> Control:
	var best: Control = null
	var best_score := INF
	var c0 := from.get_global_rect().get_center()
	for c in cands:
		if c == from:
			continue
		var d := c.get_global_rect().get_center() - c0
		var along := d.dot(dir)
		if along <= 1.0:
			continue
		var across: float = abs(d.dot(Vector2(-dir.y, dir.x)))
		var score: float = along + 2.0 * across
		if score < best_score:
			best_score = score
			best = c
	return best


## Rule 15: next in the same parent, else the one before, else the layer's first.
## Computed when the piece goes (before its siblings' indexes shift), with `gone` excluded.
static func successor(gone: Control, cands: Array[Control]) -> Control:
	var gone_parent := gone.get_parent()
	var gone_index := gone.get_index()
	cands = cands.filter(func(c: Control) -> bool: return c != gone)
	if gone_parent != null:
		var sibs: Array[Control] = []
		for c in cands:
			if c.get_parent() == gone_parent:
				sibs.append(c)
		for c in sibs:
			if c.get_index() > gone_index:
				return c
		for i in range(sibs.size() - 1, -1, -1):
			if sibs[i].get_index() < gone_index:
				return sibs[i]
	return cands[0] if not cands.is_empty() else null
