## World-state story 002 fixture: text only, never loaded (the folder has a .gdignore). Every line
## is allowed by Decision 9; tools/ci/persistence_call_check.sh must report none of them.
## A doc comment naming bytes_to_var(x), load(p), obj.call(name) and OS.execute(p).
extends RefCounted

enum Mode { READ_ONLY, WRITE_ONLY }
const LIMIT: int = 3

var kind_type: Variant.Type = TYPE_INT


func clean(path: String, a: String, w: String, n: int, d: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.READ)
	var g := FileAccess.open(path, FileAccess.WRITE)
	var exists := FileAccess.file_exists(path)
	var size := f.get_length()
	var bytes := f.get_buffer(size)
	g.store_buffer(bytes)
	g.flush()
	g.close()
	DirAccess.rename_absolute(path, path + ".bak")
	DirAccess.remove_absolute(path)
	DirAccess.make_dir_recursive_absolute(path)
	var files := DirAccess.get_files_at(path)
	var text := JSON.stringify(d)
	var parsed = JSON.parse_string(text)
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(bytes)
	var sum := h.finish()
	var b64 := Marshalls.raw_to_base64(bytes)
	var raw := Marshalls.base64_to_raw(b64)
	raw.encode_double(0, 1.0)
	var back := raw.decode_double(0)
	var other := PackedByteArray.encode_double
	var id := "%s#%s#%d" % [a, w, n]  # a comment naming bytes_to_var(x) and Callable(o, m)
	var hash_in_single := '#not a comment' + "x"
	var mode := Mode.READ_ONLY
	var thing := SaveThing.new()
	var kind := SaveThing.KIND


func typed(type: Variant.Type) -> Variant.Type:
	return type
