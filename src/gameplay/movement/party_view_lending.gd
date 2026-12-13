## Movement's adapter for `ViewLending` (ADR-0017 Decision 3; party movement story 013), made once
## by `PartyViewKeeper`. Holds a Callable of the keeper only (ADR-0005 Decision 3, rule 4).
##
## Example:
## [codeblock]
## var lending: ViewLending = keeper.lending()
## [/codeblock]
class_name PartyViewLending
extends ViewLending

var _borrow: Callable


## `borrow_call` is the keeper's borrow: `(mode_id, borrower, out_holder) -> ViewLease`.
func _init(borrow_call: Callable) -> void:
	_borrow = borrow_call


## Settles first, then a lease, or null when refused (see `ViewLending.borrow`).
func borrow(mode_id: StringName, borrower: StringName,
		out_holder: Array[StringName]) -> ViewLease:
	return _borrow.call(mode_id, borrower, out_holder)
