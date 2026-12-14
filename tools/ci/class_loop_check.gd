## Class-name loop check (place-pipeline story 084, lead rulings 2, 3 and 7). Finds every loop of
## scripts that name each other's global classes (`class_name`) across files under the scanned
## folders, prints each one, and fails on any loop the allow-list does not name and on any
## allow-list entry whose loop no longer exists (so the list cannot go stale).
##
## Why: two scripts naming each other's classes form a script cycle, and run in some orders a
## suite then leaves scripts and resources in use at exit (the class-name loop trap in
## tests/README.md). A script naming its own class as a value is the same trap but is not checked
## here (ruling 2): the README entry lists it as a cause to look for.
##
## How a reference is found: comments and strings are cut out, then every capitalised identifier
## not after a `.` that is another file's `class_name` is an edge (so `Other.Inner` names `Other`,
## and `x.Other` names nothing). A loop is a strongly connected group of two or more classes.
##
## The allow-list, `tools/ci/class_loop_allow.txt`: one loop a line, its classes separated by
## spaces, then `:` and the reason. An entry matches a loop holding exactly those classes. Blank
## lines and lines starting with `#` are skipped.
##
## Usage (from `tools/ci/spine_check.sh`):
## [codeblock]
## godot --headless --path . -s res://tools/ci/class_loop_check.gd [-- <allow-list> <folder>...]
## [/codeblock]
## Defaults: `res://tools/ci/class_loop_allow.txt`, then `res://tools` and `res://src`. Exit 0 when
## every loop is listed and every entry is a loop, 1 when not, 2 when the allow-list is unreadable
## or malformed.
extends SceneTree

const DEFAULT_ALLOW: String = "res://tools/ci/class_loop_allow.txt"
const DEFAULT_FOLDERS: Array[String] = ["res://tools", "res://src"]
## Triple-quoted strings, one-line strings (escapes kept inside), then a comment to the line's end.
## Leftmost match wins, so a `#` inside a string stays in the string.
const STRIP_PATTERN: String = "\"\"\"[\\s\\S]*?\"\"\"|'''[\\s\\S]*?'''|\"(?:[^\"\\\\\\n]|\\\\.)*\"|'(?:[^'\\\\\\n]|\\\\.)*'|#[^\\n]*"
## A capitalised identifier that is not a member access (`a.B`).
const NAME_PATTERN: String = "(?<![A-Za-z0-9_.])[A-Z][A-Za-z0-9_]*"
const CLASS_PATTERN: String = "(?m)^class_name\\s+([A-Za-z_][A-Za-z0-9_]*)"

# Class name -> its file.
var _file_of: Dictionary[String, String] = {}
# Class name -> the other classes its file names, sorted.
var _names: Dictionary[String, PackedStringArray] = {}
# Tarjan's walk.
var _index_of: Dictionary[String, int] = {}
var _low_of: Dictionary[String, int] = {}
var _on_stack: Dictionary[String, bool] = {}
var _stack: Array[String] = []
var _next_index: int = 0
var _loops: Array[PackedStringArray] = []


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var allow_path: String = args[0] if args.size() > 0 else DEFAULT_ALLOW
	var folders: Array[String] = []
	for i: int in range(1, args.size()):
		folders.append(args[i])
	if folders.is_empty():
		folders = DEFAULT_FOLDERS.duplicate()
	quit(run(allow_path, folders))


## Scans `folders`, compares the loops with the allow-list at `allow_path`, prints the result and
## returns the exit code (0 clean, 1 an unlisted loop or a stale entry, 2 a bad allow-list).
func run(allow_path: String, folders: Array[String]) -> int:
	var allowed: Dictionary[String, String] = {}
	var problem: String = _read_allow(allow_path, allowed)
	if problem != "":
		print("class_loop_check: %s" % problem)
		return 2
	var files: Array[String] = []
	for folder: String in folders:
		_gd_files_under(folder, files)
	var texts: Dictionary[String, String] = {}
	var strip: RegEx = RegEx.create_from_string(STRIP_PATTERN)
	var declare: RegEx = RegEx.create_from_string(CLASS_PATTERN)
	for path: String in files:
		var code: String = strip.sub(FileAccess.get_file_as_string(path), " ", true)
		var found: RegExMatch = declare.search(code)
		if found != null:
			_file_of[found.get_string(1)] = path
			texts[found.get_string(1)] = code
	var name_re: RegEx = RegEx.create_from_string(NAME_PATTERN)
	for owner_name: String in texts:
		var seen: Dictionary[String, bool] = {}
		for hit: RegExMatch in name_re.search_all(texts[owner_name]):
			var other: String = hit.get_string()
			if other != owner_name and _file_of.has(other):
				seen[other] = true
		var named: PackedStringArray = PackedStringArray(seen.keys())
		named.sort()
		_names[owner_name] = named
	var owners: PackedStringArray = PackedStringArray(_names.keys())
	owners.sort()
	for owner_name: String in owners:
		if not _index_of.has(owner_name):
			_walk(owner_name)
	return _report(files.size(), allowed)


# Prints every loop and every stale entry; returns 0 or 1.
func _report(file_count: int, allowed: Dictionary[String, String]) -> int:
	var bad: int = 0
	var keys: PackedStringArray = PackedStringArray()
	for members: PackedStringArray in _loops:
		keys.append(" ".join(members))
	keys.sort()
	print("class_loop_check: %d scripts, %d classes, %d loops" % [file_count, _file_of.size(), keys.size()])
	for key: String in keys:
		var listed: bool = allowed.has(key)
		print("%s %s" % ["[allowed]" if listed else "[loop not on the allow-list]", key])
		if listed:
			print("    why: %s" % allowed[key])
		else:
			bad = 1
		for member: String in key.split(" "):
			var inside: PackedStringArray = PackedStringArray()
			for other: String in _names[member]:
				if key.split(" ").has(other):
					inside.append(other)
			print("    %s (%s) names %s" % [member, _file_of[member], ", ".join(inside)])
	var stale: PackedStringArray = PackedStringArray(allowed.keys())
	stale.sort()
	for key: String in stale:
		if not keys.has(key):
			print("[allow-list entry with no loop] %s" % key)
			bad = 1
	print("class_loop_check: %s" % ("clean" if bad == 0 else "FAILED"))
	return bad


# Reads the allow-list into `out` (sorted class names joined by a space -> reason); returns a
# problem, or "" when it read cleanly.
func _read_allow(path: String, out: Dictionary[String, String]) -> String:
	if not FileAccess.file_exists(path):
		return "no allow-list at %s" % path
	var number: int = 0
	for line: String in FileAccess.get_file_as_string(path).split("\n"):
		number += 1
		var text: String = line.strip_edges()
		if text == "" or text.begins_with("#"):
			continue
		var colon: int = text.find(":")
		if colon < 0 or text.substr(colon + 1).strip_edges() == "":
			return "%s:%d has no ': reason'" % [path, number]
		var members: PackedStringArray = text.substr(0, colon).split(" ", false)
		if members.size() < 2:
			return "%s:%d names fewer than two classes" % [path, number]
		members.sort()
		out[" ".join(members)] = text.substr(colon + 1).strip_edges()
	return ""


# Appends every `.gd` file under `root` to `out`, depth first, in sorted order.
func _gd_files_under(root: String, out: Array[String]) -> void:
	var dir: DirAccess = DirAccess.open(root)
	if dir == null:
		return
	var subs: PackedStringArray = dir.get_directories()
	subs.sort()
	for sub: String in subs:
		_gd_files_under(root.path_join(sub), out)
	var files: PackedStringArray = dir.get_files()
	files.sort()
	for file: String in files:
		if file.ends_with(".gd"):
			out.append(root.path_join(file))


# Tarjan's strongly connected components from `node`; each group of two or more is a loop.
func _walk(node: String) -> void:
	_index_of[node] = _next_index
	_low_of[node] = _next_index
	_next_index += 1
	_stack.append(node)
	_on_stack[node] = true
	for other: String in _names[node]:
		if not _index_of.has(other):
			_walk(other)
			_low_of[node] = mini(_low_of[node], _low_of[other])
		elif _on_stack.get(other, false):
			_low_of[node] = mini(_low_of[node], _index_of[other])
	if _low_of[node] != _index_of[node]:
		return
	var members: PackedStringArray = PackedStringArray()
	while true:
		var top: String = _stack.pop_back()
		_on_stack[top] = false
		members.append(top)
		if top == node:
			break
	if members.size() > 1:
		members.sort()
		_loops.append(members)
