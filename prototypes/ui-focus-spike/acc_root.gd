# PROTOTYPE - NOT FOR PRODUCTION
# A kit screen root that tells AccessKit about OUR focus without engine focus (way b, acc "override" or "server").
class_name AccRoot
extends KitScreen

var acc_current: Control = null
var focused_queries := 0
var updates := 0
var set_focus_calls := 0
## "override": answer _get_focused_accessibility_element(). "server": also call update_set_focus in our update.
var how := "override"


func note_focus(p: Control) -> void:
	acc_current = p
	queue_accessibility_update()
	if p != null:
		p.queue_accessibility_update()


func _get_focused_accessibility_element() -> RID:
	focused_queries += 1
	if acc_current != null and is_instance_valid(acc_current):
		return acc_current.get_accessibility_element()
	return get_accessibility_element()


func _notification(what: int) -> void:
	if what == NOTIFICATION_ACCESSIBILITY_UPDATE:
		updates += 1
		if how == "server" and acc_current != null and is_instance_valid(acc_current):
			var e := acc_current.get_accessibility_element()
			if e.is_valid():
				AccessibilityServer.update_set_focus(e)
				set_focus_calls += 1
