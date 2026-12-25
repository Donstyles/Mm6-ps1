## Keep the last playable checkpoint until a replacement has reached disk.
## The temporary file lives beside its destination so installation is a rename.
class_name LanternCheckpoint
extends RefCounted

static func replace(path: String, bytes: PackedByteArray, seed_backup: bool = false) -> Error:
	var directory := DirAccess.open(path.get_base_dir())
	if directory==null: return DirAccess.get_open_error()
	var error := _stage(path,bytes)
	if error!=OK: return error
	# A fresh watch replaces both generations. Catch a full disk or a blocked
	# backup before touching the previous watch, even when only its backup works.
	var backup := path+".bak"
	if seed_backup:
		error = _stage(backup,bytes)
		if error!=OK:
			directory.remove(path.get_file()+".writing")
			return error
	error = _install(directory,path)
	if seed_backup:
		if error==OK: return _install(directory,backup)
		directory.remove(backup.get_file()+".writing")
	return error

static func _install(directory: DirAccess, path: String) -> Error:
	var name := path.get_file()
	var error := directory.rename(name+".writing",name)
	if error!=OK: directory.remove(name+".writing")
	return error

static func _stage(path: String, bytes: PackedByteArray) -> Error:
	var pending := path+".writing"
	var out := FileAccess.open(pending,FileAccess.WRITE)
	if out==null: return FileAccess.get_open_error()
	var ok := out.store_buffer(bytes)
	out.flush()
	var error := out.get_error()
	out.close()
	if error==OK and (not ok or FileAccess.get_file_as_bytes(pending)!=bytes):
		error = ERR_FILE_CANT_WRITE
	if error!=OK:
		DirAccess.remove_absolute(pending)
	return error
