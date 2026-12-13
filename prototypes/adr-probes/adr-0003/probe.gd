# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init() -> void:
	var i: int = 9007199254740991
	var f: float = 9007199254740991.0
	print("stringify int: ", JSON.stringify(i))
	print("stringify int full_precision: ", JSON.stringify(i, "", true, true))
	print("stringify float: ", JSON.stringify(f))
	print("stringify float full_precision: ", JSON.stringify(f, "", true, true))
	print("stringify dict int: ", JSON.stringify({"s": i}))
	var p = JSON.parse_string("9007199254740991")
	print("parse_string: ", type_string(typeof(p)), " ", p, " int()=", int(p), " eq=", int(p) == i)
	var p2 = JSON.parse_string("{\"s\": 9007199254740991}")
	print("parse_string in dict: ", type_string(typeof(p2["s"])), " str=", var_to_str(p2["s"]))
	var j := JSON.new()
	var err := j.parse("9007199254740991")
	print("JSON.parse: err=", err, " ", type_string(typeof(j.data)), " ", var_to_str(j.data))
	print("restringify parsed: ", JSON.stringify(p))
	print("restringify parsed full: ", JSON.stringify(p, "", true, true))
	var q = JSON.parse_string("9007199254740993")
	print("2^53+1 parsed as int(): ", int(q))
	var r = JSON.parse_string("1.0")
	print("1.0 parsed: ", type_string(typeof(r)), " ", JSON.stringify(r))
	var e = JSON.parse_string("1e3")
	print("1e3 parsed: ", type_string(typeof(e)), " ", JSON.stringify(e))
	print("var_to_str int: ", var_to_str(i), " str(int): ", str(i))
	quit()
