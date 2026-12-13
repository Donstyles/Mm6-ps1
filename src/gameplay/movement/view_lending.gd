## The capability to borrow the view (ADR-0017 Decision 3; GDD rule 20; party movement story 013).
## Handed by App only to staged-mode owners; the keeper makes its one adapter, `PartyViewLending`.
##
## Example:
## [codeblock]
## var holder: Array[StringName] = []
## var lease: ViewLease = lending.borrow(&"staged_entrance", &"entrance_stager", holder)
## if lease == null:
##     pass  # refused: holder[0] is who holds it, or &"" when the level is not Staged
## [/codeblock]
@abstract class_name ViewLending
extends RefCounted


## Settles first (ruling 31), then a lease, or null when refused; on refusal `out_holder` gets
## the holder's name, or `&""` when the level in force is not Staged.
@abstract func borrow(mode_id: StringName, borrower: StringName,
		out_holder: Array[StringName]) -> ViewLease
