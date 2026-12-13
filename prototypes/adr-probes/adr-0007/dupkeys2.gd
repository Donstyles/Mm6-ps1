# PROTOTYPE - NOT FOR PRODUCTION
class_name DupKeys2 extends RefCounted
## Finds keys repeated inside one JSON object, by a RegEx over tokens. Returns [line, key] pairs.
static var _re: RegEx
static func find(text: String) -> Array:
	if _re == null:
		_re = RegEx.create_from_string("\"(?:[^\"\\\\]|\\\\.)*\"\\s*:|[{}\\[\\]\\n]")
	var found: Array = []
	var stack: Array = []
	var line := 1
	for m in _re.search_all(text):
		var tok := m.get_string()
		match tok:
			"\n": line += 1
			"{": stack.append({})
			"[": stack.append(null)
			"}", "]": stack.pop_back()
			_:
				var key := tok.substr(1, tok.rfind("\"") - 1)
				var seen: Dictionary = stack.back()
				if seen.has(key): found.append([line, key])
				seen[key] = true
	return found
