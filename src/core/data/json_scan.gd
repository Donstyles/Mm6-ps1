## Finds what the engine's JSON parser lets through: a repeated key (the last wins) and a trailing
## comma. Run it only on text the parser accepted; it never logs, it returns (ADR-0007 Decision 3).
## Used by `src/core/data/` and `src/settings/`.
class_name JsonScan
extends RefCounted


## Returns one `{"line": int from 1, "what": &"repeated_key" or &"trailing_comma", "key": String}`
## per repeated key (the second and later uses) and per trailing comma (the comma's line, key "").
static func problems(text: String) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	# Each open container: {"object": bool, "keys": Dictionary, "expect_key": bool}.
	var stack: Array[Dictionary] = []
	var line: int = 1
	var comma_line: int = 0
	var i: int = 0
	var count: int = text.length()
	while i < count:
		var ch: String = text[i]
		if ch == "\n":
			line += 1
		elif ch == '"':
			var raw: String = ""
			i += 1
			while i < count and text[i] != '"':
				if text[i] == "\\" and i + 1 < count:
					raw += text[i] + text[i + 1]
					if text[i + 1] == "\n":
						line += 1
					i += 2
					continue
				if text[i] == "\n":
					line += 1
				raw += text[i]
				i += 1
			comma_line = 0
			if not stack.is_empty() and stack[-1]["object"] and stack[-1]["expect_key"]:
				stack[-1]["expect_key"] = false
				var key: String = raw
				var keys: Dictionary = stack[-1]["keys"]
				if keys.has(key):
					found.append({"line": line, "what": &"repeated_key", "key": key})
				keys[key] = true
		elif ch == "{" or ch == "[":
			comma_line = 0
			stack.append({"object": ch == "{", "keys": {}, "expect_key": ch == "{"})
		elif ch == "}" or ch == "]":
			if comma_line > 0:
				found.append({"line": comma_line, "what": &"trailing_comma", "key": ""})
			comma_line = 0
			if not stack.is_empty():
				stack.pop_back()
		elif ch == ",":
			comma_line = line
			if not stack.is_empty() and stack[-1]["object"]:
				stack[-1]["expect_key"] = true
		elif ch != " " and ch != "\t" and ch != "\r":
			comma_line = 0
		i += 1
	return found
