# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var listed: Array = [1, 2, 4]
	var v: Variant = JSON.parse_string("4")
	print("value from JSON: %s type=%s" % [v, type_string(typeof(v))])
	print("listed.has(v)=%s  v in listed=%s  find=%d" % [listed.has(v), v in listed, listed.find(v)])
	var eq := false
	for x in listed:
		if x == v: eq = true
	print("== element by element: %s" % eq)
	var d := {4: "four"}
	print("dict.has(4.0)=%s" % d.has(v))
	# the chosen rule: all listed ints -> whole-number rule then compare as int
	for t in ["4", "4.0", "3", "4.5", "\"4\"", "true"]:
		print("  msaa %s -> %s" % [t, one_of_check(JSON.parse_string(t), listed)])
	var words: Array[StringName] = [&"c", &"d"]
	print("Array[StringName].has(String 'c') = %s" % words.has("c"))
	var mixed: Array = [0.5, "x"]
	print("mixed == check 0.5: %s" % one_of_check(JSON.parse_string("0.5"), mixed))
	print("== row key by number: dictionary of seen keys")
	var seen := {}
	seen[JSON.parse_string("3")] = true
	print("seen.has(3)=%s seen.has(3.0)=%s" % [seen.has(3), seen.has(3.0)])
	quit()
func one_of_check(value: Variant, listed: Array) -> String:
	var all_int := true
	for x in listed:
		if typeof(x) != TYPE_INT: all_int = false
	if all_int:
		if typeof(value) != TYPE_FLOAT or not is_finite(value) or value != floor(value): return "refused (not a whole number)"
		var n := int(value)
		for x in listed:
			if x == n: return "accepted as int %d" % n
		return "refused (not listed)"
	for x in listed:
		if typeof(x) == typeof(value) and x == value: return "accepted"
	return "refused"
