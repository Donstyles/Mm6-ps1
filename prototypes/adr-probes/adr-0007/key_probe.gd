# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var d := {&"a": 1}
	print("StringName-keyed dict has String 'a': %s" % d.has("a"))
	var e := {"a": 1}
	print("String-keyed dict has StringName &'a': %s" % e.has(&"a"))
	print("&'a' == 'a': %s" % (&"a" == "a"))
	quit()
