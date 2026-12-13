# PROTOTYPE - NOT FOR PRODUCTION
class_name DupKeys extends RefCounted
## Finds keys repeated inside one JSON object. Assumes the text already parsed.
## Returns Array of [line (1-based), key].
static func find(text: String) -> Array:
	var found: Array = []
	var stack: Array = []          # one Dictionary of seen keys per open object; null for arrays
	var i := 0
	var n := text.length()
	var line := 1
	var expect_key := false
	while i < n:
		var c := text.unicode_at(i)
		if c == 10:
			line += 1
		elif c == 123:             # {
			stack.append({})
			expect_key = true
		elif c == 91:              # [
			stack.append(null)
			expect_key = false
		elif c == 125 or c == 93:  # } ]
			stack.pop_back()
			expect_key = false
		elif c == 44:              # ,
			expect_key = stack.size() > 0 and stack.back() != null
		elif c == 34:              # string
			var start := i + 1
			i += 1
			while i < n:
				var d := text.unicode_at(i)
				if d == 92:
					i += 2
					continue
				if d == 34:
					break
				i += 1
			if expect_key:
				var key := text.substr(start, i - start)
				var seen: Dictionary = stack.back()
				if seen.has(key):
					found.append([line, key])
				seen[key] = true
				expect_key = false
		i += 1
	return found
