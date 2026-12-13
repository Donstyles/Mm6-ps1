## What a read of a save gave (ADR-0003 Key Interfaces, `SaveFile.read`): the result, which copy
## it came from, the format it was migrated from, the newer build's format when the save is newer,
## and the report, one line per refusal, set-aside, restoration and drop. `WorldState.loaded`
## carries one: after a good read, and after `clear()`, where it is empty (result `EMPTY`, no copy,
## formats 0, no lines; world-state story 009's ruling). System 27's `SaveFile.read` fills it.
## It lives with the store because the store's signal carries it first (story 009's ruling).
##
## Holds plain values only; not thread-safe.
##
## Usage:
## [codeblock]
## func _on_loaded(report: LoadResult) -> void:
##     if report.result == LoadResult.Result.EMPTY:
##         start_from_defaults()
## [/codeblock]
class_name LoadResult
extends RefCounted

## The four outcomes of a read (ADR-0003 Decision 8 and Key Interfaces).
enum Result {
	## The save was read and moved into the store.
	LOADED,
	## No save was read: the slot had none, or the store was cleared for a new game.
	EMPTY,
	## The save is from a newer build; `newer_format` names its format.
	NEWER,
	## The save was refused; the report says why.
	REFUSED,
}

## Which of the four outcomes this is. A new `LoadResult` is `EMPTY`.
var result: Result = Result.EMPTY
## Which copy of the slot the save came from (the main or an older copy); `""` when none was read.
var copy: String = ""
## The format the save was migrated from; 0 when it was not migrated.
var migrated_from: int = 0
## The newer build's format when `result` is `NEWER`; otherwise 0.
var newer_format: int = 0
## The report: one line per refusal with its reason, per set-aside, restoration and drop.
var report: Array[String] = []
