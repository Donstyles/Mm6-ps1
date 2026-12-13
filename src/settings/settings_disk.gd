## Where the two option files are read and written. Only `src/settings/` touches them, through
## this base (ADR-0015 Guideline 1). Names are file names in the user folder, such as
## `settings.json`. The real one lands with ADR-0003; tests use `MemorySettingsDisk`.
@abstract
class_name SettingsDisk
extends RefCounted


## True when the file exists.
@abstract func exists(file_name: String) -> bool


## Returns OK, ERR_FILE_NOT_FOUND or ERR_FILE_CANT_OPEN; the text is in `out[0]`.
@abstract func read_text(file_name: String, out: PackedStringArray) -> Error


## Writes the text, replacing an existing file. Not used until ADR-0003 is accepted.
@abstract func write_text(file_name: String, text: String) -> Error


## Renames a file. Not used until ADR-0003 is accepted.
@abstract func rename(from_name: String, to_name: String) -> Error


## Removes a file. Not used until ADR-0003 is accepted.
@abstract func remove(file_name: String) -> Error
