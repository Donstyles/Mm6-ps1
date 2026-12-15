## The CI check on part ids (ADR-0001 Decision 8 and Key Interfaces): reads the text of the place
## scripts and fails every call that makes a part (`CALLS`: `part(`, the kit gate's
## `gate_lattice(`, `portcullis(` and `drawbridge(`, place pipeline story 046, and the kit
## mechanisms' `lift(`, `door(`, `rotating_bridge(`, `plate(`, `lever(` and `counterweight(`, story
## 051 lead ruling 6, each taking the part's id first), and every `puzzle(` (story 052 lead ruling 7,
## taking the puzzle's placed id first), whose first argument is not one of the two accepted forms:
## - a string literal: `part("gorge/lift/east", ...)`;
## - a mark's id plus a literal: `part(layout.mark_id(&"east_lift") + "/cage", ...)`, the
##   argument of `mark_id` a `&"..."` or `"..."` literal and the suffix a `"..."` literal starting
##   with `/`.
## A variable, a `%` format, a `str()` call or anything else in that position fails, naming file
## and line. Comments and the insides of strings are skipped; `end_part(`, `_portcullis(` and
## `func part(` are not such calls. Literals are double-quoted and hold no backslash.
##
## Run by `tools/ci/part_id_check.sh`, which starts `part_id_check_run.gd`.
##
## Example: `PartIdScan.scan_dir(PartIdScan.PLACES_DIR)` answers no lines on a clean tree.
class_name PartIdScan
extends RefCounted

## Where the place scripts live: `tools/places/<place_name>/place.gd` (ADR-0001 Decision 3).
const PLACES_DIR: String = "res://tools/places"

## The calls that make a part, each taking the part's id first, and `puzzle`, taking the puzzle's.
const CALLS: Array[String] = ["part", "gate_lattice", "portcullis", "drawbridge", "lift", "door",
		"rotating_bridge", "plate", "lever", "counterweight", "puzzle"]

const _LITERAL: String = "\"[^\"\\\\\\n]*\""
const _IDENT: String = "[A-Za-z_][A-Za-z0-9_]*"


## Returns one line `"<file>:<line>: ..."` for each refused `part(` call in every `.gd` file under
## `dir`, files in path order. A missing folder has nothing to refuse.
static func scan_dir(dir: String) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	for path: String in _gd_files(dir):
		problems.append_array(scan_text(FileAccess.get_file_as_string(path), path))
	return problems


## Returns one line `"<file>:<line>: ..."` for each refused call of `CALLS` in `text`.
static func scan_text(text: String, file: String) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var code: PackedByteArray = _code_mask(text)
	var accepted: Array[RegEx] = [
		RegEx.create_from_string("^%s$" % _LITERAL),
		RegEx.create_from_string("^%s\\s*\\.\\s*mark_id\\s*\\(\\s*&?%s\\s*\\)\\s*\\+\\s*\"/[^\"\\\\\\n]*\"$"
				% [_IDENT, _LITERAL]),
	]
	var line: int = 1
	var i: int = 0
	while i < text.length():
		if text[i] == "\n":
			line += 1
		var called: String = ""
		if code[i] == 1:
			for call: String in CALLS:
				if text.substr(i, call.length()) == call and _call_starts(text, code, i, call.length()):
					called = call
		if not called.is_empty():
			var open: int = text.find("(", i + called.length())
			var arg: String = _first_argument(text, code, open + 1).strip_edges()
			var ok: bool = false
			for form: RegEx in accepted:
				if form.search(arg) != null:
					ok = true
			if not ok:
				problems.append("%s:%d: %s( takes a literal id or <layout>.mark_id(&\"mark\") + \"/...\", not %s"
						% [file, line, called, " ".join(arg.split("\n")).strip_edges()])
			i += called.length()
			continue
		i += 1
	return problems


## True when the name `size` long at `at` is a whole word followed by `(`, and not a `func`.
static func _call_starts(text: String, code: PackedByteArray, at: int, size: int) -> bool:
	if at > 0 and _is_word(text.unicode_at(at - 1)):
		return false
	var after: int = at + size
	if after < text.length() and _is_word(text.unicode_at(after)):
		return false
	while after < text.length() and (text[after] == " " or text[after] == "\t"):
		after += 1
	if after >= text.length() or text[after] != "(" or code[after] != 1:
		return false
	var before: String = text.substr(0, at).strip_edges(false, true)
	return not before.ends_with("func")


## The text from `start` to the first `,` or `)` at depth 0 outside strings and comments, with
## comments dropped.
static func _first_argument(text: String, code: PackedByteArray, start: int) -> String:
	var depth: int = 0
	var out: String = ""
	var i: int = start
	while i < text.length():
		var ch: String = text[i]
		if code[i] == 1:
			if ch == "(" or ch == "[" or ch == "{":
				depth += 1
			elif ch == ")" or ch == "]" or ch == "}":
				if depth == 0:
					break
				depth -= 1
			elif ch == "," and depth == 0:
				break
		if code[i] != 2:
			out += ch
		i += 1
	return out


## One byte per character: 1 code, 0 inside a string literal (its quotes included), 2 a comment.
static func _code_mask(text: String) -> PackedByteArray:
	var mask: PackedByteArray = PackedByteArray()
	mask.resize(text.length())
	var quote: String = ""
	var i: int = 0
	while i < text.length():
		var ch: String = text[i]
		if quote.is_empty():
			if ch == "#":
				while i < text.length() and text[i] != "\n":
					mask[i] = 2
					i += 1
				continue
			if ch == "\"" or ch == "'":
				quote = ch.repeat(3) if text.substr(i, 3) == ch.repeat(3) else ch
				for k: int in quote.length():
					mask[i + k] = 0
				i += quote.length()
				continue
			mask[i] = 1
			i += 1
			continue
		mask[i] = 0
		if ch == "\\" and i + 1 < text.length():
			mask[i + 1] = 0
			i += 2
			continue
		if text.substr(i, quote.length()) == quote:
			for k: int in quote.length():
				mask[i + k] = 0
			i += quote.length()
			quote = ""
			continue
		i += 1
	return mask


static func _is_word(code: int) -> bool:
	return (code >= 97 and code <= 122) or (code >= 65 and code <= 90) or (code >= 48 and code <= 57) \
			or code == 95


static func _gd_files(dir: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if not DirAccess.dir_exists_absolute(dir):
		return out
	var folders: PackedStringArray = PackedStringArray([dir])
	while not folders.is_empty():
		var at: String = folders[folders.size() - 1]
		folders.remove_at(folders.size() - 1)
		for file: String in DirAccess.get_files_at(at):
			if file.ends_with(".gd"):
				out.append(at.path_join(file))
		for sub: String in DirAccess.get_directories_at(at):
			folders.append(at.path_join(sub))
	out.sort()
	return out
