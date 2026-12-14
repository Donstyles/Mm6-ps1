## Test double for `SaveWriter` (ADR-0005 Key Interfaces): appends its label to a shared journal on
## each `write_to` and keeps the store it was handed; writes nothing to it.
##
## Usage:
## [codeblock]
## var journal: Array[StringName] = []
## var writers: Array[SaveWriter] = [RecordingSaveWriter.new(&"a", journal),
##         RecordingSaveWriter.new(&"b", journal)]
## # ... collect ...
## assert_eq(journal, [&"a", &"b"] as Array[StringName])
## [/codeblock]
class_name RecordingSaveWriter
extends SaveWriter

## Every store `write_to` was handed, in call order.
var stores_handed: Array[WorldState] = []

var _label: StringName
var _journal: Array[StringName]


## `label` is what each `write_to` appends to `journal`, which the test shares.
func _init(label: StringName, journal: Array[StringName]) -> void:
	_label = label
	_journal = journal


## Appends the label to the journal and keeps `store`; reads and writes nothing in it.
func write_to(store: WorldState) -> void:
	stores_handed.append(store)
	_journal.append(_label)
