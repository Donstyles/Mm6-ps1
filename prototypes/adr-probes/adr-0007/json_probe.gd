# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func show(label: String, v: Variant) -> void:
	print("%-34s -> %s  type=%s" % [label, var_to_str(v).replace("\n", " "), type_string(typeof(v))])
func _initialize() -> void:
	print("== types")
	for t in ["3", "3.0", "3.5", "-0", "1e2", "[1, 2.0]", "{\"a\": 3}"]:
		var v: Variant = JSON.parse_string(t)
		show(t, v)
		if v is Array:
			for e in v: show("   elem", e)
		if v is Dictionary:
			for k in v: show("   val", v[k])
	print("== big whole numbers")
	for t in ["9007199254740992", "9007199254740993", "9007199254740994", "-9007199254740993", "18446744073709551616", "1e400", "123456789012345678901234567890"]:
		var v: Variant = JSON.parse_string(t)
		var s := "%.1f" % v if v is float else str(v)
		print("%-34s -> %s type=%s  int()=%d  ==floor:%s" % [t, s, type_string(typeof(v)), int(v) if v is float or v is int else 0, (v == floor(v)) if v is float else "n/a"])
	print("== instance parse: dup key, trailing comma, comments, other syntax")
	var cases := {
		"dup key": "{\"a\": 1, \"a\": 2}",
		"trailing comma array": "[1, 2,]",
		"trailing comma obj": "{\"a\": 1,}",
		"line comment": "{\"a\": 1 // c\n}",
		"block comment": "{/* c */ \"a\": 1}",
		"hash comment": "# c\n{\"a\": 1}",
		"single quotes": "{'a': 1}",
		"NaN": "[NaN]",
		"Infinity": "[Infinity]",
		"leading zero": "[01]",
		"plus sign": "[+1]",
		"dot five": "[.5]",
		"one dot": "[1.]",
		"hex": "[0x10]",
		"unquoted key": "{a: 1}",
		"empty": "",
		"two values": "{} {}",
		"control char in string": "[\"a\tb\"]",
		"bad escape": "[\"\\q\"]",
		"unicode escape": "[\"\\u00e9\"]",
		"bom": "\ufeff{\"a\": 1}",
	}
	for k in cases:
		var j := JSON.new()
		var err := j.parse(cases[k])
		print("%-24s err=%d line=%d msg='%s' data=%s" % [k, err, j.get_error_line(), j.get_error_message(), var_to_str(j.data).replace("\n", " ")])
	print("== error line in a multi-line file")
	var text := "{\n  \"schema\": 1,\n  \"rows\": [\n    {\"id\": \"a\", \"n\": 3},\n    {\"id\": \"b\" \"n\": 4}\n  ]\n}\n"
	var j2 := JSON.new()
	var e2 := j2.parse(text)
	print("err=%d line=%d msg='%s'" % [e2, j2.get_error_line(), j2.get_error_message()])
	var text3 := "{\n  \"a\": 1,\n  \"b\": [1, 2,\n  ]\n}\n"
	var j3 := JSON.new()
	print("trailing comma at line 3/4: err=%d line=%d msg='%s'" % [j3.parse(text3), j3.get_error_line(), j3.get_error_message()])
	print("parse_string on bad text -> %s" % [JSON.parse_string("[1,")])
	print("== keep_text / get_parsed_text")
	var j4 := JSON.new()
	j4.parse("[3, 3.0]", true)
	print("parsed text: %s" % j4.get_parsed_text())
	print("== dictionary key order")
	var dd: Dictionary = JSON.parse_string("{\"z\": 1, \"a\": 2, \"m\": 3}")
	print(dd.keys())
	quit()
