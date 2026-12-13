## Interface kit stories 017 and 025's message words, held in memory (no file read): an English
## `ui` file with formula 6's worked examples, a message of 39 characters ("The door is barred from
## the other side."), one of 5, one of 120 and a second one of 39.
##
## Example:
## [codeblock]
## var text: Text = MessageTexts.text(logger)
## text.line(MessageTexts.DOOR).length()   # 39
## [/codeblock]
class_name MessageTexts
extends RefCounted

## Formula 6's example, 39 characters.
const DOOR: StringName = &"ui.test.message_door"
## 5 characters.
const DONE: StringName = &"ui.test.message_done"
## 120 characters.
const LONG: StringName = &"ui.test.message_long"
## Another of 39 characters.
const LOCK: StringName = &"ui.test.message_lock"
const DOOR_WORDS: String = "The door is barred from the other side."
const DONE_WORDS: String = "Done."
const LOCK_WORDS: String = "The lock is stiff and will not turn yet"
## The long message's length, its words made of this many letters.
const LONG_CHARS: int = 120
const NOTE: String = "Test words (interface kit story 025)."


## The in-memory source: one English `ui` file holding the four messages.
static func source() -> MemoryDataSource:
	var entries: Dictionary = {}
	entries[String(DOOR)] = {"words": DOOR_WORDS, "note": NOTE}
	entries[String(DONE)] = {"words": DONE_WORDS, "note": NOTE}
	entries[String(LONG)] = {"words": "a".repeat(LONG_CHARS), "note": NOTE}
	entries[String(LOCK)] = {"words": LOCK_WORDS, "note": NOTE}
	var file: Dictionary = {"schema": 1, "language": "en", "group": "ui", "entries": entries}
	var held: Dictionary = {}
	held[Text.TEXT_ROOT + "/en/ui.json"] = JSON.stringify(file)
	return MemoryDataSource.new(held)


## A `Text` with English loaded from `source()`.
static func text(logger: Log) -> Text:
	var made: Text = Text.new(source(), logger)
	made.load_language(&"en", ValidationReport.new())
	return made
