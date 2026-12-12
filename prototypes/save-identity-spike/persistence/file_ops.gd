# PROTOTYPE - NOT FOR PRODUCTION
# The file operations save code uses, as an object a test can replace: it can be made to refuse
# a rename onto an existing file (as some platforms might), or to write slowly.
extends RefCounted

var refuse_rename_onto_existing := false
var fail_every_rename := false   # a rename that always fails (a file held open by another program)
var fail_rename_call := 0        # > 0: only that rename call (1, 2, ...) fails
var fail_rename_calls: Array = []  # these rename calls fail
var unopenable := ""             # this path exists but cannot be opened (held by another program)
var rename_calls := 0
var slow_ms := 0  # pause after each 16 KB written, standing in for a slow disk (kill test)


func exists(path: String) -> bool:
	return FileAccess.file_exists(path)


func size_of(path: String) -> int:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return -1
	var n := f.get_length()
	f.close()
	return n


## Reads a whole file, refusing one larger than `cap` bytes before reading it.
## Returns [ok, bytes, reason].
func read_bytes(path: String, cap: int) -> Array:
	if path == unopenable:
		return [false, PackedByteArray(), "cannot open"]
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return [false, PackedByteArray(), "cannot open"]
	var n := f.get_length()
	if n > cap:
		f.close()
		return [false, PackedByteArray(), "file is %d bytes, over the limit of %d" % [n, cap]]
	var b := f.get_buffer(n)
	f.close()
	return [true, b, ""]


## Writes bytes; `stop_at` > -1 writes only that many bytes (a write cut short).
func write_bytes(path: String, bytes: PackedByteArray, stop_at := -1) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	var data := bytes if stop_at < 0 else bytes.slice(0, stop_at)
	var ok := true
	if slow_ms <= 0:
		ok = f.store_buffer(data)
	else:
		var i := 0
		while i < data.size():
			ok = f.store_buffer(data.slice(i, i + 16384)) and ok
			i += 16384
			OS.delay_msec(slow_ms)
	f.flush()
	f.close()
	return ok


func rename(from: String, to: String) -> Error:
	rename_calls += 1
	if fail_every_rename or rename_calls == fail_rename_call or fail_rename_calls.has(rename_calls):
		return FAILED
	if refuse_rename_onto_existing and FileAccess.file_exists(to):
		return ERR_ALREADY_EXISTS
	return DirAccess.rename_absolute(from, to)


func files_in(dir: String) -> PackedStringArray:
	return DirAccess.get_files_at(dir)


func remove(path: String) -> Error:
	return DirAccess.remove_absolute(path)
