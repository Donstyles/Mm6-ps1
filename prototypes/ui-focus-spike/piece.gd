# PROTOTYPE - NOT FOR PRODUCTION
# A kit piece stand-in: a Control that draws itself and its own focus mark (the "brass hand").
class_name KitPiece
extends Control

enum Kind { CHOICE, KEY, TOGGLE, ROW }

var kind: Kind = Kind.CHOICE
var words: String = ""
var unavailable: bool = false
var checked: bool = false
## True while OUR focus is on this piece. Way (a) sets it from engine focus.
var marked: bool = false:
	set(v):
		if marked != v:
			marked = v
			queue_redraw()
## Counters read by the tests.
var acc_updates: int = 0
var acts: int = 0
var engine_focus_enters: int = 0
var engine_focus_exits: int = 0
var mouse_enters: int = 0


func _init(p_words: String = "", p_kind: Kind = Kind.CHOICE) -> void:
	words = p_words
	kind = p_kind
	accessibility_name = p_words
	focus_entered.connect(func() -> void: engine_focus_enters += 1)
	focus_exited.connect(func() -> void: engine_focus_exits += 1)
	mouse_entered.connect(func() -> void: mouse_enters += 1)


func set_unavailable(v: bool) -> void:
	unavailable = v
	queue_redraw()
	queue_accessibility_update()


func set_checked(v: bool) -> void:
	checked = v
	queue_redraw()
	queue_accessibility_update()


## The role, name, value and state a screen reader is given (all ways).
func _notification(what: int) -> void:
	if what == NOTIFICATION_ACCESSIBILITY_UPDATE:
		acc_updates += 1
		var e: RID = get_accessibility_element()
		if not e.is_valid():
			return
		match kind:
			Kind.TOGGLE:
				AccessibilityServer.update_set_role(e, AccessibilityServer.ROLE_CHECK_BOX)
				AccessibilityServer.update_set_checked(e, checked)
			Kind.ROW:
				AccessibilityServer.update_set_role(e, AccessibilityServer.ROLE_LIST_BOX_OPTION)
			_:
				AccessibilityServer.update_set_role(e, AccessibilityServer.ROLE_BUTTON)
		AccessibilityServer.update_set_name(e, words)
		AccessibilityServer.update_set_flag(e, AccessibilityServer.FLAG_DISABLED, unavailable)
		if unavailable:
			AccessibilityServer.update_set_description(e, "Unavailable: " + words + " cannot be used now")
		AccessibilityServer.update_add_action(e, AccessibilityServer.ACTION_CLICK, _on_reader_click)


func _on_reader_click(_data: Variant) -> void:
	acts += 1


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(0.93, 0.89, 0.78) if not unavailable else Color(0.8, 0.78, 0.72))
	draw_rect(r, Color(0.3, 0.2, 0.1), false, 2.0)
	var f: Font = ThemeDB.fallback_font
	var col := Color(0.1, 0.08, 0.05) if not marked else Color(0.6, 0.1, 0.1)
	var t := words + (" [x]" if kind == Kind.TOGGLE and checked else "")
	draw_string(f, Vector2(28, size.y * 0.5 + 6), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col)
	if unavailable:
		draw_line(Vector2(24, size.y * 0.5), Vector2(size.x - 8, size.y * 0.5), Color(0.2, 0.2, 0.2), 2.0)
	if marked:
		# The brass hand: a pure yellow triangle at the left, so a screenshot can count it.
		draw_colored_polygon(PackedVector2Array([Vector2(4, 6), Vector2(20, size.y * 0.5), Vector2(4, size.y - 6)]), Color(1, 1, 0))
