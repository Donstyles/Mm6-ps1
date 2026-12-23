## Keep the last playable checkpoint until a replacement has reached disk.
## The temporary file lives beside its destination so installation is a rename.
class_name LanternCheckpoint
extends RefCounted

static func replace(path: String, bytes: PackedByteArray) -> Error:
	var pending: String = path+".writing"
	var out: FileAccess = FileAccess.open(pending,FileAccess.WRITE)
	if out==null: return FileAccess.get_open_error()
	var ok: bool = out.store_buffer(bytes)
	out.flush()
	var error: Error = out.get_error()
	out.close()
	if error==OK and (not ok or FileAccess.get_file_as_bytes(pending)!=bytes):
		error = ERR_FILE_CANT_WRITE
	if error==OK:
		error = DirAccess.rename_absolute(ProjectSettings.globalize_path(pending),ProjectSettings.globalize_path(path))
	if error!=OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(pending))
	return error
