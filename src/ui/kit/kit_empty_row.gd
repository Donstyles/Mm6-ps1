## A list's "nothing here" row (Interface foundation rule 15; kit story 020, lead ruling
## 2026-12-13): one line of words shown while its list is empty, which takes focus so focus is
## never lost. It is not a choice: its kind is `empty_row`, lettered from its own look rows in the
## Unavailable ink with no stroke, and nothing acts on it (`can_act()` false: `confirm` and a click do
## nothing, not even the refusal cue). It is always Unavailable, so the screen reader says so. It
## reuses the choice's drawing and hand placement, so the one brass hand sits beside it while it has
## focus. Only `KitList.fill_empty` makes one.
##
## Example:
## [codeblock]
## var row: KitEmptyRow = list.fill_empty() as KitEmptyRow   # null while the list has rows
## [/codeblock]
@tool
class_name KitEmptyRow
extends KitChoice


## The kind's name: `KitList.EMPTY_ROW_KIND`, a row of the kit's look table.
func piece_kind() -> StringName:
	return KitList.EMPTY_ROW_KIND


## False: nothing acts on a row that only says the list is empty.
func can_act() -> bool:
	return false
